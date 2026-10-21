# VR60 M1 first tranche — picture cadence and per-CPU slack map (2026-10-21)

First measurement tranche of Roadmap v2 milestone **M1** ("measure one picture, end to
end"), taken on the M0 stock-loop ordinary default ROM
`229c459543c474aa42db8e4f46a1e7f138253811c829789522bff258ca1d1912` (commit `25a7b0c`).
Reproduce every number with `python3 analyze.py` from this directory.

## What was measured

### 1. Picture cadence (distinct pictures from composited video)

- **Default ROM, 1P GP racing** (VR60-005 fixture `vr60_control_bypass.mds`, held input
  `0x0100`, 360-frame warmup then frames 360–719 captured at core geometry 320×224):
  **121 distinct pictures over 360 frames = 20.2 pictures/sec**; hold distribution
  `{3: 119, 2: 1, 1: 1}` (the two short holds are window-boundary artifacts).
- **Retail ROM** (autoplay, frames 2400–2759; autoplay parks in the Free Run racing scene
  per Q-017): **120 distinct pictures over 360 frames = exactly 20.0 pictures/sec**; every
  picture held **exactly 3 frames**.

Conclusions: the rebuilt stock-loop default reproduces retail cadence exactly — one new
picture per logic tick, one tick per three vertical blanks, **locked 20 pictures/sec**.
No mid-tick distinct pictures exist, settling the cadence-level form of the H3/Q-6
"double-render" question: state-0/state-4 work does not produce additional displayed
pictures. Fingerprint corroboration (`cadence-*-fingerprint.csv`): MD-side VRAM and CRAM
hashes do not change at all during racing (2 VSRAM/VDP register changes in 720 frames) —
all picture churn is the 32X framebuffer over a static MD backdrop.

### 2. Per-state per-CPU cycle averages (the slack map)

`VRD_PROFILE_LOG` + `VRD_RAM_TRACE=FFC87E:2` in one session each on the DRC core
(`picodrive_libretro.so`) and the timing/interpreter core
(`picodrive_libretro_timing.so`); frames joined by index, window 360–719, grouped by
end-of-frame `$C87E` sample. Both cores agree within 0.1%.

| `$C87E` state | frames | 68K avg | Master SH2 avg | Slave SH2 avg |
|---|---|---|---|---|
| 0 (DMA + render submission) | 120 | 127,985 | **1,082** | 306,807 |
| 4 (copies + camera re-DMA) | 120 | 128,006 | 278,432 | 306,776 |
| 8 (full game logic) | 120 | 127,970 | 159,567 | 278,701 |
| mean | — | 127,987 (100%*) | 146,360 (38%) | 297,428 (78%) |

Per 3-frame logic tick: **Master 439,081 cycles (1.15 frame-equivalents), Slave 892,283
(2.33 frame-equivalents), combined 1,331,364**. Budgets per NTSC TV frame: ~127,833 68K
cycles, ~383,333 SH2 clocks per CPU (md32x-book `patterns/60fps.md`).

Readings:

- The Slave is ~80% busy on **every** frame of the tick; its per-picture work is spread
  across all three frames, not concentrated in one.
- The Master is essentially idle during state 0, peaks at 72% during state 4, and averages
  38% — it carries ~1.85 frame-equivalents of slack per tick.
- Combined SH2 use is 1.33M of 2.30M available cycles per tick (58%), so the machine as a
  whole has headroom at 20 Hz — but the distribution, not the total, is the 60 FPS problem.

### 3. Memory timing snapshot (timing core, `VRD_SH2_TIMING=1`)

60 racing frames (20 ticks) after warmup (see `timing-snapshot.commands`):

| CPU | accesses | cache hit | uncached | wait cycles charged |
|---|---|---|---|---|
| Master | 6,037,667 | 98.25% | 3,054,811 | 6,949,676 (~115.8K/frame) |
| Slave | 7,947,006 | 99.22% | 4,546,581 | 9,973,368 (~166.2K/frame) |

The wait-state charge is a real-hardware cost the profile-log cycle counts do **not**
include (the two cores' per-frame counters agree because both count instruction cycles
only). Adding the charge puts the Slave's true per-tick cost nearer ~1.39M cycles
(~3.6 frame-equivalents) — the 60 FPS gap on hardware is wider than the PicoDrive-only
figures suggest. Cache hit rates of 98–99% also mean "move inner loops into the cache"
has little headroom left here; cost must come out of algorithm/pipeline changes, not
cache placement.

## Feasibility arithmetic (unchanged per-picture cost, PicoDrive-optimistic)

- **30 FPS** (one picture every 2nd TV frame): Slave needs ~1.5 pictures/tick ≈ 1.34M
  cycles/tick vs its 1.15M budget → ~17% over on the Slave alone, closable by partial
  Master offload. This quantifies decision D-3 (30 FPS as the staged gate).
- **60 FPS** (one picture per TV frame): ~1.33M combined cycles per picture vs a 766K
  two-CPU per-frame budget = **174%** (Slave alone 233% of one CPU's frame; ~5× with
  wait charges). Achieving 60 FPS requires both redistribution toward the Master and a
  per-picture cost cut of roughly 2–3× — the M4 campaign (draw less + SWA-style
  Master-transform/Slave-fill pipelining).

## Validity caveats (do not strip when citing)

- Single fixture (VR60-005 state, one track window) for the cycle numbers; the M1 gate
  requires reproduction on ≥2 fixtures before the budget is citable as accepted.
- The 68K counter reports **allocated** cycles per frame (~100% on every state) — it does
  not separate busy from STOP/V-blank idle. Historical STOP-accounting analyses measured
  49–63% idle; the busy split needs its own measurement before any 68K headroom claim.
- PicoDrive's poll-detection heuristic freezes a tightly-polling CPU without charging
  cycles, so the Master's state-0 idle (1,082 cycles) and all COMM-wait costs are
  optimistic lower bounds (md32x-book discrepancy; AGENTS.md cost-model note).
- End-of-frame `$C87E` sampling attributes each frame's cycles to its sampled state; the
  perfect 120/120/120 split shows no systematic misattribution at this cadence, but
  intra-frame state transitions are not resolved (VR60-009 showed two writes can share a
  frame).
- Retail cadence was measured in the Free Run scene (autoplay parking per Q-017), the
  default-ROM cadence in 1P GP — both are the racing renderer.

## Commands (from `tools/libretro-profiling/`)

```bash
# cadence, default ROM
VRD_LOAD_STATE=/home/matias/.picodrive/mds/vr60_control_bypass.mds VRD_HOLD_INPUT=0x100 \
  VRD_VIDEO_DUMP_DIR=/tmp/m1-default VRD_VIDEO_DUMP_START=360 VRD_VIDEO_DUMP_END=719 \
  VRD_Q028_VIDEO_CAPTURE=1 VRD_FRAME_FINGERPRINT=/tmp/m1-default-fp.csv \
  ./profiling_frontend ../../build/vr_rebuild.32x 720

# cadence, retail ROM
VRD_VIDEO_DUMP_DIR=/tmp/m1-retail VRD_VIDEO_DUMP_START=2400 VRD_VIDEO_DUMP_END=2759 \
  VRD_Q028_VIDEO_CAPTURE=1 VRD_FRAME_FINGERPRINT=/tmp/m1-retail-fp.csv \
  ./profiling_frontend "../../Virtua Racing Deluxe (USA).32x" 2760 --autoplay

# per-state cycles (DRC core; repeat with VRD_LIBRETRO_CORE for the timing core)
VRD_LOAD_STATE=/home/matias/.picodrive/mds/vr60_control_bypass.mds VRD_HOLD_INPUT=0x100 \
  VRD_PROFILE_LOG=/tmp/m1b-drc.csv VRD_RAM_TRACE=FFC87E:2:/tmp/m1b-c87e.csv \
  ./profiling_frontend ../../build/vr_rebuild.32x 900

# memory timing snapshot (timing core only)
VRD_SH2_TIMING=1 VRD_LIBRETRO_CORE=../../third_party/picodrive/picodrive_libretro_timing.so \
  ./profiling_frontend ../../build/vr_rebuild.32x --debug-script timing-snapshot.commands
```

## 4. Per-stage census (Q-028 observer, reused per decision D-2)

The repaired Q-028 observer is compiled into the current cores (the
`q028_all_access_observer.inc` include); no overlay or core rebuild was needed. Bounded run:
timing core, VR60-005 fixture, 420 frames, `VRD_Q028_ACCESS_LOG` + `VRD_Q028_ARM=baseline`;
718,739,507 events, zero dropped (footer archived as `census-access-footer.json`). Census
window frames 360–419 (60 frames = 20 logic ticks); raw 33 GB log retained outside the repo
at `/mnt/data/tmp/q028-census/log1`. `aggregate.py` → `census-fetch-histograms.json` →
`attribute.py` → `census-attribution.json` reproduce everything.

Instruction-fetch shares (NOT cycle shares — cheap poll instructions inflate instruction
counts relative to compute instructions):

| routine (anchor bucket) | Master | Slave |
|---|---|---|
| on-chip SRAM 1,748 B pipeline-1 (per-CPU copy) | **45.0%** | **49.0%** |
| Slave poll + delay loops ($06000592/$06000608) | 0.0% | **42.9%** |
| span_filler_short $0600358A + span-pipeline loop $060036DE | **25.8%** | 0.0% |
| DREQ copy wait loop $0600450A | 7.5% | 4.1% |
| frustum_cull $0600350A / coord_transform $06003368 | 4.5% / 1.9% | ~0 / ~0 |
| expansion ROM (S-6 trampolines) | 4.1% | 0.0% |
| cmd $02 scene renderer $06000FA8 | 2.7% | 0.1% |
| main_coordinator_short $06003024 | 2.2% | ~0 |
| Huffman renderer $06004AD0 | 0 | **0** |

Findings that change the plan:

- **The Slave's "80% busy" is mostly its own pipeline-1 copy plus 43% of instructions in
  poll/delay waiting.** The Slave carries large real idle margin at 20 Hz.
- **The span/pixel work runs on the Master** (≈26% of its fetches), refining the 2026-10-06
  attribution correction with measured data on this build. The Huffman renderer executes
  zero fetches in this 1P racing window (its role is elsewhere — other scenes or object
  classes; not part of this picture).
- Both SH2s run the on-chip SRAM pipeline-1 routine (SRAM is per-CPU) — the entity batches
  are genuinely split across both CPUs, not Slave-only.

## 5. Second/third fixture reproduction (from the accepted VR60-011 archive)

`track-acropolis-frames.csv` and `track-baybridge-frames.csv` are extracted from the
accepted VR60-011 lifecycle archive (hook-bypassed control loop — identical to the M0
ordinary default at the hook site). Per-state averages over all active frames:

| track | n | Master st0/st4/st8 | Slave st0/st4/st8 | Master mean | Slave mean |
|---|---|---|---|---|---|
| Big Forest (fresh, new default ROM) | 540 | 1,082 / 278,432 / 159,567 | 306,807 / 306,776 / 278,701 | 38% | 78% |
| Acropolis (VR60-011) | 12,383 | 9,330 / 271,466 / 142,469 | 306,771 / 307,018 / 284,296 | 36% | 78% |
| Bay Bridge (VR60-011) | 10,482 | 8,654 / 273,311 / 150,491 | 306,741 / 306,491 / 287,061 | 37% | 78% |

The slack map reproduces across all three tracks: the same state-0 idle / state-4 peak /
state-8 moderate Master shape and a ~78% Slave on every track. Two fixtures are from the
accepted archive (control ROM), one is fresh on the M0 default — together they satisfy the
M1 reproduction requirement.

## 6. 68K busy/idle split

The frame CSV's 68K cycle count is allocation (includes halted time). The census m68k fetch
stream measures actual executed instructions: **mean 5,125 fetches/frame over the census
window, nearly uniform across states** (st0: 4,905, st4: 5,568, st8: 4,903). At a typical
4–8 cycles per instruction this is ~20K–41K busy cycles of the 127,833-cycle frame —
**~16–32% busy, 68–84% idle**, consistent with the historical STOP-accounting figure of
36.6% useful cycles/frame. Conclusion for M2/M4: the 68K has roughly two-thirds of a frame
of headroom for per-frame interpolation delivery and command submission at 60 Hz.

## Files

| File | Content |
|---|---|
| `cadence-default-video-manifest.csv` / `-video-session.csv` | per-frame capture hashes + session error count (default ROM) |
| `cadence-retail-video-manifest.csv` / `-video-session.csv` | same, retail ROM |
| `cadence-{default,retail}-fingerprint.csv` | per-frame PC + VRAM/CRAM/VSRAM/VDP hashes |
| `cycles-drc-per-frame.csv` + `cycles-drc-c87e-trace.csv` | DRC cycle profile + state trace |
| `cycles-timingcore-per-frame.csv` + `cycles-timingcore-c87e-trace.csv` | interpreter timing core, same |
| `track-acropolis-frames.csv`, `track-baybridge-frames.csv` | second/third fixture per-frame cycles + state (from the accepted VR60-011 archive) |
| `census-fetch-histograms.json` | full per-CPU fetch histograms + per-frame 68K fetch counts (Q-028 observer, window 360–419) |
| `census-attribution.json` | routine-attributed fetch shares per SH2 |
| `census-access-footer.json` | observer run footer (718.7M events, 0 dropped) |
| `aggregate.py`, `attribute.py` | census reproduction scripts |
| `timing-snapshot.commands` | debugger script for the memory-timing bracket |
| `analyze.py` | reproduces the cadence/cycle numbers above from these files |

Raw RGB565 frames (360 × 143,360 bytes per session) were not archived; the per-frame
SHA-256 column in the manifests is the evidence chain.

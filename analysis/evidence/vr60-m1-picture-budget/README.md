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

## Files

| File | Content |
|---|---|
| `cadence-default-video-manifest.csv` / `-video-session.csv` | per-frame capture hashes + session error count (default ROM) |
| `cadence-retail-video-manifest.csv` / `-video-session.csv` | same, retail ROM |
| `cadence-{default,retail}-fingerprint.csv` | per-frame PC + VRAM/CRAM/VSRAM/VDP hashes |
| `cycles-drc-per-frame.csv` + `cycles-drc-c87e-trace.csv` | DRC cycle profile + state trace |
| `cycles-timingcore-per-frame.csv` + `cycles-timingcore-c87e-trace.csv` | interpreter timing core, same |
| `timing-snapshot.commands` | debugger script for the memory-timing bracket |
| `analyze.py` | reproduces every number above from these files |

Raw RGB565 frames (360 × 143,360 bytes per session) were not archived; the per-frame
SHA-256 column in the manifests is the evidence chain.

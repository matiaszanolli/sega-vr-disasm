# VR60 Current Status

**Canonical as of:** 2026-12-30

**Branch:** `60fps_project`

**Goal (2026-10-21 pivot):** Make Virtua Racing Deluxe display 60 distinct pictures per second in normal 1P racing while the 68000 game logic — physics, AI, collision, timers, sound, replays — keeps its original ~20 Hz cadence (one logic step per three vertical blanks) and remains behaviorally equivalent. Smoothness comes from interpolated re-rendering, not faster logic.

This file is the short, current answer to “what works now?” Older roadmap entries and analysis reports preserve the investigation history, including hypotheses that were later disproved. When they disagree with this page, this page and the newest dated correction in `VR60_ROADMAP.md` take precedence.

## 1P interpolation trial (2026-12-30)

`make swap30-rom` builds `build/vr_swap30.32x`. In normal 1P races it renders
interpolated camera, player and opponent motion at about 30 Hz with 20 Hz game
updates. A common 50-second drive measured 30.00, 30.00 and 29.92 changes/s in
the 3D layer on Big Forest, Acropolis and Bay Bridge. Full races still have late
pictures and periods with little motion. This opt-in experiment uses half-height
drawing, reduced scenery and simpler models, and omits the racing HUD.

Run `python3 tools/libretro-profiling/verify_swap30.py` for a cold-boot check.
See the [measurements and limits](VR60_ROADMAP.md#interpolated-1p-motion-2026-12-30).
The ordinary build is unchanged. The 60 Hz rendering budget remains open.

## Ordinary build history (2026-12-27)

The ordinary ROM runs the stock game loop: **20 pictures/sec in 1P and 2P**, one per three
V-blanks (measured with the in-game meter in PicoDrive: rate `20.0`, longest hold `03`). The
68000 is authoritative for physics, AI, collision and render preparation; the VR60 hooks are
dormant in source.

- **B-003/B-004/B-005 COMM protocols retired in the ordinary default (2026-12-27).** The stock
  blocking handshakes and stock dispatch entries for cmd `$22`/`$25`/`$27` are restored, along
  with the retail Slave delay loop and `$020614-$020687` code. The async cmd27 doorbell,
  single-shot cmd22 and single-shot cmd25 expansion handlers remain in source/ROM but are
  dormant and unreferenced. This fixes the car-select slowdown; see the verification below.
- **Session 1 — Slave delay loop reduction (2026-12-27).** The Slave SH2 idle delay loop at
  `$020608` ran 64 NOP iterations per spin, consuming ~42.9% of Slave cycles. Reduced to 1
  iteration (`MOV #64,R7` → `MOV #1,R7`, byte `$E740` → `$E701` at file `$020608`). Measured
  Slave cycles drop ~66% (300K→100K per frame), utilization 78%→26%, with no hardware timing
  dependencies — it is a pure busy-wait. Verified: 1500-frame headless `--autoplay` scene
  chronology matches retail exactly; CRAM/VSRAM/VDP fingerprints show zero new differences vs
  the pre-restoration baseline; VRAM differences are the same 176 pre-existing frames
  (unrelated retained work).
- **Session 2B — Span filler redundant instruction removal (2026-12-27).** The Slave SH2 span
  filler (`func_034` at `$02375C`) had a redundant `EXTS.W R2,R6` at file `$0237BA` in the
  `small_delta` path: R6 already held X2 sign-extended from `$02377A`, and nothing modified R6
  between those two points. Replaced with NOP (`$662F` → `$0009`), saving 1 cycle per call.
  The `small_delta` path is taken when |deltaX| < 255, which covers most edges in typical scenes.
  Verified: 1500-frame headless `--autoplay` scene chronology matches retail exactly; CRAM/
  VSRAM/VDP fingerprints show zero new differences vs the Session 1 baseline.
- **Session 3 — Master span filler DBF.S optimization (2026-12-27).** The Master SH2 span filler
  (`func_044` at `$023C56`) inner loop used `DT R0` + `BF/S loop` (4 bytes, 3 cycles per
  iteration) to decrement the span counter and branch back. Replaced with `DBF.S R0,loop`
  (2 bytes, 2 cycles per iteration) — a single SH2 instruction that decrements and branches
  if the result != -1. Saves 1 cycle per span word written (~17% improvement for the span fill
  loop, which is 25.8% of Master SH2 frame time per M1 census). Also saves 2 bytes of code.
  Verified: 1500-frame headless `--autoplay` scene chronology matches retail exactly; CRAM/
  VSRAM/VDP fingerprints show zero new differences vs the Session 1 baseline.
- **2P** runs again: the merged one-frame loop and the S-6 quad block were removed, and V-INT
  states `$14`/`$1C` are back on the retail handlers.
- **68000 calls** to VR60 code now use the `$880000` base (a real console is expected to crash
  without it; untested).
- **FPS meter:** `make fps-rom` builds `build/vr_fps.32x` (MD5 `4ef6b98b82a32c17dcb8c12ab44c454e`).
  The 2026-12-27 fixes changed the meter's 32-bit rounding shift from `move.w`/`lsr.w` to
  `move.l`/`lsr.l` (the old code left garbage in the upper word and overflowed `DIVU.W`, which
  displayed `12030` during a race), and skip drawing unless the box's seven line-table entries
  are distinct, evenly spaced rows. During menu transitions the game rebuilds a flat line
  table one row at a time; drawing into the shared row smeared the box into static vertical
  bars. The corrected meter shows `200` (20.0 FPS) and worst hold `3`.
- **30 FPS gate: failed** with clear overlap (built) and span sharing (estimated); higher-frame-rate
  work remains paused. A study of what each visual feature costs to draw is in progress (drawing
  less).
- **No 32X hardware is available** (2026-12-26). Emulation is the reference until further notice;
  treat PicoDrive's `emu` timing model as the figure to beat. It runs the SH2s below the console
  clock and stalls the Master during DREQ, so it is probably pessimistic.
- The `vr60_control_bypass` savestate and the VR60-011 fixtures hold old SH2 code. Regenerate
  them, or overwrite that code at load, before using them.

Current default ROM `build/vr_rebuild.32x` MD5: `0d481edc1432eb20693a6433d1ebbe65`.

### 2026-12-27 verification: car-select fix and stock-rate meter

- **Restored ranges match retail byte-for-byte:** `$00E316-$00E466`, `$020608-$020687`, and
  `$020808-$020817` (stock dispatch entries among the original table).
- **Root cause:** B-003's async `sh2_cmd_27`, B-004's single-shot cmd `$22`, and B-005's
  single-shot cmd `$25` collided with the Master `scene_finalize` COMM2 handshake and corrupted
  Slave protocol state. Restoring the retail blocking protocols and dispatch removed the
  interaction.
- **Headless `--autoplay`, 1500 frames:** `new.scene` matches `ret.scene` for all 1500 rows.
  The `$88E90C` car-select scene holds 73 frames (frames 880-952), matching retail instead of the
  old 224-frame slowdown; no `HWVIOL` refills/writes; measurement log line count matches retail.
- **Visual fingerprints vs retail:** `cram` 0 differences, `vsram` 0 differences, `vram` 176
  frames differ (frames 547-739 and 958), `vdp` differs only at frame 391. The `vram`/`vdp`
  differences are already present in the pre-restoration baseline (`cur.fp`) and therefore are
  unrelated to the COMM restoration; the racing scenes (frames 1075-1499) match retail on all
  four fingerprint channels. The remaining ROM differences are retained unrelated work (S-6
  vertex transform and other prior changes) plus the dormant expansion handlers; the active
  stock dispatch/protocol paths contain no B-003/B-004/B-005 code. cmd `$3E`/`$3F` dispatch
  entries at `$020878-$020880` remain.
- **Meter verification after the rounding and line-table fixes:** 1700-frame
  `VRD_RAM_TRACE=FFE00A:2` trace shows rate `200` (20.0 FPS) on every frame through the racing
  scenes (frames 1200-1700; menus show the expected non-racing values). At frames 1490 and 1500
  the in-game debugger reads `FPS_RATE=$00C8` (200), `FPS_WORST=$0003`, `FPS_HOLD=$0003`.
  1500-frame RGB565 captures compared against the default ROM show differences only inside the
  meter box (`x=140-175`, `y=2-8`), including across menu transitions (previously vertical bars
  spanned `y=0-223` there).
- **Build check:** `make clean && make all` reproduces `0d481edc1432eb20693a6433d1ebbe65`;
  `make fps-rom` reproduces `4ef6b98b82a32c17dcb8c12ab44c454e`. All measurements are
  PicoDrive/timing-model output, not 32X hardware proof.

Sections below this one are history where they conflict with it.

## 2026-10-21 goal pivot

The old goal (60 Hz game logic via SH2 authority transfer) is **superseded**; see the
"Roadmap v2" section at the top of [VR60_ROADMAP.md](VR60_ROADMAP.md). Rationale in brief:
20→60 Hz logic scaling is proven broken on this game (~30 constants assume 20 steps/sec;
the March attempt was reverted), while camera interpolation is proven workable (A-1, on the
2P path) and the md32x-book reference supplies the fixed-tick + interpolated-render pattern.
Consequences:

- The plan of record is milestones **M0 (re-baseline: stock-loop default) → M1 (measure one
  picture per CPU per stage with the timing core) → M2 (interpolated re-render prototype) →
  M3 (steady 30 FPS gate) → M4 (60 FPS campaign) → M5 (durability/closure)**.
- The SH2 offload/authority track (modes 1/2 promotion, cmd `$3F` shadow, physics/AI/collision
  dispatch) is **dormant by decision**, not "next up". All its validated stages stay validated.
- Q-028's two-engine campaign is **deferred indefinitely** (decision D-2); a much smaller
  descriptor probe (Q-029-lite) is wanted only if M4 opts for entity interpolation.
- Acceptance for render-cadence changes uses **logic-equivalence gates** (state chronology,
  callers, COMM, results), not framebuffer-CRC equality (decision D-4).

## 2026-12-26 gate update: timing model fixed, 30 FPS gate failed

- `region_of()` in `third_party/picodrive/pico/32x/vrd_timing.c` now returns `RGN_NONE` for
  `(a >> 29) > 1`, so on-chip SRAM/aliases are wait-free instead of charged as boot ROM.
  M1 wait totals and earlier `hwc` contention results from the partial workaround are
  superseded by the clean fixed-core baseline at the top of `VR60_ROADMAP.md`.
- Clear-overlap scratch `s1` was re-measured on the three tracks under `plain`/`emu`/`hw`/`hwc`
  (`3000`-frame windows): payloads match baseline byte-for-byte in `plain`/`hw`, but the gain
  is only `0.02–0.12` frame mean/p95 and every result still fails the 30 FPS gate
  (p95 `2.21–3.19` vs `<=1.9`). Even the zero-overhead work-only floor is `1.90–2.05` p95 in
  `hw`/`hwc`. **Gate FAIL -> higher-frame-rate work is paused per the gate rule.**
- `s1` is not integrated; no render-cadence ROM change was made. The ordinary default remains
  the stock-loop build, and M2/M3 substrate files stay dormant behind their existing defines.
  All figures are emulator timing-model output, not real-hardware proof. `hw`/`hwc` exist only
  in a scratch core, not in the repo source.
- Span sharing between the SH2s was estimated, not built: even an exact 50/50 split misses the
  gate in every model. The timing model itself is in doubt (SH2 clock, DREQ halt); see the
  roadmap.

## Current truth

| Area | Present in the ROM | Active in normal 1-player racing | Validated |
|---|---|---|---|
| Original 68000 physics, AI, collision, and render preparation | Yes | **Yes; authoritative** | Original behavior remains the safety path |
| 1P hook at `game_frame_orch_013` / `state_disp_004cb8` state 8 | Yes | Yes, about 20 Hz | Hook point confirmed with exact `VRD_CALLER_TRACE` |
| cmd `$3E` player-entity transfer (mode 0) | Yes | **Dormant (D-1, 2026-10-21): ordinary default is the stock loop** | **Q-020 mode-0 sub-gate passed over all 3 trustworthy lifecycles** (evidence pinned to the pre-v2 handler binary; fresh gate run required only if revived) |
| cmd `$3E` globals transfer (mode 1) | Validation pair only | **Disabled/unreachable in the promoted default** | **Isolated validation-stage PASS:** CMDINT Gate B passed; not promoted and not real-hardware proof |
| cmd `$3E` AI-entity transfer (mode 2) | Validation pair only | **Disabled/unreachable in the promoted default** | **Isolated validation-stage PASS:** exact first-post-transfer CMDINT/DREQ transport; not persistent ownership, promotion, or real-hardware proof |
| cmd `$3F` SH2 game-frame pipeline | Yes | **Disabled in the promoted 1P default** | **Q-027 isolated validation-stage PASS:** one bounded COMM0/stock-table `$3F` player-shadow transaction; not the full shared-lane pipeline and not promoted |
| Q-026 direct player-physics CMDINT precursor | Validation pair only | **Disabled/unreachable in the promoted default** | **Isolated validation-stage PASS:** one bounded direct invocation; not cmd `$3F`, authority, cadence, or FPS validation |
| SH2 physics and AI ports | Yes | No; reachable only through the disabled cmd `$3F` path | Assembly/reference work exists; gameplay authority not proven |
| SH2 collision ports | Yes | No | Reference-model tested, not dispatched by the live pipeline |
| `render_state_patcher` | Yes | No useful effect | Verified no-op for the renderer's consumed inputs |
| Q-028 cmd `$02` descriptor-family probe | Validation triplets only | **Disabled/unreachable in the promoted default** | **BLOCKED / INCONCLUSIVE_ENGINE_SCHEDULE:** all existing outputs diagnostic/ineligible; fresh two-engine evidence required |
| 68000 physics bypass | Yes | **Disabled in 1P** | Legacy 68000 path intentionally remains authoritative |

“Built,” “assembled,” or “installed in a jump table” does not mean “executing in 1P,” and “executing” does not mean “behaviorally validated.” Every status table should preserve those distinctions.

## What was corrected

- `state_disp_005020` is the **2-player split-screen dispatcher**, not the generic active-racing dispatcher. The first Phase 3–5 integration was therefore never active in the 1P sessions used to assess it.
- Normal 1P racing uses `state_disp_004cb8`. Its state-8 `game_frame_orch_013` path is real and repeats about once every three TV frames; an earlier “dead code” conclusion came from a truncated PC histogram and was retracted after exact caller tracing.
- The “724 unique framebuffer hashes” result is retracted. `savestate_1p_gp_racing.bin` eventually stops advancing `$C87E` even when the VR60 hook is physically bypassed, so it cannot establish a clean long-run baseline or attribute the freeze to AI transfer or cmd `$3F`.
- `$0600C218` is not the descriptor block read by the per-frame cmd `$02` racing renderer. That renderer consumes the C128/C178/C254 descriptor families. The original 5F-1 bridge specification and its C218 probe conclusion are superseded.
- The historical “40 FPS achieved / 60 FPS one blocker away” summary does not describe this branch's currently proven 1P state. Earlier interpolation and profiling results remain useful history, but they are not a current acceptance result.

## Current milestone: M0 complete, M1 measured; M3 gate failed (2026-12-26)

**M0 (re-baseline) completed 2026-10-21.** The ordinary default is now the stock racing loop
(decision D-1): all VR60 hooks dormant in source (`make hook-rom` opts back into the live hook;
`make control-rom` pair isolation still PASSES). Real-core smoke and a bounded 1P diagnostic
on the VR60-005 fixture passed: scene stable in `$0088xxxx`, `$C87E` cycling 0/4/8 at exactly
20 Hz, max stall 1.

**2026-12-26:** the timing core defect was fixed and a clean 3-track, 4-model baseline was
taken (roadmap top). The clear-overlap prototype fails the 30 FPS gate in every model
(p95 `2.21–3.19` vs `<=1.9`; work-only p95 floor `1.90–2.05` in `hw`/`hwc`), so per the
roadmap gate rule higher-frame-rate work is paused rather than advanced to M4. Next work on
this track would need a materially cheaper/serialized-reduced picture, not clear or span
redistribution alone. See Roadmap v2 in `VR60_ROADMAP.md`.

## Historical milestone record (pre-pivot): trustworthy baseline established

**Q-020 mode 0 passed on 2026-07-25.** The exact source-built ACTIVE/STAGE-CONTROL pair ran all
three immutable VR60-011 lifecycles twice per arm. All 12 fresh runs retained exact accepted
gameplay, state-write, caller, timeout, display, and results chronology; same-arm repetitions
were byte-identical for frames, watches, callers, writes, and checkpoints. The frame-11 payload
gate proved exact 320-byte `$FF6A00 -> $0600F20C` transport on PicoDrive, with a fresh ACTIVE
sentinel and zero CONTROL sentinel. Raw state PC `$00884D6A` now matches accepted chronology
without alias normalization.

The paired framebuffer CRCs were exact through the inclusive terminal except Big Forest H+3
(frame 3) and Acropolis H+3 (frame 5); Bay Bridge had no mismatch. Both exceptions sampled state
8 and equality resumed at H+4. This is a **one-frame sampled framebuffer divergence consistent
with render/display scheduling**. HBLK/FEN is inference not causal proof.

The ordinary default is now the complete validated ACTIVE ROM, SHA-256
`6f2768f2…2523900`; a clean build reproduces it byte-for-byte. Mode 1 and the relay are
unreachable. The historical VR60-011 live/control builds remain source-reproducible through the
legacy target at `14632a…b93183` / `6a4c89…17672`. Evidence is archived at
[analysis/evidence/vr60-q020-mode0-gate](analysis/evidence/vr60-q020-mode0-gate/README.md).
Claims are limited to PicoDrive exact 320B mode0 transport + exact gameplay/state/terminal
chronology in fresh eligible lifecycles; this is not a real-hardware, authority-transfer,
cadence, FPS, or CPU-budget result.

**Q-020 mode 1 passed its isolated validation stage on 2026-08-11.** The fresh
ACTIVE/STAGE-CONTROL pair uses two Master CMD interrupt edges and makes zero COMM0-COMM7
accesses. The fail-closed Gate-B archive proves six repeated 64-byte
`$FF6B00 -> $0600F30C` transfers per ACTIVE normal run, eight FULL-checked groups of four FIFO
words, exact DMAC0 arm/DMAOR synchronization, terminal TE read-1/write-0 acknowledgement and
re-arm, CMD clear/readback, and exact interrupt-mask restoration. Both CONTROL repeats have zero
transport. The ACTIVE/CONTROL/ISR SHA-256 values are `96365860…ff4470`,
`39177456…34e9fd`, and `6316a0d2…146916`; the ordinary mode-0 default remains byte-identical at
`6f2768f2…2523900`.

Eight route captures passed. Normal entry reaches the 1P hook and mode-1 producer. The
name-entry fixture is explicitly seeded/non-organic; source tracing proved that the stock
`C80E.bit3` route correctly installs replay `$00885618`, so it performs no racing-hook transport
in either arm. Safe-boundary VRES at frame 1241 passes stock delegation and init-count `1 -> 3`.
Reset at the busy-Slave frame-1280 boundary fails identically in ACTIVE, CONTROL, and the
accepted default under PicoDrive; that triad is retained as non-acceptance diagnostic evidence,
not whitelisted. Arbitrary/busy-Slave VRES therefore remains unproven.

The static pair, raw 47-artifact capture, archived validator result, lifecycle reference, and
busy-reset diagnostic are hash-bound by one composition manifest. A fresh Auditor approved the
result after clean builds, runtime-tool reproduction, schema/validator checks, and 36 focused
adversarial tests. Evidence and reproduction are recorded at
[analysis/evidence/vr60-q020-mode1-cmdint-gate](analysis/evidence/vr60-q020-mode1-cmdint-gate/README.md).
This is an isolated PicoDrive validation-stage result, not mode-1 promotion, organic name-entry
gameplay, arbitrary-reset coverage, SH2 gameplay authority, or real-hardware proof.

**Q-021 mode 2 passed its isolated validation stage on 2026-08-12.** The source-built
ACTIVE/STAGE-CONTROL pair keeps the ordinary mode-0 default and all three accepted mode-1
identities byte-exact. Its zero-COMM, two-CMD-edge DREQ transaction carries the complete
15-record AI table: 3,840 bytes from `$FF9100-$FF9FFF`, identically staged at
`$FF6B40-$FF7A3F`, to physical SDRAM `$06010000-$06010EFF`. Both ACTIVE normal repeats prove
full source/FIFO/destination equality at the first post-transfer boundary: 1,920 FIFO words in
480 FULL-checked groups of four, terminal DAR `$06010F00`, TCR0 zero, TE read-1/write-0
acknowledgement, exact CMD clear/readback, and balanced setup/completion counts. Both controls
stage the same bytes and perform zero transport. All seeded name/replay captures correctly
perform zero racing-hook transport, and only the predeclared frame-1241 stock-safe VRES boundary
is accepted.

The ACTIVE/CONTROL/ISR SHA-256 values are `96d79e3f…ee276`, `da5ce4ec…309b8`, and
`b7fc5726…aaaa7`. The full composed gate, nested accepted mode-1 gate, and 14 focused adversarial
tests passed; a fresh Auditor approved the exact boundary. `$06010000` is the stock Slave R15
boundary: stacks grow downward below it while this payload grows upward, and the same capture
records Slave R15 exactly at the boundary. Later execution mutates the destination through an
unidentified writer, so this result proves only the completed first-boundary transport. It does
**not** establish persistent allocation, later-frame ownership, a renderer/SH2 consumer,
promotion, organic name-entry gameplay, arbitrary reset, real hardware, authority transfer,
cadence, FPS, or CPU budget. Evidence is archived at
[analysis/evidence/vr60-q021-mode2-cmdint-gate](analysis/evidence/vr60-q021-mode2-cmdint-gate/README.md).

**VR60-011 passed on 2026-07-25.** The reviewed hook-bypass control completed three distinct,
predeclared timed-race lifecycles under normal SH2 DRC execution. After the fixed 360-frame warmup,
Big Forest, Bay Bridge, and Acropolis contributed 10,906, 9,263, and 10,968 active frames:
31,137 aggregate frames, with a 10,968-frame longest span. Every exact state-write, caller,
Master/Slave cycle, framebuffer, COMM2/COMM7, timeout, display-chain, and results-scene check
passed independently. Two fresh replays per fixture produced byte-identical frame, watch, caller,
and write traces. The passing raw evidence is archived at
[analysis/evidence/vr60-011-lifecycle-suite](analysis/evidence/vr60-011-lifecycle-suite/README.md).
The unchanged continuous VR60-010 route remains available as a stronger optional shape, but it is
no longer the baseline blocker.

**VR60-002 is complete:** the canonical libretro/PicoDrive frontend now has a real-ROM debugger
whose CPU/game-memory inspection remains read-only. It advances frames, reads Master/Slave SH2
registers, reads 68K or SH2 memory, and saves/loads matching libretro states. Its tracked smoke
script reached non-zero live SH2 state after 120 frames; the old `_archive/pdcore` stub remains
retired because its ROM loader is still `Not implemented`.

**VR60-003 is complete:** debugger mode now has explicit `joypad` control and exact per-frame
input recording. A tracked real-core integration test recorded six varying non-zero masks across
frames `0..599`, replayed the CSV through `VRD_INPUT_SCRIPT`, and captured the same bytes. Replay
exhaustion fails before advancing, and partial/error recordings cannot masquerade as complete
fixtures.

**VR60-004 is complete:** `make control-rom` preserves the historical pre-promotion live build
through a source-built legacy target and assembles a second ROM from the same source with the
original two-JSR hook bypass. The validator records zero differences outside `$4D62-$4D69`.
Historical live SHA-256 is `14632a…b93183`; control SHA-256 is `6a4c89…17672`; the full
evidence is tracked in
`tools/libretro-profiling/control_rom_pair.json`. No ROM was raw-patched.

**VR60-005 is complete:** the fresh state
`/home/matias/.picodrive/mds/vr60_control_bypass.mds` has SHA-256
`16a007b460f8f568615e7f6c13a3d22f06d82a5acbfa8011e23929f8861eb1cb`, is not the blocked
fixture, and loads at `$FF0002 = $00884CBC`. A zero-warmup diagnostic exposed one initial
199-frame COMM0_HI non-zero interval. Keeping every reviewed threshold fixed but excluding a
fixed 360-frame fixture warmup, the next 1,800 frames met every liveness criterion: state stall 1;
450 exact hook hits with maximum gap 4; 1,039 framebuffer hashes with maximum stall 1; COMM0,
COMM2, and COMM7 maximum non-zero runs 3, 2, and 0; and useful work on both SH2s. The run failed
only because short diagnostics can never qualify as a control. This operationally qualifies the
fixture for bounded diagnostics; VR60-009 later proved that it expires into results too early for
the full control. It does not establish the root cause or generic semantics of the initial cmd
`$02`/COMM0 interval.

**VR60-006 is complete:**
`tools/libretro-profiling/fixtures/vr60_006_control_replay.csv` was recorded through the real
frontend from the VR60-005 state with the same held-A (`0x0100`) recipe. It is 227,581 bytes and
has SHA-256 `07e71d174468de98f3327efdfd70116ae92500add08911b376aaa40b12994ab5`.
Its exact header is `frame,mask`; its 18,360 data rows are contiguous and ordered `0..18359`.
The validator parser accepted it, and a complete `VRD_INPUT_SCRIPT` replay re-recorded the same
18,360 rows byte-for-byte with the same hash. This proves deterministic capture/replay, not
five-minute gameplay liveness.

**VR60-007 is complete:** the exact first 2,160 rows of VR60-006, SHA-256
`d71ac7f484b7ed15978425b3f7ab18256a2a2860918dd5060f623cb8d244a87a`, drove a fixed
360-frame warmup plus 1,800-frame preflight. All ten 180-frame windows stayed in the full 1P scene
and visited states `$0000/$0004/$0008/$000C` in order. The validation window recorded 450 exact
hook hits (maximum gap 4), 1,039 unique framebuffer hashes (maximum stall 1), COMM0/COMM2/COMM7
maximum non-zero runs 3/2/0, and useful work from both SH2s in every window. The trace completed 2,160
frames with 539 hits and zero drops. Exit status was the required 1, with `short_control_window`
as the only finding; this is a successful bounded preflight, not a control PASS.

**VR60-008's continuous route remains blocked by VR60-010:** the unchanged control ROM, live reference, VR60-005
state, and complete VR60-006 replay ran with the fixed 360-frame warmup and all 18,000 validation
frames, without a diagnostic, analysis, threshold, policy, or input override. The frontend and
both traces completed, but the validator exited 1 with 300 findings. VR60-009 reclassified the
apparent frame-4536 state skip as two legitimate writes within one sampled frame and the
frame-5128 scene change as the
intentional timeout/results transition. Later COMM, hook, framebuffer, and Slave-SH2 stalls are
out-of-scene observations, not normal-1P defects. The validator correctly rejects the fixture
because it does not remain in `$00884CBC` for the required window. The complete original output is
in the tracked [VR60-008 evidence archive](analysis/evidence/vr60-008-full-control/README.md), whose
deterministic `artifacts.tar.gz` SHA-256 is
`8bd15a1836686d9fcd9e027e2991bcc14ee794a1337fc6ff3f375ba5c9ef00b3`. Within it, `run.json`
SHA-256 is
`361104d02e876e2dff7c69aeb980f06e196d0c63b6e9097dc22e8c82e5794cca` and `result.json`
SHA-256 is `bcdaf92a44749a3ade515d7c4ae052ecbb89a96226ecbeaaa3e89563ef02d991`.

**VR60-009 is complete:** a nullable FAME instruction-start hook now gives the diagnostic write
tracer the exact pre-fetch 68K PC without changing normal execution batches. Its focused
byte/word/long tests pass, and a 5,160-frame active-trace replay byte-matches the trace-disabled
control. At frame 4536, PC `$884CF2` writes `$C87E` `$0000 -> $0004` and PC `$884D0C` writes
`$0004 -> $0008`; no state handler is skipped. The timed-race counter has expired and the display
controller advances through `$C07C = $14/$18/$1C/$20/$24/$28/$2C/$30`. At frame 5128, state 12
at PC `$8843D0` intentionally writes `$FF0002` `$00884CBC -> $0088FB98`. The complete trace and
finish classification are preserved in
[the VR60-009 evidence archive](analysis/evidence/vr60-009-write-trace/README.md).

The optional continuous-control alternative remains **VR60-010**: replace the bounded timed-race fixture.
Capture a new
normal-1P savestate and deterministic input with enough remaining race time, or an equivalent
repeatable driving recipe, to remain in `$FF0002 = $00884CBC` for all 360 warmup plus 18,000
validation frames. Then run the unchanged full validator. Do not loosen scene invariance, accept
post-race output, or change policy/thresholds. End-of-frame state samples must not be described as
exact write chronology. Any sampling-safe validator-policy change, if needed, belongs in a
separate later reviewed issue, not VR60-010, and must preserve fail-closed acceptance.

**VR60-010 is paused as an optional stronger control shape:** visual input capture has a reviewed bridge into the canonical
headless frontend. `retroarch_replay_to_csv.py` accepts only the exact RetroArch 1.22.2 v2 event
shape used by this capture path, rejects checkpoints/keyboard or ambiguous controller events,
requires the requested frame count and exact EOF, verifies the replay's content CRC32 against the
exact control ROM, and binds the replay, raw state, ROM, and CSV hashes in a new-file-only
manifest. A real 899-frame replay (SHA-256 `665d710f…f1724`)
converted to 899 ordered rows (SHA-256 `6c51ad27…cf08`); replaying those rows from the same raw
state through `profiling_frontend` re-recorded byte-identical CSV. This proves the capture bridge,
not gameplay durability.

The first replacement state attempt is ineligible: it was saved 32 seconds into Big Forest with
`$C050 = $0035`. Its 4,680-frame visual-input preflight left `$00884CBC` at frame 3984 and failed
the unchanged validator, as expected. A second setup attempt produced no state.

A new 3,526-frame RetroArch v2 capture (replay SHA-256 `32246bf7…a91bc0`) from slot 0 converted
to canonical CSV (SHA-256 `393b6f85…f23481`) against the exact control-ROM CRC32. RetroArch's
`RASTATE` wrapper was not passed to the core; its exact `MEM ` payload (SHA-256
`c74277f2…a06993`) was preserved as the raw source state. Its tested 3,526-frame replay remained
in `$00884CBC`, but the initial COMM0_HI interval lasted through frame 896. Replaying the same
input under the validator's PC/interpreter configuration, advancing through post-frame sample
897, and saving after exactly 898 frames produced raw state SHA-256 `c6640c78…fd5216`. The next
2,160 resolved masks were reindexed to frame 0 (SHA-256 `d0d2d482…1856ad`) and re-recorded
byte-for-byte from that state.

The unchanged 360-warmup + 1,800-frame validator then failed only with the mandatory
`short_control_window` finding. Its functional metrics were: state stall 1; ten complete state
windows; 450 exact hook hits with maximum gap 4; 456 framebuffer hashes with maximum stall 1;
and COMM0/COMM2/COMM7 maximum non-zero runs 3/2/0. This qualifies the derived state/input for
bounded diagnostics only. A DRC-derived state at the same nominal frame was rejected because it
did not reproduce the validator's interpreter trajectory; fixture derivation must preserve the
acceptance execution mode.

No replacement artifact has been promoted or tracked. If the optional VR60-010 route resumes, its
next step is a full 18,360-frame visual input capture from the exact interpreter-derived state,
followed by conversion, byte-replay, and the unchanged full validator. The input must keep the
timed race in normal 1P for all 100 validation windows. Any `RASTATE` wrapper used to load the
derived state in RetroArch must extract to a `MEM ` payload byte-identical to
`c6640c78…fd5216`.

**VR60-011 provides the accepted lifecycle-aware control policy; it does not change
VR60-010.** `validate_1p_lifecycle_suite.py` captures fresh, complete timeout/results
lifecycles and aggregate only immutable raw artifacts described by
`vr60_lifecycle_suite.schema.json`. A qualifying suite needs at least three distinct lifecycles,
at least 1,800 active frames in each, at least one 3,960-frame contiguous active span, and at
least 18,000 aggregate active frames after the fixed 360-frame warmup. Every aligned 180-frame
window, an overlapping final 180-frame window, and any substantial final partial tail are checked
individually; a bad lifecycle contributes zero aggregate coverage.

The counted active epoch ends at the predeclared first exact tracer PC `$006C38` write of
`$C07C = $0014`, not at the later results-scene write. Complete lifecycle classification then
requires predeclared terminal/results frames, `$C050 = $FFFF -> $0000`, zero lap-completion flags,
and exact word-write tuples `$0000->$0014` at `$006C38`, then the `$14/$18/$1C/$20/$24/$28/$2C/$30`
chain at `$88427A/$8842CE/$884322/$884336/$884384/$884398/$8843CA`. The initial zero is
confirmed by the archived VR60-009 watch samples at frames 4533/4534; `$C30E`, not `$C07C`,
is the field that changes `$10->$11`. `$006C38` is the source/file offset and runtime PC through
the low cartridge-ROM alias; its high 68K mapping is `$00886C38`. PC `$8843D0` must then install
`$FF0002 = $0088FB98`. ROM, profiler tools, state, input, source capture, the exact
`control_fixtures.json` identity/matched entry, run metadata, and every raw artifact are
hash-pinned. Blacklisted states, duplicate identities, malformed/incomplete/extended traces,
unknown writers, broken old/new chains, diagnostic mode, or self-asserted summaries fail closed.
All 43 focused lifecycle-policy tests pass; the 60-test combined validator/tracer set is green.
The canonical core attests DRC enabled, PC profiling absent, normal 68K batching, one composed
instruction hook, and uncapped caller capture. It validates exact `$C87E` write cycles instead of
sampled state aliases. Slave executed cycles must be non-zero on every active frame. Master
executed cycles must be non-zero in every reviewed window/tail; an isolated Master-zero frame is
accepted only while the exact ordered cycle continues, because a completed Master can
legitimately idle in PicoDrive's COMM poll state. Sampled COMM0 longest runs remain informational
because `$000C->$0000` is the fresh Master completion witness.

**Q-023 passed its static-only validation stage on 2026-08-12.** The source-built ACTIVE ROM
changes only file `$301638` (`$2200BC00 -> $2600BC00`) inside the dormant 428-byte cmd `$3F`
handler. STAGE-CONTROL remains byte-identical to the accepted ordinary default. The `$D449`
load, its sole aligned literal ownership, the cmd `$3F` jump, and every accepted mode-1/mode-2
identity remain pinned. The manifest deliberately records `static_eligible: true` but
`eligible: false`, `promotable: false`, and `cmd3f_enabled: false`; this is not runtime evidence.

**Q-026 passed its bounded direct-CMDINT validation stage on 2026-08-12.** The isolated
ACTIVE/STAGE-CONTROL pair differs only at the exact eight-byte CMD edge and preserves the
ordinary/Q-020/Q-021/Q-023 identities. Two trustworthy normal-1P repeats per arm prove one
exact 320-byte mode-0 seed in both arms, one player-physics CMD entry/completion in ACTIVE and
zero in CONTROL, allowed-only SDRAM/stack writes, preserved entity fields `+$CE/+$D2/+$D6/+$DA`,
and pair/repeat-equivalent scene/state/caller/framebuffer/dual-SH2 state. At the exact ACTIVE
edge, COMM1/2/7 are unchanged (`0101/003A/0000`) and COMM2_HI is zero. The retained failed pilot
disproved startup-canary persistence; the approved admission-local write/read and post-return
check pass. Evidence is at
[analysis/evidence/vr60-q026-player-cmdint-gate](analysis/evidence/vr60-q026-player-cmdint-gate/README.md).
This is not cmd `$3F` shadow execution, collision/equivalence, a bridge, authority transfer,
cadence/scaling, real-hardware, CPU-budget, or FPS proof.

**Q-027 passed its isolated validation stage on 2026-08-13.** The isolated
ACTIVE/STAGE-CONTROL pair uses only Master-owned COMM0, two CMD edges, and a parked stock Master
dispatcher. ACTIVE reaches the real stock table `$3F` target `$02301500`, runs the specialized
player-only handler from the accepted 320-byte mode-0 seed, and writes the fixed proof mailbox at
`$2600BC00`; CONTROL performs no table/handler/player work. Both arms preserve COMM1-7 and the
68000 remains authoritative. The fresh interpreter and normal-DRC archives each contain two
repeats per arm. Interpreter `T_I=1264` retains one exact displayed CRC mismatch at `T_I+2`
(`344A67A6/D08BAC75`), resumes CRC equality at `T_I+3`, and resumes full-profile equality at
`T_I+6`. DRC `T_D=1262` has no CRC mismatch and resumes full-profile equality at `T_D+1`.
All exact protocol/context/stack/mailbox/player/write/chronology predicates and 45 runtime
mutations pass. A fresh completed-diff Auditor reproduced both build targets, all 23 test
methods, the eight-run capture contract, exact identities, and the sole two-byte pair delta.
Evidence is at
[analysis/evidence/vr60-q027-cmd3f-transport-gate](analysis/evidence/vr60-q027-cmd3f-transport-gate/README.md).
This does not validate the legacy shared-lane parameters, render equivalence, a bridge,
collision, authority, cadence, real hardware, CPU budget, or FPS, and cannot promote cmd `$3F`.

**Q-028 status: BLOCKED / INCONCLUSIVE_ENGINE_SCHEDULE.** The prior
`INCONCLUSIVE_COMPOSITE` acceptance is retracted: it was based on interpreter-only completion despite the
approved requirement for two uninterrupted normal-DRC repeats of every A/B/C
BASELINE/CONTROL/ACTIVE arm. Existing interpreter and DRC-A outputs are diagnostic only and establish no
accepted family result. B/C normal-DRC evidence is absent. No exact-index, bridge, authority, cadence,
CPU-budget, FPS, host-presentation, or real-hardware claim is accepted. Q-028 remains the active gate until
a separately audited immutable DRC schedule, fresh two-engine recapture, complete retained raw evidence,
and the repaired fail-closed mutation matrix pass a fresh completed-diff audit.

The active work item was the separately audited Q-028 v3-v7 repair and fresh two-engine
recapture. **Under the 2026-10-21 pivot this is deferred indefinitely (decision D-2):** the
campaign served the authority bridge, which the pivot cancels. The repaired
observer/ledger/validator tooling stays in the tree, debugged, for reuse.

The archived VR60-011 suite satisfies this prerequisite with the VR60 hook bypassed:

1. It enters the intended 1P scene (`$FF0002 = $00884CBC`).
2. `$C87E` continues cycling through the expected state sequence for the entire measurement window, including multiple laps or an equivalently long stress run.
3. `VRD_CALLER_TRACE` confirms the intended state-8 hook continues to execute.
4. Framebuffer hashes continue changing where gameplay should change; they are corroborating evidence, not the sole liveness test.
5. COMM watches use SH2 cache-through addresses (`$20004020` and related offsets), because the profiler routes watched addresses at or above `$400000` through the SH2 memory bus.

After that baseline exists, follow the staged milestones of Roadmap v2 (2026-10-21 pivot) in
[VR60_ROADMAP.md](VR60_ROADMAP.md):

1. **M0** — re-baseline the branch: stock-loop ordinary default (hook bypassed, decision D-1),
   commit the v2 `cmd $3E` handler and doc corrections, record the new ordinary-ROM hash.
2. **M1** — measure one picture end to end with the timing core: per-CPU per-stage costs,
   68K per-state costs, cadence from video, slack map against the 16.7 ms frame.
3. **M2** — interpolated re-render prototype (camera lerp between existing snapshots,
   delivered via the existing DREQ path), with logic chronology unchanged.
4. **M3** — steady 30 FPS acceptance gate across the VR60-011 lifecycles.
5. **M4** — the 60 FPS campaign (draw less, Master/Slave pipelining, optional entity
   interpolation via a bounded Q-029-lite probe).
6. **M5** — durability and closure (multi-lap gates, replay/attract untouched, PAL note,
   real-hardware risk register).

## Definition of “60 FPS achieved” (v2, 2026-10-21)

The project is complete only when a reproducible 1P run demonstrates all of the following:

- 60 distinct, correctly ordered displayed pictures per second under normal NTSC timing,
  counted from captured video output (distinct pictures, not flips or interrupts);
- game logic, controller response at the logic tick, physics, AI, collision, timers, audio
  cues, and race progression remain exactly equivalent in real time to the control ROM —
  the logic tick stays at the original ~20 Hz (one step per three vertical blanks);
- interpolated values influence rendering only — they never feed back into game state;
- no COMM deadlock, stale descriptor read, cache-alias error, or scene-specific fallback over
  an extended run;
- the exact ROM, fixture/input sequence, profiler command, watched state, and video evidence
  are recorded and reproducible.

The prior definition (game logic itself advancing at 60 Hz) is retired with the 2026-10-21
pivot; its history is preserved in VR60_ROADMAP.md.

## Evidence trail

- `VR60_ROADMAP.md` — active plan, questions, risks, and decision log
- `analysis/VR60_DISPATCHER_ROUTING.md` — 1P/2P dispatcher routing correction
- `analysis/VR60_PHASE1_CMD3E_ACK_HANG.md` §§20–22 — exact hook trace and invalid-savestate retraction
- `analysis/VR60_PHASE5F1B_PROBE_DIAGNOSIS.md` — C128/C178/C254 renderer inputs
- `analysis/VR60_PHASE5F_SCOPING.md` — authority/bridge problem, read with its current correction banner
- `analysis/evidence/vr60-009-write-trace/README.md` — exact state/scene writers, timed-finish classification, and fixture remedy
- `analysis/evidence/vr60-q020-mode1-cmdint-gate/README.md` — isolated mode-1 CMDINT/DREQ gate
- `analysis/evidence/vr60-q021-mode2-cmdint-gate/README.md` — isolated first-boundary mode-2 transport gate and limitations
- `analysis/evidence/vr60-q023-mailbox-correction/README.md` — inactive, source-built cmd `$3F` mailbox correction
- `analysis/evidence/vr60-q026-player-cmdint-gate/README.md` — bounded direct player-physics CMDINT precursor
- `analysis/evidence/vr60-q027-cmd3f-transport-gate/README.md` — bounded COMM0/stock-table `$3F` player-shadow candidate gate
- `tools/libretro-profiling/retroarch_replay_to_csv.py` — fail-closed visual replay to canonical input bridge
- `tools/libretro-profiling/VRD_PROFILING.md` — measurement procedure and validity gates

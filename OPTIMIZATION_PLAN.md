# Virtua Racing 32X — Optimization Strategy

> **HISTORICAL STRATEGY — SUPERSEDED 2026-07-21.** This March plan predates the
> 1P/2P dispatcher-routing correction and the invalid-savestate discovery. Its “40 FPS
> achieved” and “one blocker” conclusions are not current 1P acceptance results. Use
> [`VR60_STATUS.md`](VR60_STATUS.md) and [`VR60_ROADMAP.md`](VR60_ROADMAP.md) for current work.

**Version:** v12.0 (documentation remediation complete — 60 FPS blockers identified)
**Last Updated:** March 15, 2026
**Baseline:** ~40 FPS (2 frame swaps per 3 TV frames, camera interpolation)
**Primary Target:** 60 FPS (3 frame swaps per 3 TV frames)
**Approach:** Fixed 20 FPS game tick + variable-rate rendering via camera interpolation

---

## Ground Truth (March 2026)

### Historical 40 FPS Camera-Interpolation Claim (A-1)

The frame rate bottleneck was bypassed by **decoupling display from game logic**. Instead of reducing SH2 workload (the v10.0 strategy), the 68K now triggers 2 SH2 renders per game frame with interpolated camera parameters. Game logic stays at 20 FPS; only the display runs faster.

**Key insight (revised):** 68K pipeline restructuring CAN improve FPS — the v10.0 claim "68K optimizations just increase STOP time" was wrong. By adding block copies + frame swap in state 4, the 68K drives 2 display updates per game frame without any SH2 workload reduction.

### CPU Utilization (40 FPS, March 2026)

| CPU | 40 FPS Avg | 20 FPS Baseline | Delta | Notes |
|-----|-----------|-----------------|-------|-------|
| **68K** | 127,986 | 127,987 | -1 | Negligible change — overhead absorbed by idle time |
| Master SH2 | 127,061 | 125,175 | +1,886 | Command router + block copies. **Verified:** dispatch at $06000460, boots from $06000004 |
| **Slave SH2** | 299,926 | 301,047 | -1,121 | ALL 3D rendering via dispatch at $06000592. **THE bottleneck.** |

**SH2 budget:** 2 renders × ~300K = ~600K cycles / 1,149K budget (3 TV frames) = **52.2%** utilization. Ample headroom for a 3rd render (60 FPS target).

### How 40 FPS Works

```
State 0 (TV1): snapshot prev/curr camera → DMA camera N to SH2 → SH2 renders (A)
State 4 (TV2): block-copy A to FB → SWAP → interpolate → re-DMA → SH2 renders (B)
State 8 (TV3): block-copy B to FB → SWAP (existing mechanism)
Result: 2 swaps / 3 TV frames = 40 FPS display, 20 FPS game logic
```

**Implementation:** 192 bytes in `code_2200.asm` trampoline (24 bytes remaining). Hooks `state_disp_005020` (state 0) and `frame_update_orch_005070` (state 4). Commit `b6bd487`.

**What's unchanged:** ALL physics, timers, AI, collision, sound, replay, HUD. Game logic runs at exactly 20 FPS with original constants.

### Slave SH2 Hotspot Breakdown

| Function | % of Slave Frame | Cycles/Frame (est.) | Role |
|----------|-----------------|---------------------|------|
| Rasterization (total) | **52%** | ~154,000 | Pixel writes, edge walking |
| `coord_transform` (func_016) | **~12%** | ~47,200 | Pack X/Y coords — S-6 inlined at all 4 call sites (was 17%) |
| `frustum_cull_short` (func_023) | **12%** | ~35,600 | Per-polygon visibility dispatch |
| `span_filler_short` (func_034) | **8%** | ~24,000 | Edge interpolation |
| Everything else | ~11% | ~32,600 | Matrix multiply, display list, etc. |

**Key file:** `analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md`

### Dual Rendering Pipeline Discovery (March 2026)

The Slave SH2 runs TWO separate rendering pipelines:

**Pipeline 1 — On-Chip SRAM ($C0000000):** 1,748 bytes of rendering code copied to SH7604 on-chip SRAM at boot from SDRAM $0600254C. Completely self-contained (77 internal BSR calls, ZERO external SDRAM calls). Handles entity polygon rendering (36 entities/frame in 3 batches via $060024DC). Zero wait state, zero cache misses. **Cannot be further optimized.**

**Pipeline 2 — SDRAM Cache:** `main_coordinator_short` ($06003024) → `quad_batch_short` → `recursive_quad` → `frustum_cull` ($0600350A, 12%) → `coord_transform` ($06003368, 17%) → `render_quad_short` → `span_filler_short` (8%). Runs from SDRAM via instruction cache. **THIS is the optimization target (37% of Slave budget).**

`coord_transform` has 4 call sites: func_017 ($0600338C), func_018 alt ($060033F4), func_019 ($06003452), func_021 ($060034CA). Each redundantly loads base X/Y from context+$14/$18.

Full trace: [SH2_RENDERING_ARCHITECTURE.md](analysis/sh2-analysis/SH2_RENDERING_ARCHITECTURE.md)

### 68K Time Breakdown (PC Profiling, March 2026)

```
 51.89%  WRAM V-blank sync (STOP #$2300) — idle time
 10.52%  sh2_send_cmd COMM0_HI wait (14 calls/frame × ~940 cycles/call)
  2.37%  Menu tile copy (menu-only, not race-relevant)
  2.31%  Angle normalization/visibility checks
  1.91%  Physics integration
  1.34%  collision_avoidance_speed_calc
  0.99%  sine_cosine_quadrant_lookup
  0.97%  rotational_offset_calc
 ~27.7%  Everything else

Total: 248.1M cycles across 2400 frames (~103,375 cycles/frame)
Active work per TV frame: ~49,725 cycles (of ~128,000 budget)
```

### V-INT State Machine (Race Mode)

The main loop at $FF0000 iterates once per TV frame:
```
JSR [$FF0002]          ; call frame handler (self-modifying)
MOVE.W #state,$C87A    ; set V-INT dispatch state (self-modifying at $FF0008)
STOP #$2300            ; halt until V-INT
BRA.S loop
```

Race mode dispatchers use an **adaptive** jump table on `$C87E`:

| $C87E | Work Done | V-INT State | Purpose |
|-------|-----------|-------------|---------|
| 0 | VDP sync, sound, counter | $0010 (minimal) | Give SH2 render time |
| 4 | Sound, counter, COMM check | $0010 (minimal) | Give SH2 render time |
| **8** | **FULL game frame** (entities, physics, AI, rendering) | **$0054** (race render) | All game logic + send render commands |
| 12 | Minimal fallback | $0054 | Graceful degradation |
| 16 | Secondary dispatcher | $0020 | Extreme fallback |

**The adaptive mechanism:** V-INT state $0054 (`vdp_dma_frame_swap_037` at $001D0C) checks COMM1_LO bit 0:
- **COMM1 set** (SH2 done rendering) → reset $C87E to 0 + flip frame buffer → new game frame
- **COMM1 not set** (SH2 still rendering) → $C87E keeps incrementing → fallback handlers

This means: **frame rate = max(3, ceil(SH2_render_time / TV_frame_duration))**. States 0 and 4 provide SH2 with 2 extra TV frames to render.

**Key files:**
- `disasm/modules/68k/game/state/state_disp_004cb8.asm` — 1P race dispatcher (5-entry table)
- `disasm/modules/68k/game/render/vdp_dma_frame_swap_037.asm` — V-INT handler with COMM1 check
- `disasm/modules/68k/main-loop/vint_handler.asm` — V-INT dispatch (21+ entry table at $0016B2)
- `disasm/modules/68k/game/scene/game_frame_orch_013.asm` — full game frame orchestrator

### FPS Threshold Model (Revised)

The old model assumed 1 render per game frame. With camera interpolation, multiple renders per game frame are possible:

```
20 FPS:  1 render / 3 TV frames (original)
40 FPS:  2 renders / 3 TV frames (current — A-1 camera interpolation)
60 FPS:  3 renders / 3 TV frames (target — need block-copy+swap in state 0)
```

**SH2 budget for 60 FPS:** 3 × ~300K = ~900K / 1,149K = **78%** — tight but feasible (same as original 20 FPS single-render utilization).

**Key insight (revised):** Display FPS can exceed game logic FPS by adding block-copy + frame swap passes. One hardware constraint remains:
1. **FS writes outside VBlank are deferred** — frame buffer swaps MUST happen inside V-INT handlers, not in the main loop (hardware manual page 35)
2. ~~Re-DMA does not trigger SH2 re-render~~ — **RESOLVED:** Re-DMA DOES trigger re-render. Per-frame DMA uses cmd $02 (C8A8=$0102, scene orchestrator). The 40 FPS code proves this. See `SCENE_HANDLER_ARCHITECTURE.md` §5 and `VINT_HANDLER_ARCHITECTURE.md` §6 for R-002 design.

---

## Phase 1 — 40 FPS (Camera Interpolation Rendering) — DONE

**Achieved via Approach A:** Fixed 20 FPS game tick + variable-rate rendering. No SH2 workload reduction needed.

### S-1: Entity Visibility Culling — DEAD END

**Status: Investigated and abandoned (March 2026).** Four independent profiling tests confirmed zero impact on any CPU. The entity descriptors at `$0600C344` are unused during racing.

**Status breakdown:**

| Sub-phase | Status | What |
|-----------|--------|------|
| S-1a: 68K LOD distance culling | **REVERTED** (7d96cc2) | D5/D6 flags never read by SH2 during racing |
| S-1b: Visibility bitmask comms | **REVERTED** (bf7964a) | Bitmask + COMM $07 overhead removed (entity descriptors unused) |
| S-1c: SH2 descriptor patching | **DORMANT** | Handler at $3011A0 present but jump table restored to original |
| S-1d: Profile and verify impact | **DONE — ZERO IMPACT** | 4 tests: baseline, forced-cull, cache fix, entity-loop-skip — all identical cycles |
| S-1e: Threshold tuning | **CANCELLED** | No point tuning what has no effect |

**Why it failed:** The entity loop at `$06002C8C` (which checks descriptor flags at `$0600C344` with `MOV.W @(0,R14),R0 / CMP/EQ #0,R0 / BT .skip`) does **NOT execute during racing**. The entire call chain from Master cmd `$02` → scene orchestrator → entity loop callers is never triggered during autoplay race mode.

Racing uses the **Huffman renderer** at `$06004AD0` (Master cmd `$23`) and a completely different data structure at `$0600C800` (stride `$10`, byte flags, 32 entries) — not the entity descriptors at `$0600C344` (stride `$14`, word flags, 15 entries).

**Profiling evidence (4 tests, 2400-frame autoplay):**

| Test | Slave SH2 | Master SH2 | 68K |
|------|-----------|------------|-----|
| Baseline | 296,356 | 185,508 | 127,987 |
| Forced-cull (bitmask=$0000) | 296,355 | 185,511 | 127,987 |
| Cache fix + forced-cull | 296,355 | 185,511 | 127,987 |
| Entity loop force-skip | 296,355 | 185,511 | 127,987 |

**Architectural corrections discovered:**
- The PRIMARY dispatch loop at `$020460` is the **Master** SH2 (was incorrectly labeled Slave in earlier analysis)
- The Slave has a separate dispatch loop at `$020592` via hardware COMM2 (`$20004024`)
- The Slave is **NOT used for polygon rendering** — it handles palette, scene commands, and cmd_27 pixel ops
- 3D polygon rendering runs on the Master SH2

**Code status:** S-1a LOD culling REVERTED (distance checks removed, function stays relocated to code_1c200). S-1c bitmask builder REVERTED (orchestrator restored to pre-S-1c version, jump table $07 restored to $06000490). Handler at $3011A0 is dormant.

### S-4: Merge $C87E States 0+4 — REVERTED (2026-03-14)

**Concept:** Skip state 4 in race dispatchers (`ADDQ #4` → `ADDQ #8`) to achieve 2-TV-frame operation = 30 FPS. Mechanically worked — achieved 30 FPS immediately.

**Problem:** The game has no delta-time system. ALL timing (physics, timers, animations, collision, sound triggers, replay buffers) uses fixed per-frame constants designed for 20 FPS. At 30 FPS, everything runs 1.5× too fast. Compensating required scaling constants across 20+ files, creating a fragile equilibrium that kept breaking.

**What was attempted (March 12-14, 2026):**

1. **S-4 state merge** — `ADDQ #8` in 5 race dispatchers. Worked mechanically.
2. **S-4b constant scaling** — ×2/3 physics constants, ×1.5 timers, ×2/3 speed table across 10+ files. Created a coordinated equilibrium that was extremely sensitive — changing any one component broke the others.
3. **S-4c delta-time trampolines** — `delta_time_compute` + `scaled_pos_update` in code_2200 padding. Three iterations (÷3, then ÷2+bypass, then revised bypass) each fixed one problem but introduced another.

**Regressions that could not be fully resolved:**
- Collision physics broken (car crashes/flips after minor contact)
- Time bonus music missing at checkpoints
- Attract mode ends early (replay consumed 50% faster at 30 FPS)
- Menu animations affected by speed table changes
- Frame stuttering from delta-time scaling transitions
- Each fix introduced new regressions in a whack-a-mole pattern

**Why it failed:** The game's timing is deeply coupled across hundreds of code paths. Patching constants in isolation is fundamentally fragile — there's no single "speed multiplier" to adjust. Physics, collision response, sound triggers, replay systems, animation counters, and AI all have independent frame-rate assumptions baked into their constants.

**Lesson learned:** 30 FPS should come from **reducing SH2 workload** so the existing 3-TV-frame pipeline completes in 2 TV frames naturally, not from hacking the state machine to skip frames. The SH2 needs ~15% reduction to fit in 2 TV frames (current: ~2.35 TV frames of work). This is the Phase 2 strategy.

**All S-4/S-4b/S-4c code fully reverted.** Game is back to stable 20 FPS with original physics, collision, sound, and timing behavior. S-4 constant tables preserved in this section for reference if the approach is revisited with a proper delta-time engine.

<details>
<summary>S-4b constant reference (collapsed — for future reference only)</summary>

**Physics constants (race-only):**

| File | Original | S-4b (×2/3) | Purpose |
|------|----------|-------------|---------|
| `entity_speed_acceleration_and_braking.asm` | ±$0400 | ±$02AB | Speed delta clamp |
| `entity_force_integration_and_speed_calc.asm` | $71C0 | $4BD5 | Air resistance |
| `entity_force_integration_and_speed_calc.asm` | $0190 | $0258 (×1.5) | Force divisor |
| `speed_calculation.asm` | $0738 | $04D0 | Speed boost/frame |
| `race_entity_update_loop.asm` | $2000, $1800 | $1555, $1000 | Deceleration |
| `speed_interpolation.asm` | $0284 | $01AD | Smoothing multiplier |

**Timer values (×1.5):** Across `entity_speed_acceleration_and_braking`, `entity_force_integration_and_speed_calc`, `tire_screech_sound_trigger_053`, `object_timer_expire_speed_param_reset`, `scene_camera_init`, `effect_timer_mgmt`, `cascaded_frame_counter`, `ai_timer_inc`.

**Speed table:** 384 entries at $019DA4 in `code_18200.asm`, each multiplied by 2/3 (signed 16-bit).

</details>

### A-1: Camera Interpolation Rendering — DONE (b6bd487)

**What:** Snapshot prev/curr camera at game tick boundary. In state 4, send block copies of first render to framebuffer + swap, then average prev/curr camera, re-DMA to SH2 for second render. State 8's existing mechanism displays the second render.

**Code:** 192 bytes in `code_2200.asm` trampoline:
- `camera_snapshot_wrapper` (46B): wraps `mars_dma_xfer_vdp_fill`, captures camera state
- `camera_avg_and_redma` (38B): averages 8 camera words, re-DMAs to SH2
- `state4_epilogue` (102B): 2× `sh2_send_cmd` block copy + frame swap + interp call + state advance

**Hooks:** `state_disp_005020` (state 0 snapshot) + `frame_update_orch_005070` (state 4 epilogue). Other 4 race dispatchers NOT yet hooked.

### Phase 1 Summary

```
S-1 (entity culling)        ✗ DEAD END — entity descriptors unused during racing
S-4 (state merge)            ✗ REVERTED — fragile constant scaling
A-1 (camera interpolation)   ✓ DONE — 40 FPS with zero physics changes
→ NEXT: A-2 (60 FPS) — add 3rd render per game frame
```

---

## Phase 2 — SH2 Optimization (Headroom for 60 FPS)

**Purpose shifted:** 40 FPS was achieved WITHOUT SH2 optimization. SH2 reduction now provides headroom for 60 FPS (3 renders per 3 TV frames = 78% SH2 utilization target). Each percentage of SH2 reduction extends the margin for complex scenes that currently take longer than 1 TV frame.

**Architecture verified (March 2026):** Master SH2 = command router (0-36%), Slave SH2 = ALL 3D rendering (78%). The dual-SH2 split moves Pipeline 2's transform+cull work (29%) to Master, keeping rasterization on Slave.

### S-5: Behind-Camera Culling — RE-EVALUATED (March 16, 2026)

**Architecture now understood.** Handler $05 (`$06001924`, racing per-frame render) has **built-in visibility culling** via `$0600C0C8`/`$0600C0CA` — reads two words representing camera view range, skips the heavy render path if either is `$FFFF` or both are equal. This is the correct intervention point for S-5.

**Huffman renderer correction:** The decoder at `$06004AD0` reads from COMM4 (arbitrary address, NOT `$0600C800`) and writes decompressed data to `$0600C000`. The entity data structure at `$0600C800` (32 entries × 16B) is read by handler $04 (`$060012CC`, full scene rendering), not the Huffman path.

**Implementation direction:** Modify the 68K to write culling data to `$0600C0C8`/`$0600C0CA` based on camera position, leveraging handler $05's existing check. Alternatively, patch the entity table at `$0600C800` (byte flags at offset +0) to disable behind-camera entities before handler $04 processes them.

**Impact:** Potentially significant — if 30-50% of entities are behind camera, this directly reduces handler $05's 22-entity processing.

**Risk:** Medium. Requires understanding what values at `$0600C0C8`/`$0600C0CA` mean (camera frustum bounds?).

### S-6: SH2 coord_transform Inlining — DONE (2026-03-16)

**Update 2026-12-26:** Phase B (the quad block at `$301300`) was removed; only Phase A remains. The savings below are historical. See [KNOWN_ISSUES.md](KNOWN_ISSUES.md).

`coord_transform` was the #1 Slave SH2 hotspot at **17% of frame time** (34 bytes, called 4× per polygon from func_017, func_018 alt, func_019, func_021). Inlining at all 4 call sites eliminates BSR/RTS overhead (~6 cycles × 3,200 calls/frame = ~19,200 cycles).

**Implementation:** Two phases targeting the two types of call sites:

| Phase | Call sites | Approach | Expansion addr | Savings |
|-------|-----------|----------|----------------|---------|
| A | func_021 (standalone) | Trampoline at $0234C8 → expansion $3011E0 (96B) | $3011E0 | ~4,800 cyc |
| B | func_017-019 (state machine) | Full block relocation $02338A-$02349F → expansion $301300 (388B) | $301300 | ~14,400 cyc |

Phase B required: 278-byte state machine block copied to expansion ROM, coord_transform inlined at 3 BSR sites (16 words each), 8 BSR-to-func_020 converted to MOV.L+JSR (shared literal pool), 20 branch displacements recalculated, 6 JMP trampolines at original entry points.

**Savings achieved:** ~19,200 cycles/frame → **~5% of Slave budget** (coord_transform from ~17% to ~12%).

**Key insight:** func_017-019 are a tightly-coupled state machine with cross-function branching and delay slot sharing. Individual call site modification is infeasible — the entire block must be relocated together (documented in `analysis/optimization/COORD_TRANSFORM_INLINING_INFEASIBILITY.md`).

**Verification:** 3600-frame PicoDrive autoplay (menus + race mode), no crashes.

**Files:** `disasm/sh2/expansion/coord_transform_batched.inc` (relocated state machine), trampoline .asm files in `disasm/sh2/3d_engine/`, `disasm/sections/expansion_300000.asm`

### S-7: SH2 DMAC for Block Copies

The SH7604 has a 2-channel DMA controller (DMAC) that is **completely unused** by VRD. The current `cmd22_single_shot` does word-by-word CPU copies. Replacing this with DMAC-initiated transfers frees the Master SH2 CPU for other work.

**Implementation:**
1. Master receives cmd $22 params via COMM registers (as now)
2. Instead of CPU word-loop, configure DMAC channel 0: SAR0=source, DAR0=dest, TCR0=word count, CHCR0=auto-request + word-size + increment
3. DMAC transfers data while Master CPU continues to the next command

**Complication:** Framebuffer has $0200 stride between lines (not contiguous). Options:
- One DMAC transfer per line with interrupt-on-completion to advance DAR to next line
- For contiguous SDRAM-to-SDRAM copies, DMAC is ideal (no stride issue)

**Impact:** Frees Master SH2 CPU → enables S-8. May reduce 68K's 10.52% COMM wait (Master completes commands faster).

**Risk:** Medium-High. DMAC and CPU share the external bus (contention). DMAC writes bypass the cache (coherence). Framebuffer DRAM is 16-bit wide, limiting actual throughput.

**DMAC registers:** SAR0=$FFFFFF80, DAR0=$FFFFFF84, TCR0=$FFFFFF88, CHCR0=$FFFFFF8C, DMAOR=$FFFFFFB0.

**Dependency:** None (but enables S-8).

**Files:** `disasm/sh2/expansion/cmd22_single_shot.asm`, SH7604 DMAC docs in `docs/sh7604-hardware-manual.md`

### S-8: Master SH2 as Vertex Transform Coprocessor

With Master freed from block copies (S-7), redirect it to vertex transformation. Currently Master is 0-36% utilized while Slave spends 17% on `coord_transform` + time on `matrix_multiply`.

**Implementation:**
1. Master receives entity geometry pointers via a new command (or extended cmd $22)
2. Master runs `matrix_multiply` + `coord_transform` on vertex data, writes transformed coordinates to SDRAM output buffers
3. Slave reads pre-transformed vertices, skips its own transform stage, proceeds directly to frustum culling and rasterization
4. Pipeline overlap: Master transforms entity N+1's vertices while Slave rasterizes entity N

**Impact:** ~6-8% direct Slave reduction + pipeline overlap benefit. With batching (S-6), the combined vertex transform savings could reach 15-20%.

**Risk:** High. Requires new inter-SH2 synchronization (Master signals when transforms are ready). SDRAM data race hazards on output buffers. Multiple dc.w patches in the Slave rendering pipeline.

**Dependency:** S-7 (DMAC must handle copies so Master is available for compute).

### S-9: Frustum Pre-Culling on 68K — RE-EVALUATED (March 16, 2026)

**Architecture now understood.** Handler $05 already performs visibility culling via `$0600C0C8`/`$0600C0CA`. The entity data at `$0600C800` (32 entries × 16B, byte flags) is used by handler $04 for full scene rendering.

**Implementation direction:** 68K computes coarse per-entity frustum test, writes results to entity flags at `$0600C800` offset +0 (zero = skip). Handler $04 reads these flags — entities with flag=0 are skipped in the entity loop.

**Impact:** Up to 30-50% entity reduction → proportional savings in handler $04/05 processing time.

**Risk:** Medium. Must verify that `$0600C800` flags are not overwritten by other handlers between 68K write and handler $04 read. The Huffman decoder writes to `$0600C000` (separate region), so no aliasing risk there.

**Dependency:** None — architecture fully understood.

### S-2: Reduce sh2_send_cmd Call Count (unchanged from v8.0)

Currently 14 `sh2_send_cmd` calls per frame. Some may be combinable (adjacent memory regions → single larger copy). Fewer calls → less Master SH2 dispatch overhead → less 68K COMM wait.

**Risk:** Low.

### Phase 2 Dependency Map

```
S-5 (behind-camera cull)     — NEEDS RE-EVALUATION (S-1 data structures unused)
S-6 (coord_transform inline)  — Phase A only (Phase B removed 2026-12-26)
S-7 (DMAC block copies)      → S-8 (Master vertex transform)
S-9 (frustum pre-cull)       — NEEDS RE-EVALUATION (must target correct rendering path)
S-2 (reduce cmd count)       — independent
NEW: Huffman renderer analysis — required to unlock S-5/S-9 alternatives
```

---

## Phase 3 — 60 FPS (A-2: BLOCKED — P0 Priority)

**Status:** BLOCKED — P0 priority. These two hardware constraints must be resolved before any other optimization work.

### A-2: 60 FPS Rendering — Blockers

**Blocker 1: FS swap deferred to VBlank — SOLVABLE (March 2026 research)**

Per the corrected 32X Hardware Manual (page 35): writing the FS bit during active display is deferred to the next VBlank. Our inline `bchg #0,$A1518B` in state 4's main loop writes during active display — the swap is queued to the same VBlank where state 8's V-INT handler does its own swap. Two swaps at the same VBlank cancel out.

**Solution (researched March 16):** V-INT handlers execute during VBlank, so FS writes inside them take effect immediately. Create a "swap-only" V-INT handler (~50 bytes) that toggles FS and `$C80C` without resetting `$C87E` or checking COMM1. Hook it into the V-INT jump table as a repurposed/new state. The 68K main loop writes a V-INT state to `$FF0008` each frame — writing different states during game states 0 and 4 gives one FS swap per TV frame = 3 swaps per game frame = 60 FPS.

**~~Blocker 2: Re-DMA does not trigger SH2 re-render~~ — RESOLVED (misdiagnosis)**

**March 16 finding:** This was a misdiagnosis. The working 40 FPS code (A-1, commit b6bd487) calls `mars_dma_xfer_vdp_fill` TWICE per game frame — once in state 0 (`camera_snapshot_wrapper`) and once in state 4 (`camera_avg_and_redma`). Both calls go through the same COMM0 + FIFO path and both trigger SH2 renders. The second render produces the interpolated camera frame that state 8 displays.

The original "zero visual effect" observation came from the **buggy WIP module** (`camera_interpolation_60fps.asm`) which has 3 known bugs: BSR.W displacement error, wrong source address (`$06030000` instead of proper re-DMA), and state 0 code that breaks the 40 FPS path.

**SH2 handler architecture (disassembled March 16):**
- **Cmd $03 (`$06000CC4`, racing per-frame):** Lightweight trigger — clears ~82KB of render buffers via `$06004300`, writes state flags to `$0600F208`, tail-jumps to completion handler `$060043FC` (clears COMM0_HI, sets COMM1_LO bit 0).
- **Cmd $01 (`$060008A0`, scene init):** Full orchestrator — 10 subroutine calls including DMAC setup (`$06004448`), Pipeline 1 SRAM copy (`$0600252C`), entity loop (`$060024DC`), main coordinator (`$060032D4`), completion signal.
- **DMAC auto-drain:** Configured once during scene init (SAR0=FIFO `$20004012`, CHCR0=`$44E1`). Subsequent FIFO writes from per-frame DMA are drained automatically.

**Only Blocker 1 (FS swap timing) remains for A-2.**

**A-2 WIP module bugs (camera_interpolation_60fps.asm):** The untracked WIP module has 3 known bugs that must be fixed before resuming A-2 work: (1) BSR.W displacement bug on line 123 (vasm +2 error). (2) Diagnostic garbage block-copy left in camera_avg_and_redma_60fps (sends from $06030000 instead of re-DMA). (3) state0_60fps adds block-copy + swap in state 0 that breaks the verified 40 FPS path.

### What IS Working (A-1, 40 FPS)

The block-copy + frame swap infrastructure is functional. State 4 copies rendered SDRAM content to the framebuffer and the game displays at a stable ~40 FPS (confirmed smooth by visual testing). The camera snapshot + averaging pipeline works. Code relocated to `code_1c200.asm` expansion area with 7,936 bytes available.

### Code Space: SOLVED

All interpolation code relocated from the 210-byte trampoline to `code_1c200.asm` ($01C300+). Trampoline in `code_2200.asm` reduced to thin JMP relays (18 bytes used, 198 bytes free).

### Architectural Changes (for future optimization beyond A-2)

### C-1: Double-Buffered Command Lists

Currently the 68K and SH2 operate on the same data buffers synchronously. Frame N+1 cannot begin until frame N's SH2 work is complete because the 68K would overwrite the buffers.

**Implementation:** Allocate two copies of the SDRAM entity descriptor area (~15 entities × 20 bytes = 300 bytes × 2 = 600 bytes). 68K writes to buffer A while SH2 renders buffer B. At frame boundary, swap buffer indices. Requires:
1. SH2 rendering context pointers updated per-frame to point at the correct buffer
2. 68K entity data writes must be consistent within each buffer
3. Frame swap includes buffer swap logic

**Impact:** Enables true frame N/N+1 pipeline overlap — 68K and SH2 work on different frames simultaneously.

**Risk:** High. Buffer management complexity, data consistency guarantees.

### C-2: Adaptive Frame Time Control

Replace the rigid $C87E state machine cycling with dynamic SH2-completion-driven frame starts. When V-INT detects COMM1_LO bit 0 (SH2 done), immediately begin the next game frame instead of waiting for the state machine to cycle through states 0/4/8.

**Impact:** Reduces frame time variability. If SH2 finishes in 1.5 TV frames, the game can start the next frame 0.5 TV frames earlier.

**Risk:** Medium. Sound driver timing, animation frame rates, and physics integration all assume a fixed relationship between TV frames and game frames. Variable frame rates may cause physics speed changes (needs delta-time integration).

**Dependency:** Phase 1 and Phase 2 complete.

### C-3: Entity Tick-Rate Reduction

Far entities (LOD-culled, invisible to SH2) still receive full 68K physics/AI/collision updates every game frame. For entities beyond 2× the LOD threshold, update every 2nd frame. Beyond 4×, every 4th frame.

**Implementation:** In `entity_render_pipeline_with_2_player_dispatch`, add per-entity frame counter check. Use entity index modulo + global frame counter to skip updates. Interpolate positions when entities re-enter LOD range.

**Impact:** Reduces 68K compute (~20-30% for far entities) and SDRAM write traffic. No direct FPS impact (far entities already culled visually), but reduces bus contention for SH2.

**Risk:** Low. Distant entity position lag is not noticeable. Interpolation smooths LOD boundary transitions.

### C-4: Reduced-Polygon LOD Models (Stretch Goal)

Instead of binary visible/invisible, introduce 2-3 LOD levels with different polygon counts per entity. Close: full model. Medium distance: half-polygon model. Far: invisible (current S-1 behavior).

**Impact:** Could halve polygon count for medium-distance entities → ~15-20% additional Slave reduction. Combined with S-1, could reach 50%+ total reduction.

**Risk:** Very High. Requires creating alternate model data in ROM (or procedurally generating simplified models). The entity rendering system's model pointer tables would need LOD-aware lookup. Original game has no LOD model infrastructure.

### Phase 3 Dependency Map

```
Phase 1+2 complete ──► C-1 (double-buffered commands) ──► C-2 (adaptive timing)
S-1 complete ──────── C-3 (tick-rate reduction) — independent
                      C-4 (LOD models) — long-term research, independent
```

---

## Impact Estimate Summary

| Item | SH2 Reduction | FPS Effect | Risk | Phase |
|------|---------------|------------|------|-------|
| ~~S-1 (LOD entity culling)~~ | **0% (DEAD END, REVERTED)** | None — code reverted | — | ~~1~~ |
| **S-4 (state merge)** | 0% (saves 1 TV frame) | **30 FPS** | Low | 1 |
| S-5 (behind-camera cull) | 5-10% additive | Headroom | Medium | 2 |
| S-6 (coord_transform batch) | ~6% | Headroom | Medium | 2 |
| S-7 (DMAC copies) | 0% direct | Enables S-8 | Med-High | 2 |
| S-8 (Master vertex xform) | 6-8% + overlap | 40+ FPS potential | High | 2 |
| S-9 (frustum pre-cull) | 5-12% | Headroom | Medium | 2 |
| S-2 (reduce cmd count) | Indirect | Reduces COMM wait | Low | 2 |
| C-1 (double-buffer) | 0% direct | Enables 60 FPS | High | 3 |
| C-2 (adaptive timing) | 0% direct | Variable FPS | Medium | 3 |
| C-4 (LOD models) | 15-20% | 60 FPS potential | Very High | 3 |

**Cumulative estimate:** Phase 1 alone targets 30 FPS. Phase 1+2 combined could reach 37-76% Slave SH2 reduction → 40+ FPS. Phase 3 adds pipeline overlap for 60 FPS.

---

## Track QW: 68K Quality-of-Life — LOW PRIORITY

These don't improve FPS (68K has spare capacity) but are low-risk code improvements.

| ID | What | File | Savings | Risk |
|----|------|------|---------|------|
| QW-5 | DIVS #103 → multiply+shift | `game/physics/speed_interpolation.asm` | ~960 cyc/frame | Low |
| QW-6 | Combined sin/cos | `game/collision/rotational_offset_calc.asm` | ~1,216 cyc/frame | Low |
| QW-7 | Combined sin/cos | `game/physics/physics_integration.asm` | ~1,216 cyc/frame | Low |
| QW-8 | Factor distance calc | `game/ai/collision_avoidance_speed_calc.asm` | ~640 cyc/frame | Low |

---

## Completed Work

| Task | What | Cycles Saved | FPS Impact |
|------|------|-------------|------------|
| B-003 | Async cmd_27 via Slave COMM7 doorbell | ~4,000/frame | 0% |
| B-004 | Single-shot cmd_22 (expansion ROM handler) | ~1,792/frame | 0% |
| B-005 | Single-shot cmd_25 (scene init only) | Minimal | 0% |
| B-008 | RV bit profiling — never set, expansion ROM safe | N/A | 0% |
| B-009 | FIFO burst analysis — not feasible | N/A | 0% |
| M-001 | STOP instruction (V-blank sync) | ~73.6M/2400 frames | 0% (freed 68K) |
| M-002 | Insertion sort (depth_sort) | 85% reduction | 0% (freed 68K) |
| M-003 | Longword copy (cmd_22 handler) | ~2M/2400 frames | 0% (freed 68K) |
| S-1a | LOD distance culling — REVERTED (entity descriptors unused, code removed) | 0 | 0% |
| S-1b | Visibility bitmask — REVERTED (COMM $07 overhead removed, jump table restored) | 0 | 0% |
| S-1d | Profile and verify LOD impact (4 tests) | N/A | 0% — **proved S-1 is a dead end** |
| **Total (68K)** | | **~84M/2400 frames** | **0% — 68K freed from 100% → 48%** |

**Why 0% FPS gain from 68K work:** All savings freed 68K capacity. The Slave SH2 was always the true bottleneck.

### Key Lessons

1. **COMM offload cost model:** Synchronous offload of small, frequently-called functions via COMM registers is **anti-productive**. Rule: `computation_cycles >> handshake_overhead × call_count`.
2. **Fire-and-forget is blocked:** COMM0_HI is the game's frame synchronization barrier. Removing it → display corruption (B-005).
3. **68K optimization alone cannot improve FPS.** SH2 workload determines frame rate.
4. **Profiling reveals the truth:** The January 2026 "68K at 100.1%" was 49.4% spin-wait. STOP exposed the real bottleneck.

---

## Expansion ROM Status

```
$300000-$3FFFFF  1MB expansion space (SH2-executable only)

Active handlers (~2.5 KB used):
  $300500  cmd25_single_shot (64B) — B-005
  $300600  cmd27_queue_drain (128B) — B-003 (dormant, superseded by inline drain)
  $300700  slave_comm7_idle_check (64B) — B-003
  $3010F0  cmd22_single_shot (176B) — B-004 (longword copy + inline COMM cleanup)
  $3011A0  vis_bitmask_handler (64B) — DORMANT (S-1c reverted, JT restored)
  $3011E0  vertex_transform_optimized (96B) — ACTIVE (S-6 Phase A, trampoline $0234C8)
  $301300  free (S-6 Phase B removed 2026-12-26)

  Pipeline 2 rendering functions (SDRAM, NOT expansion):
    $06003024  main_coordinator_short — display list dispatch (BSRF)
    $06003368  coord_transform (34B) — ~12% hotspot (was 17%, S-6 saved ~5%), 4 callers → expansion
    $0600350A  frustum_cull (12% hotspot, 2 callers)
    $06003530  render_quad_short (edge walking)
    $0600358A  span_filler_short (8% hotspot)

Dormant infrastructure:
  $300028  handler_frame_sync (22B)
  $300050  master_dispatch_hook (44B) — B-006 (reverted, dead code)
  $300100  vertex_transform_optimized (96B) — original copy (dormant, superseded by $3011E0)
  $300200  slave_work_wrapper (76B) — B-006 (reverted, dead code)
  $300800  cmdint_handler (64B) — reserved
  $300C00  queue_processor (128B) — reserved
  $301000  general_queue_drain (240B) — dormant
  $301178  angle_normalize SH2 handler (dormant, cmd $30)

Free from $301490: ~1,018 KB (99.8%)
```

---

## Abandoned Approaches

| Approach | Why It Failed | Lesson |
|----------|--------------|--------|
| Synchronous COMM offload (angle_normalize) | Handshake overhead 25× > computation saved | Batch required for COMM offload |
| Fire-and-forget cmd_22 | COMM0_HI is frame sync barrier → display corruption | .wait_ready is implicit load-balancing |
| Blanket async general commands | Buffer aliasing — 68K overwrites before SH2 replays | Async requires per-call-site dependency analysis |
| B-006 parallel hooks (3 patches) | COMM7 namespace collision, literal pool corruption | Never conflate game and expansion namespaces |
| Work RAM ring buffer for SH2 | SH2 cannot access 68K Work RAM ($FFxxxx) | Always check hardware manual memory map |
| 68K in-section async queue | 0 bytes free in $E200 section | Use in-place replacement or expansion ROM |
| 68K cycle reduction for FPS | M-001/M-002/M-003 freed 68K from 100% → 48% → 0% FPS change | SH2 is the bottleneck, not 68K |
| S-1 entity visibility culling | Entity descriptors at $0600C344 are unused during racing. Loop at $06002C8C never executes. Racing uses Huffman renderer ($06004AD0) with different data ($0600C800, stride $10) | Always profile before assuming which data structures are active |
| FIFO burst optimization (B-009) | func_065 writes SDRAM not framebuffer | Static analysis before implementation |

---

## Profiling

### Quick Start

```bash
cd tools/libretro-profiling

# Frame-level profiling (1800 frames = 30 seconds)
./profiling_frontend ../../build/vr_rebuild.32x 1800 --autoplay

# PC-level hotspot profiling
VRD_PROFILE_PC=1 VRD_PROFILE_PC_LOG=profile.csv \
./profiling_frontend ../../build/vr_rebuild.32x 2400 --autoplay
python3 analyze_pc_profile.py profile.csv
```

### Reference Measurements

| Configuration | 68K | Master SH2 | Slave SH2 | Date |
|--------------|-----|-----------|-----------|------|
| Baseline (hooks off) | 127,987 (100.1%) | 60 (0.0%) | 306,989 (80.1%) | 2026-01-29 |
| With hooks enabled | 127,987 (100.1%) | 139,568 (36.4%) | 299,958 (78.3%) | 2026-01-28 |
| PC profiling (race avg) | 127,987 (100.1%) | 157,286 | 296,112 | 2026-03-08 |
| **Post-optimization** | **248.1M/2400f** (51.89% STOP) | 0–36% | 78.3% | **2026-03-11** |

---

## Key Documents

| Document | Purpose |
|----------|---------|
| [BACKLOG.md](BACKLOG.md) | Task queue with priorities and status |
| [KNOWN_ISSUES.md](KNOWN_ISSUES.md) | Pitfalls, hardware hazards, abandoned approaches |
| [COMM_REGISTERS_HARDWARE_ANALYSIS.md](analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md) | COMM hardware deep dive |
| [SH2_3D_ENGINE_DEEP_DIVE.md](analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md) | 3D engine algorithms |
| [SH2_3D_PIPELINE_ARCHITECTURE.md](analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md) | 3D pipeline for load balancing research |
| [SYSTEM_EXECUTION_FLOW.md](analysis/SYSTEM_EXECUTION_FLOW.md) | Per-frame execution order |
| [RENDERING_PIPELINE.md](analysis/RENDERING_PIPELINE.md) | End-to-end rendering flow |
| [sh7604-hardware-manual.md](docs/sh7604-hardware-manual.md) | SH7604 CPU + DMAC datasheet |

---

## History (Retired Tracks)

| Former Track | Status | Reason |
|-------------|--------|--------|
| Track 1 (68K Blocking Relief) | Subsumed by Track A → deprioritized | Original CMDINT queue design over-engineered |
| Track 2 (Command Protocol) | DONE | Command overhead optimized by B-003/B-004/B-005 |
| Track 5 (VDP Polling) | Irrelevant | 68K no longer the bottleneck |
| Track 6 (SH2 Micro-Opts) | Subsumed by Track S | Direct SH2 workload reduction is the correct approach |
| Track A (cmd_22 Queue Decoupling) | Subsumed by S-7 (DMAC) | DMAC hardware solution superior to software queue |
| Track B (Batched Offload) | Subsumed by S-8/S-9 | Specific offload targets (vertex transform, frustum cull) replace generic "batch math" |
| B-006 (Parallel Hooks) | REVERTED | COMM7 namespace collision, literal pool corruption, R0 clobber |

# AGENTS.md

Agent briefing for Virtua Racing Deluxe 32X disassembly/reassembly project.

**Last Updated**: October 21, 2026

## Agent Team (v4 — VR60)

Two agents, redesigned for the VR60 architectural overhaul. See [agents/README.md](agents/README.md) for details.

**Worker** (Opus default) does all technical work: 68K→SH2 porting, SDRAM integration, build, test. Opus is the default because ALL VR60 work touches SH2/COMM/expansion. Spawn directly — no intermediary.

**Auditor** (Opus) is a safety reviewer with an expanded VR60 checklist: COMM safety + SDRAM addressing + bus contention + cache-through + double-buffer races + entity field preservation + ROM table translation. Spawned fresh per proposal. APPROVED or BLOCKED.

**You are the task manager.** Start with [VR60_STATUS.md](VR60_STATUS.md), then use
[VR60_ROADMAP.md](VR60_ROADMAP.md). Resolve the current validation gate before selecting a
later phase. Spawn the Worker, review findings, spawn Auditor, approve/commit, and update the
roadmap after every session.

**Research-First Principle:** Before implementing any fix, read the relevant docs and build a mental model with citations. If a second attempt fails for related reasons, stop coding and read. Named anti-patterns: address shopping, circular investigation, modern platform assumptions, undocumented guessing — all banned.

**Roadmap maintenance rule:** After any session, update `VR60_ROADMAP.md` (decisions, risks, lessons) and `analysis/agent-scratch/oracle/index.md` if new facts established.

## Current VR60 Integration Status

**Goal (2026-10-21 pivot):** 60 distinct displayed pictures per second in normal 1P racing
while the 68000 game logic keeps its original ~20 Hz cadence (one step per three vertical
blanks) and stays behaviorally equivalent. Interpolation smooths rendering only; logic is
never scaled. The plan of record is Roadmap v2 in `VR60_ROADMAP.md`: M0 re-baseline →
M1 measure one picture per CPU per stage → M2 interpolated re-render prototype → M3 steady
30 FPS gate → M4 60 FPS campaign → M5 durability/closure.

Normal 1P uses `state_disp_004cb8`; `state_disp_005020` is 2P split-screen. The 1P
state-8 hook is valid at about 20 Hz. The exact cmd `$3E` mode-0 transport passed its
fresh 12-slot lifecycle gate and is the promoted ordinary default — until M0 switches the
ordinary default back to the stock loop (decision D-1) so the display track measures a
stock-equivalent racing loop. The offload/authority track (modes 1/2 promotion, cmd `$3F`
shadow, SH2 physics/AI/collision dispatch) is dormant by decision, not "next up"; its
validated stages stay validated. The 68000 physics, AI, collision, and render-preparation
path remains authoritative. The former 724-hash acceptance result is retracted because the
savestate freezes with the hook bypassed.

Do not publish current 40/45 FPS or CPU-budget claims from that fixture. Acceptance for
render-cadence changes uses logic-equivalence gates, not framebuffer-CRC equality
(decision D-4). `VR60_STATUS.md` is authoritative when older documents disagree.

## Build & Test

```bash
make all          # Build 4MB ROM from disassembly
make clean        # Remove build artifacts
picodrive build/vr_rebuild.32x  # Test in emulator (PicoDrive only — BlastEm has NO 32X support)
```

Build produces `build/vr_rebuild.32x`. Binary compatibility with the original ROM is no longer maintained — the codebase is now actively modified for optimization and correctness.

## Ground Rules — STRICTLY ENFORCED

1. **Do Not Guess** — Use `docs/` (hardware manuals) and `analysis/` (architecture). Use `analysis/agent-scratch/oracle/index.md` as a topic lookup table. Read the primary source. Research first.
2. **Understand Before Modifying** — Never patch `dc.w` without understanding it. Disassemble and document first.
3. **Use Available Tools** — Profiler at `tools/libretro-profiling/`, disassemblers `tools/m68k_disasm.py` and `tools/sh2_disasm.py`. Measure, don't assume.
4. **Proper Assembly** — Modify assembly source, not raw binary. Convert `dc.w` to mnemonics when possible (see [KNOWN_ISSUES.md](KNOWN_ISSUES.md) for SH2 exceptions).
5. **Clean Commits** — No stale comments, no partial changes. Revert completely if something doesn't work.
6. **Verify Changes** — `make clean && make all` after every modification. Confirm build succeeds.
7. **DRY** — Never create duplicate files. Fix in place. Use git branches for experiments.
8. **COMM Register Safety** — Before modifying any 68K↔SH2 communication code, read [analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md](analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md). Critical rules:
   - **Read-during-write = undefined** — not just write-write. Both CPUs must use handshakes.
   - **SH2 writes are buffered** — value may not reach the register immediately. Dummy-read the same address to force synchronization.
   - **COMM1 is a system signal register** — func_084 manages COMM1_LO bit 0 ("command done"); V-INT, scene init, frame swap all poll it. Never write arbitrary data to COMM1 without save/restore + interrupt disable.
   - **COMM7 is the Slave doorbell** — never broadcast game command bytes to it (proven crash, B-006).
   - **Always use cache-through** (`$20004020`) for SH2 COMM access, never `$00004020`.
9. **Memory Boundaries** — Always check the [hardware manual memory map](docs/32x-hardware-manual.md) before assuming an address is accessible from another CPU.
   - **SH2 CANNOT access 68K Work RAM** (`$FF0000`) at ANY address. `$02000000-$023FFFFF` is cartridge ROM, `$02400000-$03FFFFFF` is unmapped, and the frame buffer starts at `$04000000`. Three failed B-003 attempts proved this.
   - **Region-specific SH2 aliases**: ROM `$02000000`→`$22000000`; frame buffer `$04000000`→`$24000000`; SDRAM `$06000000`→`$26000000`; system registers `$00004000`→`$20004000`. A `2` prefix means cache-through—it does not turn ROM into SDRAM.
   - **Cross-CPU mechanisms**: COMM registers (16 bytes), DREQ FIFO for bulk 68000→SH2 data, and frame buffer under FM/access coordination. SDRAM (`$06000000-$0603FFFF`) is shared by the two SH2s but is not directly accessible by the 68000.
10. **SH2 Patching Discipline** — SH2 code is tightly interconnected. Careless patches cause silent corruption.
    - **Literal pool sharing**: `MOV.L @(disp,PC),Rn` instructions share literal pools. Before overwriting ANY address in SH2 code, scan the entire section for `$Dnxx` opcodes that resolve to it (see [KNOWN_ISSUES.md](KNOWN_ISSUES.md) §SH2 Literal Pool Sharing).
    - **Test patches in isolation**: Interacting patches hide root causes. Never combine multiple SH2 patches without testing each one alone first (proven in B-006: reverting Patch #2 alone was insufficient).
    - **Verify encodings**: Always verify assembled SH2 opcodes against original ROM bytes with `python3`. Subtle encoding errors (wrong register field, wrong displacement) are invisible until runtime.
    - **Register contract for dispatch handlers (proven 2026-10-06)**: the Master dispatch loop's live state around its `JSR @R0` is not fully mapped (its `$06000468` word is `MOV.B @(1,R8),R0` per VR60_PHASE1_CMD3E_ACK_HANG.md §10.2, but the freeze below could not be narrowed further). Expansion handlers reached from a dispatch loop may clobber **only R0/R1** (plus read R8, use R15 with balanced push/pop). A cmd handler rewrite that used R2–R4 passed build and boot, then froze races at start with the Master executing literal pools — fixed by restoring the R0/R1-only footprint.
11. **COMM Offload Cost Model** — Synchronous COMM offload is **only viable when computation time >> handshake overhead × call count**. Each COMM round-trip costs ~200-500 68K cycles of polling + register I/O, and COMM0_HI is a global busy flag — every call waits for ALL prior COMM commands to finish. Small functions called frequently (e.g., `angle_normalize`: 8×/frame, ~1,500 cycles native) become **dramatically slower** under COMM dispatch (+23% total 68K time). For small functions, use batching (N inputs per COMM command) or async/pipelined approaches. See [OPTIMIZATION_PLAN.md](OPTIMIZATION_PLAN.md) §Key Lessons. **These figures are PicoDrive-derived and optimistic vs hardware**: PicoDrive freezes a tightly-polling 68K until an SH-2 writes a port (`third_party/picodrive/pico/32x/memory.c`, the `CYCLES_GT(64, ...)` poll heuristic), so real-hardware handshake costs are HIGHER — treat the numbers as lower bounds, not budgets (md32x-book, `32x/communication.md` "Never wait forever").

## Architecture

**Approach:** Full ROM rebuild from disassembly (NOT code injection).
**Workflow:** Edit sources in `disasm/sections/` or `disasm/modules/` → `make all` → test.

### ROM Layout

```
$000000-$2FFFFF  3.0 MB  Original game (68K + SH2)
$300000-$3FFFFF  1.0 MB  SH2 expansion space (~15KB used by code/data)
```

### Build Pipeline

```
disasm/vrd.asm (entry point)
  → disasm/sections/*.asm (header + vectors + 12 code sections + data + SH2 + expansion)
    → disasm/modules/68k/*/*.asm (823 modules across 17 categories + 15 game subcategories)
    → disasm/sh2/generated/*.inc (89 SH2 function includes)
  → build/vr_rebuild.32x (4MB ROM)
```

### Key Stats

- **823 68K modules** (736 fully translated, 87 with remaining dc.w — all data, not code)
- **All SH2 functions** integrated (92 function IDs via 89 .inc files, zero remaining)
- **Current accepted rate**: no branch-wide 1P FPS result is accepted. Original game-logic cadence remains about 20 Hz; older 40/45 FPS observations are historical.
- **60 FPS mechanism (2026-10-21 pivot)**: decouple render cadence from the 20 Hz logic tick and re-render with interpolated camera/entity poses; incomplete. It requires the M1 per-CPU render budget measurement, an interpolated re-render, Master/Slave render pipelining, and per-picture cost cuts — not authority transfer or logic-rate scaling.
- **Master SH2 commands**: 7 active ($00-$06) — all disassembled. See [SH2_COMMAND_HANDLER_REFERENCE.md](analysis/sh2-analysis/SH2_COMMAND_HANDLER_REFERENCE.md)

### 68K Game Architecture

The game uses a **two-level dispatch** system. See [SCENE_HANDLER_ARCHITECTURE.md](analysis/SCENE_HANDLER_ARCHITECTURE.md) for full reference.

**Level 1 — Scene handler** (`$FF0002`): Self-modifying main loop at `$FF0000` calls `JSR [$FF0002]` each frame. Changing this pointer changes the game mode (loading, display init, racing, menus, etc.). Over 20 distinct handlers exist.

**Level 2 — State dispatcher** (`$C87E`): Within each scene handler, a sub-dispatcher reads
`$C87E`, indexes a jump table, and executes the selected state handler. Key routes are normal
1P (`004cb8`), 2P split-screen (`005020`), results (`005308`), Free Run/TT (`005586`), and
replay (`005618`).

**V-INT state** (`$C87A` via `$FF0008`): Each state handler writes a V-INT state that controls which V-INT sub-handler runs during the next VBlank. 16+ entries in the jump table at `$0016B2`. State `$0054` = frame swap handler (checks COMM1_LO "done" signal, resets `$C87E`, toggles FS bit). See [VINT_HANDLER_ARCHITECTURE.md](analysis/VINT_HANDLER_ARCHITECTURE.md).

**$C8A8 command staging**: `mars_dma_xfer_vdp_fill` reads `$C8A8` and writes its bytes to COMM0 for SH2 dispatch. **C8A8 = $0102 for ALL per-frame DMA in ALL modes** (cmd $02 = scene orchestrator). Cmd $03 ($0103) is one-time init only — `race_scene_init_vdp_mode` sets it but falls through to `scene_init_orch` which overwrites to $0102.

### SH2 Architecture

**Dual independent dispatch** — Master and Slave have completely separate poll loops. See [SLAVE_SH2_DISPATCH_ARCHITECTURE.md](analysis/SLAVE_SH2_DISPATCH_ARCHITECTURE.md).

| CPU | Loop | Polls | Jump Table | Profiling status | Role |
|-----|------|-------|-----------|-------------|------|
| Master | $06000460 | COMM0_HI | $06000780 (16 entries) | Re-profile after validation gate | Command router + block copies + entity transforms/loop/display-list (handlers $01/$04/$05) |
| Slave | $06000592 | COMM2_HI | $060005C8 (8 entries) | Re-profile after validation gate | COMM2 handler chain + Huffman renderer + frame-buffer span work |

No direct cross-trigger. 68K submits to Master (COMM0) and Slave (COMM2) independently. COMM7 = async doorbell for cmd_27 pixel work (Slave polls in idle loop). COMM1_LO bit 0 = Master "done" signal.

**Renderer attribution (corrected 2026-10-06, md32x-book discrepancy 28):** a routine
executes on the CPU whose dispatch calls it — shared SDRAM does NOT share execution, and
on-chip SRAM ($C0000000) is per-CPU. Verified from the jump tables: the **Master**'s
handlers $04/$05 run the entity transform pipeline ($06000DC8), entity loop
($060024DC), and display-list init ($060032D4); the **Slave**'s COMM2 dispatch
(8 handlers incl. $060039F0) plus the Huffman renderer ($06004AD0) carry the
frame-buffer span work ($06004274/$060042AC write $24000000). The older claim
"Slave does ALL 3D rendering" is retracted, as is SLAVE_SH2_DISPATCH_ARCHITECTURE.md
§5's "both pipelines on the Slave" and its "Key insight" (a hardware impossibility).
Which CPU runs each remaining routine (main_coordinator $06003024, the 1748B SRAM
routine) is still open — do not plan pipeline overlap off either old claim; a clean
retail ROM (MD5 72b1ad0f…) is the final arbiter.

**The two "pipelines"** (labels kept for continuity, CPU attribution per above):
- **Pipeline 1**: On-chip SRAM ($C0000000, 1748B). Self-contained, zero wait states. 36 entities/frame in 3 batches. **Untouchable.**
- **Pipeline 2**: SDRAM cache ($06003024 main_coordinator_short). coord_transform (12%), frustum_cull (12%), span_filler (8%). **Optimization target** — S-6 saved ~5% (attribution of these hotspots to a specific CPU: unverified).

### Critical Constraint: Expansion ROM ($300000+)

- Executed by **SH2 only**, not 68K
- Must use `dc.w` format (raw SH2 opcodes), NEVER 68K mnemonics
- 68K machine code = invalid SH2 instructions = boot failure
- Implementation: [disasm/sections/expansion_300000.asm](disasm/sections/expansion_300000.asm)

### ROM Address Mapping

- **68000**: `cpu_addr = file_offset + 0x00880000`
- **SH2**: `cpu_addr = file_offset + 0x02000000`

## Where to Look

### Project Management
| Question | File |
|----------|------|
| What to work on next | [VR60_STATUS.md](VR60_STATUS.md), then [VR60_ROADMAP.md](VR60_ROADMAP.md) |
| Known pitfalls and bugs | [KNOWN_ISSUES.md](KNOWN_ISSUES.md) |
| Historical March strategy | [OPTIMIZATION_PLAN.md](OPTIMIZATION_PLAN.md) |

### Game Architecture (start here for understanding the game)
| Question | File |
|----------|------|
| **Frame execution flow** | **[analysis/SYSTEM_EXECUTION_FLOW.md](analysis/SYSTEM_EXECUTION_FLOW.md)** |
| **Scene handler chain ($FF0002, $C87E, $C8A8)** | **[analysis/SCENE_HANDLER_ARCHITECTURE.md](analysis/SCENE_HANDLER_ARCHITECTURE.md)** |
| **Game mode transitions (boot→menu→racing)** | **[analysis/GAME_MODE_TRANSITIONS.md](analysis/GAME_MODE_TRANSITIONS.md)** |
| **V-INT dispatch table + frame swap mechanism** | **[analysis/VINT_HANDLER_ARCHITECTURE.md](analysis/VINT_HANDLER_ARCHITECTURE.md)** |
| **Rendering pipeline (end-to-end)** | **[analysis/RENDERING_PIPELINE.md](analysis/RENDERING_PIPELINE.md)** |
| **Async pipeline architecture (VR60 Phase 2B)** | **[analysis/ASYNC_PIPELINE_ARCHITECTURE.md](analysis/ASYNC_PIPELINE_ARCHITECTURE.md)** |

### SH2 Architecture
| Question | File |
|----------|------|
| **Master SH2 command handlers (all 7)** | **[analysis/sh2-analysis/SH2_COMMAND_HANDLER_REFERENCE.md](analysis/sh2-analysis/SH2_COMMAND_HANDLER_REFERENCE.md)** |
| **Slave SH2 dispatch + dual pipeline** | **[analysis/SLAVE_SH2_DISPATCH_ARCHITECTURE.md](analysis/SLAVE_SH2_DISPATCH_ARCHITECTURE.md)** |
| **SH2 3D engine algorithms** | **[analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md](analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md)** |
| **SH2 rendering architecture (Pipeline 1+2)** | **[analysis/sh2-analysis/SH2_RENDERING_ARCHITECTURE.md](analysis/sh2-analysis/SH2_RENDERING_ARCHITECTURE.md)** |
| Master SH2 dispatch + COMM7 design | [analysis/architecture/MASTER_SH2_DISPATCH_ANALYSIS.md](analysis/architecture/MASTER_SH2_DISPATCH_ANALYSIS.md) |
| SH2 3D pipeline (overview) | [analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md](analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md) |
| SH2 translation guide | [analysis/sh2-analysis/SH2_TRANSLATION_INTEGRATION.md](analysis/sh2-analysis/SH2_TRANSLATION_INTEGRATION.md) |

### Game Logic Subsystems
| Question | File |
|----------|------|
| **Entity/object system (4 tables, 256B records)** | **[analysis/ENTITY_OBJECT_ARCHITECTURE.md](analysis/ENTITY_OBJECT_ARCHITECTURE.md)** |
| **Physics (9-step pipeline, grip, gears, drift)** | **[analysis/PHYSICS_SYSTEM_ARCHITECTURE.md](analysis/PHYSICS_SYSTEM_ARCHITECTURE.md)** |
| **AI (15-state machine, collision avoidance)** | **[analysis/AI_SYSTEM_ARCHITECTURE.md](analysis/AI_SYSTEM_ARCHITECTURE.md)** |
| **Collision (binary search, 4-probe, proximity)** | **[analysis/COLLISION_SYSTEM_ARCHITECTURE.md](analysis/COLLISION_SYSTEM_ARCHITECTURE.md)** |
| **Sound driver (FM/PSG/Z80, 18 channels)** | **[analysis/SOUND_DRIVER_ARCHITECTURE.md](analysis/SOUND_DRIVER_ARCHITECTURE.md)** |
| Track data format (segmented spline) | [analysis/TRACK_DATA_FORMAT.md](analysis/TRACK_DATA_FORMAT.md) |
| Memory management (WRAM layout, copy primitives) | [analysis/MEMORY_MANAGEMENT_ARCHITECTURE.md](analysis/MEMORY_MANAGEMENT_ARCHITECTURE.md) |

### Hardware & Communication
| Question | File |
|----------|------|
| Hardware reference (start here) | [docs/development-guide.md](docs/development-guide.md) |
| Complete hardware manual | [docs/32x-hardware-manual.md](docs/32x-hardware-manual.md) |
| SH2 instruction set + opcode map | [docs/sh1-sh2-cpu-core-architecture.md](docs/sh1-sh2-cpu-core-architecture.md) |
| 68K instruction set + opcode map | [docs/motorola-68000-programmers-reference.md](docs/motorola-68000-programmers-reference.md) |
| SH7604 CPU datasheet (600+ pp) | [docs/sh7604-hardware-manual.md](docs/sh7604-hardware-manual.md) |
| COMM registers hardware deep dive | [analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md](analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md) |
| 68K↔SH2 communication | [analysis/68K_SH2_COMMUNICATION.md](analysis/68K_SH2_COMMUNICATION.md) |
| Register reference + hazards | [analysis/architecture/32X_REGISTERS.md](analysis/architecture/32X_REGISTERS.md) |

### Function Reference & Profiling
| Question | File |
|----------|------|
| **ALL named entries (auto-generated)** | **[analysis/MASTER_FUNCTION_REFERENCE.md](analysis/MASTER_FUNCTION_REFERENCE.md)** |
| **Quick address lookup (flat, ctrl+F)** | **[analysis/FUNCTION_QUICK_LOOKUP.md](analysis/FUNCTION_QUICK_LOOKUP.md)** |
| 68K function catalog (503+, older) | [analysis/68K_FUNCTION_REFERENCE.md](analysis/68K_FUNCTION_REFERENCE.md) |
| Bottleneck root cause | [analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md](analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md) |
| All documentation index | [docs/DOCUMENTATION_INDEX.md](docs/DOCUMENTATION_INDEX.md) |
| Profiling how-to | [tools/libretro-profiling/README_68K_PC_PROFILING.md](tools/libretro-profiling/README_68K_PC_PROFILING.md) |

## Module Categories

68K modules live in `disasm/modules/68k/<category>/`:

| Category | Purpose |
|----------|---------|
| boot | Initialization, adapter init |
| display | Display list, screen rendering |
| frame | Frame management |
| game | Game logic (682 functions, all documented and organized into subcategories) |
| graphics | Graphics primitives |
| hardware-regs | Hardware register access |
| input | Controller I/O |
| main-loop | V-INT handler, main loop |
| math | Trigonometry, fixed-point arithmetic |
| memory | Memory management |
| object | Object system |
| optimization | FPS counter, performance hooks |
| sh2 | SH2 communication (command submission) |
| sound | Sound driver interface |
| util | Utility functions |
| vdp | VDP register access |
| vint | V-INT sub-handlers |

### Game Subcategories

Game modules in `disasm/modules/68k/game/<subcategory>/`:

| Subcategory | Count | Purpose |
|-------------|-------|---------|
| ai | 27 | AI behavior, steering, opponent logic |
| camera | 29 | Camera setup, positioning, scrolling |
| collision | 23 | Collision detection, proximity checks |
| data | 16 | Decompression, lookup tables |
| entity | 35 | Entity/object management, spawning |
| hud | 28 | HUD, score display, digit rendering |
| menu | 115 | Menu, name entry, mode selection, UI |
| physics | 51 | Speed, acceleration, braking, tilt |
| race | 50 | Race state, lap tracking, sound triggers |
| render | 82 | Visibility, depth sort, VDP, DMA, sprites |
| scene | 53 | Scene init, SH2 communication, transitions |
| sound | 67 | FM/PSG sound driver functions |
| state | 102 | State dispatchers, counters, flags, timers |
| track | 4 | Track data, segment operations |

## Profiling Quick Start

```bash
cd tools/libretro-profiling
./profiling_frontend ../../build/vr_rebuild.32x 1800 --autoplay   # 30 seconds
VRD_PROFILE_PC=1 VRD_PROFILE_PC_LOG=profile.csv \
  ./profiling_frontend ../../build/vr_rebuild.32x 2400 --autoplay  # PC hotspots
python3 analyze_pc_profile.py profile.csv
```

**Historical measurements** — racing-isolated run from 2026-06-17, scene `0x4CBC`.
Retain for comparison only. cmd `$3F` was not active in this 1P route, and the later
savestate is not a durable control. Apply the validity gates in
[VRD_PROFILING.md](tools/libretro-profiling/VRD_PROFILING.md) before recording new budgets.

| CPU | Useful/Frame | Note |
|-----|-------------|------|
| 68K | 45,481 (36.6%) | **63% V-blank idle**; sync-wait negligible in racing |
| Master SH2 | 158,977 | Historical total; old cmd `$3F` attribution is invalid |
| Slave SH2 | 231,056 | ~80% util / ~60% useful render; busiest CPU |

**Do not derive the next implementation step from these figures.** Follow the staged order in
`VR60_STATUS.md` / Roadmap v2: M0 re-baseline (stock-loop default), M1 measure one picture
per CPU per stage with the timing core, M2 interpolated re-render prototype, M3 steady
30 FPS gate, M4 60 FPS campaign, M5 durability/closure.

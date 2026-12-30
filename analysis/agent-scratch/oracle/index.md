# Oracle Knowledge Index — VRD 32X Disassembly Project

**Generated:** 2026-03-13
**Project:** Virtua Racing Deluxe (32X) disassembly/reassembly
**Purpose:** Pre-computed knowledge map for the Oracle agent
**Coverage:** Full architectural analysis, hardware reference, optimization roadmap, known pitfalls

---

## Section 1: Document Registry

### Primary Project Guidance

| Path | Purpose | Key Topics | Status |
|------|---------|-----------|--------|
| CLAUDE.md | Agent briefing, ground rules, build system, module organization | Build pipeline, ROM layout ($300000 expansion), COMM safety, SH2 literal pools, memory boundaries | Current (2026-02-20) |
| BACKLOG.md | Task queue with priority levels (P0-P3) and acceptance criteria | B-001 through B-016, status tracking, test results, commit hashes | Current — B-015/B-016 OPEN, B-003/B-004/B-005 DONE, B-006 SHELVED |
| KNOWN_ISSUES.md | 68+ pitfalls from real bugs — read BEFORE modifying code | Translation errors, hardware hazards, COMM races, SH2 patching discipline, abandoned approaches | Critical reference |
| OPTIMIZATION_PLAN.md | Strategic roadmap (v8.0): SH2 workload reduction + 68K QoL | SH2 bottleneck, LOD culling (S-1), cmd_22 queue, DIVS→MULS (QW-5), pipeline overlap | Current (v8.0, 2026-03-11) |

### Hardware References

| Path | Purpose | Key Topics | Note |
|------|---------|-----------|------|
| docs/32x-hardware-manual.md | Complete Sega 32X specification | Memory map, COMM registers, VDP, PWM, boot sequence, CPU speeds | Primary source |
| ../md32x-book/ (mdBook, src/32x/, src/sh2/, src/appendices/discrepancies.md) | Independently researched MD/32X/SH-2 reference, scan-checked citations, retail-game cross-evidence, emulator-vs-manual discrepancy log | COMM protocol rules, FIFO FULL/CHCR0 rules, SH-2 interrupt-flaw workaround, cache/purge discipline, memory maps | **Best secondary reference as of 2026-10; it audits OUR repo as "VRD-NOTES" and flags discrepancies 11, 28, 29, 45 against us** |
| docs/development-guide.md | Practical development guidance | CPU coordination, cache addressing, register quick ref, memory banking | Quick start |
| docs/sh1-sh2-cpu-core-architecture.md | SH2 instruction set + opcode maps | Instruction encoding, PC-relative addressing, cache semantics | SH2 ISA reference |
| docs/motorola-68000-programmers-reference.md | 68K instruction set + opcode maps | Addressing modes, exception handling, timing tables | 68K ISA reference |
| docs/sh7604-hardware-manual.md | SH7604 CPU datasheet (600+ pages) | Write buffer, cache behavior, interrupt behavior, FRT timing | Deep hardware reference |

### Architecture & Analysis

| Path | Purpose | Key Topics | Note |
|------|---------|-----------|------|
| analysis/SYSTEM_EXECUTION_FLOW.md | Per-frame execution order | V-INT handler, main loop, render submission, state dispatch | Frame context |
| analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md | Hardware-level COMM deep dive | Register map, access width, hazard rules, naming traps (Sega vs VRD), write buffer | **MUST READ before COMM work** |
| analysis/68K_SH2_COMMUNICATION.md | Communication protocol & coordination | Boot handshake, COMM usage, parameter passing, async patterns (B-003/B-004) | Protocol reference |
| analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md | Root cause of 20-24 FPS ceiling | SH2 Slave at 78.3% = bottleneck, 68K 51.89% idle (STOP), $C87E adaptive state machine | Performance root cause |
| analysis/architecture/VBLANK_PERFORMANCE_ANALYSIS.md | V-blank 49.4% profiling + optimization analysis | Spin-wait loop, STOP instruction, FPS model (30/60), what can/cannot be optimized | Added March 2026 |
| analysis/architecture/VINT_HANDLER_ARCHITECTURE.md | V-INT handler dispatch mechanism | State machine (16 states), timing, interrupt priority, MOVEM overhead | Architecture overview |
| analysis/architecture/VINT_STATE_HANDLERS.md | Per-state handler disassembly | All 16 states: VDP ops, palette copy, frame buffer toggle, cycle estimates | Full state detail |
| analysis/architecture/MASTER_SH2_DISPATCH_ANALYSIS.md | Master dispatch internals + B-006 crash analysis | COMM0 trigger flag vs index, literal pool sharing, PR semantics, COMM7 namespace collision | Dispatch mechanism |
| analysis/architecture/32X_REGISTERS.md | System registers reference with hazards | Adapter control (FM bit), DREQ control (RV bit), interrupt control, bank set | Register reference |
| analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md | SH2 3D rendering engine design | Vertex transform, polygon rasterization, frame buffer protocol | 3D pipeline |
| analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md | Algorithmic deep dive into 3D engine | Color pipeline (8bpp palette), reciprocal table (0.14 fixed), flat shading, no Z-buffer, no textures | Decoded March 2026 |
| analysis/RENDERING_PIPELINE.md | End-to-end rendering flow | V-INT → 68K scene setup → COMM → SH2 transform → rasterize → VDP compositing | Pipeline overview |
| analysis/architecture/MASTER_SLAVE_ANALYSIS.md | Historical Master/Slave analysis | COMM protocol v2.3, timing, pre-B-006 context | ⚠ Historical (pre-B-006 revert) |
| analysis/sh2-analysis/SH2_PARALLELIZATION_STRATEGY.md | Historical parallelization approach | Multi-SH2 work distribution | ⚠ SUPERSEDED — approach reverted (B-006) |
| analysis/architecture/EXPANSION_ROM_PROTOCOL_ABI.md | Historical COMM6/COMM4 protocol | Pre-B-006 ABI | ⚠ Historical — no longer current |

### Game Logic Subsystems

| Path | Purpose | Key Topics | Note |
|------|---------|-----------|------|
| analysis/ENTITY_OBJECT_ARCHITECTURE.md | Entity/object system | 4 WRAM tables ($FF9000-$FF9F00), 256B records, dual-layer 68K↔SH2, 20-sub pipeline, display objects at $FF6218, DMA to SH2 | Added March 2026 |
| analysis/PHYSICS_SYSTEM_ARCHITECTURE.md | Physics system | 9-step pipeline, 8.8 grip, 7-gear transmission, speed/drag tables, fall-through to collision | Added March 2026 |
| analysis/AI_SYSTEM_ARCHITECTURE.md | AI system | 15-state machine (120-frame timer), 3-band Manhattan avoidance, atan2 steering, falls through to physics_integration | Added March 2026 |
| analysis/COLLISION_SYSTEM_ARCHITECTURE.md | Collision system | Binary search (4 iterations), center+4 probes, EMA surface tracking, 4-level proximity zones | Added March 2026 |
| analysis/SOUND_DRIVER_ARCHITECTURE.md | Sound driver | 68K-driven FM/PSG sequencer + Z80 DAC (653B), 18 channels ($30 stride), 3-priority commands, YM2612/SN76489/Z80 | Added March 2026 |
| analysis/TRACK_DATA_FORMAT.md | Track data format | Segmented spline, 4 pages × $800, 5L+9W per segment, 2 table modes, index computation | Added March 2026 |
| analysis/MEMORY_MANAGEMENT_ARCHITECTURE.md | Memory management | Static WRAM layout, JSR-cascade copy primitives, MOVEM block copy, PRNG ($FFEF00), no dynamic allocation | Added March 2026 |

### Function References

| Path | Purpose | Key Topics | Note |
|------|---------|-----------|------|
| analysis/MASTER_FUNCTION_REFERENCE.md | All 799 functions (68K + SH2), auto-generated | Addresses, sizes, call signatures, parameter passing | Comprehensive lookup |
| analysis/FUNCTION_QUICK_LOOKUP.md | Flat, searchable function list | Addresses in decimal/hex, one-line purpose | Fast lookup (Ctrl+F) |
| analysis/68K_FUNCTION_REFERENCE.md | 503+ 68K functions | Categories, call chains, entry points | **SUPERSEDED** (March 2026) — use MASTER_FUNCTION_REFERENCE (799 entries) |

### Profiling & Measurement

| Path | Purpose | Key Topics | Note |
|------|---------|-----------|------|
| tools/libretro-profiling/README_68K_PC_PROFILING.md | How to profile VRD | Frame-level + PC-level hotspots, toolchain, baseline setup | Profiling how-to |
| tools/libretro-profiling/VRD_PROFILING.md | Current profiling and normal-1P control gates | Unchanged continuous `validate_1p_control.py`; accepted DRC `validate_1p_lifecycle_suite.py`; Q-020 mode-0 gate; Q-027 transaction-relative convergence gate | Current VR60 measurement authority; Q-027 bounded cmd `$3F` gate passed its isolated validation stage and is non-promotable |
| tools/libretro-profiling/validate_mode0_gate.py | Q-020 mode-0 acceptance validator | Exact 12-slot matrix, frame-0 debugger reads, source/stage and 320B destination proof, raw caller/write chronology, paired framebuffer rule, post-results COMM3 chronology | Mode-0 sub-gate PASS; policy `VR60-Q020-mode0-gate-v2` |
| analysis/evidence/vr60-q020-mode0-gate/README.md | Accepted Q-020 mode-0 evidence | ACTIVE/control hashes, no-frame preflight, exact payload/sentinel, deterministic 12-run lifecycle matrix, preserved failed result and corrected PASS, normalized archive | Ordinary default promoted to exact ACTIVE `6f2768f2…2523900`; mode 1 remains disabled |
| analysis/evidence/vr60-q020-cmdint-probe/README.md | Q-020 CMDINT diagnostic-feasibility evidence | Cold/normal/VRES/seeded-name routes, level-8 ISR, FRT workaround, CMD clear/readback/re-arm, literal ownership, patched/canonical PicoDrive comparison, exact 15-artifact archive | Probe-only PASS `8766714e…6a91e7`; non-promotable, non-organic name fixture, mode 1 still disabled |
| analysis/evidence/vr60-q020-mode1-cmdint-gate/README.md | Q-020 mode-1 CMDINT Gate-B evidence | Zero-COMM two-edge transport, exact 64B/FULL/DMAC/TE/re-arm chronology, 8 route captures, safe-boundary VRES, busy-reset diagnostic, fail-closed composition | Isolated validation-stage PASS `96365860…ff4470` / `39177456…34e9fd`; default unchanged, mode 1 unpromoted |
| analysis/evidence/vr60-q021-mode2-cmdint-gate/README.md | Q-021 mode-2 first-boundary CMDINT/DREQ evidence | Exact 3,840B source/FIFO/destination equality, 1,920 FIFO words, 480 FULL groups, stack-boundary proof, 8 route captures, safe-boundary VRES, fail-closed composition | Isolated validation-stage PASS `96d79e3f…ee276` / `da5ce4ec…309b8`; default and mode 1 unchanged; later destination ownership remains unknown |
| analysis/evidence/vr60-q023-mailbox-correction/README.md | Q-023 inactive cmd `$3F` mailbox correction | Source-built `$2200BC00->$2600BC00` pair, sole file-$301638 byte delta, `$D449` literal ownership, accepted default/mode identities | Static-only PASS `8709aed4…5a59ef` / exact-default CONTROL `6f2768f2…2523900`; cmd `$3F` remains unreachable |
| analysis/evidence/vr60-q026-player-cmdint-gate/README.md | Q-026 bounded player-physics direct-CMDINT gate | Exact eight-byte ACTIVE/CONTROL edge, one accepted 320B seed, ISR/stack/canary/write/field/COMM/liveness bounds, retained failed pilot | Isolated non-promotable PASS `c9358ad4…b76f8` / `240dfd0a…a66d`; cmd `$3F`, bridge, collision, authority, cadence, and FPS remain open |
| analysis/evidence/vr60-q027-cmd3f-transport-gate/README.md | Q-027 bounded COMM0/stock-table `$3F` player-shadow gate | Exact two-edge park/normalize/publish protocol, fixed mailbox, Q-026-identical player result, interpreter transient/convergence table, uninterrupted DRC corroboration, ineligible diagnostic archive | Isolated validation-stage PASS after fresh completed-diff audit; non-promotable and not render/shared-lane/authority/cadence/FPS validation |
| analysis/evidence/vr60-q028-renderer-descriptor-probe/README.md | Q-028 cmd `$02` renderer descriptor-family probe | v3-v7 repair contract, direct render selector/callback bijection, applied-input/raw archive/static-owner/mutation/index requirements; old archive inventory | `BLOCKED / INCONCLUSIVE_ENGINE_SCHEDULE`; every prior interpreter/DRC-A output is `INELIGIBLE` diagnostic evidence and establishes no family result |

Q-028 pre-capture tooling (2026-08-20): exact listing `9e32636c…b91c` plus
ordinary ROM `6f2768f2…23900` regenerate the opcode-aware site map/include at
`f4e9876c…774b`; observer `3ba9531b…c021`.  The offline recursive source pack
produces identical A/B clean cores `f9e01a81…5557` and frontends
`7883729f…79ab`.  The resource pilot remains unrun because `/mnt/data`
available bytes (199,020,318,720) are below its immutable launch floor
(240,518,168,576).  `/mnt/audio` passes capacity but its NTFS/FUSE mode
semantics fail the pinned `.gitignore` materialization identity; the observed
ext4 `/var/lib/docker` mount has enough space but is not user-writable.  Use a
writable Unix-semantics staging filesystem, never a lower floor, weakened mode
check, or `/tmp` workaround.

Q-028 staging update (2026-09-04): the full mount inventory also exposes
owner-writable ext4 `/run/media/matias/Downloads` (1,545,815,298,048 available
bytes at inspection). The unchanged v9 resource pilot was launched at
`/run/media/matias/Downloads/vr60-q028-resource-pilot-20260904`. This supersedes
the earlier staging impasse. The first pilot was deliberately stopped after
audit found enum-ordered footer keys incompatible with the canonical reader
and incorrect subtraction of cumulative child RSS maxima. Its clean builds
matched the prior pinned binaries; raw prefix/builds remain retained. Fix the
producer/measurement before a fresh pilot, without relaxing the parser.
The footer-order/per-child-RSS fixes passed a fresh completed-diff audit and
14 focused tests. Corrected observer `967e0c81…52df3a`, core
`67c93765…84c7d9`; frontend, ordinary ROM, and resource policy are unchanged.
Fresh pilot target: `/run/media/matias/Downloads/vr60-q028-resource-pilot-20260904-r2`.
Check its live handle or terminal artifacts; the earlier session 2711 is
terminal. All pilot outputs remain quarantined and ineligible for schedule,
family, bridge, or FPS claims.

Q-028 r2 terminal diagnosis (2026-09-04): session 61766 ended with gate exit 1
after a complete 1,340-frame producer run; no SIGTERM was delivered. Raw data:
496,577,712 events / 1,987 chunks; reader rejects the first fetch slot (0
instead of 0xFFFF). Footer reports 1,212 errors, 63,806,555 unattributed
events, and active Master DREQ0 despite N/A inventory. Investigate the full
producer/reader contract: reset-vector reads precede instructions (SH7604
manual §§4.1.2/4.2.2); PicoDrive generates built-in BIOS code at startup
(`pico/32x/memory.c`, `get_bios`), absent from the ordinary ROM site map;
byte-only cmd-02 tracking misclassifies other command submissions. The
captured prefix/full run must stay unchanged and diagnostic. Require complete
short real-core binary-stream validation before the next full pilot.

Additional Q-028 domain omissions: linked `sections/code_200.asm` encodes
file `$00169C` as `dc.w $227B,$0014`; `joypad_read_port.asm` similarly encodes
`$0019AC/$0019B4`. The standalone mnemonic V-INT file is not linked there.
`parse_listing` discards these and all addresses >= `$020200`, including
executed sound code at file `$030000`. SRAM code has a source-proven bounded
437-longword copy `$0600254C -> $C0000000` at file `$02252C`. Track Master
COMM0 commands separately from the Slave COMM2 renderer counter; their 28
versus 67 cmd-2 counts are not an equivalence requirement.

COMM logger correction: its `ack` rows target COMM1_LO `$20004023`, not
COMM0_HI. Linked `$06004464` sets DMA bit 1; func_084 clears COMM0_HI at
`$06004400` and sets done bit 0 at `$0600440A`. See
`disasm/sh2/expansion/cmd22_single_shot.asm` for early parameter-consumption,
self-redispatch, and trigger-restoration behavior. Generic submit/ack equality
is invalid. The v10 design proposal is in
`analysis/agent-scratch/worker/q028-v10-repair-proposal.md`; its first fresh
audit blocked implementation pending concrete domain/BIOS/COMM/SRAM policies.
The amended proposal `1dd62401…69ce9fa` was approved for passive host-tool
implementation only; full pilot/diff acceptance remains pending. Additional
M68K provenance issue: linked file `$0F92` and `$0FAA` both map opcode `$4EB9`
to `$FF0000` with different extensions, and scene changes deliberately write
the JSR operand at `$FF0002`. First-opcode equality is not full live-byte identity.

Q-028 full r2 scan closed: all 496,577,712 events / 340,285,941 fetches,
exactly four boot-reset context mismatches, and exactly 63,806,555
unattributed records. Retained CSV/classifier:
`analysis/evidence/vr60-q028-renderer-descriptor-probe/diagnostics/r2-full-raw-scan/`.
Pinned `cpu/fame/famec_opcodes.h:idle_detector_bcc8`,
`cpu/fame/famec.c:INSTALL_IDLE`, and `pico/sek.c:SekFinishIdleDet` establish
direct host opcode install/restore writes after frame 360. These are engine
virtual opcodes, not legal new M68000 instructions; retain raw words and
model their ordered provenance. Mutable WRAM and host-ledger proposal:
`analysis/agent-scratch/worker/q028-mutable-images-amendment.md`.
Finite source inventory/review: `q028-m68k-finite-inventory-review.md` beside
that proposal, with 321 instructions / 120 spans. Correct false table/code
boundaries C7E6 and 9F14 and the cross-section CMPI.B extension at 8200;
exclude known table rows rather than accepting their misleading mnemonics.
The new amendment `d230ca49…924f772` and finite inventory `a0995579…70edee8`
are approved for implementation only. Required details include boot copy
32B/code20B/data12B separation, exact preceding-fetch host install binding,
and EOF ledger consumption without synthetic events. Runtime/core tests and
fresh completed-diff approval remain pending; no pilot approval follows.
All 32,785 changed M68K fetches in the diagnostic aggregate (40 ROM sites
plus FF0014) independently match three registered FAME aliases:
66F6→73F6, 66F8→73F8 and 67F6→77F6. No unexplained pair was found; retain
the full source-defined model rather than reducing it to observed aliases.
First implementation stage: byte-identical assembly corrections and finite
span/exclusion checks are in place; fresh listing validates 22,464 M68K rows
and 1,296 source entries. Ten image/domain tests pass with no skips. WRAM
tracking is implemented but uncompiled in a new core; host ledger integration
is in progress. Verify current Worker findings before attempting a capture.
Later source-stage checkpoint: twelve image/domain tests pass, including all
source-defined idle aliases. Standalone exact-C WRAM parity passes 223 state
transitions and five rejected malformed copies; retained harness is
`diagnostics/r2-full-raw-scan/q028_wram_parity.py` under Q-028 evidence.
Ledger producer/reader and callback transforms are implemented, awaiting new
core compilation and actual-artifact validation. This is not runtime proof.

User-requested checkpoint (2026-09-04): repaired core pair now matches
`b3bd2d55…ceb69b7`; actual six-frame binary regression passes 517,467 records
and six artifact mutations, without reaching host rewrites or SRAM installs.
IDL source/destination/length must derive from the hash-bound ROM header:
`02020000 -> 06000000`, `C000`, per pinned `pico/32x/32x.c:202–211`; every
source longword must equal ROM bytes. Raw frames must be below the actual
footer terminal, not merely below the 1,340-frame cap. Sixteen focused tests
and unchanged-raw checks pass after these assertions; complete runtime rerun,
400-frame domains, full mutation matrix and refreshed closure remain open.
Retained snapshots and exact limitations:
`analysis/evidence/vr60-q028-renderer-descriptor-probe/diagnostics/checkpoint-20260904/README.md`.

After checkpoint `e180875`, actual-core session 91919 passed the full final
six-frame harness (517,467 events, seven actual-artifact mutations, zero
skips). `/tmp/q028-v10-smoke-r4` retains its original chunks and receipts.
The actual terminal-frame mutation now passes production-reader rejection;
400-frame SRAM/host-rewrite coverage and the expanded matrix remain open.

Bounded 400-r1 subsequently completed with four observer errors and 537,091
unattributed events. Independent full scan localizes all of those to SRAM
on both SH2s starting at frame 398; no M68K gap. Diagnose exact copy/view
chronology, not the now-accounted-for finite M68K or idle-word domains.
Retained raw location: `diagnostics/q028-v10-bounded-400-r1/` under Q-028
evidence. This failure is ineligible; SRAM root cause is not yet established.
Standalone exact-C host comparison extension separately rejects 372 byte
mismatches and passes 27 controls with observed/model bytes unchanged.
Source follow-up proves all four SRAM errors: pinned
`cpu/sh2/mame/sh2.c:795–817` performs an observer-visible word reread in
`DT` under `BUSY_LOOP_HACKS`, between correct copy pairs. Exact DT PCs are
`06002536`, `06003352`, `06003A5C`; read value is `4710` in this capture.
Current tracking rejects those extra reads; a finite source/phase/identity
amendment is being prepared for fresh review. Preserve the raw reads and
emulator behavior. This diagnosis does not make failed 400-r1 eligible.
Fresh implementation-only approval: DT amendment `baa6dc80…edf8391` requires
exact per-CPU read32/write32/DT-read16 triplets and final-DT activation.
Independent `replay_sram_phases.py` in failed 400-r1 replays 978,338 unchanged
records, verifies all four copies (437/437/402/145 longwords), compares all
386,491 SRAM fetch words to current payloads, and accounts for every 537,091
unattributed record with no in-image invalidations. Diagnostic corroboration
only; fresh actual-core and complete mutation validation remain mandatory.
Host restoration ordering has an independent exact pre/post-source C harness:
`diagnostics/r2-full-raw-scan/q028_idle_restore_parity.py` under Q-028 evidence.
All 20 aliases, two unmatched controls and repeated teardown pass with final
bytes unchanged and callbacks observing only final restored words. This
standalone check does not satisfy actual-ledger/EOF artifact coverage.
Implemented DT phase has 18 passing focused tests and standalone exact C/Python
parity of 11,940 transitions / 84 malformed phases. Reproduce with retained
`diagnostics/r2-full-raw-scan/q028_sram_phase_parity.py`; current function hash
is `e9867e5a…64d2b2`. Fresh regenerated-core/binary validation is still required.
Fresh core pair subsequently reproduces `9f7e5bf7…40775da`; all actual
tool-input/output joins pass. Fresh six-frame test 20098 passes. The new
400-frame producer has zero errors/unattributed/unknown/dropped; production
reader 26276 is still running. Full old/new raw execution-field comparison
passes all 135,978,338 records with only the expected 537,091 SRAM attribution
metadata resolutions. Retained comparator: `q028_compare_attribution.c` in
`diagnostics/r2-full-raw-scan/`; output is in `q028-v10-dt-bounded-400-r1/`.
Reader/harness 26276 is now terminal PASS (exit 0, 243.365 seconds, zero
skips): all 135,978,338 events, four SRAM installs, 27 host rewrites and
seven existing actual-artifact mutations. Retained positive/mutation receipts
close the bounded regression only. Expanded ledger/DT/WRAM/EOF matrix and
fresh completed-diff approval remain prerequisites for a full resource pilot.
Actual WRAM EOF proof 18778 demonstrates that direct `read_events` returns
on an incomplete 22,594-event boot-copy prefix; complete 22,616-event control
also returns, with one installed template. Record bytes equal original fresh
six-frame prefixes. Proposed one-condition closure amendment `6ffb6f70…d2f207f`
was initially held by the fresh-auditor thread limit. Capacity subsequently
opened; fresh `auditor_q028_eof_capacity_check` independently verified the
payload prefixes and approved implementation only. Fresh `worker_q028_eof`
implemented the exact condition. All 57 unfinished prefixes and three complete
controls pass; Worker ran 19 focused tests, root independently ran 17 related
tests, zero skips. Clean build 71418 reproduces the accepted ROM. New actual
prefix result `dc83ae16…4a664272` in `q028-v10-wram-eof-r2/` rejects the
22,594-record incomplete copy and accepts the 22,616-record complete control;
root cmp-verified both payloads. Reader `f3476592…55a1d65` differs by exactly
two lines from the previous build snapshot. Observer/core/maps remain unchanged.
Clean pair 33769 passed in `/tmp/q028-v10-eof-build-pair-r1`, receipt
`e0d3d96e…138ad7a`; Worker and root independently passed all 14 current
tool/snapshot joins, source postimages and compiled outputs. Ordinary clean
build 92950 also reproduces the accepted ROM. No auditor reuse was needed. DT29 and
the full pilot remain unlaunched; no acceptance claim follows.
Actual ledger batch 92910 terminated exit 1 with ten passing cases and one
expected-error mismatch: reordered installs correctly fail with `unconsumed
host ledger boundary`. Raw proof and failed receipt are retained. Only adding
that exact error to the test expectation is authorized; eight selected cases
must continue in a new directory after clean build/resource checks, without
changing the reader or rerunning the ten completed cases. No aggregate PASS.
Clean build 86494 then passed with the accepted ROM; continuation 77302
terminated exit 0 at `diagnostics/q028-v10-actual-ledger-r2/`, all eight cases
passing. Root verified exactly 18 unique passes across r1/r2, excluding the
preserved historical failure. Source manifests are byte-identical at
`ad444e06…1a4a4632`; r2 aggregate `786883a3…7b1e8a2`; production
tool-input/source/output closure passed before the WRAM EOF guard. The constructed EOF
restore traversed all 135,978,338 unchanged records
(boundary 135,978,338/frame 400, original 27 ledger rows unchanged). The
unique-case ledger matrix is now complete (18 cases), but the DT/WRAM
matrix and subsequent pilot/acceptance remain unproven. This
positive control is not an organically captured emulator teardown.
DT harness `7120e398…7343841` prepares 29 actual cases,
including four source-bound premature SRAM fetches; its serialized-record
comparison independently passes seven transformations and 28 corruption
controls plus canonical replacement-metadata roundtrip in
`test_q028_dt_record_proof.py` (two tests, zero skips). That standalone
test is not actual DT acceptance. Launch requires ledger success, coordinated
clean build and resource check; unobserved CPU/view pairs remain outside actual coverage.
Checkpoint `992a529` has fresh checkpoint-only approval. DT29 session 53133
ran at `diagnostics/q028-v10-actual-dt-r1/`; its current-reader full
control passed 135,978,338 events, 195.670 seconds, peak RSS 4,119,601,152 bytes,
source manifest `ad444e06…1a4a4632`. All 28 mutations subsequently passed below.
Pre-pilot review additionally identifies required actual WRAM mutable/mask/copy
mutations, bootstrap/reset/chunk/agent cases, explicit finite-inventory
mutations and final probe-identity checks; existing standalone tests are not
equivalent coverage. See the newest roadmap requirements table.
WRAM operand source-review target: raw sequence 135,013,642 writes FF0008=0010,
135,013,645 fetches FF0006/31FC, 135,013,646 writes FFFFC87A=0010.
`WramState.fetch` currently validates firstword/static mask, not an independent
live extension witness. Standalone differing reconstructed operands both pass.
Actual one-value mutation 29767 then terminated with the current reader
accepting all 135,978,338 events despite FF0008 write0011 / later consumer0010.
New `q028-v10-wram-operand-r1/` result `b27146e9…406df1`, transformation
`287c30c6…9ce267`, harness `ee1a5b22…0d6881`; copied source PASS receipts have
`source-` names. Root proved exactly one changed byte at chunk0541 offset654912,
all543 other raw chunks unchanged by exact source-manifest joins, and unchanged
consumer/footer/bootstrap/ledger. Original and changed chunk SHAs are
`470b6379…54c277` / `dcc4fb45…336a74`. This is a direct-reader consistency gap,
not whole-pilot bypass or gameplay failure. Worker is researching a repair for
all approved mutable fields; fresh design approval is required before code.
DT53133 subsequently completed exit 0 with all29 cases passing. Root verified
the exact case/receipt/error/transform joins, all104 changed-chunk hashes and
all544 unchanged source stat identities. Aggregate `30e7cbb5…091b68`, reader
time5642.014s, peakRSS4,119,601,152B; current toolchain closure also PASS.
All reader handles are terminal; this covers readerf347, not the operand gap.
Witness revision `dfc50860…3084ed` is proposed only. Same-engine interpreter
comparison is corrected; the managed-writer/source-bound inventory is explicit.
R-WRAM-OUTPUT-1 remains open: common prewrite admission across core RFILE,
frontend FILE and shared stdout/stderr, including terminal buffering, is not
closed by a witness-only counter. Terminal host observation stays before
PicoExit; later teardown is outside this observation interval. Resolve the
accounting design before fresh implementation review; existing caps stay fixed.
Ordinary clean build 24260 exited 0 with accepted ROM `6f2768f2…2523900` unchanged.
No production change is approved; all required post-fix gates remain.
Local checkpoint `fc88cf2` committed the two tracking docs, no push/raw staging.
Later broker proposal `5df0446a…224cd9` received fresh design **BLOCKED**:
in-package budget receipt mutates after archive snapshot without a final binding;
profile stream default2400 close is absent in deinit for exact6/400/1340 runs,
so proposed parent-managed handle lacks explicit closure. Same-proposal revision
must resolve both before fresh review; no source implementation/capture authorized.
Six-frame raw only contains boot copy/clear for these addresses; it cannot
substitute for the actual later mutable-operand capture.
Storage follow-up: retained ineligible r2's 1,987 raw chunks independently
sum to 23,835,857,344 bytes, exceeding the old v7 aggregate uncompressed
archive cap (17,179,869,184 bytes) before other artifacts. Existing
`q028_archive.py` copies all packages into default temporary staging and
creates a further tar; this host's `/tmp` is only 16,081,719,296 bytes total.
A separate reviewed storage/archiver amendment is required before campaign
archiving; this diagnostic size does not forecast the repaired campaign,
and no current pilot cap has been changed.

**Q-028 status: BLOCKED / INCONCLUSIVE_ENGINE_SCHEDULE.** The prior
`INCONCLUSIVE_COMPOSITE` acceptance is retracted: it was based on interpreter-only completion despite the
approved requirement for two uninterrupted normal-DRC repeats of every A/B/C
BASELINE/CONTROL/ACTIVE arm. Existing interpreter and DRC-A outputs are diagnostic only and establish no
accepted family result. B/C normal-DRC evidence is absent. No exact-index, bridge, authority, cadence,
CPU-budget, FPS, host-presentation, or real-hardware claim is accepted. Q-028 remains the active gate until
a separately audited immutable DRC schedule, fresh two-engine recapture, complete retained raw evidence,
and the repaired fail-closed mutation matrix pass a fresh completed-diff audit.
| tools/libretro-profiling/validate_1p_lifecycle_suite.py | VR60-011 complete-lifecycle capture and aggregate validator | Sterile DRC/no-PC capture, composed exact FAME hook, all-row caller provenance, strict caller/write grammars, exact C87E cycle/Master completion, per-frame Slave and per-window/tail Master executed cycles, exact C07C chain, predeclared boundaries, duplicate rejection, 3/1800/3960/18000 floors | Separate v2 policy; 43 focused lifecycle tests pass. Reviewed Big Forest/Bay Bridge/Acropolis suite passed |
| tools/libretro-profiling/vr60_lifecycle_suite.schema.json | VR60-011 reviewed manifest schema | Exact ROM/tool/state/input/source/raw artifact pins, predeclared lifecycle boundaries, no extra policy fields | Use with the lifecycle validator; generated fixture entries require review before suite inclusion |
| analysis/evidence/vr60-011-lifecycle-suite/README.md | Accepted VR60-011 baseline evidence | Three DRC lifecycles, exact E/R boundaries, 31,137 active frames, deterministic x2 replay, tool/patch identities, normalized raw archive | Baseline blocker cleared; Q-020 mode 0 subsequently passed |
| tools/libretro-profiling/retroarch_replay_to_csv.py | Strict visual replay bridge for VR60-010 | RetroArch 1.22.2 v2, commit `4c3793f36c`, exact P1/P2 joypad-mask events, no checkpoints/key events, exact frame count/EOF, ROM CRC32 check, replay/raw-state/ROM/CSV hashes | 899-frame real replay converted and byte-replayed through the canonical frontend; bridge evidence only, never gameplay acceptance |
| analysis/evidence/vr60-009-write-trace/README.md | VR60-009 exact writer and finish classification | Non-perturbing FAME instruction-start hook, `$C87E`/`$FF0002` writers, timed-race display sequence, deterministic evidence archive | Decision-grade diagnosis; present state/replay is bounded-only. Continuous VR60-008 remains blocked, but VR60-011 cleared the baseline |
| tools/libretro-profiling/verify_control_rom.py | Assembly-built control-ROM evidence writer | Imports the validator's fixed hook policy, atomically records both hashes and the exact outside-hook comparison | `control_rom_pair.json` is the reviewed VR60-004 manifest |
| tools/libretro-profiling/profiling_frontend.c | Canonical real-ROM debugger and profiling frontend | `--debug`, `--debug-script`, frame advance, exact `joypad` control/recording, Master/Slave registers, bus-explicit memory reads, exact-size savestate save/load | VR60-003 input capture complete; CPU/game-memory inspection remains read-only; archived PDCORE cannot load ROM |
| analysis/profiling/68K_BOTTLENECK_ANALYSIS.md | THE critical finding: 68K at 100.1% | Cycle counts, utilization proof, SH2 optimization futility | Performance root cause evidence |
| analysis/optimization/COMM_REGISTER_USAGE_ANALYSIS.md | COMM usage per call site (async safety) | 15 safe / 2 unsafe sites, buffer dependency analysis | ⚠ SH2 addresses offset by 2 for COMM1+ (known error) |
| analysis/VDP_POLLING_ANALYSIS.md | VDP polling locations in 68K code | ~71 polling sites, $FFFFC80E dependency, async safety | VDP optimization prerequisite |

### Module Organization

| Path | Purpose |
|------|---------|
| disasm/vrd.asm | ROM entry point + section orchestration |
| disasm/sections/*.asm | 12 code sections + header/vectors/data/SH2/expansion |
| disasm/modules/68k/<category>/ | 823 modules across 17 categories + 15 game subcategories |
| disasm/sh2/generated/*.inc | 92 SH2 functions, all integrated |
| disasm/sections/expansion_300000.asm | SH2 expansion ROM ($300000–$3FFFFF, 1MB) |
| disasm/sh2/expansion/cmd22_single_shot.asm | B-004 handler (60B, active at $023010F0) |
| disasm/sh2/expansion/inline_slave_drain.asm | B-003 handler (88B, active at SDRAM $020608) |

---

## Section 2: Key Facts (Fast Lookup)

### CPU Speeds & Frame Budget

```
68000:       7.67 MHz,  ~48% utilization (51.89% STOP idle — NOT the bottleneck)
Master SH2: 23.01 MHz,  0–36% utilization (COMM dispatch at $020460 + block copies)
Slave SH2:  23.01 MHz,  78.3% utilization over 3 TV frames (THE BOTTLENECK — ALL 3D rendering)
Baseline FPS: ~40 (camera interpolation, 2 renders/3 TV frames)

ARCHITECTURE VERIFIED (March 2026):
  Master = command router (dispatch $06000460, boots $06000004) + block copies (cmd $22)
  Slave = ALL 3D rendering (dispatch $06000592, boots $06002004)
  Master signals Slave via COMM2_HI. Slave is the bottleneck.

DUAL PIPELINE (March 2026):
  Pipeline 1: On-chip SRAM ($C0000000, 1748B, self-contained, zero-wait — UNTOUCHABLE)
    36 entities/frame, 3 batches, entry at $060024DC → JSR $C0000000
  Pipeline 2: SDRAM cache (main_coordinator $06003024 → quad_batch → frustum_cull → coord_transform)
    37% of Slave budget — THIS is the optimization target
    coord_transform ($06003368): 17%, 4 call sites ($0600338C, $060033F4, $06003452, $060034CA)
    frustum_cull ($0600350A): 12%, 2 call sites ($060034AE, $060034D2)
    Full trace: analysis/sh2-analysis/SH2_RENDERING_ARCHITECTURE.md

TIMING ARCHITECTURE (March 2026): ALL game timing uses fixed per-frame deltas — NO delta-time
system exists. Frame rate changes require speed compensation at ~10 choke points in 5 core functions.
S-4b constant scaling DONE: race_entity_update_loop ($2000→$1555, $1800→$1000),
speed_interpolation ($0284→$01AD), cascaded_frame_counter ($C4→$A6), ai_timer_inc ($C4→$A6).
S-4b target speed scaling PENDING: entity cruising speed still 1.5× fast.
Inline code scaling (MULU #$AAAB) blocked by section packing constraints.
Candidate: scale 384-entry speed lookup table DATA at $19DA4 by 2/3 (zero code change).

68K Time Breakdown (PC profiling, March 2026, optimized build, 248.1M total cycles):
  51.89% WRAM V-blank sync (STOP instruction)
  10.52% cmd_22 COMM0_HI wait
   2.37% Menu tile copy (menu-only)
   2.31% Angle normalization/visibility
   1.91% Physics integration
   1.34% collision_avoidance_speed_calc
   0.99% sine_cosine_quadrant_lookup
   0.97% rotational_offset_calc
  ~27.7% Everything else

FPS Threshold Model (revised March 12):
  Frame rate = max(3, ceil(SH2_render_time / TV_frame_duration))
  3 TV frames/game frame → ~20 FPS (current — state machine adds 2 idle TV frames)
  2 TV frames/game frame → ~30 FPS (Master at ~1.45 TV frames — ALREADY FITS)
  Path to 30 FPS: S-4 state merge (remove idle TV frame), NOT SH2 workload reduction
  S-1 LOD culling: DEAD END (entity descriptors unused during racing, 4 profiling tests)
```

## swap30 interpolated motion (2026-12-30)

See [1P measurements](../../../VR60_ROADMAP.md#interpolated-1p-motion-2026-12-30).
ROM `3f82a53e…` samples complete ticks at 2/3-tick spacing. Independent
capture at $54, camera XYZ at $FF6116, angles modulo $2000 and opponent
XYZ/yaw at $FF6218 + n*$3C. The common moving window showed 30.00,
30.00 and 29.92 3D changes/s. Run `tools/libretro-profiling/verify_swap30.py`
with Python 3 for the cold-boot regression.

## Pre-fix swap30 review (2026-12-30)

See [Swap30 review](../../../VR60_ROADMAP.md#swap30-review-2026-12-30).
ROM `296e9d20…` shows 29.97 swaps/s and 20.01 measured 3D changes/s in a moving
cold-boot window. No interpolation stores assembled at $01CAE0–$01CB95. V-INT $54
saves only after a successful swap. The following describes the earlier intent.

## Historical swap30 design (2026-12-28)

`disasm/modules/68k/optimization/swap_30.asm` — V-INT-owned picture scheduler that produces
30 pictures/sec while the 68000 game logic stays at its original 20 Hz cadence (one logic step
per three vertical blanks).

**Mechanism:**
- V-INT $54 (`s30_vint54`) runs after every state 8 (every 3rd V-blank). Saves `$FF6000` →
  `S30_COPY` ($FF7000-$FF79FF), sets `S30_REAL` = 1.
- V-INT $10 (`s30_vint10`) runs after states 0 and 4. When 2+ V-blanks since last send,
  interpolates between `S30_COPY` and `$FF6000`, sends from `S30_COPY`. When `S30_REAL` is
  clear, sends from live block directly.
- Result: 30 pictures/sec (one every 2 V-blanks), logic stays at 20 Hz.

**Fields interpolated:** camera params `$FF6104-$FF6120/$FF6130-$FF6158`, display object
transform fields (+$02,+$04,+$06,+$08,+$0A,+$0C,+$1C,+$30 per object at `$FF6218`), speed
scale `$FF674C`, display offsets `$FF689A/$FF68CA/$FF68DC/$FF68DE`.

**Fields copied from live (not interpolated):** visibility flags (+$00,+$14,+$28 per object),
sprite pointers (+$10), visible count `$FF610E`.

**Verified:** All three builds succeed (`make all`, `make swap30-rom`, `make look-rom`).
Stock ROM hash unchanged `4edf8222…`. Swap30 ROM `6b2ddb51…`. V-INT $10 hook verified at
`$0089C98C`, V-INT $54 → `vint_unified_60fps` at `$0089C392`. `s30_vint54` branch condition
verified as `beq.s`. ROM runs without crash; `$C87E` cycles normally. SH2 COMM behavior matches
pre-interpolation swap30 ROM (SH2 crash at `06001e7d` is pre-existing, unrelated to swap30).

### March 2026 Codebase Consolidation

```
Label cleanup:     1,448 generic loc_XXXX labels → semantic names (all 161 files, COMPLETE)
Mnemonic cleanup:  993 dc.w → proper 68K mnemonics across 34 modules (COMPLETE)
Source comments:   28 most complex modules annotated (~680 comment lines)
                   Categories: Physics (7), Render (9), Camera (5), Collision (3),
                   AI (1), Scene (2), Sound (1)
Module extraction: 10 inline code blocks → semantic modules (B-014, COMPLETE)
```

### 3D Engine Facts (Decoded March 2026)

```
Color format:      8-bit palette index (high byte of word at intermediate +0x1E)
                   Extraction: AND $FF00 → SWAP.B + OR → replicated byte in R4
                   Pixel write: MOV.B R4,@R1 (single), MOV.W R4,@R1 (word fill)
Shading:           Flat only — no Gouraud, no texture mapping
Z-buffer:          None — 68K painter's algorithm (depth_sort.asm) renders back-to-front
Reciprocal table:  256 entries at SDRAM $060048D0 (ROM $0248D0), 0.14 fixed-point
                   table[N] = floor(16384/N), entry[0] = $7FFF sentinel
Gradient strips:   ROM $025E3C = smooth color ramps (palette 32-253), 112 bytes
                   ROM $0286D4 = dithering/edge masks, 112 bytes
                   Both match func_065's 14×8 copy block size
FIFO batching:     NOT feasible (B-009) — func_065 writes SDRAM not framebuffer
S-6 coord_transform: quad block REMOVED 2026-12-26 (KNOWN_ISSUES.md); only func_021 remains. History (March 2026) — inlined at all 4 call sites via expansion ROM
                   Phase A: func_021 → expansion $3011E0 (96B), trampoline $0234C8
                   Phase B: func_017-019 state machine → expansion $301300 (388B), 6 JMP trampolines
                   Savings: ~19,200 cyc/frame (~5% Slave SH2), coord_transform 17% → ~12%
                   Technique: full block relocation + inline + BSR→MOV.L+JSR for external calls
V-blank sync:      51.89% of 68K time (STOP instruction at $FF000C — main loop)
Main loop:         At $FF0000 (Work RAM, self-modifying JSR + STOP #$2300)
$C87E state mach:  Adaptive — V-INT checks COMM1 bit 0 (SH2 done). If set, resets
                   $C87E to 0 + flips frame buffer. States 0/4 give SH2 extra time.
LOD culling (S-1): DEAD END — entity descriptors at $0600C344 unused during racing
                   68K LOD culling at $0036DE works, but patches data nobody reads
                   Racing uses Huffman renderer ($06004AD0) with $0600C800 (stride $10)
QW-5 DIVS→MULS:   IMPLEMENTED — speed_interpolation divs #$67 → muls #$01AD + swap (2/3 scaled for S-4b)

A-2 BLOCKERS (researched March 16, 2026):
  Blocker 1 (FS swap timing): SOLVABLE — V-INT handlers run during VBlank, FS writes
    take effect immediately. Create swap-only V-INT handler (~50B), hook via jump table.
    No $C87E reset, no COMM1 check. One swap per TV frame = 60 FPS.
  Blocker 2 (re-DMA no re-render): REQUIRES R-001 — SH2 render pipeline at $060008A0
    is frame-synchronous (one render per game frame). Handler dispatched via COMM0 →
    jump table $06000780 entry $01. Needs disassembly to identify render trigger subroutines
    and re-entry prevention mechanism. ROM offset $208A0 in code_20200.asm.

Expansion ROM: $301300-$30148F freed 2026-12-26 (S-6 quad block removed)
  Active: $300500 (B-005), $300700 (B-003), $3010F0 (B-004), $3011E0 (S-6A)

MASTER SH2 COMMAND HANDLERS (all 7 disassembled March 16, 2026):
  $00 → $06000490: idle/no-op (just completion signal)
  $01 → $060008A0: scene init orchestrator (10 subs: DMAC, PWM, cache, transforms, SRAM copy, entity loop, display list, finalize)
  $02 → $06000CFC: scene orchestrator (entity loop callers)
  $03 → $06000CC4: racing per-frame trigger (buffer clear 82KB + done)
  $04 → $060012CC: full scene rendering (heaviest: 32 entities from $0600C800, 2-pass, COMM2 sync)
  $05 → $06001924: racing per-frame render (22 entities, visibility cull via $0600C0C8)
  $06 → $06001A0C: bulk DMA copy (56KB track data)
  Jump table: $06000780 (16 entries). $07+ → $06000490 (idle).
  Full reference: analysis/sh2-analysis/SH2_COMMAND_HANDLER_REFERENCE.md

HUFFMAN RENDERER (Slave SH2, $06004AD0, decoded March 16):
  NOT a Master handler — dispatched by Slave. Reads compressed data from COMM4 pointer.
  Writes decoded entity data to $0600C000 (NOT $0600C800 — oracle was wrong).
  Two modes: straight store ($06004C48) or XOR/delta ($06004C5C).
  256-entry lookup table rebuilt each invocation at $06003000.
  Feeds into Pipeline 1 (on-chip SRAM) via entity loop at $060024DC.

KEY SUBROUTINES (all traced March 16):
  $06004448 (34B): DMAC/FIFO setup — SAR0=FIFO $20004012, sets COMM1_LO bit 1 ACK
  $060044F6 (42B): PWM audio FIFO fill (192 samples)
  $06004480 (14B): wait DMAC done + cache purge/enable
  $06000DC8 (128B): entity transform pipeline (9 sub-calls, 36 entities)
  $060022BC (240B): on-chip SRAM context init ($C0000700 region, viewport+func ptrs)
  $060032D4 (54B): display list/viewport init (160×112 half-size, 256 entries)
  $06004334 (52B): scene finalize (COMM2 sync, SRAM code call, FB swap ctrl)
  $06004300 (36B): buffer clear ~82KB ($06020000-$06033000 + $0600DA00-$0600EE00)
  $0600441C (12B): COMM2 handshake primitive (spin COMM2_HI=0, write R1)
  $06000BBC: NOT CODE — vertex normal data table (8 cube corners ±512)

HANDLER $05 VISIBILITY CULLING:
  Reads $0600C0C8/$0600C0CA (camera view range). If either=$FFFF or equal, skips heavy render.
  This is the game's built-in LOD/range culling — S-5/S-9 should interface here.
```

### 1P Racing State Dispatch — fully resolved, Path A is fine (2026-07-13)

`state_disp_004cb8.asm` (68K `$884CBC`, the CONSTANT active scene handler during real 1P racing —
`$FF0002` never changes) has a 5-entry jump table indexed by `$C87E`, dispatched via `JMP` (not
`JSR`) to each state handler. An earlier pass this session wrongly concluded state 8's handler
(`game_frame_orch_013.asm`, "Path A") was dead code (zero hits in a top-200/cycle-sorted PC
histogram across 28.5M samples) — a false negative, retracted the same session. A new
`VRD_CALLER_TRACE` capability (exact JSR-return-address counter, reads A7 off the 68K stack) proved
Path A fires **reliably every 3 frames (20 Hz)**, exactly matching CLAUDE.md's documented "1 state
per V-INT" game-tick model — `$C87E` genuinely cycles 0→4→8→12→reset→0→... continuously during
real racing, exactly as the architecture was always assumed to work; there was never a real
mechanism to find. (The `JMP`-not-`JSR` dispatch meant the caller-trace's observed return address,
`$FF0006`, was just the original main-loop `JSR`'s residual stack entry, not evidence of a second
dynamic rewrite — an intermediate over-complication, also resolved.) Separately confirmed:
`race_entity_update_loop` is ALSO genuinely active, called from `object_table_lookup_loop`/
`object_table_clear_loop`, reached via `sh2_handler_dispatch_scene_init`+98 from
`state_disp_004cb8`'s state-0 handler (which recurs on the same ~3-frame cadence). **Both are
valid hook targets; the original VR60 Phase 1 plan's Path-A insertion point stands.**
**Lesson (keep applying)**: a top-200 PC histogram's absence of an address does NOT prove
non-execution — cross-check with `VRD_CALLER_TRACE` (exact, non-truncated) before concluding
"dead code." Full writeup: `analysis/VR60_PHASE1_CMD3E_ACK_HANG.md` §15-§20.

### SH2 Dispatch Architecture (Traced March 2026, corrected March 12; renderer attribution resolved 2026-10-06)

**RESOLVED (2026-10-06, md32x-book discrepancy 28):** this section's old note
"NOT used for polygon rendering (Master does all transforms)", AGENTS.md's
"Slave: ALL 3D rendering", and SLAVE_SH2_DISPATCH_ARCHITECTURE.md §5's "both
pipelines on the Slave" (with its impossible "Master calls execute on the
Slave" insight) were three inconsistent claims. Verified from the dispatch
tables: **Master** handlers $04/$05 (table $06000780) run the transform
pipeline ($06000DC8), entity loop ($060024DC), and display-list init
($060032D4); the **Slave** (COMM2 table $060005C8, 8 handlers incl.
$060039F0) carries the Huffman renderer ($06004AD0) and frame-buffer span
writers ($06004274/$060042AC → $24000000). Which CPU runs main_coordinator
($06003024) and the 1748B SRAM routine remains open pending a clean retail
ROM. A routine executes on the CPU that CALLS it — shared SDRAM never shares
execution, and $C0000000 is per-CPU.

**REGISTER CONTRACT (proven 2026-10-06 by a real regression):** dispatch
handlers may clobber ONLY R0/R1 (read R8, balanced R15). A cmd $3E rewrite
using R2–R4 froze races at start (Master executing literal pools); the
R0/R1-only rewrite runs clean. The exact live register was never isolated
(the loop's $06000468 word is `MOV.B @(1,R8),R0`, a load, per VR60_PHASE1
§10.2) — treat all of R2-R7 as live regardless.

**CORRECTION (March 12, 2026):** The PRIMARY dispatch at $020460 is the MASTER SH2,
NOT the Slave. The Slave SH2 has its own dispatch at $020592 which polls hardware
COMM2 (register $20004024, which Sega internally calls "COMM1").

**CRITICAL FINDING:** The entity loop at $06002C8C does NOT execute during racing.
Patching it to force-skip all entities produces identical cycle counts across all CPUs.
The vis_bitmask_handler patches descriptor flags at $0600C344, but this data structure
is unused during racing. The 3D rendering goes through the Huffman system at $06004AD0.

```
MASTER dispatch:    Master idle loop at file $20460 (display $02220460)
                    Polls COMM0_HI byte → SHLL2 → loads jump table at $06000780
                    COMM0_HI=2 → $06000CFC (scene orchestrator)
                    cmd $07 → $023011A0 (vis_bitmask_handler, expansion ROM)
                    cmd $22 → $023010F0 (cmd22_single_shot, expansion ROM)
                    Indirect JSR @R0 (function pointer dispatch, NOT BSR)

SLAVE dispatch:     Slave idle loop at file $20592 (display $02220592)
                    Polls COMM2_HI byte ($20004024) → jump table at $0205C8
                    cmd 1 → $060039F0 (scene handler)
                    NOT used for polygon rendering (Master does all transforms)

SECONDARY dispatch: COMM2-register based table at file $205C4 (display $022205C4)
                    cmd2 → $060039F0 (old Slave cmd1 handler at file $239F0)
                    This is a SEPARATE mechanism from the COMM0 primary dispatch
                    The "old cmd1 handler" at $239F0 does NOT call entity loops directly

Call chain for entity loops:
  COMM0_HI=2 → $06000CFC (scene orchestrator, file $20CFC)
    → BSR $022210AC (entity-loop caller 1, file $210AC)    [single BSR from $020D36]
    → BSR $022211B4 (entity-loop caller 2, file $2164C)
    → JSR $06004464, $060045CC, $060043FC
```

**Entity loop function pointers** (NOT called by BSR — via JSR @R0 with pointer in R0):
```
$06002F60 (file $22F60):  entity loop 1 — DT R7 / ADD #$14,R14 / ADD #$30,R13
$06002F94 (file $22F94):  entity loop 2 — same structure + extra BSR after render
$06002C8C (file $22C8C):  entity loop 3 — similar structure, called with R7=5 or 8
```

Function pointers stored as literals in SDRAM (confirmed by literal pool at file $21120):
  file $21130: $06002F60 (loop 1 ptr)
  file $21140: $06002F94 (loop 2 ptr)
  file $21764: $06002F60 (another ref — entity-loop caller 2)

**Entity descriptor base addresses** (R14 on entry to each entity loop call):
```
Entity-loop caller 1 (file $210AC) calls:
  loop1 @$06002F60:  R14=$0600C754 (file $2C754), R13=$0600D930, R7=1
  loop2 @$06002F94:  R14=$0600C740 (file $2C740), R13=$0600D900, R7=1
  loop2 @$06002F94:  R14=$0600C72C (file $2C72C), R13=$0600D8D0, R7=1  [post-loop R12=$C0000700]

Entity-loop caller 2 (file $2164C) calls loop3 @$06002C8C:
  R14=$0600C344, R13=$0600CF70, R7=5
  R14=$0600C3A8, R13=$0600D060, R7=8
  R14=$0600C448, R13=$0600D1E0, R7=5
  R14=$0600C4AC, R13=$0600D2D0, R7=8
  R14=$0600C63C, R13=$0600D690, R7=8
```

**Entity descriptor structure** (20 bytes per record, stride +$14):
  Offset +0: active flag (0x00 = skip, non-zero = render)
  R13 = model data pointer (48-byte records, stride +$30)
  R12 = $C0000700 (entity rendering context base in SH2 SDRAM)

**Entity descriptor ROM initial values** (sample — game updates these at runtime):
  $0600C754 (file $2C754): flags [00 00 01 01 01 01 ...] (first entity inactive)
  $0600C344 (file $2C344): flags [01 E2 F9 01 01 E2 ...]
  $0600C3A8 (file $2C3A8): flags [00 ...]
  $0600C448 (file $2C448): flags [01 ...]

**Address formula note**: SH2 disassembler display = file_offset + $02200000 (NOT $02000000
as stated in CLAUDE.md). Example: file $239F0 → display $022239F0. Empirically verified.

**Inner loop render path**:
  BSR to $0222300C: copies 12 longwords to $C0000740 (edge buffer staging)
  BSR to $0222302E: render dispatcher (checks active flag, calls transform + rasterize)
  BSR to $02223024: additional pass after $022302E (only in loop 2)

**Master cmd $02 data structure** (DIFFERENT from entity descriptors):
  $06000CFC scene orchestrator uses R14=$0600C800, R7=$20 (32 entries)
  Calls $06003CB4 with stride $10 (16 bytes), BYTE flag at offset +0
  This is NOT the entity descriptor structure at $0600C344 (stride $14, WORD flag)

**Main 3D Huffman render** (Master SH2 dispatch, not entity loops):
  File $24AD0 (cached $06004AD0): loads R9=@$20004028 (COMM4 = scene data pointer)
  Handles compressed/Huffman scene data, BSR $02224B00 for decompression
  This is the ACTIVE rendering system during racing (entity loops are NOT used)
```

### COMM Register Map (Critical — Hardware vs Sega Naming)

**Sega's internal slave code calls the register at $20004024 "COMM1". Hardware numbering
calls it COMM2. VRD documentation uses hardware numbering (COMM0–COMM7).**

| VRD Name | 68K Addr | SH2 Addr | R8 offset | Current Usage | Hazards |
|----------|:--------:|:--------:|:---------:|---------------|---------|
| **COMM0** | `$A15120` | `$20004020` | +0 | Trigger (HI=$22) + dispatch index (LO=$22) for B-004; $0101 for original game cmds | R/W race = undefined |
| **COMM1** | `$A15122` | `$20004022` | +2 | **System signal — NEVER repurpose.** hw_init_short clears then sets bit 0 ("done"). V-INT/scene-init/frame-swap poll it. | Never write arbitrary data |
| **COMM2** | `$A15124` | `$20004024` | +4 | Slave polls COMM2_HI for work dispatch (Sega calls this register "COMM1"). B-004: A0 src ptr HI. B-003: pixel width. | Slave race window if non-zero before COMM0 trigger |
| **COMM3** | `$A15126` | `$20004026` | +6 | B-004: A0 src ptr LO. B-003: pixel height. | — |
| **COMM4** | `$A15128` | `$20004028` | +8 | B-004: A1 dst ptr HI. B-003: data ptr HI. 68K longword write = COMM4+5 atomic. | — |
| **COMM5** | `$A1512A` | `$2000402A` | +10 | B-004: A1 dst ptr LO. B-003: data ptr LO. Vertex transform counter. | — |
| **COMM6** | `$A1512C` | `$2000402C` | +12 | B-004: D1/height (HI) + D0/2 words-per-row (LO). B-003: add value (LO). Original: handshake. | — |
| **COMM7** | `$A1512E` | `$2000402E` | +14 | Slave doorbell: $0027=cmd_27 work (B-003), $0000=idle. **Never write game cmd bytes.** | B-006 crash: 0x27 game cmd collides with expansion signal |

**SH2 register access:** Always use cache-through prefix `$20004020`, never `$00004020`.
**Write buffer:** After `mov.w rN,@r8`, dummy-read same address to force flush before other CPU reads.
**Access widths:** Byte = 1 register byte; Word = 1 register (16-bit); Longword = 2 adjacent registers.

### Memory Map

#### 68K Address Space
```
$000000–$7FFFFF   ROM (read-only)
$A10000–$A1FFFF   I/O and 32X adapter registers
  $A15120–$A1512E   COMM registers (COMM0–COMM7)
  $A15104           32X Bank Set register
$FF0000–$FFFFFF   68K Work RAM (NOT accessible from SH2 at any address)
```

#### SH2 Address Space
```
$00000000–$01FFFFFF   Boot ROM / unmapped (avoid)
$02000000–$0203FFFF   ROM Cartridge (cached)
$06000000–$0603FFFF   SDRAM (256 KB) — shared with 68K via COMM/DREQ
$02300000–$023FFFFF   Expansion ROM (1 MB, SH2-executable only)
$04000000–$041FFFFF   Frame Buffer (FM bit controls access)
$06000000–$06FFFFFE   SDRAM mirror (cached alias = $02000000 range)
$20004020–$2000402E   COMM registers (cache-through — ALWAYS use $20xxxxxx, NOT $00xxxxxx)
$24000000–$241FFFFF   Frame Buffer (cache-through variant)
UNMAPPED: $0204000–$03FFFFFF (between SDRAM and expansion ROM)
UNMAPPED: $0204000–$03FFFFFF, $25000000–$3FFFFFFF, etc.
```

**SH2 CANNOT access 68K Work RAM.** $02FFFB00, $22FFFB00 — all variants unmapped. Proven by 3 failed B-003 attempts before reading the hardware manual.

**Shared writable memory (exhaustive list):**
1. COMM registers ($20004020–$2000402E, 16 bytes)
2. SDRAM ($02000000–$0203FFFF, 256 KB)
3. Frame Buffer ($04000000 / $24000000, FM bit controlled)

### Address Mapping Formulas

```
68K: cpu_addr = file_offset + 0x00880000
SH2: cpu_addr = file_offset + 0x02000000
SH2 SDRAM ($0600xxxx): file_offset = cpu_addr - 0x06000000 + 0x00020000
                       i.e., $0600xxxx = ROM file offset $20000 + xxxx
```

Example: `$06000780` (jump table base) = ROM file offset `$20780`.

### Master SH2 Dispatch Mechanism

**Idle loop:** SDRAM `$020460`–`$020476` (R8 = $20004020 = COMM base)

```
$020460: MOV.B  @R8,R0        ; R0 = COMM0_HI ($20004020) — TRIGGER FLAG
$020462: TST    R0,R0         ; non-zero?
$020464: BT     $020460       ; no → keep polling
$020466: NOP
$020468: MOV.B  @(1,R8),R0   ; R0 = COMM0_LO ($20004021) — DISPATCH INDEX
$02046A: SHLL2  R0            ; index × 4
$02046C: MOV.L  @(R0,table),R1 ; load handler address from jump table
$020470: JSR    @R1            ; call handler (PR = return address)
$020472: NOP
$020474: BRA    $020460        ; loop
$020476: NOP
```

**Jump table:** Base `$06000780`, entries × 4 bytes.
- Index $01 (original game cmds, COMM0=$0101) → `$06000784` → general handler `$060008A0`
- Index $22 (B-004, COMM0=$2222) → `$06000808` → expansion ROM `$023010F0`

**hw_init_short** (`$060043F0`): Completion signal. Clears COMM0:1 (32-bit zero to $20004020), then sets COMM1_LO bit 0 ("done").

### Key Addresses

| Address | CPU | Name | Purpose |
|---------|-----|------|---------|
| `$001684` | 68K | V-INT handler | Fires every 16.67ms, state dispatcher |
| `$E3B4` | 68K | sh2_cmd_27 | Pixel fill command (21 calls/frame, B-003 async) |
| `$E35A` | 68K | sh2_send_cmd | 2D block copy (14 calls/frame, B-004 single-shot) |
| `$E316` | 68K | sh2_send_cmd_wait | Blocking wait + send (original, expensive) |
| `$020460` | SH2 | Master dispatch loop | Poll COMM0, decode, dispatch |
| `$020608` | SH2 | inline_slave_drain (B-003) | Slave pixel processor, reads COMM2-6 |
| `$060043F0` | SH2 | hw_init_short | COMM0:1 clear + done signal |
| `$06000780` | SH2 | Jump table base | 256 entries × 4B |
| `$023010F0` | SH2 | cmd22_single_shot (B-004) | Single-shot 2D block copy handler |

---

## Section 3: Known Pitfalls (Top 15 Critical)

### 🔴 CRITICAL (caused real crashes/corruption)

1. **SH2 cannot access 68K Work RAM at any address** — $FF0000, $02FFFB00, $22FFFB00 all unmapped. Use COMM registers or SDRAM only. (3 failed B-003 attempts)

2. **COMM7 namespace collision** — B-006 crash: game cmd 0x27 (21×/frame) written to COMM7 → triggered cmd27_queue_drain on Slave with uninitialized queue → crash. Never broadcast game command bytes to COMM7.

3. **SH2 literal pool sharing** — B-006 Patch #2: placed literal at $020480, which `D011@$020438` also loads. Silently redirected init JSR. Always scan for `$Dnxx` opcodes before overwriting any SH2 address.

4. **COMM1 is a system signal register** — hw_init_short, V-INT, scene-init, frame-swap all read COMM1. Writing arbitrary data (e.g., a height param) corrupts all simultaneously. B-004 v5 was redesigned specifically to avoid COMM1.

5. **Read-during-write = undefined** — Not just write-write. If one CPU writes while the other reads the SAME register, result is undefined. Always sequence via handshakes on a DIFFERENT register.

6. **SH2 write buffer is asynchronous** — `mov.w rN,@rM` does NOT immediately reach the register. Dummy-read the same address to force completion before the other CPU reads.

7. **Test SH2 patches in isolation** — Interacting patches hide root causes. B-006: reverting only Patch #2 was insufficient; Patches #1+#3 together also crashed. Always test each patch alone first.

7b. **Unbounded retry loops on a COMM ACK can hard-hang the 68K** — a retry fix for cmd $3E/$3F (force 0→1 transition, `beq.s .retrigger` with no attempt cap) was headlessly "verified" but never actually tested against the real code path it was meant to fix (see pitfall 16 below); real GP racing hard-hung the 68K (black screen, audio still running). Fully reverted 2026-07-13. Any retry loop waiting on a hardware/emulator ACK must have a hard attempt cap. See `analysis/VR60_PHASE1_CMD3E_ACK_HANG.md` §13.

### 🟠 HIGH (silent bugs, hours to debug)

8. **SH2 `.align N` uses power-of-2 semantics** — `.align 1`=2B, `.align 2`=4B, `.align 4`=16B. Using `.align 4` inflates code and shifts all PC-relative displacements.

9. **SH2 `@(disp,Rm)` uses byte offsets** — `mov.w @(2,r8),r0` = R8+2 bytes (not scaled). `mov.l @(4,r8),r0` = R8+4 bytes. Assembler does the scaling internally.

10. **SH2 MOV Rm,Rn field order** — Opcode `0110 nnnn mmmm 0011`: n=DESTINATION, m=SOURCE. Easy to swap. Always verify against ROM bytes.

11. **vasm 68K indexed mode confusion** — `dc.w $31BC,$0000,$2000` is `move.w #$0000,(a0,d2.w)` NOT `move.w #$0000,$2000(a0)`. $2000 is the extension word (D2.W index, disp=0).

12. **BSR.W vs JSR (d16,PC)** — `BSR.W`=$6100, `JSR (d16,PC)`=$4EBA. VRD uses JSR. Use `jsr label(pc)` not `bsr.w`.

13. **SDRAM offset formula** — `$0600xxxx` = ROM file offset `$20000 + xxxx`. Getting this wrong gives 68K code hex instead of SH2 SDRAM content.

8. **Section packing with hardcoded absolute address tables** — code_6200 and code_A200 are packed to exact 8192-byte boundaries. Both contain jump tables with hardcoded absolute 68K CPU addresses (DC.W $0088 + MOVEQ trick in object_type_dispatch, DC.L $0088xxxx in entity_type_dispatch_tables). Adding ANY bytes shifts subsequent code, breaking the tables. Cross-section absolute JSR references also target code_A200. Proven crash: +6 bytes in entity_pos_update crashed 3D engine in attract mode. **Rule:** never add/remove bytes in these sections — only modify constant values within existing instructions.

9. **Synchronous COMM offload overhead** — Offloading small, frequently-called functions via COMM registers is **slower** than running them natively on 68K. Each COMM round-trip costs ~200-500 68K cycles of polling + register I/O, and every call waits for ALL prior COMM commands to finish (COMM0_HI is a global busy flag). `angle_normalize` offload added 23% 68K time vs 1.2% saved. Only offload functions where computation >> handshake × call_count. Batch or async required for small functions.

### 🟡 MEDIUM (subtle, easy to miss)

14. **SH2 disassembler display address uses +$02200000, not +$02000000** — CLAUDE.md states "SH2: cpu_addr = file_offset + $02000000" but the sh2_disasm.py tool actually displays file_offset + $02200000 (cache-through base). Verified empirically: file $239F0 + $02200000 = $022239F0. When cross-referencing disassembler output with ROM file offsets, use the $02200000 formula for display addresses, $06000000 offset formula for $0600xxxx SDRAM refs.

15. **MOVE.W #$0000,(addr).W ≠ CLR.W (addr).W** — Different encodings (6 bytes vs 4 bytes). Never substitute one for the other when byte-matching original ROM.

15. **Sega's "COMM1" = hardware COMM2 ($20004024)** — Sega's slave source calls $20004024 "COMM1". VRD docs use hardware register index (COMM2). When reading Sega's internal code comments, their COMM1 = our COMM2.

16. **`--autoplay` never reaches real GP racing** — `profiling_frontend`'s canned input (press START blindly, then hold A after frame 1200) reliably parks the game in scene `$5586` (Free Run/TT) and never reaches scene `$4CBC` (real 1P GP racing) — confirmed out to 3600 frames, and even with zero input. The `[racing]` progress label is a naive frame-count heuristic, not derived from game state. Any headless test claiming to verify 1P-GP-specific code must watch `$FF0004` directly to confirm the scene, or use `VRD_LOAD_STATE=path` (added 2026-07-13) with a manually-captured GP savestate.

17. **`VRD_PROFILE_PC`'s exported histogram is top-200, cycle-sorted — absence of an address there does NOT prove it never executes.** A real address (`game_frame_orch_013`, `$884D1A`) was declared "dead code" after showing zero hits across 28.5M samples, then proven to fire 50+ times in a 600-frame window using `VRD_CALLER_TRACE` (an exact, non-truncated JSR-return-address counter added 2026-07-13). The address simply had low enough per-hit cycle cost to fall outside the top 200 entries by total cycles. Also: `VRD_PROFILE_PC=1` silently disables itself if `VRD_PROFILE_PC_LOG` isn't also set (a fallback in `libretro.c` forces `vrd_profile_pc_enabled=0` when the log file didn't open) — always pass both together. Before concluding any code path "never executes," cross-check with `VRD_CALLER_TRACE=<hex addr>` (reads the JSR return address off the 68K stack when the watched PC is hit), not just histogram absence.

18. **A per-frame COMM watch is a stuck-lane detector, not an access-event trace.** A command can set and clear COMM0/COMM1/COMM2 entirely inside one emulated frame, so absence of sampled variation or COMM1_LO=1 is not failure. Check long non-zero streaks at cache-through SH2 aliases, corroborate with non-idle SH2 work, and use access-event instrumentation or an execution sentinel when a later phase must prove a specific command ran. COMM7 is a word doorbell: watch `$2000402E:2`, not its usually-zero high byte alone.

19. **Separate fixture warmup from the validation window; do not loosen liveness thresholds to absorb startup transients.** The accepted VR60-005 state (`vr60_control_bypass.mds`, SHA-256 `16a007b4…eb1cb`) showed a 199-frame COMM0_HI non-zero interval immediately after restore. With the same state, ROMs, fixed input, and thresholds, a 360-frame warmup followed by 1,800 validation frames passed every liveness check and failed only the mandatory short-run rule (state stall 1; hook gap 4; framebuffer stall 1; COMM0/2/7 runs 3/2/0). This operationally qualifies the fixture recipe but does not establish the initial cmd `$02`/COMM0 root cause. Full deterministic input must therefore contain 18,360 rows: 360 warmup plus 18,000 validation.

20. **A byte-identical input replay proves determinism, not gameplay liveness.** The tracked VR60-006 artifact (`tools/libretro-profiling/fixtures/vr60_006_control_replay.csv`, SHA-256 `07e71d17…94ab5`) was recorded and fully re-recorded through the real frontend with 18,360 ordered `0x0100` rows. Parser and byte-identity checks close the capture issue, but a constant held-A sequence can still enter a bad gameplay state over time. VR60-007 established bounded liveness for its exact 2,160-row prefix; the full VR60-008 run subsequently failed, proving that prefix success did not establish 18,000-frame durability.

21. **A successful short preflight is still a failing validator result by design.** VR60-007 validated frames 360–2159 of the exact replay prefix with healthy scene/state/hook/framebuffer/SH2/COMM signals, but `result.json` correctly has `passed: false` and the sole finding `short_control_window`. Call this a successful bounded preflight, never a control PASS; do not remove the finding, lower the 18,000-frame minimum, or promote its ten windows into a full-run claim.

22. **Neither validator finding-list order nor end-of-frame samples are exact write chronology.** VR60-009's complete trace proves the apparent frame-4536 `$C87E` `$0000->$0008` jump contains two ordinary writes: `$884CF2` writes `$0004`, then `$884D0C` writes `$0008` in the same frame. The fixture's `$C050` timer expires and the display state machine intentionally writes results scene `$0088FB98` from `$8843D0` at frame 5128. Later COMM/hook/framebuffer/Slave findings are out-of-scene observations, not skipped-state effects. Use sampled values for window liveness and the exact writer tracer for intra-frame chronology. Evidence: `analysis/evidence/vr60-009-write-trace/README.md`.

23. **Do not obtain exact PCs by changing FAME into single-instruction execution batches.** That rejected VR60-009 attempt shifted the results transition from frame 5128 to frame 4981, so it is not acceptance evidence. The accepted tracer uses a nullable callback immediately before opcode fetch in the normal FAME loop, preserves the existing approximately 32-cycle profiling batches, and byte-matches the trace-disabled 5,160-frame control.

24. **A visual replay needs two independent qualifications: format identity and gameplay
liveness.** The pinned RetroArch 1.22.2 v2 bridge converted a real 899-frame capture (replay
SHA-256 `665d710f…f1724`) to canonical CSV (SHA-256 `6c51ad27…cf08`), and the headless frontend
re-recorded identical bytes from the matching raw state. That closes only the format/input bridge.
A manifest also binds the replay, exact raw state, hook-bypass ROM, and CSV hashes after checking
the replay header's content CRC32 against that ROM.
A later 4,680-frame capture from a state saved 32 seconds into Big Forest still left normal 1P at
frame 3984. Never promote replay parse/re-record success into fixture durability.

25. **RetroArch's standalone `.state` and the canonical frontend's raw core state are not the
same outer container.** RetroArch 1.22.2 saved the core serialization inside a `RASTATE` `MEM `
block; feeding the wrapper directly to `retro_unserialize` failed with `bad header`, while its
exact `MEM ` payload loaded. Preserve and hash the raw payload used by the validator, and do not
substitute a replay's embedded state as acceptance evidence.

26. **Fixture derivation must use the validator's execution mode, not merely the same ROM, state,
input, and nominal frame.** A VR60-010 state derived after frame 897 under PicoDrive's DRC replayed
the same input but diverged when the validator enabled `VRD_PROFILE_PC=1` and forced the SH2
interpreter: `$C87E` omitted state `$000C` in later windows and COMM0_HI stayed non-zero for 1,617
frames. Re-deriving at the same `K = 898` boundary under the PC/interpreter configuration produced
a byte-replayable 2,160-frame prefix whose unchanged bounded validator had
`short_control_window` as its only finding. Preserve execution mode across discovery, state
serialization, replay verification, and acceptance.

27. **Lifecycle aggregation is a separate acceptance shape, not a disguised continuous run.**
VR60-011 counts only frames after the fixed 360-frame warmup and before the predeclared exact
tracer PC/source offset `$006C38` write of `$C07C=$0014`; its corresponding high 68K mapping is
`$00886C38`. Finish-display and results frames count zero. Each lifecycle,
aligned window, final rolling window, and substantial tail must pass independently. Duplicate
source/state/input provenance is rejected, and aggregate coverage is reported beside the
per-lifecycle and longest-contiguous floors. The reviewed constants are 3 complete lifecycles,
1,800 active frames each, one 3,960-frame span, and 18,000 aggregate frames. Big Forest,
Bay Bridge, and Acropolis passed with 10,906/9,263/10,968 active frames and 31,137 aggregate.
Capture and offline analysis also apply the canonical `control_fixtures.json` blacklist and bind
its exact path, hash, and matched entry into `run.json`. Terminal acceptance pins the full word
write chain: `$006C38:$0000->$0014`, then `$88427A/$8842CE/$884322/$884336/$884384/$884398/$8843CA`
through `$0030`; the surprising initial zero comes from archived VR60-009 watch frames 4533/4534.
The trace parser accepts only one init, the exact ordered indexed targets, one header, data, and
one final `COMPLETE` record. Fresh Auditor review approved these boundaries after reproducing
and closing the prior blacklist, duplicate-record, and arbitrary-terminal-writer bypasses.

28. **DRC lifecycle acceptance must prove its mode and liveness without interpreter-only PC
budgets.** Both raw trace headers and `run.json` attest SH2 DRC enabled, `VRD_PROFILE_PC` absent,
normal 68K batching, one composed exact instruction hook, and uncapped caller capture. Every
window contains exact `$C87E` writes `$0000->$0004->$0008->$000C->$0000`; the V-INT
`$000C->$0000` write occurs only after fresh Master COMM1 completion. Non-zero total executed
cycles prove both SH2s run. Sampled COMM0_HI longest runs remain informational, while COMM2/COMM7
retain their reviewed failure limit. Two fresh runs of every accepted fixture byte-match for
frames, watches, caller chronology, exact state/terminal writes, and framebuffer hashes.

29. **Q-020 mode 0 is accepted; do not generalize it to mode 1.** A hash-pinned debugger
preflight reads scene `$00884CBC`, flag/mode/sentinel zero at session frame 0 without advancing.
The exact 12-slot ACTIVE/STAGE-CONTROL matrix proves 320 bytes from `$FF6A00` reach
`$0600F20C`, with raw PC `$00884D6A` and exact VR60-011 chronology. Big Forest and Acropolis
have one paired state-8 CRC mismatch at H+3; Bay Bridge has none, and all later frames through
the inclusive terminal match. This is a one-frame sampled framebuffer divergence consistent
with render/display scheduling; HBLK/FEN is inference not causal proof. The ordinary default is
exact ACTIVE SHA `6f2768f2…2523900`. Mode 1 remains disabled pending scene reset/re-entry,
COMM ownership/dummy-read, and four-word FIFO FULL instrumentation. Item 32 records the later
isolated mode-1 pass; mode 1 still remains disabled in this ordinary default.

30. **The rejected 2026-07-27 COMM1 ACK was superseded, but the then-current mode 1 remained
blocked (superseded by item 32).** Commit
`6597d3d` replaced it with a statically eligible COMM0_LO readiness candidate, fixed DMAC0 TE
read-1/write-0 and re-arm ordering, and repaired the reset-manifest enum. The active/control
hashes are `84454360…3066402` / `715f11de…ebbd17`; the ordinary mode-0 ROM remains
`6f2768f2…2523900`. The 68000 readiness poll can still overlap Master COMM0_LO publication,
Gate-B runtime evidence is `MISSING`, and all eight reset-route captures are empty. Static
eligibility cannot promote mode 1.

31. **The 2026-08-10 CMDINT probe passes only as isolated diagnostic feasibility.** Probe ROM
`8766714e…6a91e7` proves cold initialization, normal writer `$0088E0D4`, a Master level-8 CMD
ISR, VRES plus stock reset-flow CMD, dual-SH2 liveness, and seeded name writer `$00891822`.
The ISR applies the FRT workaround, CMD-only masking, same-address clear/readback, exact mask
restore/readback, and unexpected-level fail-stop. Literal users, tool/core hashes, route traces,
and an exact 15-artifact archive are pinned; 20 focused tests pass. The name fixture is
non-organic, PicoDrive proof uses a separate parity-patched core, and the clear-register
zero-value assertion is stricter than the manual's synchronization rule. Integrate the
interrupt handshake into a fresh mode-1 pair before collecting canonical Gate-B, exact 64B,
FULL/TE/re-arm, reset, and lifecycle evidence. Do not proceed to mode 2 or cmd `$3F` first.

32. **Q-020 mode 1 passes only as a composed isolated validation stage.** ACTIVE
`96365860…ff4470`, STAGE-CONTROL `39177456…34e9fd`, and ISR `6316a0d2…146916` use two Master
CMD edges and zero COMM0-COMM7 accesses. Two normal repeats per arm prove six exact 64-byte
`$FF6B00 -> $0600F30C` transactions per ACTIVE run, eight FULL-checked FIFO groups, complete
DMAC/TE/re-arm and CMD-mask chronology, and zero CONTROL transport. Two seeded name repeats per
arm prove the authentic `C80E.bit3` replay route `$00885618`, one-shot `1 -> 0`, and correctly
zero transport; they are not organic gameplay. Frame-1241 VRES passes, while frame-1280 busy-
Slave reset fails identically in ACTIVE, CONTROL, and default and remains excluded diagnostic
evidence. `composition.json` binds static, capture/result, lifecycle, and reset-diagnostic
manifests. The ordinary default stays `6f2768f2…2523900`; mode 1 is not promoted, arbitrary VRES
and real hardware are unproven. Mode 2 was subsequently tested separately in item 33.

33. **Q-021 mode 2 passes only as an isolated first-post-transfer validation stage.** ACTIVE
`96d79e3f…ee276`, STAGE-CONTROL `da5ce4ec…309b8`, and ISR `b7fc5726…aaaa7` preserve the
ordinary default and all accepted mode-1 identities exactly. Both arms stage the authoritative
3,840-byte AI table at `$FF6B40`; two ACTIVE normal repeats prove all 1,920 FIFO words in 480
FULL-checked four-word groups equal physical destination `$06010000-$06010EFF` at frame 1260,
with terminal DAR `$06010F00`, TCR0=0, TE acknowledgement, balanced two-edge CMD counts, and
zero COMM access. Controls and the seeded name/replay route record zero transport. At that same
boundary Slave R15 is exactly `$06010000`, and both stock/ISR stacks grow downward below the
upward payload. Later execution mutates the destination through an unidentified writer, so the
pass does not establish persistent allocation, a consumer, later-frame ownership, promotion,
authority, arbitrary reset, organic name entry, or real hardware. The next independent work is
Q-023's `$2200BC00 -> $2600BC00` cmd-`$3F` mailbox correction, then observable shadow execution.

34. **Q-023 passes only as a source-built inactive mailbox-literal correction.** ACTIVE
`8709aed4…5a59ef` changes file `$301638` from `$22` to `$26`, yielding `$2600BC00`; its
STAGE-CONTROL is the exact ordinary default `6f2768f2…2523900`. Both 428-byte handler binaries
retain opcode `$D449` at relative `$012`, with that instruction as the sole executable user of
the aligned literal at relative `$138`. The cmd `$3F` jump and all accepted mode-1/mode-2
identities remain exact. Neither arm enables cmd `$3F`; runtime mailbox, COMM, shadow execution,
renderer, authority, cadence, FPS, reset, and real-hardware claims remain open.

35. **Q-026 passes only as a bounded direct player-physics CMDINT precursor.** ACTIVE
`c9358ad4…b76f8` and STAGE-CONTROL `240dfd0a…a66d` differ only at the exact eight-byte CMD
edge and preserve every ordinary/Q-020/Q-021/Q-023 identity. Two trustworthy normal-1P repeats
per arm prove one exact 320-byte seed, one ACTIVE entry/completion and zero CONTROL direct work,
allowed-only writes, preserved `+$CE/+$D2/+$D6/+$DA`, unchanged COMM1/2/7, COMM2_HI zero at
the exact admission edge, and exact continuing pair/repeat evidence. A failed pilot disproved
startup-canary persistence; the accepted ISR refreshes and reads it at admission before switching
stacks, then checks it after return. This does not validate cmd `$3F`, collision/equivalence,
renderer bridging, authority, cadence, FPS, arbitrary interrupts, or real hardware.

---

## Section 4: Where-to-Find Cross-Reference

| Topic | Primary | Secondary |
|-------|---------|-----------|
| **VR60 plan of record (2026-10-21 pivot: 20 Hz logic, 60 FPS display)** | VR60_ROADMAP.md §"Roadmap v2 — strategic pivot (2026-10-21)" | VR60_STATUS.md §"2026-10-21 goal pivot"; milestones M0–M5; decisions D-1–D-4 (offload track dormant, Q-028 deferred, logic-equivalence replaces CRC gates) |
| **VR60 M1/M3 timing result (2026-12-26)** | VR60_ROADMAP.md §"Clean fixed-core baseline and 30 FPS gate" | VR60_STATUS.md §"2026-12-26 gate update"; `third_party/picodrive/pico/32x/vrd_timing.c` region_of fix; clear-overlap fails 30 FPS gate (p95 2.21–3.19 vs ≤1.9); higher-frame-rate work paused |
| **In-game FPS meter (`make fps-rom`)** | disasm/modules/68k/optimization/fps_meter.asm | BACKLOG.md §B-007; counts at every frame swap site; free WRAM at $FFE000 ($FFC978 is used in 2P) |
| COMM register addresses + byte layout | analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md | analysis/68K_SH2_COMMUNICATION.md |
| COMM hazards (races, write buffer, hazard rules) | analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md | KNOWN_ISSUES.md §COMM |
| Master SH2 dispatch (COMM0 trigger/index, jump table) | analysis/architecture/MASTER_SH2_DISPATCH_ANALYSIS.md | analysis/68K_SH2_COMMUNICATION.md §B-004 |
| Memory map (SDRAM, Frame Buffer, unmapped regions) | docs/32x-hardware-manual.md | CLAUDE.md §Memory Boundaries |
| SH2 address mapping formula ($0600xxxx) | CLAUDE.md §ROM Address Mapping | KNOWN_ISSUES.md §SDRAM offset |
| Slave SH2 behavior (polling, dispatch, pixel processing) | analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md | analysis/SYSTEM_EXECUTION_FLOW.md |
| Frame execution flow (V-INT, main loop, state dispatch) | analysis/SYSTEM_EXECUTION_FLOW.md | analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md |
| Profiling methodology + tool usage | tools/libretro-profiling/README_68K_PC_PROFILING.md | analysis/profiling/68K_BOTTLENECK_ANALYSIS.md |
| Normal-1P durable control validation | tools/libretro-profiling/VRD_PROFILING.md §§ Normal-1P control validator; VR60-011 lifecycle suite | `analysis/evidence/vr60-011-lifecycle-suite/README.md`; the three-fixture DRC suite passed and cleared the baseline blocker |
| Q-020 cmd `$3E` mode-0 acceptance | tools/libretro-profiling/validate_mode0_gate.py | analysis/evidence/vr60-q020-mode0-gate/README.md |
| Q-020 cmd `$3E` mode-1 isolated validation gate | VR60_STATUS.md § Q-020 mode 1 passed its isolated validation stage on 2026-08-11 | `analysis/evidence/vr60-q020-mode1-cmdint-gate/README.md`; `tools/libretro-profiling/validate_mode1_gate_composition.py`; `disasm/modules/68k/sh2/vr60_mode1_validation.asm`; `disasm/sh2/expansion/cmd3e_mode1_validation.asm` |
| Q-021 cmd `$3E` mode-2 isolated first-boundary gate | VR60_STATUS.md § Q-021 mode 2 passed its isolated validation stage on 2026-08-12 | `analysis/evidence/vr60-q021-mode2-cmdint-gate/README.md`; `tools/libretro-profiling/validate_mode2_gate_composition.py`; `tools/libretro-profiling/mode2_cmdint_runtime.py`; `disasm/sh2/expansion/cmd3e_mode2_validation.asm` |
| Q-023 cmd `$3F` inactive mailbox correction | VR60_ROADMAP.md Q-023 | `analysis/evidence/vr60-q023-mailbox-correction/README.md`; `tools/libretro-profiling/verify_q023_mailbox_rom_pair.py`; `disasm/sh2/expansion/cmd3f_vr60_gameframe.asm` |
| Q-026 bounded player-physics direct-CMDINT gate | VR60_STATUS.md § Q-026 passed its bounded direct-CMDINT validation stage | `analysis/evidence/vr60-q026-player-cmdint-gate/README.md`; `tools/libretro-profiling/verify_q026_player_rom_pair.py`; `tools/libretro-profiling/q026_player_runtime.py`; `disasm/sh2/expansion/q026_external_isr.s` |
| Expansion ROM layout + active handlers | disasm/sections/expansion_300000.asm | BACKLOG.md §B-003/B-004 |
| B-003 async cmd_27 design | BACKLOG.md §B-003 | analysis/68K_SH2_COMMUNICATION.md §B-003 |
| B-004 single-shot cmd_22 design | BACKLOG.md §B-004 | analysis/68K_SH2_COMMUNICATION.md §B-004 |
| 3D pipeline (vertex transform, rasterization) | analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md | analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md |
| 3D engine data structures (color, reciprocal table, shading) | analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md | analysis/architecture/DATA_STRUCTURES.md |
| Slave SH2 entity loop dispatch (COMM0 → scene orchestrator → callers) | oracle/index.md §Slave SH2 Entity Loop Dispatch Architecture | analysis/sh2-analysis/SH2_3D_PIPELINE_ARCHITECTURE.md |
| Entity descriptor base addresses (R14) + model data pointers (R13) | oracle/index.md §Slave SH2 Entity Loop Dispatch Architecture | ROM file offsets $2C754, $2C344, $2C3A8, $2C448, $2C4AC, $2C63C |
| Entity loop function pointers + call sites | oracle/index.md §Slave SH2 Entity Loop Dispatch Architecture | ROM literal pool at file $21120–$21150 |
| Slave secondary dispatch (COMM2-register based, $022205C4) | oracle/index.md §Slave SH2 Entity Loop Dispatch Architecture | ROM file $205C4 |
| SH2 disassembler address formula (display = file + $02200000) | oracle/index.md §Slave SH2 Entity Loop Dispatch Architecture | Empirically verified — CLAUDE.md formula ($02000000) is incorrect for display |
| Color pipeline (8bpp palette, AND $FF00, SWAP.B) | analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md §5 | disasm/sh2/3d_engine/edge_scan_short.asm |
| Reciprocal lookup table (256 entries, 0.14 fixed-point) | analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md §4 | analysis/architecture/DATA_STRUCTURES.md |
| Gradient strip data (ramps + dithering masks) | analysis/sh2-analysis/SH2_3D_ENGINE_DEEP_DIVE.md §6 | disasm/sh2/3d_engine/raster_batch.asm |
| FIFO burst feasibility (B-009, NOT feasible) | BACKLOG.md §B-009 | OPTIMIZATION_PLAN.md §Abandoned Approaches |
| V-blank sync (51.89% STOP) | analysis/architecture/VBLANK_PERFORMANCE_ANALYSIS.md | OPTIMIZATION_PLAN.md §Ground Truth |
| Main loop ($FF0000) + STOP instruction | analysis/architecture/VBLANK_PERFORMANCE_ANALYSIS.md §3 | disasm/modules/68k/main-loop/ |
| V-INT state machine (21+ states) | analysis/architecture/VINT_STATE_HANDLERS.md | analysis/architecture/VINT_HANDLER_ARCHITECTURE.md |
| $C87E adaptive state machine (SH2 completion) | OPTIMIZATION_PLAN.md §V-INT State Machine | disasm/modules/68k/game/render/vdp_dma_frame_swap_037.asm |
| LOD culling (S-1, IMPLEMENTED) | disasm/modules/68k/game/render/object_table_sprite_param_update.asm | disasm/sections/code_1c200.asm |
| JMP trampoline pattern (relocation technique) | disasm/sections/code_2200.asm (lines 81-85) | CLAUDE.md §Architecture |
| SH2 workload reduction strategy (path to 30 FPS) | OPTIMIZATION_PLAN.md §Phase 2 | analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md |
| COMM offload cost model + failed angle_normalize | OPTIMIZATION_PLAN.md §Completed Work (lessons) | KNOWN_ISSUES.md §Abandoned Approaches |
| cmd_22 queue decoupling (Phase 4) | OPTIMIZATION_PLAN.md §Phase 4 | BACKLOG.md |
| FPS threshold model (SH2-limited) | OPTIMIZATION_PLAN.md §FPS Threshold Analysis | analysis/ARCHITECTURAL_BOTTLENECK_ANALYSIS.md |
| 30 FPS path (~15% Slave SH2 reduction via LOD culling) | OPTIMIZATION_PLAN.md §Phase 2 | BACKLOG.md |
| Rendering pipeline (V-INT → VDP compositing) | analysis/RENDERING_PIPELINE.md | analysis/SYSTEM_EXECUTION_FLOW.md |
| Assembly translation pitfalls (68K dc.w) | KNOWN_ISSUES.md §68K Assembly Translation | CLAUDE.md ground rule 4 |
| SH2 assembly pitfalls (gas assembler) | KNOWN_ISSUES.md §SH2 Assembly Translation | docs/sh1-sh2-cpu-core-architecture.md |
| Function lookup by address | analysis/FUNCTION_QUICK_LOOKUP.md (Ctrl+F) | analysis/MASTER_FUNCTION_REFERENCE.md |
| B-006 crash root cause (COMM7 collision) | analysis/architecture/MASTER_SH2_DISPATCH_ANALYSIS.md | KNOWN_ISSUES.md §COMM7 Namespace |
| VDP polling and async safety | analysis/VDP_POLLING_ANALYSIS.md | KNOWN_ISSUES.md §VDP |
| SH2 bottleneck proof (78.3% Slave, 51.89% 68K idle) | analysis/profiling/68K_BOTTLENECK_ANALYSIS.md | OPTIMIZATION_PLAN.md §Ground Truth |
| Entity/object field offset map (consolidated) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §Object/Entity Structure Offsets | Source module headers (28 annotated modules) |
| Force integration algorithm (drag, friction, air resistance) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §Force Integration Model | disasm/modules/68k/game/physics/entity_force_integration_and_speed_calc.asm |
| Drift physics (speed×steer×slope interaction) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §Drift Physics Model | disasm/modules/68k/game/camera/drift_physics_and_camera_offset_calc.asm |
| AI 4-band approach ramp (spawn distance control) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §AI 4-Band Approach Ramp | disasm/modules/68k/game/ai/ai_entity_main_update_orch.asm |
| Track boundary collision (center + 4-probe) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §Track Boundary Collision | disasm/modules/68k/game/collision/track_boundary_collision_detection.asm |
| Multi-panel tile rendering (split-screen) | analysis/RENDERING_PIPELINE.md §Multi-Panel Tile Rendering | disasm/modules/68k/game/render/sh2_multi_panel_tile_renderer.asm |
| Fixed-point math conventions (>>5, >>7, >>8, >>10) | analysis/architecture/GAME_LOGIC_AI_PHYSICS.md §Force Integration Model | Source module inline comments |
| Section packing constraint (code_6200, code_A200) | KNOWN_ISSUES.md §Section Packing | OPTIMIZATION_PLAN.md §S-4b |
| Speed lookup table (384 entries, $19DA4, only ref = speed_interpolation) | disasm/sections/code_18200.asm (lines 3464+) | disasm/modules/68k/game/physics/speed_interpolation.asm |
| entity_pos_update call sites (15+) and D2 load from A0+$06 | disasm/modules/68k/game/physics/entity_pos_update.asm line 25 | entity_render_pipeline*.asm, ai_entity_main_update_orch.asm |
| S-6 coord_transform inlining (expansion ROM relocation) | disasm/sh2/expansion/vertex_transform_optimized.asm | KNOWN_ISSUES.md §SH2 State Machine Relocation |
| A-2 Blocker 1 (FS swap timing, V-INT solution) | OPTIMIZATION_PLAN.md §A-2 Blocker 1 | docs/32x-hardware-manual.md (page 35) |
| A-2 Blocker 2 (SH2 render trigger at $060008A0) | OPTIMIZATION_PLAN.md §A-2 Blocker 2 | disasm/sections/code_20200.asm (offset $208A0) |
| SH2 Master cmd $01 handler ($060008A0) — render trigger | disasm/sections/code_20200.asm (offset $208A0) | analysis/68K_SH2_COMMUNICATION.md |

---

## Section 5: Query Protocol

This index is the Navigator agent's sole knowledge source.
The Navigator answers two query types only.

### TYPE 1 — "Where is X?"

Navigator response format: `[file] § [section or heading]`

Use the **Section 4 cross-reference table** above as the primary lookup for common topics.

Examples:
- "Where is the Slave SH2 polling interval documented?"
  → `analysis/COMM_REGISTERS_HARDWARE_ANALYSIS.md § Slave Command Polling`
- "Where is the SDRAM offset formula?"
  → `CLAUDE.md § ROM Address Mapping` + `KNOWN_ISSUES.md § SDRAM offset formula`

### TYPE 2 — "Is there a known pitfall for X?"

Navigator response format: `KNOWN_ISSUES.md § [section] — [one-line summary]`

Example:
- "Is there a known pitfall for .align in SH2 gas?"
  → `KNOWN_ISSUES.md § SH2 gas .align N — power-of-2: .align 2 = 4-byte boundary`

### What the Navigator does NOT do

- Never answers "What is X?" from memory
- Never summarizes document content
- Never loads additional files speculatively
- If something is not in this index: "Not in index. Most likely: [best candidate file]"

### Current project state

**Backlog status, expansion ROM map, and build state are NOT tracked here.**
They go stale after every session.
Read `BACKLOG.md` directly — it is always current.

### index.md Maintenance

After any session where new facts are established:
- New pitfall discovered → add to Section 3
- New architectural fact confirmed → add to Section 2
- New document created → add to Section 1 + Section 4 cross-reference
- Outdated entry found → correct or remove it

---

## Appendix: Critical DO/DON'T

### NEVER
- Write arbitrary data to COMM1 ($A15122 / $20004022)
- Write game command bytes to COMM7
- Assume SH2 can access $FF0000 or nearby Work RAM
- Overwrite SH2 addresses without scanning for `$Dnxx` literal pool references
- Combine multiple SH2 patches without testing each in isolation
- Use cached COMM addresses ($00004020) — always use cache-through ($20004020)
- Assume $0600xxxx = file offset $xxxx (it's $20000 + xxxx)
- Offload small, frequently-called functions via synchronous COMM (overhead >> computation saved)

### ALWAYS
- Read KNOWN_ISSUES.md before touching COMM registers or SH2 patches
- Read COMM_REGISTERS_HARDWARE_ANALYSIS.md before designing any COMM protocol
- Verify assembled bytes against original ROM with `python3`
- Test with `make clean && make all` after every change
- Test with PicoDrive for at minimum 189 frames covering race mode
- Use FUNCTION_QUICK_LOOKUP.md (Ctrl+F) for address lookups
- Profile before and after with libretro-profiling tools

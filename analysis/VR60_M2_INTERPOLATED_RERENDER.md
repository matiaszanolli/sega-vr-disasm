# VR60 M2 — Camera-Interpolated Re-Render (design, v1)

**Created:** 2026-10-21
**Status:** v1 implementation in progress; nothing promoted
**Parent:** Roadmap v2 M2 in [VR60_ROADMAP.md](../VR60_ROADMAP.md)

## Measured basis (M1)

- One picture per 3-frame logic tick (20/sec, every hold exactly 3 frames).
- 1P tick: state 0 (`state_disp_004cb8`+`$004CDA`) submits the only render
  (`mars_dma_xfer_vdp_fill`: descriptor DREQ + cmd `$02`); state 4
  (`call_subs_advance_game_state`, `$004D00`) is light (sound, counter, comm
  guard); state 8 (`game_frame_orch_013`) is full logic; V-INT `$0054` swaps
  gated on COMM1_LO bit 0 and resets `$C87E`.
- The Slave idles 43% of instructions; the 68K is ~16–32% busy — there is
  machine capacity for one more render per tick.
- Historical A-2 (`camera_interpolation_60fps.asm`, 2P path) proved the inline
  swap sequence and snapshot mechanics but never re-triggered a render; its
  re-DMA alone produced no extra picture, consistent with our cadence
  measurement. It also contains a deliberate wrong-source diagnostic copy —
  do not reuse it verbatim.

## v1 mechanism (per tick, 1P path only)

Hook: replace the 8 bytes at `$004D0A`–`$004D11` (`jsr sh2_comm_check_cond_guard(pc)` +
`addq.w #4,($FFFFC87E).w`) of `call_subs_advance_game_state` with
`jmp vr60_m2_state4_rerender` + `nop` under `VR60_M2_RERENDER` (same selector pattern as
the D-1 hook site; both branches exactly 8 bytes). The hook then performs the stock work
plus the M2 sequence:

1. `jsr $00885906` (sh2_comm_check_cond_guard, absolute — stock behavior preserved).
2. **Inline swap, gated:** `btst #0,$A15123`; if set: `bclr`, toggle `$FFC80C`, toggle FS
   (`$A1518B`). This presents render #1 of this tick (it completed during frame 1–2; if
   not done, skip — stock cadence for this tick, no state changed).
3. **Maintain snapshots:** prev `$FF6080` ← curr `$FF6090` ← staged camera `$FF6100`
   (8 words each, MOVEM). First tick: prev=curr ⇒ average is identity.
4. **Lerp phase 1/2:** average prev/curr word-wise into `$FF6100` (the game's own
   `camera_avg` concept; per-word `asr.w #1`).
5. **Submit render #2**, fail-safe: only if COMM0_HI (`$A15120`) is idle (single check, no
   loop — bounded like every handler in this project); then `jsr $008828C2`
   (`mars_dma_xfer_vdp_fill`): re-DMA the `$FF6000` block (now carrying the averaged
   camera) and submit cmd `$02`. The SH2s render #2 into the buffer freed by the step-2
   toggle.
6. Stock tail: `addq.w #4,($FFFFC87E).w`; `move.w #$0010,$00FF0008`; `rts` (the dispatcher
   entered via `jmp (A1)`, so the original return address is on the stack).

The stock V-INT `$0054` at state 8 later consumes render #2's done-signal and swaps again.
Two gated swaps per tick ⇒ up to two distinct pictures per tick (→ ~40/sec if capacity
allows; every gate that misses simply keeps the previous picture — the retail stall-retry
degradation, no logic change).

## Determinism and safety properties

- Logic chronology untouched: the hook runs in state 4, calls the stock guard first, and
  the state-8 logic frame is byte-identical stock (D-1 selector keeps the state-8 site
  stock). Interpolated values never feed back into game state — the averaged camera goes
  only into the render submission.
- Every added step is conditional on a done/idle gate; the failure mode of any missed gate
  is exactly stock behavior for that tick.
- COMM discipline: only COMM1_LO bit 0 read/cleared (the system done bit, exactly as the
  stock frame swap does), COMM0_HI read-only; no COMM7, no new command namespace — cmd
  `$02` via the stock `C8A8` staging.
- Registers: D0–D3, A0–A2 scratch only, matching the state-handler convention; the hook
  ends with its own `rts`.

## v1 results (2026-10-21) — mechanism works, camera premise was wrong

The v1 pair built and ran cleanly: CONTROL byte-identical to the M0 default
(`229c4595…`); ACTIVE SHA-256 `bc8d04eb…b14b316` (unrolled-average build), delta confined
to the 8-byte selector site (`4EF9 0001CC00 4E71` at `$004D08`) and the module at file
`$01CC00`. On the VR60-005 fixture over frames 360–719:

- **State machine intact:** `$C87E` counts exactly 120/120/120 across states 0/4/8, valid
  cycle order, same 20 Hz tick — same as CONTROL (phase-offset by one frame after the
  load boundary; the stall semantics allow one-time re-phasing).
- **Cadence unchanged: 20.0 pictures/sec, every hold exactly 3 frames.** Render #2 was
  submitted but produced a byte-identical picture.
- **Root cause (measured):** the A-2 "camera parameter buffer" at `$FF6100` is dead on the
  1P path — first word constant `$0001`, `$FF6102/$FF6108/$FF610A` constant, and
  `$FF6104/$FF6106` change only ~every 10 frames (not per-tick camera motion). Averaging a
  constant with itself yields the same camera, hence the same picture. The A-2 header
  described the 2P pipeline (`camera_snapshot_wrapper`), which does not run in 1P.

### v2 prerequisite: find the real 1P camera source

**Answered 2026-10-21 from the existing census log** (no new capture): the Master SH2
writes a constant chase-camera matrix at `$0600CA00-$0600CAFC` once per tick (every value
identical across 20 ticks — the camera is car-relative and static), and the DREQ-delivered
scaffold at `$0600C100+` is near-static. The per-tick DYNAMIC render inputs are **~50 words
in `$0600C200-$0600C600`** (68K WRAM `$FF6200-$FF65FF`): per-entity world coordinates
stepping smoothly (~±$45/tick) every tick, with the slow counters (`$0600C8DC/$C8DE/$C89A`)
outside that window. Averaging the whole 1 KB window is therefore self-selecting.

### v2/v3/v4 results (2026-10-21)

- **v2** (in-place window averaging, prev at `$FF6B40`): wedged instantly — state stuck at
  `$000C`, frozen picture. **v3** (restore-after-DMA): same wedge. Root cause: cold start —
  the prev buffer began as zeros, so the first tick halved every coordinate.
- **v4** (cold-start init `prev := win`; mutate only when submitting; restore after the
  synchronous push): **healthy** — state cycle exactly 120/120/120 across 0/4/8, cadence
  20.2/sec identical to stock, no corruption. But cadence still 20.2/sec.
- **Measured wall:** hook-internal counters (`$FF6B3A` swap-gate hits, `$FF6B3C`
  submissions) both read **1 after 420 frames** — the only COMM1_LO done-bit seen at
  state 4 was the leftover from the savestate. Render #1 (submitted at state 0) never
  completes by mid-frame-2: it spans ~2.3 frame-equivalents (M1), finishing during frame
  3 where V-INT `$0054` consumes the bit. **A done-gated mid-tick re-render cannot fire.**

### v5 direction (next session)

**Superseded 2026-10-21 (later session) — three new measured facts:**

1. **The COMM0 single-in-flight wall (corrects the v4 diagnosis).** v4's submission
   counter read 1 not because of the done-gate path alone: COMM0_HI stays set for the
   entire render — handlers clear COMM0 only at completion (`$060043FC`, together with the
   done bit). At state 4 the render submitted at state 0 is still in flight, so COMM0 is
   never idle there, and writing COMM0 mid-flight loses the new command to the completion
   clear. One render per COMM lane per tick is a stock-architecture invariant.
2. **The render page is address bit 17, selected by per-record parity words.** The core's
   `sh2_write16_dramN` maps address bit `$20000` to the DRAM page; the SH2 code never
   reads FS and carries no page literal. The page choice arrives as data: per-tick 0↔1
   alternating words in the object array (`$0600C3F8/$C4AC/$C4E8/$C524/$C560/$C59C`,
   stride `$3C`), read once per tick by the Master's record loop (`$06001DA4`,
   `CMP/EQ #0/BT` with `ADD #$3C,R14`). The 68K render-prep writes the tick parity into
   the records; the renderer targets the parity page.
3. **Scratch SDRAM exists:** the census shows `$06009ADC-$0600C000` never touched across
   420 racing frames (also `$0600D360-$0600D810`, `$0600F6A0-$0600FF4C`); prev-snapshot
   scratch at `$0600B400-$0600B7FF` (1 KB) is clear of the dormant `$0600BC00` mailbox.
   The 68K-side window `$FF6200-$FF65FF` is the 15-entry object array (60 B stride,
   MEMORY_MANAGEMENT §2) — consistent with its ~50 dynamic coordinate words.

**v5 architecture (SH2-side double-render):**

- Replace the Master jump-table entry for cmd `$02` (file `$20788`, entry `[2]` →
  `$06000CFC`) with an expansion-ROM wrapper — the proven cmd `$3E` table-entry pattern.
  Wrapper (R0/R1 contract at entry; balanced R15 push/pop of R2–R7 internally):
  1. `JSR` the stock handler → render #1 on the parity page, full stock completion.
  2. Snapshot the SDRAM dynamic window (`$0600C200-$0600C600`) to `$0600B400`
     (cold-start: first call snapshots only, no second render); average window with the
     snapshot — SDRAM-side, so no WRAM mutation and no restore (the next tick's DREQ
     push rewrites the block wholesale).
  3. Flip the page-parity words in the SDRAM block so render #2 targets the other DRAM
     page (verify the complete parity-word list across tracks/scenes first — the six
     above are from one window of one track).
  4. `JSR` the stock handler again → render #2, interpolated, other page. Its internal
     completion sets the done bit a second time — the second consumer is the 68K hook's
     done-gated inline swap.
- 68K state-4 hook shrinks to: stock guard call + done-gated inline swap (v4's part 1,
  unchanged) + stock tail. No COMM0 submission from the 68K, no WRAM mutation.
- **Open hazard to resolve before coding:** render #2 spans into the next tick; its
  internal completion's COMM0 clear can eat the next state-0 submission (deadlock at the
  state-8 stall). Mitigation: the second call must skip the stock completion — a
  single-branch redirect of the handler's completion call (`$060043FC`) to an expansion
  stub gated on a phase flag; the wrapper then performs the completion itself after
  render #2. Locate the exact completion-call site in the `$06000CFC` chain first and
  literal-pool-scan it (Ground Rule 10).
- FS/parity invariant: parity picks the render page, FS picks the display page; the
  state-4 inline swap flips FS between the two completions so pictures alternate. Both
  parities derive from the same tick parity in stock — the wrapper's flip keeps them
  opposed to FS at render time.
- Expected outcome: two done bits, two gated swaps per tick → up to ~2 pictures/tick;
  serialized renders cost ~2× render time (tick may stretch to 4–5 frames — the V-INT
  stall-retry absorbs it), so net cadence anywhere from ~24 to 40 pictures/sec depending
  on overlap; every miss degrades to stock.

### Instrument/tooling findings (2026-10-21)

- **Core teardown defect:** the vendored PicoDrive's FAME idle-detection teardown
  (`SekFinishIdleDet` → `idledet_ptrs` walk) segfaults at `retro_deinit` after running the
  M2 ACTIVE ROM (host-side only; emulation completes; hook-ROM and CONTROL exit cleanly).
  Suspect: a bad `m68k_read16_map`-derived target registered for newly-executed code.
  Artifact loss was fixed in the frontend (row-at-a-time flush of `VRD_RAM_TRACE`), so the
  crash is now cosmetic for measurement; the core defect itself is open.
- The project's own `m68k_disasm.py` renders the MOVEM load opcode (`4CDx`) as a store —
  verified against working code in `boot/init_sequence.asm`; do not trust its MOVEM
  direction display when hand-verifying encodings.


### v5/v5.1 implementation results (2026-10-21, third session)

Built and measured: wrapper (`disasm/sh2/expansion/m2_cmd02_wrapper.s`, 240 B at file
`$305000`), completion gate (`m2_completion_gate.s`, 40 B at file `$024900` inside the
racing-unused reciprocal-table blob), jump-table entry patch (file `$20788`), completion
detour (file `$0243FC` `$D105 -> $A280`), 68K hook reduced to the done-gated swap.
ACTIVE delta confined to exactly these regions; CONTROL stays `229c4595…`. Three
stock-architecture discoveries drove two redesigns:

1. **Handlers are not JSR-composable.** The cmd `$02` handler exits via
   `MOV.L <completion>,R0 / JMP @R0` with `LDS.L @R15+,PR` in the **delay slot** — its
   completion RTS returns straight to the dispatcher. v5's plain `JSR` wrapper therefore
   leaked its 28-byte frame on every command: stack exhaustion at ~2,300 ticks, wedge at
   state `$000C` with both SH2s idle (measured: healthy cycling until ~frame 200, then
   degradation exactly when the ~64 KB stack walked off). v5.1 redirects PR
   (`LDS cont,PR` before each `JSR`) so the completion's RTS lands back in the wrapper —
   stack-safe.
2. **Savestate loading wipes all SDRAM-side patches** (verified by direct reads after
   load: table[2], detour, gate all stock). The VR60-005 fixture therefore cannot
   exercise any SDRAM-patched build; v5+ must be measured from organic racing.
   Additionally, the 68K-only leftover (swap hook) alone deadlocks on that fixture: it
   consumes the savestate's leftover done bit that the V-INT `$0054` gate needs, and
   with no in-flight render to produce a fresh done the state machine locks at `$000C`
   (state 12 = the swap-wait state: display handler + `$FF0008=$54` retry).
3. **The done-bit consumer model is fragile at boundaries.** Stock survives done-bit
   shortfalls only because a render is always in flight; any consumer that steals a
   done bit without a guaranteed future producer can deadlock the state machine.

v5.1 organic (autoplay) measurement: the machine stays healthy through at least ~2,300
frames, reaches racing, and the **Master runs at ~306K cycles/frame (80% —
double-rendering is really happening**, vs 38% stock) — but the state machine degrades
(`$C87E` parked at 0; the 68K spends the stretched tick inside `mars_dma`'s unbounded
`.wait_ack`, since the ACK arrives only at completion of the now ~2x-long wrapper run)
and the captured window shows a frozen picture (1 distinct hash over 360 frames). No
extra displayed pictures yet.

**Next unit (v5.2):** diagnose the freeze in situ — capture an organic savestate ON the
v5.1 ACTIVE build (debugger `joypad` plus a menu-navigation timeline, or extract the
frontend's autoplay input recipe), then inspect COMM/phase/window state at the freeze.
Likely fixes: (a) the wrapper must set the COMM1 ACK bit early (stock handlers ACK
before rendering — verify where) so the 68K's `.wait_ack` does not serialize the tick;
(b) verify the parity flip actually alternates render pages (compare both DRAM pages
before/after a render); (c) confirm the V-INT `$0054` swap sees the wrapper's second
done bit.

### v5.2–v5.4 results (2026-10-21, fourth session) — the full-handler path is dead

Fixes applied and verified along the way:

- **Phase word → COMM3 low** (`$20004027`): the old SDRAM phase at `$0600B7FE` was
  written by organic play (`$FFF4` observed) — SDRAM "gaps" are fixture-specific; a COMM
  register cannot be silently scene-allocated (census: COMM3–6 untouched in racing).
- **Prev/snap snapshots → `$2601E000`/`$2601E400`** (upper-SDRAM census gaps).
- **`MOV #imm8` sign-extends**: `mov #255,r4` loaded **-1**, and the interpolation loop
  walked the entire address space writing averaged garbage (COMM registers included) —
  the v5.1-era freeze and Slave crash. Loop counts must stay ≤ 127 (pair-unroll used).
- Interpolation made delta-classified (v5.3): only words with |t−p| ≤ `$800` are
  averaged; 0↔1 words flip; everything else is kept.

**Bisection of the remaining abort** (organic savestate captured ON the ACTIVE build —
the debugger `joypad` menu timeline reproduces the autoplay recipe):

- Second render disabled (cold path only): **machine fully healthy** at the old freeze
  point — Master in its dispatch poll, Slave delaying. The wrapper's entry, PR-hijack,
  stack discipline, snapshot, and completion are all proven safe.
- Second render enabled, flip disabled, conservative interp: **same abort** —
  `BRA`-to-self at `$06000330` with R14 on the last batch-3 record (`$0600C59C`).
- v5.4 (entry snapshot + post-render restore of the whole descriptor window): **same
  abort**. The stock handler rewrites record fields in place (measured: 2,268 Master
  writes into `$0600C200-$C5FF` from the record loop), and restoring them is not
  enough.

**Root cause (measured): the cmd `$02` handler is a one-shot consumer of ~103 KB of
SDRAM working state** — the Master's racing write set spans 403 pages
(`$0600C000-$CF00` block transforms, `$0600D800-$E900`, the `$0601CB70-$201C0`
descriptor build area, `$06018000-$1BFFF` geometry staging, `$06010000-$11600` arrays,
`$0600F400`/`$0600FF00` hot zones). A second invocation without a fresh DREQ push walks
consumed state into the record loop's abort guard. Snapshotting ~100 KB per tick is not
viable.

**Decision (M2 pivot):** the second picture cannot come from re-running the full stock
handler. M2's remaining options are (a) parameterize the existing pipeline to emit two
pictures per handler run (page/phase per pass — M4-grade renderer surgery, informed by
the now-complete write-set map), or (b) accept the interpolated frame as a quality
supersample at 20/sec and treat extra cadence as M4's problem. The v5.4 wrapper, gate,
and tooling remain in-tree as the working substrate for (a).

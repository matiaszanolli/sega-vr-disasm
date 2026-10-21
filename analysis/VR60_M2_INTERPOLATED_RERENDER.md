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

Drop the done-gate for the *submission* (keep COMM0-idle only — COMM0_HI clears when the
Master accepts the command, quickly): at state 4 submit render #2 with the interpolated
window while render #1 still runs — the two renders pipeline (the Slave's 43% poll-idle
and the Master's slack absorb some of the overlap), each completion sets the done bit,
and swap points must then consume two done-bits per tick (V-INT `$0054` plus one inline
swap gated on done). If the overlap saturates the SH2s, ticks degrade to stock cadence —
the fail-safe shape stays. This needs a fresh design pass (buffer targeting of two
in-flight renders is the hard part: the renderer's back-buffer selection must alternate
per render, which may follow FS at submission time — verify before coding).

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


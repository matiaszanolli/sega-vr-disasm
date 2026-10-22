/*
 * m2_cmd02_wrapper: VR60 M2 v5.1 Master-side double-render wrapper (cmd $02)
 * ROM file offset: 0x305000 (expansion ROM)  ->  SH2 address 0x02305000
 *
 * Installed as jump-table entry [2] (file $20788) in VR60_M2_RERENDER builds.
 * Called by the Master dispatch loop like the stock handler: JSR @R0 with
 * PR=$0600474; dispatch contract -> clobber only R0/R1 outside this frame
 * (R2-R7 pushed/popped here, R8/GBR untouched).
 *
 * CRITICAL stock fact (measured 2026-10-21): the cmd $02 handler does NOT
 * return to its JSR caller. It exits via `MOV.L <completion>,R0 / JMP @R0`
 * with `LDS.L @R15+,PR` in the delay slot, so completion's RTS goes straight
 * back to the dispatcher. A plain JSR from a wrapper therefore leaks the
 * wrapper's stack frame on every command (28 B/tick -> stack exhaustion at
 * ~2300 ticks, wedge at state $000C with both SH2s idle — observed).
 *
 * This wrapper is made composable by PR redirection: before each handler
 * call, LDS a wrapper continuation into PR. The handler saves/pops that PR
 * around its body, so its tail-jump lands in the completion and the
 * completion's RTS returns to the continuation.
 *
 * Per invocation:
 *   1. PR=cont1; JSR stock handler -> render #1 (tick-true) with the stock
 *      completion (COMM0 clear + done set; the completion entry detour at
 *      $060043FC passes for phase != 2).
 *   2. Cold start (phase word not 1 or 2): snapshot the dynamic window into
 *      the prev buffer, restore, and return (no second render).
 *   3. Interpolate the SDRAM window $2600C200-$2600C5FF word-wise to phase
 *      1/2 against the previous-tick snapshot at $2600B400, rotating the
 *      snapshot. Words that toggle 0<->1 against the snapshot and are 0 or 1
 *      are page-parity words: flip instead of averaging (self-detecting).
 *   4. phase=2; PR=cont2; JSR stock handler again -> render #2
 *      (interpolated, other DRAM page). The completion gate skips the stock
 *      completion, so the RTS returns to cont2 directly.
 *   5. Wrapper completion: set the done bit; clear COMM0 only when no NEW
 *      command is pending (a pending submission must never be eaten).
 *   6. Restore, RTS to the dispatcher.
 *
 * All shared-data accesses use cache-through mirrors (Ground Rule 8).
 */

.section .m2w,"ax"
.align 2

m2_cmd02_wrapper:
        sts.l   pr,@-r15
        mov.l   r2,@-r15
        mov.l   r3,@-r15
        mov.l   r4,@-r15
        mov.l   r5,@-r15
        mov.l   r6,@-r15
        mov.l   r7,@-r15

        /* --- entry snapshot: the window is fresh (DREQ pushed before the
         * dispatch); preserve the pre-render state because the stock
         * handler destructively rewrites record fields in place (measured:
         * ~2.3k Master writes from the record loop per window). --- */
        mov.l   L_block,r1
        mov.l   L_snap,r2
        mov     #3,r4
        shll8   r4
        add     #64,r4                 /* 832 longs = 0xD00 bytes */
entry_snap:
        mov.l   @r1+,r0
        mov.l   r0,@r2
        add     #4,r2
        dt      r4
        bf/s    entry_snap
        nop

        /* --- render #1: stock handler + stock completion, PR -> cont1 --- */
        mov.l   L_cont1,r0
        lds     r0,pr
        mov.l   L_orig,r0
        jsr     @r0
        nop
cont1:
        /* --- restore the pre-render window (undo the destructive pass) --- */
        mov.l   L_block,r1
        mov.l   L_snap,r2
        mov     #3,r4
        shll8   r4
        add     #64,r4
restore_loop:
        mov.l   @r2+,r0
        mov.l   r0,@r1
        add     #4,r1
        dt      r4
        bf/s    restore_loop
        nop

        /* --- cold start? phase must be exactly 1 or 2 to be warm --- */
        /* The double render is gated off by default: build the wrapper with
         * --defsym VR60_M2_DOUBLE=1 to enable it. Measured 2026-10-21: with
         * the full-block restore the pass-2 trap is gone but the handler
         * still hangs in its pointer-chase loop at $0600116C — the handler's
         * per-pass consumed state extends beyond any bounded restore set. */
.ifdef VR60_M2_DOUBLE
        mov.l   L_phase,r0
        mov.b   @r0,r1
        mov     #1,r2
        cmp/eq  r2,r1
        bf      not_warm1
        nop
        bra     warm
        nop
not_warm1:
        mov     #2,r2
        cmp/eq  r2,r1
        bf      not_warm2
        nop
        bra     warm
        nop
not_warm2:
.else
        bra     rotate
        nop
.endif
        mov     #1,r1
        mov.b   r1,@r0                 /* phase = 1 */
        bra     rotate                  /* no second render on the first tick */
        nop

warm:
        /* --- conservative interpolation of the dynamic window ---
         * Rule per word (t = window, p = previous tick):
         *   d = t - p (signed)
         *   d == +1 or -1, and t is 0 or 1       -> page-parity word: flip
         *   |d| <= $800                          -> coordinate: average (t+p)/2
         *   otherwise (incl. d == 0)             -> keep t unchanged
         * The v5.2 blind average corrupted type/dispatch fields (big one-tick
         * deltas) and drove the stock record loop into its abort spin at
         * $06000330 with R14 on the last record — words must be classified
         * by delta magnitude, not averaged wholesale. */
        mov.l   L_win,r1
        mov.l   L_prev,r2
        mov     #-1,r5                  /* constant: d == -1 test */
        mov     #8,r6
        shll8   r6                      /* r6 = $800 threshold */
        mov     #127,r4                 /* 128 pairs = 256 words (imm8 is
                                          sign-extended: never use #>127) */

word_loop:
        mov.w   @r1,r0                 /* t = win[i] */
        exts.w  r0,r0
        mov.w   @r2,r3                 /* p = prev[i] */
        exts.w  r3,r3
        mov.w   r0,@r2                 /* prev[i] = t */
        sub     r3,r0                  /* d = t - p */
        cmp/eq  #1,r0
        bt      pchk_a
        nop
        cmp/eq  r5,r0
        bt      pchk_a
        nop
        cmp/pl  r0                     /* d >= 0 ? */
        bf      dneg_a
        nop
        cmp/gt  r6,r0                  /* d > $800 ? */
        bf      average_a
        nop
        bra     keep_a
        nop
dneg_a:
        neg     r0,r0                                      /* |d| */
        cmp/gt  r6,r0
        bf      average_a
        nop
        bra     keep_a
        nop
pchk_a:
        /* parity candidate: t must be exactly 0 or 1 */
        mov.w   @r2,r0
        cmp/eq  #0,r0
        bt      doflip_a
        nop
        cmp/eq  #1,r0
        bf      keep_a
        nop
doflip_a:
        xor     #1,r0
        bra     store_a
        nop
average_a:
        mov.w   @r2,r0                 /* t */
        add     r3,r0
        shar    r0                     /* signed (t+p)/2 */
store_a:
        mov.w   r0,@r1
keep_a:
        add     #2,r1
        add     #2,r2
        mov.w   @r1,r0                 /* t = win[i] */
        exts.w  r0,r0
        mov.w   @r2,r3                 /* p = prev[i] */
        exts.w  r3,r3
        mov.w   r0,@r2                 /* prev[i] = t */
        sub     r3,r0                  /* d = t - p */
        cmp/eq  #1,r0
        bt      pchk_b
        nop
        cmp/eq  r5,r0
        bt      pchk_b
        nop
        cmp/pl  r0                     /* d >= 0 ? */
        bf      dneg_b
        nop
        cmp/gt  r6,r0                  /* d > $800 ? */
        bf      average_b
        nop
        bra     keep_b
        nop
dneg_b:
        neg     r0,r0                                      /* |d| */
        cmp/gt  r6,r0
        bf      average_b
        nop
        bra     keep_b
        nop
pchk_b:
        /* parity candidate: t must be exactly 0 or 1 */
        mov.w   @r2,r0
        cmp/eq  #0,r0
        bt      doflip_b
        nop
        cmp/eq  #1,r0
        bf      keep_b
        nop
doflip_b:
        xor     #1,r0
        bra     store_b
        nop
average_b:
        mov.w   @r2,r0                 /* t */
        add     r3,r0
        shar    r0                     /* signed (t+p)/2 */
store_b:
        mov.w   r0,@r1
keep_b:
        add     #2,r1
        add     #2,r2
        dt      r4
        bf/s    word_loop
        nop

        /* --- render #2: stock handler, completion gated, PR -> cont2 --- */
        mov.l   L_phase,r0
        mov     #2,r1
        mov.b   r1,@r0
        mov.l   L_cont2,r0
        lds     r0,pr
        mov.l   L_orig,r0
        jsr     @r0
        nop
cont2:
        /* --- wrapper completion (phase back to 1) --- */
        mov.l   L_phase,r0
        mov     #1,r1
        mov.b   r1,@r0
        mov.l   L_comm1lo,r1
        mov.b   @r1,r0
        or      #1,r0
        mov.b   r0,@r1                 /* done bit set */
        mov.l   L_comm0hi,r1
        mov.b   @r1,r0
        tst     r0,r0
        bt/s    clear_comm0
        nop
        bra     restore                /* pending command: never eat it */
        nop
clear_comm0:
        mov     #0,r0
        mov.b   r0,@r1

rotate:
        /* prev := snap (this tick's originals) for the next interpolation */
        mov.l   L_snap,r1
        mov.l   L_prev,r2
        mov     #3,r4
        shll8   r4
        add     #64,r4
rotate_loop:
        mov.l   @r1+,r0
        mov.l   r0,@r2
        add     #4,r2
        dt      r4
        bf/s    rotate_loop
        nop

restore:
        mov.l   @r15+,r7
        mov.l   @r15+,r6
        mov.l   @r15+,r5
        mov.l   @r15+,r4
        mov.l   @r15+,r3
        mov.l   @r15+,r2
        lds.l   @r15+,pr
        rts
        nop

        .align 2
L_orig:         .long 0x06000CFC        /* stock cmd $02 handler (SDRAM) */
L_win:          .long 0x2600C200        /* dynamic window, cache-through */
L_block:        .long 0x2600C000        /* full DREQ block landing, cache-through */
L_snap:         .long 0x2601E000        /* this tick's pre-render block snapshot */
L_prev:         .long 0x2601F000        /* previous tick's original block */
L_phase:        .long 0x20004027        /* phase byte: COMM3 low — hardware reg, never scene-allocated */
L_comm1lo:      .long 0x20004023        /* COMM1_LO (done bit 0) */
L_comm0hi:      .long 0x20004020        /* COMM0_HI (command pending) */
L_cont1:        .long cont1
L_cont2:        .long cont2

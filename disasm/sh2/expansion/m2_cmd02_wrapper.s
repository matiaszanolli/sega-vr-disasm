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

        /* --- render #1: stock handler + stock completion, PR -> cont1 --- */
        mov.l   L_cont1,r0
        lds     r0,pr
        mov.l   L_orig,r0
        jsr     @r0
        nop
cont1:
        /* --- cold start? phase must be exactly 1 or 2 to be warm --- */
        mov.l   L_phase,r0
        mov.w   @r0,r1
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
        mov     #1,r1
        mov.w   r1,@r0                 /* phase = 1 */
        mov.l   L_win,r1
        mov.l   L_prev,r2
        mov     #127,r4
snap_loop:
        mov.l   @r1+,r0
        mov.l   r0,@r2
        add     #4,r2
        dt      r4
        bf/s    snap_loop
        nop
        bra     restore
        nop

warm:
        /* --- interpolate window + rotate snapshot + flip parity words --- */
        mov.l   L_win,r1
        mov.l   L_prev,r2
        mov     #255,r4                /* 256 words */
word_loop:
        mov.w   @r1,r0                 /* t = win[i] */
        mov.w   @r2,r3                 /* p = prev[i] */
        mov.w   r0,@r2                 /* prev[i] = t */
        xor     r3,r0                  /* t ^ p */
        cmp/eq  #1,r0
        bf      do_interp
        nop
        mov.w   @r2,r0                 /* t again */
        cmp/eq  #0,r0
        bt      do_flip
        nop
        cmp/eq  #1,r0
        bf      do_interp
        nop
do_flip:
        xor     #1,r0                  /* 0<->1 */
        mov.w   r0,@r1
        bra     word_next
        nop
do_interp:
        mov.w   @r2,r0                 /* t */
        exts.w  r0,r0
        exts.w  r3,r3                  /* p */
        add     r3,r0
        shar    r0                     /* signed (t+p)/2 */
        mov.w   r0,@r1
word_next:
        add     #2,r1
        add     #2,r2
        dt      r4
        bf/s    word_loop
        nop

        /* --- render #2: stock handler, completion gated, PR -> cont2 --- */
        mov.l   L_phase,r0
        mov     #2,r1
        mov.w   r1,@r0
        mov.l   L_cont2,r0
        lds     r0,pr
        mov.l   L_orig,r0
        jsr     @r0
        nop
cont2:
        /* --- wrapper completion (phase back to 1) --- */
        mov.l   L_phase,r0
        mov     #1,r1
        mov.w   r1,@r0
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
L_prev:         .long 0x2600B400        /* prev snapshot, cache-through */
L_phase:        .long 0x2600B7FE        /* phase word, cache-through */
L_comm1lo:      .long 0x20004023        /* COMM1_LO (done bit 0) */
L_comm0hi:      .long 0x20004020        /* COMM0_HI (command pending) */
L_cont1:        .long cont1
L_cont2:        .long cont2

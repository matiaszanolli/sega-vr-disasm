/*
 * m2_completion_gate: VR60 M2 v5 completion detour for hw_init_short's
 * completion entry (SDRAM $060043FC, ROM file $0243FC).
 * Gate code lives at SDRAM $06004900 (ROM file $024900, inside the
 * reciprocal-table blob, which is never accessed during racing).
 *
 * Patch: file $0243FC $D105 -> $A280 (BRA +$0x280 to here); the displaced
 * MOV.L load is replicated on the pass path, and the original delay-slot
 * word $E000 (MOV #0,R0) stays at $0243FE and executes before the branch.
 *
 * phase != 2: replicate the displaced load (R1 = $20004020 from the original
 *             literal at $06004414) and resume the stock body at $06004400.
 *             The far resume uses a register jump through a literal because
 *             the assembler cannot PC-relativize an absolute target.
 * phase == 2: RTS immediately — the completion (COMM0 clear + done set) is
 *             skipped for the wrapper's second render; the wrapper performs
 *             its own submission-safe completion.
 *
 * Master-only code (the Slave never fetches $060043xx — census-verified).
 * Clobbers R0/R1 only, matching the stock completion's footprint.
 */

.section .m2gate,"ax"
.align 2

m2_completion_gate:
        mov.l   G_phase,r0
        mov.b   @r0,r0
        cmp/eq  #2,r0
        bt      gate_skip
        nop
        mov.l   G_comm0,r1     /* displaced MOV.L: original loads $06004414 */
        bra     far_resume     /* nearby branch; register jump below */
        nop
gate_skip:
        rts
        nop
far_resume:
        mov.l   G_body,r0
        jmp     @r0            /* resume stock body at $06004400 */
        nop

        .align 2
G_phase:        .long 0x20004027        /* COMM3 low */
G_comm0:        .long 0x20004020
G_body:         .long 0x06004400

/*
 * cmd22_dmac — DMAC-Accelerated Block Copy Handler (cmd $22)
 * Expansion ROM Address: $301240 (SH2: $02301240)
 *
 * Replaces stock word-by-word CPU block copy with SH7604 DMAC transfers.
 * One DMAC transfer per row (framebuffer has $0200 stride).
 *
 * STATUS: ACTIVE — installed at cmd $22 jump table entry ($020808 → $02301240)
 */

.section .text
.align 2

cmd22_dmac:
    sts.l   pr,@-r15

.param_read:
    mov.b   @(6,r8),r0
    extu.b  r0,r2
    mov.b   @(5,r8),r0
    extu.b  r0,r1
    mov.b   @(7,r8),r0
    extu.b  r0,r3
    mov.w   @(8,r8),r0
    extu.w  r0,r4
    mov.w   @(10,r8),r0
    mov     r0,r5
    mov.w   @(12,r8),r0
    extu.w  r0,r6

    mov     #0,r0
    mov.b   r0,@(1,r8)

    shll16  r3
    or      r4,r3
    mov.l   .L_a0_prefix,r7
    or      r7,r3

    shll16  r5
    or      r6,r5
    shll8   r5
    shlr8   r5
    mov.l   .L_a1_prefix,r7
    or      r7,r5

    mov.w   .L_stride,r6

.row_loop:
    mov     r3,r0
    mov.l   .L_sar0,r4
    mov.l   r0,@r4

    mov     r5,r0
    mov.l   .L_dar0,r4
    mov.l   r0,@r4

    shlr    r1
    mov.l   .L_tcr0,r4
    mov.l   r1,@r4

    mov.l   .L_chcr0,r4
    mov.b   @r4,r0
    and     #2,r0
    bt      .L_arm_dmac

    and     #253,r0
    mov.b   r0,@r4

.L_arm_dmac:
    mov.l   .L_chcr0_value,r0
    mov.l   .L_chcr0,r4
    mov.l   r0,@r4

    mov     #1,r0
    mov.l   .L_dmaor,r4
    mov.b   r0,@r4

.L_wait_te:
    mov.l   .L_chcr0,r4
    mov.b   @r4,r0
    and     #2,r0
    bf      .L_wait_te

    mov.b   @r4,r0
    and     #253,r0
    mov.b   r0,@r4

    add     r6,r3
    add     r6,r5
    dt      r2
    bf/s    .row_loop
    nop

.L_cleanup:
    mov.l   .L_comm_base,r8

    mov     #0,r0
    mov.w   r0,@(2,r8)
    mov.b   @(3,r8),r0
    or      #1,r0
    mov.b   r0,@(3,r8)

    mov     #0,r0
    mov.b   r0,@(0,r8)

    mov.b   @(1,r8),r0
    cmp/eq  #0x22,r0
    bt      .param_read
    tst     r0,r0
    bf      .L_other_cmd

    lds.l   @r15+,pr
    rts
    nop

.L_other_cmd:
    mov     #1,r0
    mov.b   r0,@(0,r8)
    lds.l   @r15+,pr
    rts
    nop

.align 4
.L_sar0:
    .long   0xFFFFFF80
.L_dar0:
    .long   0xFFFFFF84
.L_tcr0:
    .long   0xFFFFFF88
.L_chcr0:
    .long   0xFFFFFF8C
.L_dmaor:
    .long   0xFFFFFFB0
.L_chcr0_value:
    .long   0x00005A61
.L_comm_base:
    .long   0x20004020
.L_a0_prefix:
    .long   0x06000000
.L_a1_prefix:
    .long   0x04000000
.L_stride:
    .short  0x0200

.global cmd22_dmac

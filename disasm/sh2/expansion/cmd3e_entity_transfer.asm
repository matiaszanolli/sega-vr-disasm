/*
 * cmd3e_entity_transfer — VR60 Phase 3A: DREQ-based Entity Transfer
 * Expansion ROM Address: $3016B0 (SH2: $023016B0)
 *
 * Configures SH2 DMAC channel 0 to receive data from the 68K via DREQ FIFO.
 * Two modes are selected by COMM3_HI:
 *
 * Mode 0 (COMM3_HI = $00): Full entity+globals transfer (320 bytes)
 *   DAR0 = $0600F20C, TCR0 = $00A0 (160 words)
 *   Data: 256B entity + 64B globals → $0600F20C-$0600F34B
 *
 * Mode 1 (COMM3_HI = $01): Globals-only transfer (64 bytes)
 *   DAR0 = $0600F30C, TCR0 = $0020 (32 words)
 *   Data: 64B globals → $0600F30C-$0600F34B
 *   PAIRING GUARD (auditor 2026-10-06): whoever wires mode 1 on the 68K side
 *   must program DREQ_LEN = $20 and push exactly 32 words — TE sets after
 *   TCR0 words, so a mismatch (e.g. reusing this handler's $A0/320B push)
 *   drops words silently in PicoDrive and stalls the 68K on FULL on
 *   hardware.  vr60_1p_entity_transfer currently hardcodes $A0 and never
 *   writes COMM3_HI, so mode 1 is unreachable from it today.
 *
 * COMM3_HI >= $02 (old mode 2, AI entities) is REJECTED with sentinel marker
 * 3: the mode-2 AI lane was never reachable in promoted builds (its
 * validation runs through the separate cmd3e_mode2_validation handler), and
 * the slot budget needs the bytes.  Re-add it when Phase 4 promotes AI
 * transfer, with a properly budgeted slot.
 *
 * REGISTER CONTRACT: the Master dispatch loop at $06000460 is a JSR @R0
 * caller whose live state around the call is not fully mapped (its word at
 * $06000468 is documented in VR60_PHASE1_CMD3E_ACK_HANG.md §10.2 as
 * `MOV.B @(1,R8),R0`, a load — but the freeze below could not be narrowed
 * to a single register, so the conservative footprint is enforced).  The
 * accepted evidence run only ever proved R0/R1/R8/R15 safe to touch, and
 * the original accepted handler clobbered ONLY R0 and R1.  A first rewrite
 * of this handler used R2-R4: it built and booted, then froze races at
 * start with the Master executing literal pools; the exact mechanism was
 * never isolated (bisect candidates remain open), so this rewrite keeps the
 * proven R0/R1-only footprint: R0/R1 scratch, R8 read, R15 stack (spill
 * dst/words/bound).  R2-R7 are NOT touched, and PR is never modified (leaf:
 * no JSR/BSR inside, so RTS returns on the dispatch loop's PR).
 *
 * Protocol:
 *   1. 68K sets DREQ_LEN, DREQ_CTRL = $04 (CPU write)
 *   2. 68K writes COMM3_HI = mode, COMM0_LO = $3E, COMM0_HI = $01
 *   3. SH2 clears a leftover CHCR0.TE if set (SH7604 §9.2.4: a new DE=1 is
 *      ignored while TE=1; TE clears only via read-1/write-0 — the $44E0
 *      store keeps Sega's fixed mode bits; never write 0, md32x-book
 *      discrepancy 29), programs SAR0/DAR0/TCR0, arms CHCR0 = $44E1 (the
 *      stock dmac_fifo_setup value: IE=0, TE=0, DE=1), sets DMAOR.DME
 *   4. SH2 sets COMM1_LO bit 1 (ACK) — only after the channel is armed
 *   5. 68K sees ACK and pushes the data to the FIFO (its push is straight-
 *      line 68K code; a V-INT can stretch it, so the SH2 side must absorb
 *      the whole push duration, not just the final FIFO drain)
 *   6. SH2 waits DREQ_LEN == 0 (UNBOUNDED, exactly like the accepted prior
 *      handler: LEN counts 68K writes, so LEN == 0 proves the push ended)
 *      and then CHCR0.TE == 1 (also unbounded: with the push done only the
 *      ≤8-word hardware drain remains — the same exposure as the stock
 *      $06004480 DMA wait).  TE is the authoritative end — TCR exhausted,
 *      the DMA has drained every word into SDRAM.  On TE the channel is
 *      returned to idle with $44E0 so a later arm is not blocked by TE.
 *   7. SH2 purges the destination's cache lines: DMA writes bypass the
 *      cache, so a Master read through a cached alias could see stale data.
 *      One longword write per 16-byte line through the 0x4xxxxxxx
 *      associative-purge alias (SH7604 §8.4.7)
 *   8. SH2 clears COMM0_HI (idle)
 *
 * Both waits are unbounded by the same argument as the accepted prior
 * handler and the stock DMA wait: the 68K push cannot be abandoned
 * mid-flight except by a reset, and the hardware drain cannot be abandoned
 * by software at all.  An in-flight
 * stock DMA at step 3 (DE=1, TE=0) is not checked for: the 68K is
 * single-threaded and runs this hook well after the stock per-frame FIFO
 * push of that frame completed, and the ≤8-word drain is far shorter than a
 * frame; arming over it would corrupt one stock transfer — visible in
 * testing, not silent.
 *
 * Stack discipline (R15): [dst][words] pushed before anything can abort;
 * every exit pops exactly what it pushed.  Sentinel at $2600FC00: holds R8
 * ($20004020) after entry and on success (the gate's ACTIVE-entry proof),
 * $00000003 = COMM3_HI >= $02 rejected.  NOTE: the address is shared with
 * cmd $3F's execution canary (VR60_PHASE1 §9.2); the streams alias if
 * cmd $3F is re-enabled.
 *
 * Entry: R8 = $20004020 (COMM base, set by dispatch loop)
 * Clobbers: R0, R1, COMM0, COMM1 bit 1 (cleared by the 68K)
 * Preserves: R2-R7, PR, R15 (balanced)
 */

.section .text
.align 2

cmd3e_entity_transfer:
    /* DIAGNOSTIC SENTINEL: stores R8 (always $20004020 per entry contract)
     * to $2600FC00 — the mode-0 gate's ACTIVE-entry criterion, and the
     * fallback proof the handler ran (markers 2/3 overwrite on failure). */
    mov.l   @(.sentinel_addr,pc),r1
    mov.l   r8,@r1

    /* === CHECK MODE: COMM3_HI selects transfer type === */
    /* Stage the parameters on the stack: [dst][words], pushed before any
     * abort path so every exit pops a constant 8 bytes. */
    mov.b   @(6,r8),r0                     /* R0 = COMM3_HI (mode byte) */
    tst     r0,r0                          /* mode == 0? */
    bf      .check_mode1                   /* non-zero: check further */
    mov.l   @(.entity_dst,pc),r0
    mov.l   r0,@-r15                       /* push dst */
    mov     #40,r0
    bra     .arm
    shll2   r0                             /* delay slot: 40×4 = 160 words */
.check_mode1:
    cmp/eq  #1,r0                          /* mode == 1? */
    bf      .reject                        /* mode >= 2: rejected */
    mov.l   @(.globals_dst,pc),r0
    mov.l   r0,@-r15                       /* push dst */
    bra     .arm
    mov     #32,r0                         /* delay slot: 32 transfers */
.arm:
    mov.l   r0,@-r15                       /* push words: [dst][words] */

    /* R1 = DMAC register base $FFFFFF80: SAR0 +0, DAR0 +4, TCR0 +8,
     * CHCR0 +12, DMAOR +48. */
    mov.l   @(.dmac_base,pc),r1

    /* === Program and arm channel 0 === */
    /* FIFO at SH2 $20004012 = R8 - $0E (R8 = $20004020 COMM base) */
    mov     r8,r0
    add     #-14,r0
    mov.l   r0,@r1                         /* SAR0 = DREQ FIFO */
    mov.l   @(4,r15),r0                    /* dst (peek, 2nd stack item) */
    mov.l   r0,@(4,r1)                     /* DAR0 = destination */
    mov.l   @r15,r0                        /* words (top stack item) */
    mov.l   r0,@(8,r1)                     /* TCR0 = word count */
    /* Clear a leftover CHCR0.TE from a previous transfer, then arm.
     * SH7604 §9.2.4: "when the TE bit is set, setting the DE bit to 1 will
     * not enable a transfer"; TE clears read-1/write-0 — this read provides
     * the read-1, the $44E0 store the write-0 (mode bits kept). */
    mov.l   @(12,r1),r0                    /* read CHCR0 */
    mov.l   @(.chcr_idle,pc),r0            /* $44E0: TE=0, channel off */
    mov.l   r0,@(12,r1)
    mov.l   @(.chcr_value,pc),r0
    mov.l   r0,@(12,r1)                    /* CHCR0 = $44E1 (arm, IE=0 like stock) */

    /* DMAOR = 1 (DME).  MUST be mov.l: DMAOR's live bits (PR/AE/NMIF/DME)
     * are in the LOWER 16 bits of this big-endian 32-bit register. See
     * analysis/VR60_PHASE1_CMD3E_ACK_HANG.md. */
    mov     #1,r0
    mov.l   r0,@(48,r1)

    /* === SIGNAL ACK: set COMM1_LO bit 1 (channel is armed) === */
    mov.b   @(3,r8),r0
    or      #2,r0
    mov.b   r0,@(3,r8)                     /* COMM1_LO |= 2 */

    /* === WAIT FOR THE 68K PUSH: DREQ_LEN == 0 === */
    /* LEN counts 68K FIFO writes, so LEN == 0 proves the push has ended.
     * Unbounded, exactly like the accepted prior handler's LEN poll: the
     * push is straight-line 68K code that cannot be abandoned except by a
     * reset (a V-INT may stretch it arbitrarily, hence no bound here).
     * DREQ_LEN at SH2 $20004010 = R8 - $10.  R1 is reused as the value,
     * then reloaded with the DMAC base. */
    mov     r8,r0
    add     #-16,r0
.wait_len:
    mov.w   @r0,r1
    tst     r1,r1
    bf      .wait_len
    mov.l   @(.dmac_base,pc),r1

    /* === WAIT FOR THE DMA DRAIN: CHCR0.TE (UNBOUNDED) === */
    /* With LEN == 0 the push has ended; only the ≤8-word FIFO drain
     * remains — TE (TCR exhausted) is the authoritative completion.  No
     * bound here, deliberately: every abandonment mode (68K gives up,
     * retries, V-INT stretch) is already excluded by the LEN wait, and the
     * drain itself cannot be abandoned by software — this is the same
     * exposure as the stock $06004480 DMA wait, which also polls TE
     * unbounded.  (Auditor option B, 2026-10-06.) */
.wait_te:
    mov.l   @(12,r1),r0                    /* read (read-1 half of TE clear) */
    tst     #2,r0
    bt      .wait_te

    /* === PURGE DESTINATION CACHE LINES === */
.te_clear:
    mov.l   @(.chcr_idle,pc),r0            /* $44E0: write-0 clears TE */
    mov.l   r0,@(12,r1)
    /* DMA writes bypass the cache (SH7604 §8.4.7): purge every 16-byte line
     * the transfer touched, via one longword write to its 0x4xxxxxxx alias,
     * before any consumer reads through a cached address.  R1 = cursor,
     * R0 = end.  End is rounded up (+15) so a partial final line is purged
     * too; the written value is ignored. */
    mov.l   @(4,r15),r1                    /* dst */
    mov.l   @(.purge_or,pc),r0
    or      r0,r1                          /* R1 = associative-purge alias */
    mov.l   @r15,r0                        /* words */
    shll    r0                             /* words → bytes */
    add     #15,r0                         /* round the end up to a line */
    add     r1,r0                          /* R0 = end */
.purge:
    mov.l   r1,@r1                         /* purge the line (value ignored) */
    add     #16,r1
    cmp/hs  r0,r1
    bf      .purge

    /* === CLEANUP === */
.cleanup:
    add     #8,r15                         /* pop dst + words */
    mov     #0,r0
    mov.b   r0,@(0,r8)                     /* COMM0_HI = 0 */
    rts
    nop                                     /* delay slot */

    /* === Abort tail (R0 = marker) === */
.abort:
    mov.l   @(.sentinel_addr,pc),r1
    mov.l   r0,@r1                         /* marker from the branch path */
    bra     .cleanup
    nop

.reject:                                   /* normalize stack with dummies,
                                           * then take the shared abort tail */
    mov     #3,r0
    mov.l   r0,@-r15                       /* dummy [dst] */
    bra     .abort
    mov.l   r0,@-r15                       /* delay: dummy [words] */

/* === LITERAL POOL === */
.align 2
.dmac_base:
    .long   0xFFFFFF80              /* DMAC register base (SAR0) */
.entity_dst:
    .long   0x0600F20C              /* Entity working copy (SDRAM, native) */
.globals_dst:
    .long   0x0600F30C              /* Globals base (entity + 256, SDRAM native) */
.chcr_value:
    /* Arm value = the stock dmac_fifo_setup (struct_init_short) value
     * $44E1, verified in ROM at file offset $024474: DM=01 dest increment,
     * SM=00 source fixed, TS=01 word, module request (DREQ edge/rise),
     * cycle-steal, dual address, IE=0 (no DEI interrupt; PicoDrive does
     * raise the DMAC IRQ when IE=1 and TE sets — masked today only because
     * nothing writes IPRA), TE=0, DE=1.  The earlier $14E5 had the
     * address-mode fields transposed and was corrected to the Sega pattern
     * "0100 0100 1110 0XXXb" in a prior fix (§8.2 of
     * analysis/VR60_PHASE1_CMD3E_ACK_HANG.md); XXX=001 here matches stock. */
    .long   0x000044E1              /* External request, word, dest auto-inc, enable */
.chcr_idle:
    /* $44E1 with DE cleared: the safe "channel idle" value.  Used to clear
     * TE (write-0 half of the SH7604 read-1/write-0 lifecycle) while
     * keeping Sega's fixed mode bits — never write plain 0 to CHCR0
     * (md32x-book discrepancy 29: clearing TE with 0 was traced to console
     * FIFO stalls). */
    .long   0x000044E0
.purge_or:
    .long   0x40000000              /* associative-purge alias OR mask */
.sentinel_addr:
    .long   0x2600FC00              /* shared with cmd $3F canary; see header */

.global cmd3e_entity_transfer

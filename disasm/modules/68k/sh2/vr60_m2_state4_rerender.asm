; ============================================================================
; VR60 M2 v1 — State-4 Camera-Interpolated Re-Render (validation-only ACTIVE)
; Lives in the code_1C200 free area under VR60_M2_RERENDER; entered by the
; 8-byte selector in call_subs_advance_game_state ($004D08).
; See analysis/VR60_M2_INTERPOLATED_RERENDER.md for the full design.
; ============================================================================
; Per tick (1P racing, states 0/4/8 over three TV frames):
;   state 0 (stock): submit render #1 (mars_dma_xfer_vdp_fill: DREQ + cmd $02)
;   state 4 (this hook):
;     1. stock sh2_comm_check_cond_guard call (absolute, cross-section)
;     2. gated inline swap: if COMM1_LO bit 0 set (render #1 done), consume it
;        and toggle the FS bit — render #1 presents at the next V-blank
;     3. rotate camera snapshots: prev $FF6080 <- curr $FF6090 <- staged $FF6100
;     4. average prev/curr into the staged camera slot (phase 1/2)
;     5. if COMM0_HI is idle (single bounded check): re-submit the render
;        (mars_dma_xfer_vdp_fill re-pushes the $FF6000 block with the averaged
;        camera and cmd $02) — render #2 fills the buffer freed by the swap
;     6. stock tail: advance state, set V-INT display mode $10, rts
;   state 8 (stock): V-INT $0054 consumes render #2's done bit and swaps.
; Every gate that misses degrades that tick to exact stock behavior.
;
; Registers: D0-D3, D7, A0-A2 scratch (state-handler convention); ends in RTS
; (the dispatcher entered via JMP (A1); the caller's return address is live).
; ============================================================================

COMM1_LO_M2     equ     $00A15123       ; bit 0 = SH2 "command done" system bit
COMM0_HI_M2     equ     $00A15120       ; nonzero = command in flight
FS_REG_M2       equ     $00A1518B       ; 32X FS bit (framebuffer select)

vr60_m2_state4_rerender:
; --- stock state-4 work: sh2_comm_check_cond_guard (replaces its jsr) ---
        jsr     sh2_comm_check_cond_guard
; --- gated inline swap: present render #1 if the SH2s finished it ---
; FS selection mirrors the stock swap handler exactly (vdp_dma_frame_swap_037
; $001D9A-$001DB2): flip the software toggle, then set/clear FS to match it.
; A blind BCHG on FS would desync from $FFC80C.
        btst    #0,COMM1_LO_M2
        beq.s   .m2_no_swap
        bclr    #0,COMM1_LO_M2
        bchg    #0,($FFFFC80C).w               ; software frame-toggle mirror
        bne.s   .m2_set_buf_1                  ; new toggle = 1 -> FS = 0
        bset    #0,FS_REG_M2                   ; new toggle = 0 -> FS = 1
        bra.s   .m2_swapped
.m2_set_buf_1:
        bclr    #0,FS_REG_M2                   ; FS write lands at next V-blank
.m2_swapped:
.m2_no_swap:
; --- rotate snapshots: prev <- curr; curr <- staged camera (16 bytes each) ---
        lea     $00FF6090,a0
        lea     $00FF6080,a1
        movem.l (a0),d0-d3
        movem.l d0-d3,(a1)
        lea     $00FF6100,a0
        lea     $00FF6090,a1
        movem.l (a0),d0-d3
        movem.l d0-d3,(a1)
; --- average prev/curr into the staged camera (phase 1/2, 8 words) ---
; Unrolled: a backward branch here would trip PicoDrive's FAME idle-detection
; (poll-loop heuristic rewrites backward branches host-side and crashes in
; SekFinishIdleDet teardown) — keep new code branch-free backwards.
        lea     $00FF6080,a0
        lea     $00FF6090,a1
        lea     $00FF6100,a2
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
        move.w  (a0)+,d0
        add.w   (a1)+,d0
        asr.w   #1,d0
        move.w  d0,(a2)+
; --- submit render #2 only when COMM0 is idle (no retry loop) ---
        move.b  COMM0_HI_M2,d0
        bne.s   .m2_skip_dma
        jsr     mars_dma_xfer_vdp_fill         ; block push + cmd $02 (stock)
.m2_skip_dma:
; --- stock tail (replaces addq at $004D0C and the move/RTS at $004D10) ---
        addq.w  #4,($FFFFC87E).w               ; advance state
        move.w  #$0010,$00FF0008               ; V-INT display mode
        rts

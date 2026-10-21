; ============================================================================
; VR60 M2 v5 — State-4 done-gated inline swap (validation-only ACTIVE)
; Lives in the code_1C200 free area under VR60_M2_RERENDER; entered by the
; 8-byte selector in call_subs_advance_game_state ($004D08).
; See analysis/VR60_M2_INTERPOLATED_RERENDER.md for the full design.
; ============================================================================
; v5 division of labor: the Master-side m2_cmd02_wrapper (expansion ROM,
; jump-table entry [2]) performs the double render — render #1 tick-true
; with stock completion, then the interpolated render #2 on the other DRAM
; page with the completion gated off, then a submission-safe completion of
; its own. Two done bits per tick need two consumers:
;   - V-INT $0054 at state 8 (stock) consumes render #1's done.
;   - THIS hook at state 4 consumes the wrapper's done and swaps inline,
;     presenting picture #2 (the FS set/clear-to-match sequence from the
;     stock swap handler). If no done is pending, the tick degrades to the
;     stock shape exactly.
;
; Registers: D0, A0 scratch (state-handler convention); ends in RTS
; (the dispatcher entered via JMP (A1); the caller's return address is live).
; ============================================================================

COMM1_LO_M2     equ     $00A15123       ; bit 0 = SH2 "command done" system bit
FS_REG_M2       equ     $00A1518B       ; 32X FS bit (framebuffer select)
M2_DBG_SWAP     equ     $00FF6B3A       ; diagnostic: swap-gate hits (v5)

vr60_m2_state4_rerender:
; --- stock state-4 work: sh2_comm_check_cond_guard (replaces its jsr) ---
        jsr     sh2_comm_check_cond_guard
; --- gated inline swap: present the wrapper's interpolated picture ---
; FS selection mirrors the stock swap handler exactly (vdp_dma_frame_swap_037
; $001D9A-$001DB2): flip the software toggle, then set/clear FS to match it.
        btst    #0,COMM1_LO_M2
        beq.s   .m2_no_swap
        addq.w  #1,M2_DBG_SWAP                 ; diagnostic
        bclr    #0,COMM1_LO_M2
        bchg    #0,($FFFFC80C).w               ; software frame-toggle mirror
        bne.s   .m2_set_buf_1                  ; new toggle = 1 -> FS = 0
        bset    #0,FS_REG_M2                   ; new toggle = 0 -> FS = 1
        bra.s   .m2_swapped
.m2_set_buf_1:
        bclr    #0,FS_REG_M2                   ; FS write lands at next V-blank
.m2_swapped:
.m2_no_swap:
; --- stock tail (replaces addq at $004D0C and the move/RTS at $004D10) ---
        addq.w  #4,($FFFFC87E).w               ; advance state
        move.w  #$0010,$00FF0008               ; V-INT display mode
        rts

; ============================================================================
; VR60 M2 v2 — State-4 Interpolated Re-Render (validation-only ACTIVE)
; Lives in the code_1C200 free area under VR60_M2_RERENDER; entered by the
; 8-byte selector in call_subs_advance_game_state ($004D08).
; See analysis/VR60_M2_INTERPOLATED_RERENDER.md for the design and the v1
; measurement that retired the A-2 $FF6100 camera premise.
; ============================================================================
; Per tick (1P racing, states 0/4/8 over three TV frames):
;   state 0 (stock): submit render #1 (mars_dma_xfer_vdp_fill: DREQ + cmd $02)
;   state 4 (this hook):
;     1. stock sh2_comm_check_cond_guard call (absolute, cross-section)
;     2. gated inline swap: if COMM1_LO bit 0 set (render #1 done), consume it
;        and set/clear FS to match the software toggle (stock sequence)
;     3. interpolate the dynamic render-input window $FF6200-$FF65FF:
;        the census proved ~50 words there change every tick (per-entity
;        world coordinates) while everything else in the DREQ block is static
;        or a slow counter OUTSIDE this window — so averaging the whole
;        window is self-selecting: static words stay, dynamic words move to
;        phase 1/2. prev snapshot lives at $FF6B40 (1 KB inside the dormant
;        AI-staging range; D-1 keeps all staging dormant).
;     4. if COMM0_HI is idle (single bounded check): re-submit the render
;        (mars_dma_xfer_vdp_fill re-pushes the $FF6000 block and cmd $02) —
;        render #2 fills the buffer freed by the swap
;     5. stock tail: advance state, set V-INT display mode $10, rts
;   state 8 (stock): V-INT $0054 consumes render #2's done bit and swaps.
; Every gate that misses degrades that tick to exact stock behavior.
;
; Registers: D0-D1, D7, A0-A2 scratch (state-handler convention); ends in RTS
; (the dispatcher entered via JMP (A1); the caller's return address is live).
; ============================================================================

COMM1_LO_M2     equ     $00A15123       ; bit 0 = SH2 "command done" system bit
COMM0_HI_M2     equ     $00A15120       ; nonzero = command in flight
FS_REG_M2       equ     $00A1518B       ; 32X FS bit (framebuffer select)
M2_WIN          equ     $00FF6200       ; dynamic render-input window (1 KB)
M2_PREV         equ     $00FF6B40       ; prev-tick snapshot (dormant staging)
M2_READY        equ     $00FF6B3E       ; cold-start flag (word, dormant area)
M2_DBG_SWAP     equ     $00FF6B3A       ; diagnostic: swap-gate hits (v4)
M2_DBG_DMA      equ     $00FF6B3C       ; diagnostic: extra submissions (v4)
M2_WORDS        equ     512             ; 1 KB / 2

vr60_m2_state4_rerender:
; --- stock state-4 work: sh2_comm_check_cond_guard (replaces its jsr) ---
        jsr     sh2_comm_check_cond_guard
; --- gated inline swap: present render #1 if the SH2s finished it ---
; FS selection mirrors the stock swap handler exactly (vdp_dma_frame_swap_037
; $001D9A-$001DB2): flip the software toggle, then set/clear FS to match it.
        btst    #0,COMM1_LO_M2
        beq.s   .m2_no_swap
        addq.w  #1,M2_DBG_SWAP                 ; diagnostic: swap-gate hits
        bclr    #0,COMM1_LO_M2
        bchg    #0,($FFFFC80C).w               ; software frame-toggle mirror
        bne.s   .m2_set_buf_1                  ; new toggle = 1 -> FS = 0
        bset    #0,FS_REG_M2                   ; new toggle = 0 -> FS = 1
        bra.s   .m2_swapped
.m2_set_buf_1:
        bclr    #0,FS_REG_M2                   ; FS write lands at next V-blank
.m2_swapped:
.m2_no_swap:
; --- submit render #2 only when COMM0 is idle (no retry loop) ---
        move.b  COMM0_HI_M2,d0
        bne.s   .m2_tail
; --- cold start: on the first execution prev is uninitialized; copying
; win -> prev makes the first average an identity instead of halving every
; coordinate (v2/v3 wedged the game instantly on the first tick's halved
; render inputs — state stuck at $000C with a frozen picture).
        tst.w   M2_READY
        bne.s   .m2_go
        move.w  #1,M2_READY
        lea     M2_WIN,a0
        lea     M2_PREV,a1
        move.w  #M2_WORDS-1,d7
.m2_init:
        move.w  (a0)+,(a1)+
        dbra    d7,.m2_init
.m2_go:
; --- interpolate the dynamic window to phase 1/2, rotating the snapshot ---
; for i in 0..511: t = win[i]; win[i] = (prev[i] + t) >> 1; prev[i] = t
        lea     M2_WIN,a0                      ; a0 -> window (read/write)
        lea     M2_PREV,a1                     ; a1 -> prev snapshot
        move.w  #M2_WORDS-1,d7
.m2_avg:
        move.w  (a0),d0                        ; t = win[i]
        add.w   (a1),d0                        ; t + prev[i]
        asr.w   #1,d0                          ; phase 1/2
        move.w  (a0),(a1)+                     ; prev[i] = old win[i]
        move.w  d0,(a0)+                       ; win[i] = average
        dbra    d7,.m2_avg
        addq.w  #1,M2_DBG_DMA                  ; diagnostic: submissions
        jsr     mars_dma_xfer_vdp_fill         ; block push + cmd $02 (stock)
; --- restore the tick-true window: the interpolated bytes are already in the
; synchronous FIFO push above; WRAM must keep the true values for every other
; consumer (v2 wedged the game by leaving the mutation in place).
        lea     M2_WIN,a0
        lea     M2_PREV,a1
        move.w  #M2_WORDS-1,d7
.m2_unavg:
        move.w  (a1)+,(a0)+                    ; win[i] = prev[i] (true value)
        dbra    d7,.m2_unavg
.m2_tail:
; --- stock tail (replaces addq at $004D0C and the move/RTS at $004D10) ---
        addq.w  #4,($FFFFC87E).w               ; advance state
        move.w  #$0010,$00FF0008               ; V-INT display mode
        rts

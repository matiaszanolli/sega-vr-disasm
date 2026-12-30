; ============================================================================
; VR60 M3 — State-4 pacing scheduler + gated inline swap
; Entered by 8-byte selector in call_subs_advance_game_state ($004D08)
; when VR60_M3_RERENDER is defined.
; Pacing: accumulator phase, every 2nd TV blank (30 FPS).
; ============================================================================

; Accumulator counter (shared across ticks, stored in M3_DBG_ACCUM)
; Even ticks: run stock renderer (render #1)
; Odd ticks: skip renderer, just stock logic (render #0 deferred)

; === Register equates ===
COMM1_LO_M3       equ     $00A15123   ; bit 0 = SH2 "command done" system bit
FS_REG_M3         equ     $00A1518B   ; 32X FS bit (framebuffer select)
M3_DBG_ACCUM    equ     $00FF6B3A   ; accumulator counter (even/odd tick)

; ============================================================================
; vr60_m3_state4_rerender: State-4 pacing scheduler + gated inline swap
; ============================================================================

vr60_m3_state4_rerender:
; --- stock state-4 work: sh2_comm_check_cond_guard (replaces its jsr) ---
        jsr     sh2_comm_check_cond_guard
; --- pacing accumulator: increment per tick (static across calls) ---
        addq.w  #1,M3_DBG_ACCUM                 ; accumulation counter
        moveq   #0,d0
        move.w  M3_DBG_ACCUM,d0
        lsr.w   #1,d0                           ; divider = accumulator/2
        andi.w  #1,d0                           ; d0 = 0 (even tick) or 1 (odd tick)
; --- gated inline swap: present the picture (FS flip mirror) ---
; Stock swap handler mirror: flip software toggle, then set/clear FS to match
        btst    #0,COMM1_LO_M3
        beq.s   .m3_no_swap
        addq.w  #1,M3_DBG_ACCUM                 ; diagnostic increment
        bclr    #0,COMM1_LO_M3
        bchg    #0,($FFFFC80C).w               ; software frame-toggle mirror
        bne.s   .m3_set_buf_1                  ; new toggle = 1 -> FS = 0
        bset    #0,FS_REG_M3                   ; new toggle = 0 -> FS = 1
        bra.s   .m3_swapped
.m3_set_buf_1:
        bclr    #0,FS_REG_M3                   ; FS write lands at next V-blank
.m3_swapped:
.m3_no_swap:
; --- stock tail (always executed, regardless of even/odd tick) ---
; This is the stock state-4 tail: advance state + set display mode
; The renderer is skipped on odd ticks; the even-tick renderer
; was already dispatched via the stock cmd $02 path earlier in the tick.
        addq.w  #4,($FFFFC87E).w               ; advance state
        move.w  #$0010,$00FF0008               ; V-INT display mode
        rts

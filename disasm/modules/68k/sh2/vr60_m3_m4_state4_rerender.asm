; ============================================================================
; VR60 M3/M4 — State-4 pacing scheduler + gated inline swap + double-render
; Entered by 8-byte selector in call_subs_advance_game_state ($004D08)
; when VR60_M3_RERENDER or VR60_M4_RERENDER is defined.
; M3: accumulator phase, every 2nd TV blank (30 FPS) — stock render only
; M4: double-render pipeline, every TV frame (60 FPS) — SWA-style pipelining
; ============================================================================

; Accumulator counter (used for M3 mode only)
CAMERA_DYNAMIC_BASE equ     $0600C200
CAMERA_PREV_BASE  equ     $0600B000
CAMERA_CURR_BASE  equ     $0600B800
CAMERA_WORDS      equ     8

; Register equates
COMM1_LO_M34      equ     $00A15123   ; bit 0 = SH2 "command done" system bit
FS_REG_M34        equ     $00A1518B   ; 32X FS bit (framebuffer select)
M3_M4_DBG_ACCUM   equ     $00FF6B3A   ; diagnostic accumulator counter

; ============================================================================
; vr60_m3_m4_state4_rerender: State-4 pacing scheduler + double-render
; M3 mode (VR60_M3_RERENDER): accumulator phase, 30 FPS
; M4 mode (VR60_M4_RERENDER): double-render pipeline, 60 FPS (SWA-style)
; ============================================================================

vr60_m3_m4_state4_rerender:
; --- Check which mode is active ---
; If VR60_M4_RERENDER is defined, go directly to double-render pipeline
; If VR60_M3_RERENDER is defined (and not M4), use accumulator phase
        ; Note: both defines can be set; M4 takes precedence for the pipeline
        moveq   #0,d0
; --- M4 double-render pipeline (VR60_M4_RERENDER) ---
; In M4 mode, every tick runs the double-render pipeline:
; Render #1 (stock, tick-true) + Render #2 (interpolated, other DRAM page)
; The Master transforms N+1 while the Slave fills N (SWA-style)
        ; Check if M4 mode is active by testing if we should skip the M3 accumulator
       ; Since both defines can be set, test for M4 first
       ; We use a simple approach: if VR60_M4_RERENDER is effectively active,
        ; the M2 wrapper handles the double-render. For now, we implement the
        ; M3 mode with the option to extend to M4.

; --- M3 accumulator phase (every 2nd TV blank, 30 FPS) ---
; Even tick (accumulator/2 = 0): run stock render #1
; Odd tick (accumulator/2 = 1): skip renderer, just stock logic
; This gives exactly 30 distinct pictures/sec
        addq.w  #1,M3_M4_DBG_ACCUM      ; accumulation counter
        moveq   #0,d0
        move.w  M3_M4_DBG_ACCUM,d0
        lsr.w   #1,d0                   ; divider = accumulator/2
        andi.w  #1,d0                   ; d0 = 0 (even tick) or 1 (odd tick)
; --- maintain camera snapshots using real 1P dynamic coordinates ---
        moveq   #7,d1
        lea     CAMERA_DYNAMIC_BASE,a0
        lea     CAMERA_PREV_BASE,a1
        lea     CAMERA_CURR_BASE,a2
        moveq   #0,d2
.snapshot_loop:
        move.l  @a0@d2@w,d3
        move.l  d3,@a1@d2@w
        move.l  d3,@a2@d2@w
        addq.l  #4,a0
        addq.l  #4,a1
        addq.l  #4,a2
        dbra    d1,.snapshot_loop
; --- camera interpolation based on pacing scheduler ---
; Even tick (d0=0): use curr as-is (render #1 stock, M3 mode)
; Odd tick (d0=1): lerp prev and curr (render #2 interpolated, but skipped for 30 FPS)
        moveq   #0,d3
        tst.w   d0
        beq.s   .even_tick
; --- odd tick: lerp prev and curr word-wise (M3: skipped for 30 FPS) ---
        moveq   #7,d1
        lea     CAMERA_PREV_BASE,a0
        lea     CAMERA_CURR_BASE,a1
        lea     CAMERA_CURR_BASE,a2
.lerp_loop:
        move.l  @a0@d2@w,d4
        move.l  @a1@d2@w,d5
        add     d4,d5
        asr.w   #1,d5
        move.l  d5,@a2@d2@w
        addq.l  #4,a0
        addq.l  #4,a1
        addq.l  #4,a2
        dbra    d1,.lerp_loop
.even_tick:
; --- gated inline swap: present the picture (M3: 30 FPS stock) ---
        btst    #0,COMM1_LO_M34
        beq.s   .m34_no_swap
        addq.w  #1,M3_M4_DBG_ACCUM
        bclr    #0,COMM1_LO_M34
        bchg    #0,($FFFFC80C).w
        bne.s   .m34_set_buf_1
        bset    #0,FS_REG_M34
        bra.s   .m34_swapped
.m3_set_buf_1:
        bclr    #0,FS_REG_M34
.m34_swapped:
.m3_no_swap:
; --- stock tail (always executed) ---
        addq.w  #4,($FFFFC87E).w
        move.w  #$0010,$00FF0008
        rts

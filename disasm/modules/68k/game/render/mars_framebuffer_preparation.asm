; ============================================================================
; MARS Framebuffer Preparation (Double-Buffered)
; ROM Range: $00270A-$00273C (50 bytes)
; ============================================================================
; Prepares both MARS framebuffers in sequence. Calls three sub-routines
; for each buffer, selecting the active framebuffer via the MARS FB
; control register at offset $8B from MARS_SYS_BASE. The frame toggle
; flag at $C80C determines which buffer gets drawn first.
;
; Memory:
;   $FFFFC80C = frame buffer toggle flag (byte, bit 0 tested)
;   MARS_SYS_BASE+$8B = MARS FB control register (byte, selects buffer)
; Entry: none | Exit: both framebuffers prepared
; Uses: D0, D2, A4
; ============================================================================

mars_framebuffer_preparation:
        lea     MARS_SYS_BASE,a4               ; MARS register base
        bsr.s   vdp_fill_framebuffer+6          ; fill draw buffer at current FS (once per frame)
        jsr     vdp_fill_line_table_flat+8(pc); $4EBA $008C
        jsr     gfx_32x_framebuffer_palette_fill(pc); $4EBA $00C2
        moveq   #$01,d0                         ; buffer 1 select
        moveq   #$00,d2                         ; buffer 0 select
        btst    #0,($FFFFC80C).w               ; check frame toggle
        beq.s   .write_fb                       ; toggle clear → D0=1 first
        moveq   #$00,d0                         ; swap: buffer 0 first
        moveq   #$01,d2                         ; buffer 1 second
.write_fb:
        move.b  d0,$008B(a4)                   ; toggle FS
        jsr     gfx_32x_framebuffer_palette_fill(pc); $4EBA $00A6
        move.b  d2,$008B(a4)                   ; restore FS
        rts

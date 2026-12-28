; ============================================================================
; VDP Fill Frame Buffer
; ROM Range: $00273C-$002778 (62 bytes)
; ============================================================================
; Fills the entire 32X VDP frame buffer with zeros (screen clear).
; Uses hardware fill register with 256-pixel line stride for 256 lines.
;
; Entry: none
; Uses: A2, A3, A4, D0, D1, D2, D7
; ============================================================================

vdp_fill_framebuffer:
        lea     MARS_SYS_BASE,a4      ; MARS system base
        lea     MARS_VDP_FILLADR,a2   ; VDP fill address register
        lea     MARS_VDP_FILLDATA,a3  ; VDP fill data register
        andi.b  #$40,$0081(a4)        ; Configure VDP access
        move.w  #$007F,d7             ; 128 lines (half of 256)
        moveq   #0,d0                 ; Fill value = 0
        moveq   #0,d1                 ; Start address = 0
        move.w  #$0200,d2             ; Line stride = 512 bytes (2x original)
        move.w  #$00FF,$0084(a4)      ; Set auto-increment (256 words = 512 bytes)
.fill_loop:
        move.w  d1,(a2)               ; Set fill address
        move.w  d0,(a3)               ; Write fill data
.busy_wait:
        btst    #1,$008B(a4)          ; Check fill busy
        bne.s   .busy_wait            ; Wait until done
        add.w   d2,d1                 ; Next line address
        dbra    d7,.fill_loop         ; Loop 128 lines
        rts

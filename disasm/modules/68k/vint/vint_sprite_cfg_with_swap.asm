; ============================================================================
; vint_sprite_cfg_with_swap — V-INT State $001C: Sprite Config + Frame Swap
; ============================================================================
;
; UNREFERENCED: the V-INT table entry for state $001C points at the original
; handler again. This wrapper flipped the framebuffer on every V-INT while
; $C8D2 != 0, without waiting for the SH2, which tore 2P frames. The bytes
; stay so that the code after them does not move.
;
; Entry: A5 = VDP control port (from V-INT dispatch)
; ============================================================================

VDP_DMA_SETUP_001ACA    equ     $00881ACA       ; original handler 68K address

vint_sprite_cfg_with_swap:
; --- Call original sprite config handler ---
        jsr     VDP_DMA_SETUP_001ACA

; --- Frame swap (only during racing, $C8D2 != 0) ---
        tst.b   ($FFFFC8D2).w
        beq.s   .no_swap

        bclr    #7,MARS_SYS_INTCTL
.wait_ack:
        btst    #7,$00A1518A
        beq.s   .wait_ack

        bchg    #0,($FFFFC80C).w
        bne.s   .set_buf_1
        bset    #0,$00A1518B
        bra.s   .done
.set_buf_1:
        bclr    #0,$00A1518B
.done:
        bset    #7,MARS_SYS_INTCTL

.no_swap:
        rts

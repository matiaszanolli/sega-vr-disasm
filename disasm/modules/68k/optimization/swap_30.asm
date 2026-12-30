; ============================================================================
; swap_30 — three pictures per two game updates in 1P races (make swap30-rom)
; ============================================================================
; Stock: one game update takes three V-blanks and draws one picture, and the
; next update waits for that picture. Here the V-INT handlers own the pictures:
; every second V-blank they show the finished one and start another, while the
; updates keep their three V-blanks. A picture that is not finished in two is
; tried again at each following V-blank; the game does not wait for it.
;
; One tick of presentation delay gives two complete endpoints. At V-INT $54
; send the most recently captured endpoint if due, THEN advance the pair even
; if nothing swapped. At V-INT $10, state index 4 means 1/3 through the pair,
; index 8 means 2/3. Regular swaps thus sample 0, 2/3, 1+1/3, 2, ...
; Only the outgoing copy is blended. The next tick never inherits a blend.
;
; FRAME BUFFER: s30_swap toggles the frame buffer. When swap30 is active,
; vint_unified_60fps's own FB toggle is suppressed (s30_vint54 returns Z=1).
;
; HANDSHAKES
;   Pause and the end of the race wait for the "done" bit of a drawing nobody
;   has shown yet. That works because, while this is active, there is always
;   exactly one: it starts with state 0's own transfer after the race starts or
;   resumes, and every later swap sends the next command at once.
;   Only dispatched V-INTs do any work, so game logic is never interrupted.
;
; Needs VR60_FPS (V-blank counter) and VR60_LOOK (cheap enough picture).
; ============================================================================

; Work RAM, also in the unused $FF7000-$FF7B7F (see fps_meter for how that was
; checked). The copy overlaps the VR60 staging area, so this cannot be combined
; with VR60_HOOK_ROM.
S30_COPY      equ     $00FF7000       ; $A00 bytes: saved picture data
S30_ACTIVE    equ     $00FF7A60       ; word: nonzero = V-INTs own the pictures
S30_SENT      equ     $00FF7A62       ; word: FPS_VBL when the last one started
S30_FROM      equ     $00FF7A64       ; long: where to send the next one from
; Camera offsets, angles, world XYZ and body angles (12 words per endpoint).
S30_CAM_A     equ     $00FF7A00
S30_CAM_B     equ     $00FF7A20
; 15 x (XYZ + yaw), then 15 visibility bytes and one pad byte per endpoint.
S30_CARS_A    equ     $00FF7A68
S30_CARS_B    equ     S30_CARS_A+136
        assert  S30_CARS_B+136<=$00FF7B80,"swap30 poses exceed free RAM"

; --- Replaces "move.l #$00884CBC,$00FF0002" in race_scene_init_004a32 ---
s30_race_start:
        clr.w   (S30_ACTIVE).l
        move.l  #LOOK_1P_RACE,LOOK_HANDLER
        rts

; --- Replaces the first instruction of mars_dma_xfer_vdp_fill ---
; State 0 of a race calls it once per update. The first call starts the scheme
; and goes ahead as usual; later ones are skipped. Any other caller ends it.
s30_dma_entry:
        cmpi.l  #LOOK_1P_RACE,LOOK_HANDLER
        bne.s   .off
        tst.w   ($FFFFC87E).w
        bne.s   .off                    ; paused
        tst.w   (S30_ACTIVE).l
        bne.s   .skip
        movem.l d0-d7/a0-a4,-(sp)
        bsr.w   look_dma_hook
        bsr.w   s30_capture
        bsr.w   s30_rotate              ; seed both endpoints on start/resume
        movem.l (sp)+,d0-d7/a0-a4
        move.w  #1,(S30_ACTIVE).l
        move.w  (FPS_VBL).l,(S30_SENT).l
        bra.s   .go
.off:
        clr.w   (S30_ACTIVE).l
.go:
        move.w  #$0500,MARS_DREQ_LEN    ; the displaced instruction
        rts
.skip:
        addq.l  #4,sp                   ; return to state 0 instead
        rts

; --- Replaces "jsr look_dma_hook" in mars_dma_xfer_vdp_fill: A1 = source ---
s30_source:
        tst.w   (S30_ACTIVE).l
        beq.w   look_dma_hook
        movea.l (S30_FROM).l,a1
        rts

; --- V-INT $10 (after race states 0 and 4) ---
s30_vint10:
        bsr.w   s30_running
        beq.s   s30_idle
        bsr.w   s30_swap
        bne.s   .send_next              ; swap happened → start another
        rts
.send_next:
        bsr.w   s30_interpolate
        bsr.w   s30_send                ; FIFO has consumed the copy on return
        bra.w   s30_restore
s30_idle:
        rts

; --- Replaces "btst #0,COMM1_LO" in vint_unified_60fps (after state 8) ---
; Called via JSR from vint_unified_60fps. Returns normally.
; Z=1 → vint_unified_60fps skips its own FB toggle (s30_swap already did it)
; Z=0 → vint_unified_60fps toggles FB normally (but when running, we always
;       return Z=1 so s30_swap has exclusive FB control).
s30_vint54:
        bsr.w   s30_running
        beq.s   .not_running            ; not running → fall through to COMM1 check

        ; Running — always suppress vint_unified_60fps FB toggle;
        ; s30_swap has exclusive FB control.
        move.w  #$0000,($FFFFC87E).w    ; reset game state (keeps dispatcher at state 0)
        bsr.w   s30_swap                ; toggle FB if due
        beq.s   .record
        bsr.w   s30_send                ; exact endpoint, before advancing
.record:
        bsr.w   s30_rotate
        bsr.w   look_dma_hook
        bsr.w   s30_capture
        moveq   #0,d0                   ; suppress the ordinary toggle
        rts

.not_running:
        btst    #0,COMM1_LO
        rts

; --- Start a picture (the SH2 is idle) ---
s30_send:
        move.w  (FPS_VBL).l,(S30_SENT).l
        move.w  #$0500,MARS_DREQ_LEN
        jmp     mars_dma_start+$00880000

; Z clear while the V-INTs own the pictures
s30_running:
        tst.w   (S30_ACTIVE).l
        beq.s   .no
        cmpi.l  #LOOK_1P_RACE,LOOK_HANDLER
        bne.s   .no
        moveq   #1,d0
        rts
.no:
        moveq   #0,d0
        rts

; Show the finished picture if it is due. D0 (and Z clear) = 1 if shown.
; Toggles the frame buffer. When swap30 is active, this has exclusive FB
; control — vint_unified_60fps is suppressed (s30_vint54 returns Z=1).
s30_swap:
        move.w  (FPS_VBL).l,d0
        sub.w   (S30_SENT).l,d0
        cmpi.w  #2,d0
        blo.s   .no
        btst    #0,COMM1_LO
        beq.s   .no
        bclr    #0,COMM1_LO
        bclr    #7,MARS_SYS_INTCTL      ; FM=0: the 68000 owns the VDP
.vblank:
        btst    #7,$00A1518A
        beq.s   .vblank
        jsr     fps_swap_hook+$00880000
        bne.s   .set_buf_1
        bset    #0,$00A1518B
        bra.s   .shown
.set_buf_1:
        bclr    #0,$00A1518B
.shown:
        move.b  ($FFFFC80C).w,d0
        andi.b  #1,d0
.wait_fs:
        move.b  $00A1518B,d1
        andi.b  #1,d1
        cmp.b   d0,d1
        bne.s   .wait_fs
        bset    #7,MARS_SYS_INTCTL
        moveq   #1,d0
        rts
.no:
        moveq   #0,d0
        rts


; Keep the current tick's complete descriptors and segment list. Only continuous
; fields are blended. A hidden or newly visible car keeps its current pose.
s30_rotate:
        lea     (S30_CAM_B).l,a0
        lea     (S30_CAM_A).l,a1
        movem.l (a0),d0-d5
        movem.l d0-d5,(a1)
        lea     (S30_CARS_B).l,a0
        lea     (S30_CARS_A).l,a1
        rept    34
        move.l  (a0)+,(a1)+
        endr
        rts

; A1 = live picture marked by look_dma_hook.
s30_capture:
        lea     (S30_CAM_B).l,a0
        movem.l $102(a1),d0-d2
        movem.l $116(a1),d3-d5
        movem.l d0-d5,(a0)
        lea     (S30_CARS_B).l,a0
        lea     120(a0),a2
        lea     $218(a1),a3
        moveq   #14,d7
.car:
        move.l  2(a3),(a0)+
        move.w  6(a3),(a0)+
        move.w  10(a3),(a0)+
        move.b  1(a3),(a2)+
        lea     $3c(a3),a3
        dbra    d7,.car
        bra.w   s30_save

; Reconstruct the exact endpoint after a fractional send. Never read the
; live picture here, as state 0 or 4 may already have modified it.
s30_restore:
        lea     (S30_COPY).l,a0
        movem.l (S30_CAM_B).l,d0-d5
        movem.l d0-d2,$102(a0)
        movem.l d3-d5,$116(a0)
        lea     $218(a0),a0
        lea     (S30_CARS_B).l,a1
        moveq   #14,d7
.car:
        move.l  (a1)+,2(a0)
        move.w  (a1)+,6(a0)
        move.w  (a1)+,10(a0)
        lea     $3c(a0),a0
        dbra    d7,.car
        rts

; a0 = closer endpoint, a1 = farther endpoint. Traverse backwards for 2/3.
s30_interpolate:
        lea     (S30_CAM_A).l,a0
        lea     (S30_CAM_B).l,a1
        lea     (S30_CARS_A).l,a3
        lea     (S30_CARS_B).l,a4
        cmpi.w  #8,($FFFFC87E).w
        bne.s   .forward
        exg     a0,a1
        exg     a3,a4
.forward:
        lea     (S30_COPY+$102).l,a2
        bsr.s   .pose
        lea     (S30_COPY+$116).l,a2
        bsr.s   .pose
        movea.l a3,a0
        movea.l a4,a1
        lea     (S30_COPY+$218).l,a2
        lea     (S30_CARS_A+120).l,a3
        moveq   #14,d7
.car:
        tst.b   (a3)+
        beq.s   .skip
        tst.w   (a2)
        beq.s   .skip
        addq.l  #2,a2
        bsr.s   .xyz
        addq.l  #2,a2
        bsr.s   .angle
        lea     $30(a2),a2
        bra.s   .next
.skip:
        addq.l  #8,a0
        addq.l  #8,a1
        lea     $3c(a2),a2
.next:
        dbra    d7,.car
        rts
.pose:
        bsr.s   .xyz
        bsr.s   .angle
        bsr.w   .angle
.angle:
        move.w  (a0)+,d1
        move.w  (a1)+,d0
        sub.w   d1,d0
        lsl.w   #3,d0                   ; signed shortest arc modulo $2000
        asr.w   #3,d0
        bsr.s   .third
        lsl.w   #3,d0
        asr.w   #3,d0
        move.w  d0,(a2)+
        rts
.xyz:
        moveq   #2,d2
.coord:
        move.w  (a0)+,d1
        move.w  (a1)+,d0
        sub.w   d1,d0                   ; local displacement in word coordinates
        bsr.s   .third
        move.w  d0,(a2)+
        dbra    d2,.coord
        rts
.third:
        muls.w  #21845,d0               ; round signed delta / 3 to nearest
        addi.l  #$8000,d0
        swap    d0
        add.w   d1,d0
        rts

; Copy the picture data at A1. Uses D0-D7/A0-A4.
s30_save:
        lea     (S30_COPY).l,a0
        move.l  a0,(S30_FROM).l
        moveq   #8-1,d7
.block:
S30_OFS set     0
        rept    8
        movem.l (a1)+,d0-d6/a2-a4
        movem.l d0-d6/a2-a4,S30_OFS(a0)
S30_OFS set     S30_OFS+40
        endr
        lea     S30_OFS(a0),a0
        dbra    d7,.block
        rts

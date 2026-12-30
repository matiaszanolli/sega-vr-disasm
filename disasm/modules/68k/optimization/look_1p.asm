; ============================================================================
; look_1p — reduced drawing for 1P racing (opt-in: make look-rom)
; ============================================================================
; Trial of a cheaper picture, only while a 1P race is running:
;   - the eight track sections around the camera's own, instead of 18-23
;   - every car, the player's included, with a simpler model
;   - draw distance 100 instead of 255
;   - no HUD, course map or rev-counter needle
;   - half the rows, each shown twice
; The 68000 side is here. The rest is sh2/expansion/look_1p.asm.
;
; WHICH PICTURES
;   The 1P race is the only scene run by handler $00884CBC. While it is paused
;   $C87E holds $10; those pictures are drawn as usual, because PAUSE is one
;   of the 2D objects. Time Attack, 2P, attract, replay and menus have handlers
;   of their own and are never touched.
;
; HOW THE SH2 KNOWS
;   LOOK_MAGIC goes in a spare long of the picture data that the DREQ transfer
;   already carries ($FF6000-$FF69FF). No COMM register is involved.
; ============================================================================

LOOK_HANDLER    equ     $00FF0002       ; long: current scene handler
LOOK_1P_RACE    equ     $00884CBC
LOOK_FLAG       equ     $07F0           ; in the picture data
LOOK_MAGIC      equ     $4C4F4F4B       ; "LOOK"
LOOK_OWN_CAR    equ     $0124           ; in the picture data: player's model
LOOK_OWN_SAVED  equ     $07F4           ; in the picture data: the model replaced

; --- Replaces "lea $00FF6000,a1" in mars_dma_xfer_vdp_fill ---
look_dma_hook:
        movem.l d0-d1,-(sp)
        lea     $008958E4,a1            ; car models by car type
        move.w  ($FFFFC8CC).w,d0
        movea.l 0(a1,d0.w),a1
        move.l  4(a1),d0                ; the first simpler one
        lea     $00FF6000,a1
        move.l  LOOK_OWN_CAR(a1),d1
        cmpi.l  #LOOK_1P_RACE,LOOK_HANDLER
        bne.s   .stock
        tst.w   ($FFFFC87E).w
        bne.s   .stock
        bra.w   look_dma_apply
; Undo only what was done here: other scenes lay this memory out differently.
.stock:
        cmpi.l  #LOOK_MAGIC,LOOK_FLAG(a1)
        bne.s   .done
        cmp.l   d0,d1
        bne.s   .clear
        move.l  LOOK_OWN_SAVED(a1),LOOK_OWN_CAR(a1)
.clear:
        clr.l   LOOK_FLAG(a1)
        clr.l   LOOK_OWN_SAVED(a1)
.done:
        movem.l (sp)+,d0-d1
        rts

; --- Entry for swap30 V-INT paths: the race is already validated via
; --- S30_ACTIVE/LOOK_1P_RACE, and $C87E is nonzero between state refreshes.
; --- Mark the live block unconditionally (same mark/replace work).
look_dma_mark:
        movem.l d0-d1,-(sp)
        lea     $008958E4,a1            ; car models by car type
        move.w  ($FFFFC8CC).w,d0
        movea.l 0(a1,d0.w),a1
        move.l  4(a1),d0                ; the first simpler one
        lea     $00FF6000,a1
        move.l  LOOK_OWN_CAR(a1),d1
look_dma_apply:
        move.l  #LOOK_MAGIC,LOOK_FLAG(a1)
        cmp.l   ($FFFFC710).w,d1        ; undamaged body
        beq.s   .replace
        cmp.l   ($FFFFC748).w,d1        ; damaged
        beq.s   .replace
        cmp.l   ($FFFFC74C).w,d1        ; badly damaged
        bne.s   .done                   ; replaced already, or another view's
.replace:
        move.l  d1,LOOK_OWN_SAVED(a1)
        move.l  d0,LOOK_OWN_CAR(a1)
.done:
        movem.l (sp)+,d0-d1
        rts

; --- Replaces three instructions in object_table_sprite_param_update ---
; D0 = the car's model number by distance (1 = nearest). D6 = draw its two
; extra parts, which only go with the nearest model.
look_car_model:
        cmpi.l  #LOOK_1P_RACE,LOOK_HANDLER
        bne.s   .stock
        addq.w  #3,d0
        lsr.w   #1,d0                   ; 1,2,3 -> 2,2,3
        bra.s   .body_only
.stock:
        cmpi.w  #$0001,d0
        beq.s   .done
.body_only:
        moveq   #0,d6
.done:
        rts

; --- Replaces two instructions in object_visibility_collector ---
; A3 = section lists by view direction, D0 = index. Every list holds the eight
; surrounding sections plus farther ones in that direction, so keeping only
; the near ones leaves the same list for all directions.
look_sections:
        cmpi.l  #LOOK_1P_RACE,LOOK_HANDLER
        bne.s   .stock
        lea     .near(pc),a3
        bra.s   .done
.stock:
        movea.l 0(a3,d0.w),a3
.done:
        move.l  #$2207FFFE,d3
        rts
.near:
        dc.w    8-1                     ; count - 1, then offsets (4 bytes per
        dc.w    -132,-4,124,-128        ; section, 32 sections per row)
        dc.w    128,-124,4,132

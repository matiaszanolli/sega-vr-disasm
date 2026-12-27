; ============================================================================
; fps_meter — on-screen picture-rate meter (opt-in: make fps-rom)
; ============================================================================
; Shows "RR.R  HH": new pictures per second, and the longest time in V-blanks
; that one picture stayed on screen, both over the last second or so.
; A stock race reads 20.0 03.
;
; MEASUREMENT
;   A picture is one frame buffer swap. Every swap site calls fps_swap_hook in
;   place of its "bchg #0,($FFFFC80C).w", so none is missed or counted twice.
;   Time is counted by fps_vblank, ahead of the V-INT handler's early exit, so
;   V-blanks with no work are included. The rate is swaps * refresh / V-blanks
;   elapsed, using 50 Hz on PAL consoles.
;   A swap that shows an unchanged picture still counts.
;
; DRAWING
;   Into the hidden buffer just before it is shown, and only while the 68000
;   already owns the VDP (FM=0). The meter never changes FM or the palette: it
;   picks the darkest and brightest colours the game has loaded. Nothing is
;   drawn outside packed pixel mode. A screen that stops swapping keeps its
;   last reading.
;
;   A palette entry also says whether its pixel is in front of the Genesis
;   layer, so only entries that are in front are considered.
;
;   Menu transitions rebuild the line table a row at a time from a flat table
;   (every line reading the same row). Drawing then would hit that shared row
;   and smear the box down the screen, so nothing is drawn unless the box's
;   seven line-table entries are distinct and evenly spaced.
;
; COST
;   The swap sites run in V-blank and must finish in it. Each swap draws the
;   box straight to the frame buffer with longword writes and looks at 8
;   palette entries; only a few divisions are added once a second.
; ============================================================================

; Work RAM $FF7A40-$FF7A5C, in the unused $FF7000-$FF7B7F. No literal address
; in the original code falls there, and a trace of every work RAM access (races,
; replay, 2P, Time Attack, menus) saw none. It is below $FF8000, so (xxx).w
; cannot reach it. Do not use $FFC9A0-$FFEEFF: it can look unused, but 1P races
; record the player's input there, one byte per update, for the replay.
; The dormant VR60 code uses $FF7000-$FF7A3F and $FF7B40-$FF7B42.
FPS_VBL         equ     $00FF7A40       ; word: V-blanks since power on
FPS_START       equ     $00FF7A42       ; word: FPS_VBL at window start
FPS_SWAPS       equ     $00FF7A44       ; word: swaps in this window
FPS_LAST        equ     $00FF7A46       ; word: FPS_VBL at previous swap
FPS_HOLD        equ     $00FF7A48       ; word: longest hold in this window
FPS_RATE        equ     $00FF7A4A       ; word: shown rate, tenths
FPS_WORST       equ     $00FF7A4C       ; word: shown longest hold
FPS_COLORS      equ     $00FF7A4E       ; word: foreground.b, background.b
FPS_SCAN        equ     $00FF7A50       ; word: next palette entry to look at
FPS_LO          equ     $00FF7A52       ; word: lowest brightness so far
FPS_HI          equ     $00FF7A54       ; word: highest brightness so far
FPS_FOUND       equ     $00FF7A56       ; word: foreground.b, background.b
FPS_DIGITS      equ     $00FF7A58       ; 5 bytes: digit * 5 (font offset)

FPS_X           equ     140             ; left edge (even)
FPS_Y           equ     2               ; top line
FPS_W           equ     36              ; box width in pixels (9 longwords)
FPS_H           equ     7               ; box height

; --- V-INT entry: count the V-blank, then run the game's handler ---
fps_vblank:
        addq.w  #1,(FPS_VBL).l
        jmp     $00881684

; --- Replaces "bchg #0,($FFFFC80C).w". Returns the same Z flag. ---
fps_swap_hook:
        movem.l d0-d7/a0-a3,-(sp)

        move.w  (FPS_VBL).l,d0
        move.w  d0,d1
        sub.w   (FPS_LAST).l,d1         ; V-blanks the outgoing picture was held
        move.w  d0,(FPS_LAST).l
        cmp.w   (FPS_HOLD).l,d1
        bls.s   .held
        move.w  d1,(FPS_HOLD).l
.held:
        addq.w  #1,(FPS_SWAPS).l
        sub.w   (FPS_START).l,d0        ; D0 = window length so far
        moveq   #60,d2
        btst    #6,$00A10001            ; PAL console?
        beq.s   .refresh
        moveq   #50,d2
.refresh:
        cmp.w   d2,d0
        blo.w   .access                 ; window shorter than a second

        mulu.w  #10,d2
        mulu.w  (FPS_SWAPS).l,d2        ; swaps * refresh * 10
        andi.l  #$0000FFFF,d0
        move.l  d0,d3
        lsr.l   #1,d3
        add.l   d3,d2                   ; round to nearest
        divu.w  d0,d2
        move.w  d2,(FPS_RATE).l
        move.w  (FPS_HOLD).l,(FPS_WORST).l
        add.w   d0,(FPS_START).l
        clr.w   (FPS_SWAPS).l
        clr.w   (FPS_HOLD).l

; --- the new reading as font offsets ---
        moveq   #0,d0
        move.w  (FPS_RATE).l,d0
        cmpi.w  #999,d0
        bls.s   .rate_ok
        move.w  #999,d0
.rate_ok:
        divu.w  #10,d0                  ; quotient.w, remainder above it
        move.w  d0,d1                   ; whole pictures per second
        swap    d0
        mulu.w  #5,d0                   ; MULU writes all 32 bits
        move.b  d0,(FPS_DIGITS+2).l     ; tenths
        moveq   #0,d0
        move.w  d1,d0
        divu.w  #10,d0
        move.w  d0,d1
        mulu.w  #5,d1
        move.b  d1,(FPS_DIGITS).l       ; tens
        swap    d0
        mulu.w  #5,d0
        move.b  d0,(FPS_DIGITS+1).l     ; units
        moveq   #0,d0
        move.w  (FPS_WORST).l,d0
        cmpi.w  #99,d0
        bls.s   .worst_ok
        move.w  #99,d0
.worst_ok:
        divu.w  #10,d0
        move.w  d0,d1
        mulu.w  #5,d1
        move.b  d1,(FPS_DIGITS+3).l
        swap    d0
        mulu.w  #5,d0
        move.b  d0,(FPS_DIGITS+4).l

.access:
        btst    #7,$00A15100            ; FM=1: the SH2 owns the frame buffer
        bne.w   .done
        move.w  $00A15180,d0
        andi.w  #3,d0
        cmpi.w  #1,d0                   ; packed pixel mode only
        bne.w   .done

; --- look at 8 palette entries, tracking the darkest and brightest ---
        move.w  (FPS_SCAN).l,d0
        bne.s   .scanning
        move.w  #127,(FPS_LO).l
        move.w  #-1,(FPS_HI).l
.scanning:
        lea     $00A15200,a0
        adda.w  d0,a0
        adda.w  d0,a0
        move.w  $00A15180,d2
        lsl.w   #8,d2
        not.w   d2                      ; bit 15 now equals an in-front entry's bit 15
        moveq   #7,d1
.entry:
        move.w  (a0)+,d3
        move.w  d3,d4
        eor.w   d2,d4
        bmi.s   .skip                   ; behind the Genesis layer
        move.w  d3,d4
        andi.w  #$1F,d4                 ; red
        lsr.w   #5,d3
        move.w  d3,d5
        andi.w  #$1F,d5
        add.w   d5,d4                   ; + green
        lsr.w   #5,d3
        andi.w  #$1F,d3
        add.w   d3,d4                   ; + blue
        cmp.w   (FPS_LO).l,d4
        bge.s   .not_darker
        move.w  d4,(FPS_LO).l
        move.b  d0,(FPS_FOUND+1).l
.not_darker:
        cmp.w   (FPS_HI).l,d4
        ble.s   .skip
        move.w  d4,(FPS_HI).l
        move.b  d0,(FPS_FOUND).l
.skip:
        addq.w  #1,d0
        dbra    d1,.entry
        andi.w  #$00FF,d0
        move.w  d0,(FPS_SCAN).l
        bne.s   .draw
        move.w  (FPS_FOUND).l,(FPS_COLORS).l    ; a full pass is done

; --- draw 7 lines: border, 5 glyph rows, border ---
; D6 = foreground xor background, D7 = background, each in all four bytes
.draw:
; Only draw when the seven box lines are distinct, evenly spaced rows.
; A flat/transition line table aliases them to one shared row.
        lea     $00840000,a1
        lea     FPS_Y*2(a1),a2
        moveq   #0,d0
        move.w  (a2)+,d0                ; offset of first box line, in words
        cmpi.w  #$0100,d0               ; must be past the line table
        blo.w   .done
        cmpi.w  #$FFA8,d0               ; must leave room for the box
        bhi.w   .done
        moveq   #0,d1
        move.w  (a2)+,d1                ; offset of second box line
        move.w  d1,d3
        sub.w   d0,d3                   ; line stride, in words
        cmpi.w  #18,d3                  ; rows must not overlap (FPS_W/2)
        blo.w   .done
        cmpi.w  #$8000,d3
        bcc.w   .done
        move.w  d1,d0                   ; start from the second box line
        cmpi.w  #$FFA8,d0
        bhi.w   .done
        moveq   #FPS_H-3,d2             ; check the remaining 5 entries
.check_line:
        add.w   d3,d0
        move.w  (a2)+,d1
        cmp.w   d0,d1
        bne.w   .done
        cmpi.w  #$FFA8,d1
        bhi.w   .done
        dbra    d2,.check_line

        move.b  (FPS_COLORS+1).l,d7
        move.b  d7,d0
        lsl.w   #8,d7
        move.b  d0,d7
        move.w  d7,d0
        swap    d7
        move.w  d0,d7
        move.b  (FPS_COLORS).l,d6
        move.b  d6,d0
        lsl.w   #8,d6
        move.b  d0,d6
        move.w  d6,d0
        swap    d6
        move.w  d0,d6
        eor.l   d7,d6

        lea     $00840000,a1            ; hidden frame buffer
        lea     FPS_Y*2(a1),a2          ; line table entries
        moveq   #0,d4                   ; line number 0..6
.line:
        moveq   #0,d0
        move.w  (a2)+,d0                ; word offset of the line
        add.l   d0,d0
        lea     FPS_X(a1),a3
        adda.l  d0,a3
        rept    FPS_W/4
        move.l  d7,(a3)+
        endr
        lea     -FPS_W(a3),a3

        tst.w   d4
        beq.s   .next
        cmpi.w  #6,d4
        beq.s   .next
        moveq   #2,d2
        bsr.s   .glyph                  ; tens
        moveq   #8,d2
        bsr.s   .glyph                  ; units
        moveq   #16,d2
        bsr.s   .glyph                  ; tenths
        moveq   #24,d2
        bsr.s   .glyph                  ; longest hold
        moveq   #30,d2
        bsr.s   .glyph
        cmpi.w  #5,d4                   ; decimal point, bottom glyph row
        bne.s   .next
        move.l  d6,d0
        and.l   #$000000FF,d0
        eor.l   d7,d0
        move.w  d0,12(a3)               ; pixel 13 (byte writes of 0 are lost)
.next:
        addq.w  #1,d4
        cmpi.w  #7,d4
        blo.s   .line

.done:
        movem.l (sp)+,d0-d7/a0-a3       ; MOVEM leaves the flags alone
        bchg    #0,($FFFFC80C).w        ; the displaced instruction
        rts

; D2 = x in the box, D4 = line 1..5, A3 = line. Uses D0, D1, D3, A0.
.glyph:
        move.w  d2,d0                   ; glyph number from its position
        lea     .slot(pc),a0
        move.b  0(a0,d0.w),d0
        ext.w   d0
        lea     (FPS_DIGITS).l,a0
        moveq   #0,d1
        move.b  0(a0,d0.w),d1           ; font offset
        add.w   d4,d1
        lea     .font-1(pc),a0
        moveq   #0,d3
        move.b  0(a0,d1.w),d3           ; 4 pixels, bit 3 = leftmost
        lsl.w   #2,d3
        lea     .masks(pc),a0
        move.l  0(a0,d3.w),d0
        and.l   d6,d0
        eor.l   d7,d0
        move.l  d0,0(a3,d2.w)
        rts

.slot:                                  ; x position -> digit index
        dc.b    0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0
        dc.b    2,0,0,0,0,0,0,0,3,0,0,0,0,0,4,0

.masks:
        dc.l    $00000000,$000000FF,$0000FF00,$0000FFFF
        dc.l    $00FF0000,$00FF00FF,$00FFFF00,$00FFFFFF
        dc.l    $FF000000,$FF0000FF,$FF00FF00,$FF00FFFF
        dc.l    $FFFF0000,$FFFF00FF,$FFFFFF00,$FFFFFFFF

.font:
        dc.b    $06,$09,$09,$09,$06     ; 0
        dc.b    $02,$06,$02,$02,$07     ; 1
        dc.b    $0E,$01,$06,$08,$0F     ; 2
        dc.b    $0E,$01,$06,$01,$0E     ; 3
        dc.b    $09,$09,$0F,$01,$01     ; 4
        dc.b    $0F,$08,$0E,$01,$0E     ; 5
        dc.b    $06,$08,$0E,$09,$06     ; 6
        dc.b    $0F,$01,$02,$04,$04     ; 7
        dc.b    $06,$09,$06,$09,$06     ; 8
        dc.b    $06,$09,$07,$01,$06     ; 9
        even

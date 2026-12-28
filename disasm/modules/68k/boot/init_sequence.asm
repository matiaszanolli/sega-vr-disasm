; Generated assembly for $000200-$001684
; Branch targets: 185
; Labels: 162
; Format: DC.W with decoded mnemonics as comments

; External routine addresses (remapped ROM $0088xxxx/$0089xxxx)
INIT_C85C     equ   $0088C85C  ; boot init routine
INIT_0FBE     equ   $00880FBE  ; boot init routine
INIT_C7E8     equ   $0088C7E8  ; boot init routine
; GAME_INIT_CHAIN_A ($0088266C) — defined globally in system_init_orch.asm
; INIT_32X_B ($008826C8) — defined globally
; FM_WRITE ($008814BE) — defined globally in adapter_init.asm
; ROUTINE_155E ($0088155E) — defined globally in z80_commands.asm
OBJECT_UPDATE equ   $0088B684  ; object_update
; VBLANK_WAIT ($00884998) — defined globally
INIT_4262     equ   $00894262  ; boot init routine
INIT_4CBC     equ   $00884CBC  ; boot init routine

        org     $000200

        jmp     $00880838               ; $4EF9 $0088 $0838
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $0088170A               ; $4EF9 $0088 $170A
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00881684               ; $4EF9 $0088 $1684
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        jmp     $00880832               ; $4EF9 $0088 $0832
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        DC.W    $4D41               ; $0003C0 DC.W    $4D41
        addq.w  #1,(a3)                 ; $5253
        movea.l d3,a0                   ; $2043
        DC.W    $4845               ; $0003C6 SWAP    D5
        DC.W    $434B               ; $0003C8 DC.W    $434B
        movea.l a5,a0                   ; $204D
        DC.W    $4F44               ; $0003CC DC.W    $4F44
        DC.W    $4520               ; $0003CE DC.W    $4520
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d2                  ; $0002 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        DC.W    $0000,$C000         ; $0003DC ORI.B  #$C000,D0
        DC.W    $0600,$0280         ; $0003E0 ADDI.B  #$0280,D0
        DC.W    $0600,$0288         ; $0003E4 ADDI.B  #$0288,D0
        addi.b  #$00,d0                 ; $0600 $0000
        DC.W    $0600,$0140         ; $0003EC ADDI.B  #$0140,D0
        movea.l #$FFFFFFC0,a4           ; $287C $FFFF $FFC0
        move.l  #$00000000,$00A15128    ; $23FC $0000 $0000 $00A1 $5128
        move.w  #$2700,sr               ; $46FC $2700
        lea     $00A10000,a5            ; $4BF9 $00A1 $0000
        moveq   #$01,d0                 ; $7001
        cmpi.l  #$4D415253,$30EC(a5)    ; $0CAD $4D41 $5253 $30EC
        DC.W    $6600,$03E6         ; $000414 BNE.W  loc_0007FC
loc_000418:
        btst    #7,$5101(a5)            ; $082D $0007 $5101
        DC.W    $67F8               ; $00041E BEQ.S  loc_000418
        tst.l    $0008(a5)              ; $4AAD $0008
        DC.W    $6710               ; $000424 BEQ.S  loc_000436
        tst.w    $000C(a5)              ; $4A6D $000C
        DC.W    $670A               ; $00042A BEQ.S  loc_000436
        btst    #0,$5101(a5)            ; $082D $0000 $5101
        DC.W    $6600,$03B8         ; $000432 BNE.W  loc_0007EC
loc_000436:
        move.b  $0001(a5),d0            ; $102D $0001
        andi.b  #$0F,d0                 ; $0200 $000F
        DC.W    $6706               ; $00043E BEQ.S  loc_000446
        move.l  ($055A).w,$4000(a5)     ; $2B78 $055A $4000
loc_000446:
        moveq   #$00,d1                 ; $7200
        movea.l d1,a6                   ; $2C41
        DC.W    $4E66               ; $00044A MOVE    A6,USP
        lea     ($000004D4).l,a0        ; $41F9 $0000 $04D4
        bsr.w   vdp_reg_table_load+148  ; $6100 $0152
        bsr.w   vdp_vram_clear_via_dma  ; $6100 $0176
        lea     ($000004E8).l,a3        ; $47F9 $0000 $04E8
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        lea     $00C00011,a2            ; $45F9 $00C0 $0011
        move.w  #$0100,d7               ; $3E3C $0100
        moveq   #$00,d0                 ; $7000
        move.w  d7,$1100(a5)            ; $3B47 $1100
        move.w  d7,$1200(a5)            ; $3B47 $1200
loc_00047A:
        btst    d0,$1100(a5)            ; $012D $1100
        DC.W    $66FA               ; $00047E BNE.S  loc_00047A
        moveq   #$25,d2                 ; $7425
loc_000482:
        move.b  (a3)+,(a1)+             ; $12DB
        DC.W    $51CA,$FFFC         ; $000484 DBRA    D2,loc_000482
        move.w  d0,$1200(a5)            ; $3B40 $1200
        move.w  d0,$1100(a5)            ; $3B40 $1100
        move.w  d7,$1200(a5)            ; $3B47 $1200
        move.b  (a3)+,(a2)              ; $149B
        move.b  (a3)+,(a2)              ; $149B
        move.b  (a3)+,(a2)              ; $149B
        move.b  (a3)+,(a2)              ; $149B
        lea     ($000004C0).l,a0        ; $41F9 $0000 $04C0
        lea     $00FF0000,a1            ; $43F9 $00FF $0000
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        lea     $00FF0000,a0            ; $41F9 $00FF $0000
        jmp     (a0)                    ; $4ED0
        move.b  #$01,$5101(a5)          ; $1B7C $0001 $5101
        lea     ($000006BC).l,a0        ; $41F9 $0000 $06BC
        adda.l  #$00880000,a0           ; $D1FC $0088 $0000
        jmp     (a0)                    ; $4ED0
        DC.W    $0404,$303C         ; $0004D4 SUBI.B  #$303C,D4
        bchg    d3,(a4)                 ; $076C $0000
        DC.W    $0000,$FF00         ; $0004DC ORI.B  #$FF00,D0
        or.b    d0,(2,a7,d0.w)          ; $8137 $0002
        btst    d0,d0                   ; $0100
        DC.W    $0000,$AF01         ; $0004E6 ORI.B  #$AF01,D0
        add.b   d4,(a7)+                ; $D91F
        move.b  -(a7),-(a0)             ; $1127
        DC.W    $0021,$2600         ; $0004EE ORI.B  #$2600,-(A1)
        DC.W    $F977,$EDB0,$DDE1   ; $0004F2 MOVE.W  -$50(A7,A6.L),-$221F(A4)
        DC.W    $FDE1               ; $0004F8 MOVE.W  -(A1),<EA:3E>
        asl.w   #6,d7                   ; $ED47
        lsl.w   #6,d7                   ; $ED4F
        adda.l  -(a1),a0                ; $D1E1
        DC.W    $F108               ; $000500 MOVE.W  A0,-(A0)
        adda.l  d1,a4                   ; $D9C1
        adda.l  -(a1),a0                ; $D1E1
        DC.W    $F1F9,$F3ED,$5636,$E9E9; $000506 MOVE.W  $F3ED5636,$E9E9.W
        DC.W    $9FBF               ; $00050E SUB.L  D7,<EA:3F>
        DC.W    $DFFF               ; $000510 ADDA.L  <EA:3F>,A7
        DC.W    $4D41               ; $000512 DC.W    $4D41
        addq.w  #1,(a3)                 ; $5253
        movea.l a1,a0                   ; $2049
        DC.W    $6E69               ; $000518 BGT.S  loc_000583
        moveq   #$69,d2                 ; $7469
        DC.W    $616C               ; $00051C BSR.S  loc_00058A
        move.l  -(a6),d0                ; $2026
        movea.l (a3),a0                 ; $2053
        DC.W    $6563               ; $000522 BCS.S  loc_000587
        DC.W    $7572,$6974,$7920   ; $000524 MOVE.W  $74(A2,D6.L),$7920(A2)
        addq.w  #8,(103,a2,d6.l)        ; $5072 $6F67
        moveq   #$61,d1                 ; $7261
        DC.W    $6D20               ; $000530 BLT.S  loc_000552
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        movea.l d3,a0                   ; $2043
        DC.W    $6172               ; $00053C BSR.S  loc_0005B0
        moveq   #$72,d2                 ; $7472
        DC.W    $6964               ; $000540 BVS.S  loc_0005A6
        DC.W    $6765               ; $000542 BEQ.S  loc_0005A9
        movea.l (a6),a0                 ; $2056
        DC.W    $6572               ; $000546 BCS.S  loc_0005BA
        DC.W    $7369,$6F6E,$2020   ; $000548 MOVE.W  $6F6E(A1),$2020(A1)
        move.l  -(a0),d0                ; $2020
        DC.W    $436F               ; $000550 DC.W    $436F
loc_000552:
        moveq   #$79,d0                 ; $7079
        moveq   #$69,d1                 ; $7269
        DC.W    $6768               ; $000556 BEQ.S  loc_0005C0
        moveq   #$20,d2                 ; $7420
        subq.w  #1,d5                   ; $5345
        DC.W    $4741               ; $00055C DC.W    $4741
        movea.l d5,a0                   ; $2045
        link    a4,#$4552               ; $4E54 $4552
        addq.w  #8,(a2)                 ; $5052
        DC.W    $4953               ; $000566 DC.W    $4953
        DC.W    $4553               ; $000568 DC.W    $4553
        movea.l a4,a6                   ; $2C4C
        addq.w  #2,d4                   ; $5444
        move.l  -(a0),d7                ; $2E20
        move.w  $39342020,-(a0)         ; $3139 $3934 $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
loc_00058A:
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        move.l  -(a0),d0                ; $2020
        addq.w  #1,a7                   ; $524F
        DC.W    $4D20               ; $000598 DC.W    $4D20
        addq.w  #3,-(a5)                ; $5665
        moveq   #$73,d1                 ; $7273
        DC.W    $696F               ; $00059E BVS.S  loc_00060F
        DC.W    $6E20               ; $0005A0 BGT.S  loc_0005C2
        move.w  $3000(a6),-(a0)         ; $312E $3000
loc_0005A6:
        movem.l d0-d1/a1,-(a7)          ; $48E7 $C040
        lea     $00C00004,a1            ; $43F9 $00C0 $0004
loc_0005B0:
        move.w  (a1),d0                 ; $3011
        move.w  #$8000,d0               ; $303C $8000
        move.w  #$0100,d1               ; $323C $0100
loc_0005BA:
        move.w  #$0012,d7               ; $3E3C $0012
loc_0005BE:
        move.b  (a0)+,d0                ; $1018
loc_0005C0:
        move.w  d0,(a1)                 ; $3280
loc_0005C2:
        add.w   d1,d0                   ; $D041
        DC.W    $51CF,$FFF8         ; $0005C4 DBRA    D7,loc_0005BE
        movem.l (a7)+,d0-d1/a1          ; $4CDF $0203
        rts                             ; $4E75
loc_0005CE:
        movem.l d0/d7/a0-a1,-(a7)       ; $48E7 $81C0
        lea     ($0000063E).l,a0        ; $41F9 $0000 $063E
        lea     $00C00004,a1            ; $43F9 $00C0 $0004
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        move.l  (a0)+,(a1)              ; $2298
        move.w  d1,(-$4)(a1)            ; $3341 $FFFC
loc_0005F2:
        move.w  (a1),d0                 ; $3011
        btst    #1,d0                   ; $0800 $0001
        DC.W    $66F8               ; $0005F8 BNE.S  loc_0005F2
        move.w  (a0)+,(a1)              ; $3298
        move.w  (a0)+,(a1)              ; $3298
        moveq   #$00,d0                 ; $7000
        move.l  #$C0000000,(a1)         ; $22BC $C000 $0000
        moveq   #$0F,d7                 ; $7E0F
loc_000608:
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        DC.W    $51CF,$FFEE         ; $000618 DBRA    D7,loc_000608
        move.l  #$40000010,(a1)         ; $22BC $4000 $0010
        moveq   #$09,d7                 ; $7E09
loc_000624:
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        move.w  d0,(-$4)(a1)            ; $3340 $FFFC
        DC.W    $51CF,$FFEE         ; $000634 DBRA    D7,loc_000624
        movem.l (a7)+,d0/d7/a0-a1       ; $4CDF $0381
        rts                             ; $4E75
        or.b    d0,(a4)                 ; $8114
        DC.W    $8F01               ; $000640 OR.B   D7,D1
        DC.W    $93FF               ; $000642 SUBA.L  <EA:3F>,A1
        DC.W    $94FF               ; $000644 SUBA.W  <EA:3F>,A2
        subx.b  d0,d2                   ; $9500
        sub.b   d0,d3                   ; $9600
        subx.l  d0,d3                   ; $9780
        negx.b   d0                     ; $4000
        ori.l  #$81048F02,d0            ; $0080 $8104 $8F02
loc_000654:
        movem.l d0-d1/d7/a1,-(a7)       ; $48E7 $C140
        lea     $00A15180,a1            ; $43F9 $00A1 $5180
loc_00065E:
        bclr    #7,(-$80)(a1)           ; $08A9 $0007 $FF80
        DC.W    $66F8               ; $000664 BNE.S  loc_00065E
        move.w  #$00FF,d7               ; $3E3C $00FF
        moveq   #$00,d0                 ; $7000
        moveq   #$00,d1                 ; $7200
        move.w  #$00FF,$0004(a1)        ; $337C $00FF $0004
loc_000674:
        move.w  d1,$0006(a1)            ; $3341 $0006
        move.w  d0,$0008(a1)            ; $3340 $0008
        nop                             ; $4E71
loc_00067E:
        btst    #1,$000B(a1)            ; $0829 $0001 $000B
        DC.W    $66F8               ; $000684 BNE.S  loc_00067E
        addi.w  #$0100,d1               ; $0641 $0100
        DC.W    $51CF,$FFE8         ; $00068A DBRA    D7,loc_000674
        movem.l (a7)+,d0-d1/d7/a1       ; $4CDF $0283
        rts                             ; $4E75
loc_000694:
        movem.l d0/d7/a0,-(a7)          ; $48E7 $8180
        lea     $00A15200,a0            ; $41F9 $00A1 $5200
loc_00069E:
        bclr    #7,(-$100)(a0)          ; $08A8 $0007 $FF00
        DC.W    $66F8               ; $0006A4 BNE.S  loc_00069E
        move.w  #$001F,d7               ; $3E3C $001F
loc_0006AA:
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        DC.W    $51CF,$FFF6         ; $0006B2 DBRA    D7,loc_0006AA
        movem.l (a7)+,d0/d7/a0          ; $4CDF $0181
        rts                             ; $4E75
        lea     $00FF0000,a0            ; $41F9 $00FF $0000
        move.w  #$07FF,d7               ; $3E3C $07FF
        moveq   #$00,d0                 ; $7000
loc_0006C8:
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        move.l  d0,(a0)+                ; $20C0
        DC.W    $51CF,$FFEE         ; $0006D8 DBRA    D7,loc_0006C8
        move.w  #$0000,$1200(a5)        ; $3B7C $0000 $1200
        moveq   #$0A,d7                 ; $7E0A
loc_0006E4:
        DC.W    $51CF,$FFFE         ; $0006E4 DBRA    D7,loc_0006E4
        lea     $00A15100,a1            ; $43F9 $00A1 $5100
        moveq   #$00,d0                 ; $7000
        move.l  d0,$0020(a1)            ; $2340 $0020
        move.l  d0,$0024(a1)            ; $2340 $0024
        move.b  #$03,$5101(a5)          ; $1B7C $0003 $5101
        movea.l $00880000,a7            ; $2E79 $0088 $0000
loc_000704:
        bclr    #7,(a1)                 ; $0891 $0007
        DC.W    $66FA               ; $000708 BNE.S  loc_000704
        moveq   #$00,d0                 ; $7000
        move.w  d0,$0002(a1)            ; $3340 $0002
        move.w  d0,$0004(a1)            ; $3340 $0004
        move.w  d0,$0006(a1)            ; $3340 $0006
        move.l  d0,$0008(a1)            ; $2340 $0008
        move.l  d0,$000C(a1)            ; $2340 $000C
        move.w  d0,$0010(a1)            ; $3340 $0010
        move.w  d0,$0030(a1)            ; $3340 $0030
        move.w  d0,$0032(a1)            ; $3340 $0032
        move.w  d0,$0038(a1)            ; $3340 $0038
        move.w  d0,$0080(a1)            ; $3340 $0080
        move.w  d0,$0082(a1)            ; $3340 $0082
loc_000738:
        bclr    #0,$008B(a1)            ; $08A9 $0000 $008B
        DC.W    $66F8               ; $00073E BNE.S  loc_000738
        bsr.w   framebuffer_auto_fill_clear+22; $6100 $FF12
loc_000744:
        bset    #0,$008B(a1)            ; $08E9 $0000 $008B
        DC.W    $67F8               ; $00074A BEQ.S  loc_000744
        bsr.w   framebuffer_auto_fill_clear+22; $6100 $FF06
        bclr    #0,$008B(a1)            ; $08A9 $0000 $008B
        bsr.w   gfx_32x_cram_fill       ; $6100 $FF3C
        move.w  #$0040,d0               ; $303C $0040
        move.l  $0020(a1),d1            ; $2229 $0020
        cmpi.l  #$53514552,d1           ; $0C81 $5351 $4552
        DC.W    $6700,$0092         ; $000768 BEQ.W  loc_0007FC
        move.w  #$0080,d0               ; $303C $0080
        move.l  $0020(a1),d1            ; $2229 $0020
        cmpi.l  #$53444552,d1           ; $0C81 $5344 $4552
        DC.W    $6700,$0080         ; $00077A BEQ.W  loc_0007FC
        move.l  #$008802A2,($0070).w    ; $21FC $0088 $02A2 $0070
        move.w  #$0002,d0               ; $303C $0002
        moveq   #$00,d1                 ; $7200
        move.b  $0001(a5),d1            ; $122D $0001
        move.b  $0080(a1),d2            ; $1429 $0080
        lsl.w   #8,d2                   ; $E14A
        or.w    d2,d1                   ; $8242
        btst    #15,d1                  ; $0801 $000F
        DC.W    $660A               ; $00079C BNE.S  loc_0007A8
        btst    #6,d1                   ; $0801 $0006
        DC.W    $6700,$0058         ; $0007A2 BEQ.W  loc_0007FC
        DC.W    $6008               ; $0007A6 BRA.S  loc_0007B0
loc_0007A8:
        btst    #6,d1                   ; $0801 $0006
        DC.W    $6600,$004E         ; $0007AC BNE.W  loc_0007FC
loc_0007B0:
        moveq   #$20,d0                 ; $7020
        lea     $00880000,a0            ; $41F9 $0088 $0000
        move.w  $018E(a0),d6            ; $3C28 $018E
        tst.w    d6                     ; $4A46
        DC.W    $6700,$0010         ; $0007BE BEQ.W  loc_0007D0
loc_0007C2:
        move.w  $0028(a1),d2            ; $3429 $0028
        cmpi.w  #$0000,d2               ; $0C42 $0000
        DC.W    $67F6               ; $0007CA BEQ.S  loc_0007C2
        cmp.w   d6,d2                   ; $B446
        DC.W    $662C               ; $0007CE BNE.S  loc_0007FC
loc_0007D0:
        moveq   #$00,d0                 ; $7000
        move.l  d0,$0028(a1)            ; $2340 $0028
        move.l  d0,$002C(a1)            ; $2340 $002C
        move.w  (a4),d7                 ; $3E14
        movea.l #$FFFFFFC0,a6           ; $2C7C $FFFF $FFC0
        movem.l (a6),d0/d3-d7/a0-a6     ; $4CD6 $7FF9
        move.w  #$0000,ccr              ; $44FC $0000
        DC.W    $6014               ; $0007EA BRA.S  loc_000800
loc_0007EC:
        lea     $00A15100,a1            ; $43F9 $00A1 $5100
        move.w  d0,$0006(a1)            ; $3340 $0006
        move.w  #$8000,d0               ; $303C $8000
        DC.W    $6004               ; $0007FA BRA.S  loc_000800
loc_0007FC:
        move.w  #$0001,ccr              ; $44FC $0001
loc_000800:
        DC.W    $6528               ; $000800 BCS.S  loc_00082A
        lea     $00A15120,a0            ; $41F9 $00A1 $5120
loc_000808:
        cmpi.l  #$4D5F4F4B,(a0)         ; $0C90 $4D5F $4F4B
        DC.W    $66F8               ; $00080E BNE.S  loc_000808
loc_000810:
        cmpi.l  #$535F4F4B,$0004(a0)    ; $0CA8 $535F $4F4B $0004
        DC.W    $66F6               ; $000818 BNE.S  loc_000810
        move.l  #$00000000,(a0)         ; $20BC $0000 $0000
        btst    #15,d0                  ; $0800 $000F
        DC.W    $6612               ; $000824 BNE.S  loc_000838
        DC.W    $6000,$0260         ; $000826 BRA.W  loc_000A88
loc_00082A:
        btst    #5,d0                   ; $0800 $0005
        DC.W    $6600,$0678         ; $00082E BNE.W  loc_000EA8
        nop                             ; $4E71
        nop                             ; $4E71
        DC.W    $60F2               ; $000836 BRA.S  loc_00082A
loc_000838:
        lea     $00A15100,a4            ; $49F9 $00A1 $5100
        btst    #0,$0001(a4)            ; $082C $0000 $0001
        DC.W    $6720               ; $000844 BEQ.S  loc_000866
        btst    #1,$0001(a4)            ; $082C $0001 $0001
        DC.W    $665A               ; $00084C BNE.S  loc_0008A8
        lea     $00A10000,a5            ; $4BF9 $00A1 $0000
        movea.l #$FFFFFFC0,a4           ; $287C $FFFF $FFC0
        move.w  #$0F3C,d7               ; $3E3C $0F3C
        lea     $008806E4,a1            ; $43F9 $0088 $06E4
        jmp     (a1)                    ; $4ED1
loc_000866:
        move.l  #$00000000,$00A15128    ; $23FC $0000 $0000 $00A1 $5128
        lea     $00880894,a0            ; $41F9 $0088 $0894
        lea     $00FF0000,a1            ; $43F9 $00FF $0000
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        move.l  (a0)+,(a1)+             ; $22D8
        lea     $00FF0000,a0            ; $41F9 $00FF $0000
        jmp     (a0)                    ; $4ED0
        move.b  #$01,$0001(a4)          ; $197C $0001 $0001
        lea     $0088084E,a0            ; $41F9 $0088 $084E
        adda.l  #$00880000,a0           ; $D1FC $0088 $0000
        jmp     (a0)                    ; $4ED0
loc_0008A8:
        move.w  #$1000,d7               ; $3E3C $1000
loc_0008AC:
        cmpi.l  #$56524553,$00A1512C    ; $0CB9 $5652 $4553 $00A1 $512C
        DC.W    $57CF,$FFF4         ; $0008B6 DBEQ    D7,loc_0008AC
        DC.W    $6700,$00FA         ; $0008BA BEQ.W  loc_0009B6
        jsr     mars_regs_init_13(pc)   ; $4EBA $1D7E
        ori.b  #$03,$00A15103           ; $0039 $0003 $00A1 $5103
        lea     $00A15120,a0            ; $41F9 $00A1 $5120
loc_0008D0:
        cmpi.l  #$4D5F4F4B,(a0)         ; $0C90 $4D5F $4F4B
        DC.W    $66F8               ; $0008D6 BNE.S  loc_0008D0
loc_0008D8:
        cmpi.l  #$535F4F4B,$0004(a0)    ; $0CA8 $535F $4F4B $0004
        DC.W    $66F6               ; $0008E0 BNE.S  loc_0008D8
        move.l  #$00000000,(a0)         ; $20BC $0000 $0000
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_0008FE:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000906 BNE.S  loc_0008FE
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000992:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $00099A BNE.S  loc_000992
        lea     $00A130F1,a1            ; $43F9 $00A1 $30F1
        tst.b    (a1)                   ; $4A11
        moveq   #$00,d0                 ; $7000
        jsr     ($00C0).w               ; $4EB8 $00C0
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        jmp     system_boot_init+1198(pc); $4EFA $01B6
loc_0009B6:
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_0009CC:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $0009D4 BNE.S  loc_0009CC
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000A60:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000A68 BNE.S  loc_000A60
        lea     $00A130F1,a1            ; $43F9 $00A1 $30F1
        tst.b    (a1)                   ; $4A11
        moveq   #$00,d0                 ; $7000
        jsr     ($00C0).w               ; $4EB8 $00C0
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        jsr     mars_regs_init_13(pc)   ; $4EBA $1BBC
        jmp     system_boot_init+1198(pc); $4EFA $00E4
loc_000A88:
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_000A9E:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000AA6 BNE.S  loc_000A9E
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000B32:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000B3A BNE.S  loc_000B32
        lea     $00A130F1,a1            ; $43F9 $00A1 $30F1
        tst.b    (a1)                   ; $4A11
        moveq   #$00,d0                 ; $7000
        jsr     ($00C0).w               ; $4EB8 $00C0
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0001,$00A15104        ; $33FC $0001 $00A1 $5104
        lea     $00C00000,a6            ; $4DF9 $00C0 $0000
        lea     $00C00004,a5            ; $4BF9 $00C0 $0004
        jsr     hardware_init+16(pc)    ; $4EBA $0118
loc_000B6A:
        jsr     system_boot_init+1420(pc); $4EBA $00DC
        jsr     register_restore_from_table(pc); $4EBA $00EA
        lea     $00C00000,a6            ; $4DF9 $00C0 $0000
        lea     $00C00004,a5            ; $4BF9 $00C0 $0004
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_000B94:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000B9C BNE.S  loc_000B94
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        jsr     sh2_frame_sync_wrapper(pc); $4EBA $1418
        jsr     system_init_orch(pc)    ; $4EBA $0142
        jsr     double_cond_guard(pc)   ; $4EBA $019A
        jsr     INIT_C85C               ; $4EB9 $0088 $C85C
        jsr     INIT_0FBE               ; $4EB9 $0088 $0FBE
        move.l  #$00894262,$00FF0002    ; $23FC $0089 $4262 $00FF $0002
        jmp     $00FF0000               ; $4EF9 $00FF $0000
loc_000C48:
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  $00C00004,d0            ; $3039 $00C0 $0004
        btst    #1,d0                   ; $0800 $0001
        DC.W    $66F0               ; $000C56 BNE.S  loc_000C48
        rts                             ; $4E75
loc_000C5A:
        lea     hardware_init(pc),a6    ; $4DFA $0014
        movem.l (a6),d0-d3              ; $4CD6 $000F
        movem.l (a6),d4-d7              ; $4CD6 $00F0
        movem.l (a6),a0-a3              ; $4CD6 $0F00
        movem.l (a6),a4-a6              ; $4CD6 $7000
        rts                             ; $4E75
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
loc_000C80:
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_000C96:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000C9E BNE.S  loc_000C96
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        lea     ($FFFFC9A0).w,a1        ; $43F8 $C9A0
        moveq   #$00,d1                 ; $7200
        move.w  #$0D57,d7               ; $3E3C $0D57
loc_000D2C:
        move.l  d1,(a1)+                ; $22C1
        DC.W    $51CF,$FFFC         ; $000D2E DBRA    D7,loc_000D2C
        move.b  $00A10001,d0            ; $1039 $00A1 $0001
        move.b  d0,($FFFFEF04).w        ; $11C0 $EF04
        btst    #7,d0                   ; $0800 $0007
        sne      ($FFFFEF05).w          ; $56F8 $EF05
        btst    #6,d0                   ; $0800 $0006
        sne      ($FFFFEF06).w          ; $56F8 $EF06
        jsr     INIT_C7E8               ; $4EB9 $0088 $C7E8
        jsr     controller_input_init(pc); $4EBA $0B84
        jsr     input_dispatch_table_and_controller_port_init+90(pc); $4EBA $09B4
        move.b  #$01,($FFFFFDA9).w      ; $11FC $0001 $FDA9
        move.b  ($FFFFC818).w,($FFFFFEA4).w; $11F8 $C818 $FEA4
        rts                             ; $4E75
loc_000D68:
        jsr     fn_200_008_clear_ram(pc); $4EBA $0046
        jsr     vdp_reg_init(pc)        ; $4EBA $027C
        move.b  ($FFFFFEA4).w,d0        ; $1038 $FEA4
        cmp.b   ($FFFFC818).w,d0        ; $B038 $C818
        DC.W    $670A               ; $000D78 BEQ.S  loc_000D84
        jsr     input_dispatch_table_and_controller_port_init+90(pc); $4EBA $0990
        move.b  ($FFFFC818).w,($FFFFFEA4).w; $11F8 $C818 $FEA4
loc_000D84:
        jsr     vdp_dma_xfer_vram_clear+20(pc); $4EBA $02C2
        move.w  #$0083,$00A15100        ; $33FC $0083 $00A1 $5100
        andi.b  #$FC,$00A15181          ; $0239 $00FC $00A1 $5181
        jsr     GAME_INIT_CHAIN_A               ; $4EB9 $0088 $266C
        jsr     INIT_32X_B               ; $4EB9 $0088 $26C8
        lea     $008BA020,a2            ; $45F9 $008B $A020
        jmp     $0088284C               ; $4EF9 $0088 $284C
loc_000DB0:
        lea     $00FF1000,a1            ; $43F9 $00FF $1000
        moveq   #$00,d1                 ; $7200
        move.w  #$2E67,d7               ; $3E3C $2E67
loc_000DBC:
        move.l  d1,(a1)+                ; $22C1
        DC.W    $51CF,$FFFC         ; $000DBE DBRA    D7,loc_000DBC
        rts                             ; $4E75
loc_000DC4:
        tst.b    ($FFFFEF05).w          ; $4A38 $EF05
        DC.W    $6708               ; $000DC8 BEQ.S  loc_000DD2
        tst.b    ($FFFFEF06).w          ; $4A38 $EF06
        DC.W    $6602               ; $000DCE BNE.S  loc_000DD2
        rts                             ; $4E75
loc_000DD2:
        moveq   #$04,d0                 ; $7004
        jsr     FM_WRITE               ; $4EB9 $0088 $14BE
        moveq   #$0A,d1                 ; $720A
        jsr     ROUTINE_155E               ; $4EB9 $0088 $155E
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000DEA:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000DF2 BNE.S  loc_000DEA
        move.w  #$8C00,(a5)             ; $3ABC $8C00
        move.w  #$9010,(a5)             ; $3ABC $9010
        move.w  ($FFFFC874).w,d4        ; $3838 $C874
        bset    #4,d4                   ; $08C4 $0004
        move.w  d4,(a5)                 ; $3A84
        move.l  #$93809403,(a5)         ; $2ABC $9380 $9403
        move.l  #$95009688,(a5)         ; $2ABC $9500 $9688
        move.w  #$977F,(a5)             ; $3ABC $977F
        move.w  #$4000,(a5)             ; $3ABC $4000
        move.w  #$0083,($FFFFC876).w    ; $31FC $0083 $C876
        move.w  ($FFFFC876).w,(a5)      ; $3AB8 $C876
        move.w  ($FFFFC874).w,(a5)      ; $3AB8 $C874
        move.w  ($FFFFC874).w,d4        ; $3838 $C874
        bset    #4,d4                   ; $08C4 $0004
        move.w  d4,(a5)                 ; $3A84
        move.l  #$93409400,(a5)         ; $2ABC $9340 $9400
        move.l  #$954096C2,(a5)         ; $2ABC $9540 $96C2
        move.w  #$977F,(a5)             ; $3ABC $977F
        move.w  #$C000,(a5)             ; $3ABC $C000
        move.w  #$0080,($FFFFC876).w    ; $31FC $0080 $C876
        move.w  ($FFFFC876).w,(a5)      ; $3AB8 $C876
        move.w  ($FFFFC874).w,(a5)      ; $3AB8 $C874
        bclr    #6,($FFFFC80E).w        ; $08B8 $0006 $C80E
        move.l  #$008BB4DC,($FFFFC96C).w; $21FC $008B $B4DC $C96C
        move.b  #$01,($FFFFC809).w      ; $11FC $0001 $C809
        move.b  #$01,($FFFFC80A).w      ; $11FC $0001 $C80A
        bset    #6,($FFFFC80E).w        ; $08F8 $0006 $C80E
        move.b  #$01,($FFFFC802).w      ; $11FC $0001 $C802
        bset    #6,($FFFFC875).w        ; $08F8 $0006 $C875
        move.w  ($FFFFC874).w,(a5)      ; $3AB8 $C874
loc_000E84:
        jsr     OBJECT_UPDATE               ; $4EB9 $0088 $B684
        jsr     VBLANK_WAIT               ; $4EB9 $0088 $4998
        btst    #6,($FFFFC80E).w        ; $0838 $0006 $C80E
        DC.W    $66EC               ; $000E96 BNE.S  loc_000E84
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        divu.w  #$0000,d0               ; $80FC $0000
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
loc_000EA8:
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
loc_000EBE:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000EC6 BNE.S  loc_000EBE
        lea     $00A00000,a1            ; $43F9 $00A0 $0000
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$F3,(a1)+              ; $12FC $00F3
        move.b  #$C3,(a1)+              ; $12FC $00C3
        move.b  #$00,(a1)+              ; $12FC $0000
        move.b  #$00,(a1)+              ; $12FC $0000
        move.w  #$0000,$00A11200        ; $33FC $0000 $00A1 $1200
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  #$0100,$00A11200        ; $33FC $0100 $00A1 $1200
        move.w  (a7)+,sr                ; $46DF
        moveq   #$FF,d0                 ; $70FF
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        nop                             ; $4E71
        nop                             ; $4E71
        subi.b  #$20,d0                 ; $0400 $0020
        move.b  d0,$00C00011            ; $13C0 $00C0 $0011
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000F52:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $000F5A BNE.S  loc_000F52
        move.l  d1,-(a7)                ; $2F01
        jsr     vdp_reg_init(pc)        ; $4EBA $008A
        move.l  (a7)+,d1                ; $221F
        move.l  #$C0000000,(a5)         ; $2ABC $C000 $0000
        moveq   #$3F,d7                 ; $7E3F
        moveq   #$0E,d6                 ; $7C0E
loc_000F6E:
        move.w  d6,$00C00000            ; $33C6 $00C0 $0000
        DC.W    $51CF,$FFF8         ; $000F74 DBRA    D7,loc_000F6E
        bset    #6,($FFFFC875).w        ; $08F8 $0006 $C875
        move.w  ($FFFFC874).w,(a5)      ; $3AB8 $C874
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
        divu.w  #$0000,d0               ; $80FC $0000
        nop                             ; $4E71
        nop                             ; $4E71
        nop                             ; $4E71
loc_000F92:
        jsr     INIT_4262               ; $4EB9 $0089 $4262
        move.w  #$0004,($FFFFC87A).w    ; $31FC $0004 $C87A
        move.w  #$2300,sr               ; $46FC $2300
loc_000FA2:
        tst.w    ($FFFFC87A).w          ; $4A78 $C87A
        DC.W    $66FA               ; $000FA6 BNE.S  loc_000FA2
        DC.W    $60E8               ; $000FA8 BRA.S  loc_000F92
loc_000FAA:
        jsr     INIT_4CBC               ; $4EB9 $0088 $4CBC
        bset    #0,($FFFFC805).w        ; $08F8 $0000 $C805
loc_000FB6:
        tst.b    ($FFFFC805).w          ; $4A38 $C805
        DC.W    $66FA               ; $000FBA BNE.S  loc_000FB6
        DC.W    $60EC               ; $000FBC BRA.S  loc_000FAA
        moveq   #$0B,d7                 ; $7E0B
        lea     vdp_display_init+448(pc),a0; $41FA $FFD0
        lea     $00FF0000,a1            ; $43F9 $00FF $0000
        jmp     vdp_display_init+520(pc); $4EFA $000E
        moveq   #$09,d7                 ; $7E09
        lea     vdp_display_init+472(pc),a0; $41FA $FFD8
        lea     $00FF0000,a1            ; $43F9 $00FF $0000
loc_000FDA:
        move.w  #$2700,sr               ; $46FC $2700
loc_000FDE:
        move.w  (a0)+,(a1)+             ; $32D8
        DC.W    $51CF,$FFFC         ; $000FE0 DBRA    D7,loc_000FDE
        move.w  #$2300,sr               ; $46FC $2300
        rts                             ; $4E75
loc_000FEA:
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_000FF8:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $001000 BNE.S  loc_000FF8
        jsr     controller_input_init(pc); $4EBA $08D4
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  (a7)+,sr                ; $46DF
        lea     vdp_dma_xfer_vram_clear(pc),a0; $41FA $0022
        move.b  #$81,($FFFFC874).w      ; $11FC $0081 $C874
        move.b  $0001(a0),($FFFFC875).w ; $11E8 $0001 $C875
        move.w  #$8000,d0               ; $303C $8000
        moveq   #$12,d7                 ; $7E12
loc_001026:
        move.b  (a0)+,d0                ; $1018
        move.w  d0,(a5)                 ; $3A80
        addi.w  #$0100,d0               ; $0640 $0100
        DC.W    $51CF,$FFF6         ; $00102E DBRA    D7,loc_001026
        rts                             ; $4E75
        DC.W    $0424,$283C         ; $001034 SUBI.B  #$283C,-(A4)
        addi.w  #$0000,($00000700).l    ; $0679 $0000 $0000 $0700
        DC.W    $813B,$0002         ; $001040 OR.B   D0,$02(PC,D0.W)
        btst    d1,d0                   ; $0300
        DC.W    $0000,$40E7         ; $001046 ORI.B  #$40E7,D0
        move.w  #$2700,sr               ; $46FC $2700
        move.w  #$0100,$00A11100        ; $33FC $0100 $00A1 $1100
loc_001056:
        btst    #0,$00A11100            ; $0839 $0000 $00A1 $1100
        DC.W    $66F6               ; $00105E BNE.S  loc_001056
        move.w  ($FFFFC874).w,d4        ; $3838 $C874
        bset    #4,d4                   ; $08C4 $0004
        move.w  d4,(a5)                 ; $3A84
        move.w  #$8F01,(a5)             ; $3ABC $8F01
        move.l  #$93FF94FF,(a5)         ; $2ABC $93FF $94FF
        move.w  #$9780,(a5)             ; $3ABC $9780
        move.l  #$40000080,(a5)         ; $2ABC $4000 $0080
        move.w  #$0000,(a6)             ; $3CBC $0000
loc_001082:
        move.w  (a5),d7                 ; $3E15
        andi.w  #$0002,d7               ; $0247 $0002
        DC.W    $66F8               ; $001088 BNE.S  loc_001082
        move.w  #$8F02,(a5)             ; $3ABC $8F02
        move.w  ($FFFFC874).w,(a5)      ; $3AB8 $C874
        move.w  #$0000,$00A11100        ; $33FC $0000 $00A1 $1100
        move.w  (a7)+,sr                ; $46DF
        jsr     vdp_dma_xfer_vram_clear+120(pc); $4EBA $000E
        move.l  #$40000010,(a5)         ; $2ABC $4000 $0010
        moveq   #$00,d1                 ; $7200
        jmp     fast_fill_128_fixed+32(pc); $4EFA $37FE
loc_0010AC:
        move.l  #$C0000000,(a5)         ; $2ABC $C000 $0000
        moveq   #$00,d1                 ; $7200
        jmp     fast_fill_128_fixed(pc) ; $4EFA $37D2
        moveq   #$00,d1                 ; $7200
        move.l  #$72000003,(a5)         ; $2ABC $7200 $0003
        move.l  d1,(a6)                 ; $2C81
        rts                             ; $4E75
loc_0010C4:
        move.l  #$01000000,d4           ; $283C $0100 $0000
loc_0010CA:
        move.l  d0,(a5)                 ; $2A80
        move.w  d1,d3                   ; $3601
loc_0010CE:
        move.w  (a0)+,(a6)              ; $3C98
        DC.W    $51CB,$FFFC         ; $0010D0 DBRA    D3,loc_0010CE
        add.l   d4,d0                   ; $D084
        DC.W    $51CA,$FFF2         ; $0010D6 DBRA    D2,loc_0010CA
        rts                             ; $4E75
        move.l  #$01000000,d4           ; $283C $0100 $0000
loc_0010E2:
        move.l  d0,(a5)                 ; $2A80
        move.w  d1,d5                   ; $3A01
loc_0010E6:
        move.w  d3,(a6)                 ; $3C83
        DC.W    $51CD,$FFFC         ; $0010E8 DBRA    D5,loc_0010E6
        add.l   d4,d0                   ; $D084
        DC.W    $51CA,$FFF2         ; $0010EE DBRA    D2,loc_0010E2
        rts                             ; $4E75
loc_0010F4:
        movem.l d0-d7/a0-a1/a3-a5,-(a7) ; $48E7 $FFDC
        lea     $008811B8,a3            ; $47F9 $0088 $11B8
        lea     $00C00000,a4            ; $49F9 $00C0 $0000
        DC.W    $600A               ; $001104 BRA.S  loc_001110
loc_001106:
        movem.l d0-d7/a0-a1/a3-a5,-(a7) ; $48E7 $FFDC
        lea     $008811CE,a3            ; $47F9 $0088 $11CE
loc_001110:
        lea     $00FF7E00,a1            ; $43F9 $00FF $7E00
        move.w  (a0)+,d2                ; $3418
        lsl.w   #1,d2                   ; $E34A
        DC.W    $6404               ; $00111A BCC.S  loc_001120
        adda.w  #$000A,a3               ; $D6FC $000A
loc_001120:
        lsl.w   #2,d2                   ; $E54A
        movea.w d2,a5                   ; $3A42
        moveq   #$08,d3                 ; $7608
        moveq   #$00,d2                 ; $7400
        moveq   #$00,d4                 ; $7800
        bsr.w   tile_data_stream_byte_read; $6100 $00B8
        move.b  (a0)+,d5                ; $1A18
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
        move.w  #$0010,d6               ; $3C3C $0010
        DC.W    $6106               ; $001138 BSR.S  loc_001140
        movem.l (a7)+,d0-d7/a0-a1/a3-a5 ; $4CDF $3BFF
        rts                             ; $4E75
loc_001140:
        move.w  d6,d7                   ; $3E06
        subq.w  #8,d7                   ; $5147
        move.w  d5,d1                   ; $3205
        lsr.w   d7,d1                   ; $EE69
        cmpi.b  #$FC,d1                 ; $0C01 $00FC
        DC.W    $643E               ; $00114C BCC.S  loc_00118C
        andi.w  #$00FF,d1               ; $0241 $00FF
        add.w   d1,d1                   ; $D241
        move.b  (a1,d1.w),d0            ; $1031 $1000
        ext.w   d0                      ; $4880
        sub.w   d0,d6                   ; $9C40
        cmpi.w  #$0009,d6               ; $0C46 $0009
        DC.W    $6406               ; $001160 BCC.S  loc_001168
        addq.w  #8,d6                   ; $5046
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
loc_001168:
        move.b  (1,a1,d1.w),d1          ; $1231 $1001
        move.w  d1,d0                   ; $3001
        andi.w  #$000F,d1               ; $0241 $000F
        andi.w  #$00F0,d0               ; $0240 $00F0
loc_001176:
        lsr.w   #4,d0                   ; $E848
loc_001178:
        lsl.l   #4,d4                   ; $E98C
        or.b    d1,d4                   ; $8801
        subq.w  #1,d3                   ; $5343
        DC.W    $6606               ; $00117E BNE.S  loc_001186
        jmp     (a3)                    ; $4ED3
loc_001182:
        moveq   #$00,d4                 ; $7800
        moveq   #$08,d3                 ; $7608
loc_001186:
        DC.W    $51C8,$FFF0         ; $001186 DBRA    D0,loc_001178
        DC.W    $60B4               ; $00118A BRA.S  loc_001140
loc_00118C:
        subq.w  #6,d6                   ; $5D46
        cmpi.w  #$0009,d6               ; $0C46 $0009
        DC.W    $6406               ; $001192 BCC.S  loc_00119A
        addq.w  #8,d6                   ; $5046
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
loc_00119A:
        subq.w  #7,d6                   ; $5F46
        move.w  d5,d1                   ; $3205
        lsr.w   d6,d1                   ; $EC69
        move.w  d1,d0                   ; $3001
        andi.w  #$000F,d1               ; $0241 $000F
        andi.w  #$0070,d0               ; $0240 $0070
        cmpi.w  #$0009,d6               ; $0C46 $0009
        DC.W    $64C6               ; $0011AE BCC.S  loc_001176
        addq.w  #8,d6                   ; $5046
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
        DC.W    $60BE               ; $0011B6 BRA.S  loc_001176
        move.l  d4,(a4)                 ; $2884
        subq.w  #1,a5                   ; $534D
        move.w  a5,d4                   ; $380D
        DC.W    $66C2               ; $0011BE BNE.S  loc_001182
        rts                             ; $4E75
        DC.W    $B982               ; $0011C2 EOR.L  D4,D2
        move.l  d2,(a4)                 ; $2882
        subq.w  #1,a5                   ; $534D
        move.w  a5,d4                   ; $380D
        DC.W    $66B6               ; $0011CA BNE.S  loc_001182
        rts                             ; $4E75
        move.l  d4,(a4)+                ; $28C4
        subq.w  #1,a5                   ; $534D
        move.w  a5,d4                   ; $380D
        DC.W    $66AC               ; $0011D4 BNE.S  loc_001182
        rts                             ; $4E75
        DC.W    $B982               ; $0011D8 EOR.L  D4,D2
        move.l  d2,(a4)+                ; $28C2
        subq.w  #1,a5                   ; $534D
        move.w  a5,d4                   ; $380D
        DC.W    $66A0               ; $0011E0 BNE.S  loc_001182
        rts                             ; $4E75
loc_0011E4:
        move.b  (a0)+,d0                ; $1018
loc_0011E6:
        cmpi.b  #$FF,d0                 ; $0C00 $00FF
        DC.W    $6602               ; $0011EA BNE.S  loc_0011EE
        rts                             ; $4E75
loc_0011EE:
        move.w  d0,d7                   ; $3E00
loc_0011F0:
        move.b  (a0)+,d0                ; $1018
        cmpi.b  #$80,d0                 ; $0C00 $0080
        DC.W    $64EE               ; $0011F6 BCC.S  loc_0011E6
        move.b  d0,d1                   ; $1200
        andi.w  #$000F,d7               ; $0247 $000F
        andi.w  #$0070,d1               ; $0241 $0070
        or.w    d1,d7                   ; $8E41
        andi.w  #$000F,d0               ; $0240 $000F
        move.b  d0,d1                   ; $1200
        lsl.w   #8,d1                   ; $E149
        or.w    d1,d7                   ; $8E41
        moveq   #$08,d1                 ; $7208
        sub.w   d0,d1                   ; $9240
        DC.W    $660A               ; $001212 BNE.S  loc_00121E
        move.b  (a0)+,d0                ; $1018
        add.w   d0,d0                   ; $D040
        move.w  d7,(a1,d0.w)            ; $3387 $0000
        DC.W    $60D2               ; $00121C BRA.S  loc_0011F0
loc_00121E:
        move.b  (a0)+,d0                ; $1018
        lsl.w   d1,d0                   ; $E368
        add.w   d0,d0                   ; $D040
        moveq   #$01,d5                 ; $7A01
        lsl.w   d1,d5                   ; $E36D
        subq.w  #1,d5                   ; $5345
loc_00122A:
        move.w  d7,(a1,d0.w)            ; $3387 $0000
        addq.w  #2,d0                   ; $5440
        DC.W    $51CD,$FFF8         ; $001230 DBRA    D5,loc_00122A
        DC.W    $60BA               ; $001234 BRA.S  loc_0011F0
loc_001236:
        movem.l d0-d7/a1-a5,-(a7)       ; $48E7 $FF7C
        movea.w d0,a3                   ; $3640
        move.b  (a0)+,d0                ; $1018
        ext.w   d0                      ; $4880
        movea.w d0,a5                   ; $3A40
        move.b  (a0)+,d4                ; $1818
        lsl.b   #3,d4                   ; $E70C
        movea.w (a0)+,a2                ; $3458
        adda.w  a3,a2                   ; $D4CB
        movea.w (a0)+,a4                ; $3858
        adda.w  a3,a4                   ; $D8CB
        move.b  (a0)+,d5                ; $1A18
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
        moveq   #$10,d6                 ; $7C10
loc_001256:
        moveq   #$07,d0                 ; $7007
        move.w  d6,d7                   ; $3E06
        sub.w   d0,d7                   ; $9E40
        move.w  d5,d1                   ; $3205
        lsr.w   d7,d1                   ; $EE69
        andi.w  #$007F,d1               ; $0241 $007F
        move.w  d1,d2                   ; $3401
        cmpi.w  #$0040,d1               ; $0C41 $0040
        DC.W    $6404               ; $00126A BCC.S  loc_001270
        moveq   #$06,d0                 ; $7006
        lsr.w   #1,d2                   ; $E24A
loc_001270:
        bsr.w   tile_bit_stream_refill_with_mask_table+54; $6100 $0132
        andi.w  #$000F,d2               ; $0242 $000F
        lsr.w   #4,d1                   ; $E849
        add.w   d1,d1                   ; $D241
        DC.W    $4EFB,$104E         ; $00127C JMP     $4E(PC,D1.W)
loc_001280:
        move.w  a2,(a1)+                ; $32CA
        addq.w  #1,a2                   ; $524A
        DC.W    $51CA,$FFFA         ; $001284 DBRA    D2,loc_001280
        DC.W    $60CC               ; $001288 BRA.S  loc_001256
loc_00128A:
        move.w  a4,(a1)+                ; $32CC
        DC.W    $51CA,$FFFC         ; $00128C DBRA    D2,loc_00128A
        DC.W    $60C4               ; $001290 BRA.S  loc_001256
loc_001292:
        bsr.w   tile_bit_stream_unpacker; $6100 $0060
loc_001296:
        move.w  d1,(a1)+                ; $32C1
        DC.W    $51CA,$FFFC         ; $001298 DBRA    D2,loc_001296
        DC.W    $60B8               ; $00129C BRA.S  loc_001256
loc_00129E:
        bsr.w   tile_bit_stream_unpacker; $6100 $0054
loc_0012A2:
        move.w  d1,(a1)+                ; $32C1
        addq.w  #1,d1                   ; $5241
        DC.W    $51CA,$FFFA         ; $0012A6 DBRA    D2,loc_0012A2
        DC.W    $60AA               ; $0012AA BRA.S  loc_001256
loc_0012AC:
        bsr.w   tile_bit_stream_unpacker; $6100 $0046
loc_0012B0:
        move.w  d1,(a1)+                ; $32C1
        subq.w  #1,d1                   ; $5341
        DC.W    $51CA,$FFFA         ; $0012B4 DBRA    D2,loc_0012B0
        DC.W    $609C               ; $0012B8 BRA.S  loc_001256
loc_0012BA:
        cmpi.w  #$000F,d2               ; $0C42 $000F
        DC.W    $671C               ; $0012BE BEQ.S  loc_0012DC
loc_0012C0:
        bsr.w   tile_bit_stream_unpacker; $6100 $0032
        move.w  d1,(a1)+                ; $32C1
        DC.W    $51CA,$FFF8         ; $0012C6 DBRA    D2,loc_0012C0
        DC.W    $608A               ; $0012CA BRA.S  loc_001256
        DC.W    $60B2               ; $0012CC BRA.S  loc_001280
        DC.W    $60B0               ; $0012CE BRA.S  loc_001280
        DC.W    $60B8               ; $0012D0 BRA.S  loc_00128A
        DC.W    $60B6               ; $0012D2 BRA.S  loc_00128A
        DC.W    $60BC               ; $0012D4 BRA.S  loc_001292
        DC.W    $60C6               ; $0012D6 BRA.S  loc_00129E
        DC.W    $60D2               ; $0012D8 BRA.S  loc_0012AC
        DC.W    $60DE               ; $0012DA BRA.S  loc_0012BA
loc_0012DC:
        subq.w  #1,a0                   ; $5348
        cmpi.w  #$0010,d6               ; $0C46 $0010
        DC.W    $6602               ; $0012E2 BNE.S  loc_0012E6
        subq.w  #1,a0                   ; $5348
loc_0012E6:
        move.w  a0,d0                   ; $3008
        lsr.w   #1,d0                   ; $E248
        DC.W    $6402               ; $0012EA BCC.S  loc_0012EE
        addq.w  #1,a0                   ; $5248
loc_0012EE:
        movem.l (a7)+,d0-d7/a1-a5       ; $4CDF $3EFF
        rts                             ; $4E75
loc_0012F4:
        move.w  a3,d3                   ; $360B
        move.b  d4,d1                   ; $1204
        add.b   d1,d1                   ; $D201
        DC.W    $640A               ; $0012FA BCC.S  loc_001306
        subq.w  #1,d6                   ; $5346
        btst    d6,d5                   ; $0D05
        DC.W    $6704               ; $001300 BEQ.S  loc_001306
        ori.w  #$8000,d3                ; $0043 $8000
loc_001306:
        add.b   d1,d1                   ; $D201
        DC.W    $640A               ; $001308 BCC.S  loc_001314
        subq.w  #1,d6                   ; $5346
        btst    d6,d5                   ; $0D05
        DC.W    $6704               ; $00130E BEQ.S  loc_001314
        addi.w  #$4000,d3               ; $0643 $4000
loc_001314:
        add.b   d1,d1                   ; $D201
        DC.W    $640A               ; $001316 BCC.S  loc_001322
        subq.w  #1,d6                   ; $5346
        btst    d6,d5                   ; $0D05
        DC.W    $6704               ; $00131C BEQ.S  loc_001322
        addi.w  #$2000,d3               ; $0643 $2000
loc_001322:
        add.b   d1,d1                   ; $D201
        DC.W    $640A               ; $001324 BCC.S  loc_001330
        subq.w  #1,d6                   ; $5346
        btst    d6,d5                   ; $0D05
        DC.W    $6704               ; $00132A BEQ.S  loc_001330
        ori.w  #$1000,d3                ; $0043 $1000
loc_001330:
        add.b   d1,d1                   ; $D201
        DC.W    $640A               ; $001332 BCC.S  loc_00133E
        subq.w  #1,d6                   ; $5346
        btst    d6,d5                   ; $0D05
        DC.W    $6704               ; $001338 BEQ.S  loc_00133E
        ori.w  #$0800,d3                ; $0043 $0800
loc_00133E:
        move.w  d5,d1                   ; $3205
        move.w  d6,d7                   ; $3E06
        sub.w   a5,d7                   ; $9E4D
        DC.W    $6428               ; $001344 BCC.S  loc_00136E
        move.w  d7,d6                   ; $3C07
        addi.w  #$0010,d6               ; $0646 $0010
        neg.w    d7                     ; $4447
        lsl.w   d7,d1                   ; $EF69
        move.b  (a0),d5                 ; $1A10
        rol.b   d7,d5                   ; $EF3D
        add.w   d7,d7                   ; $DE47
        DC.W    $CA7B,$702A         ; $001356 AND.W  $2A(PC,D7.W),D5
        add.w   d5,d1                   ; $D245
loc_00135C:
        move.w  a5,d0                   ; $300D
        add.w   d0,d0                   ; $D040
        DC.W    $C27B,$0020         ; $001360 AND.W  $20(PC,D0.W),D1
        add.w   d3,d1                   ; $D243
        move.b  (a0)+,d5                ; $1A18
        lsl.w   #8,d5                   ; $E14D
        move.b  (a0)+,d5                ; $1A18
        rts                             ; $4E75
loc_00136E:
        DC.W    $6710               ; $00136E BEQ.S  loc_001380
        lsr.w   d7,d1                   ; $EE69
        move.w  a5,d0                   ; $300D
        add.w   d0,d0                   ; $D040
        DC.W    $C27B,$000A         ; $001376 AND.W  $0A(PC,D0.W),D1
        add.w   d3,d1                   ; $D243
        move.w  a5,d0                   ; $300D
        DC.W    $6024               ; $00137E BRA.S  loc_0013A4
loc_001380:
        moveq   #$10,d6                 ; $7C10
        DC.W    $60D8               ; $001382 BRA.S  loc_00135C
        ori.b  #$03,d1                  ; $0001 $0003
        ori.b  #$0F,d7                  ; $0007 $000F
        ori.b  #$3F,(a7)+               ; $001F $003F
        DC.W    $007F,$00FF         ; $001390 ORI.W  #$00FF,<EA:3F>
        DC.W    $01FF               ; $001394 BSET    D0,<EA:3F>
        DC.W    $03FF               ; $001396 BSET    D1,<EA:3F>
        DC.W    $07FF               ; $001398 BSET    D3,<EA:3F>
        DC.W    $0FFF               ; $00139A BSET    D7,<EA:3F>
        DC.W    $1FFF               ; $00139C MOVE.B  <EA:3F>,<EA:3F>
        DC.W    $3FFF               ; $00139E MOVE.W  <EA:3F>,<EA:3F>
        DC.W    $7FFF               ; $0013A0 MOVE.W  <EA:3F>,<EA:3F>
        DC.W    $FFFF               ; $0013A2 MOVE.W  <EA:3F>,<EA:3F>
loc_0013A4:
        sub.w   d0,d6                   ; $9C40
        cmpi.w  #$0009,d6               ; $0C46 $0009
        DC.W    $6406               ; $0013AA BCC.S  loc_0013B2
        addq.w  #8,d6                   ; $5046
        asl.w   #8,d5                   ; $E145
        move.b  (a0)+,d5                ; $1A18
loc_0013B2:
        rts                             ; $4E75
loc_0013B4:
        subq.l  #2,a7                   ; $558F
        move.b  (a0)+,$0001(a7)         ; $1F58 $0001
        move.b  (a0)+,(a7)              ; $1E98
        move.w  (a7),d5                 ; $3A17
        moveq   #$0F,d4                 ; $780F
loc_0013C0:
        lsr.w   #1,d5                   ; $E24D
        move.w  sr,d6                   ; $40C6
        DC.W    $51CC,$000C         ; $0013C4 DBRA    D4,loc_0013D2
        move.b  (a0)+,$0001(a7)         ; $1F58 $0001
        move.b  (a0)+,(a7)              ; $1E98
        move.w  (a7),d5                 ; $3A17
        moveq   #$0F,d4                 ; $780F
loc_0013D2:
        move.w  d6,ccr                  ; $44C6
        DC.W    $6404               ; $0013D4 BCC.S  loc_0013DA
        move.b  (a0)+,(a1)+             ; $12D8
        DC.W    $60E6               ; $0013D8 BRA.S  loc_0013C0
loc_0013DA:
        moveq   #$00,d3                 ; $7600
        lsr.w   #1,d5                   ; $E24D
        move.w  sr,d6                   ; $40C6
        DC.W    $51CC,$000C         ; $0013E0 DBRA    D4,loc_0013EE
        move.b  (a0)+,$0001(a7)         ; $1F58 $0001
        move.b  (a0)+,(a7)              ; $1E98
        move.w  (a7),d5                 ; $3A17
        moveq   #$0F,d4                 ; $780F
loc_0013EE:
        move.w  d6,ccr                  ; $44C6
        DC.W    $652C               ; $0013F0 BCS.S  loc_00141E
        lsr.w   #1,d5                   ; $E24D
        DC.W    $51CC,$000C         ; $0013F4 DBRA    D4,loc_001402
        move.b  (a0)+,$0001(a7)         ; $1F58 $0001
        move.b  (a0)+,(a7)              ; $1E98
        move.w  (a7),d5                 ; $3A17
        moveq   #$0F,d4                 ; $780F
loc_001402:
        roxl.w   #1,d3                  ; $E353
        lsr.w   #1,d5                   ; $E24D
        DC.W    $51CC,$000C         ; $001406 DBRA    D4,loc_001414
        move.b  (a0)+,$0001(a7)         ; $1F58 $0001
        move.b  (a0)+,(a7)              ; $1E98
        move.w  (a7),d5                 ; $3A17
        moveq   #$0F,d4                 ; $780F
loc_001414:
        roxl.w   #1,d3                  ; $E353
        addq.w  #1,d3                   ; $5243
        moveq   #$FF,d2                 ; $74FF
        move.b  (a0)+,d2                ; $1418
        DC.W    $6016               ; $00141C BRA.S  loc_001434
loc_00141E:
        move.b  (a0)+,d0                ; $1018
        move.b  (a0)+,d1                ; $1218
        moveq   #$FF,d2                 ; $74FF
        move.b  d1,d2                   ; $1401
        lsl.w   #5,d2                   ; $EB4A
        move.b  d0,d2                   ; $1400
        andi.w  #$0007,d1               ; $0241 $0007
        DC.W    $6710               ; $00142E BEQ.S  loc_001440
        move.b  d1,d3                   ; $1601
        addq.w  #1,d3                   ; $5243
loc_001434:
        move.b  (a1,d2.w),d0            ; $1031 $2000
        move.b  d0,(a1)+                ; $12C0
        DC.W    $51CB,$FFF8         ; $00143A DBRA    D3,loc_001434
        DC.W    $6080               ; $00143E BRA.S  loc_0013C0
loc_001440:
        move.b  (a0)+,d1                ; $1218
        DC.W    $670C               ; $001442 BEQ.S  loc_001450
        cmpi.b  #$01,d1                 ; $0C01 $0001
        DC.W    $6700,$FF76         ; $001448 BEQ.W  loc_0013C0
        move.b  d1,d3                   ; $1601
        DC.W    $60E4               ; $00144E BRA.S  loc_001434
loc_001450:
        addq.l  #2,a7                   ; $548F
        rts                             ; $4E75
        movem.w d0/d6-d7,-(a7)          ; $48A7 $8300
        andi.l  #$00FFFFFF,d0           ; $0280 $00FF $FFFF
        move.w  d0,d6                   ; $3C00
        andi.l  #$00003FFF,d6           ; $0286 $0000 $3FFF
        ori.w  #$4000,d6                ; $0046 $4000
        DC.W    $4846               ; $00146A SWAP    D6
        moveq   #$0E,d7                 ; $7E0E
        lsr.w   d7,d0                   ; $EE68
        or.l    d6,d0                   ; $8086
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.l  d0,(a5)                 ; $2A80
        move.w  (a7)+,sr                ; $46DF
        movem.w (a7)+,d0/d6-d7          ; $4C9F $00C1
        rts                             ; $4E75
        move.w  d0,-(a7)                ; $3F00
        andi.l  #$00003FFF,d0           ; $0280 $0000 $3FFF
        ori.w  #$4000,d0                ; $0040 $4000
        DC.W    $4840               ; $00148E SWAP    D0
        addi.w  #$0010,d0               ; $0640 $0010
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.l  d0,(a5)                 ; $2A80
        move.w  (a7)+,sr                ; $46DF
        move.w  (a7)+,d0                ; $301F
        rts                             ; $4E75
        move.w  d0,-(a7)                ; $3F00
        andi.l  #$0000007F,d0           ; $0280 $0000 $007F
        addi.w  #$C000,d0               ; $0640 $C000
        DC.W    $4840               ; $0014AE SWAP    D0
        move.w  sr,-(a7)                ; $40E7
        move.w  #$2700,sr               ; $46FC $2700
        move.l  d0,(a5)                 ; $2A80
        move.w  (a7)+,sr                ; $46DF
        move.w  (a7)+,d0                ; $301F
        rts                             ; $4E75
        moveq   #$03,d2                 ; $7403
loc_0014C0:
        moveq   #$00,d1                 ; $7200
        move.b  d0,d1                   ; $1200
        DC.W    $6712               ; $0014C4 BEQ.S  loc_0014D8
        lsl.w   #3,d1                   ; $E749
        lea     tile_decompression_disp_b(pc),a0; $41FA $0016
        move.l  (-8,a0,d1.w),(a5)       ; $2AB0 $10F8
        movea.l (-4,a0,d1.w),a0         ; $2070 $10FC
        jsr     tile_decompressor_setup(pc); $4EBA $FC1E
loc_0014D8:
        ror.l   #8,d0                   ; $E098
        DC.W    $51CA,$FFE4         ; $0014DA DBRA    D2,loc_0014C0
        rts                             ; $4E75
        negx.b   d0                     ; $4000
        ori.b  #$00,d0                  ; $0000 $0000
        DC.W    $0000,$4220         ; $0014E6 ORI.B  #$4220,D0
        ori.b  #$92,d0                  ; $0000 $0092
        DC.W    $AC0C               ; $0014EE MOVE.L  A4,D6
        clr.b    -(a0)                  ; $4220
        ori.b  #$92,d0                  ; $0000 $0092
        DC.W    $ACCC               ; $0014F6 MOVE.L  A4,(A6)+
        clr.b    -(a0)                  ; $4220
        ori.b  #$92,d0                  ; $0000 $0092
        DC.W    $AD78,$4000,$0000   ; $0014FE MOVE.L  $4000.W,$0000(A6)
        ori.b  #$00,d0                  ; $0000 $0000
        negx.b   d0                     ; $4000
        ori.b  #$00,d0                  ; $0000 $0000
        DC.W    $0000,$4020         ; $00150E ORI.B  #$4020,D0
        ori.b  #$8B,d0                  ; $0000 $008B
        DC.W    $F000               ; $001516 MOVE.W  D0,D0
        clr.b    -(a0)                  ; $4220
        ori.b  #$90,d0                  ; $0000 $0090
        move.w  a6,(a5,d6.w)            ; $3B8E $6000
        ori.b  #$90,d0                  ; $0000 $0090
        ror.w   (a2)+                   ; $E6DA
        addq.b  #7,d0                   ; $5E00
        ori.b  #$90,d1                  ; $0001 $0090
        lsl.l   #2,d6                   ; $E58E
        moveq   #$03,d2                 ; $7403
loc_001532:
        moveq   #$00,d1                 ; $7200
        move.b  d0,d1                   ; $1200
        DC.W    $670E               ; $001536 BEQ.S  loc_001546
        lsl.w   #3,d1                   ; $E749
        DC.W    $207B,$100A         ; $00153A MOVEA.L $0A(PC,D1.W),A0
        DC.W    $287B,$100A         ; $00153E MOVEA.L $0A(PC,D1.W),A4
        jsr     tile_decompressor_setup+18(pc); $4EBA $FBC2
loc_001546:
        ror.l   #8,d0                   ; $E098
        DC.W    $51CA,$FFE8         ; $001548 DBRA    D2,loc_001532
        rts                             ; $4E75
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        moveq   #$03,d2                 ; $7403
loc_001560:
        moveq   #$00,d0                 ; $7000
        move.b  d1,d0                   ; $1001
        DC.W    $6714               ; $001564 BEQ.S  loc_00157A
        mulu.w  #$000A,d0               ; $C0FC $000A
        DC.W    $41FB,$001A         ; $00156A LEA     $1A(PC,D0.W),A0
        move.w  -(a0),d0                ; $3020
        movea.l -(a0),a1                ; $2260
        move.l  -(a0),d3                ; $2620
        movea.l d3,a0                   ; $2043
        jsr     tile_decompressor_engine+72(pc); $4EBA $FCBE
loc_00157A:
        ror.l   #8,d1                   ; $E099
        DC.W    $51CA,$FFE2         ; $00157C DBRA    D2,loc_001560
        move.w  #$2300,sr               ; $46FC $2300
        rts                             ; $4E75
        ori.l  #$000000FF,(a0)          ; $0090 $0000 $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$00,(a1)                ; $0011 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$00,d0                  ; $0000 $0000
        ori.b  #$90,d0                  ; $0000 $0090
        move.l  -(a4),(-1,a1,d0.w)      ; $23A4 $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$90,(a1)                ; $0011 $0090
        bclr    d2,(-1,a2,d0.w)         ; $05B2 $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$90,(a1)                ; $0011 $0090
        DC.W    $0A7C,$00FF,$1000   ; $0015BA EORI.W  #$00FF,#$1000
        ori.b  #$90,(a1)                ; $0011 $0090
        move.b  $00FF(a2),d0            ; $102A $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$90,(a1)                ; $0011 $0090
        movea.w (-1,a4,d0.w),a5         ; $3A74 $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$90,(a1)                ; $0011 $0090
        move.w  (a6)+,(a5)+             ; $3ADE
        DC.W    $00FF               ; $0015DA DC.W    $00FF
        move.b  d0,d0                   ; $1000
        ori.b  #$90,(a1)                ; $0011 $0090
        move.w  #$00FF,-(a5)            ; $3B3C $00FF
        move.b  d0,d0                   ; $1000
        DC.W    $0011,$7403         ; $0015E8 ORI.B  #$7403,(A1)
loc_0015EC:
        moveq   #$00,d1                 ; $7200
        move.b  d0,d1                   ; $1200
        DC.W    $6716               ; $0015F0 BEQ.S  loc_001608
        lsl.w   #3,d1                   ; $E749
        DC.W    $207B,$1012         ; $0015F4 MOVEA.L $12(PC,D1.W),A0
        DC.W    $227B,$1012         ; $0015F8 MOVEA.L $12(PC,D1.W),A1
        movem.l d0/d2,-(a7)             ; $48E7 $A000
        jsr     lzss_decompress(pc)     ; $4EBA $FDB2
        movem.l (a7)+,d0/d2             ; $4CDF $0005
loc_001608:
        ror.l   #8,d0                   ; $E098
        DC.W    $51CA,$FFE0         ; $00160A DBRA    D2,loc_0015EC
loc_00160E:
        rts                             ; $4E75
        ori.l  #$3B8E00FF,(a0)          ; $0090 $3B8E $00FF
        move.b  d0,d0                   ; $1000
        ori.l  #$5A7E00FF,(a0)          ; $0090 $5A7E $00FF
        move.b  d0,d0                   ; $1000
        ori.l  #$77CE00FF,(a0)          ; $0090 $77CE $00FF
        move.b  d0,d0                   ; $1000
        ori.l  #$992E00FF,(a0)          ; $0090 $992E $00FF
        move.b  d0,d0                   ; $1000
        ori.l  #$C30E00FF,(a0)          ; $0090 $C30E $00FF
        move.b  d0,d0                   ; $1000
        move.w  #$2700,sr               ; $46FC $2700
        moveq   #$03,d2                 ; $7403
loc_00163E:
        moveq   #$00,d1                 ; $7200
        move.b  d0,d1                   ; $1200
        DC.W    $671C               ; $001642 BEQ.S  loc_001660
        mulu.w  #$000C,d1               ; $C2FC $000C
        movem.l d0-d2,-(a7)             ; $48E7 $E000
        DC.W    $41FB,$101E         ; $00164C LEA     $1E(PC,D1.W),A0
        move.w  -(a0),d2                ; $3420
        move.w  -(a0),d1                ; $3220
        move.l  -(a0),d0                ; $2020
        movea.l -(a0),a0                ; $2060
        jsr     vdp_data_fill(pc)       ; $4EBA $FA6A
        movem.l (a7)+,d0-d2             ; $4CDF $0007
loc_001660:
        ror.l   #8,d0                   ; $E098
        DC.W    $51CA,$FFDA         ; $001662 DBRA    D2,loc_00163E
        move.w  #$2300,sr               ; $46FC $2300
        rts                             ; $4E75
        DC.W    $00FF               ; $00166C DC.W    $00FF
        move.b  d0,d0                   ; $1000
        DC.W    $659C               ; $001670 BCS.S  loc_00160E
        ori.b  #$0D,d2                  ; $0002 $000D
        ori.b  #$FF,d3                  ; $0003 $00FF
        move.b  d0,d0                   ; $1000
        DC.W    $6000,$0002         ; $00167C BRA.W  loc_001680
loc_001680:
        ori.b  #$1B,-(a7)               ; $0027 $001B

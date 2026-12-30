; ============================================================================
; input_dispatch_table_and_controller_port_init — Input Dispatch Table and Controller Port Init
; ROM Range: $0016B2-$00178E (220 bytes)
; ============================================================================
; Data prefix ($0016B2-$00170B): Input handler dispatch table containing
; ROM subroutine addresses ($008819FE, $00881A6E, etc.) for various
; input processing routines. Final entry is RTE at $00170A.
;
; Code entry at $00170C (controller_port_init): Initializes controller
; port configuration for both player ports:
;   1. Clears port detection flags
;   2. Writes 16-byte controller config per port (TH/TR/TL pin modes)
;   3. Selects appropriate 8-byte port profile based on hardware version
;      register bit 0 (domestic/overseas) and bit 1 (NTSC/PAL)
;   4. Copies selected profile to RAM at $FE94 (port config area)
;
; Entry: Called from hardware_init
; Uses: D0, D7, A0, A1, A3, A4, A5
; ============================================================================

input_dispatch_table_and_controller_port_init:
        DC.W    $0088                           ; $0016B2
        DC.W    $19FE                           ; $0016B4
        DC.W    $0088                           ; $0016B6
        DC.W    $19FE                           ; $0016B8
        DC.W    $0088                           ; $0016BA
        DC.W    $19FE                           ; $0016BC
        DC.W    $0001                           ; $0016BE
        or.b    d0,d1                   ; $8200
        ifd     VR60_SWAP30
        dc.l    s30_vint10+$00880000            ; $0016C2  swap30 V-INT $10
        else
        DC.W    $0088                           ; $0016C2
        DC.W    $1A6E                           ; $0016C4
        endif
        DC.W    $0088                           ; $0016C6  V-INT $14: vdp_dma_xfer_setup_001a72
        DC.W    $1A72                           ; $0016C8
        DC.W    $0088                           ; $0016CA
        DC.W    $1C66                           ; $0016CC
        DC.W    $0088                           ; $0016CE  V-INT $1C: vdp_dma_xfer_setup_001aca
        DC.W    $1ACA                           ; $0016D0
        DC.W    $0088                           ; $0016D2
        DC.W    $19FE                           ; $0016D4
        DC.W    $0088                           ; $0016D6
        DC.W    $1E42                           ; $0016D8
        DC.W    $0088                           ; $0016DA
        MOVE.B  (A4),-(A5)                      ; $0016DC
        DC.W    $0088                           ; $0016DE
        DC.W    $1A64                           ; $0016E0
        DC.W    $0088                           ; $0016E2
        DC.W    $1BA8                           ; $0016E4
        DC.W    $0088                           ; $0016E6
        MOVE.B  (A4),(A7)                       ; $0016E8
        DC.W    $0088                           ; $0016EA
        DC.W    $1F4A                           ; $0016EC
        DC.W    $0088                           ; $0016EE
        MOVE.L  (A0),D0                         ; $0016F0
        ORI.B  #$01,D0                          ; $0016F2
        DC.W    $0088                           ; $0016F6
        DC.W    $1DBE                           ; $0016F8
        ORI.B  #$01,D0                          ; $0016FA
        ORI.B  #$01,D0                          ; $0016FE
        ORI.B  #$01,D0                          ; $001702
        DC.W    $0089                           ; $001706  VR60 Phase 8: → vint_unified_60fps
        DC.W    $C392                           ; $001708  (was $0088/$1D0C → vdp_dma_frame_swap_037)
        RTE                                     ; $00170A
        MOVE.B  #$00,(-366).W                   ; $00170C
        MOVE.B  #$00,(-365).W                   ; $001712
        LEA     (-382).W,A1                     ; $001718
        MOVE.B  #$04,(A1)+                      ; $00171C
        MOVE.B  #$06,(A1)+                      ; $001720
        MOVE.B  #$01,(A1)+                      ; $001724
        MOVE.B  #$00,(A1)+                      ; $001728
        MOVE.B  #$05,(A1)+                      ; $00172C
        MOVE.B  #$0A,(A1)+                      ; $001730
        MOVE.B  #$09,(A1)+                      ; $001734
        MOVE.B  #$08,(A1)+                      ; $001738
        MOVE.B  #$04,(A1)+                      ; $00173C
        MOVE.B  #$06,(A1)+                      ; $001740
        MOVE.B  #$01,(A1)+                      ; $001744
        MOVE.B  #$00,(A1)+                      ; $001748
        MOVE.B  #$05,(A1)+                      ; $00174C
        MOVE.B  #$0A,(A1)+                      ; $001750
        MOVE.B  #$09,(A1)+                      ; $001754
        MOVE.B  #$08,(A1)                       ; $001758
        LEA     (-364).W,A1                     ; $00175C
        lea     controller_read_button_remap+8(pc),a3; $47FA $0034
        BTST    #0,(-14312).W                   ; $001764
        BNE.S  .domestic_profile                        ; $00176A
        lea     controller_read_button_remap(pc),a3; $47FA $0020
.domestic_profile:
        JSR     .copy_profile(PC)                   ; $001770
        lea     controller_read_button_remap+8(pc),a3; $47FA $0020
        BTST    #1,(-14312).W                   ; $001778
        BNE.S  .copy_profile                        ; $00177E
        lea     controller_read_button_remap(pc),a3; $47FA $000C
.copy_profile:
        MOVEQ   #$07,D7                         ; $001784
.copy_loop:
        MOVE.B  (A3)+,(A1)+                     ; $001786
        DBRA    D7,.copy_loop                    ; $001788
        RTS                                     ; $00178C

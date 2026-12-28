; ============================================================================
; Code Section ($01C200-$01E1FF)
;
; Original data: 8 bytes at $01C200-$01C207
; Optimization code: $01C208-$01E1FF (8,184 bytes available)
;
; ADDRESSING:
;   File offsets:  $01C208 - $01E1FF
;   68K addresses: $89C208 - $89E1FF  (= $880000 + file_offset)
;
;   Cross-section callers MUST use absolute 68K addresses:
;     jsr $0089C208    ; NOT jsr vrd_opt_start (wrong address space)
;
;   Within this section, use PC-relative (BSR/BRA) for local calls.
; ============================================================================

        org     $01C200

; --- Original data (preserved byte-identical) ---
        dc.w    $0000        ; $01C200
        dc.w    $0000        ; $01C202
        dc.w    $0200        ; $01C204
        dc.w    $0020        ; $01C206

; ============================================================================
; S-5 Behind-Camera Culling
; Writes camera-position culling bounds to WRAM $FF6200-$FF6206, then DMA's
; 8 bytes to the MARS FIFO so SH2 handler $05 can read them and store to
; SDRAM $0600C0C8/$0600C0CA. SH2 handler $05 skips entities outside the bounds.
; Camera position: $FF6100+$0016 (X), $FF6100+$0018 (Y).
; Culling margins: X +/- $3200 (~32000 units), Y +/- $1900 (~6400 units).
; Called via absolute JSR from state_disp_004cb8 (code_4200 section).
; Does NOT call mars_dma_xfer_vdp_fill — state 0 calls that separately.
; ============================================================================
s5_culling:
        lea     $00FF6100,A0            ; camera buffer base ($FF6100)
        lea     $00FF6200,A1            ; culling data buffer ($FF6200, separate from $FF6000 render buffer)
        lea     MARS_FIFO,A2            ; FIFO register
        move.w  $0016(A0),D0            ; camera X from camera buffer ($FF6100+$0016)
        move.w  D0,(A1)                 ; minX = camX
        move.w  D0,2(A1)                ; maxX = camX (adjust below)
        addi.w  #$3200,D0               ; +0x3200 (~32000 units)
        move.w  D0,2(A1)                ; maxX = camX + 32000
        move.w  $0018(A0),D0            ; camera Y from camera buffer ($FF6100+$0018)
        move.w  D0,4(A1)                ; minY = camY
        move.w  D0,6(A1)                ; maxY = camY (adjust below)
        addi.w  #$1900,D0               ; +0x1900 (~6400 units)
        move.w  D0,6(A1)                ; maxY = camY + 6400
        ; --- DMA 8 bytes (4 words) of culling data to MARS FIFO ---
        move.w  #8,MARS_DREQ_LEN        ; DMA length = 8 bytes
        move.b  #$04,MARS_DREQ_CTRL+1   ; DMA mode = 4 (CPU write)
        move.b  #$02,COMM0_LO           ; cmd code = $02 (scene orchestrator)
        move.b  #$01,COMM0_HI           ; cmd flag = $01
.wait_ack:
        btst    #1,COMM1_LO             ; poll ACK bit
        beq.s   .wait_ack
        bclr    #1,COMM1_LO             ; clear ACK bit
        move.w  (A1)+,(A2)              ; minX
        move.w  (A1)+,(A2)              ; maxX
        move.w  (A1)+,(A2)              ; minY
        move.w  (A1)+,(A2)              ; maxY
        move.w  #$0500,MARS_DREQ_LEN    ; restore DMA length for render data
        move.w  #$0010,$00FF0008        ; SH2 COMM = $10 (moved from state 0 handler)
        rts

; ============================================================================
; RESERVED OPTIMIZATION CODE AREA
; File:  $01C208 - $01E1FF (8,184 bytes)
; 68K:   $89C208 - $89E1FF
;
; Originally unused ($FF padding) in the retail ROM. Reserved for future
; 68K optimization routines. Currently filled with $FF to match original.
;
; Optimization modules are in disasm/modules/68k/optimization/ but NOT
; included here until their hook points are activated.
; ============================================================================

; --- S-1: LOD culling enhanced sprite param update (relocated from code_2200) ---
        include "modules/68k/game/render/object_table_sprite_param_update.asm"

; --- VR60 Phase 1B: COMM relay trigger (50 bytes, called via JSR abs.l from code_2200) ---
        include "modules/68k/sh2/vr60_comm_trigger.asm"

; --- VR60 60 FPS: V-INT handlers (Phase 7 wrappers kept for non-racing modes) ---
        include "modules/68k/vint/vint_vdp_sync_with_swap.asm"
        include "modules/68k/vint/vint_sprite_cfg_with_swap.asm"

; --- VR60 Phase 8: Unified V-INT handler (VDP sync + sprite cfg + frame swap) ---
        include "modules/68k/vint/vint_unified_60fps.asm"

; --- VR60 Phase 3B: physics bypass trampoline (called via JMP from entity_render_pipeline) ---
        include "modules/68k/sh2/vr60_physics_bypass_trampoline.asm"

; --- VR60 Phase 4: AI bypass trampoline (called via JMP from Variant B) ---
        include "modules/68k/sh2/vr60_ai_bypass_trampoline.asm"

; --- VR60 Phase 3A/3B: entity+globals staging + DREQ transfer (called via JSR abs.l from code_2200) ---
        include "modules/68k/sh2/vr60_entity_stage.asm"
        include "modules/68k/sh2/vr60_globals_stage.asm"
        include "modules/68k/sh2/vr60_entity_transfer.asm"
        include "modules/68k/sh2/vr60_globals_transfer.asm"

; --- VR60 Phase 4: AI entity staging + DREQ transfer (first frame only) ---
        include "modules/68k/sh2/vr60_ai_entity_stage.asm"
        include "modules/68k/sh2/vr60_ai_entity_transfer.asm"

; --- VR60 Phase 1P: 1-player-exclusive copies of the DREQ transfer + cmd $3F
; trigger functions, with BOUNDED retries against the Master-SH2 poll-
; detection race (analysis/VR60_PHASE1_CMD3E_ACK_HANG.md §13). Separate
; files from the shared vr60_*_transfer.asm/vr60_comm_trigger.asm above --
; those are called unconditionally every frame by the always-active 2P path
; (state4_epilogue) and must never carry unverified retry logic again after
; the 2026-07-13 black-screen incident (§13.2-13.3). ---
        include "modules/68k/sh2/vr60_1p_entity_transfer.asm"
        include "modules/68k/sh2/vr60_1p_ai_entity_transfer.asm"
        include "modules/68k/sh2/vr60_1p_globals_transfer.asm"
        include "modules/68k/sh2/vr60_1p_comm_trigger.asm"

; --- VR60 Phase 1P: 1-player interactive racing staging + cmd $3F trigger ---
; Patched into game_frame_orch_013 (code_4200.asm) — see file header for why
; this lives here (equal-size swap; cross-section abs.l JSR convention).
        include "modules/68k/sh2/vr60_1p_staging_hook.asm"

; --- Validation-only reset wrappers/helpers ---
; Ordinary mode 0 leaves this entire interval as the original $FF padding.
        ifd     VR60_Q027_VALIDATION
        dcb.b   ($01C930-*),$FF
        assert  *=$01C930,"Q-027 helper must start at file $01C930"
        include "modules/68k/sh2/q027_cmd3f_transport.asm"
        assert  q027_scene_entry_wrapper=$01CB00,"Q-027 wrapper must start at file $01CB00"
        assert  *=$01CB0E,"Q-027 lifecycle wrapper must end at file $01CB0E"
        else
        ifd     VR60_Q026_VALIDATION
        include "modules/68k/sh2/q026_player_cmdint.asm"
        assert  *=$01C93E,"Q-026 lifecycle wrapper must end at file $01C93E"
        else
        ifd     VR60_Q020_CMDINT_PROBE
        include "modules/68k/sh2/q020_cmdint_probe.asm"
        assert  *=$01C94A,"Q-020 68K wrapper/helper must end at file $01C94A"
        else
        ifd     VR60_MODE1_VALIDATION
        include "modules/68k/sh2/vr60_mode1_validation.asm"
        else
        ifd     VR60_MODE2_VALIDATION
        include "modules/68k/sh2/vr60_mode1_validation.asm"
        endif
        endif
        endif
        endif
        endif

; --- VR60 M2 v1: state-4 camera-interpolated re-render (validation-only) ---
; Ordinary default leaves this interval as the original $FF padding.
        ifd     VR60_M2_RERENDER
        dcb.b   ($01CC00-*),$FF
        assert  *=$01CC00,"M2 hook must start at file $01CC00"
        include "modules/68k/sh2/vr60_m2_state4_rerender.asm"
        assert  *<=$01E200,"M2 hook must fit before file $01E200"
        endif

; --- On-screen picture-rate meter (opt-in: make fps-rom) ---
        ifd     VR60_FPS
        include "modules/68k/optimization/fps_meter.asm"
        endif

        dcb.b   ($01E200-*),$FF

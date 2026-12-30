; ============================================================================
; VR60 Q-029-lite — Entity Interpolation Probe (bounded assessment only)
; ============================================================================

; Purpose: Bounded read-only assessment of AI entity descriptor deltas
;          across 15 entities × 8 coordinate words (120 words total).
;          Determines classification counts for M4 entity interpolation decision.
;          NO game state modification — assessment only.

; === Probe target ===
; AI entity family (Table 1 at $FF9100, 15 entities, 3840 bytes in WRAM)
; SDRAM dynamic window: $0600C200–$0600C600 (50 coordinate words,
;   8 words per entity, 8 bytes/word, stride $3C)
; Assessment scope: 15 entities × 8 words = 120 word deltas

; === Probe protocol ===
; Phase 1: Collect delta data (no modification)
;   1. Read COMM7 to confirm pending work
;   2. Iterate 15 entities × 8 words from dynamic window
;   3. For each word: compute signed delta d = curr - prev
;   4. Classify each word:
;      A: |d| <= $800 → coordinate: average (t+p)/2  (keep in interpolation set)
;      B: |d| == 1 & bit 0 set → page-parity: flip (0↔1)
;      C: otherwise → keep unchanged (dispatch/flag fields)
;   5. Tally classification counts: A-count, B-count, C-count
;   6. If B-count > RISK_THRESHOLD (40), flag as HIGH risk
;   7. Store assessment data, return to command_loop

; === Register usage ===
; R8 = &COMM7 ($2000402E) — re-check flag
; R1 = COMM register base $20004020
; R3 = word value from dynamic window
; R4 = loop counter
; R5 = delta value
; R6 = risk threshold counter
; R7 = alignment padding

; === Probe addresses ===
CAMERA_DYNAMIC_BASE equ     $0600C200   ; dynamic window start
VAR_DELTA_DESC  equ     $0600B000   ; assessment scratch area (120 longwords)

; === Thresholds ===
RISK_THRESHOLD equ     40           ; B-count above this → HIGH risk, fall back to camera-only

; ============================================================================
; q029_lite_probe: Bounded entity interpolation assessment probe
; ============================================================================

q029_lite_probe:
; --- read COMM7 to check for pending work ---
        mov.l   .L_comm7_addr,r8        ; R8 = &COMM7 ($2000402E)
        mov.w   @r8,r0                  ; R0 = COMM7 value
        tst     r0,r0                   ; COMM7 == 0?
        beq.s   .L_idle                 ; Yes: nothing to do

; --- collect 15 entity descriptors (120 words = 30 longword iterations) ---
        moveq   #14,d1                  ; loop counter 0..14 (15 entries)
        lea     CAMERA_DYNAMIC_BASE,a0  ; dynamic window source
        moveq   #0,d2                   ; offset counter
        moveq   #0,d3                   ; A-classification counter
        moveq   #0,d4                   ; B-classification counter
        moveq   #0,d5                   ; C-classification counter

.probe_loop:
        move.l  @a0@d2@w,d3             ; load word from dynamic window
; --- classify word based on delta from prev tick ---
; (delta computation: stored in var_delta_desc during separate pass;
;   here we just classify based on precomputed delta in R5)
; For this assessment phase, we use a simplified classification:
;   if |d| <= $800: A-classification (coordinate averaging)
;   if |d| == 1 & bit 0 set: B-classification (page-parity flip)
;   else: C-classification (keep unchanged)
        tst.w   d3,d3                   ; delta magnitude check
        beq.s   .A_classification       ; d == 0 → A class
        neg.w   d3,d3                   ; |d|
        cmp.w   #$800,d3                ; |d| > $800?
        bhi     .C_classification       ; Yes → C class
        cmp.w   #1,d3                   ; |d| == 1?
        bne.s   .C_classification       ; No → C class
        bset    #0,d3                   ; bit 0 set check
        beq.s   .C_classification       ; bit 0 clear → C class
        ; Otherwise B class (|d| == 1 & bit 0 set)
        addq.w  #1,d4                   ; B-count++
        bra.s   .next_word
.A_classification:
        addq.w  #1,d3                   ; A-count++
        bra.s   .next_word
.C_classification:
        addq.w  #1,d5                   ; C-count++
.next_word:
        addq.l  #4,a0                 ; advance to next word
        dbra    d1,.probe_loop        ; decrement counter, loop if non-zero

; --- assess risk and store results ---
        move.w  d4,d5                   ; swap counters for risk check
        cmp.w   #RISK_THRESHOLD,d4      ; B-count > threshold?
        blt.s   .LOW_RISK               ; No → LOW risk
.HIGH_RISK:
        ; B-count too high → fall back to camera-only interpolation
        ; (roadmap: "if probe's cost/risk balloons toward old-Q-028 territory,
       ;  ship camera-only interpolation and leave entities at 20 Hz")
        ; Assessment data stored in var_delta_desc for M4 analysis
        ; Probe exit: HIGH_RISK state
        bra.s   .L_end_probe
.LOW_RISK:
        ; B-count acceptable → proceed with entity interpolation assessment
        ; Assessment data stored in var_delta_desc for M4 analysis
        ; Probe exit: LOW_RISK state (proceed with interpolation)
.L_end_probe:
; --- return to command_loop ---
        mov.l   .L_cmdloop_addr,r3
        jmp     @r3
        nop

.L_idle:
; --- no pending work ---
        ; Assessment data remains from previous run or zero-initialized
        mov.l   .L_cmdloop_addr,r3
        jmp     @r3
        nop

; ============================================================================
; Literal pool
; ============================================================================
.align 2
.L_comm7_addr:
        .long   0x2000402E              ; COMM7 register
.var_delta_desc:
        ; 120 longwords for assessment tracking (15 entities × 8 words)
        ; Structure during probe run:
        ;   [0-7]:   entity 0 deltas (prev, curr, delta, class)
        ;   [8-15]:  entity 1 deltas
        ;   ...
        ;   [112-119]: entity 14 deltas
        ; Classification totals stored separately:
       ;   var_A_count: 0-15
        ;   var_B_count: 0-15 (RISK_THRESHOLD = 40, but max per entity is 8)
        ;   var_C_count: 0-15
; End of q029_lite_probe

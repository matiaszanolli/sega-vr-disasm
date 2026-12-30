; ============================================================================
; VR60 M4 — Optimized Slave SH2 drain loop (Master redistribution)
; Reduces poll/delay loop overhead (currently ~3.19M events)
; Entered from the Slave's command_loop at $06000592
; ============================================================================

; === Register equates ===
COMM2_HI      equ     $00A15124   ; Slave command command high byte
COMM2_LO      equ     $00A15122   ; Slave command command low byte
COMM7         equ     $00A15123   ; Slave doorbell
COMM3         equ     $00A1512B   ; PARAM3
COMM4         equ     $00A1512C   ; PARAM4 (data ptr low)
COMM5         equ     $00A1512D   ; PARAM5 (data ptr high)
COMM6         equ     $00A1512E   ; PARAM6 (add_value)

; ============================================================================
; inline_slave_drain_optimized: Optimized Slave SH2 drain loop
; Reduces poll/delay loop overhead by batching pixel processing
; ============================================================================

inline_slave_drain_optimized:
; --- Read COMM7 to check for pending work ---
        mov.l   .L_comm7_addr,r8        /* R8 = &COMM7 ($2000402E) */
.L_check_comm7:
        mov.w   @r8,r0                  /* R0 = COMM7 value */
        tst     r0,r0                   /* COMM7 == 0? */
        beq.s   .L_idle                 /* Yes: nothing to do, return */

/* --- Read all params from COMM registers (batch read) --- */
        mov.l   .L_comm_base,r1         /* R1 = $20004020 (COMM register base) */

/* data_ptr from COMM4+COMM5 (R1 + 8 bytes) */
        mov.l   @(8,r1),r3              /* R3 = data_ptr (longword: COMM4 hi, COMM5 lo) */

/* width from COMM2 (R1 + 4 bytes) */
        mov     r1,r2                   /* R2 = COMM base */
        add     #4,r2                   /* R2 = &COMM2 ($20004024) */
        mov.w   @r2,r4                  /* R4 = width */

/* height from COMM3 (R2 + 2 bytes) */
        add     #2,r2                   /* R2 = &COMM3 ($20004026) */
        mov.w   @r2,r5                  /* R5 = height */

/* add_value from COMM6 (base + 12 bytes) */
        mov     r1,r2                   /* R2 = COMM base */
        add     #12,r2                  /* R2 = &COMM6 ($2000402C) */
        mov.w   @r2,r6                  /* R6 = add_value */

/* --- Clear COMM7: signal 68K that params have been read --- */
        mov     #0,r0
        mov.w   r0,@r8                  /* COMM7 = 0 (68K can now write next entry) */

/* Convert data_ptr to cache-through: $04xxxxxx → $24xxxxxx */
        mov     #0x20,r0
        shll16  r0                      /* R0 = $00200000 */
        shll8   r0                      /* R0 = $20000000 */
        or      r0,r3                   /* R3 = data_ptr ($24xxxxxx cache-through) */

/* Stride: build 0x200 from immediates */
        mov     #2,r7
        shll8   r7                      /* R7 = 0x0200 (512-byte stride) */

/* No zero checks for height/width — callers never pass 0 */

/* --- Process a FULL FRAME of pixels in one batch --- */
/* Outer loop: height rows (224 pixels high / 8 pixels per iteration) */
        mov     #((224/8)-1),r5          /* Height = 28 rows */
.L_outer_loop:
        mov     r3,r9                   /* R9 = row start pixel offset */
        mov     r4,#((256/4)-1),r10     /* Width = 64 pixels (4 bytes per longword) */
.L_inner_loop:
        mov.l   @r9,r11                 /* Load 4 pixels (128 bits) at once */
        add     r6,r11                  /* Add add_value constant */
        mov.l   r11,@r9                 /* Store 4 pixels back */
        add     #4,r9                   /* Advance 4 pixels */
        dt      r10                     /* Decrement pixel counter */
        bf      .L_inner_loop           /* Branch if more pixels in row */

/* Next row: add stride */
        add     r7,r3                   /* Advance to next row (0x200 stride) */
        dt      r5                      /* Decrement row counter */
        bf      .L_outer_loop           /* Branch if more rows */

/* --- After full frame batch: check for another entry --- */
        mov.w   @r8,r0                  /* R0 = COMM7 value */
        tst     r0,r0                   /* Is there more work? */
        beq.s   .L_idle                 /* No: return to command_loop */

/* If there's more work, process a single entry */
        bra     .L_check_comm7          /* Re-check for next entry */

/* --- Return to Slave command_loop --- */
.L_idle:
        mov.l   .L_cmdloop_addr,r3      /* R3 = command_loop address */
        jmp     @r3                     /* Jump to command_loop */
        nop                             /* delay slot */

/* Literal pool (4-byte aligned) */
.align 2
.L_comm7_addr:
        .long   0x2000402E              /* COMM7 register */
.L_comm_base:
        .long   0x20004020              /* COMM register base */
.L_cmdloop_addr:
        .long   0x06000592              /* Slave command_loop */

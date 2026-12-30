; ============================================================================
; VR60 M4 — Optimized Huffman/LZ Decompression Inner Loop in On-Chip SRAM
; Relocated from disasm/modules/68k/game/data/huffman_lz_decompression_inner_loop.asm
; ============================================================================

; === Huffman Decompression Constants (SH2 on-chip SRAM addresses) ===
HUFFMAN_SRAM_BASE     equ     $C0000000   ; SH2 on-chip SRAM base
HUFFMAN_SRAM_CT       equ     $20000000   ; Cache-through mirror
HUFF_TABLE_ADDR       equ     $C0001000   ; Huffman lookup table in SRAM
HUFF_SHIFT_REG        equ     $C0001004   ; Shift register for bit parsing
HUFF_CODE_COUNTER     equ     $C0001008   ; Code bit counter
HUFF_OUTPUT_REG       equ     $C000100C   ; Output data register

; === Original Huffman inner loop parameters ===
; A1 = Huffman lookup table base
; A0 = output data pointer
; D0 = accumulated code
; D1 = code bit position
; D4 = accumulator for decoded longwords
; D5 = nibble/length register
; D5 = A5 = global base pointer

; ============================================================================
; vr60_huffman_lz_sram: Huffman/LZ decompression in on-chip SRAM
; ============================================================================

vr60_huffman_lz_sram:
; --- Initialize Huffman decompression state ---
        moveq   #0,d0                   ; Clear accumulator
        moveq   #0,d1                   ; Clear code bit counter
        lea     HUFF_TABLE_ADDR,a1      ; A1 = Huffman lookup table in SRAM
        moveq   #0,d4                   ; Clear decoded longword accumulator
        lea     HUFF_OUTPUT_REG,a0      ; A0 = output data pointer

; --- Main Huffman decoding loop ---
.main_loop:
; --- Read next code bit ---
        move.b  HUFF_TABLE_ADDR,d2      ; Read first lookup table entry
        lsr.w   #1,d2                   ; Shift right by 1 for bit position
        addx    d1,d2                   ; Add bit position with carry
        move.b  HUFF_TABLE_ADDR+2,d3    ; Read second lookup table entry
        lsr.w   #1,d3                   ; Shift right by 1
        addx    d1,d3                   ; Add with carry from previous

; --- Decode next code ---
        moveq   #8,d5                   ; 8 bits per iteration
.decode_bits:
        lsr.w   #1,d1                   ; Shift code bit counter
        move.b  HUFF_TABLE_ADDR,d0      ; Read next table entry
        addx    d0,d1                   ; Add code with carry
        tst     #1,d1                   ; Check if bit was consumed
        beq.s   .no_bit_consume
        lsr.w   #1,d0                   ; Shift accumulator

.no_bit_consume:
        dbf     d1,.decode_bits         ; Continue until 8 bits processed

; --- Decode completed - write output longword ---
        move.l  d4,(a0)+                ; Write decoded longword to output
        move.w  d5,d1                   ; Restore nibble/length register
        bra.s   .main_loop              ; Continue decoding

; ============================================================================
; End of huffman_lz_decompression_sram
; ============================================================================

/*
 * look_1p - reduced drawing for 1P racing (opt-in: make look-rom)
 * ROM: 0x306000 (SH2 0x02306000)
 *
 * The 68000 (modules/68k/optimization/look_1p.asm) puts LOOK_MAGIC in a spare
 * long of the per-picture payload when the picture is a running 1P race. The
 * cmd $02 code in SDRAM reaches the entries below through its own literal
 * pool; without the magic every entry behaves like the routine it replaces.
 *
 * Reduced picture: 96 rows, stored in rows $60-$BF of the hidden buffer, and
 * shown twice each by the line table (screen lines 16-207). Stock pictures use
 * rows $30-$EF. Entry offsets are fixed: code_20200.asm and code_22200.asm
 * hold them.
 */
    .equ LOOK_FLAG,  0x2600C7F0     /* payload +$7F0, cache-through */
    .equ LOOK_MAGIC, 0x4C4F4F4B     /* "LOOK" */

    .text
    .p2align 2

/* +$000: replaces 0x060044F6 (clear R3 rows from R1), three calls:
 *   Master 100 rows at $30, Slave 64 at $94, Slave 28 at $D4.
 * The Master call comes before the payload has arrived, so it looks at the
 * hidden buffer's line table instead. If the picture then turns out to be a
 * stock one, look_line_table clears the rows left out here. */
look_clear:
    mov     r3,r0
    cmp/eq  #100,r0
    bt      .clear_master
    mov.l   .c_flag,r4
    mov.l   @r4,r4
    mov.l   .c_magic,r5
    cmp/eq  r4,r5
    bf      .clear_go
    cmp/eq  #64,r0
    bf      .clear_none
    bra     .clear_go
    mov     #44,r3
.clear_none:
    rts
    nop
.clear_master:
    mov.l   .c_line16,r4
    mov.w   @r4,r4
    mov.w   .c_row60,r5
    cmp/eq  r4,r5
    bf      .clear_go
    mov     r5,r1
    mov     #52,r3
.clear_go:
    mov.l   .c_clear,r0
    jmp     @r0
    nop
.c_row60:
    .short  0x6000
    .p2align 2
.c_flag:    .long LOOK_FLAG
.c_magic:   .long LOOK_MAGIC
.c_line16:  .long 0x24000020
.c_clear:   .long 0x060044F6

/* +$080: replaces 0x06004274 (open/close the picture through the line table).
 * Runs it, then turns the hidden buffer's table into the wanted form. Closed
 * lines ($1F00, a blank row) stay closed. */
    .org    0x080
look_line_table:
    sts.l   pr,@-r15
    mov.l   .t_stock,r0
    jsr     @r0
    nop
    mov.l   .t_line16,r5            /* r5 = entry of screen line 16 */
    mov.w   .t_closed,r4
    mov.l   .t_flag,r1
    mov.l   @r1,r1
    mov.l   .t_magic,r0
    cmp/eq  r0,r1
    bf      .to_stock

    mov     r5,r1
    add     #14,r1
    mov.w   @r1,r0                  /* line 23: last of its strip to open */
    mov.w   .t_half23,r2
    cmp/eq  r2,r0
    bf      .to_half
    mov.l   .t_blinds,r1
    mov.b   @r1,r0
    tst     r0,r0
    bt      .table_done             /* converted already, not touched since */
.to_half:
    mov.w   .t_row60,r1
    mov.w   .t_step,r2
    mov     #96,r7
.half_pair:
    mov.w   @r5,r0
    cmp/eq  r4,r0
    bt      1f
    mov.w   r1,@r5
1:  add     #2,r5
    mov.w   @r5,r0
    cmp/eq  r4,r0
    bt      2f
    mov.w   r1,@r5
2:  add     #2,r5
    dt      r7
    bf.s    .half_pair
    add     r2,r1
.table_done:
    lds.l   @r15+,pr
    rts
    nop

.to_stock:
    mov.w   @r5,r0
    mov.w   .t_row60,r2
    cmp/eq  r2,r0                   /* line 16: first of its strip to open */
    bt      .restore
    mov     r5,r1
    add     #14,r1
    mov.w   @r1,r0
    mov.w   .t_half23,r2
    cmp/eq  r2,r0
    bf      .table_done
.restore:
    mov.w   .t_row30,r1
    mov.w   .t_step,r2
    mov.w   .t_lines,r7
3:  mov.w   @r5,r0
    cmp/eq  r4,r0
    bt      4f
    mov.w   r1,@r5
4:  add     #2,r5
    dt      r7
    bf.s    3b
    add     r2,r1
    mov.w   .t_row30,r1             /* rows look_clear left out: $30-$5F */
    mov.w   .t_width,r2
    mov     #48,r3
    mov.l   .t_clear,r0
    jmp     @r0
    lds.l   @r15+,pr
.t_closed:  .short 0x1F00
.t_half23:  .short 0x6300
.t_row60:   .short 0x6000
.t_row30:   .short 0x3000
.t_step:    .short 0x0100
.t_lines:   .short 192
.t_width:   .short 0x009F
    .p2align 2
.t_stock:   .long 0x06004274
.t_line16:  .long 0x24000020
.t_flag:    .long LOOK_FLAG
.t_magic:   .long LOOK_MAGIC
.t_blinds:  .long 0x0600C0D5
.t_clear:   .long 0x060044F6

/* +$140 / +$148: replace 0x060022BC (Master) and 0x060022B0 (Slave), which set
 * up each CPU's on-chip 3D constants. Then shorten the draw distance. */
    .org    0x140
look_3d_setup_master:
    mov.l   .s_master,r0
    bra     .setup_3d
    sts.l   pr,@-r15
    .org    0x148
look_3d_setup_slave:
    mov.l   .s_slave,r0
    sts.l   pr,@-r15
.setup_3d:
    jsr     @r0
    nop
    mov.l   .s_flag,r1
    mov.l   @r1,r1
    mov.l   .s_magic,r0
    cmp/eq  r0,r1
    bf      5f
    mov.l   .s_far,r0
    mov.l   .s_far_at,r1
    mov.l   r0,@r1
5:  lds.l   @r15+,pr
    rts
    nop
    .p2align 2
.s_master:  .long 0x060022BC
.s_slave:   .long 0x060022B0
.s_flag:    .long LOOK_FLAG
.s_magic:   .long LOOK_MAGIC
.s_far:     .long 0x00640000        /* 100.0; stock 255.0 */
.s_far_at:  .long 0xC0000710

/* +$180: replaces 0x060032D4, which sets up the Master's on-chip polygon
 * filling constants. Then set centre, first and last line for 96 rows. */
    .org    0x180
look_raster_setup:
    sts.l   pr,@-r15
    mov.l   .r_stock,r0
    jsr     @r0
    nop
    mov.l   .r_flag,r1
    mov.l   @r1,r1
    mov.l   .r_magic,r0
    cmp/eq  r0,r1
    bf      6f
    mov.l   .r_centre_at,r1
    mov     #56,r0
    mov.l   r0,@r1                  /* centre row; stock 112 */
    mov     #64,r0
    mov.l   r0,@(4,r1)              /* first row; stock 16 */
    mov     #159-256,r0
    extu.b  r0,r0
    mov.l   r0,@(8,r1)              /* last row; stock 207 */
6:  lds.l   @r15+,pr
    rts
    nop
    .p2align 2
.r_stock:     .long 0x060032D4
.r_flag:      .long LOOK_FLAG
.r_magic:     .long LOOK_MAGIC
.r_centre_at: .long 0xC0000710

/* +$1C0: replaces 0x06002F94 as called for the rev-counter needle and the
 * course map. +$1D0: 0x06003220, the cars on the map. +$1E0: 0x06003CB4, the
 * 2D objects (HUD and messages). Reduced pictures draw none of them. */
    .org    0x1C0
look_needle_map:
    mov.l   .o_needle_map,r2
    bra     .draw_unless_look
    nop
    .org    0x1D0
look_map_cars:
    mov.l   .o_map_cars,r2
    bra     .draw_unless_look
    nop
    .org    0x1E0
look_hud:
    mov.l   .o_hud,r2
.draw_unless_look:
    mov.l   .o_flag,r1
    mov.l   @r1,r1
    mov.l   .o_magic,r0
    cmp/eq  r0,r1
    bt      7f
    jmp     @r2
    nop
7:  rts
    nop
    .p2align 2
.o_needle_map: .long 0x06002F94
.o_map_cars:   .long 0x06003220
.o_hud:        .long 0x06003CB4
.o_flag:       .long LOOK_FLAG
.o_magic:      .long LOOK_MAGIC

/* +$220: replaces 0x060043F0 (command finished). Clears the magic first, so a
 * later command that sends no payload cannot find an old one. */
    .org    0x220
look_done:
    mov.l   .d_flag,r1
    mov.l   @r1,r2
    mov.l   .d_magic,r0
    cmp/eq  r0,r2
    bf      8f
    mov     #0,r0
    mov.l   r0,@r1
8:  mov.l   .d_stock,r0
    jmp     @r0
    nop
    .p2align 2
.d_flag:    .long LOOK_FLAG
.d_magic:   .long LOOK_MAGIC
.d_stock:   .long 0x060043F0

/* +$260: reduced version of 0x060035F6 (polygon corners to screen), reached
 * from on-chip RAM when the centre row is 56. Row = 56 + (112 - y) / 2.
 * In: R8 = corner words, R14 = 0xC0000700, R9 = output. */
    .org    0x260
look_corners:
    mov.l   @(12,r14),r1
    mov     #56,r2
    mov.w   @r8+,r0
    mov.w   r0,@(0,r14)
    mov     #4,r3
    tst     #1,r0
    bt      9f
    mov     #3,r3
9:  mov.w   @r8+,r0
    mov.w   @r8+,r4
    add     r1,r0
    mov.w   r0,@(0,r9)
    mov     #112,r0
    sub     r4,r0
    shar    r0
    add     r2,r0
    mov.w   r0,@(2,r9)
    dt      r3
    bf.s    9b
    add     #4,r9
    add     #-16,r9
    mov.w   @(0,r14),r0
    tst     #1,r0
    bt      10f
    add     #4,r9
    mov.l   @(8,r9),r0
    mov.l   r0,@(12,r9)
10: rts
    nop

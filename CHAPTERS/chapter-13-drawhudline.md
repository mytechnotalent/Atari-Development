# Chapter 13 - DrawHudLine

> **Before you start:** [Chapter 12 - The HUD Idea](chapter-12-hud-idea.md)
>
> **Goal:** replace the simplified HUD with the game's real pieces - the
> precomputed HUD arrays, `PrepareHud`, and `DrawHudLine` verbatim.

## What you'll build

The HUD is now built the way the finished game builds it: three arrays of
playfield patterns, one array of colors, a `PrepareHud` routine that fills
them, and the game's exact `DrawHudLine` to draw each scanline. The lives
bars show three lives on every HUD row.

The complete source is in
[`examples/ch13/SimpleInvaders.asm`](examples/ch13/SimpleInvaders.asm).

## New idea: build once, draw many times

Chapter 12's HUD read the lives table inside the kernel. The game does not. It
moves the work out of the timing-critical loop: `PrepareHud` runs once, fills
three RAM arrays with the playfield patterns, and the kernel only has to
*read* them. `[Stella §1.0]`

Why? The kernel's 76 cycles per line are precious. A table read from RAM -
zero-page indexed - is cheaper than computing a pattern mid-line, and the
precomputed arrays are the same technique the score digits will use. `[TIA
pp. 7-8]`

The three arrays hold the three playfield registers per HUD row:

| Array | Holds | Drawn as |
|-------|-------|----------|
| `HudPF0` | `PF0` for the row | The left edge of the score |
| `HudLPF1` | `PF1` for the left half | The score digits |
| `HudRPF1` | `PF1` for the right half | The lives bars |
| `HudColorRows` | `COLUPF` for the row | The HUD color |

`[Stella §5.0]`

## The code

```asm
; =============================================================
; FILE: SimpleInvaders.asm
;
; DESCRIPTION:
; SimpleInvaders for the Atari 2600.
;
; BRIEF:
; A simple Space Invaders style shooter game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 1, 2026
; UPDATE DATE: December 14, 2026
; =============================================================


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PROCESSOR AND INCLUDES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    processor 6502
    include "vcs.h"
    include "macro.h"


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VARIABLES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    seg.u Variables
    org $80
Lives                          .byte
HudPF0                         ds 8
HudLPF1                        ds 8
HudRPF1                        ds 8
HudColorRows                   ds 8
SpriteRow                      .byte
FrameParity                    .byte


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; CODE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    seg Code
    org $f000

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Start
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Reset entry point.
;
; @details Clears memory and sets the colors, the playfield,
;          the sprite row, the sprite copies, and the lives.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    lda #$84
    sta COLUBK
    lda #$C8
    sta COLUPF
    lda #$46
    sta COLUP0
    lda #$0E
    sta COLUP1
    lda #%11111111
    sta PF1
    lda #0
    sta PF0
    sta PF2
    lda #%00000011
    sta NUSIZ0
    lda #0
    sta SpriteRow
    sta FrameParity
    lda #3
    sta Lives
    jsr PrepareHud

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; NextFrame
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Main frame loop.
;
; @details Runs vertical sync, vertical blank, the visible
;          picture, and overscan in order.
;
; @param   None
; @retval  None
NextFrame
    lsr SWCHB
    bcc Start
; 1 + 3 lines of VSYNC
    VERTICAL_SYNC
; 37 lines of underscan
    lda #2
    sta VBLANK
    TIMER_SETUP 36
    lda #57
    ldy #0
    jsr SetObjectXPos
    sta WSYNC
    sta HMOVE
    lda FrameParity
    eor #1
    sta FrameParity
    sta VDELP0
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    lda #1
    sta CTRLPF
    ldx #0
.HudLoop
    lda HudColorRows,X
    sta COLUPF
    jsr DrawHudLine
    jsr DrawHudLine
    inx
    cpx #8
    bne .HudLoop
    ldx #0
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    lda #0
    sta CTRLPF
    lda #$C8
    sta COLUPF
    lda #%11111111
    sta PF1
    ldx #172
.VisibleLoop
    sta WSYNC
    txa
    and #1
    bne .OddLine
; update the player every two lines
    ldy SpriteRow
    lda PlayerShip,Y
    sta GRP0
    inc SpriteRow
    lda SpriteRow
    and #7
    sta SpriteRow
    jmp .DoneUpdate
.OddLine
; writing GRP1 copies the new player graphic into the old register
    lda #0
    sta GRP1
.DoneUpdate
    dex
    bne .VisibleLoop
; 29 lines of overscan
    lda #2
    sta VBLANK
    TIMER_SETUP 28
    TIMER_WAIT
; total = 262 lines, go to next frame
    jmp NextFrame

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PrepareHud
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Build the HUD rows.
;
; @details Converts the remaining lives into playfield bit
;          patterns and colors.
;
; @param   None
; @retval  None
PrepareHud
    lda #0
    ldx #7
.PrepareHud_ClearHud
    sta HudPF0,X
    sta HudLPF1,X
    sta HudRPF1,X
    sta HudColorRows,X
    dex
    bpl .PrepareHud_ClearHud
    ldx #0
.PrepareHud_HudRow
    lda Lives
    asl
    tay
    lda LivesBars,Y
    sta HudRPF1+2,X
    lda #$0E
    sta HudColorRows+2,X
    inx
    cpx #5
    bne .PrepareHud_HudRow
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; SetObjectXPos
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Position a TIA object.
;
; @details Splits the requested X position into coarse resets
;          and a fine horizontal motion value.
;
; @param   None
; @retval  None
SetObjectXPos
    sta WSYNC
    sec
.SetObjectXPos_Div15
    sbc #15
    bcs .SetObjectXPos_Div15
    nop
    nop
    nop
    nop
    nop
    nop
    sta RESP0,Y
    eor #7
    asl
    asl
    asl
    asl
    sta HMP0,Y
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DrawHudLine
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Draw one HUD scanline.
;
; @details Writes the left score and right lives patterns with
;          the correct colors.
;
; @param   None
; @retval  None
DrawHudLine
    lda #0
    sta WSYNC
    sta PF2
    lda HudPF0,X
    sta PF0
    lda HudLPF1,X
    sta PF1
    ldy #2
.DrawHudLine_Delay
    dey
    bne .DrawHudLine_Delay
    nop
    nop
    lda #0
    sta PF0
    lda HudRPF1,X
    sta PF1
    rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DATA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

PlayerShip
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00111100
    .byte %00100100
    .byte %00100100
    .byte %00011000

LivesBars
    .byte %00000000, $0E
    .byte %10000000, $0E
    .byte %10100000, $0E
    .byte %10101000, $0E


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

### `Lives                          .byte`

The lives counter, one byte. The game decrements it when the player is hit.
`[Stella §3.0]`

### `HudPF0                         ds 8`

Reserve eight bytes for the `PF0` pattern of each HUD row. `ds 8` means
"define space": eight bytes of RAM, no initial value. `[6502 Card p. 1]`

### `HudLPF1` / `HudRPF1` / `HudColorRows`

The same for the left `PF1`, the right `PF1`, and the per-row color. Four
arrays, thirty-two bytes of RAM in total.

### `lda #3` / `sta Lives`

Give the player three lives, the game's `START_LIVES` value.

### `jsr PrepareHud`

Build the HUD arrays once, before the first frame.

### `lda #0` / `ldx #7`

Prepare the clear loop: zero in `A`, and `X` counting down from 7 - the last
index of the eight-byte arrays.

### `.PrepareHud_ClearHud` / four `sta` / `dex` / `bpl`

Zero all four arrays, one byte each per pass. `bpl` branches while the result
is positive, so the loop covers indexes 7 down to 0. `[6502 Card p. 1]`

This is the game's clear loop verbatim; the next chapters will fill in the
score digits above index 2.

### `ldx #0`

Start the fill loop at the first HUD row.

### `.PrepareHud_HudRow`

Fill one row.

### `lda Lives` / `asl` / `tay`

Load the lives count, double it, and move it to `Y`. The doubling is the index
into `LivesBars`, whose entries are pattern-and-color pairs. `[6502 Card
p. 1]`

### `lda LivesBars,Y`

Load the lives pattern: zero through three blocks, in `COLUP1`'s half of the
screen.

### `sta HudRPF1+2,X`

Store it into the row's right-side pattern. The `+2` offset skips the two
blank rows above the HUD content, matching the game's layout. `[Stella §5.0]`

### `lda #$0E` / `sta HudColorRows+2,X`

Give the row its color - white. The game computes this from the score digit
color; the constant stands in until the digits arrive.

### `inx` / `cpx #5` / `bne .PrepareHud_HudRow`

Fill five content rows, then return.

### `lda #1` / `sta CTRLPF`

Switch the playfield into reflect mode for the HUD, the game's choice: the
left pattern mirrors to the right until `DrawHudLine` overwrites it with the
lives. `[Stella §5.0]`

### `.HudLoop` / `lda HudColorRows,X` / `sta COLUPF`

Set the row color before drawing. Each row can have its own color, which the
game uses to blend the HUD into the playfield's palette.

### `jsr DrawHudLine` twice / `inx` / `cpx #8` / `bne .HudLoop`

Draw eight rows, two lines each.

### `ldx #0` / four `jsr DrawHudLine`

Four more lines to reach the game's twenty-line HUD area.

### `lda #0` / `sta CTRLPF` / `lda #$C8` / `sta COLUPF` / `lda #%11111111` / `sta PF1`

Leave HUD mode: duplicate mode, the playfield color back to green, and the
stripe pattern restored for the play area.

### `ldx #172`

The play area gets the remaining lines: 192 minus the 20 HUD lines.

### `lda HudPF0,X` / `sta PF0`

In `DrawHudLine`: write the row's left-edge pattern. Zero for now - the
hundreds digit arrives with the score.

### `lda HudLPF1,X` / `sta PF1`

Write the left-half pattern - the tens and ones digits, also zero for now.

### `lda HudRPF1,X` / `sta PF1`

After the delay, write the right-half pattern - the lives bars.

## Why the HUD color comes from `COLUPF`

The HUD now runs in reflect mode, not score mode, so the playfield takes its
color from `COLUPF`, which the HUD loop loads from `HudColorRows` before every
row. Each row can be colored independently - the mechanism the game uses to
shade the score. `[Stella §5.0, §9.0]`

## Reused lines

These lines are unchanged from Chapter 12:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color |
| `lda #$46` / `sta COLUP0` | Sets the player color |
| `lda #$0E` / `sta COLUP1` | Sets the second player color |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lda #%00000011` / `sta NUSIZ0` | Three close copies |
| `lda #0` / `sta SpriteRow` / `sta FrameParity` | Zeroes the sprite row and frame flag |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `lda #57` / `ldy #0` / `jsr SetObjectXPos` | Positions player 0 |
| `sta WSYNC` / `sta HMOVE` | Applies the fine motion |
| `lda FrameParity` / `eor #1` / `sta FrameParity` / `sta VDELP0` | Toggles the vertical delay |
| `.VisibleLoop` / `sta WSYNC` / `txa` / `and #1` / `bne .OddLine` | The two-line kernel split |
| `ldy SpriteRow` / `lda PlayerShip,Y` / `sta GRP0` / `inc SpriteRow` / `lda SpriteRow` / `and #7` / `sta SpriteRow` / `jmp .DoneUpdate` | Walks the ship rows |
| `lda #0` / `sta GRP1` | Copies new P0 into old P0 |
| `dex` / `bne .VisibleLoop` | Closes the visible loop |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The kernel's new HUD loop costs, per row: `[6502 Card p. 1]`

| Instruction | Cycles |
|-------------|-------:|
| `lda HudColorRows,X` | 4 |
| `sta COLUPF` | 3 |
| `jsr DrawHudLine` x 2 | 12 |
| `inx` | 2 |
| `cpx #8` | 2 |
| `bne .HudLoop` | 3 |

Plus `DrawHudLine`'s own 47 cycles per call. The HUD is drawn during its own
lines, each still inside the 76-cycle budget, and the frame remains 262 lines.

## Build and run

From `examples/ch13/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the HUD with three white lives bars on every row, then the
green stripe and the ships below.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The HUD shows three lives bars on every row, in white.
3. The stripe is now green, below the HUD.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Precomputed HUD arrays | Built the patterns outside the kernel |
| `PrepareHud` | The game's HUD builder, minus the digits |
| `DrawHudLine` | The game's HUD scanline routine verbatim |
| `ds 8` | Reserving RAM for an array |
| Reflect-mode HUD | `CTRLPF = 1` with per-row `COLUPF` |

## Exercises

1. Change `Lives` to 1 and rebuild. How many bars show?
2. Change `HudColorRows` to `$46`. What color is the HUD now?
3. Move the four extra `jsr DrawHudLine` calls before the loop. What changes?
4. Explain why `PrepareHud` runs once but the HUD updates every frame.
5. Predict what the score digits will need: which arrays, and which data
   table?

## Next

[Chapter 14 - The Digits Table](chapter-14-digits-table.md)

# Chapter 10 - VDELP0

> **Before you start:** [Chapter 9 - The Two-Line Habit](chapter-09-two-line-habit.md)
>
> **Goal:** recover single-line vertical motion with the vertical delay
> register, using the game's real ship graphic drawn row by row.

## What you'll build

The player ship - the actual eight-row `PlayerShip` art from the finished game
- drawn down the screen at two-line resolution, and shifted one line every
other frame by `VDELP0`.

The complete source is in
[`examples/ch10/SimpleInvaders.asm`](examples/ch10/SimpleInvaders.asm).

## New idea: each player register is really two

Chapter 9's two-line habit has a cost: every update lasts two lines, so
objects move in two-line jumps. The TIA was designed with a fix, called
**vertical delay**. `[TIA pp. 7-8]`

The TIA manual reveals that each player graphics register is actually a pair:

> Each of the player graphics registers actually consists of two 8 bit
> parallel registers. The first (GRP0, GRP1) is loaded (written) from the
> microprocessor 8 bit data bus. The second is automatically loaded from the
> output of the first. `[TIA pp. 7-8]`

The TIA Hardware Notes give the exact copy rule:

> Writes to GRP0 always modify the "new" P0 value, and the contents of the
> "new" P0 are copied into "old" P0 whenever GRP1 is written. (Likewise,
> writes to GRP1 always modify the "new" P1 value, and the contents of the
> "new" P1 are copied into "old" P1 whenever GRP0 is written.) `[TIA Notes,
> "Player 0 and Player 1 Graphics Scan Counters"]`

And the selection is a one-bit register:

> Vertical Delay bit - this is also read every time a pixel is generated and
> used to select which of the "new" (0) or "old" (1) Player Graphics registers
> is used to generate the pixel. `[TIA Notes]`

So the recipe is:

1. **Even line:** write `GRP0` with the next sprite row. This updates "new"
   P0.
2. **Odd line:** write `GRP1`. This copies "new" P0 into "old" P0.
3. **`VDELP0 = 0`:** player 0 draws "new" - the row you just wrote.
4. **`VDELP0 = 1`:** player 0 draws "old" - the row from one line ago, so the
   whole sprite sits one line lower.

Toggle `VDELP0` every frame, and the sprite alternates between two positions
one line apart. Stepping the row data between frames then gives smooth
one-line motion - exactly how the finished game moves its player. `[TIA
pp. 7-8]`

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
;          the score color mode, and the sprite row.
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
    lda #2
    sta CTRLPF
    lda #0
    sta SpriteRow
    sta FrameParity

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
    ldx #192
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


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

### `SpriteRow                      .byte`

A variable for the current sprite row: the index into the `PlayerShip` table.
At `$80`. `[Stella §3.0]`

### `FrameParity                    .byte`

A variable that flips between 0 and 1 on every frame. At `$81`.

### `sta SpriteRow`

In `Start`: zero the row index, so the first frame draws the top row of the
ship.

### `sta FrameParity`

Zero the frame flag.

### `lda FrameParity`

Load the flag. Three cycles, zero page. `[6502 Card p. 1]`

### `eor #1`

Flip bit 0: 0 becomes 1, 1 becomes 0. Two cycles. `[6502 Card p. 1]`

### `sta FrameParity`

Store the flipped flag. The variable now holds the opposite of last frame.

### `sta VDELP0`

Mirror the flag into the vertical delay register, `$25`, bit 0. `VDELP0 = 1`
means "draw the old register" - the sprite shifts down one line. `[vcs.h]`
`[Stella §6.3]`

Because the toggle happens once per frame, the ship alternates between the
two positions every frame. The visible result is single-line motion.

### `and #1` / `bne .OddLine`

The even/odd line split from Chapter 9. Even lines update the sprite; odd
lines branch to `.OddLine`. `[6502 Card p. 1]`

### `ldy SpriteRow`

Load the row index into `Y` for the table read. Three cycles. `[6502 Card
p. 1]`

### `lda PlayerShip,Y`

Load the sprite row: absolute, Y-indexed, four cycles. `[6502 Card p. 1]`

`PlayerShip` is the game's real eight-row ship graphic. This line reads row
`SpriteRow` of the table.

### `sta GRP0`

Write the row into the "new" P0 register, `$1B`. Player 0 will draw it on
this line if `VDELP0` is 0, and on the next line if `VDELP0` is 1. `[vcs.h]`
`[TIA Notes]`

### `inc SpriteRow`

Advance the row index. Five cycles, zero page. `[6502 Card p. 1]`

### `lda SpriteRow` / `and #7` / `sta SpriteRow`

Wrap the index after eight rows. `and #7` masks the low three bits, so the
index runs 0, 1, …, 7, 0, 1, … and the ship repeats down the screen. Two plus
three plus two cycles. `[6502 Card p. 1]`

The finished game does not wrap here; it draws the ship only inside an
eight-line window and clears `GRP0` outside it. That test arrives in the
kernel chapter.

### `jmp .DoneUpdate`

Skip the odd-line work. Three cycles. `[6502 Card p. 1]`

### `.OddLine`

The odd-line path.

### `lda #0` / `sta GRP1`

Write zero to `GRP1`. The value drawn is irrelevant - no player 1 graphics are
wanted. The write matters because it copies "new" P0 into "old" P0, which is
the register `VDELP0` selects. `[TIA Notes, "Player 0 and Player 1 Graphics
Scan Counters"]`

### `.DoneUpdate`

The merge point for both paths.

### `PlayerShip`

The data table: eight rows of eight bits, the game's actual ship art, read
from top to bottom by the kernel. `[6502 Card p. 1]`

## Why the ship moves one line at a time

Follow one frame with `VDELP0 = 0`:

- Even line 2 writes row 0 to "new" P0; the ship's top row is drawn.
- Odd line 3 writes `GRP1`, copying row 0 into "old" P0.
- Even line 4 writes row 1 to "new"; the second row is drawn.
- Every row lasts two lines; the ship's rows land on even lines.

Next frame, `VDELP0 = 1`:

- Player 0 always draws "old" P0 - the row from one line earlier.
- Every row appears one line lower than the frame before.

Alternating the flag each frame makes the ship step down one line every other
frame: two-line resolution recovered into one-line motion, exactly the
technique the TIA manual describes. `[TIA pp. 7-8]`

## Reused lines

These lines are unchanged from Chapter 9:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color (ignored in score mode) |
| `lda #$46` / `sta COLUP0` | Sets the player color - and the left stripe's color |
| `lda #$0E` / `sta COLUP1` | Sets the right stripe's color |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lda #2` / `sta CTRLPF` | Score mode: halves take the player colors |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `lda #57` / `ldy #0` / `jsr SetObjectXPos` | Positions player 0 |
| `sta WSYNC` / `sta HMOVE` | Applies the fine motion |
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `dex` / `bne` | Draws 192 scanlines |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The two kernel paths: `[6502 Card p. 1]`

| Path | Instructions | Cycles |
|------|--------------|-------:|
| Even lines | `txa` 2, `and` 2, `bne` 2, `ldy` 3, `lda abs,Y` 4, `sta GRP0` 3, `inc` 5, `lda` 3, `and` 2, `sta` 3, `jmp` 3, `dex` 2, `bne` 3 | 37 |
| Odd lines | `txa` 2, `and` 2, `bne` 3, `lda #0` 2, `sta GRP1` 3, `dex` 2, `bne` 3 | 17 |

Both paths fit the 76-cycle budget. The frame is still 262 lines.

## Build and run

From `examples/ch10/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the ship at pixel 57, repeating down the screen, stepping one
line every other frame.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The ship's eight rows are visible, repeating down the screen.
3. The ship steps one line on every other frame.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Double-buffered GRP0 | "New" and "old" copies of the graphics register |
| The copy rule | Writing GRP1 copies new P0 into old P0 |
| `VDELP0` | Selects which copy player 0 draws |
| Single-line motion | Toggling the delay recovers one-line steps |
| Row kernel | Reading sprite rows from a data table |

## Exercises

1. Stop toggling `VDELP0` - force it to 0. How far does the ship jump per
   frame now?
2. Force `VDELP0` to 1 permanently. Where is the ship relative to exercise 1?
3. Remove the `sta GRP1` on odd lines. What happens to the "old" register?
4. Change `and #7` to `and #3`. How many rows does the ship use now?
5. Explain, in your own words, why `VDELP0` must be paired with a `GRP1` write.

## Next

[Chapter 11 - NUSIZ0](chapter-11-nusiz0.md)

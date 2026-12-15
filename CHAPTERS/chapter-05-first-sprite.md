# Chapter 5 - The First Sprite

> **Before you start:** [Chapter 4 - CTRLPF](chapter-04-ctrlf.md)
>
> **Goal:** draw the first player sprite - a four-pixel block - and understand
> why it appears where it does.

## What you'll build

A red four-pixel block near the left edge of the screen, on every scanline.
You cannot choose where it is yet. That is the point: this chapter teaches
*what* the sprite is; the next chapter teaches *where* it goes.

The complete source is in
[`examples/ch05/SimpleInvaders.asm`](examples/ch05/SimpleInvaders.asm).

## New idea: an 8-bit pattern the TIA draws for you

A player is the 2600's most capable object. Its shape is an **8-bit graphics
register**: `GRP0` for player 0, `GRP1` for player 1. `[Stella §6.3]`

The TIA scans the register from bit 7 to bit 0, one bit per color clock at
normal size. A `1` draws the player's color; a `0` draws the background. The
result is a row of eight pixels. `[Stella §6.3]` `[TIA pp. 6-7]`

| Bit | `D7` | `D6` | `D5` | `D4` | `D3` | `D2` | `D1` | `D0` |
|-----|------|------|------|------|------|------|------|------|
| Pattern `%00111100` | 0 | 0 | 1 | 1 | 1 | 1 | 0 | 0 |
| Pixel | bg | bg | red | red | red | red | bg | bg |

`%00111100` is four pixels wide, centered in the eight-pixel row.

Like the playfield, `GRP0` is **latched**. Write it once, and the TIA draws the
same pattern on every scanline until you write again. `[Stella §2.0]`

What decides *where* the row is drawn? The player's **horizontal position
counter**. It counts from 0 to 39 and wraps, 40 counts of four color clocks
each - exactly the 160 visible clocks of a line. Every time it wraps, the TIA
draws the pattern. `[TIA Notes, "Player 0 and Player 1 Horizontal Position
Counters"]`

At power-up the counter is at an unknown state. Until you position it with
`RESP0` - next chapter - the sprite appears wherever the counter happens to
wrap, which in Stella is the left edge.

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
;          the score color mode, and the player graphic.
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
    lda #%00111100
    sta GRP0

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
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    ldx #192
.VisibleLoop
    sta WSYNC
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
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

Two lines are new. Everything else is unchanged from Chapter 4.

### `lda #%00111100`

Load the binary pattern `00111100` into the accumulator. The `%` prefix tells
DASM the operand is binary; `%00111100` is `$3C`, which is 60 in decimal.
`[6502 Card p. 1]`

Each bit will become one pixel of the player. The leftmost bit, `D7`, becomes
the leftmost pixel, because the TIA scans the graphics register from `D7` to
`D0`. `[Stella §6.3]` `[TIA pp. 6-7]`

The pattern has four `1` bits in the middle, so the sprite is a four-pixel
block with two background pixels on each side. At normal size each bit is one
color clock wide, so the whole sprite is eight pixels wide.

### `sta GRP0`

Store the pattern into the player 0 graphics register. `GRP0` is at `$1B` in
the TIA's write-only window. `[vcs.h]`

The TIA latches the value. On every scanline, when the player 0 position
counter wraps, the TIA scans the latched pattern across the beam: a `1` draws
`COLUP0` - the red loaded in Chapter 4 - and a `0` draws the background.
`[Stella §2.0, §6.3]`

The player position counter is what makes the sprite appear on every line. It
is a six-bit counter that runs at one quarter of the color clock, counting 0
to 39 and wrapping. Forty counts of four clocks is 160 clocks - exactly the
visible width of a line - so it wraps at the same point on every line. Each
wrap triggers the pattern. `[TIA Notes, "Player 0 and Player 1 Horizontal
Position Counters"]`

Two consequences worth knowing now:

1. **The sprite is drawn every line, forever.** The counter never stops
   wrapping, and the register never stops being latched. To hide the player,
   the game writes zero to `GRP0`. `[Stella §6.3]`
2. **The position is not under our control yet.** The counter only runs during
   the visible part of the line, and at power-up it starts at an unknown
   state. Wherever it wraps, there is the sprite. In Stella that is the left
   edge. On real hardware the sprite can wrap around the edge: a player
   positioned past the right side finishes drawing at the start of the next
   line. `[TIA Notes]`

The player's graphics also take one extra color clock to start after the
wrap, so the leftmost pixel the player can ever occupy is pixel 1, not pixel
0. `[TIA Notes]`

## Why the sprite is invisible against the stripe

The player is red - `COLUP0` - and the left stripe is also red, because score
mode colors the left half of the playfield with `COLUP0`. Where the sprite
overlaps the stripe, red is drawn on red.

At the left edge, the sprite sits on the blue background and is clearly
visible. The next chapter positions the sprite, and a later chapter gives the
player its own color.

## Reused lines

These lines are identical to Chapter 4:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color (ignored in score mode) |
| `lda #$46` / `sta COLUP0` | Sets the player 0 color - and the left stripe's color |
| `lda #$0E` / `sta COLUP1` | Sets the player 1 color - and the right stripe's color |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lda #2` / `sta CTRLPF` | Score mode: halves take the player colors |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `dex` / `bne` | Draws 192 blank scanlines |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The two new instructions run once, inside `Start`:

| Instruction | Cycles |
|-------------|-------:|
| `lda #%00111100` | 2 |
| `sta GRP0` | 3 |

`[6502 Card p. 1]`

## Build and run

From `examples/ch05/`:

```sh
make
stella SimpleInvaders.bin
```

You should see a red four-pixel block at the left edge of the blue screen, on
every line.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The red block is at the left edge, four pixels wide.
3. The stripes from Chapter 4 are still red and white.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `GRP0` | The 8-bit player 0 graphics register |
| D7 → D0 | The scan order: leftmost bit is the leftmost pixel |
| Latching | Set the pattern once; the TIA redraws it every line |
| Position counter | 40 counts x 4 clocks = 160 clocks per line |
| Wrap drawing | The sprite appears where the counter wraps |

## Exercises

1. Change the pattern to `%11111111`. How wide is the block now?
2. Change the pattern to `%10000001`. Which pixels light up?
3. Change `COLUP0` to `$0E`. What color is the sprite, and what color is the
   left stripe? Why do they change together?
4. Write `0` to `GRP0` instead. Where did the sprite go?
5. Explain, in your own words, why the sprite is drawn on every scanline even
   though the code runs once.

## Next

[Chapter 6 - RESP0](chapter-06-resp0.md)

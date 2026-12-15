# Chapter 6 - RESP0

> **Before you start:** [Chapter 5 - The First Sprite](chapter-05-first-sprite.md)
>
> **Goal:** put the sprite exactly where you want it, using the player's
> position counter and the `RESP0` reset strobe.

## What you'll build

The same four-pixel block, now sitting at pixel 57, just right of the left
stripe, on the blue background - a position you chose in code.

The complete source is in
[`examples/ch06/SimpleInvaders.asm`](examples/ch06/SimpleInvaders.asm).

## New idea: reset the counter mid-line

From Chapter 5: the player position counter counts 0 to 39 at one quarter of
the color clock - 160 clocks per line - and the TIA draws the sprite every
time it wraps. At power-up the counter starts at an unknown state, so the
sprite landed wherever it happened to wrap.

`RESP0` changes that. It is a **strobe**: writing to address `$10` resets the
counter to zero at the moment the write completes. `[Stella §7.0]`

The reset does not move the sprite instantly. The counter resumes counting,
and 160 clocks later it wraps - on the *next* scanline, at the same horizontal
spot. So one `RESP0` sets the position for every line that follows. `[TIA
Notes, "Using the Horizontal Position Counters"]`

Two rules come from the manuals:

1. **Reset during horizontal blank → left edge.** The counter is dormant
   during the 68 blank clocks and starts counting when the visible part
   begins, so it wraps at the left. `[Stella §7.0]`
2. **Reset during the visible part → that spot.** The counter starts from zero
   at the beam's current position and wraps there on every following line.
   `[TIA Notes]`

There is a fixed offset. The counter reset takes 4 color clocks, decoding the
start signal takes 4 more, and latching it takes 1 more - 9 clocks in total.
The player also takes an extra clock to start drawing. The result is the
famous **5-pixel offset**: the sprite appears five pixels to the right of the
reset point. `[TIA Notes, "CPU Clock to Player Pixel Table"]`

## The exact cycle math

The TIA Hardware Notes publish a table mapping the CPU cycle of the `RESP0`
write to the pixel of the sprite. An excerpt:

| CPU cycle | Main copy pixel |
|----------:|----------------:|
| 23 | 6 |
| 24 | 9 |
| 25 | 12 |
| 26 | 15 |
| 27 | 18 |
| 28 | 21 |
| 40 | 57 |

`[TIA Notes, "CPU Clock to Player Pixel Table"]`

For cycles 23 and up, the pattern is **pixel = 3 x cycle − 63**. Each CPU
cycle is three color clocks, which is why the sprite moves three pixels per
cycle.

A `dey`/`bne` loop takes **five cycles**, which is **fifteen pixels** of
movement per iteration. That is the coarse positioning granularity the Stella
guide describes. `[Stella §7.0]` `[TIA Notes]`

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
    cpx #192
    bne .NoPosition
; position the player on the first visible line
    ldy #7
.PositionLoop
    dey
    bne .PositionLoop
    sta RESP0
.NoPosition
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

Seven lines are new. Everything else is unchanged from Chapter 5.

### `cpx #192`

Compare `X` with 192. The visible loop starts with `X = 192`, so this is true
only on the first pass. `[6502 Card p. 1]`

We want to stroke `RESP0` exactly once per frame, on the first visible line.
`X` doubles as the line counter and the once-per-frame flag.

### `bne .NoPosition`

Branch if `X` is not 192. On every pass after the first, this branch skips the
positioning code. `[6502 Card p. 1]`

### `ldy #7`

Load `Y` with 7 - the delay count. Seven loop iterations, at five cycles each,
place the reset write 35 cycles after this point. `[6502 Card p. 1]`

### `dey`

Decrement `Y` by one. Two cycles. `[6502 Card p. 1]`

### `bne .PositionLoop`

Branch back while `Y` is not zero. Three cycles when taken, two when not. The
pair `dey`/`bne` is five cycles per iteration - the standard 2600 positioning
delay. `[6502 Card p. 1]` `[TIA Notes, "Using the Horizontal Position
Counters"]`

### `sta RESP0`

Write to `RESP0`, address `$10`. The value written is ignored; the write itself
strobes the reset. The counter resets to zero, and the sprite will wrap at
this horizontal position on every following line. `[Stella §7.0]` `[vcs.h]`

### `.NoPosition`

The merge point. Both paths arrive here: the first pass after positioning, and
every other pass after the branch.

## Why the sprite lands at pixel 57

Count the cycles from the moment `WSYNC` releases, which the TIA Notes call
cycle 0, the start of horizontal blank:

| Instruction | Cycles | Running total |
|-------------|-------:|--------------:|
| `cpx #192` | 2 | 2 |
| `bne .NoPosition` (not taken) | 2 | 4 |
| `ldy #7` | 2 | 6 |
| 7 x `dey` | 14 | 20 |
| 6 x `bne` taken + 1 not | 20 | 40 |
| `sta RESP0` begins | - | 40 |

The `RESP0` write begins at cycle 40. From the TIA Notes table, cycle 40 puts
the main copy at **pixel 57**. The sprite is eight pixels wide, so it covers
pixels 57-64, and its four red pixels are 59-62. `[TIA Notes, "CPU Clock to
Player Pixel Table"]`

Each extra `dey`/`bne` iteration adds five cycles - fifteen pixels. Change
`ldy #7` to `ldy #8` and the sprite moves to pixel 72.

If the delay were short enough that the write landed during horizontal blank
- cycle 22 or earlier - the counter would be dormant, and the sprite would
appear at the left edge instead. `[Stella §7.0]`

## Reused lines

These lines are identical to Chapter 5:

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
| `lda #%00111100` / `sta GRP0` | The four-pixel player graphic |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The positioning block runs once per frame, inside the first visible line:

| Instruction | Cycles |
|-------------|-------:|
| `cpx #192` | 2 |
| `bne .NoPosition` | 2 |
| `ldy #7` | 2 |
| 7 x `dey` | 14 |
| 7 x `bne` | 20 |
| `sta RESP0` | 3 |

Forty-three cycles, well inside the 76-cycle line budget. `[6502 Card p. 1]`

## Build and run

From `examples/ch06/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the red block just right of the left stripe, at pixel 57, on
the blue background.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The block is at pixel 57, right of the left stripe - not at the left edge.
3. The stripes from Chapter 4 are unchanged.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `RESP0` | The reset strobe for the player 0 position counter |
| Mid-line reset | Positioned the sprite where the beam was |
| 5-pixel offset | 4 + 4 + 1 clocks of reset, decode, and latch delay |
| 15-pixel granularity | One 5-cycle loop iteration moves the sprite 15 pixels |
| Pixel math | Cycle 40 → pixel 57, from the TIA Notes table |

## Exercises

1. Change `ldy #7` to `ldy #10`. Where is the sprite now? (Use the formula.)
2. Change it to `ldy #2`. Where is the sprite? Why is it at the left edge?
3. Add one more `cpx` test to position a second object on a later line. (You
   can only reposition player 0 once per frame this way - why?)
4. Using the table, what cycle would place the sprite at pixel 96?
5. Explain, in your own words, why the sprite stays put on every line after a
   single `RESP0`.

## Next

[Chapter 7 - HMP0 and HMOVE](chapter-07-hmp0-hmove.md)

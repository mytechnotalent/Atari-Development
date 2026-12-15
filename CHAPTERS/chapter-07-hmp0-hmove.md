# Chapter 7 - HMP0 and HMOVE

> **Before you start:** [Chapter 6 - RESP0](chapter-06-resp0.md)
>
> **Goal:** move the sprite three pixels left of its coarse position, using
> the horizontal motion register and the `HMOVE` strobe.

## What you'll build

The same block, now at pixel 54 instead of 57. The coarse `RESP0` placed it at
a 15-pixel step; the fine motion moved it the last three pixels.

The complete source is in
[`examples/ch07/SimpleInvaders.asm`](examples/ch07/SimpleInvaders.asm).

## New idea: coarse plus fine

Chapter 6's delay loop positions the sprite in **15-pixel steps**. Fifteen is
coarse. The TIA has a second mechanism for the gaps: the **horizontal motion
registers** `HMP0`, `HMP1`, `HMM0`, `HMM1`, and `HMBL`. `[Stella §8.0]`

Each holds a four-bit, two's-complement value in its upper four bits, meaning
**move +7 pixels left to −8 pixels right**:

| Bits 7-4 | Decimal | Motion |
|----------|--------:|--------|
| `%0111` | +7 | 7 left |
| `%0011` | +3 | 3 left |
| `%0001` | +1 | 1 left |
| `%0000` | 0 | none |
| `%1111` | −1 | 1 right |
| `%1000` | −8 | 8 right |

`[Stella §8.0]` `[vcs.h]`

Nothing moves when you write `HMP0`. The motion is applied later, all at once,
by writing to `HMOVE` at address `$2A`. `[Stella §8.0]`

The TIA Hardware Notes explain the mechanism. `HMOVE` lengthens horizontal
blank by eight color clocks, which shifts every movable object eight pixels
right; then the TIA "stuffs" extra clock pulses into each object's position
counter, moving it back left. A motion value `d` is converted internally to
`d + 8` stuffed pulses, so the net motion is exactly `d`. `[TIA Notes,
"Playing with the HMOVE registers"]`

Two timing rules come with it:

1. **`HMOVE` must immediately follow a `WSYNC`.** The strobe has to land
   during horizontal blank so the stuffing finishes before the beam draws.
   `[Stella §8.0]`
2. **Do not modify the motion registers for at least 24 machine cycles after
   `HMOVE`.** Unpredictable motion results. `[Stella §8.0]`

One more hardware detail: the eight-clock shift applies to the movable objects
only. The playfield is exempt, which is why the stripe does not move.
`[TIA Notes, "Playing with the HMOVE registers"]`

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
    lda #%00110000
    sta HMP0
.NoPosition
    cpx #191
    bne .NoMove
; apply the fine motion at the start of the second line
    sta HMOVE
.NoMove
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

Five lines are new. Everything else is unchanged from Chapter 6.

### `lda #%00110000`

Load the fine motion value into the accumulator. `%00110000` puts `%0011` -
decimal +3 - into the upper four bits. `[6502 Card p. 1]`

Positive means left. The chapter wants the sprite three pixels left of its
coarse position, so the value is +3. `[Stella §8.0]`

### `sta HMP0`

Store the value into the player 0 horizontal motion register, `$20`. The lower
four bits written are ignored; only bits 4-7 hold the motion. `[vcs.h]`
`[Stella §8.0]`

Nothing moves yet. The register is a promise: when `HMOVE` is strobed, player
0 will move three pixels left.

### `cpx #191`

Compare `X` with 191. On the second pass through the visible loop, `X` is 191,
so this is true once per frame. `[6502 Card p. 1]`

Why the second line? The `HMOVE` strobe must land inside horizontal blank,
right after a `WSYNC`. The `WSYNC` at the top of the loop releases the CPU at
the start of the second line's blank, which is exactly the right moment.

### `bne .NoMove`

Branch past the `HMOVE` on every other pass. `[6502 Card p. 1]`

### `sta HMOVE`

Write to `HMOVE`, address `$2A`. The value written is ignored; the write
itself strobes the motion. All five motion registers are applied at once.
`[Stella §8.0]` `[vcs.h]`

Because the strobe happens a few cycles after `WSYNC`, it lands inside the
68-clock blanking interval, and the clock-stuffing completes before the beam
draws. The sprite appears three pixels left on this line and every line after.
`[Stella §8.0]` `[TIA Notes, "Playing with the HMOVE registers"]`

### `.NoMove`

The merge point for both paths.

## The final position: 57 − 3 = 54

Chapter 6 computed the coarse position: the `RESP0` write begins at cycle 40,
which the TIA Notes table maps to pixel 57. `[TIA Notes, "CPU Clock to Player
Pixel Table"]`

`HMP0` holds +3, so `HMOVE` stuffs 8 + 3 = 11 clock pulses into the player's
counter. The eight-clock blank extension moves the sprite right eight, and the
eleven stuffed pulses move it left eleven - a net of three left. `[TIA Notes,
"Playing with the HMOVE registers"]`

The sprite lands at pixel 54, with its red block at pixels 56-59.

Note the two-line startup: the first visible line positions the sprite with
`RESP0`, the second applies the `HMOVE`. The sprite is at its final position
from the second line on. That is the standard two-line positioning pattern
the game uses. `[Stella §8.0]`

## Reused lines

These lines are identical to Chapter 6:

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
| `cpx #192` / `bne .NoPosition` | The once-per-frame flag |
| `ldy #7` / `.PositionLoop` / `dey` / `bne` / `sta RESP0` | The coarse position |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The new work runs on the first two visible lines:

| Instruction | Cycles |
|-------------|-------:|
| `lda #%00110000` | 2 |
| `sta HMP0` | 3 |
| `cpx #191` | 2 |
| `bne .NoMove` | 2 |
| `sta HMOVE` | 3 |

`[6502 Card p. 1]`

After `HMOVE`, the code must not touch the motion registers for 24 cycles.
The next instructions are `dex` (2), `bne` (3), `sta WSYNC` (3), `cpx` (2),
`bne` (2) - the loop never writes `HMP0` again, so the rule is satisfied.
`[Stella §8.0]`

## Build and run

From `examples/ch07/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the block at pixel 54, three pixels left of Chapter 6's
position.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The block is at pixel 54 - three pixels left of Chapter 6's position.
3. The stripe has not moved.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `HMP0` | The four-bit motion value, +7 left to −8 right |
| `HMOVE` | Applies all motion registers during horizontal blank |
| Clock stuffing | The 8-right, `d + 8`-left mechanism |
| The 24-cycle rule | No motion writes after `HMOVE` |
| Two-line positioning | RESP0 on line one, HMOVE on line two |

## Exercises

1. Change `HMP0` to `%01110000`. How far left does the sprite move?
2. Change it to `%11110000`. What does −1 mean, and where is the sprite?
3. Change it to `%10000000`. How far right does the sprite move?
4. What happens if you move the `sta HMOVE` so it no longer follows a `WSYNC`?
   (Try it, then restore it.)
5. Explain, in your own words, why the playfield does not move when `HMOVE`
   is strobed.

## Next

[Chapter 8 - SetObjectXPos](chapter-08-setobjectxpos.md)

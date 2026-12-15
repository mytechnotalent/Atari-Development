# Chapter 4 - CTRLPF

> **Before you start:** [Chapter 3 - The Playfield](chapter-03-playfield.md)
>
> **Goal:** control the playfield's five switches - reflect, score mode,
> priority, and ball size - and use score mode to color each half of the
> screen differently.

## What you'll build

The same green stripe, but now the left half is red and the right half is
white. That split is the **score mode** of `CTRLPF`, the same trick the final
game uses to color its HUD.

The complete source is in
[`examples/ch04/SimpleInvaders.asm`](examples/ch04/SimpleInvaders.asm).

## New idea: one register, five switches

`CTRLPF` is the playfield control register at address `$0A`. It is five
switches in one byte:

| Bit | Name | `0` | `1` |
|-----|------|-----|-----|
| 0 | Reflect | Duplicate the pattern on the right half | Mirror the pattern |
| 1 | Score | Normal colors | Left half takes `COLUP0`, right half takes `COLUP1` |
| 2 | Priority | Players in front of the playfield | Playfield in front of the players |
| 4-5 | Ball size | 1 clock wide | 2, 4, or 8 clocks wide |

`[Stella §5.0, §6.2, §9.0]` `[TIA pp. 10-11]` `[vcs.h]`

The TIA manual describes the score mode in one sentence: "When a one is
written into the score control bit, the playfield is forced to take the
color-lum of player 0 in the left half of the screen and player 1 in the right
half of the screen." `[TIA p. 10]` `[Stella §9.0]`

That is exactly what the game needs for a HUD: the left digits in the player
0 color, the right digits in the player 1 color, drawn with the playfield.
This chapter turns the mode on and watches the stripe split.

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
;          and the score color mode.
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

Three lines are new. Everything else is unchanged from Chapter 3.

### `lda #$46`

Load the color byte `$46` into the accumulator. `$46` is `%0100 0110`: hue 4
(red) in bits 7-4, luminance 3 in bits 3-1. Hue 4 is the TIA's red-orange
entry; the game uses `$46` for its enemies and explosions. `[TIA p. 11]`

Why load a *player* color in a playfield chapter? Because score mode borrows
the player colors. The value you load here will color the left half of the
playfield.

### `sta COLUP0`

Store the accumulator into the player 0 color register. `COLUP0` is at `$06`
and normally colors player 0 and missile 0. `[Stella §4.0]`

With score mode off, this write would have no visible effect, because no
player is drawn yet. With score mode on, the TIA uses `COLUP0` as the left
half's playfield color. The chapter turns the mode on two lines from now.

### `lda #$0E`

Load the color byte `$0E` into the accumulator. `$0E` is `%0000 1110`: hue 0
(grey) at luminance 7 - white.

### `sta COLUP1`

Store it into the player 1 color register, `$07`. In score mode the TIA uses
`COLUP1` as the right half's playfield color. `[Stella §4.0]` `[TIA p. 10]`

### `lda #2`

Load the value `2` - `%00000010` - into the accumulator.

### `sta CTRLPF`

Store it into the playfield control register, `$0A`. Bit 1 is the score bit.
Writing `2` sets the score bit and leaves every other bit clear. `[vcs.h]`

The five switches now read:

| Bit | Value | Effect |
|-----|-------|--------|
| 0 Reflect | 0 | Duplicate the pattern on the right half |
| 1 Score | 1 | Left half `COLUP0` (red), right half `COLUP1` (white) |
| 2 Priority | 0 | Players in front of the playfield |
| 4-5 Ball size | 00 | Ball is one clock wide |

`[Stella §5.0, §6.2, §9.0]`

## What the screen looks like, exactly

The 20-bit pattern is unchanged: `0000 11111111 00000000`. The stripe is still
pixels 16-47 on each half. What changed is the color:

- On the left half, the stripe takes `COLUP0` - red.
- On the right half, the stripe takes `COLUP1` - white.

The background remains `COLUBK` blue everywhere, because score mode only
changes the *playfield* color, never the background. `[TIA p. 10]`
`[Stella §9.0]`

`COLUPF` - the green loaded in Chapter 3 - is still written, but score mode
ignores it for the playfield halves. It still colors the ball, which is not
enabled yet. That is why the stripe is red and white even though `COLUPF` is
green.

## Reused lines

These lines are identical to Chapter 3:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color (ignored in score mode) |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `dex` / `bne` | Draws 192 blank scanlines |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The four new instructions run once, inside `Start`, before the frame loop:

| Instruction | Cycles |
|-------------|-------:|
| `lda #$46` | 2 |
| `sta COLUP0` | 3 |
| `lda #$0E` | 2 |
| `sta COLUP1` | 3 |
| `lda #2` | 2 |
| `sta CTRLPF` | 3 |

`[6502 Card p. 1]`

## Build and run

From `examples/ch04/`:

```sh
make
stella SimpleInvaders.bin
```

You should see a blue screen with a red stripe on the left half and a white
stripe on the right half.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The left stripe is red, the right stripe is white.
3. The background stays blue on both halves.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `CTRLPF` | The five playfield switches |
| Score mode | Bit 1 colors the halves with the player colors |
| `COLUP0` / `COLUP1` | The color sources the score mode borrows |
| `COLUPF` in score mode | Still colors the ball, ignored for the halves |

## Exercises

1. Set `CTRLPF` back to `0`. What happens to the stripe colors?
2. Set `CTRLPF` to `%00000011` (reflect + score). With the symmetric stripe,
   can you tell reflect is on? Why or why not?
3. Change `PF1` to `%11110000` and `PF2` to `%00001111`, then compare
   `CTRLPF` = `2` and `CTRLPF` = `3`. Which one mirrors the right half?
4. Change `COLUP0` to `$C8` and `COLUP1` to `$8A`. What colors are the halves?
5. Look up the priority bit in the TIA manual. What happens when you set bit 2
   with no players on screen? Why can't you see the effect yet?

## Next

[Chapter 5 - The First Sprite](chapter-05-first-sprite.md)

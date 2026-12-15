# Chapter 8 - SetObjectXPos

> **Before you start:** [Chapter 6 - RESP0](chapter-06-resp0.md),
> [Chapter 7 - HMP0 and HMOVE](chapter-07-hmp0-hmove.md)
>
> **Goal:** replace the hand-rolled positioning with the game's real routine -
> `SetObjectXPos` - which turns any X position into a coarse reset plus a fine
> motion value.

## What you'll build

The same block at pixel 57, but positioned by the exact subroutine the final
game uses for every object. This chapter is the first piece of `SimpleInvaders`
taken verbatim from the finished source.

The complete source is in
[`examples/ch08/SimpleInvaders.asm`](examples/ch08/SimpleInvaders.asm).

## New idea: divide by fifteen

Chapter 6 positioned the sprite by counting five-cycle delay loops. Chapter 7
fine-tuned it with `HMP0`. The game needs both, for any X from 0 to 159, for
any object. That is what `SetObjectXPos` does:

1. **Coarse:** repeatedly subtract 15 from the X position. Each iteration is
   a five-cycle loop - 15 color clocks, one coarse step. The loop stops when
   the result goes negative. `[Stella §7.0]`
2. **Fine:** the leftover - the remainder modulo 15 - becomes the `HMPn`
   value through a two-instruction trick: `eor #7` and four shifts.
3. **Store:** the reset goes to `RESP0,Y` first, then the motion value goes
   to `HMP0,Y`, where `Y` selects the object. `[Stella §8.0]`

The six `nop`s before the reset store are a calibration pad. Without them the
reset lands nine pixels right of the requested X: `X = 0` would stop short of
the left edge, and the field's last nine pixels would be out of reach. With
them, `X = 0` touches the left edge and `X = 152` touches the right - the
value you give the routine is the pixel you get.

The routine expects `A` to hold the X position and `Y` to hold the object
number: 0 for player 0, 1 for player 1, and - because the TIA addresses are
consecutive - the same indexing reaches the missile registers. The game calls
it four times in `VerticalBlank`. `[vcs.h]`

## The remainder math

The loop exits with `A` equal to the remainder minus 15, a negative number in
two's complement. `eor #7` flips the low three bits, and the four `asl`s move
the low nibble into bits 4-7 - the `HMPn` position. The result, for every
remainder `r = X mod 15`, is:

| r | A after loop | HMP value | Motion |
|--:|-------------:|----------:|--------|
| 0 | −15 | +6 | 6 left |
| 1 | −14 | +5 | 5 left |
| 2 | −13 | +4 | 4 left |
| 3 | −12 | +3 | 3 left |
| 4 | −11 | +2 | 2 left |
| 5 | −10 | +1 | 1 left |
| 6 | −9 | 0 | none |
| 7 | −8 | −1 | 1 right |
| 8 | −7 | −2 | 2 right |
| 9 | −6 | −3 | 3 right |
| 10 | −5 | −4 | 4 right |
| 11 | −4 | −5 | 5 right |
| 12 | −3 | −6 | 6 right |
| 13 | −2 | −7 | 7 right |
| 14 | −1 | −8 | 8 right |

The pattern is **motion = 6 − r**. This table is pure arithmetic from the code
- no hardware behavior - so you can verify every row by hand.

For `X = 57`: 57 = 3 x 15 + 12, so the coarse loop takes three successful
subtractions and the remainder is 12, which the table maps to 6 pixels right.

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
    lda #57
    ldy #0
    jsr SetObjectXPos
    sta WSYNC
    sta HMOVE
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
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

The positioning moved out of the visible loop into a subroutine. The visible
loop is back to its plain 192-line form. These are the new lines.

### `lda #57`

Load the X position into `A` - the value the subroutine will turn into coarse
and fine parts. `[6502 Card p. 1]`

57 is the same target as Chapter 6, so you can compare the two techniques.

### `ldy #0`

Load the object number into `Y`. Zero means player 0. `[6502 Card p. 1]`

The TIA's motion and reset registers are laid out so that `HMP0,Y` and
`RESP0,Y` reach `HMP0`/`RESP0` when `Y` is 0, and `HMP1`/`RESP1` when `Y` is
1. Because `HMM0` follows `HMP1` in the address map, `Y` values 2 and 3 reach
the missile registers. `[vcs.h]`

### `jsr SetObjectXPos`

Call the positioning subroutine. `jsr` pushes the return address and jumps -
six cycles. The subroutine will return to the next instruction. `[6502 Card
p. 1]`

### `sta WSYNC`

Wait for the start of the next horizontal blank, so the `HMOVE` below lands
where the hardware requires it. `[Stella §8.0]`

### `sta HMOVE`

Apply the fine motion. The value in `A` is whatever `SetObjectXPos` left
there; the write itself is the strobe. `[Stella §8.0]`

### `sta WSYNC` - inside the subroutine

The subroutine begins by aligning to a line. Every call takes one `WSYNC`, so
the delay loop inside runs at a known point relative to the beam. `[Stella
§3.2]`

### `sec`

Set the carry flag. `sbc` subtracts the borrow, which is the inverse of the
carry, so a set carry means no borrow: the first subtraction is a clean
`A − 15`. `[6502 Card p. 1]` `[Leventhal pp. 3-91-3-93]`

### `sbc #15`

Subtract 15 from `A`. Two cycles. `[6502 Card p. 1]`

Fifteen is the magic number because one loop iteration is five CPU cycles -
three color clocks per cycle, 15 color clocks - exactly one coarse positioning
step. `[Stella §7.0]`

### `bcs .SetObjectXPos_Div15`

Branch back while the subtraction did not borrow - that is, while `A` was at
least 15. Taken together, `sbc` and `bcs` are a five-cycle loop: each pass
moves the reset point 15 pixels right. `[6502 Card p. 1]`

When the subtraction borrows, `A` holds the remainder minus 15, and the loop
falls through. `[Leventhal pp. 3-91-3-93]`

### `nop` x 6

Six no-ops, twelve cycles of padding. They hold the reset stroke below on the
cycle whose beam position makes the requested X land on the same pixel - the
calibration pad described in "New idea". `[6502 Card p. 1]`

### `sta RESP0,Y`

Stroke the position reset for the selected object. The write resets the
object's horizontal position counter; the value written is ignored. `[Stella
§7.0]`

### `eor #7`

Exclusive-OR the accumulator with 7 - flip the low three bits. Two cycles.
`[6502 Card p. 1]`

This is the trick that converts the negative remainder into the `HMPn` value.
The table in "The remainder math" above is this instruction worked out for
every remainder. `[Leventhal pp. 3-63-3-64]`

### `asl` x 4

Shift the accumulator left four times. Each `asl` doubles the value and costs
two cycles. `[6502 Card p. 1]`

The `HMPn` registers use bits 4-7, so the four shifts move the nibble into
place. `[vcs.h]` `[Stella §8.0]`

### `sta HMP0,Y`

Store the motion value into the motion register selected by `Y`. Zero-page,
Y-indexed - four cycles. `[6502 Card p. 1]`

The value is a four-bit, two's-complement offset from +7 (left) to −8
(right). The store comes after the reset because the motion value only needs
to be in the register before the `HMOVE` at the end of the vertical blank.
`[Stella §8.0]`

### `rts`

Return to the caller. Six cycles. `[6502 Card p. 1]`

## How the pieces land

For `X = 57`:

1. The loop subtracts 15 three times successfully - 15 cycles of delay, three
   coarse steps.
2. The six `nop`s pad the reset stroke to the left-aligned cycle, and
   `sta RESP0,Y` lands the coarse reset there.
3. `A` exits at −3; `eor #7` and the shifts produce `%1010` in bits 4-7, the
   motion value −6: six pixels right. The later `HMOVE` applies it.

The block appears at pixel 57, the same position Chapter 6 achieved by hand.
The exact number of color clocks between the loop and the beam is a hardware
measurement, published in the TIA Hardware Notes as the CPU-to-pixel table;
the checkpoint below shows how to confirm it yourself. `[TIA Notes, "CPU Clock
to Player Pixel Table"]`

## Reused lines

These lines are unchanged from Chapter 7:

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
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `dex` / `bne` | Draws 192 blank scanlines |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

`SetObjectXPos` is called once per frame, inside the vertical blank timer
window:

| Instruction | Cycles |
|-------------|-------:|
| `sta WSYNC` | 3 |
| `sec` | 2 |
| `sbc #15` x n | 2 each |
| `bcs` (taken) x n | 3 each |
| final `bcs` (not taken) | 2 |
| `nop` x 6 | 12 |
| `sta RESP0,Y` | 4 |
| `eor #7` | 2 |
| `asl` x 4 | 8 |
| `sta HMP0,Y` | 4 |
| `rts` | 6 |

`[6502 Card p. 1]`

## Build and run

From `examples/ch08/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the block at pixel 57, on the blue background.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The block is at pixel 57 - the same place as Chapter 6.
3. The frame is still **262 scanlines**.
4. You can explain the coarse loop and the `eor #7` trick.

## What you learned

| Concept | What you did |
|---------|--------------|
| Divide by 15 | Repeated subtraction as the coarse position |
| The remainder | `X mod 15`, mapped by `eor #7` to the motion value |
| Indexed TIA writes | `HMP0,Y` / `RESP0,Y` for any object |
| Subroutine reuse | One routine positions every object |
| The game's code | `SetObjectXPos` verbatim from `SimpleInvaders.asm` |

## Exercises

1. Verify the remainder table: compute `eor #7` for `r = 3` by hand.
2. Change `lda #57` to `lda #100`. What are the coarse and fine parts?
3. Change `ldy #0` to `ldy #1`. What happens, and why?
4. Using the TIA Notes CPU-to-pixel table, measure the exact pixel for a few
   values of X in Stella and confirm the 15-pixel step.
5. Explain, in your own words, why `sec` must come before the first `sbc`.

## Next

[Chapter 9 - The Two-Line Habit](chapter-09-two-line-habit.md)

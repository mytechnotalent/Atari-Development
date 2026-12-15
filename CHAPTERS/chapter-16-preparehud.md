# Chapter 16 - PrepareHud

> **Before you start:** [Chapter 14 - The Digits Table](chapter-14-digits-table.md),
> [Chapter 15 - Rev4](chapter-15-rev4.md)
>
> **Goal:** assemble the complete `PrepareHud` routine, verbatim from the
> finished game, and trace the whole HUD pipeline from score bytes to screen.

## What you'll build

The same "112" HUD, but the routine is now the game's exact code: the
hundreds digit is extracted first, then the tens, then the ones - the order
`SimpleInvaders.asm` uses. The chapter walks the routine end to end and shows
how the pieces from Chapters 13, 14, and 15 fit together.

The complete source is in
[`examples/ch16/SimpleInvaders.asm`](examples/ch16/SimpleInvaders.asm).

## New idea: the whole pipeline in one place

The HUD is a pipeline with three stages:

1. **Extract** the three digits from `ScoreHi` and `Score`, and convert each
   to an offset into the `Digits` table with `Times6`.
2. **Build** the arrays row by row: `HudPF0` from `Digits` plus `Rev4`,
   `HudLPF1` from the tens and ones nibbles, `HudRPF1` from `LivesBars`, and
   `HudColorRows` from the tens digit's color.
3. **Draw** the arrays with `DrawHudLine`, two scanlines per row.

`[Stella §5.0]` `[TIA Notes]`

This chapter is the consolidation: the routine below is the finished game's
`PrepareHud`, unchanged except that the score is still set by hand. The
extraction order matters only for matching the game - the offsets are
independent - but the book sticks to the game's order so the code can be
compared line for line.

## The code: PrepareHud, verbatim

```asm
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
    lda ScoreHi
    and #$0F
    tax
    lda Times6,X
    sta HundredsOff
    lda Score
    lsr
    lsr
    lsr
    lsr
    tax
    lda Times6,X
    sta TensOff
    lda Score
    and #$0F
    tax
    lda Times6,X
    sta OnesOff
    lda TensOff
    clc
    adc #5
    tay
    lda Digits,Y
    sta DigitColor
    ldx #0
.PrepareHud_HudRow
    ldy HundredsOff
    lda Digits,Y
    tay
    lda Rev4,Y
    asl
    asl
    asl
    asl
    sta HudPF0+2,X
    ldy TensOff
    lda Digits,Y
    asl
    asl
    asl
    asl
    sta Temp
    ldy OnesOff
    lda Digits,Y
    ora Temp
    sta HudLPF1+2,X
    lda Lives
    asl
    tay
    lda LivesBars,Y
    sta HudRPF1+2,X
    lda DigitColor
    sta HudColorRows+2,X
    inc HundredsOff
    inc TensOff
    inc OnesOff
    inx
    cpx #5
    bne .PrepareHud_HudRow
    rts
```

## Line by line

### `lda #0` / `ldx #7`

Prepare the clear loop: zero in `A`, and `X` starting at 7, the last index of
the eight-byte arrays.

### `.PrepareHud_ClearHud` / four `sta` / `dex` / `bpl`

Zero all four arrays. `dex` counts down, and `bpl` branches while the result
is positive, so the loop covers indexes 7 through 0. This is the game's clear
loop verbatim - the two blank rows above the digits and the one below are
cleared here. `[6502 Card p. 1]`

### `lda ScoreHi` / `and #$0F`

Extract the hundreds digit from the low nibble of `ScoreHi`. The mask keeps
bits 0 through 3. `[6502 Card p. 1]`

### `tax` / `lda Times6,X` / `sta HundredsOff`

Convert the digit to its table offset: digit `n` starts at byte `6 x n` in
`Digits`. The game extracts the hundreds first; the order is the game's, and
the offsets are independent of it.

### `lda Score` / `lsr` four times

Extract the tens digit. Four logical shifts move the high nibble into the
low. `[Leventhal pp. 3-76-3-77]`

### `tax` / `lda Times6,X` / `sta TensOff`

Convert the tens digit to its offset.

### `lda Score` / `and #$0F`

Extract the ones digit.

### `tax` / `lda Times6,X` / `sta OnesOff`

Convert the ones digit to its offset. All three digits now point at their
entries in `Digits`.

### `lda TensOff` / `clc` / `adc #5` / `tay`

Add five to reach the tens digit's color byte - the sixth byte of its
six-byte entry. `[6502 Card p. 1]`

### `lda Digits,Y` / `sta DigitColor`

Load the color. The game colors the whole HUD from the tens digit's color
byte, so the score and the lives share one color.

### `ldx #0`

Start the row loop at the first HUD row.

### `.PrepareHud_HudRow`

The row loop: five passes, one for each digit row.

### `ldy HundredsOff` / `lda Digits,Y` / `tay` / `lda Rev4,Y`

Load the hundreds pattern for this row, then use it as the index into `Rev4`
to reverse its bits. `[TIA Notes]`

### `asl` four times / `sta HudPF0+2,X`

Shift the reversed nibble into bits 4 through 7 - `PF0`'s usable bits - and
store it into the row's `PF0` pattern. `[vcs.h]` `[Stella §5.0]`

### `ldy TensOff` / `lda Digits,Y` / `asl` four times / `sta Temp`

Load the tens pattern, shift it into the high nibble, and save it in `Temp`.

### `ldy OnesOff` / `lda Digits,Y` / `ora Temp`

Load the ones pattern and merge it with the tens nibble. The accumulator now
holds the complete left-half byte: tens in the high nibble, ones in the low.
`[6502 Card p. 1]` `[Leventhal pp. 3-79-3-80]`

### `sta HudLPF1+2,X`

Store the byte into the row's left-half pattern. The `+2` offset skips the two
blank rows above the HUD content.

### `lda Lives` / `asl` / `tay` / `lda LivesBars,Y` / `sta HudRPF1+2,X`

Fill the lives bars. The doubling indexes the pattern-and-color pairs in
`LivesBars`; the pattern lands in the row's right-half slot.

### `lda DigitColor` / `sta HudColorRows+2,X`

Give the row its color.

### `inc HundredsOff` / `inc TensOff` / `inc OnesOff`

Advance all three offsets to the next pattern row, so the next pass builds the
next line of each digit.

### `inx` / `cpx #5` / `bne .PrepareHud_HudRow`

Count five rows, then return.

### `rts`

Back to `Start`, which has already positioned the sprite and begun the frame
loop.

## The data flow

For `Score = $12` and `ScoreHi = $01`:

1. `HundredsOff = 6`, `TensOff = 6`, `OnesOff = 12` - the offsets of digits
   1, 1, and 2 in `Digits`.
2. Row 0: `HudPF0` gets `Rev4[%0010] << 4`, `HudLPF1` gets digit 1's row
   shifted high plus digit 2's row low, `HudRPF1` gets the three-block lives
   pattern, `HudColorRows` gets `$0E`.
3. `DrawHudLine` writes each array byte to the playfield at the right moment:
   `PF0` and the left `PF1` first, then the right `PF1` after the delay.

The result is "112" on the left and three bars on the right. `[Stella §5.0]`

## Reused lines

The frame skeleton, `SetObjectXPos`, the HUD loop, `DrawHudLine`, the ship
kernel, `Digits`, `Times6`, `Rev4`, `LivesBars`, and the variables are all
unchanged from Chapter 15. The full listing is in
[`examples/ch16/SimpleInvaders.asm`](examples/ch16/SimpleInvaders.asm).

## Cycle ledger

`PrepareHud` runs once in `Start`, before the frame loop begins, so its cycles
never compete with the kernel's 76-cycle budget. The frame is still 262
lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch16/`:

```sh
make
stella SimpleInvaders.bin
```

You should see "112" on the left and three lives bars on the right, in white.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The HUD shows "112" with the lives bars.
3. The routine matches `SimpleInvaders.asm` line for line, except the score
   values are set by hand.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The HUD pipeline | Extract, build, draw |
| Game-exact order | Hundreds, then tens, then ones |
| `DigitColor` | The HUD color from the tens digit |
| The full routine | `PrepareHud` verbatim |

## Exercises

1. Change `Score` to `$00` and `ScoreHi` to `$00`. What does the HUD show?
2. Change the tens digit's color byte in `Digits` to `$46` and rebuild. What
   color is the whole HUD?
3. Swap the hundreds and ones extraction blocks. Does the HUD change? Why
   not?
4. Trace, on paper, the values of the three offsets across the five rows.
5. Predict what the next chapters must add to make the score change during
   play.

## Next

[Chapter 17 - The Playfield Bands](chapter-17-playfield-bands.md)

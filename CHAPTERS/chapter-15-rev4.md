# Chapter 15 - Rev4

> **Before you start:** [Chapter 14 - The Digits Table](chapter-14-digits-table.md)
>
> **Goal:** draw the hundreds digit with `PF0`, and learn why it needs its own
> bit-reversal table.

## What you'll build

The HUD now shows "112" - the hundreds digit "1" appears through `PF0`, the
tens and ones through `PF1`. The hundreds digit passes through `Rev4`, a
sixteen-entry table that reverses the four-bit pattern.

The complete source is in
[`examples/ch15/SimpleInvaders.asm`](examples/ch15/SimpleInvaders.asm).

## New idea: PF0's bits come out backwards

`PF0` is only four bits wide. `vcs.h` marks it `xxxx 0000`: the TIA uses bits
4 through 7 and ignores the low four. `[vcs.h]`

Those four bits are the first four pixels of the playfield - but they output
in reverse order. The TIA Hardware Notes are characteristically blunt about
why:

> If you've ever wondered why the Playfield bit order is so obscure, now you
> know. `[TIA Notes, "Polynomial Counters, what the heck is this?"]`

The playfield's serial shift register runs in the opposite direction to the
way the bits are written for `PF0`, so the leftmost pixel is bit 7, then 6, 5,
4. To draw a digit the right way round, the game reverses its four bits before
storing them. `[TIA p. 3]`

`Rev4` is that reversal, as a lookup table. Sixteen entries - every possible
four-bit value - each holding its own bits reversed:

| In | Out | In | Out |
|----|-----|----|-----|
| `%0000` | `%0000` | `%1000` | `%0001` |
| `%0001` | `%1000` | `%1001` | `%1001` |
| `%0010` | `%0100` | `%1010` | `%0101` |
| `%0011` | `%1100` | `%1011` | `%1101` |
| `%0100` | `%0010` | `%1100` | `%0011` |
| `%0101` | `%1010` | `%1101` | `%1011` |
| `%0110` | `%0110` | `%1110` | `%0111` |
| `%0111` | `%1110` | `%1111` | `%1111` |

`[TIA Notes, "Polynomial Counters, what the heck is this?"]`

A lookup table is cheaper than reversing bits with shifts - the 6502 has no
bit-reverse instruction, and a sixteen-byte table costs one indexed load.
`[6502 Card p. 1]`

## The code

The full listing is in
[`examples/ch15/SimpleInvaders.asm`](examples/ch15/SimpleInvaders.asm). Only
the new lines are shown here.

### In the variables

```asm
ScoreHi                        .byte
HundredsOff                    .byte
```

### In Start

```asm
    lda #$01
    sta ScoreHi
```

### In PrepareHud, after the ones extraction

```asm
    lda ScoreHi
    and #$0F
    tax
    lda Times6,X
    sta HundredsOff
```

### In PrepareHud, at the top of the row loop

```asm
    ldy HundredsOff
    lda Digits,Y
    tay
    lda Rev4,Y
    asl
    asl
    asl
    asl
    sta HudPF0+2,X
```

### In PrepareHud, at the bottom of the row loop

```asm
    inc HundredsOff
```

### In DATA

```asm
Rev4
    .byte %0000
    .byte %1000
    .byte %0100
    .byte %1100
    .byte %0010
    .byte %1010
    .byte %0110
    .byte %1110
    .byte %0001
    .byte %1001
    .byte %0101
    .byte %1101
    .byte %0011
    .byte %1011
    .byte %0111
    .byte %1111
```

## Line by line: the new lines

### `ScoreHi                        .byte`

The hundreds digit, one byte. Like `Score`, it holds BCD - but only the low
nibble is used, since the score stops at 999. `[6502 Card p. 1]`

### `HundredsOff                    .byte`

The hundreds digit's offset into the `Digits` table, like `TensOff` and
`OnesOff`.

### `lda #$01` / `sta ScoreHi`

Set the hundreds digit to 1, so the HUD shows "112".

### `lda ScoreHi` / `and #$0F` / `tax` / `lda Times6,X` / `sta HundredsOff`

Extract the hundreds digit and convert it to its table offset - the same
nibble extraction the tens and ones use. `[6502 Card p. 1]`

### `ldy HundredsOff` / `lda Digits,Y`

Load the hundreds digit's pattern for this row. `[6502 Card p. 1]`

### `tay`

Move the pattern into `Y` - it becomes the index into `Rev4`.

### `lda Rev4,Y`

Reverse the four bits through the table. `[6502 Card p. 1]`

### `asl` four times / `sta HudPF0+2,X`

Shift the reversed nibble into bits 4 through 7 - the bits `PF0` actually
uses - and store it into the row's `PF0` pattern. `[vcs.h]` `[Stella §5.0]`

### `inc HundredsOff`

Advance to the next digit row, matching the tens and ones counters.

### `Rev4`

The reversal table. Sixteen entries, one for every four-bit value, each with
the bits in reverse order. `[TIA Notes]`

## Why the reversal works

`PF0`'s four bits are the first four pixels of the line, scanned from bit 7
down to bit 4. A digit pattern like `%0111` - three pixels on, one off -
would draw backwards without the fix: pixel 7 first, then 6, 5, 4. `[TIA
p. 3]`

`Rev4` turns `%0111` into `%1110`, so the scan produces the pixels in the
intended left-to-right order. The digit "1" is `%0010` in the `Digits` table;
`Rev4[%0010]` is `%0100`, which the scan reads as one pixel in the right
place. `[TIA Notes]`

`PF1` and `PF2` need no such fix: their eight bits scan in the written order,
which is why Chapter 14's tens and ones digits worked without a table.

## Reused lines

Everything else is unchanged from Chapter 14: the frame skeleton, the HUD
loop, `DrawHudLine`, the tens and ones extraction, the lives fill, and the
kernel. The full listing is in
[`examples/ch15/SimpleInvaders.asm`](examples/ch15/SimpleInvaders.asm).

## Cycle ledger

`PrepareHud` runs once in `Start`; the kernel is untouched. The frame is still
262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch15/`:

```sh
make
stella SimpleInvaders.bin
```

You should see "112" on the left half of the HUD, and the lives bars on the
right.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The HUD shows "112" - the hundreds digit is not backwards.
3. The lives bars are unchanged.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `ScoreHi` | The hundreds digit, BCD |
| `PF0`'s four bits | Only bits 4-7 are used |
| Reverse scanning | PF0's bits output backwards |
| `Rev4` | A sixteen-entry bit-reversal table |
| Table over shifts | Why the game uses a lookup |

## Exercises

1. Change `ScoreHi` to `$09`. What does the HUD show?
2. Remove the `tay` and the `lda Rev4,Y` and use the pattern directly. What
   happens to the hundreds digit?
3. Look up `PF0` in `vcs.h`. Which bits are marked usable?
4. Explain why `PF1` needs no reversal table.
5. Write out `Rev4` for `%1010` by hand, and confirm it against the table.

## Next

[Chapter 16 - PrepareHud](chapter-16-preparehud.md)

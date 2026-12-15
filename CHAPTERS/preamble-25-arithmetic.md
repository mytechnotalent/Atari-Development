# Preamble 25 - Arithmetic

> **Before you start:** [Preamble 24 - Branches](preamble-24-branches.md)
>
> **Goal:** know the 6502's arithmetic - `ADC` and `SBC`, the carry and
> borrow, the counters, and the decimal mode that runs the score.

## What you'll learn

The 6502 has two arithmetic workhorses - add with carry, subtract with
borrow - and a family of counters. Its quirks are the book's tools: the
borrow is the inverted carry, and decimal mode turns the add into BCD.
`[6502 Card p. 1]` `[Leventhal pp. 3-91-3-93]`

There is no code to build in this preamble. Use the Chapter 29 ROM as a
reference while you read.

## ADC

```asm
    clc
    adc #3
```

`ADC` adds the operand *and the carry* to `A`. A clean add therefore
begins with `clc` - without it, a leftover carry silently adds one. The
game's shot spawn does exactly this: the ship's column plus 3, carry
cleared. `[6502 Card p. 1]`

## SBC

```asm
    sec
    sbc #PLAYER_ROW
```

`SBC` subtracts the operand *and the borrow*, and the borrow is the
inverse of the carry. A clean subtract therefore begins with `sec` -
carry set, borrow clear. Every `sbc` in the book opens with `sec`, and the
one place a subtract intentionally borrows, the carry is deliberately not
cleared: the enemy type's modulo loop relies on it. `[6502 Card p. 1]`
`[Leventhal pp. 3-91-3-93]`

The borrow is also a free comparison. When `SBC` underflows, the carry
clears and the result wraps to a huge value - the mechanism behind the
kernel's one-sided window test, where a shot above the enemy produces a
borrow that the `cmp #8` rejects automatically. `[Leventhal pp. 3-91-3-93]`

## The counters

Six one-register counters round out the arithmetic: `INC` and `DEC` on
memory, `INX`, `INY`, `DEX`, `DEY` on the index registers. Every timer in
the game is a `dec` guarded by a branch; every movement is an `inc` or
`dec` of a coordinate. `[6502 Card p. 1]`

## Decimal mode

`SED` sets the `D` flag and `CLD` clears it. While it is set, `ADC` and
`SBC` work in BCD - `$09 + $01` is `$10`, not `$0A` - and the `Z` flag is
unreliable. `[6502 Card p. 1]`

The score is the game's only decimal arithmetic:

```asm
    sed
    clc
    lda Score
    adc #1
    sta Score
    lda ScoreHi
    adc #0
    sta ScoreHi
    cld
```

Two bytes, three digits, one increment - the carry ripples from the ones
through the tens and hundreds in decimal. The `cld` restores binary mode
before anything else runs. `[6502 Card p. 1]`

## Overflow

`ADC` and `SBC` also set the `V` flag - signed overflow. The game never
reads it, because all its arithmetic is unsigned: positions, rows, and
counters are plain bytes, and the two's complement values it stores are
never added. The unused flag is part of the design's honesty.
`[6502 Card p. 1]`

## Checkpoint

You can answer, without looking:

1. Why does a clean add begin with `clc`?
2. Why does a clean subtract begin with `sec`?
3. What does the borrow do in the kernel's window test?
4. Which instruction pair is the score's whole arithmetic?
5. Why does the game never read the `V` flag?

## Exercises

1. Add `$FF + $01` on paper, eight bits, with the carry - what is the
   result?
2. Trace the score add from `$99` - what is the result, and which bytes
   change?
3. Why does `SBC`'s borrow make "above the enemy" reject automatically?
4. Convert the modulo loop's borrow trick into words.
5. Which counters move the ship, the shot, the enemy, and the bomb?

## Next

[Preamble 26 - Logic](preamble-26-logic.md)

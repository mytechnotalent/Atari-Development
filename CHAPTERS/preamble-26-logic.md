# Preamble 26 - Logic

> **Before you start:** [Preamble 25 - Arithmetic](preamble-25-arithmetic.md)
>
> **Goal:** know the 6502's bit logic - `AND`, `ORA`, `EOR`, and `BIT` -
> the four tools behind every mask, merge, and toggle in the game.

## What you'll learn

The game's bits are manipulated with four instructions, each with one
precise job: `AND` picks bits out, `ORA` merges bits in, `EOR` toggles and
inverts, `BIT` tests without destroying. This preamble gives each its due.
`[6502 Card p. 1]` `[Leventhal Ch. 3]`

There is no code to build in this preamble. Use any chapter ROM as a
reference while you read.

## AND: the mask

```asm
    lda Random
    and #$70
```

`AND` keeps the bits that are 1 in both operands. `$70` is
`%01110000` - a mask that keeps the middle three bits and clears the rest.
The spawn's column extraction is one `and`. `[6502 Card p. 1]`

The same instruction doubles as a test: `and #FIRE_BIT` leaves the result
in the flags - zero means the bit was clear, which the following `beq`
reads. `[6502 Card p. 1]`

## ORA: the merge

```asm
    ora Input
    sta Input
```

`ORA` sets every bit that is 1 in either operand - merging fields into a
byte without touching the others. `ReadInput` builds its `Input` byte this
way: directions from the joysticks, fire from the buttons, combined by
`ora`. `[6502 Card p. 1]`

`ORA` is also the cheap "is either nonzero" test: `lda GameState / ora
Respawn / beq` - the ship shows only when both are zero, one instruction
instead of two tests. `[6502 Card p. 1]`

## EOR: toggle and invert

```asm
    eor #$FF
    adc #1
```

`EOR` toggles the bits that are 1 in the operand. With `$FF` it inverts
the whole byte - the first half of two's complement negation, the game's
direction bounces and distance absolutes. `[6502 Card p. 1]`

`EOR` is also the LFSR's heart: three `eor`s between the shifts mix the
register's bits into the feedback that the final `rol` slides home.
`[6502 Card p. 1]`

## BIT: the polite test

```asm
    lda #0
    bit INPT4
    bpl .ReadInput_Fire
```

`BIT` ANDs the operand with `A` for the `Z` flag, but also copies the
operand's bit 7 into `N` and bit 6 into `V` - a test that reaches the
high bits *without destroying the accumulator*. The button test needs
exactly that: read bit 7 of `INPT4` into `N`, keep `A` free for the fire
value. `[6502 Card p. 1]`

## The game's logic vocabulary

The four instructions appear about seventy times across the shipped code -
masks in the spawn, merges in the input, toggles in the bounces, the
polite test in the buttons. No other bit operations exist on the 6502;
these four are the entire vocabulary, and the game uses all of them.
`[6502 Card p. 1]`

## Checkpoint

You can answer, without looking:

1. Which instruction extracts a field, and how does a mask work?
2. Which instruction merges fields without disturbing others?
3. What does `eor #$FF` do, and what follows it in a negation?
4. Which flags does `BIT` set, and from what?
5. Why does the button test need `BIT` instead of `AND`?

## Exercises

1. Which mask would extract the low three bits of `Random`?
2. Rewrite the `GameState / Respawn` test without `ora` and count the
   instructions.
3. Which `eor` in the game toggles one flag bit, and where?
4. Trace the LFSR's three `eor`s on the value `$D4`.
5. Why is `A` loaded with zero before the `bit INPT4`?

## Next

[Preamble 27 - Shifts and Rotates](preamble-27-shifts-and-rotates.md)

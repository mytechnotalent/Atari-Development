# Preamble 27 - Shifts and Rotates

> **Before you start:** [Preamble 26 - Logic](preamble-26-logic.md)
>
> **Goal:** know the 6502's four bit-movers - `ASL`, `LSR`, `ROL`, `ROR` -
> and the game's three shift-powered tricks.

## What you'll learn

The 6502 has no multiply instruction. Shifts are multiplication and
division by powers of two, and rotates are the carry's doorway. This
preamble covers the four instructions and the game's multiplication, its
bit extractions, and its random generator. `[6502 Card p. 1]`

There is no code to build in this preamble. Use the Chapter 26 and 27 ROMs
as references while you read.

## ASL and LSR

```asm
    asl
    lsr
```

`ASL` shifts every bit left: bit 7 exits into the carry, a 0 enters bit 0.
One left shift doubles the value. `LSR` shifts right: bit 0 exits into the
carry, a 0 enters bit 7 - halving the unsigned value. `[6502 Card p. 1]`

The game's multiplication by nine is nothing but this:

```asm
    lda EnemyType
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
```

Three shifts multiply by eight, with `rol` catching the overflow into the
high byte; one more add makes nine. Eight instructions replace a multiply
the CPU does not have. `[6502 Card p. 1]`

## ROL and ROR

```asm
    rol Random
```

`ROL` rotates left *through the carry*: the carry enters bit 0, bit 7
exits into the carry - a nine-bit loop. `ROR` is the mirror. `[6502 Card
p. 1]`

The LFSR's last instruction is the entire point of the rotate: the
feedback bit computed by the shifts and `eor`s sits in the carry, and
`rol` slides it into bit 0 while everything else moves up - the generator
steps. `[6502 Card p. 1]`

## Shifts as extraction

A right shift moves a field down to bit 0 where a mask can reach it:

```asm
    lda Random
    lsr
    lsr
    lsr
    and #3
```

Three shifts bring bits 4-3 down to 1-0, and the mask keeps two bits - an
index of 0 through 3 into the direction table. The spawn's direction pick
is three shifts and a mask. `[6502 Card p. 1]`

And a left shift moves a field *up*: `ReadInput`'s four `asl`s carry the
second joystick's nibble into the high nibble before the merge. `[6502
Card p. 1]`

## Shifts as the digit math

The HUD's digit lookup multiplies by six - five pattern rows plus a color -
and `Times6` precomputes the multiples so the code does not shift at all.
The shifts behind that table are the book's own hand arithmetic: a digit's
row offset is its value times six, and six is shift-plus-shift. `[6502
Card p. 1]`

## The game's shift vocabulary

The shipped code uses `ASL`, `LSR`, and `ROL` - never `ROR`, because
nothing needs a rightward rotate. Three instructions, three jobs:
multiplication, extraction, and the generator. `[6502 Card p. 1]`

## Checkpoint

You can answer, without looking:

1. What does one `ASL` do to a value, and where does bit 7 go?
2. What does `LSR` do, and where does bit 0 go?
3. How does `ROL` differ from `ASL`?
4. Which game routine multiplies by eight with shifts?
5. Why does the game never use `ROR`?

## Exercises

1. Multiply `%00001001` by eight on paper with three shifts.
2. Which shift extracts a bit into the carry for a branch to read?
3. Trace the LFSR's feedback path: which instruction last writes the
   carry before the `rol`?
4. Why does `ReadInput` shift the joystick nibble before the merge?
5. Rewrite the direction pick with one shift fewer - what changes?

## Next

[Preamble 28 - Indexed Addressing](preamble-28-indexed-addressing.md)

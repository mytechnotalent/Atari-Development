# Preamble 29 - Tables

> **Before you start:** [Preamble 28 - Indexed Addressing](preamble-28-indexed-addressing.md)
>
> **Goal:** know the 2600's favorite data structure - the lookup table -
> and the three table families the game's data is made of.

## What you'll learn

Without a multiply and without spare cycles, the 2600 programmer
precomputes. A lookup table is the answer: do the math once at assembly
time, store the answers, and index them at run time. The game's entire
data section is tables. `[Leventhal Ch. 5]`

There is no code to build in this preamble. Use the Chapter 36 ROM as a
reference while you read.

## The idea

```asm
Times6
    .byte 0, 6, 12, 18, 24
```

The five multiples of six, written down once. The HUD's digit lookup
multiplies by six *without a multiply*: the digit value becomes an index,
and the table answers. One indexed load replaces a multiply the CPU does
not have. `[Leventhal Ch. 5]`

Every table is a trade: ROM bytes for CPU cycles. The game spends its
1,254 free bytes exactly this way. `[Stella §3.0]`

## The game's table families

Three shapes cover the whole data section:

**Byte tables** - one answer per index. `Times6` (the multiples of six),
`Rev4` (the bit reversals), `LivesBars` (the lives patterns),
`EnemyDXTable` (the four directions). `[6502 Card p. 1]`

**Record tables** - several bytes per entry, a stride to skip. The digits
are six bytes each - five rows and a color - so digit 4 lives at offset
24, and `Times6` supplies that offset. The 84 enemy types are nine bytes
each - eight rows and a color - reached by the times-nine arithmetic.
`[6502 Card p. 1]`

**Pointer tables** - addresses instead of values. `LevelPtrLo` and
`LevelPtrHi` hold the level table's address for `BuildPlayfield`'s
indirect reads. `[6502 Card p. 1]`

## Reading a record

A record table needs the stride arithmetic the book has now covered
twice. For the digits:

```asm
    lda Times6,X
    sta OnesOff
```

`Times6[X]` is the offset of digit X's first byte. For the enemy types,
the stride is nine, and the multiplication is the shift-and-add of
`SelectSprites`. Same shape, two sizes. `[6502 Card p. 1]`

## Tables in ROM vs RAM

The game keeps both kinds. The constant tables - digits, sprites, bands -
live in ROM, because they never change. The *working* tables - the HUD's
expanded patterns, the band arrays - live in RAM, because `PrepareHud`
and `BuildPlayfield` rewrite them every frame from the score and the
level. The split is the difference between data and state. `[Stella
§3.0]`

## The audit

A table nobody reads is dead weight in a 4K cartridge. The game's audit
names every table's reader - Chapter 36 lists them - and the one
anomaly, the dead load in `PrepareHud`, is documented rather than
silently removed. A table with no reader has no alibi. `[Stella §3.0]`

## Checkpoint

You can answer, without looking:

1. What does a lookup table trade, and for what?
2. Which three table shapes does the game use?
3. What stride do the digits use, and what supplies it?
4. Why do some tables live in RAM?
5. What is the game's one documented dead load?

## Exercises

1. Which offset does `Times6` hold for digit 7, and which bytes does it
   reach?
2. Why does `Rev4` exist as a table instead of shifting in code?
3. Design a table for the enemy types' colors alone - how many bytes?
4. Which table would move to RAM if the game had a second level layout?
5. Trace `lda (PfPtr),Y` through the background header byte and one band
   record's five bytes.

## Next

[Preamble 30 - Macros](preamble-30-macros.md)

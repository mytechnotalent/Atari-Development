# Preamble 15 - Playfield Basics

> **Before you start:** [Preamble 14 - Color](preamble-14-color.md)
>
> **Goal:** know the playfield - its three pattern registers, its 20 bits,
> and the CTRLPF switches that shape it.

## What you'll learn

The playfield is the 2600's background object: 20 bits of pattern drawn
under everything else, written through three registers and controlled by
one. This preamble covers the machinery the HUD and the bands are built
from. `[Stella §5.0]` `[TIA p. 3]`

There is no code to build in this preamble. Use the Chapter 3 ROM as a
reference while you read.

## The three registers

The 20-bit pattern is written through three registers: `[Stella §5.0]`

| Register | Bits | Position |
|----------|------|----------|
| `PF0` | 4 | the left edge |
| `PF1` | 8 | the middle |
| `PF2` | 8 | the right |

Together they span the left half of the screen. The right half is not a
second pattern - the TIA either duplicates or reflects the left, chosen by
`CTRLPF` bit 0. `[Stella §5.0]` `[TIA pp. 3-4]`

A set bit draws the playfield's color - `COLUPF` - and a clear bit shows
the background. `[Stella §4.0]`

## CTRLPF's switches

`CTRLPF` at `$0A` packs five controls: `[Stella §5.0, §9.0, §6.2]`

| Bit | Name | The game's use |
|-----|------|----------------|
| 0 | reflect | off for the play area: full-width bands |
| 1 | score mode | the HUD's trick: each half takes its own player's color |
| 2 | priority | playfield in front of players; the game leaves players in front |
| 4-5 | ball size | unused - the game has no ball |

Bit 1 is the book's favorite: in score mode the left half of the playfield
takes `COLUP0` and the right half `COLUP1`, which is how the HUD draws the
score and the lives in two colors through one pattern write. `[Stella
§9.0]` `[TIA p. 10]`

## Writing a pattern

```asm
    lda #%11111111
    sta PF1
```

One store paints eight pixels. The kernel changes the pattern per band, and
`DrawHudLine` changes it mid-scanline to place the score and the lives on
one HUD row - timed writes, the playfield's whole discipline. `[Stella
§5.0]`

## PF0's quirk

`PF0` uses only its high four bits: `%10000000` lights the *leftmost*
playfield pixel, not the rightmost. The playfield's bits are scanned in
the opposite order from the players' - the reason the book's hundreds
digit needs its own bit-reversal table, `Rev4`. `[TIA pp. 3-4]`
`[Stella §5.0]`

## Checkpoint

You can answer, without looking:

1. How many bits is the playfield, and through which registers?
2. What does CTRLPF bit 0 choose for the right half?
3. What does score mode do, and which bit enables it?
4. Why does `PF0` behave differently from `PF1` and `PF2`?
5. Which register colors the playfield?

## Exercises

1. In the Chapter 3 ROM, change `PF1` to `%11110000` and note the left
   half.
2. Turn on reflect and describe the right half's change.
3. Which `CTRLPF` value gives the game its full-width bands?
4. Draw the pattern `%1010` in `PF0` - which pixels light?
5. Why do the HUD's digits need score mode rather than two playfields?

## Next

[Preamble 16 - Player Basics](preamble-16-player-basics.md)

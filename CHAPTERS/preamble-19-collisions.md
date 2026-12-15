# Preamble 19 - Collisions

> **Before you start:** [Preamble 18 - Horizontal Positioning](preamble-18-horizontal-positioning.md)
>
> **Goal:** know the TIA's fifteen collision latches, how they are read,
> and why the game tests coordinates instead.

## What you'll learn

The TIA watches every pair of its objects and latches any overlap - free
hardware collision detection. This preamble covers the latches and the
game's decision to ignore them. `[Stella §10.0]` `[TIA p. 8]`

There is no code to build in this preamble. Use the Chapter 29 ROM as a
reference while you read.

## The fifteen latches

Fifteen pairs are watched, reported two at a time on bits D6 and D7 of
eight read registers: `[Stella §10.0]`

| Register | Reports |
|----------|---------|
| `CXM0P` | missile 0 with each player |
| `CXM1P` | missile 1 with each player |
| `CXP0FB` | player 0 with playfield and ball |
| `CXP1FB` | player 1 with playfield and ball |
| `CXM0FB` | missile 0 with playfield and ball |
| `CXM1FB` | missile 1 with playfield and ball |
| `CXBLPF` | ball with playfield |
| `CXPPMM` | player 0 with player 1, missile 0 with missile 1 |

A latch sets when the two objects' pixels overlap and stays set until
cleared - collisions are remembered, not momentary. `CXCLR` clears them
all. `[Stella §10.0]`

Reading a latch clears only that pair's bits, which is why the book's
register map notes both the pair and the bit. `[Stella §10.0]`

## The game's choice

The game reads none of the latches. The shot's kill and the bomb's kill
are coordinate tests:

```asm
    lda ShotX
    sec
    sbc EnemyX
    bcs .CheckEnemyHit_Pos
    eor #$FF
    adc #1
.CheckEnemyHit_Pos
    cmp #10
    bcs .CheckEnemyHit_No
```

The absolute horizontal distance, compared against a ten-pixel window -
then the same shape of test vertically. `[6502 Card p. 1]`

Why refuse the hardware? The coordinate test gives the game what the
latches cannot: a *tolerance*. The latches fire on any overlap, even a
single corner pixel; the game's ten-by-eight window is a designer's choice
about what a hit should feel like. The latches would also need clearing
discipline every frame, and the game already knows both objects'
positions - the subtraction is six instructions. `[Stella §10.0]`

## What the latches remain good for

The hardware detection is not obsolete - it is unused *here*. Games that
do not track coordinates, or that need pixel-exact contact, read the
latches instead. The book keeps them in the register map precisely so the
choice reads as a choice. `[Stella §10.0]`

## Checkpoint

You can answer, without looking:

1. How many collision pairs does the TIA watch?
2. Which register reports the shot touching the enemy, on which bit?
3. Do the latches clear themselves?
4. Why does the game prefer coordinate tests?
5. What is the game's hit window, in pixels?

## Exercises

1. Which latch pair would report the bomb touching the ship?
2. Add `sta CXCLR` to the game's vertical blank - what would it be for?
3. Compare the game's ten-pixel window with a latch's pixel-exactness:
   which is kinder to the player?
4. Why is the game's vertical test one-sided?
5. Trace `CheckEnemyHit` on paper for a shot two pixels left of the enemy.

## Next

[Preamble 20 - Sound](preamble-20-sound.md)

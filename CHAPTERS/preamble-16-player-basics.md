# Preamble 16 - Player Basics

> **Before you start:** [Preamble 15 - Playfield Basics](preamble-15-playfield-basics.md)
>
> **Goal:** know the player objects - `GRP0` and `GRP1` - how their eight
> bits become eight pixels, and how color, size, and copies shape them.

## What you'll learn

The players are the 2600's real sprites: two of them, each an eight-bit
register scanned across the screen. The ship, the enemy, and every blast
frame in the game are players. `[Stella §6.3]`

There is no code to build in this preamble. Use the Chapter 5 ROM as a
reference while you read.

## The eight bits

A player is drawn from one byte: `GRP0` for player 0, `GRP1` for player 1.
The TIA scans the byte D7 through D0 as the beam passes - a set bit draws
the player's color, a clear bit the background:

```asm
    lda #%11110000
    sta GRP0
```

Eight pixels wide, four lit, in `COLUP0`'s color. `[Stella §6.3]`

The book's sprites are eight *rows* of such bytes, stored in ROM and
written one row per kernel pass - the 8-by-8 sprite format of
[Appendix 07](appendix-07-sprite-format.md).

## The register pairs

Each player has a register pair:

| Pair | What it does |
|------|--------------|
| `GRP0` + `COLUP0` | player 0's pattern and color |
| `GRP1` + `COLUP1` | player 1's pattern and color |

The colors also paint the matching missiles - `COLUP0` colors missile 0 -
which is why the gold ship gets a gold shot for free. `[Stella §4.0]`

## The GRP1 copy trick

The two graphics registers are double-buffered: writing `GRP1` copies the
new player 0 byte into the *old* player 0 register, and writing `GRP0`
does the reverse. That coupling is the engine behind vertical delay -
`VDELP0` draws from the old register instead of the new one, shifting the
sprite one line. `[TIA pp. 7-8]` `[Stella §6.3]`

The shipped game never uses the delay - it writes `GRP1` every row for the
enemy anyway, which keeps the pair fresh. The book taught the mechanism
in Chapter 10 and retired it in Chapter 32.

## NUSIZ's copies and sizes

`NUSIZ0` and `NUSIZ1` reshape their players: bits 0-2 select 1, 2, or 3
copies at close or medium spacing, and the size bits stretch each copy to
16 or 32 pixels. The game keeps single copies - the ship and the enemy are
individuals - and uses `NUSIZ`'s other field, bits 4-5, to make its
missiles two pixels wide. `[TIA pp. 6-7]` `[Stella §6.1, §6.3]`

## The player's place in the picture

The TIA draws players *above* the playfield by default - the normal
priority - so the ship and enemy float over the bands. `CTRLPF` bit 2 can
invert that, and the game leaves it alone. `[Stella §9.0]`

## Checkpoint

You can answer, without looking:

1. Which direction does the TIA scan a player byte?
2. What colors a player, and what else shares that color?
3. What does writing `GRP1` do to player 0?
4. Which `NUSIZ` bits make copies, and which make missiles wider?
5. Why is the shot gold without any separate color write?

## Exercises

1. In the Chapter 5 ROM, change the pattern to `%10000001` - which pixels
   light?
2. Set `NUSIZ0` to `%00000011` and count the ships.
3. Explain why the enemy and the bomb share one color.
4. Which register write would shift the ship down one line with vertical
   delay?
5. Draw the ship's second art row from `PlayerShip` and name its set bits.

## Next

[Preamble 17 - Missiles and the Ball](preamble-17-missiles-and-the-ball.md)

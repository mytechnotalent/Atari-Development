# Preamble 14 - Color

> **Before you start:** [Preamble 13 - Stella](preamble-13-stella.md)
>
> **Goal:** know the TIA's color byte - 16 hues, 8 luminances, 128 colors -
> and the four registers that spend it.

## What you'll learn

Every color on the 2600 is one byte, and the byte is two fields: a hue and
a luminance. This preamble decodes that byte and maps the four color
registers to the objects they paint. The full palette lives in
[Appendix 05](appendix-05-ntsc-palette.md). `[TIA p. 11]` `[Stella §4.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The byte

```text
D7 D6 D5 D4   hue        16 phases around the color wheel
D3 D2 D1      luminance  8 brightness levels
D0            ignored
```

Four hue bits and three luminance bits - and a discarded bit 0 - make 128
colors. `[TIA p. 11]`

Two hue facts anchor the wheel. Hue 0 is gray - no color, just the
luminance. Hue 1 is gold: its phase matches the color burst itself, the
television's reference. Hues 2 through 15 walk the wheel from there, and
the Stella guide names the pairs: 2-3 orange, 4-5 pink-purple, 6-7
purple-blue, 8-9 blue, 10-11 turquoise-green blue, 12-13 green-yellow
green, 14-15 orange green. `[Stella §4.0]`

The luminance bits set the brightness: 0 is black for any hue, 14 is
bright. The game's palette respects both ends - no luminance 0 anywhere,
because black against the black field is invisible. `[TIA p. 11]`

## The four registers

One register colors each family of objects: `[Stella §4.0]`

| Register | Colors |
|----------|--------|
| `COLUP0` | player 0 and missile 0 |
| `COLUP1` | player 1 and missile 1 |
| `COLUPF` | the playfield and the ball |
| `COLUBK` | the background |

Two consequences shape the game. The shot is gold because it rides
`COLUP0` with the ship - no separate color write exists. And the HUD's
digits share `COLUPF` with the playfield bands, which is why the kernel
writes `COLUPF` per region: one register, several owners, each on its own
scanlines. `[Stella §4.0]`

## Writing a color

```asm
    lda #$84
    sta COLUBK
```

Two bytes, three cycles - the fastest possible change to the whole
background. Colors are set in the blank and overscan freely, and in the
kernel only at the exact scanline the beam needs them. `[6502 Card p. 1]`

## The game's palette

| Byte | Hue | Luminance | Used for |
|-----:|----:|----------:|----------|
| `$00` | 0 | 0 | the background |
| `$0E` | 0 | 14 | digits and blast frames |
| `$1E` | 1 | 14 | the ship, gold |
| `$46` | 4 | 6 | the second blast frames |
| `$02-$CE` | 0, 2-12 | even | the 84 enemy types |

`[TIA p. 11]`

## Checkpoint

You can answer, without looking:

1. Which bits of a color byte are the hue, and which the luminance?
2. How many colors exist, and why is bit 0 ignored?
3. What is hue 1, and why does it matter?
4. Which register colors the shot, and why?
5. Why is there no luminance 0 in the game's palette?

## Exercises

1. Decode `$C8`: hue, luminance, and the Stella guide's name.
2. Which register must change to recolor the lives bars? The digits?
3. Why can the HUD digits and the playfield share `COLUPF` safely?
4. Design an enemy color the game's rules would accept, then reject.
5. Change `COLUBK` in the Chapter 1 ROM to `$0E` and describe the result.

## Next

[Preamble 15 - Playfield Basics](preamble-15-playfield-basics.md)

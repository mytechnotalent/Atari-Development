# Appendix 05 - The NTSC Palette

> **Part of:** the appendices, after [Appendix 04](appendix-04-riot-register-map.md).
>
> **Purpose:** the 128-color palette and the game's own slice of it.

## The encoding

A color byte is seven bits in two fields:

```text
D6-D4   hue        16 phases around the color wheel
D3-D1   luminance  8 brightness levels
D0      ignored
```

Four hue bits times three luminance bits - bit 0 ignored - is 128 colors.
`[TIA p. 11]` `[Stella §4.0]`

Hue 0 is no color - gray, with the luminance setting the shade. Hue 1 is
gold: its phase equals the color burst, so it is the reference hue. Hues 2
through 15 walk the wheel from there. `[TIA p. 11]`

## The game's palette

Every color the game draws, by byte:

| Byte | Hue | Luminance | Used for |
|-----:|----:|----------:|----------|
| `$00` | 0 | 0 | the background - black |
| `$0E` | 0 | 14 | the digits, the blast frames - near-white |
| `$1E` | 1 | 14 | the ship - gold |
| `$46` | 4 | 6 | the second blast frames |
| `$02-$CE` | 0, 2-12 | 2, 4, ... 14 | the 84 enemy types |

`[TIA p. 11]`

The Stella guide names the hues in pairs: 0 grey, 1 gold, 2-3 orange, 4-5
pink-purple, 6-7 purple-blue, 8-9 blue, 10-11 turquoise-green blue, 12-13
green-yellow green, 14-15 orange green. So `$46` is the hue-4 pair - the
book's early chapters called it "red" for short; the guide's own word is
pink-purple. `[Stella §4.0]`

The enemy set is the palette's largest claim. Twelve hues - 0 and 2 through
12 - each in seven luminances - 2, 4, 6, 8, 10, 12, 14 - gives the 84 even
codes from `$02` to `$CE`. Three rules shape it: no hue 1, because gold
belongs to the player; no hues 13 through 15, left unused; no luminance 0,
because black is invisible against the black field. `[TIA p. 11]`

## Who colors what

The TIA routes color by object, not by drawing call:

| Register | Colors |
|----------|--------|
| `COLUP0` | the ship and the shot |
| `COLUP1` | the enemy and the bomb |
| `COLUPF` | the playfield bands and the HUD |
| `COLUBK` | the background |

`[Stella §4.0]`

Two consequences shape the game. The shot is gold because it rides the
ship's color register - no separate write needed. And the HUD's digits
share `COLUPF` with the bands, which is why `DrawHudLine` and the band
machine each own `COLUPF` for their own scanlines: every color write in the
game is a timed store, one per object per region. `[Stella §4.0]`

## Reading a color byte

Worked backward, any byte in the game's palette decodes as:

```text
$46  ->  hue 4, luminance 6, bit 0 clear  ->  a mid-bright hue-4 pink-purple
$1E  ->  hue 1, luminance 14             ->  bright gold
$C8  ->  hue 12, luminance 8             ->  mid-bright hue-12 green
```

Hue 0 with luminance 14 is the gray-white of the digits - the same gray the
explosion frames wear, which is why a blast reads as "white flash" without
any special code. `[TIA p. 11]`

## Next

[Appendix 06 - Timing Tables](appendix-06-timing-tables.md)

# Appendix 07 - The Sprite Format

> **Part of:** the appendices, after [Appendix 06](appendix-06-timing-tables.md).
>
> **Purpose:** the 9-byte sprite record every graphic in the game wears.

## The record

Every sprite in the game is nine bytes:

```text
byte 0-7   the eight art rows, top to bottom
byte 8     the color
```

Eight art rows, each a byte: bit 7 is the leftmost pixel, bit 0 the
rightmost - the TIA scans a player register D7 through D0. A set bit draws
the player's color; a clear bit shows the background. `[Stella §6.3]`

The color rides in the record's ninth byte, so `SelectSprites` can read the
art and its color through one pointer:

```asm
    ldy #8
    lda (PlayerGfxPtr),Y
    sta PlayerColor
```

`[6502 Card p. 1]`

## The game's records

| Record | Art | Color |
|--------|-----|-------|
| `BlankSprite` | eight zero rows | `$00` |
| `PlayerShip` | the ship | `$1E` gold |
| `PlayerBlast1` | the small flash | `$0E` |
| `PlayerBlast2` | the big flash | `$46` |
| `EnemyShip0`-`83` | twelve shapes | `$02`-`$CE` |
| `EnemyBlast1` | the small flash | `$0E` |
| `EnemyBlast2` | the big flash | `$46` |

The blasts are shared art: the player's and enemy's explosion frames are
the same nine bytes, because the two flash shapes read the same in either
color. The 84 enemy records are twelve shapes in seven luminances, back to
back in ROM - the address of any record is `EnemyShip0 + EnemyType * 9`.
`[Stella §6.3]`

## Drawing a record

The kernel never sees the record as a whole. It reads one row per pass:

```asm
    lda Row
    sec
    sbc #PLAYER_ROW
    cmp #8
    bcs .VisibleFrame_NoPlayer
    tay
    lda (PlayerGfxPtr),Y
    sta CurGRP0
.VisibleFrame_NoPlayer
```

The row counter minus the sprite's home row gives the index 0 through 7
inside the record - the window test of Chapter 19 - and the write happens on
the row's second scanline. Outside the window the register is zero, which
is why sprites do not repeat down the screen. `[6502 Card p. 1]`

## The missile "sprites"

The shot and the bomb have no records. A missile is a one-bit enable,
`ENAM0` or `ENAM1`, two pixels wide through `NUSIZ` bits D4 and D5, colored
by its player's register. Their "art" is the single row where the kernel's
`cpx ShotY` or `cpx BombY` sets the enable - a one-line record written in
code instead of data. `[Stella §6.1]`

## Adding a sprite

To add a graphic to the game:

1. Write the nine bytes under a new label.
2. Point a `GfxPtr` at it - or extend the type table by nine.
3. Leave the kernel alone.

The kernel's contract - a pointer to nine bytes - is the whole sprite
system. `[Stella §6.3]`

## Next

[Appendix 08 - The Playfield Format](appendix-08-playfield-format.md)

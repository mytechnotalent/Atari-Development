# Appendix 08 - The Playfield Format

> **Part of:** the appendices, after [Appendix 07](appendix-07-sprite-format.md).
>
> **Purpose:** how a 22-byte table becomes 81 rows of picture.

## The table header

A playfield table opens with one header byte: the background color. The
game stores it first so the background travels with the rest of the level
data instead of living in a separate variable or immediate.

```text
byte 0   background color (COLUBK)
```

`BuildPlayfield` loads this byte into the RAM variable `BackgroundColor`
before reading any band records. `[Stella §4.0, §5.0]`

## The band record

After the header, each playfield band is five bytes in ROM:

```text
byte 0   the row count
byte 1   PF0, the left nibble
byte 2   PF1, the middle byte
byte 3   PF2, the right byte
byte 4   COLUPF, the band's color
```

`[Stella §5.0]`

## The level table

The game's one level is 22 bytes: one background byte, four five-byte band
records, and a terminator. It is page-aligned at `$FB00`:

```asm
PlayfieldData
    .byte $00
    .byte 73, %00000000, %00000000, %00000000, $00
    .byte 2,  %00000000, %00011000, %00100100, $32
    .byte 2,  %11110000, %11111111, %11111111, $C8
    .byte 4,  %11110000, %11111111, %11111111, $00
    .byte 0
```

The header byte is `$00` - black. The four band records follow:

| Rows | PF0 | PF1 | PF2 | Color | What it draws |
|-----:|-----|-----|-----|-------|---------------|
| 73 | `%00000000` | `%00000000` | `%00000000` | `$00` | no pattern |
| 2 | `%00000000` | `%00011000` | `%00100100` | `$32` | thin orange band |
| 2 | `%11110000` | `%11111111` | `%11111111` | `$C8` | full green band |
| 4 | `%11110000` | `%11111111` | `%11111111` | `$00` | full black band |
| 0 | - | - | - | - | the terminator |

The row counts sum to 81 - the whole play area. The four records draw the
shipped playfield bands, and the kernel's band machine walks all five
records it was built around. The terminator byte is how the table ends;
`BuildPlayfield` reads the background header first, then reads records until
it sees zero. `[Stella §5.0]`

The `align $100` before the table keeps it on a page boundary, so the
pointer's `(PfPtr),Y` reads never cross a page - the build routine's one
timing insurance. `[6502 Card p. 1]`

## From ROM to RAM

`BuildPlayfield` reads the first byte into `BackgroundColor`, advances the
offset with `iny`, then expands the compact records into five parallel
arrays:

```text
BandLen    row counts        BandPF0    left nibbles
BandPF1    middle bytes      BandPF2    right bytes
BandCPF    colors
```

The kernel indexes all five with one `BandIndex` - a row's band is one load
per array. The terminator becomes a final all-zero record, so the kernel's
band machine can always read one band ahead without running off the table.
`[Stella §5.0]`

## The 20-bit pattern

The playfield is 20 bits wide: PF0's four, PF1's eight, PF2's eight. On a
reflected scanline the left half is the pattern itself; the right half is
its mirror - `CTRLPF` D0 - or its duplicate. The game turns reflection off
for the play area. A band with `%1111` in PF0 and `%11111111` in PF1 and
PF2 fills the width; the shipped bands combine blank, sparse, and full
patterns to draw the playfield. `[Stella §5.0]`

## Who writes the registers

| Writer | When |
|--------|------|
| `VerticalBlank` | band 0 before the picture, and the background color |
| `VisibleFrame` | the background color at the start of the picture |
| `DrawHudLine` | the HUD's digit patterns |
| The kernel's band write | bands 1 through 4, on their first rows |

VerticalBlank and VisibleFrame share `COLUBK` through `BackgroundColor`.
The remaining writers share the three playfield registers, each owning its
own scanlines - the playfield's register economy in one sentence.
`[Stella §5.0]`

## Adding a band

To change the field:

1. Change the first byte of `PlayfieldData` to change the background color.
2. Change a row count or a pattern in `PlayfieldData` - keep the row counts
   totaling 81.
3. Rebuild.

`BuildPlayfield` and the kernel need nothing. The band machine's contract -
background header, five arrays, one index - is the whole playfield system.
`[Stella §5.0]`

## Adding another playfield

The shipped ROM has one playfield table and one pointer entry. To add a
second level without touching `BuildPlayfield` or the kernel:

1. Add a second table with the same format: background header, band records
   whose row counts total 81, and a zero terminator. Put an `align $100`
   before it so its pointer reads stay on one page.
2. Add its pointer bytes to `LevelPtrLo` and `LevelPtrHi` at the same index.
3. Select the level with `Level`. For a startup level, load the index instead
   of zeroing `Level` in `Initialize`. To switch during play, write `Level`
   in `UpdateGame` and call `BuildPlayfield`; the next frame's `VerticalBlank`
   and `VisibleFrame` reset the band machine and draw the new table.
4. Rebuild.

The stub additions - not present in the shipped game - look like this:

```asm
LevelPtrLo
    .byte <PlayfieldData
    .byte <PlayfieldData1
LevelPtrHi
    .byte >PlayfieldData
    .byte >PlayfieldData1

    align $100
PlayfieldData1
    .byte $00
    .byte 81, %00000000, %00000000, %00000000, $00
    .byte 0
```

`PlayfieldData1` is one blank band for the whole screen; split its 81 rows
into more bands as needed. Keep the band record count within `PLAYFIELD_BANDS`
(6) and the terminator zero. `BuildPlayfield` and the kernel need no changes.
`[Stella §5.0]`

## Next

[Appendix 09 - Sound Recipes](appendix-09-sound-recipes.md)

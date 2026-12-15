# Chapter 17 - The Playfield Bands

> **Before you start:** [Chapter 16 - PrepareHud](chapter-16-preparehud.md)
>
> **Goal:** replace the hardcoded stripe with the game's data-driven playfield:
> bands of pattern and color, loaded through a level pointer.

## What you'll build

The stripe is no longer a hardcoded `%11111111`. It now comes from the game's
`PlayfieldData` - a background-color header byte, then a list of bands, each
with a row count, three patterns, and a color - loaded into RAM by
`BuildPlayfield` through a level pointer table.

The complete source is in
[`examples/ch17/SimpleInvaders.asm`](examples/ch17/SimpleInvaders.asm).

## New idea: the playfield is a list, not a constant

The finished game draws a different playfield at the top, middle, and bottom
of the screen. Hardcoding each row would waste the kernel's 76 cycles. Instead
the game stores the playfield as **bands**: rows grouped into runs that share
one pattern and one color. `[Stella §5.0]`

The table opens with one header byte:

| Byte | Meaning |
|------|---------|
| 0 | Background color (`COLUBK`) |

Each band is five bytes:

| Byte | Meaning |
|------|---------|
| 1 | Row count |
| 2 | `PF0` pattern |
| 3 | `PF1` pattern |
| 4 | `PF2` pattern |
| 5 | `COLUPF` color |

A zero row count ends the list. The game's data:

```asm
PlayfieldData
    .byte $84
    .byte 73, %00000000, %00000000, %00000000, $00
    .byte 2,  %00000000, %00011000, %00100100, $32
    .byte 2,  %11110000, %11111111, %11111111, $C8
    .byte 4,  %11110000, %11111111, %11111111, $00
    .byte 0
```

The first byte is the background color, `$84` (blue). Four bands follow:
73 rows of background, 2 rows of a thin pattern in orange, 2 rows of a full
pattern in green, 4 rows of the full pattern in black, then the terminator.
`[Stella §5.0]`

The level pointer table lets later levels use different playfields:

```asm
LevelPtrLo
    .byte <PlayfieldData
LevelPtrHi
    .byte >PlayfieldData
```

The shipped game has one entry. Appendix 08 gives the steps and a stub for
adding a second playfield table and its pointer byte.

The `align $100` directive pads the data to the next page boundary, so
`PlayfieldData` always starts at a page start - a pointer to it can never
cross a page, and the band walk stays simple. `[6502 Card p. 1]`

## The code: BuildPlayfield, verbatim

```asm
BuildPlayfield
    ldx Level
    lda LevelPtrLo,X
    sta PfPtr
    lda LevelPtrHi,X
    sta PfPtr+1
    ldy #0
    lda (PfPtr),Y
    sta BackgroundColor
    iny
    ldx #0
.BuildPlayfield_Loop
    lda (PfPtr),Y
    beq .BuildPlayfield_Done
    sta BandLen,X
    iny
    lda (PfPtr),Y
    sta BandPF0,X
    iny
    lda (PfPtr),Y
    sta BandPF1,X
    iny
    lda (PfPtr),Y
    sta BandPF2,X
    iny
    lda (PfPtr),Y
    sta BandCPF,X
    iny
    inx
    cpx #PLAYFIELD_BANDS
    bcc .BuildPlayfield_Loop
.BuildPlayfield_Done
    lda #0
    sta BandLen,X
    sta BandPF0,X
    sta BandPF1,X
    sta BandPF2,X
    sta BandCPF,X
    rts
```

`BuildPlayfield` now sits directly beneath `Start`. `Start` jumps over the
setup routines into the frame loop, and the reset check in `NextFrame`
branches to a nearby `jmp Start` trampoline because `Start` is now more than
a short branch's 127-byte reach away:

```asm
NextFrame
    lsr SWCHB
    bcs .NextFrame_Run
    jmp Start
.NextFrame_Run
```

On a normal frame carry is set, so `bcs` skips the `jmp` and the loop runs
unchanged; when reset is pressed, the branch falls through to the long jump
back to `Start`. `[6502 Card p. 1]`

## Line by line

### `PLAYFIELD_BANDS                EQU 6`

The maximum number of bands the RAM arrays can hold. Six bands of five bytes
each, thirty bytes of RAM.

### `Level                          .byte`

The current level, used as the index into the pointer table. One level for
now; later levels get their own playfields.

### `BackgroundColor                .byte`

The background color loaded from the first byte of the current playfield
table. `Start` writes it to `COLUBK` after `BuildPlayfield` returns.

### `PfPtr                          ds 2`

A two-byte pointer to the current band in `PlayfieldData`.

### `BandLen` / `BandPF0` / `BandPF1` / `BandPF2` / `BandCPF`

Five six-byte arrays - the bands in RAM, ready for the kernel.

### `ldx Level` / `lda LevelPtrLo,X` / `sta PfPtr` / `lda LevelPtrHi,X` / `sta PfPtr+1`

Load the level's playfield address into the pointer. The low byte goes first,
matching the 6502's little-endian convention. `[6502 Card p. 1]`

### `ldy #0` / `lda (PfPtr),Y` / `sta BackgroundColor` / `iny` / `ldx #0`

Start the data offset at zero, then read the table's first byte - the
background color - and save it in `BackgroundColor`. `iny` moves the offset
to the first band record. `ldx #0` starts the band index at zero.

### `.BuildPlayfield_Loop`

One pass per band.

### `lda (PfPtr),Y`

Read the row count through the pointer - indirect indexed addressing, five
cycles, six if the addition crosses a page. `[6502 Card p. 1]`

### `beq .BuildPlayfield_Done`

Zero means the end of the list. The terminator itself is not copied.

### `sta BandLen,X`

Store the row count into the band array.

### `iny` / `lda (PfPtr),Y` / `sta BandPF0,X`

Advance and copy the `PF0` pattern. The same pair repeats for `PF1`, `PF2`, and
the color - five bytes per band, five loads and stores.

### `inx` / `cpx #PLAYFIELD_BANDS` / `bcc .BuildPlayfield_Loop`

Count bands and stop at the array limit. If the list ran out of room, the
loop ends here instead of running off the arrays.

### `.BuildPlayfield_Done` / `lda #0` / five `sta`

Store a zero-length terminator band at the end of the arrays, so the kernel
knows where the bands stop.

### `rts`

Back to `Start`.

## What the kernel does with the data now

After the HUD, the stripe is now loaded from the second band:

```asm
    lda BandPF1+1
    sta PF1
    lda BandCPF+1
    sta COLUPF
```

`BandPF1+1` is the second band's `PF1` pattern, `%00011000` - a thin stripe -
and `BandCPF+1` is its color, `$32`, orange. The screen's stripe visibly
changed from Chapter 16's wide green block to a thin orange one, proving the
data is loaded. `[Stella §5.0]`

The next chapter walks all the bands in the kernel, drawing each for its row
count - the game's real playfield.

`Start` builds the field, loads its background color, prepares the HUD,
and jumps over the setup routine into the frame loop:

```asm
    jsr BuildPlayfield
    lda BackgroundColor
    sta COLUBK
    jsr PrepareHud
    jmp NextFrame
```

With `BuildPlayfield` between `Start` and `NextFrame`, the old fall-through
becomes an explicit jump. `[6502 Card p. 1]`

## Reused lines

The timers, the HUD loop, `SetObjectXPos`, `PrepareHud`, `DrawHudLine`, the
ship kernel, `Digits`, `Times6`, `Rev4`, `LivesBars`, and the variables are
unchanged from Chapter 16 except for the new `BackgroundColor` variable.
The frame entry changes: `Start` now jumps over `BuildPlayfield` into
`NextFrame`, and `NextFrame` reaches `Start` through its local reset
trampoline. The full listing is in
[`examples/ch17/SimpleInvaders.asm`](examples/ch17/SimpleInvaders.asm).

## Cycle ledger

`BuildPlayfield` runs once in `Start`; it reads the one-byte background
header before the band loop. The kernel change is two loads instead of two
immediates - the same cycle cost. The extra cycle before `VERTICAL_SYNC` is
absorbed by its first `WSYNC`, and the frame is still 262 lines.
`[6502 Card p. 1]`

## Build and run

From `examples/ch17/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the thin orange stripe below the HUD, with "112" and the lives
bars above it.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The stripe is thin and orange - the second band's pattern and color.
3. The HUD still shows "112" and the lives bars.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `PlayfieldData` header | First byte is the background color |
| Band format | Count, PF0, PF1, PF2, color |
| `BuildPlayfield` | The game's band loader, verbatim |
| `PfPtr` | Indirect indexed reads through a pointer |
| Level pointer | One table entry per level |
| `align $100` | Page-aligned playfield data |
| Frame entry | `BuildPlayfield` under `Start`; short reset trampoline |

## Exercises

1. Change the second band's row count to 8. What changes in the data - and
   why does the screen not change yet?
2. Change the second band's color to `$46`. What color is the stripe?
3. Add a fifth band before the terminator and rebuild.
4. Explain why the terminator must be zero.
5. Predict what the next chapter's kernel must do to draw each band for its
   row count.
6. Change the first byte of `PlayfieldData` to `$00`. What color does the
   border become?
7. Sketch a second 22-byte `PlayfieldData1` table and its two pointer
   bytes following Appendix 08; do not add it to the shipped data.

## Next

[Chapter 18 - The Band Loop](chapter-18-band-loop.md)

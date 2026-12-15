# Chapter 18 - The Band Loop

> **Before you start:** [Chapter 17 - The Playfield Bands](chapter-17-playfield-bands.md)
>
> **Goal:** draw every band in the kernel - each for its row count, with its
> own pattern and color - using the game's band state machine.

## What you'll build

The play area now shows the game's real playfield: a long stretch of
background, a thin orange band, a full green band, and a black band, drawn by
a kernel that walks the band arrays row by row. The ship keeps stepping
through the picture.

The complete source is in
[`examples/ch18/SimpleInvaders.asm`](examples/ch18/SimpleInvaders.asm).

## New idea: the kernel is a state machine

Chapter 17 loaded the bands into RAM. Drawing them means the kernel must
answer, every row: which band am I on, and is it time for the next one?

The game's answer is a small state machine with five pieces:

| Variable | Meaning |
|----------|---------|
| `Row` | The current row, counting up from zero |
| `RowsToBand` | How many rows remain in the current band |
| `BandIndex` | Which band array entry is current |
| `NextPF0/1/2`, `NextCPF` | The next band's registers, ready to write |
| `WriteBand` | A flag: write the new band on the next row |

`[Stella §5.0]`

Each row of the kernel does two things on two scanlines:

1. **Line one:** if `WriteBand` is set, write the new band's registers and
   clear the flag. Then wait for the line.
2. **Line two:** after the sprite work, decrement `RowsToBand`. When it
   reaches zero, load the next band from the arrays and set `WriteBand`.

Two scanlines per row - the two-line habit applied to the whole picture.
`[Stella §1.0]`

## The code

The full listing is in
[`examples/ch18/SimpleInvaders.asm`](examples/ch18/SimpleInvaders.asm). This
section shows the new play-area kernel.

```asm
    lda #0
    sta CTRLPF
    lda BandPF0
    sta PF0
    lda BandPF1
    sta PF1
    lda BandPF2
    sta PF2
    lda BandCPF
    sta COLUPF
    lda #0
    sta Row
    sta BandIndex
    sta WriteBand
    lda BandLen
    sta RowsToBand
.VisibleFrame_SpaceLoop
    lda WriteBand
    beq .VisibleFrame_NoBand
    ldx NextPF1
    ldy NextPF2
    lda NextCPF
    sta WSYNC
    sta COLUPF
    lda NextPF0
    sta PF0
    stx PF1
    sty PF2
    lda #0
    sta WriteBand
    jmp .VisibleFrame_BandDone
.VisibleFrame_NoBand
    sta WSYNC
.VisibleFrame_BandDone
    lda Row
    and #1
    bne .OddLine
; update the player every two rows
    ldy SpriteRow
    lda PlayerShip,Y
    sta Temp
    inc SpriteRow
    lda SpriteRow
    and #7
    sta SpriteRow
    jmp .DoneUpdate
.OddLine
    lda #0
    sta Temp
.DoneUpdate
    inc Row
    dec RowsToBand
    bne .VisibleFrame_NoBandChange
    ldx BandIndex
    inx
    stx BandIndex
    lda BandLen,X
    sta RowsToBand
    lda BandPF1,X
    sta NextPF1
    lda BandPF2,X
    sta NextPF2
    lda BandPF0,X
    sta NextPF0
    lda BandCPF,X
    sta NextCPF
    lda #1
    sta WriteBand
.VisibleFrame_NoBandChange
    sta WSYNC
    lda Row
    and #1
    bne .OddWrite
    lda Temp
    sta GRP0
    jmp .WriteDone
.OddWrite
; writing GRP1 copies the new player graphic into the old register
    lda #0
    sta GRP1
.WriteDone
    lda Row
    cmp #PLAYFIELD_ROWS
    beq .VisibleFrame_PlayDone
    jmp .VisibleFrame_SpaceLoop
.VisibleFrame_PlayDone
    ldy #5
.VisibleFrame_PadLoop
    sta WSYNC
    dey
    bne .VisibleFrame_PadLoop
```

## Line by line

### `Row` / `BandIndex` / `WriteBand` / `NextPF0/1/2` / `NextCPF` / `RowsToBand`

The state machine's variables: the row counter, the band index, the write
flag, the next band's registers, and the rows remaining.

### `lda BandPF0` / `sta PF0` and the three that follow

Pre-load the first band before the loop starts, so row zero draws it
immediately. The game does the same in `VerticalBlank`. `[Stella §5.0]`

### `lda #0` / `sta Row` / `sta BandIndex` / `sta WriteBand`

Start at row zero, band zero, no pending write.

### `lda BandLen` / `sta RowsToBand`

Seed the row count with the first band's length - 73.

### `.VisibleFrame_SpaceLoop`

One pass per row, two scanlines.

### `lda WriteBand` / `beq .VisibleFrame_NoBand`

Check the pending-write flag. If a band was loaded at the end of the previous
row, its registers must be written now, at the start of this row.

### `ldx NextPF1` / `ldy NextPF2` / `lda NextCPF`

Load the new band's registers into `X`, `Y`, and `A` - the fastest way to get
three bytes into the TIA.

### `sta WSYNC` / `sta COLUPF`

Wait for the line, then write the color.

### `lda NextPF0` / `sta PF0` / `stx PF1` / `sty PF2`

Write the three patterns. The new band now shows on this row.

### `lda #0` / `sta WriteBand` / `jmp .VisibleFrame_BandDone`

Clear the flag and merge.

### `.VisibleFrame_NoBand` / `sta WSYNC`

The no-write path: just wait for the line.

### `.VisibleFrame_BandDone`

Both paths meet here.

### `lda Row` / `and #1` / `bne .OddLine`

The even/odd split, now keyed on `Row` instead of the line counter - the ship
updates every two rows, matching the two-line structure.

### `ldy SpriteRow` / `lda PlayerShip,Y` / `sta Temp`

Compute the next ship row and hold it in `Temp`. The write happens on line
two, after the band countdown.

### `inc SpriteRow` / `lda SpriteRow` / `and #7` / `sta SpriteRow`

Advance and wrap the ship row.

### `.OddLine` / `lda #0` / `sta Temp`

Odd rows hold zero - no new ship row.

### `.DoneUpdate` / `inc Row` / `dec RowsToBand` / `bne .VisibleFrame_NoBandChange`

Count the row and the band. When the band's rows run out, fall through to
load the next band.

### `ldx BandIndex` / `inx` / `stx BandIndex`

Advance to the next band array entry.

### `lda BandLen,X` / `sta RowsToBand` and the four that follow

Load the next band's count, patterns, and color into the state variables.

### `lda #1` / `sta WriteBand`

Set the pending-write flag, so the next row writes it.

### `.VisibleFrame_NoBandChange` / `sta WSYNC`

The second scanline of the row.

### `lda Row` / `and #1` / `bne .OddWrite`

Even rows write the ship; odd rows write `GRP1`.

### `lda Temp` / `sta GRP0`

Write the ship row held in `Temp`.

### `.OddWrite` / `lda #0` / `sta GRP1`

Copy new P0 into old P0, the `VDELP0` pair.

### `.WriteDone` / `lda Row` / `cmp #PLAYFIELD_ROWS` / `beq .VisibleFrame_PlayDone` / `jmp .VisibleFrame_SpaceLoop`

Loop until `Row` reaches 81, then finish the picture.

### `.VisibleFrame_PlayDone` / `ldy #5` / `.VisibleFrame_PadLoop` / `sta WSYNC` / `dey` / `bne .VisibleFrame_PadLoop`

Five pad lines to hold the frame at 262.

## Why the pad exists

A band-change row costs an extra scanline: loading the next band takes about
120 cycles between the two `WSYNC`s - more than the 76-cycle line - so the
second `WSYNC` slips to the following line. Four band changes add four lines,
and the terminator adds a fifth. The five pad lines absorb them, keeping the
frame at 262 lines. `[Stella §3.2]`

This is the honest bookkeeping of kernel timing: the state machine's work is
spread across the row's two lines, and the pad makes the total exact. The
finished game manages the same slip inside its own structure.

## Reused lines

The frame skeleton, `SetObjectXPos`, `BuildPlayfield`, `PrepareHud`, the HUD
loop, `DrawHudLine`, the data tables, and the variables are unchanged from
Chapter 17. The full listing is in
[`examples/ch18/SimpleInvaders.asm`](examples/ch18/SimpleInvaders.asm).

## Cycle ledger

The band-write path between the two `WSYNC`s: `[6502 Card p. 1]`

| Instructions | Cycles |
|--------------|-------:|
| Register writes after WSYNC | 23 |
| Ship row computation | 36 |
| Row and band countdown | 12 |
| Next-band load (band-change rows) | 51 |

On a band-change row the total exceeds 76 cycles, so the row spans three
scanlines; the pad at the end absorbs the difference, and the frame stays at
262 lines.

## Build and run

From `examples/ch18/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the playfield bands: background, thin orange, full green, and
black, with the ship stepping through them.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The four bands are visible in order, each the right height and color.
3. The ship steps through the picture.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The band state machine | Row, RowsToBand, BandIndex, Next registers, WriteBand |
| Deferred band writes | Load now, write next row |
| Two lines per row | The band on line one, the sprite on line two |
| Band-change slip | The extra line the load costs, and the pad |

## Exercises

1. Change the first band's row count to 40. What happens to the bands?
2. Change the second band's color to `$46` and rebuild.
3. Remove the pad loop. How many lines is the frame now?
4. Explain why `WriteBand` must be cleared after the write.
5. Predict what the next chapter must add to draw the ship only inside an
   eight-row window.

## Next

[Chapter 19 - The Player Window](chapter-19-player-window.md)

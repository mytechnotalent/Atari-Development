# Chapter 35 - The Finished Frame

> **Before you start:** [Chapter 34 - The Explosion and Bomb Sounds](chapter-34-explosion-bomb-sounds.md)
>
> **Goal:** finish the frame - convert the visible picture into the game's
> `VisibleFrame` subroutine and adopt the game's 37/29 line budget.

## What you'll build

The book's frame becomes the game's frame, structurally. `NextFrame` now
reads exactly like the shipped game: sync, blank, a subroutine call for the
picture, overscan, repeat. The pad loop retires. And an audit shows the
book's example now contains every instruction of the real game, in equal
numbers.

The complete source is in
[`examples/ch35/SimpleInvaders.asm`](examples/ch35/SimpleInvaders.asm).

## New idea: the picture as a subroutine

The game's frame is four regions with three timer windows:

```asm
NextFrame
    lsr SWCHB
    bcs .NextFrame_Run
    jmp Start
.NextFrame_Run
; 1 + 3 lines of VSYNC
    VERTICAL_SYNC
; 37 lines of underscan
    lda #2
    sta VBLANK
    TIMER_SETUP 37
    jsr VerticalBlank
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    jsr VisibleFrame
; 29 lines of overscan
    lda #2
    sta VBLANK
    TIMER_SETUP 29
    jsr UpdateGame
    TIMER_WAIT
; total = 262 lines, go to next frame
    jmp NextFrame
```

The visible picture is a subroutine that simply ends when the kernel is
done:

```asm
.VisibleFrame_PlayDone
    rts
```

No pad loop. The line budget absorbs the kernel's slips exactly:
3 lines of sync, 37 of blank, 193 of picture, 29 of overscan - 262. `[Stella
§3.2]`

The book's `TIMER_SETUP 36/28` and the pad were the training wheels for this
moment; they retires here, and the game's own numbers take over.

## Why 193 picture lines

The picture is the HUD's 20 lines plus the play area's 162 - 81 rows of two
scanlines - plus eleven slips. The slips are the kernel's honest overflow:
on the five band-change rows, the band load between the two `WSYNC`s
exceeds the 76-cycle line, and the following band write does the same - ten
slips - and the final band's terminator adds the eleventh. The game neither
hides nor fixes these; it budgets them. `[Stella §3.0]`

## The code

The full listing is in
[`examples/ch35/SimpleInvaders.asm`](examples/ch35/SimpleInvaders.asm). The
new pieces:

### In NextFrame

```asm
    TIMER_SETUP 37
    jsr VerticalBlank
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    jsr VisibleFrame
```

```asm
    TIMER_SETUP 29
    jsr UpdateGame
    TIMER_WAIT
```

### The new routine's frame start

```asm
    align $100
```

```asm
VisibleFrame
    lda BackgroundColor
    sta COLUBK
    lda #1
    sta CTRLPF
    ldx #0
.VisibleFrame_HudLoop
    lda HudColorRows,X
    sta COLUPF
    jsr DrawHudLine
    jsr DrawHudLine
    inx
    cpx #8
    bne .VisibleFrame_HudLoop
    ldx #0
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    lda #0
    sta CTRLPF
    sta PF0
    sta PF1
    sta PF2
    lda BandCPF
    sta COLUPF
    lda PlayerColor
    sta COLUP0
    lda EnemyColor
    sta COLUP1
    lda #0
    sta Row
    sta BandIndex
    sta WriteBand
    lda BandLen
    sta RowsToBand
    sta CurENAM0
    sta CurENAM1
```

### The new routine's end

```asm
.VisibleFrame_PlayDone
    rts
```

## Line by line

### `TIMER_SETUP 37` / `jsr VerticalBlank` / `TIMER_WAIT`

The blank's budget grows to the game's 37 lines - one more than the book
needed, because the game counts the blank's leading edge.

### `jsr VisibleFrame`

The whole picture is one call. The routine runs until the kernel's last row
- there is no timer here; the kernel's own `WSYNC`s are the clock.

### `TIMER_SETUP 29`

The overscan's budget, the game's number. `UpdateGame` has always fit the
window; the extra line is margin.

### `align $100`

The picture starts on a page boundary. That keeps the HUD loop's backward
branch on one page: if the branch crosses a page, a taken branch costs four
cycles instead of three, the HUD loop slips, and a scanline of the lives
bars tears. `[6502 Card p. 1]`

### `lda BackgroundColor` / `sta COLUBK`

The frame owns the background now - `VerticalBlank` sets it too, and the
picture sets it again as its first act, exactly as the game does. The value
was loaded by `BuildPlayfield` from the first byte of `PlayfieldData`.

### the HUD loop, `cpx #8`, and the four extra calls

Sixteen colored HUD lines - colors 0 through 7, two lines each - then four
more lines with `X` at zero. The book's HUD was already in this shape; it
moves into the routine unchanged.

### `lda #0` / `sta CTRLPF` / `sta PF0` / `sta PF1` / `sta PF2`

The play area starts with the playfield mirrored off and every pattern
blank. Band zero's pattern does not need a preload here - `VerticalBlank`
already wrote it, and the kernel's band machine takes over from band one.

### `lda BandCPF` / `sta COLUPF`

Band zero's color for the first rows.

### `lda PlayerColor` / `sta COLUP0` / `lda EnemyColor` / `sta COLUP1`

The sprite colors, refreshed at the picture's start - the kernel never
touches them again this frame.

### `lda #0` / `sta Row` / `sta BandIndex` / `sta WriteBand`

The band machine begins at row zero, band zero, no pending write.

### `lda BandLen` / `sta RowsToBand` / `sta CurENAM0` / `sta CurENAM1`

Seed the row count, and blank the pending missile enables. The value is
`BandLen`'s 73 - both missile enables' bits are clear in it, so no missile
draws before the kernel computes its first row.

### `.VisibleFrame_PlayDone` / `rts`

The kernel's exit. The overscan begins on the very next line.

## The honest dead load

The audit found two instructions the book had dropped along the way, now
restored:

```asm
    iny
    lda LivesBars,Y
```

In `PrepareHud`, the lives bar is read from `LivesBars` twice - and the
second read's value is discarded, because the very next instruction loads
the digit color into `A`. The shipped game carries this dead load; the book
carries it too, and documents it. A faithful study keeps the game as it is.
`[6502 Card p. 1]`

## The instruction audit

With the frame converged, the book's example now contains every instruction
of the shipped game, in equal numbers - the full multiset matches, line for
line. What remains between the book's file and the game's is order alone:
constants order, variable declarations, data-table order, comment wording,
and a few banner details. That last reordering is the final chapter's job.

## Reused lines

The kernel, `VerticalBlank`, `UpdateGame`, and every routine beneath them
are unchanged from Chapter 34. The full listing is in
[`examples/ch35/SimpleInvaders.asm`](examples/ch35/SimpleInvaders.asm).

## Cycle ledger

The frame's four regions: sync 3, blank 37, picture 193 - 20 HUD, 162 play,
11 slips - overscan 29. Total 262, measured steady. `[6502 Card p. 1]`

## Build and run

From `examples/ch35/`:

```sh
make
stella SimpleInvaders.bin
```

The game plays exactly as before - the change is invisible, as the best
structural changes are. The frame is the game's frame now.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The picture ends at `rts` with no pad loop.
3. `TIMER_SETUP 37` and `29` frame the picture.
4. The frame is still **262 scanlines**, measured over 400 frames.
5. Every instruction in the book's example matches the shipped game's
   instruction multiset.

## What you learned

| Concept | What you did |
|---------|--------------|
| The subroutine picture | `jsr VisibleFrame`, ending in `rts` |
| The 37/29 budget | The game's real timer numbers |
| Eleven slips | The kernel's overflow, budgeted |
| Band zero from the blank | The picture zeroes, the blank preloads |
| The dead load | Documented, kept, and explained |

## Exercises

1. Change `TIMER_SETUP 37` back to 36. What happens to the frame?
2. Count the slips by hand: five band loads, five band writes, one
   terminator. Confirm eleven.
3. Remove the second `lda LivesBars,Y`. What changes on screen?
4. Explain why `VisibleFrame` needs no timer.
5. Predict what the next chapter must reorder for the book's file to become
   the game's file.

## Next

[Chapter 36 - The Complete Game](chapter-36-the-complete-game.md)

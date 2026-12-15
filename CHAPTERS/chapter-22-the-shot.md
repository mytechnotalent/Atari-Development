# Chapter 22 - The Shot

> **Before you start:** [Chapter 21 - SelectSprites](chapter-21-selectsprites.md)
>
> **Goal:** draw the player's missile and move it up the screen three rows per
> frame with the game's `UpdateShot` routine.

## What you'll build

A one-pixel-wide shot rises from the ship, steps three rows upward each
frame, and disappears at the top of the picture. The kernel now draws five
objects: the playfield, two players, and the player's missile.

The complete source is in
[`examples/ch22/SimpleInvaders.asm`](examples/ch22/SimpleInvaders.asm).

## New idea: the TIA's missiles

The TIA has two more moveable objects: the missiles. Each is a one-bit
graphics register, `ENAM0` and `ENAM1` at `$1D` and `$1E`. Writing a one to
the enable bit draws the missile for the rest of the scanline; writing a zero
disables it. `[Stella §6.1]`

A missile is the simplest object in the TIA:

| Property | How it works |
|----------|--------------|
| Shape | One pixel, stretched to 1, 2, 4, or 8 color clocks by `NUSIZ0`/`NUSIZ1` bits D4 and D5 |
| Color | Its player's color - missile 0 draws in `COLUP0` |
| Position | `RESM0`/`RESM1` strobes, like the players |
| Fine motion | `HMM0`/`HMM1`, applied by `HMOVE` |
| Enable | `ENAM0`/`ENAM1` bit 1 |

`[Stella §6.1, §7.0, §8.0]`

The game uses missile 0 as the player's shot: enabled for exactly one row of
the picture, at `ShotX` horizontally and `ShotY` vertically. Moving the shot
is moving `ShotY`; drawing it is one compare per row.

## The three parts

The shot needs three pieces of the frame:

1. **The vertical blank** positions missile 0 with `SetObjectXPos`, using
   `Y = 2` so the routine writes `HMM0` and `RESM0`.
2. **The kernel** tests each row against `ShotY` and sets `CurENAM0` to 2 on
   the matching row.
3. **The overscan** runs `UpdateShot`, which moves `ShotY` up three rows per
   frame.

`[Stella §6.1]`

## The code

The full listing is in
[`examples/ch22/SimpleInvaders.asm`](examples/ch22/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
SHOT_START_ROW                 EQU 65
HIDDEN_ROW                     EQU $FF
```

### In the variables

```asm
ShotX                          .byte
ShotY                          .byte
CurENAM0                       .byte
CurENAM1                       .byte
```

### In Start

```asm
    lda #0
    sta ENAM0
    sta ENAM1
    sta CurENAM0
    sta CurENAM1
```

```asm
    lda #60
    sta ShotX
    lda #SHOT_START_ROW
    sta ShotY
```

### In the vertical blank

```asm
    lda ShotX
    ldy #2
    jsr SetObjectXPos
```

### In the kernel, after the sprite writes

```asm
    ldx Row
    lda #0
    sta CurENAM0
    sta CurENAM1
    cpx ShotY
    bne .VisibleFrame_NoShot
    lda #2
    sta CurENAM0
.VisibleFrame_NoShot
```

### In the overscan

```asm
    TIMER_SETUP 28
    jsr UpdateShot
    TIMER_WAIT
```

### The new routine

```asm
UpdateShot
    lda ShotY
    cmp #HIDDEN_ROW
    beq .UpdateShot_Done
    cmp #0
    beq .UpdateShot_HideTop
    cmp #3
    bcc .UpdateShot_SetTop
    sec
    sbc #3
    sta ShotY
    rts
.UpdateShot_SetTop
    lda #0
    sta ShotY
    rts
.UpdateShot_HideTop
    lda #HIDDEN_ROW
    sta ShotY
.UpdateShot_Done
    rts
```

## Line by line

### `SHOT_START_ROW                 EQU 65`

The row where a new shot appears - one row above the ship's window, which
starts at `PLAYER_ROW` 66. A new shot therefore appears to come from the
ship's nose. `[Stella §6.3]`

### `HIDDEN_ROW                     EQU $FF`

The sentinel for "no shot". No row of the picture is row 255, so a hidden
shot matches nothing in the kernel's compare.

### `ShotX` / `ShotY`

The shot's state: its horizontal position and its row. The kernel reads
`ShotY` every row; `UpdateShot` changes it every frame.

### `CurENAM0` / `CurENAM1`

The pending missile enables. The kernel computes the value for the next row
and writes it at the start of the next row - the same defer-and-write pattern
as `CurGRP0` and `CurGRP1`. `CurENAM1` is reserved for the enemy's bomb,
which arrives in a later chapter.

### `lda #0` / `sta ENAM0` / `sta ENAM1`

Start with both missiles off. The TIA keeps a missile drawing until its
enable bit is cleared, so a clean start matters. `[Stella §6.1]`

### `sta CurENAM0` / `sta CurENAM1`

Zero the pending enables too, matching the game's own start-up.

### `lda #60` / `sta ShotX`

Place the shot at horizontal position 60, under the ship at 57 - the missile
is a single pixel, so a slight offset reads better than exact overlap.

### `lda #SHOT_START_ROW` / `sta ShotY`

The first shot begins at row 65, just above the ship.

### `lda ShotX` / `ldy #2` / `jsr SetObjectXPos`

Position missile 0. `SetObjectXPos` indexes `HMP0,Y` and `RESP0,Y`; with
`Y = 2` those are `HMM0` at `$22` and `RESM0` at `$12` - the missile's
motion and reset registers. `[Stella §7.0]`

### `ldx Row` / `lda #0` / `sta CurENAM0` / `sta CurENAM1`

Begin the next row's missile state with both enables off. `X` carries the row
number for the compare that follows.

### `cpx ShotY` / `bne .VisibleFrame_NoShot`

Is the next row the shot's row? `cpx` compares `X` with memory, setting the
flags on `Row - ShotY`; `bne` skips the enable when they differ. `[6502 Card
p. 1]`

### `lda #2` / `sta CurENAM0`

On the shot's row, set the enable. Bit 1 of `ENAM0` is the enable bit, so the
value 2 turns the missile on. `[Stella §6.1]`

### `.VisibleFrame_NoShot`

Both paths meet here, with `CurENAM0` holding 2 or 0 for the next row.

### `ldx CurENAM0` / `ldy CurENAM1` / `stx ENAM0` / `sty ENAM1`

At the start of the next row, write the pending enables. This is the first
thing after the `WSYNC`, so the missile is on for the whole row or not at
all.

### `jsr UpdateShot` in the overscan

Move the shot once per frame, inside the overscan timer window.

### `lda ShotY` / `cmp #HIDDEN_ROW` / `beq .UpdateShot_Done`

If the shot is hidden, there is nothing to move - leave it alone.

### `cmp #0` / `beq .UpdateShot_HideTop`

If the shot has reached the top row, hide it. The shot appears on rows 65
down to 0; once it lands on row 0, the next call hides it.

### `cmp #3` / `bcc .UpdateShot_SetTop`

If the shot is on rows 1 or 2, subtracting 3 would go negative. `cmp` sets
the carry when `ShotY >= 3`; `bcc` branches when it is smaller, so rows 1 and
2 land on row 0 instead. `[Leventhal pp. 3-91-3-93]`

### `sec` / `sbc #3` / `sta ShotY`

The normal step: three rows per frame, up. At 60 frames per second the shot
crosses the 81-row picture in about twenty frames - a third of a second.
`[6502 Card p. 1]`

### `.UpdateShot_SetTop` / `lda #0` / `sta ShotY`

Rows 1 and 2 go to row 0, the last visible row of the shot.

### `.UpdateShot_HideTop` / `lda #HIDDEN_ROW` / `sta ShotY`

Row 0 goes to 255, off the picture. The kernel's compare never matches 255,
so the shot vanishes.

### `.UpdateShot_Done` / `rts`

The hidden path skips straight here.

## Why the test sits after the sprite writes

The row's work is split across its two scanlines. Between the two `WSYNC`s
runs the tight section - the playfield and sprite windows, which on busy rows
nearly fill the 76-cycle line. `[Stella §3.0]`

The missile test runs *after* the second `WSYNC`, in the slack at the end of
the row. There the CPU has most of a scanline free: the sprite writes and the
missile compare together use about 45 cycles, far under the 76 available
before the next row's `WSYNC`. Placing new work in slack instead of in the
tight section is exactly how the game's kernel absorbs its objects. `[6502
Card p. 1]`

## Reused lines

The frame skeleton, `SetObjectXPos`, `SelectSprites`, `BuildPlayfield`,
`PrepareHud`, the HUD loop, `DrawHudLine`, the band state machine, the two
sprite windows, and the data tables are unchanged from Chapter 21. The full
listing is in
[`examples/ch22/SimpleInvaders.asm`](examples/ch22/SimpleInvaders.asm).

## Cycle ledger

The new post-`WSYNC` work: `stx ENAM0` 3, `sty ENAM1` 3, then the missile
compare - `ldx` 3, `lda #0` 2, two `sta` 6, `cpx` 2, `bne` 2, `lda #2` 2,
`sta` 3 - about 26 cycles, all in slack. The frame stays at 262 lines with
the pad unchanged at four. `[6502 Card p. 1]`

## Build and run

From `examples/ch22/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the single-pixel shot rise from the ship, step up three rows
per frame, and vanish at the top of the picture.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The shot appears at row 65, steps up by three, and disappears at row 0.
3. The missile is one pixel wide, colored yellow like the ship.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `ENAM0` | The one-bit missile enable, bit 1 |
| `HMM0`/`RESM0` | Missile 0's motion and reset, via `Y = 2` |
| `ShotX`/`ShotY` | The shot's state |
| `CurENAM0` | Defer-and-write, like `CurGRP0` |
| Slack placement | The test runs after the second `WSYNC` |
| `UpdateShot` | The three-row step and the top handling |
| `HIDDEN_ROW` | The `$FF` sentinel |

## Exercises

1. Change the step from 3 to 6 rows per frame. How does the shot feel?
2. Change the step to 1 row per frame. Describe the difference.
3. Change `ShotX` to 20. Where does the shot appear?
4. Set `SHOT_START_ROW` to 70. What happens to the shot's first row?
5. Explain why `UpdateShot` hides the shot at row 0 instead of letting it go
   negative.
6. Predict what the next chapter must add so the fire button can spawn a new
   shot after the first one has gone.

## Next

[Chapter 23 - The Fire Button](chapter-23-the-fire-button.md)

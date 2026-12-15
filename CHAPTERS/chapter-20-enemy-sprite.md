# Chapter 20 - The Enemy Sprite

> **Before you start:** [Chapter 19 - The Player Window](chapter-19-player-window.md)
>
> **Goal:** draw the enemy with `GRP1`, using the enemy's own row window and
> pointer, so both players appear on screen at once.

## What you'll build

The ship stays near the bottom; above it sits the enemy ship, drawn with the
second player graphics register, at the row held in `EnemyY`. The kernel now
computes two sprite rows per pass and writes both registers.

The complete source is in
[`examples/ch20/SimpleInvaders.asm`](examples/ch20/SimpleInvaders.asm).

## New idea: the TIA has two players

The TIA has two player objects, and they are twins with different addresses.
Player 0 is drawn with `GRP0` and colored with `COLUP0`; player 1 with `GRP1`
and `COLUP1`. `[Stella §6.3, §4.0]`

Chapter 19 used `GRP1` only as a copy trigger for the vertical-delay trick.
Now it carries real graphics: the enemy. The kernel's pattern becomes
symmetric:

| Register | Window | Pointer | Sprite |
|----------|--------|---------|--------|
| `GRP0` | `Row - PLAYER_ROW` | `PlayerGfxPtr` | The ship |
| `GRP1` | `Row - EnemyY` | `EnemyGfxPtr` | The enemy |

`[Stella §6.3]`

The enemy's window uses a variable, `EnemyY`, instead of a constant - the
enemy moves, so its window moves. The ship's `PLAYER_ROW` is fixed because the
game's ship stays on one row. `[Stella §6.3]`

## The code

The full listing is in
[`examples/ch20/SimpleInvaders.asm`](examples/ch20/SimpleInvaders.asm). The
new pieces:

### In the variables

```asm
EnemyY                         .byte
EnemyGfxPtr                    ds 2
CurGRP0                        .byte
CurGRP1                        .byte
```

### In Start

```asm
    lda #$46
    sta COLUP1
    lda #40
    sta EnemyY
```

### In SelectSprites

```asm
    lda #<EnemyShip
    sta EnemyGfxPtr
    lda #>EnemyShip
    sta EnemyGfxPtr+1
```

### In the kernel, after the player window

```asm
    lda Row
    sec
    sbc EnemyY
    cmp #8
    bcs .VisibleFrame_NoEnemy
    tay
    lda (EnemyGfxPtr),Y
    sta CurGRP1
.VisibleFrame_NoEnemy
```

### In the kernel, on the second line

```asm
    sta WSYNC
    lda CurGRP0
    sta GRP0
    lda CurGRP1
    sta GRP1
```

### In DATA

```asm
EnemyShip
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
```

## Line by line

### `EnemyY                         .byte`

The enemy's top row. A variable, not a constant, because later chapters move
the enemy down the screen by changing it.

### `EnemyGfxPtr                    ds 2`

The enemy's sprite pointer - the same two-byte pattern as the player's.

### `CurGRP0` / `CurGRP1`

The pending sprite rows. The kernel computes both rows between the two
`WSYNC`s and writes them on the second line, which is exactly the game's
structure. `[Stella §6.3]`

### `lda #$46` / `sta COLUP1`

Color the enemy red. `COLUP1` colors player 1 and missile 1. `[Stella §4.0]`

### `lda #40` / `sta EnemyY`

Place the enemy at row 40, mid-screen, above the ship's row 66.

### `lda #<EnemyShip` / `sta EnemyGfxPtr` / `lda #>EnemyShip` / `sta EnemyGfxPtr+1`

Set the enemy pointer, mirroring the player pointer. `SelectSprites` now sets
up both sprites once per frame. `[6502 Card p. 1]`

### `lda Row` / `sec` / `sbc EnemyY` / `cmp #8` / `bcs .VisibleFrame_NoEnemy`

The enemy's window test - identical in shape to the player's, but against the
variable `EnemyY`. The same borrow logic applies: rows below the enemy or at
or beyond its eighth row branch away. `[Leventhal pp. 3-91-3-93]`

### `tay` / `lda (EnemyGfxPtr),Y` / `sta CurGRP1`

Read the enemy's row through its pointer and hold it for the second line.

### `lda CurGRP0` / `sta GRP0` / `lda CurGRP1` / `sta GRP1`

Write both players on the second line. Each `GRP1` write also copies new P0
into old P0 - the vertical-delay pair - so the ship's single-line stepping
still works with real enemy graphics in `GRP1`. `[TIA Notes, "Player 0 and
Player 1 Graphics Scan Counters"]`

### `EnemyShip`

The enemy's eight rows - the game's real art. Each bit is one pixel of the
enemy, scanned D7 through D0, colored by `COLUP1`. `[Stella §6.3]`

## Why both sprites appear together

Each row of the kernel tests two windows, computes two rows, and writes both
registers. The ship's window covers rows 66 through 73; the enemy's covers 40
through 47. Both sprites therefore appear on their own rows, at their own
positions - the mechanism the game uses for every object it draws. `[Stella
§6.3]`

## Reused lines

The frame skeleton, `SetObjectXPos`, `BuildPlayfield`, `PrepareHud`, the HUD
loop, `DrawHudLine`, the band state machine, the player window, and the data
tables are unchanged from Chapter 19. The full listing is in
[`examples/ch20/SimpleInvaders.asm`](examples/ch20/SimpleInvaders.asm).

## Cycle ledger

The enemy window adds up to twenty cycles to the band section - `lda Row` 3,
`sec` 2, `sbc` 3, `cmp` 2, `bcs` 2, `tay` 2, `lda (EnemyGfxPtr),Y` 5, `sta`
3. The band-change slip grew by one line, so the pad shrank from five lines to
four, and the frame stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch20/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the enemy ship above the player ship, both red, with the
playfield bands behind them.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The enemy appears at rows 40 through 47, above the ship.
3. The ship still appears once at rows 66 through 73.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `GRP1` | The second player graphics register |
| `COLUP1` | Player 1 and missile 1's color |
| `EnemyY` | A movable window, unlike the fixed `PLAYER_ROW` |
| `EnemyGfxPtr` | The enemy's sprite pointer |
| Two-row kernel | Compute both sprites, write both registers |

## Exercises

1. Change `EnemyY` to 10. Where does the enemy go?
2. Change `EnemyY` to 70. What happens when the enemy overlaps the ship's
   window?
3. Make the enemy's pointer point at `PlayerShip`. What does the enemy look
   like?
4. Explain why the enemy uses a variable for its row and the ship uses a
   constant.
5. Predict what `SelectSprites` must do when the enemy explodes.

## Next

[Chapter 21 - SelectSprites](chapter-21-selectsprites.md)

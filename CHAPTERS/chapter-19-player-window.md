# Chapter 19 - The Player Window

> **Before you start:** [Chapter 18 - The Band Loop](chapter-18-band-loop.md)
>
> **Goal:** draw the ship only inside its own eight-row window, using a
> pointer to the sprite data and the game's row test.

## What you'll build

The ship no longer repeats down the screen. It appears once, near the bottom
of the playfield, in the eight-row window that starts at row 66. Outside the
window the player graphic is zero.

The complete source is in
[`examples/ch19/SimpleInvaders.asm`](examples/ch19/SimpleInvaders.asm).

## New idea: a window in the rows

A sprite is drawn by writing its rows to `GRP0` at the right time. "The right
time" is a window: a run of rows where the beam is passing the sprite's
vertical position. The game finds it with one test:

```asm
    lda Row
    sec
    sbc #PLAYER_ROW
    cmp #8
    bcs .VisibleFrame_NoPlayer
```

`Row` is the current playfield row. Subtracting `PLAYER_ROW` - the ship's
home, row 66 - leaves 0 through 7 while the beam is inside the window. The
`cmp #8` and `bcs` skip everything else. `[Stella §6.3]`

Why this works deserves care. `sbc` subtracts with borrow, and the borrow is
the inverse of the carry, so `sec` before the subtraction means "no borrow".
If `Row` is less than 66, the subtraction borrows and wraps the result into a
large value; `cmp #8` then sets the carry, and `bcs` branches away. Only rows
66 through 73 leave a result of 0 through 7, which is smaller than 8, so the
branch is not taken. `[6502 Card p. 1]` `[Leventhal pp. 3-91-3-93]`

The row index then reads the sprite through a pointer:

```asm
    tay
    lda (PlayerGfxPtr),Y
```

`PlayerGfxPtr` is a two-byte variable holding the address of the sprite data,
and `(PlayerGfxPtr),Y` is indirect indexed addressing: the effective address
is the pointer's value plus `Y`. `[6502 Card p. 1]`

`SelectSprites` sets the pointer once per frame:

```asm
SelectSprites
    lda #<PlayerShip
    sta PlayerGfxPtr
    lda #>PlayerShip
    sta PlayerGfxPtr+1
    rts
```

`#<` and `#>` are DASM's low-byte and high-byte operators: they split the
address of `PlayerShip` into its two bytes. The kernel then never needs to
know which sprite it is drawing - it reads whatever the pointer says. Later
chapters use this to switch between the ship and the explosion frames.
`[6502 Card p. 1]`

## The code

The full listing is in
[`examples/ch19/SimpleInvaders.asm`](examples/ch19/SimpleInvaders.asm). The
new pieces are shown here.

### In the constants

```asm
PLAYER_ROW                     EQU 66
```

### In the variables

```asm
PlayerGfxPtr                   ds 2
```

### In Start

```asm
    jsr SelectSprites
```

### In the kernel, after the band write

```asm
    lda #0
    sta Temp
    lda Row
    sec
    sbc #PLAYER_ROW
    cmp #8
    bcs .VisibleFrame_NoPlayer
    tay
    lda (PlayerGfxPtr),Y
    sta Temp
.VisibleFrame_NoPlayer
```

### In the kernel, on the second line

```asm
    sta WSYNC
    lda Temp
    sta GRP0
    lda #0
    sta GRP1
```

### The new routine

```asm
SelectSprites
    lda #<PlayerShip
    sta PlayerGfxPtr
    lda #>PlayerShip
    sta PlayerGfxPtr+1
    rts
```

## Line by line

### `PLAYER_ROW                     EQU 66`

The ship's home row. Row 66 of 81 places the ship near the bottom of the
playfield, where the game fights.

### `PlayerGfxPtr                   ds 2`

The sprite pointer: two bytes, low then high, in the 6502's little-endian
order. `[6502 Card p. 1]`

### `lda #<PlayerShip` / `sta PlayerGfxPtr`

Store the low byte of the ship's address. `#<` asks DASM for the low byte of
the label's address.

### `lda #>PlayerShip` / `sta PlayerGfxPtr+1`

Store the high byte. Together the two stores form the pointer.

### `rts`

Back to `Start`. `SelectSprites` runs once per frame, in the vertical blank,
so the kernel reads a pointer that is already set up.

### `lda #0` / `sta Temp`

Start with a blank player row. `Temp` holds the row that will be written to
`GRP0` on the second line.

### `lda Row` / `sec` / `sbc #PLAYER_ROW`

Subtract the ship's row from the current row. `sec` clears the borrow for a
clean subtraction.

### `cmp #8` / `bcs .VisibleFrame_NoPlayer`

The window test. Rows outside 66 through 73 branch away and leave `Temp` at
zero; rows inside fall through. `[Leventhal pp. 3-91-3-93]`

### `tay`

Move the row offset - 0 through 7 - into `Y`, the index for the sprite read.

### `lda (PlayerGfxPtr),Y`

Read the sprite row through the pointer. Indirect indexed, five cycles, six
if the addition crosses a page. `[6502 Card p. 1]`

### `sta Temp`

Hold the row for the second-line write.

### `.VisibleFrame_NoPlayer`

Both paths meet here - inside the window with a ship row in `Temp`, outside
with zero.

### `sta WSYNC` / `lda Temp` / `sta GRP0`

On the second line, write the held row to the player graphics register.
Inside the window the ship's row appears; outside it the register is zero.

### `lda #0` / `sta GRP1`

Write `GRP1` every row. The value is ignored visually - player 1 draws nothing
- but the write copies new P0 into old P0, which is the pair `VDELP0` selects.
The vertical-delay toggle from Chapter 10 still shifts the ship one line every
other frame. `[TIA Notes, "Player 0 and Player 1 Graphics Scan Counters"]`

## Why the ship no longer repeats

Chapter 18 walked the sprite rows with a wrap-around counter, so the ship
repeated down the screen. The window test replaces that walk: the row index
comes from the beam's position, not from a counter, and only rows 66 through
73 produce a sprite. Outside the window, `GRP0` is zero, and the ship is
visible exactly once. `[Stella §6.3]`

## Reused lines

The frame skeleton, `SetObjectXPos`, `BuildPlayfield`, `PrepareHud`, the HUD
loop, `DrawHudLine`, the band state machine, the data tables, and the
variables are unchanged from Chapter 18. The full listing is in
[`examples/ch19/SimpleInvaders.asm`](examples/ch19/SimpleInvaders.asm).

## Cycle ledger

The window test adds to the band section: `lda #0` 2, `sta Temp` 3, `lda
Row` 3, `sec` 2, `sbc` 3, `cmp` 2, `bcs` 2, plus `tay` 2 and `lda
(PlayerGfxPtr),Y` 5 inside the window - twenty-two cycles at most. The
band-change slip and the five-line pad are unchanged, and the frame is still
262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch19/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the ship once, near the bottom, stepping one line every other
frame.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The ship appears once, at rows 66 through 73.
3. No ship rows appear elsewhere on the screen.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The row window | `sbc #PLAYER_ROW` plus `cmp #8` |
| `PlayerGfxPtr` | A pointer to the sprite data |
| `(PlayerGfxPtr),Y` | Indirect indexed reads |
| `SelectSprites` | The pointer setup, once per frame |
| Blank outside the window | `Temp` starts at zero |

## Exercises

1. Change `PLAYER_ROW` to 30. Where does the ship appear?
2. Change `PLAYER_ROW` to 100. Where does the ship go, and why?
3. Make `SelectSprites` point at `LivesBars` instead. What does the ship
   become?
4. Explain why `sec` is required before `sbc #PLAYER_ROW`.
5. Predict how the enemy window will differ - one test or two?

## Next

[Chapter 20 - The Enemy Sprite](chapter-20-enemy-sprite.md)

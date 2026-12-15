# Chapter 24 - The Joystick

> **Before you start:** [Chapter 23 - The Fire Button](chapter-23-the-fire-button.md)
>
> **Goal:** move the ship left and right with the joystick using the game's
> `UpdatePlayer` routine.

## What you'll build

The ship now obeys the joystick. Hold right and it walks right one pixel per
frame; hold left and it walks left; it stops at the edges of the playfield.
The direction bits that `ReadInput` has been storing since Chapter 23 finally
get used.

The complete source is in
[`examples/ch24/SimpleInvaders.asm`](examples/ch24/SimpleInvaders.asm).

## New idea: movement is a bounds test

Moving the ship is not hard. Keeping it on the screen is the whole problem,
and the game's answer is two guarded decrements and increments:

| Direction | Bit | Guard | Move |
|-----------|-----|-------|------|
| Left | `LEFT_BIT` = `$40` | `PlayerX >= PLAYER_MIN_X` | `dec PlayerX` |
| Right | `RIGHT_BIT` = `$80` | `PlayerX < PLAYER_MAX_X` | `inc PlayerX` |

`[6502 Card p. 1]`

The constants mark the playfield's left and right edges:

```asm
PLAYER_MIN_X                   EQU 1
PLAYER_MAX_X                   EQU 152
```

Position 152 is the last column where the eight-pixel ship still fits
inside the visible screen - with `SetObjectXPos` rendering the requested X
at that exact pixel, the ship can use the full width of the field, left edge
to right edge.
`[Stella §6.3]`

## The code

The full listing is in
[`examples/ch24/SimpleInvaders.asm`](examples/ch24/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
LEFT_BIT                       EQU $40
RIGHT_BIT                      EQU $80
PLAYER_MIN_X                   EQU 1
PLAYER_MAX_X                   EQU 152
PF_COLLISION                   EQU 0
```

### In the overscan

```asm
    jsr ReadInput
    jsr UpdatePlayer
    jsr UpdateFire
    jsr UpdateShot
```

### The new routine

```asm
UpdatePlayer
    IF PF_COLLISION
    lda CXP0FB
    and #$C0
    beq .UpdatePlayer_NoWall
    lda PrevX
    sta PlayerX
    jmp .UpdatePlayer_Done
.UpdatePlayer_NoWall
    lda PlayerX
    sta PrevX
    ENDIF
    lda Input
    and #LEFT_BIT
    bne .UpdatePlayer_Right
    lda PlayerX
    cmp #PLAYER_MIN_X
    bcc .UpdatePlayer_Right
    dec PlayerX
.UpdatePlayer_Right
    lda Input
    and #RIGHT_BIT
    bne .UpdatePlayer_Done
    lda PlayerX
    cmp #PLAYER_MAX_X
    bcs .UpdatePlayer_Done
    inc PlayerX
.UpdatePlayer_Done
    IF PF_COLLISION
    sta CXCLR
    ENDIF
    rts
```

## Line by line

### `LEFT_BIT                       EQU $40`

Bit 6 of `Input` - the merged left direction, `0` when pressed. `[Stella
§5.3]`

### `RIGHT_BIT                      EQU $80`

Bit 7, the merged right direction.

### `lda Input` / `and #LEFT_BIT` / `bne .UpdatePlayer_Right`

Is left pressed? `and` keeps only bit 6. Because the direction bits are
active-low, a pressed left leaves `A` at zero and the branch is *not* taken -
the move happens. A released left makes `A` nonzero and skips ahead to the
right test. `[6502 Card p. 1]`

### `lda PlayerX` / `cmp #PLAYER_MIN_X` / `bcc .UpdatePlayer_Right`

The left guard. `cmp` subtracts 1 from `PlayerX` without storing it; the
carry is clear only when `PlayerX` is smaller than 1. At the edge, the branch
takes over and the decrement is skipped. `[Leventhal pp. 3-91-3-93]`

### `dec PlayerX`

Move left one pixel per frame. At 60 frames per second the ship crosses the
whole field in about two seconds.

### `.UpdatePlayer_Right` / `lda Input` / `and #RIGHT_BIT` / `bne .UpdatePlayer_Done`

The right test, identical in shape. Note the left path falls through into it,
so both directions are tested every frame - and when both are pressed, the
decrement and increment cancel, and the ship stands still.

### `lda PlayerX` / `cmp #PLAYER_MAX_X` / `bcs .UpdatePlayer_Done`

The right guard. `bcs` branches when `PlayerX` is at or beyond 152, skipping
the increment.

### `inc PlayerX`

Move right one pixel per frame.

### `.UpdatePlayer_Done` / `rts`

Both exits meet here.

## The edge asymmetry

The two guards are not mirror images. The left test branches *before*
`PlayerX` falls below 1, but the decrement already ran the frame before - so
the ship can reach 0, one pixel past `PLAYER_MIN_X`. The right test branches
the moment `PlayerX` touches 152, so the ship stops exactly at
`PLAYER_MAX_X` - flush against the right edge of the field. One pixel of
slack on the left, none on the right. It costs nothing in play, and it is
what the game's code actually does - the honest bookkeeping of a hand-tuned
kernel. `[6502 Card p. 1]`

## Optional: playfield collision

`PF_COLLISION` is `0` in every example, so the conditional assembly blocks
emit no bytes and the shipped ROM is unchanged. Set it to `1` to make the
ship collide with playfield pixels the way SimpleAdventure does. `[Stella
§10.0]`

With the flag on, `UpdatePlayer` reads `CXP0FB` before moving. D7 is the
player-0/playfield latch, D6 is player-0/ball, so `and #$C0` catches either.
On a hit, `PlayerX` rolls back to `PrevX` and the routine skips movement for
that frame; otherwise it saves `PlayerX` into `PrevX` before applying input.
Finally `sta CXCLR` clears every collision latch for the next frame. `PrevX`
is declared, saved on reset and respawn, and the latch is cleared there too,
all inside the same `IF PF_COLLISION` guard. `[Stella §10.0]`

The cost is one extra RAM byte when the flag is on and a handful of code
bytes; with the flag off there is no cost in the shipped build. A playfield
pattern with non-zero pixels in the ship's rows stops horizontal movement at
those blocks. `[Stella §10.0]`

## Reused lines

The frame skeleton, the kernel, `ReadInput`, `UpdateFire`, `UpdateShot`,
`SetObjectXPos`, `SelectSprites`, `BuildPlayfield`, `PrepareHud`, and the
data tables are unchanged from Chapter 23. The full listing is in
[`examples/ch24/SimpleInvaders.asm`](examples/ch24/SimpleInvaders.asm).

## Cycle ledger

`UpdatePlayer` costs about 30 cycles in the worst case - two masks, two
guards, one move. It runs in the overscan, inside the timer window. The frame
stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch24/`:

```sh
make
stella SimpleInvaders.bin
```

Hold the joystick left and right. The ship walks across the playfield,
stopping at the edges. The fire button still launches the shot.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The ship moves left and right at one pixel per frame.
3. It stops at 152 on the right and at 0 on the left - both edges of the field.
4. Firing still works while moving.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `LEFT_BIT`/`RIGHT_BIT` | The active-low direction masks |
| The bounds guard | `cmp` plus `bcc`/`bcs` |
| One pixel per frame | `dec`/`inc` of `PlayerX` |
| Canceled input | Both directions pressed stands still |
| The edge asymmetry | One pixel of slack on the left |
| `PF_COLLISION` | Optional playfield collision, off by default |

## Exercises

1. Change `PLAYER_MAX_X` to 80. Where does the ship stop, and why?
2. Change `PLAYER_MIN_X` to 10. Where does the ship stop now?
3. Swap `bcc` and `bcs` in the two guards. Describe the new behavior.
4. Add a second pixel per frame on the right only. Which instruction
   changes?
5. Predict what the next chapter must add so the enemy has a horizontal
   position of its own.
6. Set `PF_COLLISION` to 1 and rebuild. Which ship position hits the
   playfield blocks in `PlayfieldData`? What does `PrevX` roll back to?

## Next

[Chapter 25 - The Enemy Position](chapter-25-the-enemy-position.md)

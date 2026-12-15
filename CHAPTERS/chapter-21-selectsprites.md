# Chapter 21 - SelectSprites

> **Before you start:** [Chapter 20 - The Enemy Sprite](chapter-20-enemy-sprite.md)
>
> **Goal:** build the game's real `SelectSprites` routine, which picks the
> ship, the explosion frames, or a blank for each player every frame.

## What you'll build

The kernel now reads whichever sprite the game's state demands. With the
states at zero, the ship and enemy look as before - but now their colors come
from the sprite data, and the explosion and blank frames are wired in, ready
for the game logic.

The complete source is in
[`examples/ch21/SimpleInvaders.asm`](examples/ch21/SimpleInvaders.asm).

## New idea: state chooses the sprite

The kernel is dumb: it reads whatever `PlayerGfxPtr` and `EnemyGfxPtr` point
at. Something must decide what they point at. That something is
`SelectSprites`, and its inputs are four state bytes:

| State | Meaning |
|-------|---------|
| `JetExpl` | The player explosion timer: nonzero means exploding |
| `GameState` | Zero means playing; nonzero means the game is over |
| `Respawn` | The respawn countdown: nonzero hides the ship |
| `EnemyExpl` | The enemy explosion timer |

`[Stella §6.3]`

The routine's decisions:

- If `JetExpl` is set, show one of two explosion frames, alternating on bit 2
  of the timer.
- Otherwise, if the game is over or the player is respawning, show a blank.
- Otherwise, show the ship.

The enemy works the same way with `EnemyExpl` and the enemy blast frames.

Each sprite now carries its color as its ninth byte. The routine reads it with
`ldy #8` and `lda (PlayerGfxPtr),Y`, so the sprite and its color travel
together. `[Stella §4.0]`

## The code: SelectSprites, verbatim

```asm
SelectSprites
    lda JetExpl
    beq .SelectSprites_PlayerNormal
    and #4
    bne .SelectSprites_PlayerBlast2
    lda #<PlayerBlast1
    sta PlayerGfxPtr
    lda #>PlayerBlast1
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerBlast2
    lda #<PlayerBlast2
    sta PlayerGfxPtr
    lda #>PlayerBlast2
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerNormal
    lda GameState
    ora Respawn
    beq .SelectSprites_PlayerShow
    lda #<BlankSprite
    sta PlayerGfxPtr
    lda #>BlankSprite
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerShow
    lda #<PlayerShip
    sta PlayerGfxPtr
    lda #>PlayerShip
    sta PlayerGfxPtr+1
.SelectSprites_PlayerColor
    ldy #8
    lda (PlayerGfxPtr),Y
    sta PlayerColor
.SelectSprites_Enemy
    lda EnemyExpl
    beq .SelectSprites_EnemyNormal
    and #4
    bne .SelectSprites_EnemyBlast2
    lda #<EnemyBlast1
    sta EnemyGfxPtr
    lda #>EnemyBlast1
    sta EnemyGfxPtr+1
    jmp .SelectSprites_EnemyColor
.SelectSprites_EnemyBlast2
    lda #<EnemyBlast2
    sta EnemyGfxPtr
    lda #>EnemyBlast2
    sta EnemyGfxPtr+1
    jmp .SelectSprites_EnemyColor
.SelectSprites_EnemyNormal
    lda #<EnemyShip
    sta EnemyGfxPtr
    lda #>EnemyShip
    sta EnemyGfxPtr+1
.SelectSprites_EnemyColor
    ldy #8
    lda (EnemyGfxPtr),Y
    sta EnemyColor
    rts
```

## Line by line

### `lda JetExpl` / `beq .SelectSprites_PlayerNormal`

Test the explosion timer. Zero means no explosion - the ship path. Nonzero
means the player is exploding. `[6502 Card p. 1]`

### `and #4` / `bne .SelectSprites_PlayerBlast2`

Look at bit 2 of the timer. The timer counts down, so bit 2 alternates as it
falls - which is what makes the two explosion frames alternate. `[6502 Card
p. 1]`

### `lda #<PlayerBlast1` / `sta PlayerGfxPtr` / `lda #>PlayerBlast1` / `sta PlayerGfxPtr+1`

Point the player at the first blast frame. The `#<` and `#>` operators split
the label's address into its two bytes.

### `jmp .SelectSprites_PlayerColor`

Skip the remaining choices - the pointer is set, so only the color remains.

### `.SelectSprites_PlayerBlast2`

The second blast frame, for when bit 2 is set.

### `.SelectSprites_PlayerNormal` / `lda GameState` / `ora Respawn` / `beq .SelectSprites_PlayerShow`

Not exploding. If the game is over or the player is respawning, either state
byte is nonzero, and the branch is not taken - the blank path follows. Only
when both are zero does the ship show. `[6502 Card p. 1]`

### `lda #<BlankSprite` / `sta PlayerGfxPtr` / `lda #>BlankSprite` / `sta PlayerGfxPtr+1`

Point the player at eight zero rows - invisible.

### `.SelectSprites_PlayerShow` / `lda #<PlayerShip` / two stores

The normal case: the ship.

### `.SelectSprites_PlayerColor` / `ldy #8` / `lda (PlayerGfxPtr),Y` / `sta PlayerColor`

Read the ninth byte of whichever sprite was chosen - its color - and save it.
The caller writes it to `COLUP0`. `[Stella §4.0]`

### `.SelectSprites_Enemy` and its branches

The enemy side, identical in shape: `EnemyExpl` picks `EnemyShip`, `EnemyBlast1`,
or `EnemyBlast2`, and the color comes from the ninth byte into `EnemyColor`.

### `rts`

Back to the vertical blank, which writes the two colors to `COLUP0` and
`COLUP1`.

## What changed in the frame

`SelectSprites` moved from `Start` into the vertical blank, where it runs every
frame:

```asm
    TIMER_SETUP 36
    jsr SelectSprites
    lda PlayerColor
    sta COLUP0
    lda EnemyColor
    sta COLUP1
```

The colors are no longer hardcoded in `Start`; they follow the sprite. Flip a
state byte and the kernel draws a different sprite in a different color,
without any kernel change - that is the point of the pointer design. `[Stella
§4.0]`

## Reused lines

The frame skeleton, `SetObjectXPos`, `BuildPlayfield`, `PrepareHud`, the HUD
loop, `DrawHudLine`, the band state machine, the two windows, and the data
tables are unchanged from Chapter 20. The full listing is in
[`examples/ch21/SimpleInvaders.asm`](examples/ch21/SimpleInvaders.asm).

## Cycle ledger

`SelectSprites` runs in the vertical blank, inside the timer window, so its
cycles never touch the kernel budget. The frame is still 262 lines. `[6502
Card p. 1]`

## Build and run

From `examples/ch21/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the yellow ship and the red enemy, with their colors now coming
from the sprite data.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The ship is yellow and the enemy red - their data colors.
3. The frame is still **262 scanlines**.
4. You can trace every branch of `SelectSprites` for each state.

## What you learned

| Concept | What you did |
|---------|--------------|
| State-driven sprites | JetExpl, GameState, Respawn, EnemyExpl |
| Two-frame blasts | Bit 2 alternates the frames |
| `BlankSprite` | Eight zero rows |
| Color in the sprite | The ninth byte, read with `ldy #8` |
| Per-frame selection | `SelectSprites` runs in the vertical blank |

## Exercises

1. Set `JetExpl` to 1 and rebuild. Which frame appears? Try 8.
2. Set `GameState` to 1. Where did the ship go?
3. Set `EnemyExpl` to 6. Which enemy frame appears?
4. Explain why `jmp .SelectSprites_PlayerColor` skips the later branches.
5. Predict what the next chapter must add to make the explosion frames appear
   in sequence, not by hand.

## Next

[Chapter 22 - The Shot](chapter-22-the-shot.md)

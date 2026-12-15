# Chapter 31 - The Bomb

> **Before you start:** [Chapter 30 - UpdateEnemies](chapter-30-updateenemies.md)
>
> **Goal:** draw and move the enemy's bomb, and let it kill the player -
> explosion, life lost, respawn.

## What you'll build

The enemy's bombs finally fall. Sixty frames after the last drop, a bomb
leaves the enemy's belly at `BombX`, `BombY`, falls one row per frame, and
hits the player when the two windows overlap. The ship explodes, a life
burns, the missiles vanish, and after the blast the ship respawns at the
center for thirty frames of safety. This chapter also gathers the overscan
into the game's `UpdateGame` tick.

The complete source is in
[`examples/ch31/SimpleInvaders.asm`](examples/ch31/SimpleInvaders.asm).

## New idea: missile 1 joins the picture

The bomb rides the TIA's second missile. Chapter 22 reserved `CurENAM1` and
the `ENAM1` write; the kernel just needs a row test, mirroring the shot's:

```asm
    cpx BombY
    bne .VisibleFrame_NoBomb
    lda #2
    sta CurENAM1
.VisibleFrame_NoBomb
```

`[Stella §6.1]`

Missile 1 gets its position and width the same way missile 0 did. The
vertical blank now sets both missiles to two pixels wide:

```asm
    lda #$10
    sta NUSIZ0
    sta NUSIZ1
```

`NUSIZ` bits D4 and D5 stretch a missile to 2, 4, or 8 color clocks; `$10`
chooses 2. The same write clears `NUSIZ0`'s copy bits, retiring the three
copies the book has drawn since the `NUSIZ0` chapter - the game's ship is a
single copy, and its missiles are two pixels. `[Stella §6.1]`

And the vertical blank positions the bomb with the fourth selector:

```asm
    lda BombX
    ldy #3
    jsr SetObjectXPos
```

`Y = 3` writes `HMM1` at `$23` and `RESM1` at `$13`. `[Stella §7.0, §8.0]`

## The code

The full listing is in
[`examples/ch31/SimpleInvaders.asm`](examples/ch31/SimpleInvaders.asm). The
new pieces:

### In the vertical blank

```asm
    lda #$10
    sta NUSIZ0
    sta NUSIZ1
```

```asm
    lda BombX
    ldy #3
    jsr SetObjectXPos
```

### In the kernel, after the shot test

```asm
    cpx BombY
    bne .VisibleFrame_NoBomb
    lda #2
    sta CurENAM1
.VisibleFrame_NoBomb
```

### In the overscan

```asm
    TIMER_SETUP 28
    jsr UpdateGame
    TIMER_WAIT
```

### The new routines

```asm
UpdateGame
    jsr UpdateRandom
    jsr ReadInput
    lda JetExpl
    beq .UpdateGame_NoPlayerExpl
    dec JetExpl
    bne .UpdateGame_NoPlayerExpl
    lda Lives
    beq .UpdateGame_GameOver
    lda #76
    sta PlayerX
    IF PF_COLLISION
    sta PrevX
    sta CXCLR
    ENDIF
    lda #30
    sta Respawn
    jmp .UpdateGame_NoPlayerExpl
.UpdateGame_GameOver
    lda #1
    sta GameState
    lda #0
    sta EnemyCount
    sta EnemyExpl
    sta JetExpl
    lda #HIDDEN_ROW
    sta EnemyY
    sta BombY
    sta ShotY
    rts
.UpdateGame_NoPlayerExpl
    lda EnemyExpl
    beq .UpdateGame_NoEnemyExpl
    dec EnemyExpl
    bne .UpdateGame_NoEnemyExpl
    lda EnemyCount
    bne .UpdateGame_SpawnNext
    jsr SpawnWave
    jmp .UpdateGame_NoEnemyExpl
.UpdateGame_SpawnNext
    jsr SpawnEnemy
.UpdateGame_NoEnemyExpl
    lda Respawn
    beq .UpdateGame_NoRespawn
    dec Respawn
.UpdateGame_NoRespawn
    lda JetExpl
    bne .UpdateGame_SkipPlayer
    jsr UpdatePlayer
    jsr UpdateFire
.UpdateGame_SkipPlayer
    jsr UpdateShot
    jsr UpdateBomb
    jsr UpdateEnemies
    rts
```

```asm
UpdateBomb
    lda BombY
    cmp #HIDDEN_ROW
    beq .UpdateBomb_Done
    inc BombY
    lda BombY
    cmp #PLAYER_ROW
    bcc .UpdateBomb_Done
    cmp #PLAYER_ROW+8
    bcs .UpdateBomb_Ground
    lda Respawn
    bne .UpdateBomb_Done
    lda JetExpl
    bne .UpdateBomb_Done
    lda BombX
    sec
    sbc PlayerX
    bcs .UpdateBomb_XPos
    eor #$FF
    adc #1
.UpdateBomb_XPos
    cmp #10
    bcs .UpdateBomb_Done
    jsr HitPlayer
    rts
.UpdateBomb_Ground
    cmp #GROUND_ROW
    bcc .UpdateBomb_Done
    lda #HIDDEN_ROW
    sta BombY
.UpdateBomb_Done
    rts
```

```asm
HitPlayer
    lda JetExpl
    bne .HitPlayer_Done
    lda Respawn
    bne .HitPlayer_Done
    lda #EXPLOSION_TIME
    sta JetExpl
    dec Lives
    lda #HIDDEN_ROW
    sta ShotY
    sta BombY
.HitPlayer_Done
    rts
```

## Line by line: UpdateGame

### `jsr UpdateRandom` / `jsr ReadInput`

The tick's bookends, first. Randomness first, then the controllers.

### `lda JetExpl` / `beq .UpdateGame_NoPlayerExpl` / `dec JetExpl` / `bne .UpdateGame_NoPlayerExpl`

The player explosion's countdown. When it reaches zero, the aftermath runs.

### `lda Lives` / `beq .UpdateGame_GameOver` / `lda #76` / `sta PlayerX` / `lda #30` / `sta Respawn`

With lives left: respawn - the ship back at column 76, thirty frames of
invisibility in `Respawn`.

### `.UpdateGame_GameOver`

The last life: the game state flips and everything hides. The full game-over
path - its timer, its lock, its fire-to-restart - belongs to the game states
chapter; for now the field simply goes quiet until reset. The sound registers
this branch will zero are likewise still to come.

### the enemy explosion block

Unchanged from the overscan of Chapter 29, now living inside `UpdateGame`.

### `lda Respawn` / `beq .UpdateGame_NoRespawn` / `dec Respawn`

The respawn window counts down.

### `lda JetExpl` / `bne .UpdateGame_SkipPlayer` / `jsr UpdatePlayer` / `jsr UpdateFire`

While exploding, the ship cannot move or fire - the game's rule. Everything
else still runs: the shot, the bomb, the enemy.

### `jsr UpdateShot` / `jsr UpdateBomb` / `jsr UpdateEnemies` / `rts`

The rest of the tick, in the game's order.

## Line by line: the bomb and the hit

### `lda #$10` / `sta NUSIZ0` / `sta NUSIZ1`

Both missiles two pixels wide, both players single copies - the game's
setting, applied every frame in the vertical blank. `[Stella §6.1]`

### `lda BombX` / `ldy #3` / `jsr SetObjectXPos`

Position missile 1. `Y = 3` selects `HMM1` and `RESM1`. `[Stella §7.0]`

### `cpx BombY` / `bne .VisibleFrame_NoBomb` / `lda #2` / `sta CurENAM1`

The kernel's bomb test, in the slack section beside the shot test. `X` holds
the row; on the bomb's row, `CurENAM1` becomes 2, and the row's `ENAM1`
write draws the bomb for that scanline. `[Stella §6.1]`

### `lda BombY` / `cmp #HIDDEN_ROW` / `beq .UpdateBomb_Done`

A hidden bomb stays hidden. Nothing moves.

### `inc BombY`

One row per frame, down - the bomb is faster than the enemy and far faster
than the shot.

### `cmp #PLAYER_ROW` / `bcc .UpdateBomb_Done`

Above the player's window, keep falling - the test below only runs inside
or below it.

### `cmp #PLAYER_ROW+8` / `bcs .UpdateBomb_Ground`

At or below row 74, the bomb has passed the player - off to the ground
path. Rows 66 through 73 fall through to the hit test.

### `lda Respawn` / `bne .UpdateBomb_Done` / `lda JetExpl` / `bne .UpdateBomb_Done`

Two invulnerability guards: a ship that is respawning or exploding cannot be
hit again. This is what keeps one bomb from burning two lives.

### `lda BombX` / `sec` / `sbc PlayerX` / `bcs .UpdateBomb_XPos` / `eor #$FF` / `adc #1`

The horizontal distance, made absolute with the two's complement trick.
`[6502 Card p. 1]`

### `cmp #10` / `bcs .UpdateBomb_Done`

Ten pixels of tolerance, the same window the shot uses against the enemy.

### `jsr HitPlayer`

The hit. The bomb dies here - `HitPlayer` hides it - so the routine returns
immediately.

### `.UpdateBomb_Ground` / `cmp #GROUND_ROW` / `bcc .UpdateBomb_Done` / `lda #HIDDEN_ROW` / `sta BombY`

The ground path: past row 75 the bomb buries itself. The overscan's
`UpdateEnemies` re-arms the sixty-frame timer next frame.

### `lda JetExpl` / `bne .HitPlayer_Done` / `lda Respawn` / `bne .HitPlayer_Done`

`HitPlayer`'s own guards - the same two conditions, checked again inside the
routine that owns them.

### `lda #EXPLOSION_TIME` / `sta JetExpl` / `dec Lives`

Start the player explosion and burn a life. `SelectSprites` flips the ship
to its blast frames immediately - the chapter 21 machinery, finally driven
by game events.

### `lda #HIDDEN_ROW` / `sta ShotY` / `sta BombY`

Both missiles die with the impact.

## The WSYNC-adjacent loads

While wiring the bomb, the kernel's `ENAM` writes moved into the game's
exact order:

```asm
.VisibleFrame_NoBandChange
    ldx CurENAM0
    ldy CurENAM1
    sta WSYNC
    stx ENAM0
    sty ENAM1
```

The loads run *before* the `WSYNC`, so the writes land as early as possible
on the scanline - the missile enable takes effect while the beam is still on
the left. It also shaves six cycles from the row's end, the slack the bomb
test lives in. With the pad retuned from four lines to two, the frame stays
at 262. `[Stella §6.1]`

## Reused lines

The frame skeleton, the kernel's band machine, `SpawnEnemy`, `SpawnWave`,
`CheckEnemyHit`, `UpdateEnemies`, `UpdateRandom`, `ReadInput`,
`UpdatePlayer`, `UpdateFire`, `UpdateShot`, `SelectSprites`, and the data
tables are unchanged from Chapter 30. The full listing is in
[`examples/ch31/SimpleInvaders.asm`](examples/ch31/SimpleInvaders.asm).

## Cycle ledger

`UpdateBomb` costs about 50 cycles in flight, `HitPlayer` about 40 on the
hit frame, `UpdateGame` under 400 in the worst case - all inside the
overscan's 28-line timer window. The frame stays at 262 lines. `[6502 Card
p. 1]`

## Build and run

From `examples/ch31/`:

```sh
make
stella SimpleInvaders.bin
```

Wait under the enemy's line of descent. The first bomb falls around a second
in; stand in its path and the ship explodes, a life burns, and the ship
respawns at center. Three lives, then the field goes quiet - reset to play
again.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. A bomb drops every sixty frames and falls one row per frame.
3. A hit burns a life and hides both missiles.
4. The ship respawns at column 76 after thirty frames of invisibility.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `ENAM1` | The bomb rides missile 1 |
| `NUSIZ` width 2 | `$10` on both players |
| `HMM1`/`RESM1` | `Y = 3` through `SetObjectXPos` |
| `HitPlayer` | Explosion, life, hidden missiles |
| `Respawn` | Thirty frames of safety |
| `UpdateGame` | The overscan tick, assembled |
| WSYNC-adjacent loads | Loads before the stall |

## Exercises

1. Change the bomb's fall rate to one row per two frames. Which instruction
   changes?
2. Change the player hit tolerance from 10 to 20. How much easier is dying?
3. Set `Respawn`'s initial value to 120. What changes?
4. Remove the `lda JetExpl` guard in `UpdateBomb`. What breaks?
5. Predict what the game-over chapter must add to restart the game with the
   fire button.

## Next

[Chapter 32 - The Game Over State](chapter-32-game-over.md)

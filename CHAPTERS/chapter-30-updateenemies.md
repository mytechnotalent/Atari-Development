# Chapter 30 - UpdateEnemies

> **Before you start:** [Chapter 29 - CheckEnemyHit](chapter-29-checkenemyhit.md)
>
> **Goal:** make the enemy move - weaving across the screen, dropping bombs,
> and exploding when it reaches the ground.

## What you'll build

The enemy no longer hangs in one spot. Every four frames it takes one step
in its direction and one row downward, weaving across the playfield; when it
reaches the bottom it explodes and the wave counts down. Along the way it
arms and drops bombs on a sixty-frame timer - the bomb state appears here,
and its movement arrives in the next chapter.

The complete source is in
[`examples/ch30/SimpleInvaders.asm`](examples/ch30/SimpleInvaders.asm).

## New idea: three jobs in one routine

`UpdateEnemies` is the enemy's whole life between spawn and death, and it
does three things every frame:

| Job | When |
|-----|------|
| Move | Every `ENEMY_MOVE_RATE` frames - 4 |
| Drop a bomb | Every 60 frames, if no bomb is in flight |
| Ground check | Every move: is the enemy's bottom at the ground? |

`[Stella §6.3]`

The movement is a weave: the enemy steps sideways by `EnemyDX` and down by
one row, bouncing its direction at the playfield's edges:

```asm
ENEMY_MIN_X                    EQU 0
ENEMY_MAX_X                    EQU 152
```

`EnemyDX` is -1, 0, or +1 from the direction table. When a step would cross
the bounds, the direction is negated instead - the two's complement trick
from Chapter 29 - and the enemy turns around. `[6502 Card p. 1]`

The ground is row 75:

```asm
GROUND_ROW                     EQU 75
```

The enemy is eight rows tall, so its bottom row is `EnemyY + 8`; when that
reaches 75, the enemy has landed and explodes. `[Stella §6.3]`

## The code

The full listing is in
[`examples/ch30/SimpleInvaders.asm`](examples/ch30/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
GROUND_ROW                     EQU 75
ENEMY_MOVE_RATE                EQU 4
ENEMY_MIN_X                    EQU 0
ENEMY_MAX_X                    EQU 152
```

### In the overscan

```asm
    jsr UpdateShot
    jsr UpdateEnemies
```

### The new routine

```asm
UpdateEnemies
    lda EnemyExpl
    bne .UpdateEnemies_Done
    lda EnemyY
    cmp #HIDDEN_ROW
    beq .UpdateEnemies_Done
    inc EnemyMoveTimer
    lda EnemyMoveTimer
    and #ENEMY_MOVE_RATE-1
    bne .UpdateEnemies_Bomb
    lda EnemyX
    clc
    adc EnemyDX
    cmp #ENEMY_MIN_X
    bcc .UpdateEnemies_Bounce
    cmp #ENEMY_MAX_X+1
    bcs .UpdateEnemies_Bounce
    sta EnemyX
    jmp .UpdateEnemies_MoveY
.UpdateEnemies_Bounce
    lda EnemyDX
    eor #$FF
    clc
    adc #1
    sta EnemyDX
.UpdateEnemies_MoveY
    inc EnemyY
    lda EnemyY
    clc
    adc #8
    cmp #GROUND_ROW
    bcc .UpdateEnemies_Bomb
    lda #EXPLOSION_TIME
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta BombY
    dec EnemyCount
    rts
.UpdateEnemies_Bomb
    lda BombTimer
    beq .UpdateEnemies_DropBomb
    dec BombTimer
    rts
.UpdateEnemies_DropBomb
    lda BombY
    cmp #HIDDEN_ROW
    bne .UpdateEnemies_ResetBombTimer
    lda EnemyX
    clc
    adc #3
    sta BombX
    lda EnemyY
    clc
    adc #8
    sta BombY
.UpdateEnemies_ResetBombTimer
    lda #60
    sta BombTimer
.UpdateEnemies_Done
    rts
```

## Line by line

### `lda EnemyExpl` / `bne .UpdateEnemies_Done`

A dead enemy does not move. The explosion plays out its 24 frames without
the routine touching anything.

### `lda EnemyY` / `cmp #HIDDEN_ROW` / `beq .UpdateEnemies_Done`

A hidden enemy - the gap before a spawn - does not move either.

### `inc EnemyMoveTimer`

Count this frame. The timer is never reset; it wraps at 255.

### `lda EnemyMoveTimer` / `and #ENEMY_MOVE_RATE-1` / `bne .UpdateEnemies_Bomb`

The speed divider. `ENEMY_MOVE_RATE` is 4, so the mask is 3 - the test passes
one frame in four. On the other three frames the routine skips straight to
the bomb section. `[6502 Card p. 1]`

### `lda EnemyX` / `clc` / `adc EnemyDX`

The candidate column: current position plus direction.

### `cmp #ENEMY_MIN_X` / `bcc .UpdateEnemies_Bounce` / `cmp #ENEMY_MAX_X+1` / `bcs .UpdateEnemies_Bounce`

The bounds. Below 0 or at 153 and beyond - one past the maximum - the step
is refused, and the enemy bounces instead.

### `sta EnemyX`

The step is legal: commit it.

### `jmp .UpdateEnemies_MoveY`

Skip the bounce and fall into the vertical move.

### `.UpdateEnemies_Bounce` / `lda EnemyDX` / `eor #$FF` / `clc` / `adc #1` / `sta EnemyDX`

Negate the direction: -1 becomes +1, +1 becomes -1. Note the `clc` here -
the bounce path arrives through two different carries, so the negation
brings its own. `[6502 Card p. 1]`

### `.UpdateEnemies_MoveY` / `inc EnemyY`

One row down. The enemy always descends, never climbs.

### `lda EnemyY` / `clc` / `adc #8` / `cmp #GROUND_ROW` / `bcc .UpdateEnemies_Bomb`

The ground test: the enemy's bottom row against row 75. Above it, the
routine falls into the bomb section; at or below it, the ground hit runs.

### `lda #EXPLOSION_TIME` / `sta EnemyExpl`

The ground explosion - the same 24-frame timer the shot hit uses.

### `lda #HIDDEN_ROW` / `sta BombY`

Recall the bomb. A bomb cannot hang in the air after its owner dies.

### `dec EnemyCount`

The wave counts the ground kill too.

### `.UpdateEnemies_Bomb` / `lda BombTimer` / `beq .UpdateEnemies_DropBomb` / `dec BombTimer` / `rts`

The bomb timer counts down every frame, move frames included. At zero, the
drop logic runs.

### `lda BombY` / `cmp #HIDDEN_ROW` / `bne .UpdateEnemies_ResetBombTimer`

Only one bomb at a time. If a bomb is already in flight, re-arm the timer
and wait.

### `lda EnemyX` / `clc` / `adc #3` / `sta BombX`

The bomb drops from the enemy's middle - its left edge plus 3.

### `lda EnemyY` / `clc` / `adc #8` / `sta BombY`

And from its bottom row. The bomb now exists in state; drawing and moving it
is the next chapter's `UpdateBomb`.

### `.UpdateEnemies_ResetBombTimer` / `lda #60` / `sta BombTimer`

Sixty frames until the next drop. The timer re-arms whether a bomb dropped
or the slot was busy.

### `.UpdateEnemies_Done` / `rts`

All paths exit here.

## The weave, frame by frame

From the cold-start spawn at row 12 with `EnemyDX` 0, the enemy descends
straight: one row every four frames, sixty frames per bomb, ground at row
67. From a spawn with `EnemyDX` -1, it steps left until column 0, bounces,
and steps right until 152, bouncing for the rest of its life - the full
width of the field, the same edges the ship uses. The direction
table's zeros make straight drops a real possibility - the spawn roll
decides. `[Stella §6.3]`

## Reused lines

The frame skeleton, the kernel, `SpawnEnemy`, `SpawnWave`, `CheckEnemyHit`,
`UpdateRandom`, `ReadInput`, `UpdatePlayer`, `UpdateFire`, `UpdateShot`,
`SelectSprites`, and the data tables are unchanged from Chapter 29. The full
listing is in
[`examples/ch30/SimpleInvaders.asm`](examples/ch30/SimpleInvaders.asm).

## Cycle ledger

`UpdateEnemies` costs about 50 cycles on a quiet frame and about 90 when a
bomb drops, all inside the overscan timer window. The frame stays at 262
lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch30/`:

```sh
make
stella SimpleInvaders.bin
```

Watch the enemy descend one row per four frames, weave when its direction is
sideways, and explode at the ground. Aim and fire - the shot still kills it
mid-air.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The enemy moves down one row every four frames.
3. A sideways direction bounces at columns 0 and 152.
4. The enemy explodes when its bottom reaches row 75.
5. `BombY` and `BombX` appear on the sixty-frame timer.
6. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `ENEMY_MOVE_RATE` | One move in four frames |
| The weave | Sideways steps plus constant descent |
| The bounce | Negating `EnemyDX` at the bounds |
| The ground | `EnemyY + 8` against row 75 |
| The bomb timer | Sixty frames, one bomb in flight |
| Three jobs | Move, drop, and ground check per frame |

## Exercises

1. Change `ENEMY_MOVE_RATE` to 8. How does the enemy move?
2. Change `GROUND_ROW` to 40. Where does the enemy explode?
3. Set every `EnemyDXTable` entry to 0. What happens to the weave?
4. Remove the `clc` before `adc #1` in the bounce. Trace one bounce by hand.
5. Predict what `UpdateBomb` must do with `BombY` each frame.

## Next

[Chapter 31 - The Bomb](chapter-31-the-bomb.md)

# Chapter 28 - SpawnEnemy

> **Before you start:** [Chapter 27 - The 84 Enemy Types](chapter-27-the-84-enemy-types.md)
>
> **Goal:** spawn the enemy at a computed position with a computed type,
> using the game's `SpawnEnemy` and `SpawnWave` routines.

## What you'll build

The enemy no longer starts at a hard-coded spot. At power-up it appears at
the top of the playfield - row 12, column 96 on a cold start - wearing type
45 of the 84-type table, with a direction chosen from the direction table.
Every respawn from now on will land somewhere else.

The complete source is in
[`examples/ch28/SimpleInvaders.asm`](examples/ch28/SimpleInvaders.asm).

## New idea: turning Random into game values

`SpawnEnemy` reads `Random` three times and extracts a position, a type, and
a direction - each with a mask and an add:

| Value | Extraction | Range |
|-------|------------|-------|
| `EnemyX` | `Random AND $70`, plus 16 | 16, 32, 48, ... 128 |
| `EnemyY` | `Random AND 7`, plus 8 | 8 through 15 |
| `EnemyType` | `TypeCounter + Random`, mod 84 | 0 through 83 |
| `EnemyDX` | fresh `Random`, shifted and masked to 2 bits | 0 through 3 |

`[6502 Card p. 1]`

The masks pick bit fields: `$70` is `%01110000`, the middle three bits, which
yield eight values spaced 16 apart; `7` is `%00000111`, the low three bits.
Adding a constant moves the result into the playfield's real coordinates -
the enemy belongs to the top of the field, so its rows are 8 through 15, and
its columns land on the 16-pixel grid. `[Stella §6.3]`

## The code

The full listing is in
[`examples/ch28/SimpleInvaders.asm`](examples/ch28/SimpleInvaders.asm). The
new pieces:

### In the variables

```asm
EnemyDX                        .byte
EnemyCount                     .byte
EnemyMoveTimer                 .byte
TypeCounter                    .byte
BombX                          .byte
BombY                          .byte
BombTimer                      .byte
```

### In Start

```asm
    lda #3
    sta EnemyCount
    jsr SpawnEnemy
```

### In DATA

```asm
EnemyDXTable
    .byte %11111111
    .byte %00000000
    .byte %00000001
    .byte %00000000
```

### The new routines

```asm
SpawnWave
    lda #3
    sta EnemyCount
    jsr SpawnEnemy
    rts
```

```asm
SpawnEnemy
    lda Random
    and #$70
    clc
    adc #16
    sta EnemyX
    lda Random
    and #7
    clc
    adc #8
    sta EnemyY
    inc TypeCounter
    lda TypeCounter
    clc
    adc Random
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
.SpawnEnemy_TypeDone
    sta EnemyType
    jsr UpdateRandom
    lda Random
    lsr
    lsr
    lsr
    and #3
    tay
    lda EnemyDXTable,Y
    sta EnemyDX
    lda #0
    sta EnemyMoveTimer
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta BombY
    lda #60
    sta BombTimer
    rts
```

## Line by line

### `EnemyDX` / `EnemyCount` / `EnemyMoveTimer` / `TypeCounter`

The enemy state machine's variables. `EnemyDX` is the horizontal direction,
`EnemyCount` the enemies left in the wave, `EnemyMoveTimer` the movement
tick, `TypeCounter` the lifetime spawn count.

### `BombX` / `BombY` / `BombTimer`

The enemy's bomb state - declared now, because `SpawnEnemy` resets it. The
bomb itself arrives in a later chapter.

### `lda #3` / `sta EnemyCount` / `jsr SpawnEnemy`

Start the first wave: three enemies, the first one already on screen. This is
exactly what the game's start-up does.

### `EnemyDXTable`

Four bytes: `%11111111` is -1 in two's complement - left - `%00000001` is +1
- right - and two zeros mean straight down. The enemy's four possible
directions. `[6502 Card p. 1]`

### `lda Random` / `and #$70` / `clc` / `adc #16` / `sta EnemyX`

The column. Bits 6 through 4 of `Random` give eight values; the add moves
them to 16 through 128 in steps of 16 - the field's grid.

### `lda Random` / `and #7` / `clc` / `adc #8` / `sta EnemyY`

The row. The low three bits give 0 through 7; plus 8 lands the enemy in rows
8 through 15 - the top of the picture, clear of the HUD.

### `inc TypeCounter`

Count this spawn. The counter starts at zero and never resets, so every
spawn is numbered differently - the type's first source of variation.

### `lda TypeCounter` / `clc` / `adc Random`

Fold the random byte in: spawn count plus randomness.

### `cmp #ENEMY_TYPES` / `bcc .SpawnEnemy_TypeDone` / `sbc #84`, three rounds

Reduce modulo 84. `bcc` exits when the value is already below 84; otherwise
subtract 84 and test again. The sum can be at most 255, and 255 minus 84
three times is 3, so three subtracts always suffice. The carry from the last
`bcc`-taken path is still set - which is exactly what the next `sbc` relies
on. `[Leventhal pp. 3-91-3-93]`

### `sta EnemyType`

The chosen type, 0 through 83.

### `jsr UpdateRandom`

Step the generator once more, so the direction does not reuse the same byte
that picked the position. `[Determinism]`

### `lda Random` / `lsr` three times / `and #3` / `tay`

Shift the byte right three places and keep two bits: an index of 0 through 3
into the direction table.

### `lda EnemyDXTable,Y` / `sta EnemyDX`

Load the direction. A fresh enemy moves left, right, or falls straight.

### `lda #0` / `sta EnemyMoveTimer` / `sta EnemyExpl`

Reset the movement tick and the explosion timer. A new enemy is alive and
its movement clock starts from zero. The movement routine - a later chapter -
is the only reader of `EnemyMoveTimer`.

### `lda #HIDDEN_ROW` / `sta BombY` / `lda #60` / `sta BombTimer`

Reset the bomb state: no bomb in flight, sixty frames until the next one is
armed. The spawn routine owns this reset; the bomb chapter will read it.

### `rts`

Back to `Start`. The enemy is on screen with its type, position, and
direction set.

## The cold-start spawn

On a cold start, `CLEAN_START` zeroes RAM, the seed check plants `$D4`, and
`SpawnEnemy` computes:

| Value | Computation | Result |
|-------|-------------|--------|
| `EnemyX` | `($D4 AND $70) + 16` | 96 |
| `EnemyY` | `($D4 AND 7) + 8` | 12 |
| `EnemyType` | `(1 + $D4)` reduced mod 84 | 45 |
| `EnemyDX` | `($A8 >> 3) AND 3` | 0 |

Every cold start spawns exactly this enemy - the seed makes the first spawn
a fixed fact of the game, and the per-frame sampling of Chapter 26 makes
every spawn after it a surprise. `[Determinism]`

## Reused lines

The frame skeleton, the kernel, `UpdateRandom`, `ReadInput`, `UpdatePlayer`,
`UpdateFire`, `UpdateShot`, `SelectSprites`, `SetObjectXPos`,
`BuildPlayfield`, `PrepareHud`, and the data tables are unchanged from
Chapter 27. The full listing is in
[`examples/ch28/SimpleInvaders.asm`](examples/ch28/SimpleInvaders.asm).

## Cycle ledger

`SpawnEnemy` costs about 120 cycles - masks, adds, the modulo loop, and the
internal `UpdateRandom` call. At start-up it runs outside any timer window;
on respawns it will run in the overscan. The frame stays at 262 lines.
`[6502 Card p. 1]`

## Build and run

From `examples/ch28/`:

```sh
make
stella SimpleInvaders.bin
```

The enemy sits near the top of the field at row 12, column 96, wearing type
45's shape and color. Reset the console with Stella's reset and it reappears
at exactly the same spot - the cold-start spawn.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The enemy appears at column 96, row 12 on a cold start.
3. `EnemyType` is 45; `EnemyCount` is 3.
4. Reset reproduces the same spawn.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Bit-field extraction | `AND $70` and `AND 7` |
| Modulo by repeated subtract | Three rounds of `sbc #84` |
| `TypeCounter` | Spawn-count variation |
| `EnemyDXTable` | Four directions, two's complement -1 |
| Fresh randomness | One LFSR step between uses |
| The cold-start spawn | The seed makes it fixed |

## Exercises

1. Change `adc #8` to `adc #30`. Where do enemies spawn now?
2. Change `and #$70` to `and #$30`. How many columns are reachable?
3. Remove the `jsr UpdateRandom` before the direction pick. What changes?
4. Work out by hand the spawn for a `Random` value of `$01`.
5. Predict what the hit test must compare once the shot reaches the enemy.

## Next

[Chapter 29 - CheckEnemyHit](chapter-29-checkenemyhit.md)

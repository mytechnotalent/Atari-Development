# Chapter 29 - CheckEnemyHit

> **Before you start:** [Chapter 28 - SpawnEnemy](chapter-28-spawnenemy.md)
>
> **Goal:** detect a shot hit with a distance test, score it in BCD, blow up
> the enemy, and spawn the next one.

## What you'll build

The game becomes playable. Aim the shot at the enemy: a hit starts the
enemy's explosion, adds one to the score in decimal, hides the shot, and
counts the enemy down. When the explosion finishes, the next enemy spawns at
a fresh random position - until the wave of three is spent, then a new wave
of three begins.

The complete source is in
[`examples/ch29/SimpleInvaders.asm`](examples/ch29/SimpleInvaders.asm).

## New idea: collision by coordinates

The TIA has collision latches - `CXM0P` reports missile-player overlaps in
hardware. The shipped game leaves the optional `PF_COLLISION` flag at 0, so
its player uses coordinate bounds, and these shot tests do not use the
latches either. The game already knows where everything is, so it tests the
coordinates directly: the shot's `ShotX` and `ShotY` against the enemy's
`EnemyX` and `EnemyY`. `[Stella §10.0]`

The test has two parts:

```text
X: |ShotX - EnemyX|  <  10
Y:  ShotY - EnemyY   <   8
```

Ten pixels of horizontal tolerance against an eight-pixel-wide ship, and the
shot's row above the enemy's top row by less than eight - the enemy is eight
rows tall. `[6502 Card p. 1]`

## The code

The full listing is in
[`examples/ch29/SimpleInvaders.asm`](examples/ch29/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
EXPLOSION_TIME                 EQU 24
```

### In UpdateShot

```asm
    sec
    sbc #3
    sta ShotY
    jsr CheckEnemyHit
    rts
```

### In the overscan

```asm
    lda EnemyExpl
    beq .Overscan_NoEnemyExpl
    dec EnemyExpl
    bne .Overscan_NoEnemyExpl
    lda EnemyCount
    bne .Overscan_SpawnNext
    jsr SpawnWave
    jmp .Overscan_NoEnemyExpl
.Overscan_SpawnNext
    jsr SpawnEnemy
.Overscan_NoEnemyExpl
```

### The new routine

```asm
CheckEnemyHit
    lda EnemyCount
    beq .CheckEnemyHit_No
    lda EnemyExpl
    bne .CheckEnemyHit_No
    lda ShotX
    sec
    sbc EnemyX
    bcs .CheckEnemyHit_Pos
    eor #$FF
    adc #1
.CheckEnemyHit_Pos
    cmp #10
    bcs .CheckEnemyHit_No
    lda ShotY
    sec
    sbc EnemyY
    cmp #8
    bcs .CheckEnemyHit_No
    lda #EXPLOSION_TIME
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta ShotY
    sed
    clc
    lda Score
    adc #1
    sta Score
    lda ScoreHi
    adc #0
    sta ScoreHi
    cld
    lda ScoreHi
    cmp #$10
    bcc .CheckEnemyHit_ScoreDone
    lda #0
    sta ScoreHi
    sta Score
.CheckEnemyHit_ScoreDone
    dec EnemyCount
    sec
    rts
.CheckEnemyHit_No
    clc
    rts
```

## Line by line

### `EXPLOSION_TIME                 EQU 24`

The explosion lasts 24 frames. `SelectSprites` reads bit 2 of `EnemyExpl` to
alternate the two blast frames, so the 24 frames flicker through both.
`[Stella §6.3]`

### `jsr CheckEnemyHit` inside UpdateShot

The test runs once per frame, only while the shot is in flight - after the
shot has moved. `UpdateShot`'s docstring grows to match: it now "moves the
missile upward and checks it against the enemy."

### `lda EnemyCount` / `beq .CheckEnemyHit_No`

If no enemies remain, nothing can be hit. The guard also protects the
routines below from running on a stale `EnemyX`.

### `lda EnemyExpl` / `bne .CheckEnemyHit_No`

An exploding enemy cannot be hit again. This is what keeps one shot from
scoring twice against the same enemy on consecutive frames.

### `lda ShotX` / `sec` / `sbc EnemyX` / `bcs .CheckEnemyHit_Pos`

The horizontal distance, signed. `bcs` keeps the positive result; a negative
result falls into the negation. `[Leventhal pp. 3-91-3-93]`

### `eor #$FF` / `adc #1`

Two's complement negation: flip every bit, then add one. `A` now holds the
absolute value of the distance. The carry from the `bcs` is still set, so
`adc #1` adds exactly one. `[6502 Card p. 1]`

### `cmp #10` / `bcs .CheckEnemyHit_No`

Ten pixels of tolerance. The enemy is eight pixels wide; the shot is one, so
any column from the enemy's edge to two pixels past the far edge counts.

### `lda ShotY` / `sec` / `sbc EnemyY` / `cmp #8` / `bcs .CheckEnemyHit_No`

The vertical test, one-sided. The shot only travels up, so a hit can only
happen when `ShotY` is at or below the enemy's top row. The subtraction
borrows when the shot is above the enemy, wrapping the result into a huge
value that `cmp #8` rejects - the borrow itself does the guard work.
`[Leventhal pp. 3-91-3-93]`

### `lda #EXPLOSION_TIME` / `sta EnemyExpl`

Start the explosion. `SelectSprites` immediately switches the enemy to the
blast frames.

### `lda #HIDDEN_ROW` / `sta ShotY`

Hide the shot. It died with the enemy; the fire button can launch the next
one.

### `sed`

Enter decimal mode. All `adc` instructions now add in BCD - `$05 + $01` is
`$06`, `$09 + $01` is `$10`. `[6502 Card p. 1]`

### `clc` / `lda Score` / `adc #1` / `sta Score`

Add one to the low score byte, in BCD, with a clean carry.

### `lda ScoreHi` / `adc #0` / `sta ScoreHi`

Add the carry to the high byte - still decimal mode, so `$09` plus carry
becomes `$10`. The score is a two-byte BCD number, 000 through 999.

### `cld`

Leave decimal mode. The carry from the high-byte add is deliberately not
cleared before the next test.

### `lda ScoreHi` / `cmp #$10` / `bcc .CheckEnemyHit_ScoreDone`

The wrap. When the high byte reaches `$10` - one thousand - the score rolls
over. Note the borrow: the add left the carry set, so `cmp #$10` on exactly
`$10` reports equal, and `bcc` is not taken.

### `lda #0` / `sta ScoreHi` / `sta Score`

999 plus one becomes 000. The classic arcade rollover.

### `dec EnemyCount`

One enemy down. The wave shrinks toward zero.

### `sec` / `rts`, and `.CheckEnemyHit_No` / `clc` / `rts`

The routine reports its verdict in the carry: set for a hit, clear for a
miss. Nothing reads it today - the side effects did the work - but the
convention is there, and the game keeps it.

### The overscan block: `dec EnemyExpl` / `bne .Overscan_NoEnemyExpl`

The explosion's countdown lives in the overscan, once per frame. The hit
frame itself decrements 24 to 23 immediately, so the explosion reads as 23
full frames - the game's own bookkeeping.

### `lda EnemyCount` / `bne .Overscan_SpawnNext` / `jsr SpawnWave` / `jmp .Overscan_NoEnemyExpl`

When the explosion ends: if enemies remain, spawn the next one; if the wave
is spent, `SpawnWave` restores the count to three and spawns. Either way,
`EnemyY` moves to a fresh random row, and the new enemy is on screen the
very next frame.

## Reused lines

The frame skeleton, the kernel, `SpawnEnemy`, `SpawnWave`, `UpdateRandom`,
`ReadInput`, `UpdatePlayer`, `UpdateFire`, `SelectSprites`, and the rest are
unchanged from Chapter 28. The full listing is in
[`examples/ch29/SimpleInvaders.asm`](examples/ch29/SimpleInvaders.asm).

## Cycle ledger

`CheckEnemyHit` costs about 70 cycles worst case, all in the overscan's
timer window alongside `UpdateShot`. The kernel is untouched. The frame
stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch29/`:

```sh
make
stella SimpleInvaders.bin
```

Move under the enemy at row 12, column 96, and fire. The enemy explodes, the
score ticks up by one, and after the blast the next enemy appears somewhere
new. Three kills, then the next wave.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. A hit sets `EnemyExpl` to 24 and hides the shot.
3. The score adds one in BCD: 112 becomes 113.
4. `EnemyCount` falls by one; the next enemy spawns when the blast ends.
5. After three kills, the wave resets to three.
6. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Coordinate collision | Distance tests instead of `CXM0P` |
| Absolute value | `eor #$FF` then `adc #1` |
| One-sided Y test | The borrow rejects rows above the enemy |
| BCD scoring | `sed` plus two `adc` |
| The rollover | 999 plus one is 000 |
| The explosion timer | 24 frames, decremented in overscan |
| The wave | `EnemyCount` down to zero, then `SpawnWave` |

## Exercises

1. Change the X tolerance from 10 to 3. How much harder is the hit?
2. Change the Y tolerance from 8 to 4. What changes visually?
3. Set `EXPLOSION_TIME` to 60. How long does the enemy stay a blast?
4. Remove the `cld`. What does the score do?
5. Change `dec EnemyCount` to `dec EnemyCount` twice. What breaks?
6. Predict what the next chapter must add so the enemy moves while you aim.

## Next

[Chapter 30 - UpdateEnemies](chapter-30-updateenemies.md)

# Chapter 25 - The Enemy Position

> **Before you start:** [Chapter 24 - The Joystick](chapter-24-the-joystick.md)
>
> **Goal:** give the enemy its own horizontal position, placed by the
> vertical blank through `SetObjectXPos`.

## What you'll build

The enemy no longer clings to the left edge of the screen. It sits at its
own `EnemyX` coordinate, positioned every frame exactly the way the ship and
the shot are. All three objects now share one positioning mechanism.

The complete source is in
[`examples/ch25/SimpleInvaders.asm`](examples/ch25/SimpleInvaders.asm).

## New idea: one routine positions every object

`SetObjectXPos` has never cared which object it positions. Its `Y` register
selects the address pair:

| `Y` | Object | Motion register | Reset strobe |
|-----|--------|-----------------|--------------|
| 0 | Player 0 | `HMP0` at `$20` | `RESP0` at `$10` |
| 1 | Player 1 | `HMP1` at `$21` | `RESP1` at `$11` |
| 2 | Missile 0 | `HMM0` at `$22` | `RESM0` at `$12` |
| 3 | Missile 1 | `HMM1` at `$23` | `RESM1` at `$13` |

`[Stella §7.0, §8.0]`

Chapter 22 used `Y = 2` for the shot. The enemy is player 1, so it needs
`Y = 1` - and one new variable to carry its coordinate:

```asm
EnemyX                         .byte
```

`[Stella §7.0]`

The enemy's horizontal position matters because the shot's collision test,
two chapters from now, compares `ShotX` against `EnemyX`. Before a test can
exist, both sides of it must exist.

## The code

The full listing is in
[`examples/ch25/SimpleInvaders.asm`](examples/ch25/SimpleInvaders.asm). The
new pieces:

### In the variables

```asm
EnemyY                         .byte
EnemyX                         .byte
```

### In Start

```asm
    lda #40
    sta EnemyY
    lda #50
    sta EnemyX
```

### In the vertical blank

```asm
    lda EnemyX
    ldy #1
    jsr SetObjectXPos
```

## Line by line

### `EnemyX                         .byte`

The enemy's horizontal position - the pair to `EnemyY`, which has existed
since Chapter 20. Together they place the enemy on the picture: `EnemyY`
chooses the rows, `EnemyX` the column. `[Stella §6.3]`

### `lda #50` / `sta EnemyX`

Start the enemy at column 50, left of center, above the ship's home. The real
game initializes `EnemyX` to 76 and then randomizes it the moment an enemy
spawns - that randomization arrives with the spawn chapter, so this fixed
value stands in until then.

### `lda EnemyX` / `ldy #1` / `jsr SetObjectXPos`

Position player 1. Inside the routine, `Y = 1` turns `sta HMP0,Y` into a
write to `HMP1` and `sta RESP0,Y` into a write to `RESP1` - the enemy's
motion value and reset strobe. The routine itself is unchanged; only the
selector changed. `[Stella §7.0, §8.0]`

### `sta WSYNC` / `sta HMOVE`

Already in place: the single `HMOVE` after all four positioning calls moves
every object at once, so the enemy's fine offset is applied with the others.
`[Stella §8.0]`

## Why the enemy needs no kernel change

The kernel draws the enemy from `EnemyGfxPtr` between the rows of the
`EnemyY` window. Where the enemy *appears* horizontally is the TIA's own
hardware counter, set by `RESP1` and nudged by `HMOVE` - the kernel never
sees it. Moving `EnemyX` moves the picture; the kernel code stays exactly as
Chapter 20 wrote it. That separation - software state in RAM, hardware state
in the TIA - is the shape of every 2600 game. `[Stella §7.0]`

## Reused lines

The frame skeleton, the kernel, `ReadInput`, `UpdatePlayer`, `UpdateFire`,
`UpdateShot`, `SetObjectXPos`, `SelectSprites`, `BuildPlayfield`,
`PrepareHud`, and the data tables are unchanged from Chapter 24. The full
listing is in
[`examples/ch25/SimpleInvaders.asm`](examples/ch25/SimpleInvaders.asm).

## Cycle ledger

The new call adds about 30 cycles to the vertical blank - `lda` 3, `ldy` 2,
and the routine's divide loop - all inside the 36-line timer window. The
frame stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch25/`:

```sh
make
stella SimpleInvaders.bin
```

The enemy now sits at column 50, above and left of the ship, instead of at
the left edge.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The enemy appears at column 50, not at the left edge.
3. The ship and the shot keep their own positions.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `EnemyX` | The enemy's horizontal state |
| `Y = 1` | `HMP1` and `RESP1` through `SetObjectXPos` |
| One routine, four objects | The selector table |
| RAM state vs TIA state | The kernel never sees `EnemyX` |

## Exercises

1. Change `EnemyX` to 100. Where does the enemy go?
2. Change `EnemyX` to 0. Compare with Chapter 20's behavior.
3. Position the enemy with `ldy #2` by mistake. What happens to the shot?
4. Explain why `SetObjectXPos` did not need a single change.
5. Predict what the collision chapter must compare to test a shot hit.

## Next

[Chapter 26 - UpdateRandom](chapter-26-updaterandom.md)

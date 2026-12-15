# Chapter 34 - The Explosion and Bomb Sounds

> **Before you start:** [Chapter 33 - The Shot Sound](chapter-33-the-shot-sound.md)
>
> **Goal:** complete the game's voice - the player explosion, the enemy
> explosion, and the bomb drop - and wire them into the events that cause
> them.

## What you'll build

Every event now sounds. The ship's death roars for eighteen frames; the
enemy's death sweeps upward for fourteen; each bomb drop thumps for eight.
The four sounds split across the TIA's two audio circuits by owner: channel
0 is the player's, channel 1 is the enemy's.

The complete source is in
[`examples/ch34/SimpleInvaders.asm`](examples/ch34/SimpleInvaders.asm).

## New idea: two circuits, two owners

Chapter 33 gave the shot channel 0. The remaining sounds claim their
channels by owner: `[Stella §11.0]`

| Sound | Channel | `AUDC` | `AUDF` | `AUDV` | Frames |
|-------|---------|--------|--------|--------|--------|
| Shot | 0 | 12 | 5 | 10 | 6 |
| Player explosion | 0 | 8 | 24 | 12 | 18 |
| Bomb drop | 1 | 4 | 18 | 8 | 8 |
| Enemy explosion | 1 | 8 | 2 | 12 | 14 |

Two sounds on one channel simply replace each other - a new event cuts off
the old one, which is exactly how the game wants it. `[TIA p. 12]`

The enemy explosion is special. It sets `EnemyExpl1` to 1, and `UpdateSound`
- already built in Chapter 33 - reads that flag to choose the sweep: each
frame the frequency *rises* by one while the volume *falls* with the timer, a
dying whistle instead of a flat tone. `[TIA p. 12]`

## The code

The full listing is in
[`examples/ch34/SimpleInvaders.asm`](examples/ch34/SimpleInvaders.asm). The
new routines:

```asm
PlayEnemyExplSound
    lda #8
    sta AUDC1
    lda #2
    sta AUDF1
    sta Sound1Freq
    lda #12
    sta AUDV1
    lda #14
    sta SoundTimer1
    lda #1
    sta EnemyExpl1
    rts
```

```asm
PlayPlayerExplSound
    lda #8
    sta AUDC0
    lda #24
    sta AUDF0
    lda #12
    sta AUDV0
    lda #18
    sta SoundTimer
    rts
```

```asm
PlayEnemyShotSound
    lda #4
    sta AUDC1
    lda #18
    sta AUDF1
    lda #8
    sta AUDV1
    lda #8
    sta SoundTimer1
    lda #0
    sta EnemyExpl1
    rts
```

And the four call sites:

```asm
; in UpdateFire
    jsr PlayPlayerShotSound
```

```asm
; in HitPlayer
    jsr PlayPlayerExplSound
```

```asm
; in CheckEnemyHit
    dec EnemyCount
    jsr PlayEnemyExplSound
```

```asm
; in UpdateEnemies, the bomb drop
    sta BombY
    jsr PlayEnemyShotSound
```

```asm
; in UpdateEnemies, the ground explosion
    dec EnemyCount
    jsr PlayEnemyExplSound
```

## Line by line

### `PlayEnemyExplSound`'s registers

Control 8 and divisor 2 - the highest starting pitch. The routine stores the
divisor twice: once to `AUDF1`, once to `Sound1Freq`, the variable
`UpdateSound` increments each frame to raise the pitch.

### `lda #1` / `sta EnemyExpl1`

Declare the explosion. From now on, every `UpdateSound` tick raises
`Sound1Freq` into `AUDF1` and lowers `AUDV1` toward zero - the sweep.

### `PlayPlayerExplSound`'s registers

Control 8, divisor 24, volume 12 - the loudest sound in the game, and the
longest at eighteen frames. It shares channel 0 with the shot, so a death
silences any chirp in flight.

### `PlayEnemyShotSound`'s registers

Control 4 and divisor 18 give the bomb a low, soft thump; volume 8 keeps it
quieter than the player's shot. The timer runs eight frames.

### `lda #0` / `sta EnemyExpl1`

The flag. This channel-1 sound is *not* an explosion, so `UpdateSound`'s
sweep branch stays off - the thump plays flat. Every channel-1 sound must
declare itself, because `UpdateSound` cannot tell them apart otherwise.

### `jsr PlayEnemyExplSound` in CheckEnemyHit and the ground branch

Both enemy deaths - shot down and grounded - whistle. The sweep's fourteen
frames run inside the graphic's twenty-four.

### `jsr PlayPlayerExplSound` in HitPlayer

The bomb has killed the player. The roar starts the same frame the explosion
does, and the two end together - the sound's eighteen frames against the
graphic's twenty-four.

### `jsr PlayEnemyShotSound` at the drop

The bomb is away. The thump marks the moment `BombY` leaves the enemy's
belly.

## The channel-1 sweep, end to end

At the hit: `AUDF1` is 2, `Sound1Freq` is 2, `AUDV1` is 12, `SoundTimer1` is
14, `EnemyExpl1` is 1. Frame by frame, `UpdateSound` runs its sweep branch:
`Sound1Freq` climbs 2, 3, 4, ... 16 into `AUDF1` - the pitch rises two
octaves - while `AUDV1` tracks `SoundTimer1` down 14, 13, ... 1 - the volume
dies. At zero the branch silences the channel and clears the flag, and the
next channel-1 sound declares itself fresh. `[TIA p. 12]`

## Reused lines

Everything else - the kernel, the states, the enemy machinery, and
`UpdateSound` itself, which was already fully built in Chapter 33 - is
unchanged. The full listing is in
[`examples/ch34/SimpleInvaders.asm`](examples/ch34/SimpleInvaders.asm).

## Cycle ledger

Each play routine costs about 25 cycles and runs at its event; `UpdateSound`
still about 20 per frame. All inside the overscan window. The frame stays at
262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch34/`:

```sh
make
stella SimpleInvaders.bin
```

Play a full game with sound: the shot chirps, the bomb thumps, the enemy
whistles when it dies, and the ship roars when it dies. The game now sounds
like itself.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. A bomb drop sets `SoundTimer1` to 8 and `EnemyExpl1` to 0.
3. A player death sets `SoundTimer` to 18.
4. An enemy death sweeps `Sound1Freq` from 2 to 16 over fourteen frames.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Two channels, two owners | Player on 0, enemy on 1 |
| The sweep | `EnemyExpl1` plus the rising frequency |
| `Sound1Freq` | The pitch variable the tick raises |
| Same-frame events | Sound and graphic start together |
| The flag's contract | Every channel-1 sound declares itself |

## Exercises

1. Swap the bomb's `AUDF1` to 2. What does the thump become?
2. Change the player explosion's timer to 6. Compare the roar.
3. Remove the `lda #0` / `sta EnemyExpl1` from `PlayEnemyShotSound`, then
   shoot an enemy and drop a bomb. What does the thump sound like, and why?
4. Give the player explosion a rising pitch. Which existing variable pattern
   would you borrow?
5. Predict what the next chapter must change for the book's frame to match
   the game's `VisibleFrame` subroutine and its 37/29 line budget.

## Next

[Chapter 35 - The Finished Frame](chapter-35-the-finished-frame.md)

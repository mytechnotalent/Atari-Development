# Chapter 33 - The Shot Sound

> **Before you start:** [Chapter 32 - The Game Over State](chapter-32-game-over.md)
>
> **Goal:** give the shot a voice - the game's `PlayPlayerShotSound` and the
> `UpdateSound` tick that advances every sound.

## What you'll build

Firing now chirps. The shot sound sets three TIA registers for six frames,
and a new per-frame routine, `UpdateSound`, counts the sound down and shuts
it off - the skeleton every other sound in the game will hang from.

The complete source is in
[`examples/ch33/SimpleInvaders.asm`](examples/ch33/SimpleInvaders.asm).

## New idea: three registers, one sound

The TIA has two identical, independent audio circuits. Each is driven by
three registers: `[Stella §11.0]` `[TIA p. 12]`

| Register | Job |
|----------|-----|
| `AUDF` | A 5-bit divisor that divides a 30 kHz reference by 1 through 32 - the pitch |
| `AUDC` | A 4-bit control selecting the noise-tone generator's feedback taps - the timbre |
| `AUDV` | A 4-bit volume, zero meaning off |

`[TIA p. 12, p. 13]`

The shot's voice:

```asm
    lda #12
    sta AUDC0
    lda #5
    sta AUDF0
    lda #10
    sta AUDV0
    lda #6
    sta SoundTimer
```

Channel 0, control 12, divisor 5, volume 10 - a short bright blip. The
routine's last store arms the countdown: `SoundTimer` 6, decremented once per
frame by `UpdateSound`. When it reaches zero, `AUDV0` goes to zero and the
blip ends. `[Stella §11.0]`

## The code

The full listing is in
[`examples/ch33/SimpleInvaders.asm`](examples/ch33/SimpleInvaders.asm). The
new pieces:

### In UpdateFire

```asm
    lda #SHOT_START_ROW
    sta ShotY
    jsr PlayPlayerShotSound
```

### In UpdateGame

```asm
    jsr UpdateEnemies
    jsr UpdateSound
```

### The new routines

```asm
PlayPlayerShotSound
    lda #12
    sta AUDC0
    lda #5
    sta AUDF0
    lda #10
    sta AUDV0
    lda #6
    sta SoundTimer
    rts
```

```asm
UpdateSound
    lda SoundTimer
    beq .UpdateSound_NoPlayer
    dec SoundTimer
    bne .UpdateSound_NoPlayer
    lda #0
    sta AUDV0
.UpdateSound_NoPlayer
    lda SoundTimer1
    beq .UpdateSound_Done
    dec SoundTimer1
    lda EnemyExpl1
    beq .UpdateSound_NoEnemyExpl
    inc Sound1Freq
    lda Sound1Freq
    sta AUDF1
    lda SoundTimer1
    sta AUDV1
    bne .UpdateSound_Done
    lda #0
    sta AUDV1
    sta EnemyExpl1
    rts
.UpdateSound_NoEnemyExpl
    lda SoundTimer1
    bne .UpdateSound_Done
    lda #0
    sta AUDV1
.UpdateSound_Done
    rts
```

## Line by line: PlayPlayerShotSound

### `lda #12` / `sta AUDC0`

The timbre. `AUDC` selects the noise-tone generator's feedback taps and
count length, producing the tone or noise quality of the sound. `[TIA
p. 12]`

### `lda #5` / `sta AUDF0`

The pitch. The five-bit divisor divides the 30 kHz reference, so a small
value means a high tone. `[TIA p. 12]`

### `lda #10` / `sta AUDV0`

The volume - ten of fifteen. Volume zero is off, which is how every sound
ends. `[TIA p. 13]`

### `lda #6` / `sta SoundTimer`

Arm the countdown: six frames of sound. `UpdateSound` does the rest.

## Line by line: UpdateSound

### `lda SoundTimer` / `beq .UpdateSound_NoPlayer`

Channel 0's clock. Zero means nothing is playing - skip.

### `dec SoundTimer` / `bne .UpdateSound_NoPlayer` / `lda #0` / `sta AUDV0`

Count down; on the frame it reaches zero, silence channel 0. Every channel-0
sound in the game - shot, explosion - ends this way.

### `lda SoundTimer1` / `beq .UpdateSound_Done` / `dec SoundTimer1`

Channel 1's clock, the same shape. `SoundTimer1` is still always zero - the
enemy's sounds arrive in the next chapter - so everything below stays inert
until then.

### `lda EnemyExpl1` / `beq .UpdateSound_NoEnemyExpl`

Channel 1 has two personalities. When `EnemyExpl1` is set, the channel is
playing an explosion: the frequency *rises* while the volume *falls* - the
dying sweep. Otherwise it is a flat shot sound.

### `inc Sound1Freq` / `lda Sound1Freq` / `sta AUDF1`

The explosion's rising pitch, one step per frame.

### `lda SoundTimer1` / `sta AUDV1`

And its falling volume - the timer itself is the volume. At zero, the sweep
dies and `EnemyExpl1` clears.

### `.UpdateSound_NoEnemyExpl` / `lda SoundTimer1` / `bne .UpdateSound_Done` / `lda #0` / `sta AUDV1`

The flat sounds: play for their timer, then silence.

### `.UpdateSound_Done` / `rts`

All paths exit here.

## Why the sound runs in the overscan

`UpdateSound` is the last call of `UpdateGame`, inside the overscan timer
window. Sounds do not need the kernel's precision - one step per frame is
exactly their rhythm - so the bookkeeping lives with the game logic, not the
picture. `[Stella §3.2]`

## Reused lines

Everything else - the kernel, the game states, `UpdateFire`'s logic, the
whole enemy subsystem - is unchanged from Chapter 32. The full listing is in
[`examples/ch33/SimpleInvaders.asm`](examples/ch33/SimpleInvaders.asm).

## Cycle ledger

`PlayPlayerShotSound` costs 25 cycles and `UpdateSound` about 20, both in
the overscan window. The frame stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch33/`:

```sh
make
stella SimpleInvaders.bin
```

Press fire: a short bright chirp, six frames long. Fire rapidly, and the
chirps restart each time - the timer re-arms on every shot.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. Firing sets `AUDC0`, `AUDF0`, and `AUDV0` to 12, 5, and 10.
3. `SoundTimer` counts 6 down to 0, then `AUDV0` goes to 0.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `AUDF` | The pitch divisor |
| `AUDC` | The timbre taps |
| `AUDV` | Volume; zero is off |
| `SoundTimer` | A per-frame sound clock |
| `UpdateSound` | One tick for every sound |

## Exercises

1. Change the shot's `AUDF0` to 20. What happens to the chirp?
2. Change `SoundTimer` from 6 to 60. How long is the blip?
3. Set the shot's `AUDV0` to 2. Compare the volume.
4. Remove the `sta AUDV0` in `UpdateSound`. What keeps sounding?
5. Predict which registers the explosion sound will set, and why `EnemyExpl1`
   exists.

## Next

[Chapter 34 - The Explosion and Bomb Sounds](chapter-34-explosion-bomb-sounds.md)

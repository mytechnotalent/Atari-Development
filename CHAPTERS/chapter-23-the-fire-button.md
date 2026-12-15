# Chapter 23 - The Fire Button

> **Before you start:** [Chapter 22 - The Shot](chapter-22-the-shot.md)
>
> **Goal:** read the fire button and launch the shot on demand with the
> game's `ReadInput` and `UpdateFire` routines.

## What you'll build

The shot no longer fires itself. It waits, hidden, until the fire button is
pressed; then it appears at the ship's nose, climbs three rows per frame, and
vanishes at the top. Press again, and a new shot launches.

The complete source is in
[`examples/ch23/SimpleInvaders.asm`](examples/ch23/SimpleInvaders.asm).

## New idea: the console's input ports

The 2600's controllers come into the console through two paths. The joystick
switches appear in `SWCHA` at `$280`; the fire buttons appear in the TIA's
`INPT4` and `INPT5` registers at `$3C` and `$3D`, read on bit 7. `[Stella
§5.3]` `[Stella §12.0]`

`SWCHA` packs both joysticks into one byte:

| Bit | Joystick 0 | Joystick 1 |
|-----|------------|------------|
| D7 | right | - |
| D6 | left | - |
| D5 | down | - |
| D4 | up | - |
| D3 | - | right |
| D2 | - | left |
| D1 | - | down |
| D0 | - | up |

A joystick direction reads `0` when the switch is closed - pressed. `[Stella
§5.3]`

The buttons are opposite in every way: `INPT4` carries the left button,
`INPT5` the right, and their bit is `0` when pressed too. The ports can
be *latched* - `VBLANK` bit 6 enables the latches - but the game's
blanking write carries a 2, so bit 6 stays 0: the latches sit disabled
and the buttons are read live, once per frame, which suits a 60 Hz poll.
Reading the ports also discharges the paddle capacitors, a side effect
the joystick game ignores. `[TIA pp. 9-10]` `[Stella §12.0]`

The game condenses all of this into one byte, `Input`:

| Bit | Meaning | Convention |
|-----|---------|------------|
| D7-D4 | the four directions, both joysticks merged | 0 = pressed |
| D3 | fire | 1 = pressed |

The directions keep the hardware's active-low convention; the fire bit flips
to active-high, because `UpdateFire` wants to test "pressed" with a single
`and`. Both conventions share one byte. `[6502 Card p. 1]`

## The code

The full listing is in
[`examples/ch23/SimpleInvaders.asm`](examples/ch23/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
FIRE_BIT                       EQU 8
```

### In the variables

```asm
Input                          .byte
```

### In Start

```asm
    lda #HIDDEN_ROW
    sta ShotY
```

### In the overscan

```asm
    TIMER_SETUP 28
    jsr ReadInput
    jsr UpdateFire
    jsr UpdateShot
    TIMER_WAIT
```

### The new routines

```asm
ReadInput
    lda SWCHA
    sta Temp
    asl
    asl
    asl
    asl
    and Temp
    sta Input
    lda #0
    bit INPT4
    bpl .ReadInput_Fire
    bit INPT5
    bmi .ReadInput_NoFire
.ReadInput_Fire
    lda #FIRE_BIT
.ReadInput_NoFire
    ora Input
    sta Input
    rts
```

```asm
UpdateFire
    lda Input
    and #FIRE_BIT
    beq .UpdateFire_Done
    lda ShotY
    cmp #HIDDEN_ROW
    bne .UpdateFire_Done
    lda PlayerX
    clc
    adc #3
    sta ShotX
    lda #SHOT_START_ROW
    sta ShotY
.UpdateFire_Done
    rts
```

## Line by line

### `FIRE_BIT                       EQU 8`

Bit 3 of `Input`. The number 8 works both as a mask and as the value to store
when the button is pressed.

### `Input                          .byte`

The one byte every other routine reads. The kernel never touches it - only
the overscan logic does.

### `lda #HIDDEN_ROW` / `sta ShotY`

The shot starts hidden. Chapter 22 launched one shot on power-up; now the
fire button does, so `Start` just puts the shot away.

### `lda SWCHA`

Read both joysticks. `[Stella §5.3]`

### `sta Temp`

Keep the raw byte. It is needed twice: shifted and unshifted.

### `asl` four times

Shift joystick 1's nibble - bits D3 through D0 - up into D7 through D4. Each
`asl` moves every bit one place left and pushes the old D7 off the end, so
after four shifts only the second joystick's directions remain, in the top
nibble. `[6502 Card p. 1]`

### `and Temp`

Merge the two joysticks. A direction bit survives only when *both* joysticks
have that switch open - a `1` in both the shifted and the unshifted byte. If
either stick presses a direction, the merged bit becomes `0`. Either
controller can steer. `[6502 Card p. 1]`

### `sta Input`

Store the direction bits. The fire bit, still zero, will be merged next.

### `lda #0`

Clear `A`. The no-fire path relies on `A` being zero when it reaches the
final `ora`.

### `bit INPT4`

Test the button without touching `A`. `bit` copies bit 7 of the operand into
the `N` flag - exactly the bit the trigger lives on. `[TIA pp. 9-10]`

### `bpl .ReadInput_Fire`

The button is pressed when its bit is `0`, and `0` in bit 7 means `N` is
clear - so `bpl`, branch on plus, branches on a pressed button. `[6502 Card
p. 1]`

### `bit INPT5` / `bmi .ReadInput_NoFire`

The right-hand button, same trick in reverse: not pressed means `N` set, and
`bmi` skips the fire bit. Either button fires the shot.

### `.ReadInput_Fire` / `lda #FIRE_BIT`

Both-button path: load the fire bit.

### `.ReadInput_NoFire` / `ora Input` / `sta Input`

Merge the fire bit into the directions. `ora` sets bit 3 without touching the
rest - the two conventions coexist in the one byte.

### `jsr ReadInput` in the overscan

Sample the controllers once per frame, inside the overscan timer window. The
result is stable for the whole frame.

### `lda Input` / `and #FIRE_BIT` / `beq .UpdateFire_Done`

Is the button down? `and` keeps only bit 3; zero means no fire, and the
routine exits.

### `lda ShotY` / `cmp #HIDDEN_ROW` / `bne .UpdateFire_Done`

Is the slot free? One shot at a time - if a shot is already in flight,
nothing happens. This is what keeps the button from stacking shots every
frame.

### `lda PlayerX` / `clc` / `adc #3` / `sta ShotX`

Place the new shot at the ship's left edge plus 3 pixels - roughly the ship's
nose, since the ship bitmap is 8 pixels wide with its body in the middle.

### `lda #SHOT_START_ROW` / `sta ShotY`

Spawn the shot at row 65, just above the ship's window.

### `.UpdateFire_Done` / `rts`

All three exits meet here.

## Why the shot moves on the frame it spawns

The overscan calls `UpdateFire` and then `UpdateShot`:

```asm
    jsr ReadInput
    jsr UpdateFire
    jsr UpdateShot
```

A newly spawned shot sits at row 65 for a fraction of a frame, then
`UpdateShot` immediately subtracts 3 - the kernel's first drawn row is 62.
The game accepts this: the shot is moving the moment it exists. The real
game runs the two calls in the same order. `[Stella §3.2]`

## Reused lines

The frame skeleton, the kernel, `UpdateShot`, `SetObjectXPos`,
`SelectSprites`, `BuildPlayfield`, `PrepareHud`, and the data tables are
unchanged from Chapter 22. The full listing is in
[`examples/ch23/SimpleInvaders.asm`](examples/ch23/SimpleInvaders.asm).

## Cycle ledger

`ReadInput` costs about 40 cycles - five loads and stores, four shifts, two
`bit` tests - and `UpdateFire` about 25. Both run in the overscan, inside the
timer window, and never touch the kernel budget. The frame stays at 262
lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch23/`:

```sh
make
stella SimpleInvaders.bin
```

Press the fire button - joystick button or keyboard fire in Stella. A shot
launches from the ship, climbs, and disappears. Press again for another.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. No shot appears until the button is pressed.
3. A press spawns one shot at the ship's nose.
4. The shot climbs and hides; a second press fires again.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `SWCHA` | Both joysticks, `0` = pressed |
| `INPT4`/`INPT5` | The two fire buttons, read on D7 |
| The shift-and-merge | `asl` four times, then `and` |
| `bit` | Tests D7 through the `N` flag |
| The `Input` byte | Directions active-low, fire active-high |
| `UpdateFire` | Spawns only when the slot is free |
| `FIRE_BIT` | Bit 3 of `Input` |

## Exercises

1. Change `FIRE_BIT` to 1. Which joystick directions now launch a shot?
2. Remove the `cmp #HIDDEN_ROW` test. Describe what the button does now.
3. Change the shot's `adc #3` to `adc #10`. Where does the shot appear?
4. Make only `INPT5` fire, never `INPT4`. Which instructions change?
5. Explain why `lda #0` must come before `bit INPT4`.
6. Predict what the next chapter must add so the joystick can move the ship.

## Next

[Chapter 24 - The Joystick](chapter-24-the-joystick.md)

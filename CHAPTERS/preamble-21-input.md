# Preamble 21 - Input

> **Before you start:** [Preamble 20 - Sound](preamble-20-sound.md)
>
> **Goal:** know the console's two input paths - the joysticks through
> `SWCHA`, the buttons through `INPT4`/`INPT5` - and the one byte the game
> condenses them into.

## What you'll learn

The 2600's controllers arrive through two chips: the joystick switches
through the RIOT's `SWCHA`, the fire buttons through the TIA's `INPT4` and
`INPT5`. This preamble covers both paths and the game's `Input` byte.
`[Stella §5.3, §12.0]` `[TIA pp. 9-10]`

There is no code to build in this preamble. Use the Chapter 23 ROM as a
reference while you read.

## The joysticks: SWCHA

`SWCHA` at `$280` packs both joysticks into one byte: `[Stella §5.3]`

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

A `0` means the switch is closed - pressed. The game's own convention
stays active-low through the whole input path. `[Stella §5.3]`

## The buttons: INPT4 and INPT5

The two fire buttons come through the TIA's latched input ports, read on
bit 7: `INPT4` at `$3C`, `INPT5` at `$3D`. Pressed is `0` here too. The
game tests them with `bit`, which copies the operand's bit 7 into the `N`
flag without touching the accumulator: `[TIA pp. 9-10]` `[Stella §12.0]`

```asm
    lda #0
    bit INPT4
    bpl .ReadInput_Fire
```

`bpl` - branch on plus - branches when `N` is clear, and `N` is clear when
the button reads 0. Pressed, in other words. `[6502 Card p. 1]`

The ports can be latched - `VBLANK` bit 6 enables the latches - but the
game writes 2 to the register, so bit 6 stays 0: the latches sit
disabled, and the buttons read live, once per frame. The game's poll
needs nothing more. `[Stella §12.0]`

## The console switches: SWCHB

`SWCHB` at `$282` carries the console's own switches: difficulty on D7 and
D6, color/black-and-white on D3, game select on D1, reset on D0 - `0`
meaning pressed throughout. The game reads only reset: `lsr SWCHB / bcc
Start`, one test per frame. `[Stella §4.1]`

## The Input byte

`ReadInput` condenses everything into one byte, the game's only input
state:

| Bit | Meaning | Convention |
|-----|---------|------------|
| D7-D4 | the four directions, both joysticks merged | 0 = pressed |
| D3 | fire | 1 = pressed |

The merge is a shift-and-AND: the second joystick's nibble shifts up four
places and ANDs with the first, so a direction survives only when *both*
joysticks release it - either stick can steer. The fire bit flips to
active-high so `UpdateFire` can test it with a single `and`. `[6502 Card
p. 1]`

## Checkpoint

You can answer, without looking:

1. Which register reads the joysticks, and which reads the buttons?
2. What does `0` mean in every input register?
3. Which flag does `bit INPT4` set, and which branch follows?
4. Which bit would enable the button latches, and why does the game
   leave them off?
5. Why does the game merge the two joysticks with an AND?

## Exercises

1. Trace `ReadInput` for `SWCHA` = `%01111111` - which direction is
   pressed?
2. Why is the fire bit stored active-high while directions stay
   active-low?
3. Which `SWCHB` bit would the game read for a pause feature?
4. Press both joysticks' right buttons and explain the merge's result.
5. Predict the `Input` byte for a held button and a held left.

## Next

[Preamble 22 - The Timer](preamble-22-the-timer.md)

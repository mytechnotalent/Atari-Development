# Preamble 4 - The TIA

> **Before you start:** [Preamble 3 - The 6532 RIOT](preamble-03-the-6532-riot.md)
>
> **Goal:** know the TIA's objects - playfield, players, missiles, ball -
> and its senses - color, collision, sound, input - as the one chip that
> turns registers into a picture.

## What you'll learn

The TIA - Television Interface Adapter - is the console's miracle and its
tyrant. It has no frame buffer: it draws the picture one scanline at a time,
from the registers the CPU writes at the exact moment the beam needs them.
Everything this book teaches is downstream of that fact. `[Stella §1.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The object model

The TIA can show five kinds of moving things and one background:

| Object | Registers | Shape |
|--------|-----------|-------|
| Playfield | `PF0`, `PF1`, `PF2`, `CTRLPF` | 20 background pixels per half |
| Player 0 | `GRP0`, `COLUP0`, `NUSIZ0` | 8 pixels, 1/2/3 copies, 3 sizes |
| Player 1 | `GRP1`, `COLUP1`, `NUSIZ1` | the same |
| Missile 0 | `ENAM0`, `NUSIZ0` bits 4-5 | 1 pixel, 1/2/4/8 clocks wide |
| Missile 1 | `ENAM1`, `NUSIZ1` bits 4-5 | the same |
| Ball | `ENABL`, `CTRLPF` bits 4-5 | 1 pixel, 1/2/4/8 clocks wide |

`[Stella §5.0, §6.1, §6.2, §6.3]`

Players are the real sprites: an 8-bit register scanned bit 7 through bit 0,
a 1 drawing the player's color and a 0 the background. Missiles and the ball
are one-bit objects with an enable bit. `[Stella §6.1, §6.3]`

## The playfield

The playfield is the background pattern: 20 bits written through three
registers - `PF0`'s four, `PF1`'s eight, `PF2`'s eight. The TIA scans it
over the left half of the screen; the right half is a duplicate or a
reflection, chosen by `CTRLPF` bit 0. Two more `CTRLPF` bits matter later:
bit 1 gives each half its own player's color - score mode - and bit 2 puts
the playfield in front of the players. `[Stella §5.0, §9.0]`

## Color

Every color register is one byte with three parts: four hue bits (16 phases
around the color wheel), three luminance bits (8 brightnesses), and a
discarded bit 0 - 128 colors in all. `COLUP0` colors player 0 and missile 0;
`COLUP1` player 1 and missile 1; `COLUPF` the playfield and ball; `COLUBK`
the background. `[Stella §4.0]` `[TIA p. 11]`

Hue 0 is gray, hue 1 is gold - its phase matches the color burst - and hues
2 through 15 walk the wheel. The game's palette spends these facts: a gold
ship, the HUD colors, and 84 enemy colors drawn from twelve
hues in seven luminances. `[TIA p. 11]`

## Collisions

The TIA watches fifteen pairs of objects and latches any overlap. The
latches are read two bits at a time on D6 and D7 - `CXM0P` reports
missile 0 against each player, `CXP0FB` player 0 against playfield and
ball, and so on - and `CXCLR` clears them all. `[Stella §10.0]`

The game reads none of them. It knows where everything is, so it tests
coordinates instead - a design choice the book will explain when the shot
meets the enemy. `[Stella §10.0]`

## Sound

Two identical, independent audio circuits. Each has a five-bit frequency
divider (`AUDF`) that divides a 30 kHz reference by 1 through 32, a four-bit
control (`AUDC`) that selects the noise-tone generator's feedback taps, and
a four-bit volume (`AUDV`) where zero is off. `[TIA p. 12, p. 13]`
`[Stella §11.0]`

The game's four sounds are eleven lines of assembly total - the recipes are
in Appendix 09.

## Input

Six TIA ports read controllers on bit 7: `INPT0`-`INPT3` the paddles,
`INPT4` and `INPT5` the two fire buttons. The joystick directions do not
enter through the TIA at all - they come through the RIOT's `SWCHA`.
`[TIA pp. 9-10]` `[Stella §12.0]` `[Stella §5.3]`

## The tyrant's rule

None of these registers means anything without timing. The TIA has no
memory of the picture: when the beam reaches a sprite's row, whatever is in
`GRP0` is what shows. The CPU must write every register at the right
scanline, every frame, forever. That is why the 2600 has a *kernel* - the
program loop that runs in time with the beam - and why this book spends so
many pages on cycles. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. Why does the 2600 need a kernel?
2. Which registers draw a player, and which draw the playfield?
3. What do the three `CTRLPF` bits the game uses do?
4. How many colors does a color byte address, and what is hue 1?
5. Which two TIA registers read the fire buttons?

## Exercises

1. List the TIA registers the game writes for a single row of the kernel.
2. A missile is 1 pixel wide by default. Which bits stretch it to 8?
3. Which collision latch would report the shot touching the enemy, and why
   does the game not read it?
4. Which color register would a second player's score digit need?
5. Predict which TIA register the book's first ROM writes most often.

## Next

[Preamble 5 - Binary and Hexadecimal](preamble-05-binary-and-hexadecimal.md)

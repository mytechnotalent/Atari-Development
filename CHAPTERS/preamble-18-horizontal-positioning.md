# Preamble 18 - Horizontal Positioning

> **Before you start:** [Preamble 17 - Missiles and the Ball](preamble-17-missiles-and-the-ball.md)
>
> **Goal:** know how a 2600 object lands at a column - the reset strobes,
> the fine-motion registers, and the `HMOVE` that applies them.

## What you'll learn

Every object on the 2600 starts the line at the left edge. Putting it
somewhere else takes two cooperating mechanisms: a coarse reset strobe and
a fine motion offset. This preamble covers both - the machinery behind
`SetObjectXPos`. `[Stella §7.0, §8.0]`

There is no code to build in this preamble. Use the Chapter 8 ROM as a
reference while you read.

## The coarse reset

Each object has a reset strobe - `RESP0`, `RESP1`, `RESM0`, `RESM1`,
`RESBL` - and writing it starts the object's horizontal counter at that
instant. Strobe during the horizontal blank and the object appears at the
left; time the strobe during the line and it appears wherever the beam
was. `[Stella §7.0]`

The timing granularity is 15 color clocks. The counter itself is 0-39 -
40 counts at one quarter of the color clock, 160 clocks of travel - and
the strobes can fire at 15-clock intervals. `[TIA Notes]`

One more offset is built in: the player appears about five pixels right of
the reset point - four clocks to reset the counter, four to decode, one to
latch. `[TIA Notes, "CPU Clock to Player Pixel Table"]`

## The fine motion

Between the 15-clock positions, a motion register fine-tunes: `HMP0`,
`HMP1`, `HMM0`, `HMM1`, `HMBL` - four-bit values from +7 to -8 in two's
complement. `[Stella §8.0]`

The values are not applied until `HMOVE` is strobed - and `HMOVE` must
immediately follow a `WSYNC`. The strobe extends the blanking by 8 clocks
(moving everything right eight pixels) and then stuffs 0-15 extra clocks
per object (moving each one left by its value's complement). Afterward,
the motion registers must rest untouched for at least 24 cycles.
`[Stella §8.0]` `[TIA Notes, "Playing with the HMOVE registers"]`

## The recipe the game uses

`SetObjectXPos` combines both halves into one routine:

```asm
    sta WSYNC
    sec
.SetObjectXPos_Div15
    sbc #15
    bcs .SetObjectXPos_Div15
    eor #7
    asl
    asl
    asl
    asl
    sta HMP0,Y
    sta RESP0,Y
    rts
```

The repeated subtracts split the position into a coarse count and a
remainder; the `eor #7` and four shifts convert the remainder to a motion
value; the two stores set both the fine offset and the reset strobe, with
`Y` selecting the object's register pair. `[Stella §7.0, §8.0]`

## The game's four objects

The vertical blank positions all four through the one routine:

| Object | `Y` | Pair |
|--------|----:|------|
| The ship | 0 | `HMP0`/`RESP0` |
| The enemy | 1 | `HMP1`/`RESP1` |
| The shot | 2 | `HMM0`/`RESM0` |
| The bomb | 3 | `HMM1`/`RESM1` |

Then one `WSYNC` and one `HMOVE` apply every motion value at once - all
four objects move together on the same line. `[Stella §8.0]`

## Checkpoint

You can answer, without looking:

1. What does a reset strobe do, and at what granularity?
2. How far right of the reset point does a player appear, and why?
3. What is the range of a motion register's value?
4. What two rules constrain `HMOVE`?
5. How does `Y` select the object in `SetObjectXPos`?

## Exercises

1. Position an object by hand: pick a column, compute its coarse count and
   remainder like the routine does.
2. What motion value moves an object three pixels left?
3. Why must `HMOVE` follow `WSYNC`, and what happens if it does not?
4. Which register would clear all motion values at once?
5. Watch `HMP0` in Stella while the ship moves - why does it stay constant?

## Next

[Preamble 19 - Collisions](preamble-19-collisions.md)

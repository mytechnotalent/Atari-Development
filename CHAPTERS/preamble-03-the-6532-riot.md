# Preamble 3 - The 6532 RIOT

> **Before you start:** [Preamble 2 - The 6507 CPU](preamble-02-the-6507-cpu.md)
>
> **Goal:** know the 6532's three gifts - 128 bytes of RAM, the interval
> timer, and the switch ports - well enough to read every `TIM64T` and
> `SWCHA` in the game.

## What you'll learn

The 2600 has three chips: the 6507 runs the program, the TIA draws the
picture, and the 6532 - the RAM, I/O, and Timer chip, called the RIOT -
holds the program's memory and its sense of time. This preamble covers the
RIOT's three faces. `[FSM 1983 §1]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The RAM: 128 bytes

The RIOT's most important gift is the machine's only RAM: 128 bytes at
`$80-$FF`. That is the whole workspace - variables and stack share it.
`[Stella §3.0]`

```text
$80   variables, growing up
$FF   stack, growing down
```

The game's own layout, exactly:

| Region | Bytes | What lives there |
|--------|------:|------------------|
| `$80-$8F` | 16 | score, lives, digit offsets, digit color |
| `$90-$AF` | 32 | the four HUD tables |
| `$B0-$C5` | 22 | the kernel's row and band state |
| `$C6-$D9` | 20 | the objects: positions, pointers, timers |
| `$DA-$F4` | 27 | states, input, random, sound, background |
| `$F5-$FF` | 11 | the stack |

`[Stella §3.0]`

The stack's eleven bytes cover the game's deepest call chain - five `JSR`s,
ten pushed addresses - with one to spare. The layout is not accidental; it
is the budget. `[Stella §3.0]`

## The interval timer

The RIOT's timer is a countdown with a selectable scale. Writing a count to
one of four registers starts it: `[Stella §3.1]`

| Register | Address | One count is |
|----------|---------|--------------|
| `TIM1T` | `$294` | 1 CPU cycle |
| `TIM8T` | `$295` | 8 CPU cycles |
| `TIM64T` | `$296` | 64 CPU cycles |
| `T1024T` | `$297` | 1024 CPU cycles |

Reading `INTIM` at `$284` reports what is left. `[Stella §3.1]`

The game always writes `TIM64T` - at 64 cycles per count, a count of 29
spans 2,204 cycles, which is the overscan's window. The book's `TIMER_SETUP`
macro hides the write; `TIMER_WAIT` hides the read. `[Stella §3.2]`

One edge behavior matters. At zero the counter holds 0 for one interval,
then flips to `$FF` and decrements once per clock. A wait loop that checks
for exactly zero is therefore safe - the flip never looks like zero.
`[Stella §3.2]`

The game's two windows:

| Window | Count | Cycles | Lines |
|--------|------:|-------:|------:|
| Vertical blank | 37 | 2,368 | 37 |
| Overscan | 29 | 1,856 | 29 |

`[Stella §3.2]`

## The I/O ports

The RIOT also owns the ports that read the controllers and the console
switches: `[Stella §4.0]`

| Register | Address | Reads |
|----------|---------|-------|
| `SWCHA` | `$280` | both joysticks |
| `SWACNT` | `$281` | the port's data direction |
| `SWCHB` | `$282` | the console switches |
| `SWBCNT` | `$283` | the port's data direction |

`SWCHA` packs eight joystick bits: D7 through D4 are joystick 0's right,
left, down, up; D3 through D0 are joystick 1's. A `0` means the switch is
closed - pressed. `[Stella §5.3]`

`SWCHB` carries the console switches: D7 and D6 the difficulty settings, D3
the color/black-and-white switch, D1 game select, D0 game reset - `0`
meaning pressed here too. The game reads only reset: `lsr SWCHB` shifts bit
0 into the carry, and the frame's reset check jumps back to `Start` when it
is 0. `[Stella §4.1]`

## Why the RIOT matters to this book

Three quiet jobs: hold the variables, clock the frame's two windows, and
report the switches. Everything else in the game is the 6507 and the TIA -
which is why the book can treat the RIOT as infrastructure and spend its
pages on the picture. But the infrastructure is load-bearing: no RAM, no
variables; no timer, no blank; no ports, no player. `[Stella §3.0]`

## Checkpoint

You can answer, without looking:

1. How much RAM does the 2600 have, and at what addresses?
2. Which direction does the stack grow? Which way do variables grow?
3. What does writing `TIM64T` do, and what does `INTIM` report?
4. Which register does the game use for its two timer windows, and why?
5. What does a `0` in `SWCHA` mean, and where does game reset live?

## Exercises

1. Compute the cycle count for a `TIM64T` value of 10.
2. Compute the `TIM64T` count that spans exactly one 262-line frame.
3. Trace the game's reset path: which register does `lsr SWCHB` read, and
   which flag does `bcc` test?
4. Why does the stack pointer and the variable space never collide in this
   game?
5. Find `TIMER_SETUP` in `macro.h` and identify the register it writes.

## Next

[Preamble 4 - The TIA](preamble-04-the-tia.md)

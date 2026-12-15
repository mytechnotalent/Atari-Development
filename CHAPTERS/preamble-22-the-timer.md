# Preamble 22 - The Timer

> **Before you start:** [Preamble 21 - Input](preamble-21-input.md)
>
> **Goal:** know the RIOT's interval timer - the four scales, the read-back,
> and the two windows the game frames its picture with.

## What you'll learn

The CPU needs to know when regions of the frame end, and it has no
peripheral for that except one: the RIOT's interval timer. This preamble
covers the timer's four scales and the edge behavior the game's wait loop
relies on. `[Stella §3.1, §3.2]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## Writing a countdown

Writing a value to one of four registers starts the countdown: `[Stella
§3.1]`

| Register | Address | One count is |
|----------|---------|--------------|
| `TIM1T` | `$294` | 1 CPU cycle |
| `TIM8T` | `$295` | 8 CPU cycles |
| `TIM64T` | `$296` | 64 CPU cycles |
| `T1024T` | `$297` | 1024 CPU cycles |

The game always uses `TIM64T`. At 64 cycles per count - and 76 cycles per
scanline - the count is almost the line count, which is the entire trick:
a count of 37 spans the vertical blank's window, a count of 29 the
overscan's. `[Stella §3.1, §3.2]`

## Reading it back

`INTIM` at `$284` reports the count remaining. The `TIMER_WAIT` macro is
nothing but this:

```asm
.TimerWait
    lda INTIM
    bne .TimerWait
```

Poll until zero. `[Stella §3.1]`

The wait is safe because of the counter's edge behavior: at zero the
counter holds 0 for one interval, then flips to `$FF` and decrements once
per clock. The flip never looks like zero, so the poll cannot be fooled -
when `INTIM` reads 0, the window has genuinely ended. `[Stella §3.2]`

## The game's two windows

| Window | Count | Cycles | What runs inside |
|--------|------:|-------:|------------------|
| Vertical blank | 37 | 2,368 | `VerticalBlank`: the picture's preparation |
| Overscan | 29 | 1,856 | `UpdateGame`: the game's whole logic tick |

The blank and overscan are the frame's two breathing rooms: everything
that is not the kernel runs on the timer's schedule, generous and exact.
`[Stella §3.2]`

## What the timer does not do

The timer never runs the kernel. The visible picture is synchronized by
`WSYNC` and counted by the kernel itself - a countdown cannot place a
register write on an exact scanline, only mark a duration. The game's
split is therefore: timers for the regions, `WSYNC` for the lines.
`[Stella §3.2]`

## Checkpoint

You can answer, without looking:

1. Which four registers start the timer, and at what scales?
2. Why is `TIM64T`'s count nearly equal to the line count?
3. What does `INTIM` report?
4. What is the counter's behavior at zero, and why does it make polling
   safe?
5. Why does the kernel not run on the timer?

## Exercises

1. Compute the cycle span of `TIM64T` values 10, 37, and 64.
2. Which register would give one-cycle precision, and why is it useless
   for the frame?
3. Trace `TIMER_WAIT` for an `INTIM` that reads `$FF` - why is it safe?
4. What would happen if the overscan's count were 40?
5. Explain why the blank's window is longer than the overscan's.

## Next

[Preamble 23 - The Stack](preamble-23-the-stack.md)

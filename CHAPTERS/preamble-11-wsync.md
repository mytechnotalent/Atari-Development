# Preamble 11 - WSYNC

> **Before you start:** [Preamble 10 - The Frame Loop](preamble-10-the-frame-loop.md)
>
> **Goal:** know the one register that gives the CPU a clock - what writing
> `WSYNC` does, when the CPU wakes, and how the 76-cycle budget follows.

## What you'll learn

The 6507 has no way to ask the beam where it is. `WSYNC` is the next best
thing: a way to stop and be released on the beam's schedule. Every
scanline of the kernel is synchronized by it, and every cycle count in the
book is counted against it. `[Stella §3.2]` `[TIA p. 3]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## What WSYNC does

`WSYNC` is a one-bit latch at `$02`. Writing anything to it halts the CPU
through the `RDY` line. The CPU stays halted until the leading edge of the
next horizontal blank, when the TIA clears the latch and releases it - at
the very start of the 68-clock blanking interval, before the beam reaches
the visible picture. `[Stella §3.2]` `[TIA p. 3]`

In one line:

```asm
    sta WSYNC
```

Whatever the CPU was doing, it now waits - free of charge, exact to the
clock - until the next scanline begins. `[Stella §3.2]`

## The 76-cycle budget

The release happens once per line, and a line is 76 cycles. So between one
`WSYNC` release and the next, the CPU has at most 76 cycles of work before
the beam outruns it. The kernel's accounting is that simple:

```text
work before sta WSYNC   ->  the wait begins
release at line start
work before next WSYNC  ->  must fit in 76 cycles, or the beam wins
```

If the work exceeds 76 cycles, the next `WSYNC` releases one line later,
and the row it was drawing stretches across an extra scanline - the
"slip" the book counts in the frame's budget. `[Stella §3.2]`

## The horizontal counter behind it

The TIA's horizontal counter runs 0 through 56 and wraps - 57 counts, each
of four color clocks, totaling the line's 228. The blanking interval the
counter drives is exactly when `WSYNC` releases. `[TIA Notes, "Horizontal
Sync Counter"]`

## Where the game writes it

Three places, three jobs:

1. **The kernel, twice per row.** The first `sta WSYNC` starts the row's
   first line; the second starts its second - the two-line habit.
2. **`SetObjectXPos`.** One `WSYNC` before the divide loop, so the coarse
   position lands on a stable line boundary.
3. **Before `HMOVE`.** The motion strobe must immediately follow a `WSYNC`
   to apply cleanly. `[Stella §8.0]`

Every one is a rendezvous: the CPU and the beam meeting at a known place.

## WSYNC is not a timer

`WSYNC` waits for an edge, not a duration. If the CPU arrives early, it
waits; if it arrives late, it waits for the *next* line. That asymmetry is
the whole discipline: the kernel must never be late, and the way to prove
it is the cycle ledger every chapter keeps. `[Stella §3.2]`

## Checkpoint

You can answer, without looking:

1. What does writing `WSYNC` do, and when is the CPU released?
2. How many cycles are between consecutive `WSYNC` releases, and why?
3. What happens when the kernel's work exceeds the budget?
4. Name the game's three `WSYNC` sites and their jobs.
5. Why is `HMOVE`'s `WSYNC` not optional?

## Exercises

1. In the Chapter 1 ROM, find each `sta WSYNC` and count the cycles between
   them on paper.
2. What would a kernel look like with one `WSYNC` per row instead of two?
3. If a row's work is 80 cycles, on which scanline does its second `WSYNC`
   release?
4. Why does `SetObjectXPos` need its own `WSYNC`?
5. Predict how the frame length changes if one kernel row loses a `WSYNC`.

## Next

[Preamble 12 - The Kernel](preamble-12-the-kernel.md)

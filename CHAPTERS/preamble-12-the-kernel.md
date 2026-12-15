# Preamble 12 - The Kernel

> **Before you start:** [Preamble 11 - WSYNC](preamble-11-wsync.md)
>
> **Goal:** know what a kernel is, why the 2600 demands one, and the
> two-line habit that makes the game's kernel possible.

## What you'll learn

The word *kernel* means something specific on the 2600: the program loop
that runs in step with the television beam, writing each scanline's
registers just before the beam draws them. It is the console's defining
technique, and the book's central subject. `[Stella §1.0]`

There is no code to build in this preamble. Use the Chapter 36 ROM as a
reference while you read.

## Why a kernel is necessary

The TIA has no frame buffer. It holds one scanline's worth of registers,
and the beam reads them as it passes. When the beam moves on, whatever was
in those registers is drawn - so to draw a *picture*, the CPU must change
the registers *in time with the beam*, line after line, for all 193
visible lines. That line-timed loop is the kernel. `[Stella §1.0]`

No other part of the game has this constraint. The overscan's logic can
run anywhere in its 29 lines; the kernel's writes must land on exact
scanlines, or the picture scrambles. `[Stella §1.0]`

## The two-line habit

One scanline gives the kernel 76 cycles. The game's row of work - the band
machine, two sprite windows, the missile tests - needs more than that. The
customary answer: update the TIA every *two* scanlines, doubling the CPU's
time per visual row. `[Stella §1.0]`

The game's row is that habit made concrete:

```text
line 1:  sta WSYNC, the band write, the sprite window tests
line 2:  sta WSYNC, the register writes, the missile tests
```

Two `WSYNC`s per row, two chances to fit the work. Each visual row is two
scanlines tall, and the book's cycle ledgers count both. `[Stella §1.0]`

## What the game's kernel draws

`VisibleFrame`'s kernel walks 81 rows, and each row it:

1. Writes the band's pattern and color, when the band changes.
2. Tests the player's and enemy's eight-row windows and loads their sprite
   rows.
3. Writes `GRP0`, `GRP1`, `ENAM0`, `ENAM1` on the row's second line.
4. Computes the next row's missile enables in the slack.
5. Counts down the row and band counters.

All of it in time with two `WSYNC`s per row - the whole game, redrawn from
nothing, sixty times a second. `[Stella §6.3]`

## The kernel's honest budget

The kernel's work does not always fit. The band-change rows exceed their
line and slip into a third scanline - eleven slips per frame, absorbed by
the frame's 193-line picture budget. The game neither hides the slips nor
optimizes them away; the frame accounts for them, which is the difference
between a kernel that works and one that is fragile. `[Stella §3.2]`

## Kernel vs. everything else

The book keeps the distinction sharp:

| Code | Constraint |
|------|------------|
| The kernel | exact scanlines, every frame |
| The blank and overscan | timer windows, generous |
| Start-up | once, no constraint |

Only the kernel is counted cycle by cycle. That is why the book's timing
chapters read like ledgers - the kernel's correctness is arithmetic.
`[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. What is a kernel, and why does the 2600 need one?
2. Why does the game update the TIA every two scanlines?
3. What five things does the game's kernel do per row?
4. What are the eleven slips, and where do they come from?
5. Which parts of the game are *not* cycle-counted, and why?

## Exercises

1. Count the two-line rows in one frame: how many are there?
2. Which row's work is the longest, and how many cycles does it take?
3. Why can the overscan's routines never fix a kernel that is late?
4. What would a one-line kernel have to give up in this game?
5. Watch the game in Stella and note which scanlines change color - the
   kernel's signature.

## Next

[Preamble 13 - Stella](preamble-13-stella.md)

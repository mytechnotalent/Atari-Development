# Preamble 10 - The Frame Loop

> **Before you start:** [Preamble 9 - The Template](preamble-09-the-template.md)
>
> **Goal:** know the game's outermost loop - `NextFrame` - and the four
> regions it drives, line by line.

## What you'll learn

Everything the game does happens inside one loop: draw a frame, run the
game's logic, draw the next frame. This preamble reads that loop - the
skeleton every later chapter hangs code on. `[Stella §3.3]`

There is no code to build in this preamble. Use the Chapter 36 ROM as a
reference while you read.

## The loop, complete

The shipped game's frame loop is one compact skeleton with two timer
windows:

```asm
NextFrame
    lsr SWCHB
    bcs .NextFrame_Run
    jmp Start
.NextFrame_Run
    VERTICAL_SYNC
    lda #2
    sta VBLANK
    TIMER_SETUP 37
    jsr VerticalBlank
    TIMER_WAIT
    lda #0
    sta VBLANK
    jsr VisibleFrame
    lda #2
    sta VBLANK
    TIMER_SETUP 29
    jsr UpdateGame
    TIMER_WAIT
    jmp NextFrame
```

Four regions, one loop, forever. `[Stella §3.3]`

## Line by line

### `lsr SWCHB` / `bcs .NextFrame_Run` / `jmp Start`

The reset switch, before anything else. `SWCHB` bit 0 is the switch, `0`
when pressed; `lsr` slides it into the carry. On a normal frame carry is
set, so `bcs` branches over the long `jmp Start` to `.NextFrame_Run`. When
reset is pressed carry is clear, the branch falls through, and `jmp Start`
reboots the game. `NextFrame` is more than a short branch's 127-byte reach
from `Start` because setup sits between them, so the nearby branch skips a
local trampoline that holds the long jump. `[Stella §4.1]` `[6502 Card p.
1]`

### `VERTICAL_SYNC`

The macro's three-line sync pulse: write bit 1 of `VSYNC`, wait two lines,
clear it. The television now knows a new picture begins. `[Stella §3.3]`

### `lda #2` / `sta VBLANK`

Blank the picture: bit 1 of `VBLANK` turns the beam's output off for the
beam's return to the top. The game uses 2 - bit 1 alone - so bit 6 stays
0, which leaves the fire-button latches disabled; the buttons are read
live instead. `[Stella §3.3, §12.0]`

### `TIMER_SETUP 37`

Start the RIOT's countdown: 37 counts of 64 cycles each - the vertical
blank's window. `[Stella §3.1]`

### `jsr VerticalBlank`

The blank's real work, in its own routine: clear the graphics, pick the
sprites and colors, rebuild the HUD, position all four objects, apply
`HMOVE`, and preload the first playfield band. The whole preparation for
the picture, inside the timer's budget. `[Stella §3.2]`

### `TIMER_WAIT`

Poll `INTIM` until the window ends. The blank takes exactly its 37 lines,
no more, no less. `[Stella §3.2]`

### `lda #0` / `sta VBLANK`

Turn the picture back on. The beam is at the top; the kernel is about to
race it down the screen.

### `jsr VisibleFrame`

The picture: the HUD's 20 lines, then the kernel's 81 rows, then `rts` -
the routine ends when the kernel does, and the frame's arithmetic makes
that exactly 193 lines. `[Stella §1.0]`

### `lda #2` / `sta VBLANK` / `TIMER_SETUP 29` / `jsr UpdateGame` / `TIMER_WAIT`

The overscan: blank the bottom of the screen, start the 29-line timer, and
run the game's whole logic tick - input, movement, collisions, sounds,
state - inside it. Every decision the game makes happens here, in the
dark. `[Stella §3.2]`

### `jmp NextFrame`

One frame finished. Begin the next. 262 lines, 19,912 cycles, sixty times
a second, from power-on until reset. `[6502 Card p. 1]`

## The loop's shape

Notice what is inside the loop and what is outside. `Start` runs once -
the initialization and start gate - then jumps to `NextFrame`, which runs
forever as the steady state. The four
regions are not suggestions; they are the television's schedule, and the
two timers make the CPU keep it. A game that drifts from these numbers
rolls, tears, or never syncs at all. `[Stella §3.3]`

## Checkpoint

You can answer, without looking:

1. Where does the reset check live, and which flag does it test?
2. What do the two `sta VBLANK` writes do, and why is the value 2?
3. Which two timers frame the picture, and with what counts?
4. What runs in the overscan?
5. Why does the loop end with `jmp NextFrame` instead of a branch?

## Exercises

1. Trace the frame on paper: which lines do the two `jsr`s occupy?
2. Why is the reset check inside the loop rather than an interrupt?
3. Change the overscan timer to 28 and rebuild. Measure the frame.
4. What would happen if `VBLANK` were never cleared?
5. Count the cycles of the loop's non-subroutine instructions.

## Next

[Preamble 11 - WSYNC](preamble-11-wsync.md)

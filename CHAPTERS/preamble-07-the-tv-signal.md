# Preamble 7 - The TV Signal

> **Before you start:** [Preamble 6 - The Memory Map](preamble-06-the-memory-map.md)
>
> **Goal:** know the NTSC picture's arithmetic - 228 clocks, 76 cycles, 262
> lines - and where VSYNC, VBLANK, the picture, and overscan fall in it.

## What you'll learn

The 2600 has no frame buffer. It draws the picture in real time, one line
after another, in step with the television's own beam. Every timing number
in this book follows from the television standard the console was built
for. This preamble sets those numbers down once. `[Stella §1.0, §3.1]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The line

A television draws one horizontal line at a time, left to right. The NTSC
line lasts 228 color clocks - the TIA's pixel clock at 3.58 MHz - and
divides in two: `[Stella §3.1]`

```text
68 color clocks   horizontal blank: the beam returns to the left
160 color clocks  visible picture
```

The 6507 runs at one third of the color clock - 1.19 MHz - so the same
line is 76 machine cycles: 228 divided by 3. One cycle moves the beam
three color clocks. `[Stella §3.2]` `[FSM 1983 §1]`

## The frame

The beam also sweeps vertically: 262 lines make one complete NTSC frame.
The game's frame divides those lines into four regions: `[Stella §3.3]`

| Region | Lines | Purpose |
|--------|------:|---------|
| VSYNC | 3 | tell the television a new picture begins |
| VBLANK | 37 | the beam returns to the top, nothing shows |
| Picture | 193 | the game's kernel draws the visible lines |
| Overscan | 29 | the bottom blank, where the game logic runs |

`[Stella §3.3]`

The picture's 193 lines are the book's own accounting: 20 HUD lines, 162
playfield lines - 81 rows of two - and 11 slip lines the kernel's timing
needs. Every other region's number is the television's. `[Stella §3.2]`

## VSYNC and VBLANK

The TIA drives the sync directly. `VSYNC`'s bit 1 starts the three-line
vertical sync pulse; clearing it ends the pulse. `VBLANK`'s bit 1 then
holds the picture off for the beam's return. The game writes both through
macros:

```asm
    VERTICAL_SYNC
    lda #2
    sta VBLANK
```

`[Stella §3.3]`

## The CPU's view

The 6507 sees the frame as 19,912 cycles - 262 lines of 76. The game
spends them like a budget:

```text
3 lines    228 cycles   the sync
37 lines   2,812 cycles  the blank and its preparation
193 lines  14,668 cycles the kernel
29 lines   2,204 cycles  the overscan tick
```

The two timers - `TIM64T` counts of 37 and 29 - mark the blank and the
overscan, so the CPU never counts lines by hand except where the kernel
needs it. `[Stella §3.2]`

## PAL, for completeness

A PAL console draws 312 lines - 48 of blank, 228 of kernel, 36 of overscan
- and SECAM consoles map luminance to fixed colors. The game targets NTSC;
the book's numbers are NTSC's. `[Stella PAL/SECAM]`

## Why this preamble exists

Every chapter from here on counts. The two-line habit exists because 76
cycles is barely enough for one object. The 262-line total is the
checkpoint every example ROM must pass. The 193 picture lines explain why
the game's frame can absorb eleven kernel slips. The television's
arithmetic is the book's arithmetic. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. How many color clocks are in one line, and how many are visible?
2. How many machine cycles are in one line? In one frame?
3. What are the four regions of the game's frame and their line counts?
4. Which register starts the vertical sync, and which blanks the picture?
5. Why does the game's picture use 193 lines instead of 192?

## Exercises

1. Multiply 29 by 76 and confirm the overscan's cycle count.
2. How many lines would the frame have if the picture were 192 lines?
3. Why do the timer counts 37 and 29 equal line counts?
4. Where in the frame does the CPU have the most free time, and what does
   the game do there?
5. Convert one visible line's 160 color clocks into machine cycles.

## Next

[Preamble 8 - DASM](preamble-08-dasm.md)

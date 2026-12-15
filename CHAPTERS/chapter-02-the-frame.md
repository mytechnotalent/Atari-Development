# Chapter 2 - The Frame

> **Before you start:** [Chapter 1 - Your First ROM](chapter-01-first-rom.md).
>
> **Goal:** prove that you control the frame by changing the background color
> halfway down the screen.

## What you'll build

The top half of the screen is blue. The bottom half is red. The boundary is a
clean horizontal line. That line exists because you changed `COLUBK` on a
specific scanline, and the TIA drew the new color on the next line.

The complete source is in
[`examples/ch02/SimpleInvaders.asm`](examples/ch02/SimpleInvaders.asm).

## New idea: the raster is a moving deadline

The television draws the picture line by line, from top to bottom, 60 times a
second. The beam is called the **raster**. The TIA does not store a picture; it
outputs whatever is in its registers at the moment the beam passes.

That gives you a superpower and a deadline at the same time:

- **Superpower:** change a register between two scanlines, and the picture
  changes at that line. You can draw bars, split colors, and build a HUD.
- **Deadline:** you have only **76 CPU cycles per scanline** (228 color clocks
  divided by 3). If your code is late, the beam has already moved on.

`WSYNC` is how you meet the deadline. Writing to `WSYNC` halts the CPU until the
start of the next scanline. The CPU resumes with a full line of time ahead of
it. `[Stella §3.2]`

In Chapter 1 the visible loop did nothing but wait. In this chapter it does one
useful thing: on one specific line, it changes `COLUBK`.

## The raster, in exact numbers

### The beam is the clock

The TIA's horizontal counter is a 6-bit polynomial counter. It counts 0-56 and
wraps, 57 counts per line. Each count is four color clocks, so a line is 228
color clocks. The visible part is 160 clocks; the blank part is 68. `[TIA
Notes, "Horizontal Sync Counter"]`

### `WSYNC` releases during horizontal blank

`sta WSYNC` does not wait for the visible line to start. It waits for the
*leading edge of horizontal blank*. The CPU then has the 68 blank clocks (about
22 CPU cycles) to set up the next line before the beam starts drawing. `[Stella
§3.2]`

That is why the color change is clean: `cpx`, `bne`, `lda`, and `sta COLUBK` all
execute inside horizontal blank, before the first visible pixel of the line.

### The 76-cycle budget

One line is 228 color clocks. The CPU runs one cycle every three color clocks,
so it has 76 cycles per line. The visible loop spends 8 cycles on `sta WSYNC`,
`dex`, and `bne`, then waits in `WSYNC` for the remaining 68 cycles. `[Stella
§3.2]` `[6502 Card p. 1]`

### The split is at line 97

`X` starts at 192 and counts down. The comparison `cpx #96` is true when `X`
reaches 96, which is the 97th pass through the loop. The first 96 visible lines
are blue; the remaining 96 are red.

### The color is latched

`COLUBK` holds the last value written. The TIA does not remember a frame; it
outputs the latched color on every line until the program changes it. `[Stella
§4.0]`

## The code

```asm
; =============================================================
; FILE: SimpleInvaders.asm
;
; DESCRIPTION:
; SimpleInvaders for the Atari 2600.
;
; BRIEF:
; A simple Space Invaders style shooter game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 1, 2026
; UPDATE DATE: December 14, 2026
; =============================================================


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PROCESSOR AND INCLUDES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    processor 6502
    include "vcs.h"
    include "macro.h"


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VARIABLES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    seg.u Variables
    org $80


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; CODE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    seg Code
    org $f000

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Start
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Reset entry point.
;
; @details Clears memory and sets the background color.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    lda #$84
    sta COLUBK

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; NextFrame
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Main frame loop.
;
; @details Runs vertical sync, vertical blank, the visible
;          picture, and overscan in order.
;
; @param   None
; @retval  None
NextFrame
    lsr SWCHB
    bcc Start
; 1 + 3 lines of VSYNC
    VERTICAL_SYNC
; 37 lines of underscan
    lda #2
    sta VBLANK
    TIMER_SETUP 36
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    ldx #192
.VisibleLoop
    sta WSYNC
    cpx #96
    bne .NoBar
    lda #$46
    sta COLUBK
.NoBar
    dex
    bne .VisibleLoop
; 29 lines of overscan
    lda #2
    sta VBLANK
    TIMER_SETUP 28
    TIMER_WAIT
; total = 262 lines, go to next frame
    jmp NextFrame


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

The frame skeleton is unchanged from Chapter 1. This section explains the five
lines that are new. The reused lines are recapped after it.

### `cpx #96`

`cpx` means "compare `X` with the operand." It subtracts the operand from `X`,
sets the flags, and throws away the result. `X` is not changed.

After `cpx #96`, the carry flag is set if `X >= 96`, and the zero flag is set if
`X == 96`. We only care about equality here, so the branch that follows uses the
zero flag. `[6502 Card p. 1]`

Why 96? The visible loop starts with `X = 192`. Each pass draws one line and
decrements `X`. When `X` reaches 96, half the lines are done. That is where we
change the color.

### `bne .NoBar`

`bne` means "branch if not equal," which is the same as "branch if the zero flag
is clear."

If `X` is not 96, we skip the color change and go to `.NoBar`. If `X` is 96, we
fall through and change the color.

The branch is two bytes and takes two cycles when it is not taken, three when
it is taken. It is a relative branch: it can only reach a label within −128 to
+127 bytes. `.NoBar` is a few bytes away, so it is fine. `[6502 Card p. 1]`

### `lda #$46`

Load the color byte `$46` into the accumulator. `$46` is hue 4 (red) at
luminance 6. We are about to paint the bottom half of the screen red.

The value is an immediate constant, so it is built into the instruction. There
is no memory read. `[6502 Card p. 1]`

### `sta COLUBK`

Store the accumulator into the background color register. The TIA latches the
new value. On the next scanline, the background is red.

The change happens early in the current line, shortly after `WSYNC`. The exact
pixel where the color changes depends on the cycle count of the instructions
between `WSYNC` and `sta COLUBK`. In Stella the split looks clean because the
change lands in or near horizontal blank. If you moved the change later in the
line, you would see a short blue segment at the start of the red line. `[Stella
§4.0]`

### `.NoBar`

This is a local label. Both paths - the path that changes the color and the path
that skips it - arrive here. The next instruction is `dex`, which decrements the
line counter and continues the loop.

The label is the merge point. Without it, the skip branch would have nowhere to
go.

## Cycle ledger

| Instruction | Cycles | Notes |
|-------------|-------:|-------|
| `sta WSYNC` | 3 | waits for horizontal blank |
| `cpx #96` | 2 | immediate compare |
| `bne .NoBar` | 3 taken / 2 not | branch |
| `lda #$46` | 2 | only on the split line |
| `sta COLUBK` | 3 | only on the split line |
| `dex` | 2 | every line |
| `bne .VisibleLoop` | 3 taken / 2 not | every line |

On an ordinary line the loop does 3 + 2 + 3 + 2 + 3 = 13 cycles of work before
`WSYNC` releases it, then waits. On the split line it does 3 + 2 + 2 + 2 + 3 +
2 + 3 = 17 cycles. Both are far below 76, so the line length is still set by
`WSYNC`. `[6502 Card p. 1]`

## Reused lines

These lines are identical to Chapter 1. They are listed here so the chapter is
complete; the deep explanation is in
[Chapter 1](chapter-01-first-rom.md#line-by-line).

| Line | What it does |
|------|--------------|
| `processor 6502` | Selects the 6502 instruction set |
| `include "vcs.h"` | Defines TIA and RIOT register names |
| `include "macro.h"` | Defines `CLEAN_START`, `VERTICAL_SYNC`, `TIMER_SETUP`, `TIMER_WAIT` |
| `seg.u Variables` / `org $80` | Places variables at the start of RAM |
| `seg Code` / `org $f000` | Places code at the start of the cartridge |
| `Start` | Reset entry point |
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the initial blue background |
| `NextFrame` | Top of the frame loop |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `lda #2` / `sta VBLANK` | Turns the beam off for vertical blank |
| `TIMER_SETUP 36` | Sets the timer for the vertical blank period |
| `TIMER_WAIT` | Waits for the timer, then aligns to a line |
| `lda #0` / `sta VBLANK` | Turns the beam on for the visible picture |
| `ldx #192` | Sets the visible line counter |
| `sta WSYNC` | Waits for the start of the next scanline |
| `dex` | Decrements the line counter |
| `bne .VisibleLoop` | Repeats until all 192 lines are drawn |
| `lda #2` / `sta VBLANK` | Turns the beam off for overscan |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan period |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Why the timers are 36 and 28

The Stella guide describes a frame as 3 VSYNC + 37 VBLANK + 192 visible + 30
overscan = 262 lines. `[Stella §3.3]` The macros in this book count boundaries
slightly differently:

- `VERTICAL_SYNC` emits **4** `WSYNC`s: three with `VSYNC` on, one with it off.
- `TIMER_SETUP 36` begins with a `WSYNC`; together with the trailing `WSYNC` in
  `TIMER_WAIT`, the vertical blank phase is **37** lines.
- The visible loop is **192** lines.
- `TIMER_SETUP 28` plus `TIMER_WAIT` is **29** lines.

The total is **4 + 37 + 192 + 29 = 262**. The boundary lines are counted in a
different phase than the manual's nominal split, but the TV only cares about
the total. This is why every timing chapter is verified in Stella.

## Build and run

From `examples/ch02/`:

```sh
make
stella SimpleInvaders.bin
```

You should see a blue top half and a red bottom half.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. Stella shows the blue/red split.
3. The frame is **262 scanlines**.
4. The split is at the halfway point, not at the top or bottom.

## What you learned

| Concept | What you did |
|---------|--------------|
| Raster | The beam draws line by line; the TIA has no frame buffer |
| `WSYNC` | Synchronized the CPU to the start of each scanline |
| `cpx` / `bne` | Compared the line counter and branched on equality |
| Mid-frame change | Changed `COLUBK` between two scanlines |
| Timing budget | Stayed within 76 cycles per line |
| Frame accounting | Verified 4 + 37 + 192 + 29 = 262 lines |

## Exercises

1. Move the split up: change `cpx #96` to `cpx #128`. Which half grows?
2. Move the split down: change `cpx #96` to `cpx #64`.
3. Add a third color. After the first change, test for another `X` value and
   write a different color byte.
4. Change the red to another palette entry and rebuild.
5. What happens if you move the `sta COLUBK` after `dex` instead of before it?
   Does the split move by one line?

## Next

[Chapter 3 - The Playfield](chapter-03-playfield.md)

# Chapter 3 - The Playfield

> **Before you start:** [Chapter 1 - Your First ROM](chapter-01-first-rom.md),
> [Preamble 2 - The 6507 CPU](preamble-02-the-6507-cpu.md)
>
> **Goal:** draw the first piece of the picture - a green stripe on the blue
> background - using the 20-bit playfield register.

## What you'll build

A blue screen with a green vertical stripe on each half. The stripe is 32
pixels wide, sits 16 pixels in from each edge, and runs the full height of the
screen.

The complete source is in
[`examples/ch03/SimpleInvaders.asm`](examples/ch03/SimpleInvaders.asm).

## New idea: a 20-bit register that redraws itself

Until now the screen was one color. To draw shapes you need the TIA's
**playfield**, a 20-bit register split across three write-only addresses:

| Address | Name | Bits | Pixels it covers |
|---------|------|------|------------------|
| `$0D` | `PF0` | 4 | 0-15, the left edge |
| `$0E` | `PF1` | 8 | 16-47 |
| `$0F` | `PF2` | 8 | 48-79 |

Each bit is four color clocks wide, so the 20 bits cover 80 pixels - exactly
the left half of the 160-pixel line. A `1` bit draws the playfield color
(`COLUPF`); a `0` bit draws the background (`COLUBK`). `[Stella §5.0]`
`[TIA pp. 3-4]`

Three things make the playfield different from a sprite:

1. **It is latched.** Write `PF0`, `PF1`, and `PF2` once, and the TIA draws
   the same pattern on every scanline until you write again. `[Stella §2.0]`
2. **It redraws from the left of every line.** The TIA scans the register
   starting at the end of horizontal blank on each line. `[Stella §5.0]`
3. **The right half is free.** The TIA duplicates the 20 bits on the right
   half, or mirrors them, depending on bit 0 of `CTRLPF`. `[Stella §5.0]`
   `[TIA pp. 3-4]`

Because of the latch, setting the playfield once in `Start` draws the stripe on
all 192 visible lines. That is the entire lesson of this chapter. The final
game replaces this with a kernel that rewrites the playfield every band, to
draw different rows with different colors.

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
; @details Clears memory and sets the colors and the playfield.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    lda #$84
    sta COLUBK
    lda #$C8
    sta COLUPF
    lda #%11111111
    sta PF1
    lda #0
    sta PF0
    sta PF2
    sta CTRLPF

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

The frame skeleton is unchanged from Chapter 1. These are the six new lines in
`Start`.

### `lda #$C8`

Load the color byte `$C8` into the accumulator. `$C8` is `%1100 1000`: hue 12
(green) in bits 7-4, luminance 4 in bits 3-1, and bit 0 ignored. The TIA
manual describes exactly this format: four bits select one of 16 colors, and
three bits select one of 8 luminance levels. `[TIA p. 11]` `[Stella §4.0]`

Why green for the stripe? Because the stripe is drawn with `COLUPF`, and green
reads clearly against the blue background. Any of the 128 palette entries would
work; the band chapters use `$32` and `$C8` for their playfield bands.

### `sta COLUPF`

Store the accumulator into the playfield color register. `COLUPF` is at `$08`
in the TIA's write-only window. It colors two objects at once: the playfield
and the ball. `[Stella §4.0]`

`vcs.h` maps the symbol to the address, so `sta COLUPF` assembles to a
three-byte, three-cycle absolute store of `$C8` to `$08`. `[vcs.h]` `[6502
Card p. 1]`

### `lda #%11111111`

Load the binary number `11111111` - 255 in decimal, `$FF` in hex. The `%`
prefix tells DASM the operand is binary. `[6502 Card p. 1]`

Each bit of `PF1` will become four pixels. Eight ones means 32 pixels of
playfield color, starting 16 pixels from the left edge, because `PF0` - the
first four bits - covers pixels 0-15.

### `sta PF1`

Store the pattern into `PF1`, at address `$0E`. `PF1` is the middle eight bits
of the 20-bit playfield register. `[Stella §5.0]`

The TIA does not draw this byte immediately. It latches the value. At the end
of horizontal blank on every following scanline, the TIA scans the full 20-bit
register left to right, drawing the playfield color wherever the bit is a `1`
and the background color wherever it is a `0`. `[Stella §5.0]` `[TIA pp. 3-4]`

### `lda #0`

Load zero into the accumulator, replacing the `$FF`.

### `sta PF0`

Clear `PF0`, address `$0D`. `PF0` holds the first four bits of the register,
the 16 pixels at the left edge. `CLEAN_START` cleared RAM, not the TIA
registers, so `PF0` could hold anything at power-up. Writing zero guarantees
the stripe starts cleanly. `[Stella §5.0]`

The TIA ignores the low four bits written to `PF0`; only bits 4-7 are used,
which is why `vcs.h` shows `PF0` as `xxxx 0000`. `[vcs.h]`

### `sta PF2`

Clear `PF2`, address `$0F`. `PF2` holds the last eight bits, pixels 48-79.
With `PF0` and `PF2` zero and `PF1` all ones, the register's pattern is a
32-pixel block in the middle of each half.

### `sta CTRLPF`

Clear `CTRLPF`, address `$0A`. Bit 0 of `CTRLPF` selects how the right half of
the line is drawn: `0` duplicates the 20 bits, `1` reflects them. `[Stella
§5.0]` `[TIA pp. 3-4]`

Writing zero also clears three other controls that the later chapters use:

| Bit | Name | This chapter's value | Meaning |
|-----|------|----------------------|---------|
| 0 | Reflect | 0 | Duplicate the pattern on the right half |
| 1 | Score | 0 | Normal colors |
| 2 | Priority | 0 | Players draw in front of the playfield |
| 4-5 | Ball size | 0 | Ball is one clock wide |

`[Stella §6.2, §9.0]` `[vcs.h]`

## What the stripe looks like, exactly

The 20-bit register contains `0000 11111111 00000000`. The TIA scans it at four
color clocks per bit:

- Pixels 0-15: `PF0` zeros → background blue.
- Pixels 16-47: `PF1` ones → playfield green.
- Pixels 48-79: `PF2` zeros → background blue.

`CTRLPF` bit 0 is zero, so the same 80-pixel pattern is duplicated on the right
half. The result is two green stripes per line: one at pixels 16-47, one at
96-127.

Because the register is latched, the TIA redraws this pattern at the start of
every scanline, from the top of the screen to the bottom. The stripe is a full
vertical band. `[Stella §2.0, §5.0]`

## Reused lines

These lines are identical to Chapter 1:

| Line | What it does |
|------|--------------|
| `processor 6502` | Selects the 6502 instruction set |
| `include "vcs.h"` | Defines TIA and RIOT register names |
| `include "macro.h"` | Defines `CLEAN_START`, `VERTICAL_SYNC`, `TIMER_SETUP`, `TIMER_WAIT` |
| `seg.u Variables` / `org $80` | Places variables at the start of RAM |
| `seg Code` / `org $f000` | Places code at the start of the cartridge |
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `dex` / `bne` | Draws 192 blank scanlines |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The six new instructions all run once, inside `Start`, before the frame loop
begins. They do not affect the 262-line frame:

| Instruction | Cycles |
|-------------|-------:|
| `lda #$C8` | 2 |
| `sta COLUPF` | 3 |
| `lda #%11111111` | 2 |
| `sta PF1` | 3 |
| `lda #0` | 2 |
| `sta PF0` | 3 |
| `sta PF2` | 3 |
| `sta CTRLPF` | 3 |

`[6502 Card p. 1]`

## Build and run

From `examples/ch03/`:

```sh
make
stella SimpleInvaders.bin
```

You should see a blue screen with a green vertical stripe on each half.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. Stella shows the green stripe on a blue background.
3. The stripe is 32 pixels wide, 16 pixels in from each edge.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| Playfield register | Wrote 20 bits through PF0, PF1, PF2 |
| Latching | Set the register once; the TIA redraws it every line |
| Scanning | Four color clocks per playfield bit |
| Duplicate mode | `CTRLPF` bit 0 = 0 copies the pattern to the right half |
| `COLUPF` | Colored the playfield and the ball |

## Exercises

1. Change `PF1` to `%01010101`. What does the stripe look like now?
2. Set `PF0` to `%10000000`. Where does the new pixel appear?
3. Change `CTRLPF` to `1`. Describe the right half of the screen.
4. Change `COLUPF` to `$32`. What color is the stripe?
5. Explain, in your own words, why the stripe covers the full height of the
   screen even though the code runs once.

## Next

[Chapter 4 - CTRLPF](chapter-04-ctrlf.md)

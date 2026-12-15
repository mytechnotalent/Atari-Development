# Chapter 1 - Your First ROM

> **Before you start:** [Preamble 1 - What Is an Atari 2600?](preamble-01-what-is-a-2600.md)
>
> **Goal:** build a complete, 262-line Atari 2600 ROM that fills the screen with
> one solid color.

## What you'll build

A blue screen. That is all. But it is a *real* Atari 2600 frame: vertical sync,
vertical blank, 192 visible scanlines, overscan, and a reset vector. Every later
chapter adds to this skeleton.

The complete source is in
[`examples/ch01/SimpleInvaders.asm`](examples/ch01/SimpleInvaders.asm).

## New idea: the smallest complete frame

An Atari 2600 program is a loop. On every pass through the loop it must:

1. Tell the TV a new frame is starting (`VSYNC`).
2. Turn the beam off while it moves to the top (`VBLANK`).
3. Turn the beam on and draw the visible picture.
4. Turn the beam off again at the bottom (`VBLANK`).
5. Repeat.

There is no frame buffer, so the picture is whatever the TIA registers contain
at the moment the beam passes. In this chapter the only register we set is
`COLUBK`, the background color, so the whole screen is one color.
`[Stella §3.3, §4.0]`

The listing follows the `SimpleInvaders.asm` formatting standard exactly: the
file header block, the `;;;;` section banners with two blank lines between
sections, the docstrings, one blank line between routines, and the game's own
inline comments verbatim (`; 1 + 3 lines of VSYNC`, `; 37 lines of underscan`,
`; 192 lines of frame`, `; 29 lines of overscan`, `; total = 262 lines, go to
next frame`).

## The hardware, in exact numbers

The code is short, but every line maps to a specific piece of hardware. This
section gives you the numbers behind the lines.

### `COLUBK` is at `$09`

`vcs.h` defines `COLUBK` as `$09`. `sta COLUBK` assembles to a three-byte,
three-cycle absolute store. `[vcs.h]` `[6502 Card p. 1]`

### The color byte

`$84` is `%1000 0100`. The TIA reads four bits of hue and three bits of
luminance; bit 0 is ignored. Hue 8 is blue, luminance 4 is medium brightness.
There are 16 hues x 8 luminances = 128 colors. `[TIA p. 11]` `[Stella §4.0]`

| Bits | Meaning |
|------|---------|
| 7-4 | Hue (0-15) |
| 3-1 | Luminance (0-7) |
| 0 | Ignored |

### The frame is 262 lines

The Stella guide defines the frame as 3 VSYNC + 37 VBLANK + 192 visible + 30
overscan = 262 lines. `[Stella §3.3]` This chapter's macros produce 4 + 37 +
192 + 29 = 262; the boundary line is counted in a different phase, but the
total is identical.

| Phase | Lines | What the CPU does |
|-------|------:|-------------------|
| VSYNC | 4 `WSYNC`s | `VERTICAL_SYNC`; 3 lines with VSYNC on, 1 off |
| VBLANK | 37 | `TIMER_SETUP 36` + `TIMER_WAIT` |
| Visible | 192 | the `LDX/WSYNC/DEX/BNE` loop |
| Overscan | 29 | `TIMER_SETUP 28` + `TIMER_WAIT` |
| **Total** | **262** | |

### The line is 228 clocks, 76 cycles

The TIA's horizontal counter runs from 0 to 56 and wraps: 57 counts at 1/4 of
the 3.58 MHz color clock, or 228 color clocks. 68 clocks are horizontal blank,
160 are visible. The CPU runs at 1/3 of the color clock, so it gets 76 cycles
per line. `[TIA Notes, "Horizontal Sync Counter"]` `[Stella §3.1, §3.2]`

### `WSYNC` is a latch, not a delay

Writing to `WSYNC` sets a latch that drives the CPU's `RDY` line low. The CPU
halts. The leading edge of the next horizontal blank clears the latch, releases
`RDY`, and the CPU resumes at the start of the 68-clock blanking interval.
`[Stella §3.2]` `[TIA p. 3]`

### The timer counts 64-cycle ticks

`TIMER_SETUP 36` writes 42 to `TIM64T`. The RIOT decrements the counter once
every 64 CPU cycles. 42 x 64 = 2688 cycles, about 35.4 lines. The macro's
leading `WSYNC` and `TIMER_WAIT`'s trailing `WSYNC` make the phase 37 lines.
`[Stella §3.1]`

### The reset vector is little-endian

`$FFFC` and `$FFFD` hold the reset address, low byte first. `org $fffc` and the
two `.word Start` directives write `$F000` as `$00, $F0`. `[6502 Card p. 1]`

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

## Line by line

### `processor 6502`

This tells DASM which instruction set to assemble. The Atari 2600 uses a 6507,
which is a 6502 with fewer address pins; the instruction set is identical.
`[6502 Card p. 1]`

Without this line DASM does not know what `lda`, `sta`, or `bne` mean. It is the
first line of every source file in this book.

### `include "vcs.h"`

`vcs.h` is a header file that gives names to the TIA and RIOT addresses. Instead
of writing `sta $09` for the background color, you write `sta COLUBK`. The
assembler substitutes the number.

Using names is not just cosmetic. It makes the code readable, and it prevents
the classic bug of writing to the wrong address because you misremembered which
of the 64 TIA registers does what. `[Stella §2.0]`

### `include "macro.h"`

`macro.h` defines the macros used throughout the book: `CLEAN_START`,
`VERTICAL_SYNC`, `TIMER_SETUP`, and `TIMER_WAIT`. A macro is a named block of
instructions that DASM expands wherever you write its name.

Macros keep the source short and consistent. The `TIMER_SETUP` macro, for
example, hides the slightly awkward arithmetic needed to turn "37 scanlines"
into a `TIM64T` value. `[Stella §3.1]`

### `seg.u Variables`

DASM can assemble into different *segments*. `seg.u` selects the uninitialized
segment. Variables placed here do not take up space in the ROM; they are just
addresses in RAM.

On the 2600, RAM is only 128 bytes, from `$80` to `$FF`. Every variable you
declare is precious. `[Stella §3.0]`

### `org $80`

`org` sets the *origin*, the address where the next byte will be placed. `$80`
is the first byte of RAM.

There are no variables yet, so this line does nothing visible. It is here so
that when Chapter 3 adds the first variable, it lands at `$80` and not at some
unpredictable address.

### `seg Code`

This switches the assembler back to the code segment. Everything after this
point is instructions and data that will be burned into the cartridge ROM.

### `org $f000`

The cartridge ROM is mapped from `$F000` to `$FFFF`. `org $f000` places the next
byte at the start of that window.

The reset vector at `$FFFC` must point to the first instruction. By placing
`Start` at `$F000`, the vector can simply contain `$F000`. `[6502 Card p. 1]`

### `Start`

This is a label. A label is a name for the current address. When the CPU resets,
it reads the reset vector at `$FFFC`, jumps to the address stored there, and
begins executing at `Start`.

Labels are how you refer to code and data without hard-coding addresses. DASM
replaces `Start` with its address during assembly.

### `CLEAN_START`

`CLEAN_START` is a macro that puts the machine into a known state:

```asm
    sei
    cld
    ldx #0
    txa
    tay
.CLEAR_STACK
    dex
    txs
    pha
    bne .CLEAR_STACK
```

`sei` disables interrupts. `cld` clears decimal mode, so the CPU uses binary
arithmetic until you explicitly turn decimal mode on. `ldx #0`, `txa`, and `tay`
zero `X`, `A`, and `Y`.

The loop clears the entire stack page. `dex` walks `X` down through `$FF`, `txs`
copies it into the stack pointer, and `pha` pushes a zero. The final push wraps
the stack pointer back to `$FF`, which is exactly where you want it: the stack
grows down from `$FF`, and variables grow up from `$80`. `[Stella §3.0]`

### `lda #$84`

`lda` means "load the accumulator." The `#` means the operand is an immediate
value, a constant built into the instruction, not an address to read. `$84` is
a hexadecimal number.

The TIA color byte has four bits of hue and three bits of luminance. `$84` is
hue 8 (blue) at luminance 4. The exact palette is in the TIA manual; the short
version is that `$84` is a medium blue. `[Stella §4.0]` `[TIA p. 11]`

### `sta COLUBK`

`sta` means "store the accumulator." It writes the value in `A` to the address
named by the operand. `COLUBK` is the background color register.

The TIA latches the value. It will keep that color until you write a different
value. That is why the line is outside the frame loop: you only need to set it
once. `[Stella §4.0]`

### `NextFrame`

This label marks the top of the frame loop. Every pass through the loop builds
one television frame.

Naming the label "NextFrame" rather than "Frame" makes the `jmp` at the bottom
read naturally: finish this frame, then jump to the next one.

### `lsr SWCHB`

`lsr` means "logical shift right." It shifts the operand right one bit: bit 0
moves into the carry flag, and bit 7 becomes zero. On an absolute operand it is
a three-byte, six-cycle instruction. `[6502 Card p. 1]` `[Leventhal p. 3-76]`

`SWCHB` is the console switch register at `$282`. Bit 0 is the game reset
switch, and a `0` means the switch is pressed. Shifting the register right
moves bit 0 into the carry flag, so the carry flag now tells us whether reset
is pressed. `[Stella §3.4]`

This line is the game's actual reset check, used verbatim from
`SimpleInvaders.asm`.

### `bcc Start`

`bcc` means "branch if carry clear." If the reset switch is pressed, the shift
above put a `0` into the carry flag, and `bcc` branches back to `Start`. The
whole game re-initializes: `CLEAN_START` runs again, the color is set again,
and the frame loop starts fresh.

`bcc` is a two-byte relative branch: two cycles when not taken, three when
taken. `[6502 Card p. 1]`

The check happens once per frame, before the vertical sync. If you hold the
reset switch, the game never leaves `Start`.

### `VERTICAL_SYNC`

This macro generates the vertical sync signal. It writes three lines with
`VSYNC` on, then one line with `VSYNC` off:

```asm
    lda #%1110
.VSLP1
    sta WSYNC
    sta VSYNC
    lsr
    bne .VSLP1
```

`sta WSYNC` waits for the start of the next scanline. `sta VSYNC` writes the
current value. `lsr` shifts the value right; the loop stops when the value
reaches zero.

The TV uses these three VSYNC lines to start a new frame. `[Stella §3.3]`

### `lda #2`

Load the value 2 into `A`.

### `sta VBLANK`

Write 2 to `VBLANK`. Bit 1 of `VBLANK` is the vertical blank signal. Setting it
turns the beam off while it travels back to the top of the screen.

The value 2 is `%00000010`: bit 1 is set, all other bits are clear. `[Stella
§3.3]`

### `TIMER_SETUP 36`

This macro sets the RIOT timer for the vertical blank period. It computes the
number of 64-cycle ticks needed for 36 scanlines, loads that count, waits for
the start of a line, and writes the count to `TIM64T`:

```asm
    lda #42
    sta WSYNC
    sta TIM64T
```

Why 36 and not 37? Because the macro begins with a `sta WSYNC`, and
`TIMER_WAIT` ends with another. The timer itself counts about 35.4 lines; the
two `WSYNC`s push the phase to 37 scanlines. The total is what matters, and we
will verify it in Stella. `[Stella §3.1]`

### `TIMER_WAIT`

This macro waits for the timer to reach zero:

```asm
.waittimer
    lda INTIM
    bne .waittimer
    sta WSYNC
```

`INTIM` is the current timer value. The loop reads it until it is zero. Then
`sta WSYNC` aligns the CPU to the start of the next scanline, so the visible
section begins exactly on a line boundary. `[Stella §3.1]`

### `lda #0`

Load zero into `A`.

### `sta VBLANK`

Write zero to `VBLANK`. This clears bit 1, turning the beam back on. The visible
picture starts on the next scanline.

### `ldx #192`

Load `X` with 192. This is the number of visible scanlines in the NTSC picture.
`X` will count down to zero, one line at a time. `[Stella §1.0]`

### `.VisibleLoop`

A local label. The leading dot makes it local to this routine, so you can reuse
the name `.Loop` elsewhere without a conflict.

DASM treats it as a normal label; the dot is a naming convention for the
reader, not a special instruction.

### `sta WSYNC`

`WSYNC` is the "wait for sync" register. Writing to it halts the CPU until the
TIA reaches the start of the next scanline. The value written is ignored; the
write itself is the trigger. `[Stella §3.2]`

This is the heartbeat of every 2600 kernel. It is how you synchronize your code
with the electron beam.

### `dex`

Decrement `X` by one. `dex` sets the zero flag when the result is zero.

This is a one-byte, one-cycle instruction (plus the branch). It is the standard
way to count scanlines. `[6502 Card p. 1]`

### `bne .VisibleLoop`

Branch if the zero flag is clear. In other words: if `X` is not zero, jump back
to `.VisibleLoop`.

The loop runs 192 times. Each pass waits for one scanline, so the visible
section is 192 lines long. `[6502 Card p. 1]`

### `lda #2`

Load 2 into `A` again.

### `sta VBLANK`

Turn `VBLANK` back on. The visible picture is over; the beam must be off during
overscan.

### `TIMER_SETUP 28`

Set the timer for the overscan period. The same `WSYNC` accounting applies:
the timer counts about 27.8 lines, and the two `WSYNC`s make the phase 29
scanlines.

### `TIMER_WAIT`

Wait for the overscan timer to expire, then align to the next scanline.

### `jmp NextFrame`

Jump back to `NextFrame`. The frame loop repeats forever. There is no operating
system to return to; the game is the only program.

### `org $fffc`

Move the location counter to `$FFFC`, the reset vector. The 6502 reads two bytes
from `$FFFC` and `$FFFD` on reset and jumps to that address. `[6502 Card p. 1]`

### `.word Start`

Write the 16-bit address of `Start` into the reset vector, low byte first. On a
little-endian CPU, the low byte goes at `$FFFC` and the high byte at `$FFFD`.

### `.word Start`

Write the same address into the IRQ/BRK vector at `$FFFE`/`$FFFF`. The game
does not use interrupts, but if one fires, jumping back to `Start` is safer than
jumping into empty space.

## Cycle ledger

The 6502 card gives the cycle count for every instruction. Here is the budget
for one pass of the frame loop. `[6502 Card p. 1]` `[Leventhal pp. 3-17,
3-38-3-104]`

| Instruction | Cycles | Notes |
|-------------|-------:|-------|
| `lda #$84` | 2 | immediate |
| `sta COLUBK` | 3 | absolute |
| `VERTICAL_SYNC` | 2 + 3 per `WSYNC` + loop | 4 lines total |
| `lda #2` | 2 | immediate |
| `sta VBLANK` | 3 | absolute |
| `TIMER_SETUP 36` | 2 + 3 + 4 | `lda`, `sta WSYNC`, `sta TIM64T` |
| `TIMER_WAIT` | 4 + 2/3 + 3 | `lda INTIM`, `bne`, `sta WSYNC` |
| `ldx #192` | 2 | immediate |
| `sta WSYNC` | 3 | one per visible line |
| `dex` | 2 | one per visible line |
| `bne .VisibleLoop` | 3 taken / 2 not | one per visible line |
| `jmp NextFrame` | 3 | absolute |

Inside the visible loop the CPU does `sta WSYNC` (3) + `dex` (2) + `bne` (3) =
8 cycles of work, then waits in `WSYNC` for the rest of the 76-cycle line. That
is why the loop produces one scanline per iteration even though the
instructions take only 8 cycles.

`CLEAN_START` is not in the table because it runs once. It executes `sei`,
`cld`, zeroes the registers, and walks the stack page 256 times. `[macro.h]`

## Build and run

From `examples/ch01/`:

```sh
make
stella SimpleInvaders.bin
```

You should see a solid blue screen.

## Checkpoint

Before moving on, confirm all of these:

1. `make` prints no errors and produces a 4096-byte `SimpleInvaders.bin`.
2. Stella shows a solid blue screen.
3. In Stella's debugger, the frame is **262 scanlines**.
4. You can point to the reset vector at `$FFFC` and explain why it contains
   `Start`.

## What you learned

| Concept | What you did |
|---------|--------------|
| Assembler setup | Told DASM the CPU and included the register and macro headers |
| Segments | Put variables in RAM and code in ROM |
| Reset vector | Pointed `$FFFC` at `Start` |
| Initialization | Cleared the machine with `CLEAN_START` |
| Color | Wrote one color byte to `COLUBK` |
| Frame structure | VSYNC, VBLANK, 192 visible lines, overscan |
| Timing | Used the RIOT timer and `WSYNC` to build a 262-line frame |

## Exercises

1. Change `$84` to another color byte from the TIA palette and rebuild.
2. Change the visible loop from 192 to 190. Does the frame stay 262 lines? Why
   or why not? (Check it in Stella.)
3. Change `TIMER_SETUP 36` to `TIMER_SETUP 37`. How many lines is the frame now?
4. Remove the `sta WSYNC` from the visible loop. What happens to the picture?
5. Explain, in your own words, why the color is set outside the frame loop.

## Next

[Chapter 2 - The Frame](chapter-02-the-frame.md)

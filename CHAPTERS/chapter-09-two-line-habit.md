# Chapter 9 - The Two-Line Habit

> **Before you start:** [Chapter 8 - SetObjectXPos](chapter-08-setobjectxpos.md)
>
> **Goal:** update the TIA every two scanlines instead of every line, and add
> the game's first RAM variable to make it possible.

## What you'll build

The blue background becomes a stack of two-line-tall bands, alternating
between two shades of blue. The banding is the visible fingerprint of the
two-line habit.

The complete source is in
[`examples/ch09/SimpleInvaders.asm`](examples/ch09/SimpleInvaders.asm).

## New idea: one line is not enough time

The CPU gets 76 machine cycles per scanline. A real game must, on each line:
test where the beam is, load the sprite rows, update the playfield, update the
colors, and finish before the beam passes. The Stella guide states the
consequence directly: "it is customary (but not required) to update the TIA
every two scan lines." `[Stella §1.0]`

The TIA manual explains why the budget breaks:

> A large amount of microprocessor time is required to generate player,
> missile and playfield graphics (table look up, masking, comparisons, etc.)
> and load these into this chip's registers. For most game programs this time
> is just too large to fit into one horizontal line time. In fact for most
> games it will barely fit into two line times (127 microseconds). Therefore,
> individual graphics registers are loaded (written) every two lines, and used
> twice for serial output between loads. `[TIA pp. 7-8]`

The cost is resolution: "This type of programming will obviously limit the
vertical height resolution of objects to multiples of two lines." `[TIA
pp. 7-8]`

So the standard kernel rhythm is:

1. `WSYNC` - wait for the line.
2. On *even* lines, do the work: load the next row, write the registers.
3. On *odd* lines, do nothing; the TIA keeps outputting what you wrote.

Every update is used for two lines. That halves the work per line - and makes
every picture element two lines tall. The TIA's vertical-delay registers,
which the next chapter teaches, exist specifically to recover single-line
vertical motion. `[TIA pp. 7-8]`

## The write-only problem

To update a color every two lines you need to remember the color - and the
TIA cannot tell you what it holds. The TIA manual is explicit:

> These input ports and the collision register are the only chip addresses
> that can be read by the microprocessor. All other addresses are write only.
> `[TIA p. 1]`

Reading `COLUBK` does not return the background color; it returns a different
register entirely. So the program keeps its own copy in RAM. That copy is the
book's first variable. `[Stella §3.0]`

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
LineColor                      .byte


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
; @details Clears memory and sets the colors, the playfield,
;          the score color mode, the player graphic, and the
;          line color.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    lda #$84
    sta COLUBK
    sta LineColor
    lda #$C8
    sta COLUPF
    lda #$46
    sta COLUP0
    lda #$0E
    sta COLUP1
    lda #%11111111
    sta PF1
    lda #0
    sta PF0
    sta PF2
    lda #2
    sta CTRLPF
    lda #%00111100
    sta GRP0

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
    lda #57
    ldy #0
    jsr SetObjectXPos
    sta WSYNC
    sta HMOVE
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    ldx #192
.VisibleLoop
    sta WSYNC
    txa
    and #1
    bne .NoUpdate
    lda LineColor
    eor #$04
    sta LineColor
    sta COLUBK
.NoUpdate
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
; SetObjectXPos
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Position a TIA object.
;
; @details Splits the requested X position into coarse resets
;          and a fine horizontal motion value.
;
; @param   None
; @retval  None
SetObjectXPos
    sta WSYNC
    sec
.SetObjectXPos_Div15
    sbc #15
    bcs .SetObjectXPos_Div15
    nop
    nop
    nop
    nop
    nop
    nop
    sta RESP0,Y
    eor #7
    asl
    asl
    asl
    asl
    sta HMP0,Y
    rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

### `LineColor                      .byte`

Declare the first variable. `LineColor` is a name for one byte of RAM, at
`$80`, the first free address. `[Stella §3.0]`

The 2600 has 128 bytes of RAM at `$80`-`$FF`. Variables are placed from `$80`
up; the stack grows from `$FF` down. The programmer hopes the two never meet.
`[Stella §3.0]`

### `sta LineColor`

In `Start`: store the same `$84` into the RAM copy. From now on the RAM byte
is the truth, and `COLUBK` is a mirror of it.

### `txa`

Transfer `X` into `A`. Two cycles, no flags affected. `[6502 Card p. 1]`

`X` is the line counter, counting down 192, 191, 190, … Transferring it lets
the kernel inspect the line number with the accumulator's logic instructions.

### `and #1`

Mask off everything except bit 0. Two cycles. `[6502 Card p. 1]`

Bit 0 of the line counter is the even/odd test: it is 0 on even passes and 1
on odd passes. The kernel updates on even passes and skips on odd passes -
every two lines.

### `bne .NoUpdate`

Branch on odd passes. On those lines the CPU does nothing and the TIA keeps
outputting the color written on the previous line. `[6502 Card p. 1]`

This branch is the entire two-line habit: half the lines do the work, half do
nothing.

### `lda LineColor`

Load the RAM copy of the color. Three cycles, zero page. `[6502 Card p. 1]`

This is possible only because of the variable. The TIA itself cannot be read.

### `eor #$04`

Flip bit 2 of the color - the lowest bit of the luminance nibble. `$84` becomes
`$80` and back. Two cycles. `[6502 Card p. 1]`

### `sta LineColor`

Store the new color into the RAM copy. Three cycles, zero page. `[6502 Card
p. 1]`

### `sta COLUBK`

Mirror the new color into the TIA's background register. Three cycles,
absolute. `[6502 Card p. 1]`

### `.NoUpdate`

The merge point. Both paths - update and skip - meet here and fall into the
line counter decrement.

## Why the bands are two lines tall

The update happens on even passes, and `COLUBK` latches the value until the
next write. An even pass writes the new color; the next line - an odd pass -
skips, and the TIA still outputs the latched color. So every color survives
exactly two lines, and the screen shows two-line bands of `$84` and `$80`.
`[Stella §2.0]`

The sprite and the stripes are unaffected: the sprite is drawn from the
latched `GRP0`, and the stripes from the latched playfield, both unchanged
since `Start`.

## Cycle ledger

Two paths exist inside the loop. `[6502 Card p. 1]`

| Path | Instructions | Cycles |
|------|--------------|-------:|
| Update (even lines) | `txa` 2, `and` 2, `bne` 2, `lda` 3, `eor` 2, `sta` 3, `sta` 3, `dex` 2, `bne` 3 | 22 |
| Skip (odd lines) | `txa` 2, `and` 2, `bne` 3, `dex` 2, `bne` 3 | 12 |

Both are far under 76, so the timing is safe. But add a real game's worth of
work - sprite rows, playfield bands, score digits - and the update path
approaches the budget. That is exactly the pressure the TIA manual describes,
and why the work is split across two lines. `[TIA pp. 7-8]`

## Build and run

From `examples/ch09/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the blue background split into two-line bands, with the stripe
and the sprite unchanged.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The background bands are two lines tall, alternating shades of blue.
3. The stripe and the sprite are unchanged.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The two-line habit | Updated the TIA on even lines only |
| 76-cycle pressure | Why a full line of work does not fit |
| Write-only TIA | Why colors need a RAM copy |
| First variable | `LineColor .byte` at `$80` |
| Resolution cost | Every update lasts two lines |

## Exercises

1. Change `eor #$04` to `eor #$06`. How do the bands change?
2. Update on odd lines instead of even. Which lines change now?
3. Change `and #1` to `and #3`. How tall are the bands now?
4. Explain why `lda COLUBK` would not return the background color.
5. Write down what a real kernel must fit into 76 cycles: list the work from
   the TIA manual quote.

## Next

[Chapter 10 - VDELP0](chapter-10-vdelp0.md)

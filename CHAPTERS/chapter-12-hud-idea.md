# Chapter 12 - The HUD Idea

> **Before you start:** [Chapter 11 - NUSIZ0](chapter-11-nusiz0.md)
>
> **Goal:** reserve the top of the screen for a HUD and draw the lives bars on
> its right side, using the playfield.

## What you'll build

Above the stripe and the ships, eight scanlines now show the HUD: the left
half empty, the right half holding the lives bars from the game's `LivesBars`
table - a staircase of one, two, and three blocks.

The complete source is in
[`examples/ch12/SimpleInvaders.asm`](examples/ch12/SimpleInvaders.asm).

## New idea: the top lines belong to the player, not the game

Every 2600 game divides the 192 visible lines. The play area gets most of
them; the top few are reserved for the HUD - the score and the lives. The
HUD is drawn with the playfield for a simple reason: the playfield is cheap.
It redraws itself every line from latched registers, and the score mode of
`CTRLPF` colors the two halves independently. `[Stella §5.0, §9.0]`

The score digits live on the left half; the lives bars live on the right
half. The finished game builds both in `PrepareHud` and draws them with a
routine called `DrawHudLine`. This chapter draws the right side only - the
lives bars - with a simplified version of that routine, and the score arrives
in later chapters. `[Stella §9.0]`

The trick is writing `PF1` twice per line. The playfield register is scanned
left to right; the first write clears the left half, and a second write, timed
to land near the center of the line, replaces the pattern for the right half.
The TIA manual warns that changing a register mid-scan shows part of the new
value immediately - which is exactly the feature the HUD exploits. `[TIA
p. 4]` `[Stella §5.0]`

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
SpriteRow                      .byte
FrameParity                    .byte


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
;          the score color mode, the sprite row, and the
;          sprite copies.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    lda #$84
    sta COLUBK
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
    lda #%00000011
    sta NUSIZ0
    lda #0
    sta SpriteRow
    sta FrameParity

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
    lda FrameParity
    eor #1
    sta FrameParity
    sta VDELP0
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    ldx #0
.HudLoop
    jsr DrawHudLine
    jsr DrawHudLine
    inx
    cpx #4
    bne .HudLoop
    lda #%11111111
    sta PF1
    ldx #184
.VisibleLoop
    sta WSYNC
    txa
    and #1
    bne .OddLine
; update the player every two lines
    ldy SpriteRow
    lda PlayerShip,Y
    sta GRP0
    inc SpriteRow
    lda SpriteRow
    and #7
    sta SpriteRow
    jmp .DoneUpdate
.OddLine
; writing GRP1 copies the new player graphic into the old register
    lda #0
    sta GRP1
.DoneUpdate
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
; DrawHudLine
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Draw one HUD scanline.
;
; @details Clears the left half and writes the lives pattern on
;          the right half.
;
; @param   None
; @retval  None
DrawHudLine
    lda #0
    sta WSYNC
    sta PF2
    sta PF0
    sta PF1
    ldy #2
.DrawHudLine_Delay
    dey
    bne .DrawHudLine_Delay
    nop
    nop
    lda #0
    sta PF0
    lda LivesBars,X
    sta PF1
    rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DATA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

PlayerShip
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00111100
    .byte %00100100
    .byte %00100100
    .byte %00011000

LivesBars
    .byte %00000000
    .byte %10000000
    .byte %10100000
    .byte %10101000


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

### `ldx #0`

Start the HUD row counter at zero. `X` will be both the row counter and the
index into `LivesBars`. `[6502 Card p. 1]`

### `.HudLoop`

The HUD loop: four rows, two scanlines each, eight lines total.

### `jsr DrawHudLine` twice

Draw one HUD scanline, twice. Each call takes one `WSYNC`, so two calls make
one two-line-tall HUD row - the two-line habit applied to the HUD. `[Stella
§1.0]`

### `inx`

Advance the row. Two cycles. `[6502 Card p. 1]`

### `cpx #4`

Compare the row counter with 4 - the number of entries in `LivesBars`.
`[6502 Card p. 1]`

### `bne .HudLoop`

Loop until all four rows are drawn.

### `lda #%11111111`

Reload the stripe pattern. The HUD's final `PF1` write left the lives pattern
in the register; the play area needs the stripe back.

### `sta PF1`

Restore the stripe for the play area.

### `ldx #184`

Set the line counter for the remaining play-area lines: 192 minus the 8 HUD
lines.

### `sta WSYNC` - inside DrawHudLine

Align to the start of the scanline. The TIA releases the CPU at the leading
edge of horizontal blank, with the full 68 blank clocks ahead. `[Stella
§3.2]`

### `sta PF2` / `sta PF0` / `sta PF1`

Clear all three playfield registers. `A` still holds zero from `lda #0`, so
the left half of the HUD is empty for now - the score arrives in a later
chapter. `[Stella §5.0]`

### `ldy #2`

Load the delay count. `Y` is free for this because the caller's counter is
`X`. `[6502 Card p. 1]`

### `.DrawHudLine_Delay` / `dey` / `bne .DrawHudLine_Delay`

A five-cycle delay loop, twice, plus the `nop`s, to let the beam reach the
right half of the line before the second `PF1` write. The TIA manual notes
that a register changed mid-scan takes effect immediately, which is how the
right half gets its own pattern. `[TIA p. 4]`

### `nop` twice

Two extra cycles of padding to land the write at the right moment. `[6502
Card p. 1]`

### `lda #0` / `sta PF0`

Clear `PF0` again, so the right-half pattern begins cleanly.

### `lda LivesBars,X`

Load the lives pattern for the current row. Absolute, X-indexed, four cycles.
`[6502 Card p. 1]`

### `sta PF1`

Write it to `PF1`. The right half of the line shows this pattern: `%10000000`
is one block, `%10100000` two blocks, `%10101000` three blocks. `[Stella
§5.0]`

### `rts`

Return to the HUD loop. Six cycles. `[6502 Card p. 1]`

### `LivesBars`

The lives table: four patterns, zero through three blocks. The finished game
pairs each pattern with a color byte and copies the current lives count into
every HUD row in `PrepareHud`; this chapter walks the table directly so you
can see each entry. `[6502 Card p. 1]`

## Why the right half shows the bars

With `CTRLPF` still in score mode, the left half takes `COLUP0` and the right
half `COLUP1`. The first `PF1` write leaves the left half empty; the second
write, near the center of the line, fills the right half with the lives
pattern in `COLUP1` - white. `[Stella §9.0]`

The timing of the second write is a hardware measurement, not a guess. The
finished game uses the same routine structure with `ldy #2` plus two `nop`s;
the next chapters build the real `DrawHudLine` with the precomputed HUD arrays.
`[TIA p. 4]`

## Reused lines

These lines are unchanged from Chapter 11:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color (ignored in score mode) |
| `lda #$46` / `sta COLUP0` | Sets the player color - and the left stripe's color |
| `lda #$0E` / `sta COLUP1` | Sets the right stripe's color |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lda #2` / `sta CTRLPF` | Score mode: halves take the player colors |
| `lda #%00000011` / `sta NUSIZ0` | Three close copies |
| `lda #0` / `sta SpriteRow` / `sta FrameParity` | Zeroes the sprite row and frame flag |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `lda #57` / `ldy #0` / `jsr SetObjectXPos` | Positions player 0 |
| `sta WSYNC` / `sta HMOVE` | Applies the fine motion |
| `lda FrameParity` / `eor #1` / `sta FrameParity` / `sta VDELP0` | Toggles the vertical delay |
| `.VisibleLoop` / `sta WSYNC` / `txa` / `and #1` / `bne .OddLine` | The two-line kernel split |
| `ldy SpriteRow` / `lda PlayerShip,Y` / `sta GRP0` / `inc SpriteRow` / `lda SpriteRow` / `and #7` / `sta SpriteRow` / `jmp .DoneUpdate` | Walks the ship rows |
| `lda #0` / `sta GRP1` | Copies new P0 into old P0 |
| `dex` / `bne .VisibleLoop` | Closes the visible loop |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

`DrawHudLine` is the timing-sensitive new routine. Each call: `[6502 Card
p. 1]`

| Instruction | Cycles |
|-------------|-------:|
| `lda #0` | 2 |
| `sta WSYNC` | 3 |
| `sta PF2` | 3 |
| `sta PF0` | 3 |
| `sta PF1` | 3 |
| `ldy #2` | 2 |
| 2 x `dey` / `bne` | 9 |
| `nop` x 2 | 4 |
| `lda #0` / `sta PF0` | 5 |
| `lda LivesBars,X` | 4 |
| `sta PF1` | 3 |
| `rts` | 6 |

Forty-seven cycles, inside the 76-cycle budget.

## Build and run

From `examples/ch12/`:

```sh
make
stella SimpleInvaders.bin
```

You should see the HUD at the top: a staircase of white blocks on the right
half, then the stripe and the three ships below.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The top eight lines show the HUD with one, two, and three blocks.
3. The stripe and ships are unchanged below the HUD.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The HUD area | The top lines are reserved for score and lives |
| Mid-line PF1 | One register, two patterns per line |
| `DrawHudLine` | The HUD's one-scanline routine |
| `LivesBars` | The lives table from the game |
| Score mode | Left half `COLUP0`, right half `COLUP1` |

## Exercises

1. Change the HUD loop from `cpx #4` to `cpx #8`. What happens, and why?
2. Swap the two `nop`s for two `dey`/`bne` cycles. Where do the bars land now?
3. Change `LivesBars` entries to `%11110000` values. What do the bars look
   like?
4. Explain why the left half of the HUD is empty in this chapter.
5. Predict what the next chapter must add to draw the score digits.

## Next

[Chapter 13 - DrawHudLine](chapter-13-drawhudline.md)

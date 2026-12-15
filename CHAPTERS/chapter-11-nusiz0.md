# Chapter 11 - NUSIZ0

> **Before you start:** [Chapter 10 - VDELP0](chapter-10-vdelp0.md)
>
> **Goal:** draw three copies of the ship per scanline, using the
> number-size register `NUSIZ0`.

## What you'll build

Three ships per line, sixteen pixels apart, repeating down the screen. One
write to `NUSIZ0` produced the extra copies - the TIA's position counter drew
them for you.

The complete source is in
[`examples/ch11/SimpleInvaders.asm`](examples/ch11/SimpleInvaders.asm).

## New idea: extra copies are already wired in

The player position counter from Chapter 5 has three extra decodes in
addition to the zero crossing. The TIA manual describes them:

> Each player position counter has three decodes in addition to the zero
> crossing decode. These decodes are controlled by bits 0, 1, 2 of the number
> size control registers (NUSIZ0, NUSIZ1), and trigger 1, 2, or 3 copies of
> the player (at various spacings) across a horizontal line. `[TIA pp. 5-6]`

The TIA Hardware Notes name the trigger points:

| Counter count | Decode | Copy |
|--------------:|--------|------|
| 3 | Close | 16 pixels after the main copy |
| 7 | Medium | 32 pixels after the main copy |
| 15 | Far | 64 pixels after the main copy |
| 39 | Main | The copy itself |

`[TIA Notes, "Player 0 and Player 1 Horizontal Position Counters"]`

Which decodes are armed depends on bits 2-0 of `NUSIZ0`:

| Bits 2-0 | Copies | Spacing |
|---------:|--------|---------|
| `000` | 1 | - |
| `001` | 2 | close (16 px) |
| `010` | 2 | medium (32 px) |
| `011` | 3 | close (16 px) |
| `100` | 2 | wide (64 px) |
| `101` | 1 | double size |
| `110` | 3 | medium (32 px) |
| `111` | 1 | quad size |

`[Stella §6.3]` `[TIA pp. 5-6]`

The size modes stretch each bit of the sprite to two or four color clocks, so
the eight-bit sprite becomes 16 or 32 pixels wide. `[TIA pp. 6-7]`

Bits 5-4 of the same register control the missile width: 1, 2, 4, or 8
clocks. The finished game writes `%00010000` - missile width 2 - to both
`NUSIZ0` and `NUSIZ1`, which is how its shot and bomb are two pixels wide.
`[Stella §6.1]`

This chapter writes `%00000011`: three copies, close.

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
    ldx #192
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


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

Two lines are new. Everything else is unchanged from Chapter 10.

### `lda #%00000011`

Load the value 3 into the accumulator. In `NUSIZ0`, bits 2-0 are the
copy/size selector, and `011` means three copies at close spacing. `[6502
Card p. 1]`

The value is a switch, not a count. Each bit pattern arms a different set of
the position counter's extra decodes, as the table in "New idea" shows.
`[TIA Notes, "Player 0 and Player 1 Horizontal Position Counters"]`

### `sta NUSIZ0`

Store the value into the number-size register at `$04`. The TIA latches it,
and from now on the player 0 position counter triggers three copies per line.
`[vcs.h]` `[Stella §6.3]`

The register is read by the hardware every graphics clock, not just once, so
the copy selection applies line after line with no further writes. `[TIA
Notes, "Player 0 and Player 1 Graphics Scan Counters"]`

## Where the copies land

The ship is positioned at pixel 57 by `SetObjectXPos`. With `011` armed, the
counter triggers the close decode 16 pixels later and the medium decode 32
pixels later, so the three ships sit at pixels 57, 73, and 89. `[TIA Notes,
"CPU Clock to Player Pixel Table"]`

Each copy draws the same `GRP0` pattern - the hardware reuses the same
graphics register, which is why the copies are identical and move together.
`[Stella §6.3]`

The finished game does not use copies for the player; it writes `%00010000`
to set the missile width and keeps one player. This chapter uses the copies to
show what the register can do. `[Stella §6.1]`

## Reused lines

These lines are unchanged from Chapter 10:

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
| `lda #0` / `sta SpriteRow` / `sta FrameParity` | Zeroes the sprite row and frame flag |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `lda #57` / `ldy #0` / `jsr SetObjectXPos` | Positions player 0 |
| `sta WSYNC` / `sta HMOVE` | Applies the fine motion |
| `lda FrameParity` / `eor #1` / `sta FrameParity` / `sta VDELP0` | Toggles the vertical delay |
| `ldx #192` / `.VisibleLoop` / `sta WSYNC` / `txa` / `and #1` / `bne .OddLine` | The two-line kernel split |
| `ldy SpriteRow` / `lda PlayerShip,Y` / `sta GRP0` / `inc SpriteRow` / `lda SpriteRow` / `and #7` / `sta SpriteRow` / `jmp .DoneUpdate` | Walks the ship rows |
| `lda #0` / `sta GRP1` | Copies new P0 into old P0 |
| `dex` / `bne .VisibleLoop` | Closes the visible loop |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

The two new instructions run once, inside `Start`:

| Instruction | Cycles |
|-------------|-------:|
| `lda #%00000011` | 2 |
| `sta NUSIZ0` | 3 |

`[6502 Card p. 1]`

## Build and run

From `examples/ch11/`:

```sh
make
stella SimpleInvaders.bin
```

You should see three ships per line, sixteen pixels apart, repeating down the
screen.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. Three ships are visible per line, evenly spaced.
3. All three copies step one line every other frame together.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `NUSIZ0` | The number-size register at `$04` |
| Copy decodes | Close, medium, and far triggers on the position counter |
| The copy table | Bits 2-0 select copies and player size |
| Missile width | Bits 5-4 select 1, 2, 4, or 8 clocks |
| Shared graphics | Copies reuse the same `GRP0` register |

## Exercises

1. Change `NUSIZ0` to `%00000010`. How many ships, and how far apart?
2. Change it to `%00000101`. How wide is the ship now, and why?
3. Change it to `%00010000`. What changes, and why is that the game's value?
4. Set `NUSIZ1` as well. What happens, and why does nothing appear?
5. Explain, in your own words, why the copies move together when the ship
   steps one line per frame.

## Next

[Chapter 12 - The HUD Idea](chapter-12-hud-idea.md)

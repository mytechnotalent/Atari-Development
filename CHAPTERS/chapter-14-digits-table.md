# Chapter 14 - The Digits Table

> **Before you start:** [Chapter 13 - DrawHudLine](chapter-13-drawhudline.md)
>
> **Goal:** draw the score on the left half of the HUD, using the game's digit
> table and BCD score bytes.

## What you'll build

The HUD's left half now shows "12" - the tens digit and the ones digit, read
from the game's `Digits` table and drawn with the playfield. The score byte
holds two BCD digits, and the HUD builds the pattern for every row.

The complete source is in
[`examples/ch14/SimpleInvaders.asm`](examples/ch14/SimpleInvaders.asm).

## New idea: one score byte, two digits

The score is stored in binary-coded decimal: one byte holds two decimal
digits, four bits each. The high nibble is the tens digit, the low nibble is
the ones digit. The 6502's decimal mode does the arithmetic; this chapter only
reads the digits back out. `[6502 Card p. 1]`

The game draws each digit from a table. Each digit is five rows of a four-bit
pattern plus one color byte - six bytes per digit, sixty bytes for all ten.
The offset table `Times6` holds 0, 6, 12, and so on, so digit `n` starts at
byte `6 x n`. `[Stella §5.0]`

Two digits fit in one `PF1` byte: the tens digit in the high nibble, the ones
digit in the low nibble. Each nibble is four playfield bits, sixteen pixels.
`[Stella §5.0]`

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
Lives                          .byte
Score                          .byte
TensOff                        .byte
OnesOff                        .byte
DigitColor                     .byte
HudPF0                         ds 8
HudLPF1                        ds 8
HudRPF1                        ds 8
HudColorRows                   ds 8
SpriteRow                      .byte
FrameParity                    .byte
Temp                           .byte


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
;          the sprite row, the sprite copies, the lives, and
;          the score.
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
    lda #%00000011
    sta NUSIZ0
    lda #0
    sta SpriteRow
    sta FrameParity
    lda #3
    sta Lives
    lda #$12
    sta Score
    jsr PrepareHud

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
    lda #1
    sta CTRLPF
    ldx #0
.HudLoop
    lda HudColorRows,X
    sta COLUPF
    jsr DrawHudLine
    jsr DrawHudLine
    inx
    cpx #8
    bne .HudLoop
    ldx #0
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    lda #0
    sta CTRLPF
    lda #$C8
    sta COLUPF
    lda #%11111111
    sta PF1
    ldx #172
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
; PrepareHud
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Build the HUD rows.
;
; @details Converts the remaining lives into playfield bit
;          patterns and colors.
;
; @param   None
; @retval  None
PrepareHud
    lda #0
    ldx #7
.PrepareHud_ClearHud
    sta HudPF0,X
    sta HudLPF1,X
    sta HudRPF1,X
    sta HudColorRows,X
    dex
    bpl .PrepareHud_ClearHud
    lda Score
    lsr
    lsr
    lsr
    lsr
    tax
    lda Times6,X
    sta TensOff
    lda Score
    and #$0F
    tax
    lda Times6,X
    sta OnesOff
    lda TensOff
    clc
    adc #5
    tay
    lda Digits,Y
    sta DigitColor
    ldx #0
.PrepareHud_HudRow
    ldy TensOff
    lda Digits,Y
    asl
    asl
    asl
    asl
    sta Temp
    ldy OnesOff
    lda Digits,Y
    ora Temp
    sta HudLPF1+2,X
    lda Lives
    asl
    tay
    lda LivesBars,Y
    sta HudRPF1+2,X
    lda DigitColor
    sta HudColorRows+2,X
    inc TensOff
    inc OnesOff
    inx
    cpx #5
    bne .PrepareHud_HudRow
    rts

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
; @details Writes the left score and right lives patterns with
;          the correct colors.
;
; @param   None
; @retval  None
DrawHudLine
    lda #0
    sta WSYNC
    sta PF2
    lda HudPF0,X
    sta PF0
    lda HudLPF1,X
    sta PF1
    ldy #2
.DrawHudLine_Delay
    dey
    bne .DrawHudLine_Delay
    nop
    nop
    lda #0
    sta PF0
    lda HudRPF1,X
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

Digits
    .byte %0111
    .byte %0101
    .byte %0101
    .byte %0101
    .byte %0111
    .byte $0E
    .byte %0010
    .byte %0110
    .byte %0010
    .byte %0010
    .byte %0111
    .byte $0E
    .byte %0111
    .byte %0001
    .byte %0111
    .byte %0100
    .byte %0111
    .byte $0E
    .byte %0111
    .byte %0001
    .byte %0111
    .byte %0001
    .byte %0111
    .byte $0E
    .byte %0101
    .byte %0101
    .byte %0111
    .byte %0001
    .byte %0001
    .byte $0E
    .byte %0111
    .byte %0100
    .byte %0111
    .byte %0001
    .byte %0111
    .byte $0E
    .byte %0111
    .byte %0100
    .byte %0111
    .byte %0101
    .byte %0111
    .byte $0E
    .byte %0111
    .byte %0001
    .byte %0001
    .byte %0001
    .byte %0001
    .byte $0E
    .byte %0111
    .byte %0101
    .byte %0111
    .byte %0101
    .byte %0111
    .byte $0E
    .byte %0111
    .byte %0101
    .byte %0111
    .byte %0001
    .byte %0111
    .byte $0E
Times6
    .byte 0
    .byte 6
    .byte 12
    .byte 18
    .byte 24
    .byte 30
    .byte 36
    .byte 42
    .byte 48
    .byte 54

LivesBars
    .byte %00000000, $0E
    .byte %10000000, $0E
    .byte %10100000, $0E
    .byte %10101000, $0E


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start
```

## Line by line: the new lines

### `Score                          .byte`

The score, one byte, two BCD digits: the high nibble is the tens, the low
nibble is the ones. `[6502 Card p. 1]`

### `TensOff` / `OnesOff`

The offsets of the current tens and ones digits inside the `Digits` table.
They start at each digit's first row and are incremented row by row.

### `DigitColor                     .byte`

The HUD's color. The game takes it from the tens digit's color byte, so the
whole HUD is one color per frame.

### `Temp                           .byte`

A scratch byte for building the combined `PF1` pattern.

### `lda #$12` / `sta Score`

Set the score to BCD 12: the tens nibble is 1, the ones nibble is 2. The HUD
should show "12".

### `lda Score` / `lsr` four times

Extract the tens digit. Four logical shifts move the high nibble into the low
nibble, so the accumulator holds the tens digit, 0 through 9. `[6502 Card
p. 1]` `[Leventhal pp. 3-76-3-77]`

### `tax` / `lda Times6,X` / `sta TensOff`

Convert the digit to its table offset: `Times6` holds 0, 6, 12, and so on, so
digit `n` begins at byte `6 x n`. `[6502 Card p. 1]`

### `lda Score` / `and #$0F`

Extract the ones digit. The mask keeps the low nibble and clears the high.
`[6502 Card p. 1]`

### `tax` / `lda Times6,X` / `sta OnesOff`

Convert the ones digit to its offset the same way.

### `lda TensOff` / `clc` / `adc #5` / `tay`

Add 5 to reach the tens digit's color byte - the sixth byte of its six-byte
entry. `[6502 Card p. 1]`

### `lda Digits,Y` / `sta DigitColor`

Load the color. Every digit's entry ends with `$0E`, white, so the HUD is
white in this chapter.

### `ldy TensOff` / `lda Digits,Y`

In the row loop: load the tens digit's pattern for this row. Zero-page, Y-indexed.

### `asl` four times / `sta Temp`

Shift the four-bit pattern into the high nibble and save it. The tens digit
belongs in the high nibble of `PF1`; the ones will fill the low nibble.
`[Stella §5.0]`

### `ldy OnesOff` / `lda Digits,Y`

Load the ones digit's pattern for this row.

### `ora Temp`

Combine the two nibbles: `A` holds the ones in the low nibble, `Temp` holds
the tens in the high nibble. `ORA` merges them bit by bit. `[6502 Card p. 1]`
`[Leventhal pp. 3-79-3-80]`

### `sta HudLPF1+2,X`

Store the combined byte into the row's left-half pattern. The `+2` offset
places the digits on the game's HUD rows 2 through 6.

### `lda DigitColor` / `sta HudColorRows+2,X`

Give the row the HUD color, replacing Chapter 13's constant.

### `inc TensOff` / `inc OnesOff`

Advance both offsets to the next pattern row. Each pass through the loop
builds the next of the five digit rows.

### `Digits`

The digit table: ten entries of five four-bit patterns plus one color byte.
The four bits are the leftmost playfield bits of each digit; each bit is four
pixels wide, so each digit row is sixteen pixels. `[Stella §5.0]`

### `Times6`

The offset table: digit times six. Six bytes per digit entry.

## Why "12" appears

`Score = $12` splits into tens 1 and ones 2. `Times6` points at digit 1's
entry and digit 2's entry. The row loop reads row 0 of each entry, combines
the nibbles, and stores the byte; rows 1 through 4 follow. `DrawHudLine`
writes the byte to `PF1`, and the left half of the HUD shows "12". `[Stella
§5.0]`

The hundreds digit is still missing - `HudPF0` stays zero - and arrives with
the `Rev4` table in the next chapter.

## Reused lines

These lines are unchanged from Chapter 13:

| Line | What it does |
|------|--------------|
| `CLEAN_START` | Disables interrupts, clears decimal mode, zeroes registers, clears the stack |
| `lda #$84` / `sta COLUBK` | Sets the blue background |
| `lda #$C8` / `sta COLUPF` | Sets the playfield color |
| `lda #$46` / `sta COLUP0` | Sets the player color |
| `lda #$0E` / `sta COLUP1` | Sets the second player color |
| `lda #%11111111` / `sta PF1` | The 32-pixel stripe |
| `lda #0` / `sta PF0` / `sta PF2` | Clears the rest of the pattern |
| `lda #%00000011` / `sta NUSIZ0` | Three close copies |
| `lda #0` / `sta SpriteRow` / `sta FrameParity` | Zeroes the sprite row and frame flag |
| `lda #3` / `sta Lives` | Gives three lives |
| `lda #0` / `ldx #7` / `.PrepareHud_ClearHud` / `dex` / `bpl` | Clears the HUD arrays |
| `lda Lives` / `asl` / `tay` / `lda LivesBars,Y` / `sta HudRPF1+2,X` | Fills the lives bars |
| `inx` / `cpx #5` / `bne .PrepareHud_HudRow` | Closes the row loop |
| `lsr SWCHB` / `bcc Start` | Checks the reset switch |
| `VERTICAL_SYNC` | Emits 3 VSYNC lines plus 1 line with VSYNC off |
| `TIMER_SETUP 36` / `TIMER_WAIT` | Waits out the vertical blank |
| `lda #57` / `ldy #0` / `jsr SetObjectXPos` | Positions player 0 |
| `sta WSYNC` / `sta HMOVE` | Applies the fine motion |
| `lda FrameParity` / `eor #1` / `sta FrameParity` / `sta VDELP0` | Toggles the vertical delay |
| `lda #1` / `sta CTRLPF` / `.HudLoop` / `lda HudColorRows,X` / `sta COLUPF` / `jsr DrawHudLine` x2 / `inx` / `cpx #8` / `bne .HudLoop` | Draws the HUD rows |
| `ldx #0` / `jsr DrawHudLine` x4 | The four pad lines |
| `lda #0` / `sta CTRLPF` / `lda #$C8` / `sta COLUPF` / `lda #%11111111` / `sta PF1` / `ldx #172` | Returns to the play area |
| `.VisibleLoop` / `sta WSYNC` / `txa` / `and #1` / `bne .OddLine` | The two-line kernel split |
| `ldy SpriteRow` / `lda PlayerShip,Y` / `sta GRP0` / `inc SpriteRow` / `lda SpriteRow` / `and #7` / `sta SpriteRow` / `jmp .DoneUpdate` | Walks the ship rows |
| `lda #0` / `sta GRP1` | Copies new P0 into old P0 |
| `dex` / `bne .VisibleLoop` | Closes the visible loop |
| `TIMER_SETUP 28` / `TIMER_WAIT` | Waits out the overscan |
| `jmp NextFrame` | Starts the next frame |
| `org $fffc` / `.word Start` | Writes the reset and IRQ vectors |

## Cycle ledger

`PrepareHud` runs once in `Start`, so its cycles never touch the kernel
budget. The only kernel change is zero: `DrawHudLine` and the HUD loop are
identical to Chapter 13, and the frame is still 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch14/`:

```sh
make
stella SimpleInvaders.bin
```

You should see "12" on the left half of the HUD, and the lives bars on the
right.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The HUD's left half shows "12".
3. The lives bars are unchanged.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| BCD score | Two decimal digits in one byte |
| `Digits` | Five four-bit rows plus a color per digit |
| `Times6` | Digit to table offset |
| Nibble extraction | `lsr` x4 and `and #$0F` |
| Nibble combining | `asl` x4 and `ora` |

## Exercises

1. Change `Score` to `$99`. What does the HUD show?
2. Change `Score` to `$05`. Where is the zero's shape different from a space?
3. Change the color bytes in `Digits` to `$46`. What color is the HUD?
4. Explain why `Times6` holds multiples of six.
5. Predict how the hundreds digit will differ: which register, and why it
   needs a special table.

## Next

[Chapter 15 - Rev4](chapter-15-rev4.md)

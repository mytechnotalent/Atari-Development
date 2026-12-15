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
ScoreHi                        .byte
HundredsOff                    .byte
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
    lda #$01
    sta ScoreHi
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
    lda ScoreHi
    and #$0F
    tax
    lda Times6,X
    sta HundredsOff
    lda TensOff
    clc
    adc #5
    tay
    lda Digits,Y
    sta DigitColor
    ldx #0
.PrepareHud_HudRow
    ldy HundredsOff
    lda Digits,Y
    tay
    lda Rev4,Y
    asl
    asl
    asl
    asl
    sta HudPF0+2,X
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
    inc HundredsOff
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
Rev4
    .byte %0000
    .byte %1000
    .byte %0100
    .byte %1100
    .byte %0010
    .byte %1010
    .byte %0110
    .byte %1110
    .byte %0001
    .byte %1001
    .byte %0101
    .byte %1101
    .byte %0011
    .byte %1011
    .byte %0111
    .byte %1111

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

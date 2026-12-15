# Appendix 16 - Cheat Sheet

> **Part of:** the appendices, after [Appendix 15](appendix-15-sources.md).
>
> **Purpose:** the commands and numbers the whole book runs on, on one
> page.

## Build and run

```sh
cd examples/ch36
make
stella SimpleInvaders.bin
```

```sh
cd CHAPTERS
./verify.sh
```

```sh
dasm SimpleInvaders.asm -f3 -sSimpleInvaders.sym -oSimpleInvaders.bin
```

Check the frame in Stella's debugger: the status line reports 262
scanlines per frame.

## The frame

```text
3 VSYNC + 37 VBLANK + 193 picture + 29 overscan = 262 lines
228 color clocks per line, 68 blank + 160 visible
76 CPU cycles per line, 19,912 per frame
```

## The skeleton

```asm
    CLEAN_START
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

## Positioning one object

```asm
    lda PlayerX
    ldy #0
    jsr SetObjectXPos
```

`Y` selects the pair: 0 = P0, 1 = P1, 2 = M0, 3 = M1.

## The sprite window

```asm
    lda Row
    sec
    sbc #PLAYER_ROW
    cmp #8
    bcs .NoPlayer
    tay
    lda (PlayerGfxPtr),Y
    sta CurGRP0
.NoPlayer
```

## The score add

```asm
    sed
    clc
    lda Score
    adc #1
    sta Score
    lda ScoreHi
    adc #0
    sta ScoreHi
    cld
```

## The game's numbers

```text
PLAYFIELD_ROWS 81        PLAYER_ROW 66        SHOT_START_ROW 65
GROUND_ROW 75            PLAYER_MAX_X 152     ENEMY_MIN_X 0
ENEMY_MAX_X 152
EXPLOSION_TIME 24        ENEMY_MOVE_RATE 4    ENEMY_TYPES 84
START_LIVES 3            BombTimer 60         Respawn 30
GameOverTimer 60         SoundTimer 6/18      SoundTimer1 8/14
```

## The TIA, by purpose

```text
Sync:      VSYNC $00, VBLANK $01, WSYNC $02
Sprites:   GRP0 $1B, GRP1 $1C, NUSIZ0 $04, NUSIZ1 $05
Missiles:  ENAM0 $1D, ENAM1 $1E
Playfield: PF0 $0D, PF1 $0E, PF2 $0F, CTRLPF $0A
Colors:    COLUP0 $06, COLUP1 $07, COLUPF $08, COLUBK $09
Position:  RESP0 $10, RESP1 $11, RESM0 $12, RESM1 $13
Motion:    HMP0 $20, HMP1 $21, HMM0 $22, HMM1 $23, HMOVE $2A
Sound:     AUDC0 $15, AUDC1 $16, AUDF0 $17, AUDF1 $18, AUDV0 $19, AUDV1 $1A
Input:     INPT4 $3C, INPT5 $3D
```

## The RIOT, by purpose

```text
RAM:       $80-$FF (variables up, stack down)
Timer:     TIM64T $296, INTIM $284
Switches:  SWCHA $280, SWCHB $282
```

## The flags

```text
N negative  V overflow  B break  D decimal  I interrupt  Z zero  C carry
```

## Next

[Appendix 17 - Exercises Index](appendix-17-exercises-index.md)

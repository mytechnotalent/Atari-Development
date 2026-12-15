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
; CONSTANTS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
PLAYFIELD_BANDS                EQU 6
PLAYFIELD_ROWS                 EQU 81
PLAYER_ROW                     EQU 66
SHOT_START_ROW                 EQU 65
HIDDEN_ROW                     EQU $FF
FIRE_BIT                       EQU 8
LEFT_BIT                       EQU $40
RIGHT_BIT                      EQU $80
PLAYER_MIN_X                   EQU 1
PLAYER_MAX_X                   EQU 152
PF_COLLISION                   EQU 0
ENEMY_TYPES                    EQU 84
EXPLOSION_TIME                 EQU 24
START_LIVES                    EQU 3
GROUND_ROW                     EQU 75
ENEMY_MOVE_RATE                EQU 4
ENEMY_MIN_X                    EQU 0
ENEMY_MAX_X                    EQU 152


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VARIABLES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    seg.u Variables
    org $80
Level                          .byte
BackgroundColor                .byte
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
JetExpl                        .byte
GameState                      .byte
Respawn                        .byte
EnemyExpl                      .byte
PlayerColor                    .byte
EnemyColor                     .byte
PlayerX                        .byte
    IF PF_COLLISION
PrevX                          .byte
    ENDIF
ShotX                          .byte
ShotY                          .byte
PlayerGfxPtr                   ds 2
EnemyY                         .byte
EnemyX                         .byte
EnemyType                      .byte
EnemyDX                        .byte
EnemyCount                     .byte
EnemyMoveTimer                 .byte
TypeCounter                    .byte
BombX                          .byte
BombY                          .byte
BombTimer                      .byte
EnemyGfxPtr                    ds 2
ReleaseLock                    .byte
GameOverTimer                  .byte
Row                            .byte
BandIndex                      .byte
WriteBand                      .byte
NextPF0                        .byte
NextPF1                        .byte
NextPF2                        .byte
NextCPF                        .byte
RowsToBand                     .byte
BandLen                        ds 6
BandPF0                        ds 6
BandPF1                        ds 6
BandPF2                        ds 6
BandCPF                        ds 6
PfPtr                          ds 2
CurGRP0                        .byte
CurGRP1                        .byte
CurENAM0                       .byte
CurENAM1                       .byte
Temp                           .byte
Input                          .byte
Random                         .byte
SoundTimer                     .byte
SoundTimer1                    .byte
EnemyExpl1                     .byte
Sound1Freq                     .byte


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
; @details Clears memory, builds the game, and waits for fire
;          before the first enemy is spawned.
;
; @param   None
; @retval  None
Start
    CLEAN_START
    jsr Initialize
    lda #1
    sta GameState
    sta ReleaseLock
    lda #HIDDEN_ROW
    sta EnemyY
    lda #0
    sta EnemyCount
    jmp NextFrame

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Initialize
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Set up a new game.
;
; @details Resets the score, lives, positions, audio, and HUD
;          tables, then prepares the first visible rows.
;
; @param   None
; @retval  None
Initialize
    lda #0
    sta Score
    sta ScoreHi
    sta Level
    sta GameState
    sta ReleaseLock
    sta EnemyExpl
    sta JetExpl
    sta Respawn
    sta SoundTimer
    sta SoundTimer1
    sta EnemyExpl1
    sta Sound1Freq
    sta GameOverTimer
    lda #START_LIVES
    sta Lives
    lda #3
    sta EnemyCount
    lda #76
    sta PlayerX
    IF PF_COLLISION
    sta PrevX
    sta CXCLR
    ENDIF
    lda #76
    sta EnemyX
    lda #HIDDEN_ROW
    sta ShotY
    sta BombY
    lda #60
    sta BombTimer
    lda Random
    bne .Initialize_SeedDone
    lda #$D4
    sta Random
.Initialize_SeedDone
    lda #0
    sta AUDV0
    sta AUDV1
    sta GRP0
    sta GRP1
    sta ENAM0
    sta ENAM1
    sta PF0
    sta PF1
    sta PF2
    jsr BuildPlayfield
    lda BandLen
    sta RowsToBand
    jsr PrepareHud
    jsr SelectSprites
    jsr SpawnEnemy
    lda #0
    sta Row
    sta CurGRP0
    sta CurGRP1
    sta CurENAM0
    sta CurENAM1
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; BuildPlayfield
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Load the playfield bands.
;
; @details Reads the background color, then walks the level's
;          band data through a pointer and copies each band into
;          RAM, stopping at the zero terminator.
;
; @param   None
; @retval  None
BuildPlayfield
    ldx Level
    lda LevelPtrLo,X
    sta PfPtr
    lda LevelPtrHi,X
    sta PfPtr+1
    ldy #0
    lda (PfPtr),Y
    sta BackgroundColor
    iny
    ldx #0
.BuildPlayfield_Loop
    lda (PfPtr),Y
    beq .BuildPlayfield_Done
    sta BandLen,X
    iny
    lda (PfPtr),Y
    sta BandPF0,X
    iny
    lda (PfPtr),Y
    sta BandPF1,X
    iny
    lda (PfPtr),Y
    sta BandPF2,X
    iny
    lda (PfPtr),Y
    sta BandCPF,X
    iny
    inx
    cpx #PLAYFIELD_BANDS
    bcc .BuildPlayfield_Loop
.BuildPlayfield_Done
    lda #0
    sta BandLen,X
    sta BandPF0,X
    sta BandPF1,X
    sta BandPF2,X
    sta BandCPF,X
    rts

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
    bcs .NextFrame_Run
    jmp Start
.NextFrame_Run
; 1 + 3 lines of VSYNC
    VERTICAL_SYNC
; 37 lines of underscan
    lda #2
    sta VBLANK
    TIMER_SETUP 37
    jsr VerticalBlank
    TIMER_WAIT
    lda #0
    sta VBLANK
; 192 lines of frame
    jsr VisibleFrame
; 29 lines of overscan
    lda #2
    sta VBLANK
    TIMER_SETUP 29
    jsr UpdateGame
    TIMER_WAIT
; total = 262 lines, go to next frame
    jmp NextFrame

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VerticalBlank
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Prepare the next picture.
;
; @details Clears the sprites, positions the objects, and loads
;          the first playfield band before the picture starts.
;
; @param   None
; @retval  None
VerticalBlank
    lda #0
    sta PF0
    sta PF1
    sta PF2
    sta GRP0
    sta GRP1
    sta ENAM0
    sta ENAM1
    sta CTRLPF
    lda #$10
    sta NUSIZ0
    sta NUSIZ1
    jsr SelectSprites
    lda PlayerColor
    sta COLUP0
    lda EnemyColor
    sta COLUP1
    jsr PrepareHud
    lda PlayerX
    ldy #0
    jsr SetObjectXPos
    lda EnemyX
    ldy #1
    jsr SetObjectXPos
    lda ShotX
    ldy #2
    jsr SetObjectXPos
    lda BombX
    ldy #3
    jsr SetObjectXPos
    sta WSYNC
    sta HMOVE
    ldx #0
    lda BandPF0,X
    sta PF0
    lda BandPF1,X
    sta PF1
    lda BandPF2,X
    sta PF2
    lda BandCPF,X
    sta COLUPF
    lda BackgroundColor
    sta COLUBK
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; SelectSprites
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Pick the current graphics.
;
; @details Chooses the normal or explosion sprite and color for
;          the player and enemy.
;
; @param   None
; @retval  None
SelectSprites
    lda JetExpl
    beq .SelectSprites_PlayerNormal
    and #4
    bne .SelectSprites_PlayerBlast2
    lda #<PlayerBlast1
    sta PlayerGfxPtr
    lda #>PlayerBlast1
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerBlast2
    lda #<PlayerBlast2
    sta PlayerGfxPtr
    lda #>PlayerBlast2
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerNormal
    lda GameState
    ora Respawn
    beq .SelectSprites_PlayerShow
    lda #<BlankSprite
    sta PlayerGfxPtr
    lda #>BlankSprite
    sta PlayerGfxPtr+1
    jmp .SelectSprites_PlayerColor
.SelectSprites_PlayerShow
    lda #<PlayerShip
    sta PlayerGfxPtr
    lda #>PlayerShip
    sta PlayerGfxPtr+1
.SelectSprites_PlayerColor
    ldy #8
    lda (PlayerGfxPtr),Y
    sta PlayerColor
.SelectSprites_Enemy
    lda EnemyY
    cmp #HIDDEN_ROW
    bne .SelectSprites_EnemyVisible
    lda #<BlankSprite
    sta EnemyGfxPtr
    lda #>BlankSprite
    sta EnemyGfxPtr+1
    jmp .SelectSprites_EnemyColor
.SelectSprites_EnemyVisible
    lda EnemyExpl
    beq .SelectSprites_EnemyNormal
    and #4
    bne .SelectSprites_EnemyBlast2
    lda #<EnemyBlast1
    sta EnemyGfxPtr
    lda #>EnemyBlast1
    sta EnemyGfxPtr+1
    jmp .SelectSprites_EnemyColor
.SelectSprites_EnemyBlast2
    lda #<EnemyBlast2
    sta EnemyGfxPtr
    lda #>EnemyBlast2
    sta EnemyGfxPtr+1
    jmp .SelectSprites_EnemyColor
.SelectSprites_EnemyNormal
    lda #0
    sta EnemyGfxPtr+1
    lda EnemyType
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
    sta EnemyGfxPtr
    lda EnemyGfxPtr
    clc
    adc EnemyType
    sta EnemyGfxPtr
    lda EnemyGfxPtr+1
    adc #0
    sta EnemyGfxPtr+1
    lda EnemyGfxPtr
    clc
    adc #<EnemyShip0
    sta EnemyGfxPtr
    lda EnemyGfxPtr+1
    adc #>EnemyShip0
    sta EnemyGfxPtr+1
.SelectSprites_EnemyColor
    ldy #8
    lda (EnemyGfxPtr),Y
    sta EnemyColor
    rts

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
    lda ScoreHi
    and #$0F
    tax
    lda Times6,X
    sta HundredsOff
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
    iny
    lda LivesBars,Y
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

    align $100
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VisibleFrame
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Draw the visible picture.
;
; @details Draws the HUD, then walks the playfield bands and
;          sprite rows for the visible scanlines.
;
; @param   None
; @retval  None
VisibleFrame
    lda BackgroundColor
    sta COLUBK
    lda #1
    sta CTRLPF
    ldx #0
.VisibleFrame_HudLoop
    lda HudColorRows,X
    sta COLUPF
    jsr DrawHudLine
    jsr DrawHudLine
    inx
    cpx #8
    bne .VisibleFrame_HudLoop
    ldx #0
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    jsr DrawHudLine
    lda #0
    sta CTRLPF
    sta PF0
    sta PF1
    sta PF2
    lda BandCPF
    sta COLUPF
    lda PlayerColor
    sta COLUP0
    lda EnemyColor
    sta COLUP1
    lda #0
    sta Row
    sta BandIndex
    sta WriteBand
    lda BandLen
    sta RowsToBand
    sta CurENAM0
    sta CurENAM1
.VisibleFrame_SpaceLoop
    lda WriteBand
    beq .VisibleFrame_NoBand
    ldx NextPF1
    ldy NextPF2
    lda NextCPF
    sta WSYNC
    sta COLUPF
    lda NextPF0
    sta PF0
    stx PF1
    sty PF2
    lda #0
    sta WriteBand
    jmp .VisibleFrame_BandDone
.VisibleFrame_NoBand
    sta WSYNC
.VisibleFrame_BandDone
    lda #0
    sta CurGRP0
    sta CurGRP1
    lda Row
    sec
    sbc #PLAYER_ROW
    cmp #8
    bcs .VisibleFrame_NoPlayer
    tay
    lda (PlayerGfxPtr),Y
    sta CurGRP0
.VisibleFrame_NoPlayer
    lda Row
    sec
    sbc EnemyY
    cmp #8
    bcs .VisibleFrame_NoEnemy
    tay
    lda (EnemyGfxPtr),Y
    sta CurGRP1
.VisibleFrame_NoEnemy
    inc Row
    dec RowsToBand
    bne .VisibleFrame_NoBandChange
    ldx BandIndex
    inx
    stx BandIndex
    lda BandLen,X
    sta RowsToBand
    lda BandPF1,X
    sta NextPF1
    lda BandPF2,X
    sta NextPF2
    lda BandPF0,X
    sta NextPF0
    lda BandCPF,X
    sta NextCPF
    lda #1
    sta WriteBand
.VisibleFrame_NoBandChange
    ldx CurENAM0
    ldy CurENAM1
    sta WSYNC
    stx ENAM0
    sty ENAM1
    lda CurGRP0
    sta GRP0
    lda CurGRP1
    sta GRP1
    ldx Row
    lda #0
    sta CurENAM0
    sta CurENAM1
    cpx ShotY
    bne .VisibleFrame_NoShot
    lda #2
    sta CurENAM0
.VisibleFrame_NoShot
    cpx BombY
    bne .VisibleFrame_NoBomb
    lda #2
    sta CurENAM1
.VisibleFrame_NoBomb
    lda Row
    cmp #PLAYFIELD_ROWS
    beq .VisibleFrame_PlayDone
    jmp .VisibleFrame_SpaceLoop
.VisibleFrame_PlayDone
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
; UpdateGame
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Run one game tick.
;
; @details Handles input, explosions, movement, and collisions
;          during overscan.
;
; @param   None
; @retval  None
UpdateGame
    jsr UpdateRandom
    jsr ReadInput
    lda GameState
    beq .UpdateGame_Playing
    jsr GameOverInput
    rts
.UpdateGame_Playing
    lda JetExpl
    beq .UpdateGame_NoPlayerExpl
    dec JetExpl
    bne .UpdateGame_NoPlayerExpl
    lda Lives
    beq .UpdateGame_GameOver
    lda #76
    sta PlayerX
    IF PF_COLLISION
    sta PrevX
    sta CXCLR
    ENDIF
    lda #30
    sta Respawn
    jmp .UpdateGame_NoPlayerExpl
.UpdateGame_GameOver
    lda #1
    sta GameState
    sta ReleaseLock
    lda #60
    sta GameOverTimer
    lda #0
    sta AUDV0
    sta AUDV1
    sta SoundTimer
    sta SoundTimer1
    sta EnemyExpl1
    sta EnemyCount
    sta EnemyExpl
    sta JetExpl
    lda #HIDDEN_ROW
    sta EnemyY
    sta BombY
    sta ShotY
    rts
.UpdateGame_NoPlayerExpl
    lda EnemyExpl
    beq .UpdateGame_NoEnemyExpl
    dec EnemyExpl
    bne .UpdateGame_NoEnemyExpl
    lda EnemyCount
    bne .UpdateGame_SpawnNext
    jsr SpawnWave
    jmp .UpdateGame_NoEnemyExpl
.UpdateGame_SpawnNext
    jsr SpawnEnemy
.UpdateGame_NoEnemyExpl
    lda Respawn
    beq .UpdateGame_NoRespawn
    dec Respawn
.UpdateGame_NoRespawn
    lda JetExpl
    bne .UpdateGame_SkipPlayer
    jsr UpdatePlayer
    jsr UpdateFire
.UpdateGame_SkipPlayer
    jsr UpdateShot
    jsr UpdateBomb
    jsr UpdateEnemies
    jsr UpdateSound
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateRandom
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Step the random generator.
;
; @details Advances the linear-feedback shift register used for
;          enemy placement.
;
; @param   None
; @retval  None
UpdateRandom
    lda Random
    asl
    eor Random
    asl
    eor Random
    asl
    asl
    eor Random
    asl
    rol Random
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ReadInput
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Sample the controllers.
;
; @details Combines both joysticks and fire buttons into a
;          single input byte.
;
; @param   None
; @retval  None
ReadInput
    lda SWCHA
    sta Temp
    asl
    asl
    asl
    asl
    and Temp
    sta Input
    lda #0
    bit INPT4
    bpl .ReadInput_Fire
    bit INPT5
    bmi .ReadInput_NoFire
.ReadInput_Fire
    lda #FIRE_BIT
.ReadInput_NoFire
    ora Input
    sta Input
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; GameOverInput
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Handle game over.
;
; @details Waits for the fire button to be released and pressed
;          again to restart.
;
; @param   None
; @retval  None
GameOverInput
    lda GameOverTimer
    beq .GameOverInput_CheckFire
    dec GameOverTimer
    bne .GameOverInput_CheckFire
    lda #0
    sta ReleaseLock
.GameOverInput_CheckFire
    lda Input
    and #FIRE_BIT
    bne .GameOverInput_Held
    lda #0
    sta ReleaseLock
    rts
.GameOverInput_Held
    lda ReleaseLock
    bne .GameOverInput_Done
    jsr Initialize
.GameOverInput_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; SpawnWave
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Start a new wave.
;
; @details Resets the enemy count and spawns the next enemy at
;          the top.
;
; @param   None
; @retval  None
SpawnWave
    lda #3
    sta EnemyCount
    jsr SpawnEnemy
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; SpawnEnemy
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Spawn an enemy.
;
; @details Chooses a random position and direction and resets
;          the enemy and bomb state.
;
; @param   None
; @retval  None
SpawnEnemy
    lda Random
    and #$70
    clc
    adc #16
    sta EnemyX
    lda Random
    and #7
    clc
    adc #8
    sta EnemyY
    inc TypeCounter
    lda TypeCounter
    clc
    adc Random
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
    cmp #ENEMY_TYPES
    bcc .SpawnEnemy_TypeDone
    sbc #84
.SpawnEnemy_TypeDone
    sta EnemyType
    jsr UpdateRandom
    lda Random
    lsr
    lsr
    lsr
    and #3
    tay
    lda EnemyDXTable,Y
    sta EnemyDX
    lda #0
    sta EnemyMoveTimer
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta BombY
    lda #60
    sta BombTimer
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdatePlayer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Move the player.
;
; @details Applies left and right input within the playfield
;          bounds.
;
; @param   None
; @retval  None
UpdatePlayer
    IF PF_COLLISION
    lda CXP0FB
    and #$C0
    beq .UpdatePlayer_NoWall
    lda PrevX
    sta PlayerX
    jmp .UpdatePlayer_Done
.UpdatePlayer_NoWall
    lda PlayerX
    sta PrevX
    ENDIF
    lda Input
    and #LEFT_BIT
    bne .UpdatePlayer_Right
    lda PlayerX
    cmp #PLAYER_MIN_X
    bcc .UpdatePlayer_Right
    dec PlayerX
.UpdatePlayer_Right
    lda Input
    and #RIGHT_BIT
    bne .UpdatePlayer_Done
    lda PlayerX
    cmp #PLAYER_MAX_X
    bcs .UpdatePlayer_Done
    inc PlayerX
.UpdatePlayer_Done
    IF PF_COLLISION
    sta CXCLR
    ENDIF
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateFire
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Launch a missile.
;
; @details Fires the player shot when the fire button
;          is pressed
;          and the slot is free.
;
; @param   None
; @retval  None
UpdateFire
    lda Input
    and #FIRE_BIT
    beq .UpdateFire_Done
    lda ShotY
    cmp #HIDDEN_ROW
    bne .UpdateFire_Done
    lda PlayerX
    clc
    adc #3
    sta ShotX
    lda #SHOT_START_ROW
    sta ShotY
    jsr PlayPlayerShotSound
.UpdateFire_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PlayPlayerShotSound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Player shot sound.
;
; @details Configures audio channel 0 for the player missile.
;
; @param   None
; @retval  None
PlayPlayerShotSound
    lda #12
    sta AUDC0
    lda #5
    sta AUDF0
    lda #10
    sta AUDV0
    lda #6
    sta SoundTimer
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateShot
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Advance the player shot.
;
; @details Moves the missile upward and checks it against the
;          enemy.
;
; @param   None
; @retval  None
UpdateShot
    lda ShotY
    cmp #HIDDEN_ROW
    beq .UpdateShot_Done
    cmp #0
    beq .UpdateShot_HideTop
    cmp #3
    bcc .UpdateShot_SetTop
    sec
    sbc #3
    sta ShotY
    jsr CheckEnemyHit
    rts
.UpdateShot_SetTop
    lda #0
    sta ShotY
    rts
.UpdateShot_HideTop
    lda #HIDDEN_ROW
    sta ShotY
.UpdateShot_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; CheckEnemyHit
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Test the shot hit.
;
; @details Returns carry set when the player missile overlaps
;          the enemy, scoring a kill.
;
; @param   None
; @retval  None
CheckEnemyHit
    lda EnemyCount
    beq .CheckEnemyHit_No
    lda EnemyExpl
    bne .CheckEnemyHit_No
    lda ShotX
    sec
    sbc EnemyX
    bcs .CheckEnemyHit_Pos
    eor #$FF
    adc #1
.CheckEnemyHit_Pos
    cmp #10
    bcs .CheckEnemyHit_No
    lda ShotY
    sec
    sbc EnemyY
    cmp #8
    bcs .CheckEnemyHit_No
    lda #EXPLOSION_TIME
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta ShotY
    sed
    clc
    lda Score
    adc #1
    sta Score
    lda ScoreHi
    adc #0
    sta ScoreHi
    cld
    lda ScoreHi
    cmp #$10
    bcc .CheckEnemyHit_ScoreDone
    lda #0
    sta ScoreHi
    sta Score
.CheckEnemyHit_ScoreDone
    dec EnemyCount
    jsr PlayEnemyExplSound
    sec
    rts
.CheckEnemyHit_No
    clc
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PlayEnemyExplSound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Enemy explosion sound.
;
; @details Configures audio channel 1 for the enemy explosion.
;
; @param   None
; @retval  None
PlayEnemyExplSound
    lda #8
    sta AUDC1
    lda #2
    sta AUDF1
    sta Sound1Freq
    lda #12
    sta AUDV1
    lda #14
    sta SoundTimer1
    lda #1
    sta EnemyExpl1
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateBomb
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Advance the enemy bomb.
;
; @details Moves the bomb down and tests it against the player
;          and the ground.
;
; @param   None
; @retval  None
UpdateBomb
    lda BombY
    cmp #HIDDEN_ROW
    beq .UpdateBomb_Done
    inc BombY
    lda BombY
    cmp #PLAYER_ROW
    bcc .UpdateBomb_Done
    cmp #PLAYER_ROW+8
    bcs .UpdateBomb_Ground
    lda Respawn
    bne .UpdateBomb_Done
    lda JetExpl
    bne .UpdateBomb_Done
    lda BombX
    sec
    sbc PlayerX
    bcs .UpdateBomb_XPos
    eor #$FF
    adc #1
.UpdateBomb_XPos
    cmp #10
    bcs .UpdateBomb_Done
    jsr HitPlayer
    rts
.UpdateBomb_Ground
    cmp #GROUND_ROW
    bcc .UpdateBomb_Done
    lda #HIDDEN_ROW
    sta BombY
.UpdateBomb_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; HitPlayer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Damage the player.
;
; @details Starts the player explosion, removes a life, and
;          clears the missiles.
;
; @param   None
; @retval  None
HitPlayer
    lda JetExpl
    bne .HitPlayer_Done
    lda Respawn
    bne .HitPlayer_Done
    lda #EXPLOSION_TIME
    sta JetExpl
    dec Lives
    lda #HIDDEN_ROW
    sta ShotY
    sta BombY
    jsr PlayPlayerExplSound
.HitPlayer_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PlayPlayerExplSound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Player explosion sound.
;
; @details Configures audio channel 0 for the player explosion.
;
; @param   None
; @retval  None
PlayPlayerExplSound
    lda #8
    sta AUDC0
    lda #24
    sta AUDF0
    lda #12
    sta AUDV0
    lda #18
    sta SoundTimer
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateEnemies
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Move the enemy.
;
; @details Weaves the enemy across the screen, drops bombs, and
;          detects a ground hit.
;
; @param   None
; @retval  None
UpdateEnemies
    lda EnemyExpl
    bne .UpdateEnemies_Done
    lda EnemyY
    cmp #HIDDEN_ROW
    beq .UpdateEnemies_Done
    inc EnemyMoveTimer
    lda EnemyMoveTimer
    and #ENEMY_MOVE_RATE-1
    bne .UpdateEnemies_Bomb
    lda EnemyX
    clc
    adc EnemyDX
    cmp #ENEMY_MIN_X
    bcc .UpdateEnemies_Bounce
    cmp #ENEMY_MAX_X+1
    bcs .UpdateEnemies_Bounce
    sta EnemyX
    jmp .UpdateEnemies_MoveY
.UpdateEnemies_Bounce
    lda EnemyDX
    eor #$FF
    clc
    adc #1
    sta EnemyDX
.UpdateEnemies_MoveY
    inc EnemyY
    lda EnemyY
    clc
    adc #8
    cmp #GROUND_ROW
    bcc .UpdateEnemies_Bomb
    lda #EXPLOSION_TIME
    sta EnemyExpl
    lda #HIDDEN_ROW
    sta BombY
    dec EnemyCount
    jsr PlayEnemyExplSound
    rts
.UpdateEnemies_Bomb
    lda BombTimer
    beq .UpdateEnemies_DropBomb
    dec BombTimer
    rts
.UpdateEnemies_DropBomb
    lda BombY
    cmp #HIDDEN_ROW
    bne .UpdateEnemies_ResetBombTimer
    lda EnemyX
    clc
    adc #3
    sta BombX
    lda EnemyY
    clc
    adc #8
    sta BombY
    jsr PlayEnemyShotSound
.UpdateEnemies_ResetBombTimer
    lda #60
    sta BombTimer
.UpdateEnemies_Done
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; PlayEnemyShotSound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Enemy shot sound.
;
; @details Configures audio channel 1 for the enemy bomb.
;
; @param   None
; @retval  None
PlayEnemyShotSound
    lda #4
    sta AUDC1
    lda #18
    sta AUDF1
    lda #8
    sta AUDV1
    lda #8
    sta SoundTimer1
    lda #0
    sta EnemyExpl1
    rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdateSound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Advance the sounds.
;
; @details Counts down the sound timers and updates the audio
;          registers.
;
; @param   None
; @retval  None
UpdateSound
    lda SoundTimer
    beq .UpdateSound_NoPlayer
    dec SoundTimer
    bne .UpdateSound_NoPlayer
    lda #0
    sta AUDV0
.UpdateSound_NoPlayer
    lda SoundTimer1
    beq .UpdateSound_Done
    dec SoundTimer1
    lda EnemyExpl1
    beq .UpdateSound_NoEnemyExpl
    inc Sound1Freq
    lda Sound1Freq
    sta AUDF1
    lda SoundTimer1
    sta AUDV1
    bne .UpdateSound_Done
    lda #0
    sta AUDV1
    sta EnemyExpl1
    rts
.UpdateSound_NoEnemyExpl
    lda SoundTimer1
    bne .UpdateSound_Done
    lda #0
    sta AUDV1
.UpdateSound_Done
    rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DATA
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

BlankSprite
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte %00000000
    .byte $00

PlayerShip
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00111100
    .byte %00100100
    .byte %00100100
    .byte %00011000
    .byte $1E
PlayerBlast1
    .byte %00000000
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $0E
PlayerBlast2
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11011011
    .byte %11011011
    .byte %01100110
    .byte %00111100
    .byte %00011000
    .byte $46

EnemyDXTable
    .byte %11111111
    .byte %00000000
    .byte %00000001
    .byte %00000000
EnemyShip0
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $02
EnemyShip1
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $04
EnemyShip2
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $06
EnemyShip3
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $08
EnemyShip4
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $0A
EnemyShip5
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $0C
EnemyShip6
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $0E
EnemyShip7
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $22
EnemyShip8
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $24
EnemyShip9
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $26
EnemyShip10
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $28
EnemyShip11
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $2A
EnemyShip12
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $2C
EnemyShip13
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00100100
    .byte $2E
EnemyShip14
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $32
EnemyShip15
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $34
EnemyShip16
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $36
EnemyShip17
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $38
EnemyShip18
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $3A
EnemyShip19
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $3C
EnemyShip20
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %01100110
    .byte $3E
EnemyShip21
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $42
EnemyShip22
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $44
EnemyShip23
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $46
EnemyShip24
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $48
EnemyShip25
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $4A
EnemyShip26
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $4C
EnemyShip27
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte $4E
EnemyShip28
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $52
EnemyShip29
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $54
EnemyShip30
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $56
EnemyShip31
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $58
EnemyShip32
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $5A
EnemyShip33
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $5C
EnemyShip34
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00111100
    .byte $5E
EnemyShip35
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $62
EnemyShip36
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $64
EnemyShip37
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $66
EnemyShip38
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $68
EnemyShip39
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $6A
EnemyShip40
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $6C
EnemyShip41
    .byte %00011000
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte %10000001
    .byte $6E
EnemyShip42
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $72
EnemyShip43
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $74
EnemyShip44
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $76
EnemyShip45
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $78
EnemyShip46
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $7A
EnemyShip47
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $7C
EnemyShip48
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $7E
EnemyShip49
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $82
EnemyShip50
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $84
EnemyShip51
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $86
EnemyShip52
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $88
EnemyShip53
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $8A
EnemyShip54
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $8C
EnemyShip55
    .byte %01000010
    .byte %00100100
    .byte %01011010
    .byte %11111111
    .byte %11111111
    .byte %01011010
    .byte %00100100
    .byte %01000010
    .byte $8E
EnemyShip56
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $92
EnemyShip57
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $94
EnemyShip58
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $96
EnemyShip59
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $98
EnemyShip60
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $9A
EnemyShip61
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $9C
EnemyShip62
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %00011000
    .byte %00111100
    .byte %01100110
    .byte %11000011
    .byte $9E
EnemyShip63
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $A2
EnemyShip64
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $A4
EnemyShip65
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $A6
EnemyShip66
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $A8
EnemyShip67
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $AA
EnemyShip68
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $AC
EnemyShip69
    .byte %00011000
    .byte %00111100
    .byte %01111110
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte %00011000
    .byte %00000000
    .byte $AE
EnemyShip70
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $B2
EnemyShip71
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $B4
EnemyShip72
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $B6
EnemyShip73
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $B8
EnemyShip74
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $BA
EnemyShip75
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $BC
EnemyShip76
    .byte %10000001
    .byte %01000010
    .byte %00100100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte $BE
EnemyShip77
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $C2
EnemyShip78
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $C4
EnemyShip79
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $C6
EnemyShip80
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $C8
EnemyShip81
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $CA
EnemyShip82
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $CC
EnemyShip83
    .byte %00111100
    .byte %01111110
    .byte %11011011
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00111100
    .byte $CE
EnemyBlast1
    .byte %00000000
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %00000000
    .byte $0E
EnemyBlast2
    .byte %00100100
    .byte %01011010
    .byte %10111101
    .byte %11111111
    .byte %11111111
    .byte %10111101
    .byte %01011010
    .byte %00100100
    .byte $46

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

LevelPtrLo
    .byte <PlayfieldData
LevelPtrHi
    .byte >PlayfieldData
    align $100
PlayfieldData
    .byte $00
    .byte 73, %00000000, %00000000, %00000000, $00
    .byte 2,  %00000000, %00011000, %00100100, $32
    .byte 2,  %11110000, %11111111, %11111111, $C8
    .byte 4,  %11110000, %11111111, %11111111, $00
    .byte 0


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; EPILOGUE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    org $fffc
    .word Start
    .word Start

# Chapter 32 - The Game Over State

> **Before you start:** [Chapter 31 - The Bomb](chapter-31-the-bomb.md)
>
> **Goal:** close the game's life cycle - the start gate, game over, and
> fire-to-restart - with the game's `Initialize`, `GameOverInput`, and
> `VerticalBlank` routines.

## What you'll build

The game now has a beginning and an end. Power on, and the field waits -
press fire, and the game begins with three lives and a score of zero. Spend
all three lives, and the game ends: everything hides, a one-second lock
passes, and fire starts the next game. Along the way the book's scattered
start-up code collects into the game's real `Initialize` routine, and the
vertical blank becomes the game's real `VerticalBlank` subroutine.

The complete source is in
[`examples/ch32/SimpleInvaders.asm`](examples/ch32/SimpleInvaders.asm).

## New idea: a one-bit game state

`GameState` separates the game's two lives: zero means playing, anything
else means game over. The tick obeys it:

```asm
    lda GameState
    beq .UpdateGame_Playing
    jsr GameOverInput
    rts
```

When the game is over, nothing moves - only `GameOverInput` runs, watching
for the fire button. `[6502 Card p. 1]`

The start-up plants the gate:

```asm
    lda #1
    sta GameState
    sta ReleaseLock
    lda #HIDDEN_ROW
    sta EnemyY
    lda #0
    sta EnemyCount
```

`Start` builds the game with `Initialize`, then immediately declares it over
- the field shows the HUD and waits. `[Stella §3.2]`

Two variables guard the restart. `GameOverTimer` counts down a one-second
hold - set to 60 only when a game ends in play, so the fire button that
witnessed the death cannot instantly restart. `ReleaseLock` demands a
*release*: the button must come up and go down again. `[Stella §3.2]`

## The code

The full listing is in
[`examples/ch32/SimpleInvaders.asm`](examples/ch32/SimpleInvaders.asm). The
new pieces:

### In the constants

```asm
START_LIVES                    EQU 3
```

### In the variables

```asm
ReleaseLock                    .byte
GameOverTimer                  .byte
SoundTimer                     .byte
SoundTimer1                    .byte
EnemyExpl1                     .byte
Sound1Freq                     .byte
```

### In PlayfieldData

```asm
PlayfieldData
    .byte $00
```

The playfield table's first byte is the background color. It changes from
Chapter 31's `$84` to `$00` - a black background - while the four visible
band records keep drawing the playfield. `BuildPlayfield` loads the header
into `BackgroundColor` on start-up.

### The new Start

```asm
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
```

### In the vertical blank

```asm
    TIMER_SETUP 36
    jsr VerticalBlank
    TIMER_WAIT
```

### In UpdateGame, the gate

```asm
    jsr UpdateRandom
    jsr ReadInput
    lda GameState
    beq .UpdateGame_Playing
    jsr GameOverInput
    rts
.UpdateGame_Playing
```

### In UpdateGame, the completed game-over branch

```asm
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
```

### The new routines

```asm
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
```

```asm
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
```

```asm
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
```

## Line by line: the gate

### `lda #1` / `sta GameState` / `sta ReleaseLock`

`Start` flips the game into its over state. The release lock starts engaged,
so a fire button held down at power-up cannot start a game by accident.

### `lda #HIDDEN_ROW` / `sta EnemyY` / `lda #0` / `sta EnemyCount`

No enemy on the field. `Initialize` already spawned one; the gate hides it
and clears the count - the game does not begin until the button says so.

Hiding `EnemyY` is not enough by itself. The kernel's row test subtracts
`EnemyY` from an unsigned `Row`, and `HIDDEN_ROW` wraps that subtraction
into a visible range, so the enemy would draw seven ghost rows at the top of
the screen. `SelectSprites` checks `EnemyY` first and points `EnemyGfxPtr`
at `BlankSprite` while the enemy is hidden. That one branch blanks the
enemy for the start gate and for game over without disturbing the normal
and explosion paths.

### `lda GameState` / `beq .UpdateGame_Playing` / `jsr GameOverInput` / `rts`

The tick's fork. Playing falls through to the whole machine; game over runs
only the button watcher.

### `lda GameOverTimer` / `beq .GameOverInput_CheckFire` / `dec GameOverTimer` / `bne .GameOverInput_CheckFire` / `lda #0` / `sta ReleaseLock`

The hold. When a game ends in play, the timer holds the lock for sixty
frames - one second - then releases. On a power-on gate the timer starts at
zero, so the lock releases on the very first frame the button is up.

### `lda Input` / `and #FIRE_BIT` / `bne .GameOverInput_Held` / `lda #0` / `sta ReleaseLock` / `rts`

Button up: release the lock. The game cannot restart while the button stays
held.

### `.GameOverInput_Held` / `lda ReleaseLock` / `bne .GameOverInput_Done` / `jsr Initialize`

Button down with the lock released: build a new game. `Initialize` zeroes
`GameState`, so the next tick runs the playing path.

## Line by line: Initialize

### the long `sta` chain

One zeroing run through every state byte: score, level, game state, lock,
explosions, respawn, sound, and the game-over timer. `[6502 Card p. 1]`

### `lda #START_LIVES` / `sta Lives` / `lda #3` / `sta EnemyCount`

Three lives, a wave of three. The constant names the game's rule.

### `lda #76` / `sta PlayerX` / `sta EnemyX`

Both fighters at the field's center column. `SpawnEnemy` overwrites the
enemy's position a moment later. With `PF_COLLISION` on, that same `A`
value seeds `PrevX` and clears `CXCLR` before the first frame.

### `lda #HIDDEN_ROW` / `sta ShotY` / `sta BombY` / `lda #60` / `sta BombTimer`

No missiles in flight; the first bomb armed for sixty frames out.

### `lda Random` / `bne .Initialize_SeedDone` / `lda #$D4` / `sta Random`

The seed check, now in its real home. A cold start plants `$D4`; a restart
keeps the running generator, so consecutive games differ. `[Determinism]`

### `jsr BuildPlayfield` / `lda BandLen` / `sta RowsToBand` / `jsr PrepareHud` / `jsr SelectSprites` / `jsr SpawnEnemy`

Build the field, the HUD, the sprite pointers, and the first enemy - the
book's scattered start-up code, gathered into the game's order.

### the final zeroing run

`Row`, `CurGRP0/1`, `CurENAM0/1` - the kernel's working state starts clean.

## Line by line: VerticalBlank

### the `lda #0` store chain

Blank the playfield, both players, both missiles, and the playfield control
- the picture starts from nothing every frame. `[Stella §5.0, §6.3]`

### `lda #$10` / `sta NUSIZ0` / `sta NUSIZ1`

The widths, every frame - the vertical blank owns them now.

### `jsr SelectSprites` and the two color loads

Pick the sprites and their colors for this frame's state.

### `jsr PrepareHud`

The HUD now rebuilds every frame. The lives bars follow `Lives` down as the
game plays - the reason the routine moved out of `Start`.

### the four `SetObjectXPos` calls

All four objects positioned from their variables, then one `WSYNC` and one
`HMOVE`. `[Stella §8.0]`

### the band preload and `BackgroundColor`

Band zero's pattern and color are on the TIA before the first visible line,
and `BackgroundColor` - loaded by `BuildPlayfield` from the first byte of
`PlayfieldData` - colors the border every frame. `[Stella §5.0, §4.0]`

## What retires

Three of the book's early experiments end here, replaced by the game's real
choices: the playfield's background byte changes from `$84` to `$00` - the
black field; the score's opening 112 becomes a real zero; and the `VDELP0`
vertical-delay toggle - the book's two-line lesson - is removed entirely,
because the finished game never writes it. The two-line *habit* survives:
the kernel still splits every row across two scanlines. `[Stella §6.3]`

## Reused lines

The kernel, the band machine, `BuildPlayfield`, `PrepareHud`, `DrawHudLine`,
`SetObjectXPos`, `SpawnEnemy`, `SpawnWave`, `CheckEnemyHit`, `UpdateEnemies`,
`UpdateBomb`, `HitPlayer`, `UpdateRandom`, `ReadInput`, `UpdatePlayer`,
`UpdateFire`, `UpdateShot`, and the data tables are unchanged from Chapter
31. `SelectSprites` gains only the hidden-enemy guard above; its normal and
explosion paths are untouched. The full listing is in
[`examples/ch32/SimpleInvaders.asm`](examples/ch32/SimpleInvaders.asm).

## Cycle ledger

`VerticalBlank` - roughly 450 cycles with `PrepareHud` and the four
positions - runs inside the 36-line timer window; `UpdateGame` stays under
400 cycles in the 28-line overscan window. The frame stays at 262 lines.
`[6502 Card p. 1]`

## Build and run

From `examples/ch32/`:

```sh
make
stella SimpleInvaders.bin
```

Power on: an empty field and a full HUD. Press fire - the game begins.
Spend all three lives, and the field empties again; release the button, press
fire, and the next game starts with a fresh score.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. Power-on waits for fire; the field is empty until then.
3. Fire starts a game: three lives, score zero, one enemy.
4. Losing the last life enters game over and hides everything.
5. After the hold, release-then-press fire starts a new game.
6. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| `GameState` | Playing versus game over |
| The start gate | `Start` plants the over state |
| `GameOverTimer` | A one-second hold after death |
| `ReleaseLock` | The button must be released |
| `Initialize` | One routine builds a whole game |
| `VerticalBlank` | The blank's real job, every frame |
| `START_LIVES` | The named rule |

## Exercises

1. Change `START_LIVES` to 9. What changes?
2. Change the game-over hold from 60 to 6 frames. Describe the difference.
3. Remove the `ReleaseLock` check in `GameOverInput`. What happens when the
   button is held through the last death?
4. Move the `jsr PrepareHud` out of `VerticalBlank` and back into
   `Initialize`. What stops updating?
5. Predict what the sound chapter will do with `SoundTimer`, `SoundTimer1`,
   and `EnemyExpl1`.

## Next

[Chapter 33 - The Shot Sound](chapter-33-the-shot-sound.md)

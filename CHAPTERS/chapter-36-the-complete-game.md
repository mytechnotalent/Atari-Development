# Chapter 36 - The Complete Game

> **Before you start:** [Chapter 35 - The Finished Frame](chapter-35-the-finished-frame.md)
>
> **Goal:** assemble everything in the game's own order, so the book's
> example file becomes the shipped game - byte for byte.

## What you'll build

The final example. `examples/ch36/SimpleInvaders.asm` is the shipped
`SimpleInvaders.asm`, unchanged: the game's own constants order, its own
variable layout, its own routine order. Build it, and the ROM is
byte-identical to the cartridge.

The complete source is in
[`examples/ch36/SimpleInvaders.asm`](examples/ch36/SimpleInvaders.asm), and
the game's own home is
[`final-game/`](final-game/).

## New idea: order is the last step

Chapter 35's audit proved the book's example contained every instruction of
the game in equal numbers. What remained was order - and order matters to a
reader, because the game's file tells its own story:

1. **Constants** in the game's arrangement: the frame's dimensions, then
   the playfield's, then the fighters', then the enemy's.
2. **Variables** in the game's RAM layout: the HUD's tables first, then the
   kernel's state, then each object's state, then the game's state and
   sound. The layout is not random: `$80` through `$F4` hold the variables,
   and the stack owns `$F5` through `$FF` - the game's deepest call chain,
   five `JSR`s from `UpdateGame` down through `GameOverInput`, `Initialize`,
   and `SpawnEnemy`, needs ten bytes of stack, which never reaches the
   variables. `[Stella §3.0]`
3. **Routines** in the game's call order: `Start` first, with its setup
   callees `Initialize` and `BuildPlayfield` directly beneath it, then
   `NextFrame` and the frame phases `VerticalBlank`, `VisibleFrame`, and
   `UpdateGame`. Each phase is followed by its callees in call order, a
   routine's own helpers come next, and shared helpers appear at their
   first call.
4. **DATA** with the playfield table page-aligned:

```asm
    align $100
PlayfieldData
```

The level table's header byte sets the background color; its four band
records follow it on a page boundary, so `BuildPlayfield`'s pointer never
crosses a page while reading - a one-instruction insurance that costs nothing
but a few empty bytes. The header is `$00` - black - and the four records
draw the shipped playfield: 73 blank rows, a thin orange band, a full green
band, and a four-row black band. An earlier `align $100` puts `VisibleFrame`
on a page boundary too, so the HUD loop's branch timing stays fixed; the two
alignments share the 209 bytes of padding. `[6502 Card p. 1]`

### The call tree

The routine order is not a mood; it is the frame's call tree written once,
top to bottom. Every phase sits above its helpers in the order it calls
them, and a routine's own helpers sit directly beneath it:

```text
Start
    Initialize
        BuildPlayfield
NextFrame
    VerticalBlank
        SelectSprites
        PrepareHud
        SetObjectXPos
    VisibleFrame
        DrawHudLine
    UpdateGame
        UpdateRandom
        ReadInput
        GameOverInput
        SpawnWave
        SpawnEnemy
        UpdatePlayer
        UpdateFire
            PlayPlayerShotSound
        UpdateShot
            CheckEnemyHit
                PlayEnemyExplSound
        UpdateBomb
            HitPlayer
                PlayPlayerExplSound
        UpdateEnemies
            PlayEnemyShotSound
        UpdateSound
```

Shared helpers stay at their first call, so `UpdateRandom` is written once
near the top of `UpdateGame` and reused by `SpawnEnemy`; `Initialize` and
`BuildPlayfield` sit directly beneath `Start` as setup. That shape scales:
adding a new helper means placing it under its caller in call order, adding
setup code means keeping it with `Initialize` and `BuildPlayfield` under
`Start`, and the frame loop keeps its fixed shape below them. A reader can
follow any `JSR` downward without searching the file.

The shipped build leaves `PF_COLLISION` at `0`. The optional playfield
collision block in `UpdatePlayer` assembles to nothing, so the ROM bytes,
budget, and call tree above are unchanged. Set it to `1` to exercise the
collision path from Chapter 24. `[Stella §10.0]`

## The audits

### The code audit

The ROM is byte-identical to the shipped `SimpleInvaders.bin` - the final
statement of the instruction audit from Chapter 35. Every instruction is
accounted for by a chapter of this book. `[6502 Card p. 1]`

### The data audit

Every table is read, and every read is a table:

| Table | Reader |
|-------|--------|
| `Digits`, `Times6`, `Rev4`, `LivesBars` | `PrepareHud` |
| `HudColorRows`, `HudPF0`, `HudLPF1`, `HudRPF1` | the HUD loop |
| `BandLen`, `BandPF0/1/2`, `BandCPF` | the band machine |
| `LevelPtrLo/Hi`, `PlayfieldData` | `BuildPlayfield` |
| `BackgroundColor` | `VerticalBlank`, `VisibleFrame` |
| `EnemyDXTable` | `SpawnEnemy` |
| The 84 enemy records | `SelectSprites` |
| The ship, blasts, and blank | `SelectSprites` |

One dead load remains - `iny` and `lda LivesBars,Y` in `PrepareHud` - and
the book has documented it since Chapter 35. It is the game's, so it stays.

### The ROM budget

The code and data end at `$FB16`; the vectors at `$FFFC` follow. The game
uses 2,842 of its 4,096 bytes, leaving 1,254 - nearly a third of the
cartridge - free for a sequel's ideas. `[Stella §3.0]`

## The whole game, in its own words

The file's structure, top to bottom:

| Section | What lives there |
|---------|------------------|
| Header | File, description, brief, author, dates |
| Includes | `vcs.h`, `macro.h` |
| Constants | `PLAYFIELD_ROWS` through `ENEMY_MAX_X` |
| Variables | HUD tables, kernel state, objects, game state |
| `Start` | Reset, setup call, the start gate |
| `Initialize` | One routine builds a whole game |
| `BuildPlayfield` | Band records to arrays |
| `NextFrame` | The four-region frame |
| `VerticalBlank` | The blank's real job |
| `SelectSprites` | Sprites and colors by state |
| `PrepareHud` | Digits and lives into the HUD tables |
| `SetObjectXPos` | The divide-by-15 positioner |
| `VisibleFrame` | The HUD and the band kernel |
| `DrawHudLine` | One HUD scanline |
| `UpdateGame` | The overscan tick |
| `UpdateRandom` | The LFSR |
| `ReadInput` | Controllers into one byte |
| `GameOverInput` | The fire-to-restart gate |
| `SpawnWave` | The wave |
| `SpawnEnemy` | The spawn |
| `UpdatePlayer` | Move |
| `UpdateFire` | Shoot |
| `PlayPlayerShotSound` | The shot's voice |
| `UpdateShot` | The shot |
| `CheckEnemyHit` | The shot's kill |
| `PlayEnemyExplSound` | Enemy explosion sound |
| `UpdateBomb` | The bomb |
| `HitPlayer` | The bomb's kill |
| `PlayPlayerExplSound` | Player explosion sound |
| `UpdateEnemies` | The weave, the drops, the ground |
| `PlayEnemyShotSound` | Enemy shot sound |
| `UpdateSound` | The game's voice |
| DATA | Digits, bars, sprites, bands, the page-aligned playfield |
| Epilogue | The reset vectors |

Every section of this table is a chapter of this book.

## The verification

Three checks close the book's build:

1. `make` assembles the 4,096-byte ROM.
2. The ROM compares byte-identical to the shipped `SimpleInvaders.bin`.
3. The emulator harness measures every frame at **262 scanlines**, through
   starts, kills, explosions, game overs, and restarts.

```sh
cd examples/ch36
make
cmp SimpleInvaders.bin ../../../SimpleInvaders.bin
```

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The ROM is byte-identical to the shipped game.
3. The full game loop - gate, play, kill, die, game over, restart - runs.
4. Every frame measures **262 scanlines**.
5. Every instruction in the file is covered by a chapter of this book.

## What you learned

| Concept | What you did |
|---------|--------------|
| The game's own order | Constants, layout, the call tree |
| The RAM layout | `$80-$F4` variables, `$F5-$FF` stack |
| Page alignment | The playfield table's insurance |
| The ROM budget | 2,842 used, 1,254 free |
| The final audit | Every byte accounted for |

## Exercises

1. Rebuild the ROM with the shipped Makefile and compare again.
2. Add a sixth routine call to the deepest chain and check the stack still
   clears the variables.
3. Move `PlayfieldData` off its page boundary. Does anything break? Why
   not?
4. Write a one-page summary of the game's structure for a reader who
   skipped the middle of this book.
5. Choose your next project: a new enemy shape, a second wave layout, or a
   sound for the respawn.
6. Set `PF_COLLISION` to `1`, rebuild, and walk into a non-zero playfield
   block. What stops the ship, and what clears the latch for the next frame?

## Next

[Appendix 01 - The 6502 Instruction Dictionary](appendix-01-instruction-dictionary.md)

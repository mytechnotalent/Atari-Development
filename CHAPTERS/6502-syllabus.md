# 6502 Syllabus

This is the full chapter map for *Atari Development*. Two numbering systems
are used, matching the repository convention:

- Preambles: `preamble-00`, `preamble-01`, …
- Build chapters: `chapter-01`, `chapter-02`, …

Each chapter has a complete, buildable ROM in `examples/chNN/` where the
chapter adds code; review and checkpoint chapters point at the example that
built the code they cover. Numbers in the part tables below are the plan;
the file numbers are locked in as each chapter is written.

**Status:** the book is complete: preambles 00-32, chapters 01-36, and
appendices 01-20. The part tables below remain the full topic plan; the
build chapters cover the plan's topics by aggregation, and the preambles
cover Part 0's foundations item by item.

The book is written in parts. A part may grow or split during writing; the
chapter numbers below are the planned sequence.

---

## Part 0 - Preambles (Chapters 1-32)

Foundations. No game code yet.

| Ch | Title | Focus |
|---:|-------|-------|
| 1 | What Is an Atari 2600? | 6507, 6532, TIA, memory map, TV signal |
| 2 | The 6507 CPU | Registers, flags, addressing modes |
| 3 | The 6532 RIOT | RAM, stack, timer, I/O ports |
| 4 | The TIA | Playfield, players, missiles, ball, collisions |
| 5 | Binary and Hexadecimal | Bits, bytes, two's complement, hex |
| 6 | The Memory Map | Zero page, stack, TIA, RIOT, ROM |
| 7 | The TV Signal | 228 clocks, 76 cycles, 262 lines |
| 8 | DASM | Labels, directives, `org`, `seg`, `.byte` |
| 9 | The Template | `processor 6502`, `vcs.h`, `macro.h`, `CLEAN_START` |
| 10 | The Frame Loop | VSYNC, VBLANK, visible, overscan |
| 11 | WSYNC | Waiting for the beam, cycle counting |
| 12 | The Kernel | What a kernel is and why the 2600 needs one |
| 13 | Stella | Running, stepping, watching registers |
| 14 | Color | The 128-color NTSC palette |
| 15 | Playfield Basics | PF0, PF1, PF2, CTRLPF |
| 16 | Player Basics | GRP0, GRP1, COLUP0, COLUP1 |
| 17 | Missiles and the Ball | ENAM0/1, ENABL, NUSIZ |
| 18 | Horizontal Positioning | RESPn, HMPn, HMOVE |
| 19 | Collisions | The 15 latches, CXCLR |
| 20 | Sound | AUDC, AUDF, AUDV |
| 21 | Input | SWCHA, SWCHB, INPT4/5 |
| 22 | The Timer | TIM1T, TIM8T, TIM64T, T1024T |
| 23 | The Stack | JSR, RTS, PHA, PLA, page-one aliasing |
| 24 | Branches | All eight branch instructions |
| 25 | Arithmetic | ADC, SBC, carry, overflow |
| 26 | Logic | AND, ORA, EOR, BIT |
| 27 | Shifts and Rotates | ASL, LSR, ROL, ROR |
| 28 | Indexed Addressing | `,X`, `,Y`, `(n),Y` |
| 29 | Tables | Data tables, pointer tables, lookups |
| 30 | Macros | Writing and using DASM macros |
| 31 | The Build | Makefile, ROM size, symbols |
| 32 | Checkpoint: First ROM | The complete minimal frame |

---

## Part 1 - The Frame (Chapters 33-62)

Build the frame skeleton that the rest of the game hangs on.

| Ch | Title | Focus |
|---:|-------|-------|
| 33 | Start | `CLEAN_START`, entry point |
| 34 | NextFrame | The frame loop |
| 35 | VERTICAL_SYNC | The macro, line by line |
| 36 | VBLANK On | Turning the beam off |
| 37 | TIMER_SETUP | The timer arithmetic |
| 38 | TIMER_WAIT | Waiting for `INTIM` |
| 39 | VBLANK Off | Turning the beam on |
| 40 | The Visible Loop | `LDX`, `WSYNC`, `DEX`, `BNE` |
| 41 | Overscan | The bottom blank |
| 42 | 262 Lines | Measuring the frame |
| 43 | The Frame Bar | Changing a color mid-frame |
| 44 | The Playfield Registers | PF0, PF1, PF2 |
| 45 | CTRLPF | Reflect, score, priority, ball size |
| 46 | A First Playfield | Drawing a band |
| 47 | Playfield Color | COLUPF |
| 48 | Background Color | COLUBK |
| 49 | The First Sprite | GRP0 |
| 50 | Sprite Color | COLUP0 |
| 51 | Sprite Position | RESP0, HMP0, HMOVE |
| 52 | The Two-Line Habit | Why kernels update every two lines |
| 53 | VDELP0 | Vertical delay |
| 54 | NUSIZ0 | Copies and size |
| 55 | The HUD Idea | Using the playfield for score |
| 56 | DrawHudLine | One HUD scanline |
| 57 | The HUD Loop | Eight rows |
| 58 | The Band Loop | Playfield bands |
| 59 | The First Band | Loading PF0/1/2 |
| 60 | The Row Counter | `Row`, `RowsToBand` |
| 61 | Checkpoint: The Frame | A stable 262-line picture |
| 62 | Review | What the frame does |

---

## Part 2 - The Player (Chapters 63-105)

| Ch | Title | Focus |
|---:|-------|-------|
| 63 | What a Player Sprite Is | 8 bits x N lines |
| 64 | PlayerShip Data | The first 8x8 sprite |
| 65 | GRP0 | Drawing eight pixels |
| 66 | COLUP0 | Color and luminance |
| 67 | PlayerX | The horizontal position |
| 68 | SetObjectXPos | Divide by 15 |
| 69 | RESP0 | The 5-pixel offset |
| 70 | HMP0 | Fine motion |
| 71 | HMOVE | Applying motion |
| 72 | The Kernel Row | `SBC #PLAYER_ROW` |
| 73 | The Sprite Window | The 8-row test |
| 74 | `(PlayerGfxPtr),Y` | Indirect indexed loads |
| 75 | PlayerGfxPtr | The pointer variable |
| 76 | SelectSprites | Normal, blank, blast |
| 77 | BlankSprite | Hiding the player |
| 78 | PlayerBlast1 | Explosion frame 1 |
| 79 | PlayerBlast2 | Explosion frame 2 |
| 80 | JetExpl | The explosion timer |
| 81 | UpdatePlayer | Left and right |
| 82 | PLAYER_MIN_X | The left bound |
| 83 | PLAYER_MAX_X | The right bound |
| 84 | ReadInput | SWCHA and INPT4 |
| 85 | LEFT_BIT and RIGHT_BIT | Masks |
| 86 | UpdateFire | Spawning a shot |
| 87 | SHOT_START_ROW | Where the shot begins |
| 88 | ShotX and ShotY | The shot state |
| 89 | UpdateShot | Moving the shot |
| 90 | The Shot Window | The 3-pixel step |
| 91 | CheckEnemyHit | The collision test |
| 92 | The X Distance | Absolute difference |
| 93 | The Y Distance | The 8-row test |
| 94 | The Score Increment | BCD |
| 95 | The Carry | 16-bit BCD add |
| 96 | EnemyExpl | The enemy explosion |
| 97 | Score Wrap | 999 → 000 |
| 98 | PlayPlayerShotSound | The shot sound |
| 99 | PlayPlayerExplSound | The player explosion |
| 100 | Respawn | After a hit |
| 101 | HitPlayer | Losing a life |
| 102 | Lives | The life counter |
| 103 | The Player Checkpoint | Move, shoot, explode |
| 104 | Player Exercises | Experiments |
| 105 | Player Review | The player subsystem |

---

## Part 3 - The Enemy (Chapters 106-160)

| Ch | Title | Focus |
|---:|-------|-------|
| 106 | The Enemy Sprite | 8x8 enemy art |
| 107 | EnemyX and EnemyY | The enemy state |
| 108 | EnemyDX | Horizontal direction |
| 109 | EnemyDXTable | Four directions |
| 110 | SpawnEnemy | The spawn routine |
| 111 | Random X | `Random & $70` |
| 112 | Random Y | `Random & 7` |
| 113 | Random Direction | `Random & 3` |
| 114 | UpdateEnemies | The move routine |
| 115 | ENEMY_MOVE_RATE | The speed divider |
| 116 | EnemyMoveTimer | The tick counter |
| 117 | Bouncing | Negating DX |
| 118 | ENEMY_MIN_X / MAX_X | The bounds |
| 119 | Moving Down | `INC EnemyY` |
| 120 | GROUND_ROW | The ground test |
| 121 | EnemyExpl | The ground explosion |
| 122 | EnemyCount | The wave counter |
| 123 | SpawnWave | Three enemies |
| 124 | BombX and BombY | The bomb state |
| 125 | BombTimer | The drop timer |
| 126 | UpdateBomb | Moving the bomb |
| 127 | PLAYER_ROW | The player collision window |
| 128 | Bomb Hit | Calling HitPlayer |
| 129 | Bomb Ground | Removing the bomb |
| 130 | PlayEnemyShotSound | The bomb sound |
| 131 | PlayEnemyExplSound | The enemy explosion |
| 132 | UpdateRandom | The LFSR |
| 133 | LFSR Taps | The feedback polynomial |
| 134 | The Random Seed | `$D4` |
| 135 | Determinism | Why the first enemy was fixed |
| 136 | The Start Gate | Waiting for fire |
| 137 | TypeCounter | A per-spawn counter |
| 138 | 84 Enemy Types | The full set |
| 139 | The NTSC Palette | 16 hues x 8 luminances |
| 140 | Unique Colors | No repeats |
| 141 | No Yellow | The allowed hues |
| 142 | No Luminance 0 | Visibility |
| 143 | The Sprite Format | 8 rows + color |
| 144 | Contiguous Sprites | 9-byte stride |
| 145 | `Type x 9` | Address arithmetic |
| 146 | Modulo 84 | Type selection |
| 147 | The Rejection Loop | Why it was rejected |
| 148 | The Pick Table | Why it was removed |
| 149 | Enemy Color | Reading offset 8 |
| 150 | Enemy Blast Frames | Shared explosion art |
| 151 | Spawn Randomness | Independent selection |
| 152 | Movement Randomness | Independent DX |
| 153 | The Enemy Checkpoint | A random enemy |
| 154 | Enemy Exercises | Experiments |
| 155 | Enemy Review | The enemy subsystem |
| 156 | The Data Audit | No dead data |
| 157 | The Code Audit | No dead code |
| 158 | The Stack Audit | Zero-page aliasing |
| 159 | The ROM Budget | Free bytes |
| 160 | Enemy Checkpoint | 84 types, all reachable |

---

## Part 4 - Score and HUD (Chapters 161-210)

| Ch | Title | Focus |
|---:|-------|-------|
| 161 | Why BCD? | Decimal score without division |
| 162 | Score and ScoreHi | Two bytes, three digits |
| 163 | The Tens Digit | `Score >> 4` |
| 164 | The Ones Digit | `Score & $0F` |
| 165 | The Hundreds Digit | `ScoreHi & $0F` |
| 166 | Times6 | Digit → offset |
| 167 | The Digits Table | 10 digits x 6 bytes |
| 168 | The Digit Color | The color byte |
| 169 | Rev4 | Reversing PF0 bits |
| 170 | Why PF0 Is Reversed | The TIA shift order |
| 171 | HudPF0 | The hundreds row |
| 172 | HudLPF1 | The tens/ones row |
| 173 | HudRPF1 | The lives row |
| 174 | HudColorRows | The per-row color |
| 175 | PrepareHud | Building the HUD |
| 176 | The Clear Loop | Zeroing the arrays |
| 177 | The Digit Loop | Five rows per digit |
| 178 | The Lives Bars | 0-3 lives |
| 179 | DrawHudLine | One scanline |
| 180 | The Delay Loop | Timing the HUD |
| 181 | The HUD Loop | Eight rows |
| 182 | The HUD Pad | Four blank lines |
| 183 | Score 000 | The first checkpoint |
| 184 | Score 123 | Testing each digit |
| 185 | Score 999 | The wrap |
| 186 | The Score Increment | ADC in decimal mode |
| 187 | The Carry | ScoreHi |
| 188 | The Wrap Test | `CMP #$10` |
| 189 | The HUD Checkpoint | 000-999 |
| 190 | HUD Exercises | Experiments |
| 191 | The HUD Review | The score subsystem |
| … | … | … |
| 210 | HUD Checkpoint | Score and lives correct |

---

## Part 5 - The Playfield (Chapters 211-250)

| Ch | Title | Focus |
|---:|-------|-------|
| 211 | The Playfield Register | 20 bits |
| 212 | PF0 | Four bits, reversed |
| 213 | PF1 | Eight bits |
| 214 | PF2 | Eight bits |
| 215 | CTRLPF Reflect | Duplicate vs mirror |
| 216 | CTRLPF Score | Left/right player colors |
| 217 | CTRLPF Priority | Playfield over players |
| 218 | Ball Size | CTRLPF bits 4-5 |
| 219 | Playfield Bands | A data-driven playfield |
| 220 | BandLen | Rows per band |
| 221 | BandPF0/1/2 | The band patterns |
| 222 | BandCPF | The band color |
| 223 | BuildPlayfield | Loading the bands |
| 224 | The Terminator | `0` ends the table |
| 225 | LevelPtrLo/Hi | The level pointer |
| 226 | Level | The current level |
| 227 | The Band Loop | The kernel state machine |
| 228 | RowsToBand | The row counter |
| 229 | NextPF0/1/2 | The next band |
| 230 | NextCPF | The next color |
| 231 | WriteBand | The band flag |
| 232 | The Playfield Checkpoint | A multi-color playfield |
| 233 | Playfield Exercises | Experiments |
| 234 | The Playfield Review | The playfield subsystem |
| … | … | … |
| 250 | Playfield Checkpoint | Bands, colors, level pointer |

---

## Part 6 - Sound (Chapters 251-285)

| Ch | Title | Focus |
|---:|-------|-------|
| 251 | The Audio Circuit | 30 kHz divided by 1-32 |
| 252 | AUDC0 | Noise and tone |
| 253 | AUDF0 | Frequency |
| 254 | AUDV0 | Volume |
| 255 | AUDC1/AUDF1/AUDV1 | The second channel |
| 256 | PlayPlayerShotSound | Channel 0 |
| 257 | PlayEnemyShotSound | Channel 1 |
| 258 | PlayPlayerExplSound | The player explosion |
| 259 | PlayEnemyExplSound | The enemy explosion |
| 260 | SoundTimer | The channel 0 timer |
| 261 | SoundTimer1 | The channel 1 timer |
| 262 | EnemyExpl1 | The falling pitch flag |
| 263 | Sound1Freq | The pitch counter |
| 264 | UpdateSound | The sound tick |
| 265 | Turning Sound Off | `AUDV = 0` |
| 266 | The Sound Checkpoint | All four effects |
| 267 | Sound Exercises | Experiments |
| 268 | The Sound Review | The audio subsystem |
| … | … | … |
| 285 | Sound Checkpoint | Clean audio |

---

## Part 7 - Game States (Chapters 286-320)

| Ch | Title | Focus |
|---:|-------|-------|
| 286 | GameState | Playing vs game over |
| 287 | ReleaseLock | Debouncing fire |
| 288 | GameOverTimer | The delay |
| 289 | GameOverInput | Waiting for fire |
| 290 | Restart | Calling Initialize |
| 291 | The Start Gate | Waiting before the first enemy |
| 292 | The Seed Gate | Randomizing the first enemy |
| 293 | Respawn | After a hit |
| 294 | JetExpl | The player explosion |
| 295 | The Life Counter | Losing a life |
| 296 | Game Over | Lives = 0 |
| 297 | The Game-Over Screen | What the player sees |
| 298 | The Restart Checkpoint | Fire to play again |
| 299 | State Exercises | Experiments |
| 300 | The State Review | The game-state subsystem |
| … | … | … |
| 320 | State Checkpoint | Start, die, restart |

---

## Part 8 - Many Enemies and Optimization (Chapters 321-360)

| Ch | Title | Focus |
|---:|-------|-------|
| 321 | 84 Types | The full set |
| 322 | The 12 Shapes | Sprite reuse |
| 323 | The 7 Luminances | Palette math |
| 324 | Unique Color Assignment | No duplicates |
| 325 | The Color Byte | Hue and luminance |
| 326 | The Data Layout | Contiguous 9-byte sprites |
| 327 | Type x 9 | The address math |
| 328 | Modulo 84 | The selection |
| 329 | The Counter Mix | `TypeCounter + Random` |
| 330 | The Pick Table | Why it was removed |
| 331 | The Rejection Loop | Why it was removed |
| 332 | Dead Code | The X clamp |
| 333 | Dead Code | The redundant branch |
| 334 | Dead Code | The duplicate `BombY` |
| 335 | The Pointer Tables | Removed |
| 336 | The Alignment Cost | Page padding |
| 337 | The ROM Budget | Free bytes |
| 338 | The Build Script | `verify.sh` |
| 339 | The Timing Check | 262 lines |
| 340 | The Stack Check | `minSP` |
| 341 | The Color Check | 84 unique |
| 342 | The Type Check | All reachable |
| 343 | The Movement Check | DX varies |
| 344 | The Randomness Check | LFSR distribution |
| 345 | The Optimization Review | What was cut |
| 346 | The Readability Trade-off | What was kept |
| 347 | The Final Enemy Set | 84 types |
| 348 | Enemy Exercises | Experiments |
| 349 | The Enemy Review | The final subsystem |
| … | … | … |
| 360 | Part 8 Checkpoint | 84 enemies, 262 lines |

---

## Part 9 - Final (Chapters 361-390)

| Ch | Title | Focus |
|---:|-------|-------|
| 361 | The Full Listing | Read the whole file |
| 362 | Start | The entry |
| 363 | Initialize | The setup |
| 364 | BuildPlayfield | The playfield |
| 365 | PrepareHud | The HUD |
| 366 | SelectSprites | The graphics |
| 367 | VerticalBlank | The prep |
| 368 | SetObjectXPos | The positions |
| 369 | VisibleFrame | The kernel |
| 370 | DrawHudLine | The HUD line |
| 371 | UpdateGame | The tick |
| 372 | UpdateRandom | The RNG |
| 373 | ReadInput | The input |
| 374 | GameOverInput | The restart |
| 375 | SpawnWave | The wave |
| 376 | SpawnEnemy | The spawn |
| 377 | UpdatePlayer | The player |
| 378 | UpdateFire | The shot |
| 379 | UpdateShot | The shot move |
| 380 | CheckEnemyHit | The hit |
| 381 | UpdateBomb | The bomb |
| 382 | HitPlayer | The hit |
| 383 | UpdateEnemies | The enemy |
| 384 | UpdateSound | The sound |
| 385 | The Final Build | 4096 bytes |
| 386 | The Final Test | 262 lines |
| 387 | The Release | The ROM |
| 388 | Exercises | Build your own |
| 389 | What Next | The hacking book |
| 390 | Final Checkpoint | The finished game |

---

## Appendices (Chapters 391-410)

| Ch | Title | Focus |
|---:|-------|-------|
| 391 | 6502 Instruction Dictionary | Every instruction used |
| 392 | Addressing Modes | Every mode used |
| 393 | TIA Register Map | Every register |
| 394 | RIOT Register Map | RAM, timer, I/O |
| 395 | The NTSC Palette | 128 colors |
| 396 | Timing Tables | Lines, clocks, cycles |
| 397 | Sprite Format | 8x8 + color |
| 398 | Playfield Format | Bands + terminator |
| 399 | Sound Recipes | The four effects |
| 400 | Debugging | Stella and the harness |
| 401 | Troubleshooting | Common failures |
| 402 | ROM Budget | Where the bytes go |
| 403 | Code Style | The conventions |
| 404 | Glossary | Terms |
| 405 | Sources | The PDFs |
| 406 | Cheat Sheet | Commands |
| 407 | Exercises Index | All exercises |
| 408 | Chapter Index | All chapters |
| 409 | The Follow-On | Atari Hacking |
| 410 | Credits | The manuals and tools |

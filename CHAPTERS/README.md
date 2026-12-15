# Atari Development - The Book

A hands-on course in Atari 2600 assembly language and game development. You
build **SimpleInvaders** from scratch, one instruction at a time, and every
line is explained.

> **This is the development book.** We write source, assemble it with DASM, and
> run it in Stella. Reverse engineering a finished ROM is the follow-on book,
> *Atari Hacking*.

> **The book is complete:** 33 preambles, 36 chapters, 20 appendices. The
> final example assembles byte-identical to the shipped cartridge.

---

## Before you start

You need:

- **DASM** - the 6502 assembler
- **Stella** - the Atari 2600 emulator
- **Make** - the build tool
- A terminal and a text editor

You do **not** need to know 6502 assembly. The preambles teach it from zero.
You should be comfortable opening a terminal and running commands.

---

## How the book is organized

The book has four kinds of chapters:

1. **Preambles** - the hardware, the CPU, and the tools. Read these first.
2. **Build chapters** - each one adds a small, complete piece to the game,
   from the first color to the last sound.
3. **The final chapter** - the whole game assembled in its own order,
   byte-identical to the shipped ROM.
4. **Appendices** - the instruction dictionary, register maps, palette,
   timing tables, and troubleshooting.

Every chapter ends with a **Checkpoint** and **Exercises**. Every build
chapter has a complete, buildable ROM in `examples/`.

---

## Preambles - Foundations

| # | Title | What you learn |
|---|-------|----------------|
| 0 | [Setup](preamble-00-setup.md) | Install DASM, Stella, Make; build your first ROM |
| 1 | [What Is an Atari 2600?](preamble-01-what-is-a-2600.md) | 6507, 6532, TIA, memory map, cartridge, TV signal |
| 2 | [The 6507 CPU](preamble-02-the-6507-cpu.md) | Registers, flags, addressing modes, cycle counts |
| 3 | [The 6532 RIOT](preamble-03-the-6532-riot.md) | RAM, stack, timer, I/O ports |
| 4 | [The TIA](preamble-04-the-tia.md) | Playfield, players, missiles, ball, collisions |
| 5 | [Binary and Hexadecimal](preamble-05-binary-and-hexadecimal.md) | Bits, bytes, two's complement, hex |
| 6 | [The Memory Map](preamble-06-the-memory-map.md) | Zero page, stack, TIA, RIOT, ROM |
| 7 | [The TV Signal](preamble-07-the-tv-signal.md) | 228 clocks, 76 cycles, 262 lines |
| 8 | [DASM](preamble-08-dasm.md) | Labels, directives, org, seg, .byte |
| 9 | [The Template](preamble-09-the-template.md) | processor 6502, vcs.h, macro.h, CLEAN_START |
| 10 | [The Frame Loop](preamble-10-the-frame-loop.md) | VSYNC, VBLANK, visible, overscan |
| 11 | [WSYNC](preamble-11-wsync.md) | Waiting for the beam, cycle counting |
| 12 | [The Kernel](preamble-12-the-kernel.md) | What a kernel is and why the 2600 needs one |
| 13 | [Stella](preamble-13-stella.md) | Running, stepping, watching registers |
| 14 | [Color](preamble-14-color.md) | The 128-color NTSC palette |
| 15 | [Playfield Basics](preamble-15-playfield-basics.md) | PF0, PF1, PF2, CTRLPF |
| 16 | [Player Basics](preamble-16-player-basics.md) | GRP0, GRP1, COLUP0, COLUP1 |
| 17 | [Missiles and the Ball](preamble-17-missiles-and-the-ball.md) | ENAM0/1, ENABL, NUSIZ |
| 18 | [Horizontal Positioning](preamble-18-horizontal-positioning.md) | RESPn, HMPn, HMOVE |
| 19 | [Collisions](preamble-19-collisions.md) | The 15 latches, CXCLR |
| 20 | [Sound](preamble-20-sound.md) | AUDC, AUDF, AUDV |
| 21 | [Input](preamble-21-input.md) | SWCHA, SWCHB, INPT4/5 |
| 22 | [The Timer](preamble-22-the-timer.md) | TIM1T, TIM8T, TIM64T, T1024T |
| 23 | [The Stack](preamble-23-the-stack.md) | JSR, RTS, page-one aliasing |
| 24 | [Branches](preamble-24-branches.md) | All eight branch instructions |
| 25 | [Arithmetic](preamble-25-arithmetic.md) | ADC, SBC, carry, overflow |
| 26 | [Logic](preamble-26-logic.md) | AND, ORA, EOR, BIT |
| 27 | [Shifts and Rotates](preamble-27-shifts-and-rotates.md) | ASL, LSR, ROL, ROR |
| 28 | [Indexed Addressing](preamble-28-indexed-addressing.md) | ,X, ,Y, (n),Y |
| 29 | [Tables](preamble-29-tables.md) | Data tables, pointer tables, lookups |
| 30 | [Macros](preamble-30-macros.md) | Writing and using DASM macros |
| 31 | [The Build](preamble-31-the-build.md) | Makefile, ROM size, symbols |
| 32 | [Checkpoint: First ROM](preamble-32-checkpoint-first-rom.md) | The complete minimal frame |

---

## The build

| # | Title | What you learn |
|---|-------|----------------|
| 1 | [Your First ROM](chapter-01-first-rom.md) | Build a complete 262-line ROM and set `COLUBK` |
| 2 | [The Frame](chapter-02-the-frame.md) | Time a mid-frame color split with `WSYNC` |
| 3 | [The Playfield](chapter-03-playfield.md) | `PF0`, `PF1`, `PF2`, and the 20-bit playfield |
| 4 | [CTRLPF](chapter-04-ctrlf.md) | Reflect, score mode, priority, and ball width |
| 5 | [The First Sprite](chapter-05-first-sprite.md) | Draw player graphics with `GRP0` and `GRP1` |
| 6 | [RESP0](chapter-06-resp0.md) | Coarse-position a sprite with a reset strobe |
| 7 | [HMP0 and HMOVE](chapter-07-hmp0-hmove.md) | Fine-position a sprite with horizontal motion |
| 8 | [SetObjectXPos](chapter-08-setobjectxpos.md) | Convert any X position into coarse and fine motion |
| 9 | [The Two-Line Habit](chapter-09-two-line-habit.md) | Update every two lines with a RAM counter |
| 10 | [VDELP0](chapter-10-vdelp0.md) | Vertical delay for single-line sprite motion |
| 11 | [NUSIZ0](chapter-11-nusiz0.md) | Sprite copies and widths |
| 12 | [The HUD Idea](chapter-12-hud-idea.md) | Reserve HUD rows and draw the lives bars |
| 13 | [DrawHudLine](chapter-13-drawhudline.md) | Precomputed HUD arrays and one HUD scanline |
| 14 | [The Digits Table](chapter-14-digits-table.md) | Score digits and the `Digits` table |
| 15 | [Rev4](chapter-15-rev4.md) | Bit reversal for `PF0` digits |
| 16 | [PrepareHud](chapter-16-preparehud.md) | Trace the full `PrepareHud` pipeline |
| 17 | [The Playfield Bands](chapter-17-playfield-bands.md) | Playfield header byte, band records, and alignment |
| 18 | [The Band Loop](chapter-18-band-loop.md) | The kernel band state machine |
| 19 | [The Player Window](chapter-19-player-window.md) | Draw sprites only inside their row window |
| 20 | [The Enemy Sprite](chapter-20-enemy-sprite.md) | Add the enemy with `GRP1` |
| 21 | [SelectSprites](chapter-21-selectsprites.md) | Choose ship, enemy, and explosion frames |
| 22 | [The Shot](chapter-22-the-shot.md) | Draw and move the missile with `UpdateShot` |
| 23 | [The Fire Button](chapter-23-the-fire-button.md) | Read input and launch shots |
| 24 | [The Joystick](chapter-24-the-joystick.md) | Move the ship with `UpdatePlayer` |
| 25 | [The Enemy Position](chapter-25-the-enemy-position.md) | Position the enemy in vertical blank |
| 26 | [UpdateRandom](chapter-26-updaterandom.md) | Build the 8-bit LFSR random generator |
| 27 | [The 84 Enemy Types](chapter-27-the-84-enemy-types.md) | Enemy records and times-nine arithmetic |
| 28 | [SpawnEnemy](chapter-28-spawnenemy.md) | Compute enemy position and type |
| 29 | [CheckEnemyHit](chapter-29-checkenemyhit.md) | Distance hit tests, BCD score, and next spawn |
| 30 | [UpdateEnemies](chapter-30-updateenemies.md) | Enemy weave, bombs, and ground collision |
| 31 | [The Bomb](chapter-31-the-bomb.md) | Bomb drawing, player death, and respawn |
| 32 | [The Game Over State](chapter-32-game-over.md) | Start gate, game over, `Initialize`, and `VerticalBlank` |
| 33 | [The Shot Sound](chapter-33-the-shot-sound.md) | Shot sound and the `UpdateSound` tick |
| 34 | [The Explosion and Bomb Sounds](chapter-34-explosion-bomb-sounds.md) | Player explosion, enemy explosion, and bomb sound |
| 35 | [The Finished Frame](chapter-35-the-finished-frame.md) | `VisibleFrame` and the 37/29 line budget |
| 36 | [The Complete Game](chapter-36-the-complete-game.md) | Final ordering, audits, and the complete ROM |

Every build chapter carries its own complete, buildable ROM in
[`examples/`](examples/). The chapter-by-chapter plan is in
[`6502-syllabus.md`](6502-syllabus.md).

---

## The appendices

| Appendices | Content |
|-----------:|---------|
| 01-02 | The instruction dictionary and addressing modes |
| 03-04 | The TIA and RIOT register maps |
| 05-06 | The NTSC palette and the timing tables |
| 07-09 | The sprite format, the playfield format, the sound recipes |
| 10-11 | Debugging and troubleshooting |
| 12-13 | The ROM budget and the code style |
| 14-16 | The glossary, the sources, the cheat sheet |
| 17-18 | The exercises index and the chapter index |
| 19-20 | The follow-on book, and the credits |

---

## Conventions

- Code is 6502 assembly for the Atari 2600.
- Commands are shown in `sh` blocks.
- Addresses are hexadecimal unless stated otherwise.
- Every hardware claim cites a source: see [`sources.md`](sources.md).
- Every code example is a complete ROM and is built by `verify.sh`.
- Every kernel chapter is checked for a **262-line** frame.
- ASCII only: no em dashes, en dashes, or curly quotes.
- No heredocs in any file.

---

## Companion material

- [`examples/`](examples/) - one complete, buildable ROM per chapter
- [`final-game/`](final-game/) - the finished `SimpleInvaders` source and ROM
- [`sources.md`](sources.md) - the PDFs and where they are cited
- [`research-notes.md`](research-notes.md) - the verified facts every chapter is written from
- [`PROGRESS.md`](PROGRESS.md) - what is done

---

## Start here

1. [Preamble 0 - Setup](preamble-00-setup.md)
2. [Preamble 1 - What Is an Atari 2600?](preamble-01-what-is-a-2600.md)
3. [Chapter 1 - Your First ROM](chapter-01-first-rom.md)

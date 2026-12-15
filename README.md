![image](Atari-Development.png)

<br>

## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering)

<br>

# Atari Development
A FREE comprehensive step-by-step Atari 2600 assembly language and game development course covering the 6507 CPU, the 6532 RIOT, the TIA, DASM, Stella, and the complete construction of a finished 4K game cartridge.

<br>

# FREE Book [Read Online](CHAPTERS/README.md)

<br>

# Required Skills
Students must have a working understanding of the following items:

- **Command Line Interface (CLI):** navigating directories and running `make`, `dasm`, and `stella`.
  - Training Link [HERE](https://www.freecodecamp.org/news/command-line-commands-cli-tutorial)
- **Binary and Hexadecimal:** bits, bytes, and two's complement are covered in [Preamble 5](CHAPTERS/preamble-05-binary-and-hexadecimal.md), but comfort with numbers helps.

<br>

# Hardware
No hardware is required. A real 2600 and a flash cart are optional.

### Required
- **macOS, Linux, or Windows** with a terminal
- **DASM** - the 6502 assembler
- **Stella** - the Atari 2600 emulator and debugger
- **Make** - the build tool
- **VS Code** (recommended) - editor

<br>

# Development Environment Setup
Everything installs natively. No VM is required.

### macOS
```bash
brew install dasm
brew install --cask stella
```

1. Install [VS Code](https://code.visualstudio.com/).
2. Verify the tools:

```bash
dasm --version
stella --version
make --version
```

Full setup instructions: [Preamble 0 - Setup](CHAPTERS/preamble-00-setup.md).

<br>

# Datasheets & References

This repository includes the core references needed for Atari 2600 development, in `ATARI Manuals & Notes/`:

- **Stella Programmer's Guide** (Steve Wright, 1979; reconstructed 1993)
- **2600 TIA Manual (Confidential)**
- **TIA Hardware Notes** (Andrew Towers, 2003)
- **6502 (65xx) Microprocessor Instant Reference Card**
- **6502 Assembly Language Programming** (Lance A. Leventhal, 1979)
- **Atari 2600/2600A Field Service Manual** (1983, 2024)
- **The Impact of Determinism on Learning Atari 2600 Games** (Hausknecht & Stone)

The book's reference appendices - the instruction dictionary, register maps, palette, and timing tables - live in [CHAPTERS/](CHAPTERS/README.md).

<br>

# Syllabus

## Preambles - Atari 2600 Foundations

### Setup - Build Your Atari 2600 Lab
This preamble installs and verifies DASM, Stella, and Make, then builds the first ROM.

-> Click [HERE](CHAPTERS/preamble-00-setup.md) to read the preamble.

### Preamble 1 - What Is an Atari 2600?
This preamble builds the foundation for the build chapters: understand the three chips inside the console, the 4K memory map, and why the 2600 has no frame buffer.

-> Click [HERE](CHAPTERS/preamble-01-what-is-a-2600.md) to read the preamble.

### Preamble 2 - The 6507 CPU
This preamble builds the foundation for the build chapters: know the registers, flags, addressing modes, and cycle counts of the 6507 well enough to read any line of 6502 assembly in this book.

-> Click [HERE](CHAPTERS/preamble-02-the-6507-cpu.md) to read the preamble.

### Preamble 3 - The 6532 RIOT
This preamble builds the foundation for the build chapters: know the 6532's three gifts - 128 bytes of RAM, the interval timer, and the switch ports - well enough to read every `TIM64T` and `SWCHA` in the game.

-> Click [HERE](CHAPTERS/preamble-03-the-6532-riot.md) to read the preamble.

### Preamble 4 - The TIA
This preamble builds the foundation for the build chapters: know the TIA's objects - playfield, players, missiles, ball - and its senses - color, collision, sound, input - as the one chip that turns registers into a picture.

-> Click [HERE](CHAPTERS/preamble-04-the-tia.md) to read the preamble.

### Preamble 5 - Binary and Hexadecimal
This preamble builds the foundation for the build chapters: read and write bits, bytes, binary, and hexadecimal fluently - the 2600's only two languages for numbers.

-> Click [HERE](CHAPTERS/preamble-05-binary-and-hexadecimal.md) to read the preamble.

### Preamble 6 - The Memory Map
This preamble builds the foundation for the build chapters: know the 2600's 8K address space - what lives at every address the game touches, and why the TIA's registers repeat.

-> Click [HERE](CHAPTERS/preamble-06-the-memory-map.md) to read the preamble.

### Preamble 7 - The TV Signal
This preamble builds the foundation for the build chapters: know the NTSC picture's arithmetic - 228 clocks, 76 cycles, 262 lines - and where VSYNC, VBLANK, the picture, and overscan fall in it.

-> Click [HERE](CHAPTERS/preamble-07-the-tv-signal.md) to read the preamble.

### Preamble 8 - DASM
This preamble builds the foundation for the build chapters: know the assembler the whole book builds with - its directives, labels, and the way a source file becomes a 4K cartridge.

-> Click [HERE](CHAPTERS/preamble-08-dasm.md) to read the preamble.

### Preamble 9 - The Template
This preamble builds the foundation for the build chapters: know the standard 2600 starting file - `processor 6502`, `vcs.h`, `macro.h`, and `CLEAN_START` - that every example ROM in the book begins from.

-> Click [HERE](CHAPTERS/preamble-09-the-template.md) to read the preamble.

### Preamble 10 - The Frame Loop
This preamble builds the foundation for the build chapters: know the game's outermost loop - `NextFrame` - and the four regions it drives, line by line.

-> Click [HERE](CHAPTERS/preamble-10-the-frame-loop.md) to read the preamble.

### Preamble 11 - WSYNC
This preamble builds the foundation for the build chapters: know the one register that gives the CPU a clock - what writing `WSYNC` does, when the CPU wakes, and how the 76-cycle budget follows.

-> Click [HERE](CHAPTERS/preamble-11-wsync.md) to read the preamble.

### Preamble 12 - The Kernel
This preamble builds the foundation for the build chapters: know what a kernel is, why the 2600 demands one, and the two-line habit that makes the game's kernel possible.

-> Click [HERE](CHAPTERS/preamble-12-the-kernel.md) to read the preamble.

### Preamble 13 - Stella
This preamble builds the foundation for the build chapters: know the emulator the whole book runs on - launching a ROM, the debugger, and the way this book proves its timing claims.

-> Click [HERE](CHAPTERS/preamble-13-stella.md) to read the preamble.

### Preamble 14 - Color
This preamble builds the foundation for the build chapters: know the TIA's color byte - 16 hues, 8 luminances, 128 colors - and the four registers that spend it.

-> Click [HERE](CHAPTERS/preamble-14-color.md) to read the preamble.

### Preamble 15 - Playfield Basics
This preamble builds the foundation for the build chapters: know the playfield - its three pattern registers, its 20 bits, and the CTRLPF switches that shape it.

-> Click [HERE](CHAPTERS/preamble-15-playfield-basics.md) to read the preamble.

### Preamble 16 - Player Basics
This preamble builds the foundation for the build chapters: know the player objects - `GRP0` and `GRP1` - how their eight bits become eight pixels, and how color, size, and copies shape them.

-> Click [HERE](CHAPTERS/preamble-16-player-basics.md) to read the preamble.

### Preamble 17 - Missiles and the Ball
This preamble builds the foundation for the build chapters: know the TIA's one-bit objects - the two missiles and the ball - and the width and color rules the game's shot and bomb follow.

-> Click [HERE](CHAPTERS/preamble-17-missiles-and-the-ball.md) to read the preamble.

### Preamble 18 - Horizontal Positioning
This preamble builds the foundation for the build chapters: know how a 2600 object lands at a column - the reset strobes, the fine-motion registers, and the `HMOVE` that applies them.

-> Click [HERE](CHAPTERS/preamble-18-horizontal-positioning.md) to read the preamble.

### Preamble 19 - Collisions
This preamble builds the foundation for the build chapters: know the TIA's fifteen collision latches, how they are read, and why the game tests coordinates instead.

-> Click [HERE](CHAPTERS/preamble-19-collisions.md) to read the preamble.

### Preamble 20 - Sound
This preamble builds the foundation for the build chapters: know the TIA's two audio circuits - the three registers that drive each, and how the game's four sounds are configured.

-> Click [HERE](CHAPTERS/preamble-20-sound.md) to read the preamble.

### Preamble 21 - Input
This preamble builds the foundation for the build chapters: know the console's two input paths - the joysticks through `SWCHA`, the buttons through `INPT4`/`INPT5` - and the one byte the game condenses them into.

-> Click [HERE](CHAPTERS/preamble-21-input.md) to read the preamble.

### Preamble 22 - The Timer
This preamble builds the foundation for the build chapters: know the RIOT's interval timer - the four scales, the read-back, and the two windows the game frames its picture with.

-> Click [HERE](CHAPTERS/preamble-22-the-timer.md) to read the preamble.

### Preamble 23 - The Stack
This preamble builds the foundation for the build chapters: know the 6502's stack - how `JSR` and `RTS` use it, what a push costs, and where it lives on the 2600.

-> Click [HERE](CHAPTERS/preamble-23-the-stack.md) to read the preamble.

### Preamble 24 - Branches
This preamble builds the foundation for the build chapters: know all eight branch instructions, which flags each tests, and what a taken branch costs in the kernel.

-> Click [HERE](CHAPTERS/preamble-24-branches.md) to read the preamble.

### Preamble 25 - Arithmetic
This preamble builds the foundation for the build chapters: know the 6502's arithmetic - `ADC` and `SBC`, the carry and borrow, the counters, and the decimal mode that runs the score.

-> Click [HERE](CHAPTERS/preamble-25-arithmetic.md) to read the preamble.

### Preamble 26 - Logic
This preamble builds the foundation for the build chapters: know the 6502's bit logic - `AND`, `ORA`, `EOR`, and `BIT` - the four tools behind every mask, merge, and toggle in the game.

-> Click [HERE](CHAPTERS/preamble-26-logic.md) to read the preamble.

### Preamble 27 - Shifts and Rotates
This preamble builds the foundation for the build chapters: know the 6502's four bit-movers - `ASL`, `LSR`, `ROL`, `ROR` - and the game's three shift-powered tricks.

-> Click [HERE](CHAPTERS/preamble-27-shifts-and-rotates.md) to read the preamble.

### Preamble 28 - Indexed Addressing
This preamble builds the foundation for the build chapters: know the 6502's indexed forms - `n,X`, `n,Y`, and `(n),Y` - and why the kernel's sprite reads use the indirect one.

-> Click [HERE](CHAPTERS/preamble-28-indexed-addressing.md) to read the preamble.

### Preamble 29 - Tables
This preamble builds the foundation for the build chapters: know the 2600's favorite data structure - the lookup table - and the three table families the game's data is made of.

-> Click [HERE](CHAPTERS/preamble-29-tables.md) to read the preamble.

### Preamble 30 - Macros
This preamble builds the foundation for the build chapters: know what a DASM macro is, which ones the game uses, and how to read a macro call as the instructions it expands into.

-> Click [HERE](CHAPTERS/preamble-30-macros.md) to read the preamble.

### Preamble 31 - The Build
This preamble builds the foundation for the build chapters: know the build the whole book repeats - the Makefile, the symbol dump, the ROM size, and the verification loop.

-> Click [HERE](CHAPTERS/preamble-31-the-build.md) to read the preamble.

### Preamble 32 - Checkpoint: First ROM
This preamble builds the foundation for the build chapters: prove the foundations in one act - build the book's first ROM and confirm it is a complete, 262-line frame.

-> Click [HERE](CHAPTERS/preamble-32-checkpoint-first-rom.md) to read the preamble.

## Part 1 - The Frame

### Chapter 1: Your First ROM
This chapter build a complete, 262-line Atari 2600 ROM that fills the screen with one solid color.

-> Click [HERE](CHAPTERS/chapter-01-first-rom.md) to read the chapter.

### Chapter 2: The Frame
This chapter prove that you control the frame by changing the background color halfway down the screen.

-> Click [HERE](CHAPTERS/chapter-02-the-frame.md) to read the chapter.

### Chapter 3: The Playfield
This chapter draw the first piece of the picture - a green stripe on the blue background - using the 20-bit playfield register.

-> Click [HERE](CHAPTERS/chapter-03-playfield.md) to read the chapter.

### Chapter 4: CTRLPF
This chapter control the playfield's five switches - reflect, score mode, priority, and ball size - and use score mode to color each half of the screen differently.

-> Click [HERE](CHAPTERS/chapter-04-ctrlf.md) to read the chapter.

### Chapter 5: The First Sprite
This chapter draw the first player sprite - a four-pixel block - and understand why it appears where it does.

-> Click [HERE](CHAPTERS/chapter-05-first-sprite.md) to read the chapter.

### Chapter 6: RESP0
This chapter put the sprite exactly where you want it, using the player's position counter and the `RESP0` reset strobe.

-> Click [HERE](CHAPTERS/chapter-06-resp0.md) to read the chapter.

### Chapter 7: HMP0 and HMOVE
This chapter move the sprite three pixels left of its coarse position, using the horizontal motion register and the `HMOVE` strobe.

-> Click [HERE](CHAPTERS/chapter-07-hmp0-hmove.md) to read the chapter.

### Chapter 8: SetObjectXPos
This chapter replace the hand-rolled positioning with the game's real routine - `SetObjectXPos` - which turns any X position into a coarse reset plus a fine motion value.

-> Click [HERE](CHAPTERS/chapter-08-setobjectxpos.md) to read the chapter.

### Chapter 9: The Two-Line Habit
This chapter update the TIA every two scanlines instead of every line, and add the game's first RAM variable to make it possible.

-> Click [HERE](CHAPTERS/chapter-09-two-line-habit.md) to read the chapter.

### Chapter 10: VDELP0
This chapter recover single-line vertical motion with the vertical delay register, using the game's real ship graphic drawn row by row.

-> Click [HERE](CHAPTERS/chapter-10-vdelp0.md) to read the chapter.

### Chapter 11: NUSIZ0
This chapter draw three copies of the ship per scanline, using the number-size register `NUSIZ0`.

-> Click [HERE](CHAPTERS/chapter-11-nusiz0.md) to read the chapter.

## Part 2 - The HUD

### Chapter 12: The HUD Idea
This chapter reserve the top of the screen for a HUD and draw the lives bars on its right side, using the playfield.

-> Click [HERE](CHAPTERS/chapter-12-hud-idea.md) to read the chapter.

### Chapter 13: DrawHudLine
This chapter replace the simplified HUD with the game's real pieces - the precomputed HUD arrays, `PrepareHud`, and `DrawHudLine` verbatim.

-> Click [HERE](CHAPTERS/chapter-13-drawhudline.md) to read the chapter.

### Chapter 14: The Digits Table
This chapter draw the score on the left half of the HUD, using the game's digit table and BCD score bytes.

-> Click [HERE](CHAPTERS/chapter-14-digits-table.md) to read the chapter.

### Chapter 15: Rev4
This chapter draw the hundreds digit with `PF0`, and learn why it needs its own bit-reversal table.

-> Click [HERE](CHAPTERS/chapter-15-rev4.md) to read the chapter.

### Chapter 16: PrepareHud
This chapter assemble the complete `PrepareHud` routine, verbatim from the finished game, and trace the whole HUD pipeline from score bytes to screen.

-> Click [HERE](CHAPTERS/chapter-16-preparehud.md) to read the chapter.

## Part 3 - The Kernel

### Chapter 17: The Playfield Bands
This chapter replace the hardcoded stripe with the game's data-driven playfield: bands of pattern and color, loaded through a level pointer.

-> Click [HERE](CHAPTERS/chapter-17-playfield-bands.md) to read the chapter.

### Chapter 18: The Band Loop
This chapter draw every band in the kernel - each for its row count, with its own pattern and color - using the game's band state machine.

-> Click [HERE](CHAPTERS/chapter-18-band-loop.md) to read the chapter.

### Chapter 19: The Player Window
This chapter draw the ship only inside its own eight-row window, using a pointer to the sprite data and the game's row test.

-> Click [HERE](CHAPTERS/chapter-19-player-window.md) to read the chapter.

### Chapter 20: The Enemy Sprite
This chapter draw the enemy with `GRP1`, using the enemy's own row window and pointer, so both players appear on screen at once.

-> Click [HERE](CHAPTERS/chapter-20-enemy-sprite.md) to read the chapter.

### Chapter 21: SelectSprites
This chapter build the game's real `SelectSprites` routine, which picks the ship, the explosion frames, or a blank for each player every frame.

-> Click [HERE](CHAPTERS/chapter-21-selectsprites.md) to read the chapter.

## Part 4 - The Player

### Chapter 22: The Shot
This chapter draw the player's missile and move it up the screen three rows per frame with the game's `UpdateShot` routine.

-> Click [HERE](CHAPTERS/chapter-22-the-shot.md) to read the chapter.

### Chapter 23: The Fire Button
This chapter read the fire button and launch the shot on demand with the game's `ReadInput` and `UpdateFire` routines.

-> Click [HERE](CHAPTERS/chapter-23-the-fire-button.md) to read the chapter.

### Chapter 24: The Joystick
This chapter move the ship left and right with the joystick using the game's `UpdatePlayer` routine.

-> Click [HERE](CHAPTERS/chapter-24-the-joystick.md) to read the chapter.

### Chapter 25: The Enemy Position
This chapter give the enemy its own horizontal position, placed by the vertical blank through `SetObjectXPos`.

-> Click [HERE](CHAPTERS/chapter-25-the-enemy-position.md) to read the chapter.

## Part 5 - The Enemy

### Chapter 26: UpdateRandom
This chapter build the game's random generator - an 8-bit linear-feedback shift register that steps once per frame.

-> Click [HERE](CHAPTERS/chapter-26-updaterandom.md) to read the chapter.

### Chapter 27: The 84 Enemy Types
This chapter replace the single enemy sprite with the game's table of 84 enemy types and select one by its index.

-> Click [HERE](CHAPTERS/chapter-27-the-84-enemy-types.md) to read the chapter.

### Chapter 28: SpawnEnemy
This chapter spawn the enemy at a computed position with a computed type, using the game's `SpawnEnemy` and `SpawnWave` routines.

-> Click [HERE](CHAPTERS/chapter-28-spawnenemy.md) to read the chapter.

### Chapter 29: CheckEnemyHit
This chapter detect a shot hit with a distance test, score it in BCD, blow up the enemy, and spawn the next one.

-> Click [HERE](CHAPTERS/chapter-29-checkenemyhit.md) to read the chapter.

### Chapter 30: UpdateEnemies
This chapter make the enemy move - weaving across the screen, dropping bombs, and exploding when it reaches the ground.

-> Click [HERE](CHAPTERS/chapter-30-updateenemies.md) to read the chapter.

## Part 6 - The Whole Game

### Chapter 31: The Bomb
This chapter draw and move the enemy's bomb, and let it kill the player - explosion, life lost, respawn.

-> Click [HERE](CHAPTERS/chapter-31-the-bomb.md) to read the chapter.

### Chapter 32: The Game Over State
This chapter close the game's life cycle - the start gate, game over, and fire-to-restart - with the game's `Initialize`, `GameOverInput`, and `VerticalBlank` routines.

-> Click [HERE](CHAPTERS/chapter-32-game-over.md) to read the chapter.

### Chapter 33: The Shot Sound
This chapter give the shot a voice - the game's `PlayPlayerShotSound` and the `UpdateSound` tick that advances every sound.

-> Click [HERE](CHAPTERS/chapter-33-the-shot-sound.md) to read the chapter.

### Chapter 34: The Explosion and Bomb Sounds
This chapter complete the game's voice - the player explosion, the enemy explosion, and the bomb drop - and wire them into the events that cause them.

-> Click [HERE](CHAPTERS/chapter-34-explosion-bomb-sounds.md) to read the chapter.

### Chapter 35: The Finished Frame
This chapter finish the frame - convert the visible picture into the game's `VisibleFrame` subroutine and adopt the game's 37/29 line budget.

-> Click [HERE](CHAPTERS/chapter-35-the-finished-frame.md) to read the chapter.

## Final Chapter

### Final Chapter: The Complete Game
Assemble the whole game in its own order and prove the result byte-identical to the shipped 4K cartridge.

-> Click [HERE](CHAPTERS/chapter-36-the-complete-game.md) to read the chapter.

<br>

# Credits

The final game chapter and the `CHAPTERS/final-game` source are based on:

- **SimpleInvaders** - Kevin Thomas's Atari 2600 game, written in DASM assembly

All credit for the game design and code belongs to its author. The copy in this repository is the complete, verified source the book builds piece by piece.

The book is checked against the original Atari documentation listed in **Datasheets & References** above; the full citation mapping is in [CHAPTERS/sources.md](CHAPTERS/sources.md).

<br>

# License
[MIT](LICENSE)

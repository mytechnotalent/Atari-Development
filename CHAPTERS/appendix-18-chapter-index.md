# Appendix 18 - Chapter Index

> **Part of:** the appendices, after [Appendix 17](appendix-17-exercises-index.md).
>
> **Purpose:** the book's complete table of contents.

## The preambles

- [Preamble 0 - Setup](preamble-00-setup.md) - the tools, installed and tested.
- [Preamble 1 - What Is an Atari 2600?](preamble-01-what-is-a-2600.md) - the three chips and the 4K map.
- [Preamble 2 - The 6507 CPU](preamble-02-the-6507-cpu.md) - registers, flags, addressing, cycles.

## The picture

- [Chapter 1 - Your First ROM](chapter-01-first-rom.md) - a complete 262-line frame.
- [Chapter 2 - The Frame](chapter-02-the-frame.md) - colors split by scanline.
- [Chapter 3 - The Playfield](chapter-03-playfield.md) - the first stripe.
- [Chapter 4 - CTRLPF](chapter-04-ctrlf.md) - reflection, score mode, priority.
- [Chapter 5 - The First Sprite](chapter-05-first-sprite.md) - `GRP0`.
- [Chapter 6 - RESP0](chapter-06-resp0.md) - the reset strobe.
- [Chapter 7 - HMP0 and HMOVE](chapter-07-hmp0-hmove.md) - fine motion.
- [Chapter 8 - SetObjectXPos](chapter-08-setobjectxpos.md) - the game's positioner.
- [Chapter 9 - The Two-Line Habit](chapter-09-two-line-habit.md) - 76 cycles, twice.
- [Chapter 10 - VDELP0](chapter-10-vdelp0.md) - vertical delay, taught and retired.
- [Chapter 11 - NUSIZ0](chapter-11-nusiz0.md) - copies and widths.

## The HUD

- [Chapter 12 - The HUD Idea](chapter-12-hud-idea.md) - the lives bars.
- [Chapter 13 - DrawHudLine](chapter-13-drawhudline.md) - one HUD scanline.
- [Chapter 14 - The Digits Table](chapter-14-digits-table.md) - the score's shapes.
- [Chapter 15 - Rev4](chapter-15-rev4.md) - the hundreds digit's reversal.
- [Chapter 16 - PrepareHud](chapter-16-preparehud.md) - the whole HUD, verbatim.

## The playfield and the kernel

- [Chapter 17 - The Playfield Bands](chapter-17-playfield-bands.md) - the header byte and level records.
- [Chapter 18 - The Band Loop](chapter-18-band-loop.md) - the band state machine.
- [Chapter 19 - The Player Window](chapter-19-player-window.md) - the eight-row test.
- [Chapter 20 - The Enemy Sprite](chapter-20-enemy-sprite.md) - `GRP1` joins.
- [Chapter 21 - SelectSprites](chapter-21-selectsprites.md) - states choose sprites.

## The player

- [Chapter 22 - The Shot](chapter-22-the-shot.md) - the missile and its climb.
- [Chapter 23 - The Fire Button](chapter-23-the-fire-button.md) - `ReadInput` and `UpdateFire`.
- [Chapter 24 - The Joystick](chapter-24-the-joystick.md) - `UpdatePlayer` and the bounds.
- [Chapter 25 - The Enemy Position](chapter-25-the-enemy-position.md) - `EnemyX`.

## The enemy

- [Chapter 26 - UpdateRandom](chapter-26-updaterandom.md) - the LFSR.
- [Chapter 27 - The 84 Enemy Types](chapter-27-the-84-enemy-types.md) - the table and the times-nine.
- [Chapter 28 - SpawnEnemy](chapter-28-spawnenemy.md) - masks, modulo, directions.
- [Chapter 29 - CheckEnemyHit](chapter-29-checkenemyhit.md) - distances and BCD.
- [Chapter 30 - UpdateEnemies](chapter-30-updateenemies.md) - the weave, the drops, the ground.

## The whole game

- [Chapter 31 - The Bomb](chapter-31-the-bomb.md) - `UpdateBomb`, `HitPlayer`, `UpdateGame`.
- [Chapter 32 - The Game Over State](chapter-32-game-over.md) - the gate, the lock, `Initialize`.
- [Chapter 33 - The Shot Sound](chapter-33-the-shot-sound.md) - the first voice.
- [Chapter 34 - The Explosion and Bomb Sounds](chapter-34-explosion-bomb-sounds.md) - the sweep.
- [Chapter 35 - The Finished Frame](chapter-35-the-finished-frame.md) - the subroutine and the 37/29 budget.
- [Chapter 36 - The Complete Game](chapter-36-the-complete-game.md) - byte-identical to the cartridge.

## The appendices

- [Appendix 01 - The 6502 Instruction Dictionary](appendix-01-instruction-dictionary.md)
- [Appendix 02 - Addressing Modes](appendix-02-addressing-modes.md)
- [Appendix 03 - The TIA Register Map](appendix-03-tia-register-map.md)
- [Appendix 04 - The RIOT Register Map](appendix-04-riot-register-map.md)
- [Appendix 05 - The NTSC Palette](appendix-05-ntsc-palette.md)
- [Appendix 06 - Timing Tables](appendix-06-timing-tables.md)
- [Appendix 07 - The Sprite Format](appendix-07-sprite-format.md)
- [Appendix 08 - The Playfield Format](appendix-08-playfield-format.md)
- [Appendix 09 - Sound Recipes](appendix-09-sound-recipes.md)
- [Appendix 10 - Debugging](appendix-10-debugging.md)
- [Appendix 11 - Troubleshooting](appendix-11-troubleshooting.md)
- [Appendix 12 - The ROM Budget](appendix-12-rom-budget.md)
- [Appendix 13 - Code Style](appendix-13-code-style.md)
- [Appendix 14 - Glossary](appendix-14-glossary.md)
- [Appendix 15 - Sources](appendix-15-sources.md)
- [Appendix 16 - Cheat Sheet](appendix-16-cheat-sheet.md)
- [Appendix 17 - Exercises Index](appendix-17-exercises-index.md)

## Next

[Appendix 19 - The Follow-On](appendix-19-the-follow-on.md)

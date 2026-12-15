# Appendix 17 - Exercises Index

> **Part of:** the appendices, after [Appendix 16](appendix-16-cheat-sheet.md).
>
> **Purpose:** every exercise in the book, by chapter - 193 in all.

## The preambles

| Chapter | Exercises | Themes |
|---------|----------:|--------|
| Preamble 00 - Setup | - | the tools, tested |
| Preamble 01 - What Is a 2600 | 5 | the chips, the frame, the TV |
| Preamble 02 - The 6507 CPU | 5 | registers, flags, addressing |

## Part 1 - the picture

| Chapter | Exercises | Themes |
|---------|----------:|--------|
| 01 - Your First ROM | 5 | colors, the visible loop, `WSYNC` |
| 02 - The Frame | 5 | the color split, the 262-line total |
| 03 - The Playfield | 5 | `PF1`, `PF0`, reflection |
| 04 - CTRLPF | 5 | score mode, priority |
| 05 - The First Sprite | 5 | `GRP0`, `COLUP0` |
| 06 - RESP0 | 5 | the reset strobe, the pixel formula |
| 07 - HMP0 and HMOVE | 5 | fine motion, the `WSYNC` rule |
| 08 - SetObjectXPos | 5 | the divide-by-15, the remainders |
| 09 - The Two-Line Habit | 5 | the even-odd split, the 76-cycle budget |
| 10 - VDELP0 | 5 | vertical delay, the `GRP1` pair |
| 11 - NUSIZ0 | 5 | copies, widths |
| 12 - The HUD Idea | 5 | the lives bars, the delay loops |
| 13 - DrawHudLine | 5 | the HUD scanline, timed `PF` writes |
| 14 - The Digits Table | 5 | `Times6`, digit rows |
| 15 - Rev4 | 5 | the bit reversal |
| 16 - PrepareHud | 5 | the offsets, the five rows |
| 17 - The Playfield Bands | 5 | the playfield header, band records, the terminator |
| 18 - The Band Loop | 5 | the state machine, the pad |
| 19 - The Player Window | 5 | `SBC` and the eight-row test |
| 20 - The Enemy Sprite | 5 | `GRP1`, the movable window |
| 21 - SelectSprites | 5 | the states, the blast frames |
| 22 - The Shot | 6 | `ENAM0`, `UpdateShot`, the slack |
| 23 - The Fire Button | 6 | `SWCHA`, `INPT4`, the merge |
| 24 - The Joystick | 5 | the bounds, the asymmetry |
| 25 - The Enemy Position | 5 | `Y = 1`, the selector table |
| 26 - UpdateRandom | 5 | the LFSR, the seed, the taps |
| 27 - The 84 Enemy Types | 5 | the table, the times-nine math |
| 28 - SpawnEnemy | 5 | the masks, the modulo |
| 29 - CheckEnemyHit | 6 | the distances, the BCD score |
| 30 - UpdateEnemies | 5 | the weave, the bounce, the ground |
| 31 - The Bomb | 5 | `ENAM1`, `HitPlayer`, `UpdateGame` |
| 32 - The Game Over State | 5 | the gate, the lock, `Initialize` |
| 33 - The Shot Sound | 5 | `AUDF`, `AUDC`, `AUDV` |
| 34 - The Explosion and Bomb Sounds | 5 | the sweep, the flag |
| 35 - The Finished Frame | 5 | the subroutine, the eleven slips |
| 36 - The Complete Game | 5 | the audits, the byte identity |

## Using the index

Each exercise is a small, safe experiment - change one number, rebuild,
observe. The index is the menu; the chapters hold the recipes. Start with
any theme that stung on first reading. `[6502 Card p. 1]`

## Next

[Appendix 18 - Chapter Index](appendix-18-chapter-index.md)

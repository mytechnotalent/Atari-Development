# Research Notes - Verified Facts

> Every fact in this file was verified against the extracted PDF text in
> `/tmp/fv/atari/`. When writing a chapter, look the fact up here first. If it
> is not here, verify it in the extraction before using it. Nothing is written
> from memory.

---

## 1. The TV frame

- One NTSC frame = **262 scanlines**. Each line = **228 color clocks** (3.58
  MHz). `[Stella §1.0]`
- Frame split: **3 VSYNC + 37 VBLANK + 192 picture + 30 overscan**.
  `[Stella §3.3]`
- Each line: **68 color clocks horizontal blank + 160 color clocks visible**.
  `[Stella §3.1]`
- CPU clock = 3.58 MHz / 3, so **76 machine cycles per line** (228 / 3).
  `[Stella §3.2]`
- VSYNC: write `1` to D1, count at least 2 lines, write `0`. `[Stella §3.3]`
- VBLANK: write `1` to D1, count 37 lines, write `0`. `[Stella §3.3]`
- PAL frame: 312 lines (48 VBLANK + 228 kernel + 36 overscan); SECAM maps
  luminance to fixed colors. `[Stella PAL/SECAM]`

## 2. Synchronization

- `WSYNC` is a one-bit latch. Writing it halts the CPU via the `RDY` line. The
  leading edge of the next horizontal blank clears the latch and releases the
  CPU at the start of the 68-clock blanking interval. `[Stella §3.2]`
  `[TIA p. 3]`
- The TIA horizontal counter counts **0-56 and wraps**: 57 counts at 1/4 CLK =
  228 CLK. `[TIA Notes, "Horizontal Sync Counter"]`
- The kernel: the picture-building loop. Customary to update the TIA every two
  scanlines to double the available CPU time. `[Stella §1.0]`

## 3. TIA registers

Write registers (address, name, bits):

| `$00` `VSYNC` | `0000 00x0` | | `$01` `VBLANK` | `xx00 00x0` | | `$02` `WSYNC` | - |
|---|---|---|---|---|---|---|
| `$04` `NUSIZ0` | `00xx 0xxx` | | `$05` `NUSIZ1` | `00xx 0xxx` | | `$06` `COLUP0` | `xxxx xxx0` |
| `$07` `COLUP1` | `xxxx xxx0` | | `$08` `COLUPF` | `xxxx xxx0` | | `$09` `COLUBK` | `xxxx xxx0` |
| `$0A` `CTRLPF` | `00xx 0xxx` | | `$0B` `REFP0` | `0000 x000` | | `$0C` `REFP1` | `0000 x000` |
| `$0D` `PF0` | `xxxx 0000` | | `$0E` `PF1` | `xxxx xxxx` | | `$0F` `PF2` | `xxxx xxxx` |
| `$10` `RESP0` | - | | `$11` `RESP1` | - | | `$12` `RESM0` | - |
| `$13` `RESM1` | - | | `$14` `RESBL` | - | | `$15` `AUDC0` | `0000 xxxx` |
| `$16` `AUDC1` | `0000 xxxx` | | `$17` `AUDF0` | `000x xxxx` | | `$18` `AUDF1` | `000x xxxx` |
| `$19` `AUDV0` | `0000 xxxx` | | `$1A` `AUDV1` | `0000 xxxx` | | `$1B` `GRP0` | `xxxx xxxx` |
| `$1C` `GRP1` | `xxxx xxxx` | | `$1D` `ENAM0` | `0000 00x0` | | `$1E` `ENAM1` | `0000 00x0` |
| `$1F` `ENABL` | `0000 00x0` | | `$20` `HMP0` | `xxxx 0000` | | `$21` `HMP1` | `xxxx 0000` |
| `$22` `HMM0` | `xxxx 0000` | | `$23` `HMM1` | `xxxx 0000` | | `$24` `HMBL` | `xxxx 0000` |
| `$25` `VDELP0` | `0000 000x` | | `$26` `VDELP1` | `0000 000x` | | `$27` `VDELBL` | `0000 000x` |
| `$28` `RESMP0` | `0000 00x0` | | `$29` `RESMP1` | `0000 00x0` | | `$2A` `HMOVE` | - |
| `$2B` `HMCLR` | - | | `$2C` `CXCLR` | - | | | |

Read registers:

| `$30` `CXM0P` | M0-P1, M0-P0 | | `$31` `CXM1P` | M1-P0, M1-P1 | | `$32` `CXP0FB` | P0-PF, P0-BL |
|---|---|---|---|---|---|---|
| `$33` `CXP1FB` | P1-PF, P1-BL | | `$34` `CXM0FB` | M0-PF, M0-BL | | `$35` `CXM1FB` | M1-PF, M1-BL |
| `$36` `CXBLPF` | BL-PF | | `$37` `CXPPMM` | P0-P1, M0-M1 | | `$38-$3B` `INPT0-3` | paddles |
| `$3C` `INPT4` | trigger 0 | | `$3D` `INPT5` | trigger 1 | | | |

`[vcs.h]` `[TIA pp. 18-27]`

## 4. Color

- Four color bits (16 hues) + three luminance bits (8 levels); bit 0 ignored.
  **128 colors.** `[TIA p. 11]` `[Stella §4.0]`
- `COLUP0` colors P0 and M0. `COLUP1` colors P1 and M1. `COLUPF` colors PF and
  BL. `COLUBK` colors the background. `[Stella §4.0]`
- Color code 0 = no color; code 1 = gold (phase = color burst); codes 2-15
  shift phase around the color wheel. `[TIA p. 11]`

## 5. Playfield

- 20 bits wide, written through PF0 (4 bits), PF1 (8 bits), PF2 (8 bits).
  `[Stella §5.0]` `[TIA p. 3]`
- Scanned over the left half; right half is a duplicate or a reflection,
  selected by CTRLPF D0. `[Stella §5.0]` `[TIA pp. 3-4]`
- CTRLPF D1 = score mode: left half takes COLUP0, right half COLUP1.
  `[Stella §9.0]` `[TIA p. 10]`
- CTRLPF D2 = playfield priority over players. `[Stella §9.0]` `[TIA p. 10]`
- CTRLPF D4/D5 = ball size (1, 2, 4, 8 clocks). `[Stella §6.2]`

## 6. Players, missiles, ball

- Players: 8-bit `GRP0`/`GRP1`, scanned D7→D0. 1 = player color, 0 =
  background. `[Stella §6.3]`
- `NUSIZ` D0-D2: 1, 2, or 3 copies at close/medium spacing, plus size (1x, 2x,
  4x clocks; widths 8, 16, 32). `[TIA pp. 6-7]` `[Stella §6.3]`
- `NUSIZ` D4/D5: missile width 1, 2, 4, 8 clocks. `[Stella §6.1]`
- `REFPn` D3 = reflect. `VDELPn` D0 = vertical delay. `[Stella §6.3]`
- Vertical delay: each player register is double-buffered; writing `GRP1`
  copies new P0 into old P0 (and vice versa). `[TIA pp. 7-8]`
- Missiles: one-bit `ENAM0`/`ENAM1`. Ball: `ENABL`, plus `VDELBL`.
  `[Stella §6.1, §6.2]`
- `RESMPn` D1 = reset missile to center of its player and disable it.
  `[Stella §7.0]`

## 7. Horizontal positioning and motion

- `RESP0/RESP1/RESM0/RESM1/RESBL` are strobes. Reset during HBLANK positions
  at the left edge; timed resets position anywhere at 15-clock intervals.
  `[Stella §7.0]`
- Player counter: 0-39, 40 counts at 1/4 CLK (160 CLK). Start decodes at
  counts 3 (close), 7 (medium), 15 (far), 39 (main). `[TIA Notes]`
- The player appears **~5 pixels right** of the reset point (4 CLK to reset the
  counter + 4 CLK decode + 1 CLK latch). `[TIA Notes, "CPU Clock to Player
  Pixel Table"]`
- `HMP0..HMBL`: 4-bit motion values, +7 to −8 in two's complement.
  `[Stella §8.0]`
- `HMOVE` must immediately follow `WSYNC`. It extends HBLANK by 8 CLK (moving
  everything right 8 pixels) and stuffs 0-15 extra clocks per object (moving
  it left). Do not modify HM registers for at least 24 machine cycles after
  `HMOVE`. `[Stella §8.0]` `[TIA Notes, "Playing with the HMOVE registers"]`
- `HMCLR` clears all motion registers. `[Stella §8.0]`
- `RESBL` also sends START: the ball draws immediately, so it can be
  re-triggered on one line. `[TIA Notes, "Ball Horizontal Position Counter"]`

## 8. Collisions

- 15 two-object collision latches, read two at a time on D6 and D7.
  `[Stella §10.0]` `[TIA p. 8]`
- `CXCLR` clears all latches. `[Stella §10.0]`
- Priority (normal): P0/M0 > P1/M1 > PF/BL > BK. With CTRLPF D2: PF/BL first.
  `[Stella §9.0]` `[TIA p. 10]`

## 9. Sound

- Two identical, independent audio circuits. `[Stella §11.0]` `[TIA p. 12]`
- `AUDF` (5 bits) divides a 30 kHz reference by 1-32. `[TIA p. 12]`
- `AUDC` (4 bits) selects the noise-tone generator taps and division.
  `[TIA p. 12]`
- `AUDV` (4 bits) selects volume, 0 = off. `[TIA p. 13]`
- SECAM: turn sound off with `AUDV = 0`, not `AUDC = 0`. `[Stella SECAM]`

## 10. Input

- Six TIA input ports, read on D7: `INPT0-3` dumped, `INPT4/5` latched.
  `[TIA pp. 9-10]` `[Stella §12.0]`
- `VBLANK` D7 dumps the paddle ports; D6 enables the trigger latches.
  `[Stella §12.0]`
- Joystick at `SWCHA`: D7 right P0, D6 left P0, D5 down P0, D4 up P0, D3 right
  P1, D2 left P1, D1 down P1, D0 up P1. A `0` means the switch is closed.
  `[Stella §5.3]`
- Console switches at `SWCHB`: D7 P1 difficulty, D6 P0 difficulty, D3
  color/BW, D1 game select, D0 game reset (0 = pressed). `[Stella §4.1]`

## 11. PIA / RIOT

- 128 bytes RAM at `$80-$FF`. Stack from `$FF` down; variables from `$80` up.
  `[Stella §3.0]`
- Timer set by writing a count to `TIM1T $294`, `TIM8T $295`, `TIM64T $296`,
  `T1024T $297`. Read with `INTIM $284`. `[Stella §3.1]`
- At zero the counter holds 0 for one interval, then flips to `$FF` and
  decrements once per clock. `[Stella §3.2]`
- `SWCHA $280`, `SWACNT $281`, `SWCHB $282`, `SWBCNT $283`.
  `[Stella §4.0]`

## 12. The 6507 / 6502

- 6507 = 6502 with 13 address lines; cartridge window is 4K. 1.19 MHz.
  `[FSM 1983 §1]` `[6502 Card p. 1]`
- Registers: A, X, Y, S, PC. Flags: `N V B D I Z C`. `[6502 Card p. 1]`
- 56 instructions, 13 addressing modes. `[Leventhal Ch. 3]`
- Reset vector at `$FFFC/$FFFD`, low byte first. `[6502 Card p. 1]`
- Stack: `S` points to the next free byte; push decrements `S`; high byte
  pushed first. `[6502 Card p. 1]`
- Decimal mode: `ADC`/`SBC` use BCD when D = 1; Z flag invalid in decimal
  mode. `[6502 Card p. 1]`

## 13. 6502 cycle counts (instructions used in the game)

`[6502 Card p. 1]` `[Leventhal pp. 3-17, 3-38-3-104]`

| Mnemonic | Addressing | Cycles |
|----------|------------|-------:|
| `LDA` | #n / n / nn / n,X / nn,X / nn,Y | 2 / 3 / 4 / 4 / 4+ / 4+ |
| `LDA` | (n,X) / (n),Y | 6 / 5+ |
| `STA` | n / nn / n,X / nn,X / nn,Y | 3 / 4 / 4 / 5 / 5 |
| `STA` | (n,X) / (n),Y | 6 / 6 |
| `LDX` | #n / n / nn / n,Y / nn,Y | 2 / 3 / 4 / 4 / 4+ |
| `LDY` | #n / n / nn / n,X / nn,X | 2 / 3 / 4 / 4 / 4+ |
| `STX` | n / n,Y / nn | 3 / 4 / 4 |
| `STY` | n / n,X / nn | 3 / 4 / 4 |
| `ADC`,`AND`,`EOR`,`ORA`,`CMP` | as `LDA` | as `LDA` |
| `CMP` | #n / n / nn | 2 / 3 / 4 |
| `CPX`/`CPY` | #n / n / nn | 2 / 3 / 4 |
| `ASL`/`LSR`/`ROL`/`ROR` | A / n / n,X / nn / nn,X | 2 / 5 / 6 / 6 / 7 |
| `INC`/`DEC` | n / n,X / nn / nn,X | 5 / 6 / 6 / 7 |
| `INX`/`INY`/`DEX`/`DEY` | implied | 2 |
| Branches | relative | 2, +1 taken, +2 across page |
| `JMP` | nn / (nn) | 3 / 5 |
| `JSR` / `RTS` | | 6 / 6 |
| `PHA`/`PHP`/`PLA`/`PLP` | | 3 / 3 / 4 / 4 |
| `TXA`/`TAX`/`TAY`/`TYA`/`TSX`/`TXS` | | 2 |
| `CLC`/`CLD`/`SEC`/`SED` | | 2 |
| `BIT` | n / nn | 3 / 4 |
| `NOP` | | 2 |

## 14. Randomness

- LFSR pseudo-random generation was standard; the seed is hard-coded in ROM.
- Sampling the LFSR once per frame, including title and end screens, makes a
  human player's start delay randomize the state. `[Determinism]`

## 15. Hardware

- Three chips: 6507 MPU, 6532 RAM-I/O, TIA. `[FSM 1983 §1]`
- 2600: two boards joined by a 12-conductor ribbon cable. 2600A: single board.
  Revs 14/15 add diodes/pull-ups on LM1 and Sync; revs 16+ add a timer chip for
  reset. `[FSM 1983 §1]`
- Power: battery eliminator, +5 V regulator, filter capacitors; RF modulator
  converts composite to channel 2/3. `[FSM 1983 §1]`

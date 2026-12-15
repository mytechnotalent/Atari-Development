# Appendix 03 - The TIA Register Map

> **Part of:** the appendices, after [Appendix 02](appendix-02-addressing-modes.md).
>
> **Purpose:** every TIA register, with the bits the game touches and the
> chapter that touches them.

## Write registers

| Address | Name | Bits | The game's use |
|--------:|------|------|----------------|
| `$00` | `VSYNC` | `0000 00x0` | D1 for the 3-line sync |
| `$01` | `VBLANK` | `xx00 00x0` | D1 for the blank; D6 keeps the buttons latched |
| `$02` | `WSYNC` | - | the kernel's clock |
| `$04` | `NUSIZ0` | `00xx 0xxx` | `$10`: missile width 2 |
| `$05` | `NUSIZ1` | `00xx 0xxx` | `$10`: missile width 2 |
| `$06` | `COLUP0` | `xxxx xxx0` | the player's sprite color |
| `$07` | `COLUP1` | `xxxx xxx0` | the enemy's sprite color |
| `$08` | `COLUPF` | `xxxx xxx0` | HUD and band colors |
| `$09` | `COLUBK` | `xxxx xxx0` | the background byte |
| `$0A` | `CTRLPF` | `00xx 0xxx` | D0 reflection, off for the play area |
| `$0B` | `REFP0` | `0000 x000` | never written |
| `$0C` | `REFP1` | `0000 x000` | never written |
| `$0D` | `PF0` | `xxxx 0000` | the playfield's left nibble |
| `$0E` | `PF1` | `xxxx xxxx` | the playfield's middle byte |
| `$0F` | `PF2` | `xxxx xxxx` | the playfield's right byte |
| `$10` | `RESP0` | - | the ship's reset strobe |
| `$11` | `RESP1` | - | the enemy's reset strobe |
| `$12` | `RESM0` | - | the shot's reset strobe |
| `$13` | `RESM1` | - | the bomb's reset strobe |
| `$14` | `RESBL` | - | never written |
| `$15` | `AUDC0` | `0000 xxxx` | the shot and explosion timbres |
| `$16` | `AUDC1` | `0000 xxxx` | the bomb and enemy-explosion timbres |
| `$17` | `AUDF0` | `000x xxxx` | channel 0 pitch |
| `$18` | `AUDF1` | `000x xxxx` | channel 1 pitch |
| `$19` | `AUDV0` | `0000 xxxx` | channel 0 volume |
| `$1A` | `AUDV1` | `0000 xxxx` | channel 1 volume |
| `$1B` | `GRP0` | `xxxx xxxx` | the ship, every second line |
| `$1C` | `GRP1` | `xxxx xxxx` | the enemy, and the P0 copy trigger |
| `$1D` | `ENAM0` | `0000 00x0` | the shot's enable |
| `$1E` | `ENAM1` | `0000 00x0` | the bomb's enable |
| `$1F` | `ENABL` | `0000 00x0` | never written |
| `$20` | `HMP0` | `xxxx 0000` | the ship's fine motion |
| `$21` | `HMP1` | `xxxx 0000` | the enemy's fine motion |
| `$22` | `HMM0` | `xxxx 0000` | the shot's fine motion |
| `$23` | `HMM1` | `xxxx 0000` | the bomb's fine motion |
| `$24` | `HMBL` | `xxxx 0000` | never written |
| `$25` | `VDELP0` | `0000 000x` | never written by the game |
| `$26` | `VDELP1` | `0000 000x` | never written |
| `$27` | `VDELBL` | `0000 000x` | never written |
| `$28` | `RESMP0` | `0000 00x0` | never written |
| `$29` | `RESMP1` | `0000 00x0` | never written |
| `$2A` | `HMOVE` | - | one strobe per frame |
| `$2B` | `HMCLR` | - | never written |
| `$2C` | `CXCLR` | - | only when `PF_COLLISION` is 1 (Chapter 24); off in shipped build |

`[vcs.h]` `[TIA pp. 18-27]`

## Read registers

| Address | Name | Bits read | The game's use |
|--------:|------|-----------|----------------|
| `$30` | `CXM0P` | D7 M0-P1, D6 M0-P0 | never read |
| `$31` | `CXM1P` | D7 M1-P0, D6 M1-P1 | never read |
| `$32` | `CXP0FB` | D7 P0-PF, D6 P0-BL | only when `PF_COLLISION` is 1 (Chapter 24); off in shipped build |
| `$33` | `CXP1FB` | D7 P1-PF, D6 P1-BL | never read |
| `$34` | `CXM0FB` | D7 M0-PF, D6 M0-BL | never read |
| `$35` | `CXM1FB` | D7 M1-PF, D6 M1-BL | never read |
| `$36` | `CXBLPF` | D7 BL-PF | never read |
| `$37` | `CXPPMM` | D7 P0-P1, D6 M0-M1 | never read |
| `$38-$3B` | `INPT0-3` | D7 | never read |
| `$3C` | `INPT4` | D7 | the left fire button |
| `$3D` | `INPT5` | D7 | the right fire button |

`[vcs.h]` `[TIA pp. 18-27]`

## What the map says about the game

The game writes thirty-one of the TIA's registers and reads two. In the
shipped build the eight collision latches are never read - Chapter 29's
coordinate tests replaced them - and the reflect, vertical-delay, ball, and
missile-reset registers are never written, because the game never reflects,
never delays, and never uses the ball. The optional `PF_COLLISION` build
(Chapter 24, off by default) adds one read of `CXP0FB` and writes of
`CXCLR`; the shipped ROM leaves both alone. A register map with reasons is a
design document. `[Stella §10.0]`

## Next

[Appendix 04 - The RIOT Register Map](appendix-04-riot-register-map.md)

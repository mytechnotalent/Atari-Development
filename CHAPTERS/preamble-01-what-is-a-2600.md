# Preamble 1 - What Is an Atari 2600?

> **Before you start:** read [Setup](preamble-00-setup.md) and confirm that
> `dasm` and `stella` run on your machine.
>
> **Goal:** understand the three chips inside the console, the 4K memory map,
> and why the 2600 has no frame buffer.

## What you'll build

Nothing yet. This chapter builds the mental model you need for every chapter
that follows. By the end you will be able to answer: where does a byte go when
the CPU writes it, who draws the screen, and why does the programmer have only
76 machine cycles per scanline?

## The console in one paragraph

The Atari 2600 - originally the Video Computer System, or VCS - is a
microcomputer with three chips that matter to a programmer:

- a **6507** microprocessor,
- a **6532** RAM-I/O chip,
- a **TIA** (Television Interface Adaptor).

There is no operating system, no frame buffer, and no bitmap screen. The CPU
writes bytes into the TIA, and the TIA turns those bytes into a television
signal, one scanline at a time. The game cartridge is a ROM mapped into the
CPU's address space, and the game program is the only software that runs.
`[FSM 1983 §1]`

## The 6507

The 6507 is a 6502 with fewer pins. It has the same instruction set and the same
registers: `A`, `X`, `Y`, the stack pointer `S`, the program counter `PC`, and
the status flags `NV-BDIZC`. `[6502 Card p. 1]`

The difference is the address bus. A full 6502 has 16 address lines and can
address 64K. The 6507 has **13 address lines**, so it can address **8K**, and
the cartridge connector exposes only **4K**. That is why every classic 2600
game is a 4K ROM (or uses bank switching to page more 4K windows in and out).
`[FSM 1983 §1]`

The CPU runs at **1.19 MHz**. One machine cycle is three color clocks. A
scanline is 228 color clocks, so the CPU gets **76 machine cycles per line**.
`[Stella §3.2]`

## The 6532 RIOT

The 6532 provides three things:

- **128 bytes of RAM**, mapped at `$80` through `$FF`.
- A **programmable interval timer**.
- Two 8-bit **I/O ports** for the joysticks, paddles, and console switches.

The RAM is tiny. The stack normally starts at `$FF` and grows down; variables
normally start at `$80` and grow up. The programmer hopes the two never meet.
`[Stella §3.0, §6.0]`

The timer is set by writing a count to one of four addresses:

| Address | Interval | Name |
|---------|----------|------|
| `$294` | 1 clock | `TIM1T` |
| `$295` | 8 clocks | `TIM8T` |
| `$296` | 64 clocks | `TIM64T` |
| `$297` | 1024 clocks | `T1024T` |

Reading `INTIM` at `$284` returns the current count. When the timer reaches
zero it wraps to `$FF` and keeps counting at the fast rate, which lets you tell
how long ago it expired. `[Stella §3.1]`

Port A (`SWCHA`, `$280`) reads the joysticks. Port B (`SWCHB`, `$282`) reads
the console switches. `[Stella §3.3, §3.4]`

## The TIA

The TIA is the video and audio chip. It generates:

- a **playfield** - 20 bits, written through `PF0`, `PF1`, and `PF2`;
- **two players** - 8-bit sprites, `GRP0` and `GRP1`;
- **two missiles** - one-bit objects, `ENAM0` and `ENAM1`;
- a **ball** - one bit, `ENABL`;
- **colors** - four registers: `COLUP0`, `COLUP1`, `COLUPF`, `COLUBK`;
- **collisions** - 15 latches, read on data bits 6 and 7;
- **sound** - two independent audio circuits.

`[Stella §4.0-§5.0]` `[TIA pp. 3-12]`

The playfield is 20 bits wide. `PF0` holds 4 bits, `PF1` holds 8, and `PF2`
holds 8. The TIA scans those 20 bits across the left half of the line, then
either duplicates or reflects them across the right half, depending on bit 0 of
`CTRLPF`. `[Stella §5.0]` `[TIA pp. 3-4]`

The players are 8 bits wide. Each bit is one pixel at normal size; the `NUSIZ`
register can stretch a player to 2x or 4x width and can draw 1, 2, or 3 copies.
`[Stella §6.3]`

There is **no frame buffer**. The TIA has no memory of the previous frame. It
draws whatever is in its registers *right now*, line by line, as the electron
beam moves down the screen. That single fact explains almost every strange
thing about 2600 programming.

## The TIA register map

The TIA occupies the first 64 bytes of the address space. These are the
registers used in this book. The addresses and bit layouts are from `vcs.h`
and the TIA manual. `[TIA pp. 18-27]` `[Stella §2.0]`

| Address | Name | Bits | Purpose |
|---------|------|------|---------|
| `$00` | `VSYNC` | `0000 00x0` | Vertical sync set/clear |
| `$01` | `VBLANK` | `xx00 00x0` | Vertical blank; also input latches and paddle dump |
| `$02` | `WSYNC` | - | Wait for horizontal blank |
| `$04` | `NUSIZ0` | `00xx 0xxx` | Player/missile 0 copies and size |
| `$05` | `NUSIZ1` | `00xx 0xxx` | Player/missile 1 copies and size |
| `$06` | `COLUP0` | `xxxx xxx0` | Player 0 color |
| `$07` | `COLUP1` | `xxxx xxx0` | Player 1 color |
| `$08` | `COLUPF` | `xxxx xxx0` | Playfield color |
| `$09` | `COLUBK` | `xxxx xxx0` | Background color |
| `$0A` | `CTRLPF` | `00xx 0xxx` | Playfield reflect, score, priority, ball size |
| `$0B` | `REFP0` | `0000 x000` | Reflect player 0 |
| `$0C` | `REFP1` | `0000 x000` | Reflect player 1 |
| `$0D` | `PF0` | `xxxx 0000` | Playfield bits 0-3 |
| `$0E` | `PF1` | `xxxx xxxx` | Playfield bits 4-11 |
| `$0F` | `PF2` | `xxxx xxxx` | Playfield bits 12-19 |
| `$10` | `RESP0` | - | Reset player 0 position |
| `$11` | `RESP1` | - | Reset player 1 position |
| `$12` | `RESM0` | - | Reset missile 0 position |
| `$13` | `RESM1` | - | Reset missile 1 position |
| `$14` | `RESBL` | - | Reset ball position |
| `$15` | `AUDC0` | `0000 xxxx` | Audio control 0 |
| `$16` | `AUDC1` | `0000 xxxx` | Audio control 1 |
| `$17` | `AUDF0` | `000x xxxx` | Audio frequency 0 |
| `$18` | `AUDF1` | `000x xxxx` | Audio frequency 1 |
| `$19` | `AUDV0` | `0000 xxxx` | Audio volume 0 |
| `$1A` | `AUDV1` | `0000 xxxx` | Audio volume 1 |
| `$1B` | `GRP0` | `xxxx xxxx` | Player 0 graphics |
| `$1C` | `GRP1` | `xxxx xxxx` | Player 1 graphics |
| `$1D` | `ENAM0` | `0000 00x0` | Missile 0 enable |
| `$1E` | `ENAM1` | `0000 00x0` | Missile 1 enable |
| `$1F` | `ENABL` | `0000 00x0` | Ball enable |
| `$20` | `HMP0` | `xxxx 0000` | Player 0 horizontal motion |
| `$21` | `HMP1` | `xxxx 0000` | Player 1 horizontal motion |
| `$22` | `HMM0` | `xxxx 0000` | Missile 0 horizontal motion |
| `$23` | `HMM1` | `xxxx 0000` | Missile 1 horizontal motion |
| `$24` | `HMBL` | `xxxx 0000` | Ball horizontal motion |
| `$25` | `VDELP0` | `0000 000x` | Player 0 vertical delay |
| `$26` | `VDELP1` | `0000 000x` | Player 1 vertical delay |
| `$27` | `VDELBL` | `0000 000x` | Ball vertical delay |
| `$28` | `RESMP0` | `0000 00x0` | Reset missile 0 to player 0 |
| `$29` | `RESMP1` | `0000 00x0` | Reset missile 1 to player 1 |
| `$2A` | `HMOVE` | - | Apply horizontal motion |
| `$2B` | `HMCLR` | - | Clear horizontal motion |
| `$2C` | `CXCLR` | - | Clear collision latches |

The read registers are in the same 64-byte window:

| Address | Name | Bits | Purpose |
|---------|------|------|---------|
| `$30` | `CXM0P` | `xx00 0000` | M0-P1, M0-P0 |
| `$31` | `CXM1P` | `xx00 0000` | M1-P0, M1-P1 |
| `$32` | `CXP0FB` | `xx00 0000` | P0-PF, P0-BL |
| `$33` | `CXP1FB` | `xx00 0000` | P1-PF, P1-BL |
| `$34` | `CXM0FB` | `xx00 0000` | M0-PF, M0-BL |
| `$35` | `CXM1FB` | `xx00 0000` | M1-PF, M1-BL |
| `$36` | `CXBLPF` | `x000 0000` | BL-PF |
| `$37` | `CXPPMM` | `xx00 0000` | P0-P1, M0-M1 |
| `$38-$3B` | `INPT0-3` | `x000 0000` | Paddle ports |
| `$3C-$3D` | `INPT4-5` | `x000 0000` | Trigger buttons |

## The RIOT register map

The 6532 RIOT lives at `$280`-`$297`:

| Address | Name | Purpose |
|---------|------|---------|
| `$280` | `SWCHA` | Port A: joysticks |
| `$281` | `SWACNT` | Port A data direction |
| `$282` | `SWCHB` | Port B: console switches |
| `$283` | `SWBCNT` | Port B data direction |
| `$284` | `INTIM` | Timer output |
| `$294` | `TIM1T` | Set 1-clock interval |
| `$295` | `TIM8T` | Set 8-clock interval |
| `$296` | `TIM64T` | Set 64-clock interval |
| `$297` | `T1024T` | Set 1024-clock interval |

## The memory map

The 6507 sees a 4K cartridge and a handful of chip registers:

| Range | What lives there |
|-------|------------------|
| `$0000-$003F` | TIA write registers (and a few read registers) |
| `$0040-$007F` | TIA mirror |
| `$0080-$00FF` | 128 bytes of RIOT RAM |
| `$0280-$0297` | RIOT I/O and timer |
| `$F000-$FFFF` | 4K cartridge ROM |

The reset vector is at `$FFFC` and `$FFFD`. The CPU reads it on reset and jumps
to the address stored there. Every ROM in this book places `Start` at `$F000`
and writes `Start` into both vectors. `[6502 Card p. 1]` `[Stella §2.0]`

## The TV signal

A television draws a frame by sweeping an electron beam left to right and top
to bottom. The 2600 must produce the timing signals that keep the beam in step.

One NTSC frame is **262 scanlines**. Each scanline is **228 color clocks**:

- **68 color clocks** of horizontal blank - the beam is off and moving back;
- **160 color clocks** of visible picture - the beam is on and drawing.
`[Stella §1.0]` `[TIA Notes, "Horizontal Sync Counter"]`

The frame is divided into four vertical phases:

| Phase | Lines | What it does |
|-------|------:|--------------|
| VSYNC | 3 | tells the TV a new frame is starting |
| VBLANK | 37 | beam off while it moves to the top |
| Visible | 192 | the picture |
| Overscan | 30 | beam off at the bottom |
| **Total** | **262** | |

`[Stella §3.3]`

The programmer controls the vertical timing by writing to `VSYNC` and
`VBLANK`. The TIA handles the horizontal timing automatically. `[Stella §3.1,
§3.3]`

## What this means for you

Because there is no frame buffer, the CPU must write the TIA registers for the
current line *before* the beam draws it. The CPU has 76 cycles per line, and
the TIA keeps whatever you last wrote. The part of the program that builds the
picture line by line is called the **kernel**. `[Stella §1.0]`

Most games update the TIA every two lines, because 76 cycles is not enough to
compute a full line of graphics. That is why 2600 sprites often move in
two-line steps, and why the vertical-delay registers exist. `[TIA pp. 7-8]`

In the next preamble you will learn the 6507's registers, flags, addressing
modes, and cycle counts - the vocabulary every instruction in the book uses.

## Checkpoint

You can explain, without looking:

1. Why the 6507 can only see 4K of cartridge.
2. Where the stack lives and where variables live.
3. Why the 2600 has no frame buffer.
4. How many CPU cycles are in one scanline.
5. What the four vertical phases are and how many lines each takes.

## Exercises

1. A frame is 262 lines. How many CPU cycles is that? (Multiply by 76.)
2. The visible area is 192 lines. How many color clocks wide is it? (Multiply
   by 228.)
3. Why would a game update the TIA every two lines instead of every line?
4. What would happen if the CPU wrote to `COLUBK` halfway through a scanline?
5. Where is the reset vector, and what does the CPU do with it?

## Next

[Preamble 2 - The 6507 CPU](preamble-02-the-6507-cpu.md)

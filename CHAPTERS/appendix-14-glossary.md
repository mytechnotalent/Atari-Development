# Appendix 14 - Glossary

> **Part of:** the appendices, after [Appendix 13](appendix-13-code-style.md).
>
> **Purpose:** every term the book defines, in one alphabetical list.

## A

**Accumulator** - the 6502's main register, `A`. Nearly every arithmetic and
logic operation runs through it.

**Addressing mode** - how an instruction names its operand: immediate, zero
page, absolute, indexed, indirect, implied. See Appendix 02.

**Audio circuit** - one of the TIA's two identical sound generators, each
driven by `AUDF`, `AUDC`, and `AUDV`.

## B

**Band** - a run of identical playfield rows: a row count, three pattern
bytes, and a color. The level table is a list of bands.

**Borrow** - the inverse of the carry; `SBC` subtracts it, which is why
clean subtracts begin with `SEC`.

**Branch** - a conditional jump within about 127 bytes, decided by a flag.

## C

**Carry** - the `C` flag; the ninth bit of adds, the borrow of subtracts,
the exit path of shifts.

**Cartridge window** - the 4K of address space the 6507 sees for the ROM,
`$F000-$FFFF`.

**Coarse positioning** - placing an object with a reset strobe, at
15-color-clock granularity.

**Color clock** - the TIA's pixel clock, 3.58 MHz; three per CPU cycle, 160
visible per line.

**Copy bits** - `NUSIZ` D0-D2: 1, 2, or 3 copies of a player.

## D

**Decimal mode** - the 6502's BCD arithmetic, entered with `SED`, left with
`CLD`. The score lives in it.

**Docstring** - a routine's `@brief` and `@details` comment block, in the
game's format.

## E

**Enable bit** - bit 1 of `ENAM0`/`ENAM1`/`ENABL`: the missile or ball draws
while it is set.

## F

**Fine motion** - the -8 to +7 pixel offsets in `HMP0`-`HMBL`, applied by
`HMOVE`.

**Flags** - the processor's condition bits: `N V B D I Z C`.

**Frame** - one complete television picture: 262 NTSC scanlines, 19,912
cycles.

## H

**HBLANK** - the 68 color clocks per line when the beam returns to the left
edge.

**Hue** - the color's phase, the high nibble of a color byte; 16 values.

**HMOVE** - the TIA strobe that applies all fine-motion values at once. It
must follow `WSYNC` immediately.

## I

**Immediate** - an addressing mode whose operand is a literal in the
instruction itself.

**Index register** - `X` or `Y`, the 6502's counters and table offsets.

**Indirect indexed** - the `(n),Y` addressing mode: a two-byte pointer plus
`Y`. The kernel's sprite reads use it.

**INTIM** - the RIOT timer's read-back register.

## K

**Kernel** - the picture-building loop that runs during the visible lines,
writing the TIA in time with the beam.

## L

**LFSR** - linear-feedback shift register. The game's random generator:
shifts, XORs, and a `ROL`.

**Luminance** - the color's brightness, bits D1-D3 of a color byte; 8
levels.

## M

**Missile** - the TIA's one-bit object, enabled by `ENAM0`/`ENAM1`, colored
by its player's register.

## N

**NUSIZ** - the number-size registers: player copies and missile widths.

## O

**Overscan** - the frame's last region, 29 lines; the game's logic tick
runs there.

## P

**Playfield** - the 20-bit background pattern written through `PF0`,
`PF1`, `PF2`.

**Player** - the TIA's eight-bit sprite object, `GRP0`/`GRP1`.

**Pointer** - a two-byte variable holding an address. The sprite pointers
are the kernel's only indirection.

## R

**RESP** - the reset strobes that start an object's horizontal counter.

**Reset vector** - the two bytes at `$FFFC` where the 6507 begins after
reset.

**RIOT** - the 6532: 128 bytes of RAM, the interval timer, the switch
ports.

**ROM** - the game cartridge's 4,096 bytes.

## S

**Scanline** - one line of the picture: 228 color clocks, 76 cycles.

**Slip** - a kernel row that spills into an extra scanline; the frame
budgets eleven of them.

**Sprite record** - nine bytes: eight art rows and a color.

**Stack** - the 6502's page-one call stack; `JSR` pushes, `RTS` pops.

**Strobe** - a register whose write triggers an action; its value is
ignored.

**SWCHA** - the RIOT register that reads both joysticks.

## T

**TIA** - the Television Interface Adapter: the chip that draws the picture
and makes the sound.

**Timer window** - a `TIM64T` countdown that budgets a frame region.

**Two-line habit** - updating the TIA every two scanlines, doubling the
kernel's CPU time.

**Two's complement** - negative numbers by bit-flip plus one; the motion
values and the game's negations use it.

## V

**VBLANK** - the vertical blank: the 37 lines after sync when the beam
returns to the top; also the register that blanks the picture.

**VSYNC** - the three-line vertical sync pulse; also its register.

**Vertical delay** - `VDELPn`: one-line sprite delay. The game never uses
it; the book taught it and retired it.

## W

**Window** - the eight rows where a sprite is visible: `Row - home`,
compared against 8.

**WSYNC** - the TIA register whose write halts the CPU until the next
scanline. The kernel's clock.

## Z

**Zero page** - the first 256 addresses: the TIA's registers and the
variables - the fastest addressing.

## Next

[Appendix 15 - Sources](appendix-15-sources.md)

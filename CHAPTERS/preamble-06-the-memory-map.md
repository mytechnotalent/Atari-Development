# Preamble 6 - The Memory Map

> **Before you start:** [Preamble 5 - Binary and Hexadecimal](preamble-05-binary-and-hexadecimal.md)
>
> **Goal:** know the 2600's 8K address space - what lives at every address
> the game touches, and why the TIA's registers repeat.

## What you'll learn

The 6507 has thirteen address lines: 8K of address space. Into that space
the console packs the TIA, the RIOT, and the cartridge - with mirrors and
gaps that matter when the code is read. This preamble draws the map.
`[FSM 1983 §1]` `[Stella §3.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The map in one table

| Addresses | Hardware |
|-----------|----------|
| `$0000-$007F` | the TIA |
| `$0080-$00FF` | the RIOT's 128 bytes of RAM |
| `$0100-$01FF` | the stack - a mirror of that RAM |
| `$0200-$02FF` | the RIOT's registers |
| `$0300-$0FFF` | unused |
| `$1000-$1FFF` | the 4K cartridge window |

`[Stella §3.0]`

The game touches almost all of it: TIA registers every scanline, RAM every
routine, `SWCHA`/`SWCHB`/the timer in the RIOT, and the cartridge for every
instruction.

## The TIA at zero

The TIA's registers occupy the first 64 addresses, `$00`-`$3F`. That
placement is no accident: the TIA lives in the zero page, so every register
write is a fast zero-page instruction - two bytes, three cycles - instead
of a slow absolute one. The kernel's timing budget is built on that fact.
`[Stella §3.0]` `[6502 Card p. 1]`

The write registers cluster at `$00`-`$2C`; the read registers - collision
latches and input ports - sit at `$30`-`$3D`. The full table is
[Appendix 03](appendix-03-tia-register-map.md).

## RAM and its mirror

The RIOT holds the only RAM: 128 bytes. The hardware exposes it twice:

```text
$0080-$00FF   the RAM itself
$0100-$01FF   the same bytes again - the "page one mirror"
```

`[Stella §3.0]`

The mirror is how the 6502's stack exists at all. The stack pointer lives in
page one, so pushes and pulls land at `$0100`-`$01FF` - which are the same
bytes as `$0080`-`$00FF`. Variables grow up from `$80`; the stack grows down
from `$FF`; they share one 128-byte space, and the programmer's job is to
keep them apart. The game's deepest call chain needs ten stack bytes, and
its variables end at `$F4` - one byte of margin. `[Stella §3.0]`

## The RIOT's registers

The 6532's own registers - the timer and the switch ports - live at
`$280`-`$297`, past the mirrors. `TIM64T` at `$296` starts the countdown,
`INTIM` at `$284` reports it, `SWCHA` at `$280` and `SWCHB` at `$282` read
the controllers and console switches. `[Stella §3.0, §4.0]`

## The cartridge window

The cartridge connector exposes 4K of the 6507's 8K: `$1000`-`$1FFF`.
DASM's `org $F000` places the game there, and the reset vector - the two
bytes at `$FFFC` - tells the CPU to begin at `Start`. `[Stella §3.0]`
`[6502 Card p. 1]`

The game fills 2,842 of the 4,096 bytes and leaves 1,254 free - the budget
Appendix 12 walks through byte by byte.

## Why the map matters

The map explains the code's shape. Zero-page TIA writes are the kernel's
speed. The page-one mirror is the stack's home. The 4K window is the
budget. And the unused regions are exactly that - unused - which is why a
game never wastes an instruction on them. Read the map once, and every
address in every chapter becomes a place you have already been.
`[Stella §3.0]`

## Checkpoint

You can answer, without looking:

1. Where do the TIA's registers live, and why does the placement speed up
   the kernel?
2. What is the page-one mirror, and what does it make possible?
3. Where are the RIOT's timer and switch registers?
4. What lives at `$FFFC`?
5. How much RAM does the machine have, and what shares it?

## Exercises

1. Which addressing mode does `sta WSYNC` use, and how many cycles does it
   take?
2. A stack push at `$0108` - which RAM variable does it overwrite if the
   stack has grown too far?
3. Find the three register addresses in the map that the game reads but
   never writes.
4. Why can a cartridge never be larger than 4K on this console?
5. Work out why `$0100` and `$0080` are the same memory.

## Next

[Preamble 7 - The TV Signal](preamble-07-the-tv-signal.md)

# Appendix 01 - The 6502 Instruction Dictionary

> **Part of:** the appendices, after [Chapter 36](chapter-36-the-complete-game.md).
>
> **Purpose:** every instruction SimpleInvaders uses, with its cycles, its
> flags, and the chapter that introduced it.

## What is here

The 6502 family has 56 instructions and 13 addressing modes; the game uses
39 of them, across 831 instruction lines. This dictionary covers exactly
those 39, in the game's own vocabulary. `[6502 Card p. 1]` `[Leventhal Ch.
3]`

Flag codes: `N` negative, `V` overflow, `Z` zero, `C` carry, `D` decimal
mode. A dash means the flag is untouched.

## Loads

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `LDA` | #n, n, n,X, nn,X, (n),Y | 2-5 | N Z | every chapter from the first ROM |
| `LDX` | #n, n, nn, n,Y | 2-4 | N Z | the HUD index, the kernel |
| `LDY` | #n, n, nn, n,X | 2-4 | N Z | the sprite row index |

`LDA` is the game's workhorse; the indexed and indirect forms feed the
kernel's table reads. `[6502 Card p. 1]`

## Stores

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `STA` | n, nn, n,X, nn,X, nn,Y, (n),Y | 3-6 | - | every routine |
| `STX` | n, n,Y, nn | 3-4 | - | the kernel's register writes |
| `STY` | n, n,X, nn | 3-4 | - | the kernel's register writes |

The kernel's TIA writes lean on `STX` and `STY`: three registers written in
six cycles, with `X` and `Y` prepared in the slack before the `WSYNC`.
`[6502 Card p. 1]`

## Arithmetic

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `ADC` | #n, n, n,X | 2-4 | N V Z C | BCD scoring, pointer math, spawns |
| `SBC` | #n, n | 2-3 | N V Z C | the row windows, the divide-by-15 |

`ADC` adds the carry in; `SBC` subtracts the borrow, and the borrow is the
inverse of the carry - which is why every `SBC` in the book is preceded by a
`SEC`. Both become BCD arithmetic when the `D` flag is set. `[6502 Card
p. 1]` `[Leventhal pp. 3-91-3-93]`

## Logic

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `AND` | #n, n | 2-3 | N Z | masks, the bit-2 blast test |
| `EOR` | #n, n | 2-3 | N Z | negation, the LFSR |
| `ORA` | #n, n | 2-3 | N Z | merging input bits, state tests |

`AND` picks bits out; `ORA` merges bits in; `EOR` both toggles and - with
`$FF` - inverts. The LFSR is three `EOR`s and five shifts. `[6502 Card
p. 1]`

## Comparisons

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `CMP` | #n, n, nn | 2-4 | N Z C | the bounds and windows |
| `CPX` | #n, n | 2-3 | N Z C | the missile rows, loop ends |

A comparison is a subtraction that keeps only the flags: the carry is set
when the accumulator is greater or equal, clear when smaller. The row
windows are `SBC` plus `CMP #8`. `[Leventhal pp. 3-91-3-93]`

## Shifts and rotates

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `ASL` | A, n | 2-5 | N Z C | digit arithmetic, input merging |
| `LSR` | A, n | 2-5 | N Z C | the reset switch, spawn extraction |
| `ROL` | A, n | 2-5 | N Z C | the LFSR, the times-nine math |

`ASL` and `LSR` shift through the carry; `ROL` and `ROR` rotate through it.
The LFSR's last `ROL` slides the feedback bit into bit 0 - the whole
generator is shifts, rotates, and XORs. `[6502 Card p. 1]`

## Counters

| Mnemonic | Modes used | Cycles | Flags | In the book |
|----------|------------|-------:|-------|-------------|
| `INC` | n | 5 | N Z | movement, the bomb's fall |
| `DEC` | n | 5 | N Z | movement, every countdown |
| `INX`/`INY` | implied | 2 | N Z | loop counters |
| `DEX`/`DEY` | implied | 2 | N Z | loop counters, the delay |

One-pixel movement is `INC`/`DEC` of a coordinate; every timer in the game
is a `DEC` guarded by a branch. `[6502 Card p. 1]`

## Branches

| Mnemonic | Cycles | Branches when | In the book |
|----------|-------:|---------------|-------------|
| `BEQ`/`BNE` | 2, +1 taken, +2 across page | Z set / clear | every test |
| `BCC`/`BCS` | same | C clear / set | bounds, windows, modulo |
| `BMI`/`BPL` | same | N set / clear | the button test, loop ends |

Branch timing matters in the kernel: a taken branch costs one extra cycle,
two if it crosses a page - the book's cycle ledgers count every one.
`[6502 Card p. 1]`

## Jumps and calls

| Mnemonic | Modes | Cycles | Flags | In the book |
|----------|-------|-------:|-------|-------------|
| `JMP` | nn | 3 | - | the kernel's loop-back |
| `JSR`/`RTS` | - | 6/6 | - | every routine pair |

`JSR` pushes the return address minus one; `RTS` pulls it and adds one. The
stack lives in page one, `$F4` up in this game's layout. `[6502 Card p. 1]`

## Flag and mode controls

| Mnemonic | Cycles | Effect | In the book |
|----------|-------:|--------|-------------|
| `CLC` | 2 | clear carry | before every clean add |
| `SEC` | 2 | set carry | before every clean subtract |
| `CLD` | 2 | binary mode | after the score add |
| `SED` | 2 | decimal mode | the score add |

The score's four instructions - `SED`, `CLC`, `ADC #1`, then `CLD` after the
high byte - are the entire BCD subsystem. `[6502 Card p. 1]`

## Transfers and miscellany

| Mnemonic | Cycles | Flags | In the book |
|----------|-------:|-------|-------------|
| `TAX`/`TAY` | 2 | N Z | saving an index for later |
| `BIT` | 3-4 | N = D7, V = D6, Z = A&M | the fire-button test |
| `NOP` | 2 | - | the HUD's delay padding |

`BIT` is the book's quiet hero: it tests memory bit 7 through the `N` flag
without touching `A` - which is how `ReadInput` checks the buttons.

## What the game does not use

No `ROR`, no `CPY`, no stack saves (`PHA`/`PLA`), no `TSX`/`TXS`, no
indirect `JMP`, no indexed `ADC`/`SBC`. The game avoids the stack inside
routines - `Temp` is its scratch byte - and its comparisons run through
`CMP` and `CPX` alone. A smaller vocabulary, fully understood, beats a
larger one half-used. `[Leventhal Ch. 3]`

## The full count

| Group | Instructions | Lines in the game |
|-------|-------------|-------------------|
| Loads and stores | 6 | ~460 |
| Arithmetic and logic | 7 | ~110 |
| Comparisons | 2 | ~70 |
| Shifts and rotates | 3 | ~45 |
| Counters | 6 | ~45 |
| Branches | 6 | ~90 |
| Jumps and calls | 3 | ~60 |
| Flags and controls | 4 | ~20 |
| Transfers and misc | 3 | ~10 |

Total: 39 instructions, 831 lines. `[6502 Card p. 1]`

## Next

[Appendix 02 - Addressing Modes](appendix-02-addressing-modes.md)

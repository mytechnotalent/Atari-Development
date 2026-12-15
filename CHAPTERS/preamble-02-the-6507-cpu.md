# Preamble 2 - The 6507 CPU

> **Before you start:** [Preamble 1 - What Is an Atari 2600?](preamble-01-what-is-a-2600.md)
>
> **Goal:** know the registers, flags, addressing modes, and cycle counts of
> the 6507 well enough to read any line of 6502 assembly in this book.

## What you'll learn

The 6507 is the brain of the console. Every instruction in the game goes
through it. This preamble gives you the full vocabulary: the six registers,
the seven status flags, the thirteen addressing modes, the cycle counts, and
the decimal mode that makes the score possible.

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The 6507 in one paragraph

The 6507 is a 6502 in a 28-pin package with a 13-line address bus instead of
16. The instruction set, registers, and flags are identical to the 6502. The
shorter bus means the chip can address only 8K, and the cartridge connector
exposes 4K of that. The CPU runs at 1.19 MHz: one machine cycle per three TIA
color clocks, 76 cycles per scanline. `[FSM 1983 §1]` `[6502 Card p. 1]`
`[Stella §3.2]`

## The registers

| Register | Width | Purpose |
|----------|-------|---------|
| `A` | 8 | The accumulator: every arithmetic and logic result lands here |
| `X` | 8 | Index register: loop counters, table indexes, page-zero addressing |
| `Y` | 8 | Index register: the same, plus `(n),Y` indirect addressing |
| `S` | 8 | The stack pointer, in page one |
| `PC` | 16 | The program counter: the address of the next instruction |
| `P` | 8 | The status register: seven flags |

Only `PC` is 16 bits. Every other register is one byte. `[6502 Card p. 1]`

## The status flags

The status register `P` holds seven one-bit flags, numbered from bit 7 down to
bit 0:

| Bit | Flag | Name | Set when |
|-----|------|------|----------|
| 7 | `N` | Negative | Bit 7 of the result is 1 |
| 6 | `V` | Overflow | Signed arithmetic went out of range |
| 5 | - | - | unused |
| 4 | `B` | Break | A `BRK` instruction executed |
| 3 | `D` | Decimal | Decimal (BCD) mode is on |
| 2 | `I` | Interrupt disable | Interrupts are masked |
| 1 | `Z` | Zero | The result is zero |
| 0 | `C` | Carry | Carry out of bit 7, or borrow on `SBC` |

`[6502 Card p. 1]`

A branch instruction tests one of these flags. `bne` tests `Z`. `bcc` tests
`C`. `bmi` tests `N`. The comparison instructions `cmp`, `cpx`, and `cpy`
subtract the operand from the register, set `N`, `Z`, and `C`, and throw the
result away.

Two special notes from the reference card:

- When `D = 1`, only `ADC` and `SBC` use decimal (BCD) arithmetic, and the `Z`
  flag is invalid. `[6502 Card p. 1]`
- The game uses this for the score: the score increment switches decimal mode
  on, adds, and switches it off.

## The addressing modes

The 6502 has thirteen ways to say where an operand lives. The card lists them
with the cycle cost of a load. `[6502 Card p. 1]` `[Leventhal Ch. 3]`

| Mode | Syntax | Meaning | `LDA` cycles |
|------|--------|---------|-------------:|
| Immediate | `lda #n` | The operand is the constant `n` | 2 |
| Zero page | `lda n` | The byte at `$00n` | 3 |
| Zero page, X | `lda n,X` | The byte at `$00(n+X)` | 4 |
| Zero page, Y | `lda n,Y` | Only for `LDX`/`STX` | 4 |
| Absolute | `lda nn` | The byte at `$nn` | 4 |
| Absolute, X | `lda nn,X` | The byte at `$nn+X` | 4+ |
| Absolute, Y | `lda nn,Y` | The byte at `$nn+Y` | 4+ |
| Indexed indirect | `lda (n,X)` | The byte at the address held at `$00(n+X)` | 6 |
| Indirect indexed | `lda (n),Y` | The byte at `(address held at $00n) + Y` | 5+ |
| Indirect | `jmp (nn)` | Jump to the address held at `$nn` | 5 |
| Relative | `bne label` | Branch within −128 to +127 bytes | 2 |
| Implied | `inx` | The register is the operand | 2 |
| Accumulator | `asl` | `A` is the operand | 2 |

The `+` means: add one cycle when the indexed address crosses a page boundary.
A relative branch adds one cycle when taken, and a second when the branch
crosses a page. `[6502 Card p. 1]`

The game's kernel uses `lda (PlayerGfxPtr),Y` - indirect indexed addressing -
to read sprite rows through a pointer. Later chapters build that up one
addressing mode at a time.

## The stack

The stack lives in page one, `$0100`-`$01FF`. `S` points to the next free byte.
A push decrements `S`; the high byte of a 16-bit value is pushed first. `[6502
Card p. 1]`

On the 2600, page one mirrors the 128 bytes of RAM: `$0180`-`$01FF` is the same
memory as `$80`-`$FF`. The stack grows down from `$FF` while variables grow up
from `$80`. The programmer hopes the two never meet. `[Stella §3.0]`

`jsr` pushes the return address and jumps. `rts` pulls it and returns. `pha`/
`php` push registers; `pla`/`plp` pull them. `[6502 Card p. 1]`

## The vectors

Three addresses hold the interrupt entry points:

| Vector | Purpose |
|--------|---------|
| `$FFFA/$FFFB` | NMI |
| `$FFFC/$FFFD` | Reset |
| `$FFFE/$FFFF` | IRQ/BRK |

The 2600 has no NMI or IRQ in normal use. The game writes `Start` into the
reset vector so the CPU begins at `Start` on power-up. `[6502 Card p. 1]`

## Numbers are little-endian

16-bit values in memory are stored low byte first. `jmp $1234` assembles to
`4C 34 12`. The reset vector holds `$F000` as `$00, $F0`. `[6502 Card p. 1]`

## The instruction set at a glance

56 instructions in five groups. The full cycle table is in
[`research-notes.md`](research-notes.md#13-6502-cycle-counts-instructions-used-in-the-game).
`[Leventhal Ch. 3]`

- **Loads and stores:** `LDA`, `LDX`, `LDY`, `STA`, `STX`, `STY`
- **Arithmetic:** `ADC`, `SBC`, `INC`, `DEC`, `INX`, `INY`, `DEX`, `DEY`
- **Logic:** `AND`, `ORA`, `EOR`, `BIT`, `ASL`, `LSR`, `ROL`, `ROR`
- **Control:** `JMP`, `JSR`, `RTS`, `BRK`, `RTI`, `NOP`
- **Flags and branches:** `CLC`, `CLD`, `CLI`, `CLV`, `SEC`, `SED`, `SEI`,
  and the eight branches `BCC`, `BCS`, `BEQ`, `BNE`, `BMI`, `BPL`, `BVC`, `BVS`
- **Transfers and stack:** `TAX`, `TAY`, `TSX`, `TXA`, `TXS`, `TYA`, `PHA`,
  `PHP`, `PLA`, `PLP`

## Unsigned comparisons

`cmp #n` computes `A − n` and sets the flags. To test "is `A` at least `n`":

- `bcs` branches if `A >= n` (carry set, no borrow).
- `bcc` branches if `A < n`.
- `beq` branches if `A == n`.
- `bne` branches if `A != n`.

`[6502 Card p. 1]` `[Leventhal pp. 3-50-3-59]`

This is how the game bounds the player: it compares `PlayerX` against the
minimum and maximum, and branches on the carry flag.

## Checkpoint

You can answer, without looking:

1. Which register is 16 bits?
2. Which flag does `bne` test? Which flag does `bcc` test?
3. How many cycles does `lda #n` take? `sta nn`? `jsr`? `rts`?
4. What is the difference between `lda n` and `lda nn`?
5. What does `lda (n),Y` read?
6. Where is the reset vector, and how are its bytes ordered?
7. What happens to `ADC` and `SBC` when decimal mode is on?

## Exercises

1. Write the byte sequence for `sta COLUBK` (`$09` absolute) in little-endian.
2. `lda (PlayerGfxPtr),Y` - which addressing mode is this, and how many cycles
   does it take when it crosses a page?
3. Convert `$84` to binary and name its hue and luminance bits.
4. In the Chapter 1 ROM, which instructions are one byte, and which are three?
5. Why does the game use decimal mode only for the score increment?

## Next

[Preamble 3 - The 6532 RIOT](preamble-03-the-6532-riot.md)

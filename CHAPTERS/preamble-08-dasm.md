# Preamble 8 - DASM

> **Before you start:** [Preamble 7 - The TV Signal](preamble-07-the-tv-signal.md)
>
> **Goal:** know the assembler the whole book builds with - its directives,
> labels, and the way a source file becomes a 4K cartridge.

## What you'll learn

DASM is the assembler that turns `SimpleInvaders.asm` into
`SimpleInvaders.bin`: 2,380 lines of source into 4,096 bytes of cartridge.
This preamble covers the tool's grammar - the part every chapter relies on
without saying so. `[Stella §1.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## What an assembler does

An assembler translates mnemonics into machine code, one instruction at a
time. `lda #$84` becomes the two bytes `A9 84`; `sta COLUBK` becomes `85
09`. It also resolves labels into addresses, lays out data, and reports the
final size. `[6502 Card p. 1]`

DASM does the job in three passes, which gives it one power this book uses
constantly: labels can be used before they are defined, because the
assembler resolves them after reading the whole file. `[Stella §1.0]`

## The file's skeleton

Every example ROM in the book begins the same way:

```asm
    processor 6502
    include "vcs.h"
    include "macro.h"
```

- `processor 6502` selects the instruction set.
- `include` pulls in the register definitions (`vcs.h`) and the macros
  (`macro.h`) - the console's vocabulary, named.

Then the file lays out the cartridge:

```asm
    org $F000
```

`org` sets the origin - the address the next bytes assemble at. Everything
from here to the end of the file lands in the 4K window. `[Stella §3.0]`

## Labels

A label names an address:

```asm
Start
    CLEAN_START
```

`Start` is the address of the next instruction. Every jump, branch, and
table reference in the book uses a label, and the assembler replaces each
one with its address in the final pass. Local labels - a leading dot, like
`.HudLoop` - attach to the nearest global label, which is why the same dot
name can repeat in different routines. `[6502 Card p. 1]`

## Data directives

Data is laid out with `byte`:

```asm
    .byte %00011000
    .byte $46
```

Each `byte` emits one byte. `word` emits two, little-endian - the reset
vector at the end of the game:

```asm
    org $fffc
    .word Start
    .word Start
```

Two bytes each, low byte first, so `Start` at `$F000` becomes `00 F0`.
`[6502 Card p. 1]`

## Constants and space

The book's constants are `EQU` - text replacement, no bytes emitted:

```asm
PLAYFIELD_ROWS                 EQU 81
```

And RAM variables reserve space with `ds` - define storage:

```asm
    org $80
HudPF0                         ds 8
```

`ds 8` reserves eight bytes and gives the first one the label. Nothing is
emitted; the space is RAM the program fills at run time. `[Stella §3.0]`

## Segments

The game's two memory regions are two segments:

```asm
    seg.u Variables
    org $80

    seg Code
    org $f000
```

`seg.u` is an uninitialized segment - RAM - and `seg` is the cartridge
code. The names are documentation: the assembler could manage with `org`
alone, but the segment names say which memory each block belongs to.
`[Stella §3.0]`

## Alignment

`align` pads forward to a boundary:

```asm
    align $100
PlayfieldData
```

The level table begins on a page boundary, so its pointer reads never cross
a page. DASM fills the gaps with zeros - 209 bytes across the shipped game's
two `align $100` directives - buying predictable branches and pointer reads
with empty bytes. `[6502 Card p. 1]`

## From source to cartridge

The whole pipeline:

```sh
dasm SimpleInvaders.asm -f3 -v0 -oSimpleInvaders.bin
```

`-f3` selects the raw binary format, `-v0` keeps the output quiet, and `-o`
names the ROM. `-s` would dump a symbol table, the map between labels and
addresses the book's harness reads. The result is 4,096 bytes - the
cartridge, exactly. `[Stella §3.0]`

## Checkpoint

You can answer, without looking:

1. What does `org` do, and what does `ds` do?
2. How does `equ` differ from a label?
3. What is a local label, and why can dot names repeat?
4. Which directive emits one byte? Which emits two, little-endian?
5. What does `align $100` buy the level table?

## Exercises

1. Assemble `lda #$84` by hand from the instruction card.
2. Why does the game end with `org $fffc` and two `word` lines?
3. Find every `ds` line in the game and sum the reserved bytes. Compare
   with the stack's eleven.
4. What would `align $100` emit if the data already ended on a page
   boundary?
5. Build any example ROM and read the final byte count DASM reports.

## Next

[Preamble 9 - The Template](preamble-09-the-template.md)

# Preamble 9 - The Template

> **Before you start:** [Preamble 8 - DASM](preamble-08-dasm.md)
>
> **Goal:** know the standard 2600 starting file - `processor 6502`,
> `vcs.h`, `macro.h`, and `CLEAN_START` - that every example ROM in the
> book begins from.

## What you'll learn

Every 2600 program in this book starts from the same four lines - the
standard template the community has used for decades. This preamble reads
those lines and the two companion files they pull in. `[Stella §1.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## The four opening lines

```asm
    processor 6502
    include "vcs.h"
    include "macro.h"
```

`processor 6502` tells DASM which instruction set to accept - the 6502's,
which the 6507 shares completely. `[6502 Card p. 1]`

The two includes are the standard companions:

- **`vcs.h`** names the hardware: `COLUBK` for `$09`, `WSYNC` for `$02`,
  every TIA and RIOT register with its address. The book writes `sta
  COLUBK` instead of `sta $09` because the name carries the meaning.
- **`macro.h`** supplies the shared macros: `CLEAN_START`,
  `VERTICAL_SYNC`, `SLEEP`, `TIMER_SETUP`, `TIMER_WAIT` - the frame's
  boilerplate, written once by the community and included by everyone.

Both files ship with DASM and are copied into every example folder, so
each chapter's ROM is self-contained. `[Stella §1.0]`

## CLEAN_START

The first instruction of every game:

```asm
Start
    CLEAN_START
```

The macro - the third revision of a community standard - sets the machine
to a known state: it clears the TIA's registers, clears all 128 bytes of
RAM, clears the decimal flag, and sets the stack pointer to `$FF`. Every
variable the book relies on being zero at start-up - `Random` included - is
zero because `CLEAN_START` made it so. `[Stella §3.0]`

This is also why the game's seed check exists. `CLEAN_START` cannot know
whether this is a cold start or a warm one, so `Random` is zeroed either
way - and the seed code plants `$D4` only when it finds zero. `[Determinism]`

## The rest of the template

After the macros come the game's own blocks, in the order every example
follows:

```text
header block          the file's name, purpose, author, dates
PROCESSOR AND INCLUDES
CONSTANTS             EQU definitions
VARIABLES             RAM declarations at $80
CODE                  org $F000, the routines
DATA                  tables and sprites
EPILOGUE              org $fffc, the reset vectors
```

The epilogue is the template's last duty:

```asm
    org $fffc
    .word Start
    .word Start
```

The reset vector - and the IRQ vector, set to `Start` too, though the 2600
never interrupts in normal use. When the console powers on, the 6507 reads
`$FFFC`, finds `Start`, and begins. `[6502 Card p. 1]`

## Why a template

The 2600 gives the programmer nothing: no operating system, no runtime, no
initialized memory. Every program must say everything. The template says
the everything that never changes - the instruction set, the register
names, the clean start, the reset vector - so the book's chapters can
spend their words on the parts that do. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. What does `processor 6502` do?
2. What does `vcs.h` provide? What does `macro.h` provide?
3. What exactly does `CLEAN_START` clear?
4. Where does the template place the reset vector, and to what?
5. Why does the seed check follow `CLEAN_START` the way it does?

## Exercises

1. Open `vcs.h` and find the line that names `COLUBK`. What address does
   it hold?
2. Open `macro.h` and find `CLEAN_START`. Which registers does it touch?
3. Why must `macro.h` be included after `vcs.h` when illegal opcodes are
   disabled?
4. Remove `CLEAN_START` from the Chapter 1 ROM. Predict what changes, then
   test.
5. Why does the game point the IRQ vector at `Start` even though it never
   uses interrupts?

## Next

[Preamble 10 - The Frame Loop](preamble-10-the-frame-loop.md)

# Preamble 31 - The Build

> **Before you start:** [Preamble 30 - Macros](preamble-30-macros.md)
>
> **Goal:** know the build the whole book repeats - the Makefile, the
> symbol dump, the ROM size, and the verification loop.

## What you'll learn

Every chapter of this book builds the same way: `make`, a DASM run, a
4,096-byte ROM. This preamble covers the Makefile behind that command and
the verification each chapter must pass. `[Stella §3.0]`

There is no code to build in this preamble. Run `make` in any example
folder as you read.

## The Makefile

Each example folder carries the same Makefile - the book's header block,
then the build:

```make
DASM := dasm
ROM := SimpleInvaders.bin
ASM := SimpleInvaders.asm
HEADERS := vcs.h macro.h

$(ROM): $(ASM) $(HEADERS)
	$(DASM) $(ASM) -f3 -v0 -o$(ROM)
```

The rule's meaning: the ROM depends on the source and the two headers;
when any changes, DASM reassembles. The `-f3` format is the raw binary -
the cartridge image itself. `[Stella §1.0]`

## The ROM

The result is always 4,096 bytes - the 4K window from `$F000` to `$FFFF`.
The game fills 2,842 of them: 1,697 of code, 756 of enemy types, and the
tables, padding, and vectors that Appendix 12 accounts for. `[Stella
§3.0]`

## The symbol dump

DASM can also export the label map:

```sh
dasm SimpleInvaders.asm -f3 -sSimpleInvaders.sym -oSimpleInvaders.bin
```

Every label with its address - the bridge between the book's names and
the machine's numbers, and the file the debugger and the harness read.
`[6502 Card p. 1]`

## The verification loop

Each chapter's build must pass four gates before it ships:

1. `make` assembles with no errors.
2. The ROM runs in Stella and shows the checkpoint.
3. The frame measures 262 lines when the chapter touches timing.
4. `verify.sh` rebuilds every example in the book.

The gates are cumulative - a change in one chapter can break the ones
before it, and the full rebuild catches that. `[Stella §3.2]`

## The book's harness

The frame measurement comes from the book's emulator harness - a py65
6502 core with the TIA's `WSYNC` and `VSYNC` modeled, counting the cycles
between sync pulses. Forty frames of steady 262.0 is the book's standard
of done. The harness's recipe lives in [Appendix 10](appendix-10-debugging.md).
`[Stella §3.2]`

## Checkpoint

You can answer, without looking:

1. What does `make` run, and when does it rebuild?
2. Why is the ROM always 4,096 bytes?
3. What does `-s` export, and who reads it?
4. What are the four gates a chapter's build must pass?
5. What does the harness measure?

## Exercises

1. Build an example, then touch the source and rebuild - why is the
   second run faster?
2. Read the symbol file and find `Start` - what is its address?
3. Delete a chapter's `.bin` and run `make` - what happens?
4. Run `verify.sh` and count the examples it rebuilds.
5. Which gate would catch a kernel that is one line long?

## Next

[Preamble 32 - Checkpoint: First ROM](preamble-32-checkpoint-first-rom.md)

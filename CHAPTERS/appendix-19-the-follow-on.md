# Appendix 19 - The Follow-On

> **Part of:** the appendices, after [Appendix 18](appendix-18-chapter-index.md).
>
> **Purpose:** where this book ends and the next one begins.

## What you now hold

A 4,096-byte game, understood line by line: the frame, the kernel, the
sprites, the state machine, the sounds. You can change any byte of
`SimpleInvaders.asm` and predict the result before the emulator shows it.
That is the whole skill this book exists to teach. `[Stella §1.0]`

## What the next book does

This book built a game forward - idea to cartridge. The follow-on walks the
opposite direction, and takes its name from it:

> **Atari Hacking** - reverse engineering.

Its subject: taking a cartridge that exists - a dumped ROM, a mystery
binary, a commercial classic - and recovering the design this book taught.
Disassembly instead of assembly; the symbol table built by hand; the kernel
reconstructed from its timing; the data tables separated from the code by
entropy and pattern. `[TIA Notes]` `[6502 Card p. 1]`

## The bridge

Every tool in this book cuts both ways:

| This book's tool | Its hacking use |
|------------------|-----------------|
| The frame checker | distinguishing code regions by their `WSYNC` rhythm |
| The symbol file | the first skeleton of an unknown ROM |
| The cycle ledgers | proving a disassembly's timing claims |
| The window test | recognizing a sprite draw site in raw code |
| The LFSR | spotting the random generator by its shape |
| The register map | reading any kernel's intent |

The game you can now read is the reference against which other games can be
judged. `[6502 Card p. 1]`

## A first target

`SimpleInvaders.asm` itself, treated as unknown. Delete the labels, keep
the bytes, and re-derive: which runs of `WSYNC` mark the kernel, which
`(ptr),Y` reads walk sprites, which `SED`/`CLD` pair guards the score. If
you can rebuild this book's understanding from the binary alone, you are
ready for the follow-on's real targets. `[6502 Card p. 1]`

## The recommendation

Before starting the next book, play the game you built. Let three bombs
land. Watch the 84th enemy type appear and fail to be recognized. A
reverse engineer is a player first - the cartridge's designer and its
audience share one machine. `[Stella §1.0]`

## Next

[Appendix 20 - Credits](appendix-20-credits.md)

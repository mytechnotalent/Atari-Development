# Appendix 20 - Credits

> **Part of:** the appendices, after [Appendix 19](appendix-19-the-follow-on.md).
>
> **Purpose:** the people, papers, and programs this book stands on.

## The game

`SimpleInvaders` is Kevin Thomas's Atari 2600 game, written in DASM
assembly, shipping as a 4,096-byte cartridge. Every routine, table, and
comment in this book is the game's own; the book's contribution is the
reading of it.

## The manuals

The technical content traces to the documents in `ATARI Manuals & Notes/`:

| Document | Credit |
|----------|--------|
| *Stella Programmer's Guide* | Steve Wright, Atari, 1979 |
| *2600 TIA Manual (Confidential)* | Atari |
| *TIA Hardware Notes* | Andrew Towers, 2003 |
| *6502 Instant Reference Card* | the 65xx card |
| *6502 Assembly Language Programming* | Lance A. Leventhal, 1979 |
| *Atari 2600 Field Service Manual* | Atari, 1983 and 2024 |
| *The Impact of Determinism on Learning Atari 2600 Games* | Hausknecht and Stone, 2015 |

The full mapping is [Appendix 15](appendix-15-sources.md).

## The tools

- **DASM** - the assembler every example in this book builds with.
- **Stella** - the emulator that runs the ROMs.
- **py65** - the Python 6502 core behind the book's frame-checking harness.
- **Make** - the build system holding the verification loop together.

## The book

Written by DS, the assistant, for Kevin Thomas - chapter by chapter, one
working ROM per chapter, every frame measured at 262 lines. The book's
promise, kept to the last appendix: nothing claimed that was not verified,
nothing shipped that did not build.

## A note on the process

Every chapter in this book was built in the open: the example assembled,
the frame measured in the emulator harness, the behavior poked into
existence, the verification script run. The book's errors - a slip counted
wrong, a hue misnamed, a dead load dropped - were found by those checks and
fixed in the chapters that followed. The method is the message: on a
machine this small, everything can be verified, so everything was.

---

*Atari Development* is finished. Build the game, play it, change it - and
then read it again.

[Back to the table of contents](README.md)

# Appendix 13 - Code Style

> **Part of:** the appendices, after [Appendix 12](appendix-12-rom-budget.md).
>
> **Purpose:** the conventions every example in this book follows, stated
> in full.

## Voice

Second person, present tense: "You load the accumulator." Every new term is
defined at first use. Short sentences, then depth. No filler, American
English, and a reader who is intelligent but has not seen this yet.

## The file

Every example ROM is a complete project:

```text
examples/chNN/
    SimpleInvaders.asm
    Makefile
    macro.h
    vcs.h
```

The assembly file's shape is the game's own:

```text
header block          ; FILE, DESCRIPTION, BRIEF, AUTHOR, dates
PROCESSOR AND INCLUDES
CONSTANTS
VARIABLES
CODE
DATA
EPILOGUE             ; the reset vectors
```

Two blank lines between sections. The header block is copied from
`SimpleInvaders.asm`, dates aside. One blank line follows the `DATA` banner;
one blank line separates data groups - score tables, lives bars, the blank
sprite, player sprites, enemy data, level pointers - while records inside a
group stay together.

## The assembly rules

- 4-space indentation, labels at column 0, one instruction per line.
- No line longer than 64 characters.
- `.byte` data at offset 24.
- Constants before variables, variables before code.
- Routines follow the frame's call order: `Start` first, then its setup
  callees `Initialize` and `BuildPlayfield`, then `NextFrame` and the frame
  phases `VerticalBlank`, `VisibleFrame`, and `UpdateGame`; each phase is
  followed by its callees in call order, a routine's own helpers next, and
  shared helpers at their first call.
- **No blank lines inside a routine** - a label, its body, and its `rts` are
  one continuous block.
- One blank line between routines, then the `;;;;` banner and docstring.
- Every routine carries the game's docstring format: `@brief`, `@details`,
  `@param`, `@retval`.
- Where the book matches the game, the game's comments appear **verbatim**:
  `; 1 + 3 lines of VSYNC`, `; 37 lines of underscan`, `; 192 lines of
  frame`, `; 29 lines of overscan`, `; total = 262 lines, go to next frame`.

```asm
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; UpdatePlayer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; @brief   Move the player.
;
; @details Applies left and right input within the playfield
;          bounds.
;
; @param   None
; @retval  None
UpdatePlayer
```

## The writing rules

- **ASCII only** - no em dashes, en dashes, or curly quotes anywhere.
- **No heredocs anywhere** - shell examples and scripts write commands
  directly.
- Every hardware claim cites a source: `[Stella §3.3]`, `[TIA p. 12]`,
  `[TIA Notes, "HMOVE"]`, `[6502 Card p. 1]`, `[Leventhal p. 3-71]`,
  `[FSM 1983 §1]`, `[Determinism]`.
- Uncited technical numbers do not ship - facts come from
  [`research-notes.md`](research-notes.md), verified against the manuals.

## The Makefile

The Makefile wears the same header block with `#` instead of `;`, and every
section has its own comment: assembler and image, header dependencies,
phony targets, the default, the ROM rule, run, clean.

## The chapter

Every chapter follows one template: goal, what you'll build, the new idea
with its citation, the code, a line-by-line explanation of two to four
paragraphs per line, build and run, a checkpoint, a concept table,
exercises, and the next link.

## The verification

A chapter is finished only when all of these hold:

1. `make` builds the ROM with no errors.
2. The ROM runs in Stella and shows the checkpoint.
3. The frame measures 262 lines when the chapter touches timing.
4. Every new line is explained.
5. Every claim is cited.
6. `verify.sh` builds it.
7. The next link is correct.

## Next

[Appendix 14 - Glossary](appendix-14-glossary.md)

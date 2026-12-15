# Preamble 30 - Macros

> **Before you start:** [Preamble 29 - Tables](preamble-29-tables.md)
>
> **Goal:** know what a DASM macro is, which ones the game uses, and how to
> read a macro call as the instructions it expands into.

## What you'll learn

A macro is a named block of instructions the assembler expands at every
call site. The game's boilerplate - the sync, the clean start, the timer
window - arrives as macros from `macro.h`, and reading them means reading
their expansion. `[Stella §1.0]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## What a macro does

Where a subroutine is one copy of code reached by `jsr`, a macro is a
copy of code *inserted* at every use - text expansion at assembly time.
The cost is ROM bytes per call; the pay is that the expansion can be
timed to the cycle, with no `jsr`/`rts` overhead and no stack use.
`[6502 Card p. 1]`

The kernel-adjacent macros matter most for exactly that reason: their
cycle counts are fixed and knowable, which is what the frame's accounting
needs. `[Stella §3.2]`

## The game's macros

`macro.h` version 1.11 supplies the frame's vocabulary: `[Stella §1.0]`

| Macro | Expands to |
|-------|------------|
| `VERTICAL_SYNC` | the three-line sync pulse |
| `CLEAN_START` | the full machine reset |
| `TIMER_SETUP n` | the `TIM64T` write |
| `TIMER_WAIT` | the `INTIM` poll loop |
| `SLEEP n` | n cycles of padding |

The game uses four of them. `VERTICAL_SYNC` writes `VSYNC`'s bit 1, holds
the pulse, and clears it; `CLEAN_START` zeroes the TIA, the RAM, and the
registers; `TIMER_SETUP` and `TIMER_WAIT` are the frame's two windows.
`[Stella §3.2, §3.3]`

## Reading a call as its expansion

`TIMER_SETUP 29` is one line of source and this in the machine:

```asm
    lda #29
    sta TIM64T
```

Reading the macro's definition once - it lives in `macro.h`, shipped
with DASM - makes every call site legible, and every cycle ledger honest:
the macro costs what its expansion costs. `[6502 Card p. 1]`

## Macros vs subroutines

The game uses both, by the standard rule. Macros for the few-cycle,
timing-critical, repeated blocks - the sync, the timer. Subroutines for
the long logic - `UpdateGame`, `VerticalBlank`, `SelectSprites` - where
one copy matters more than call overhead. The frame loop itself shows the
split: three macro calls and two `jsr`s, side by side. `[6502 Card
p. 1]`

## Writing a macro

A macro takes parameters and expands per call:

```asm
    MAC TIMER_SETUP
    lda #{1}
    sta TIM64T
    ENDM
```

`{1}` is the argument - the count. The book's own examples follow the
same convention in their headers and code: named, documented, one job
each. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. How does a macro differ from a subroutine?
2. Why do the frame's macros avoid `jsr` overhead?
3. What does `TIMER_SETUP 29` expand into?
4. Which four macros does the game use?
5. Where do the macros' definitions live?

## Exercises

1. Read `VERTICAL_SYNC`'s definition in `macro.h` and write out its
   expansion.
2. Count the cycles of `CLEAN_START`'s expansion.
3. Why is `SLEEP` unused by the shipped game?
4. Rewrite `TIMER_WAIT` as three instructions.
5. Explain why `VERTICAL_SYNC` is a macro but `UpdateGame` is not.

## Next

[Preamble 31 - The Build](preamble-31-the-build.md)

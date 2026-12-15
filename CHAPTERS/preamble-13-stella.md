# Preamble 13 - Stella

> **Before you start:** [Preamble 12 - The Kernel](preamble-12-the-kernel.md)
>
> **Goal:** know the emulator the whole book runs on - launching a ROM,
> the debugger, and the way this book proves its timing claims.

## What you'll learn

Stella is the Atari 2600 emulator: it runs the book's ROMs, and its
debugger turns the machine inside out - every register, every RAM byte,
every instruction, watchable. Every checkpoint in this book is verifiable
in it. `[Stella §1.0]`

There is no code to build in this preamble. Build the Chapter 1 ROM and
follow along.

## Running a ROM

```sh
cd examples/ch01
make
stella SimpleInvaders.bin
```

The game appears - the same bytes that would run on a real console,
executed instruction by instruction against an emulated TIA, RIOT, and
6507. `[FSM 1983 §1]`

## The debugger

The backtick key (`` ` ``) opens the debugger. Its essentials:

| Command | What it does |
|---------|--------------|
| `break Label` | stop when the program counter reaches a label |
| `watch Label` | stop when a RAM variable changes |
| `step` | advance one instruction |
| `frame` | advance one frame |
| `dump` | show RAM, registers, and TIA state |
| `reset` | restart the machine |

The book's variables are all named in the symbol file, so the debugger
speaks the book's language: watch `ShotY` and see the shot's climb, watch
`EnemyExpl` and catch the explosion's start. `[6502 Card p. 1]`

## Proving a frame

The debugger's `frame` command advances one whole frame. The book's timing
claims - 262 lines, the two-line rows, the eleven slips - can be checked
the same way the book's emulator harness checks them: count the scanlines
between sync pulses. A steady 262 is the first checkpoint of every
chapter. `[Stella §3.2]`

## The symbol file

DASM exports the label map:

```sh
dasm SimpleInvaders.asm -f3 -sSimpleInvaders.sym -oSimpleInvaders.bin
```

Stella reads symbols automatically for ROMs built with them, so `break
UpdateGame` works without knowing an address. The names are the bridge
between the book's prose and the machine's numbers. `[6502 Card p. 1]`

## Stella as the court of appeal

When a chapter's behavior is in doubt - a sprite missing, a sound silent,
a frame long - Stella settles it. The book's method is: predict from the
manual, build, then watch in Stella whether the prediction held. An
emulator that disagrees with the prediction means the reading was wrong,
not the emulator. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. How do you build and run a chapter's ROM?
2. Which debugger command stops when a variable changes?
3. What does `frame` advance?
4. How does the debugger know the book's label names?
5. What is Stella's role in the book's verification method?

## Exercises

1. Run the Chapter 36 ROM, open the debugger, and watch `Score` while you
   land a shot.
2. Set a breakpoint on `UpdateFire` and press the button - count the frames
   between breaks.
3. Use `dump` and find `Random` - confirm it changes every frame.
4. Step through one kernel row and watch `Row` count.
5. Compare Stella's frame count with the harness's 262.0 measurement.

## Next

[Preamble 14 - Color](preamble-14-color.md)

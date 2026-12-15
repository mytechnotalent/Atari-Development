# Preamble 23 - The Stack

> **Before you start:** [Preamble 22 - The Timer](preamble-22-the-timer.md)
>
> **Goal:** know the 6502's stack - how `JSR` and `RTS` use it, what a push
> costs, and where it lives on the 2600.

## What you'll learn

Every `jsr` in the game leaves a return address on the stack, and every
`rts` takes one back off. This preamble covers that machinery and the
2600's peculiar twist: the stack and the variables share the same 128
bytes. `[6502 Card p. 1]` `[Stella §3.0]`

There is no code to build in this preamble. Use the Chapter 36 ROM as a
reference while you read.

## The stack pointer

`S` points to the next free byte on the stack. A push decrements `S` and
writes; a pull reads and increments. The stack lives in page one, `$0100`
through `$01FF`, and grows *down* - the first push lands at `$01FF`, the
next at `$01FE`. `[6502 Card p. 1]`

## JSR and RTS

```asm
    jsr UpdateGame
```

`JSR` pushes the return address minus one - the high byte first, then the
low - and jumps. Six cycles. `RTS` pulls the address, adds one, and
returns. Six cycles. The minus one and plus one are the 6502's
bookkeeping: the address pushed is the last byte of the `JSR` instruction
itself. `[6502 Card p. 1]`

## The page-one mirror

On the 2600 the stack's page is not separate memory: `$0100`-`$01FF` is
the *same* 128 bytes as `$0080`-`$00FF` - the page-one mirror. The stack
grows down from `$FF` while the variables grow up from `$80`, and the
programmer hopes the two never meet. `[Stella §3.0]`

The game's budget, exactly:

| Region | Bytes | Contents |
|--------|------:|----------|
| `$80-$F4` | 117 | the variables |
| `$F5-$FF` | 11 | the stack |

The deepest call chain - five `JSR`s, from `UpdateGame` down through
`GameOverInput`, `Initialize`, and `SpawnEnemy` - pushes ten bytes, leaving
one byte of margin. The layout is not accidental; it is the audit.
`[Stella §3.0]`

## The game's stack habits

Two habits keep the stack small. The game never saves registers with
`PHA`/`PLA` - its scratch byte is the zero-page `Temp` instead. And every
routine returns the way it came; no computed returns, no recursion. The
stack in this game carries return addresses and nothing else. `[6502
Card p. 1]`

## What the game does not use

`PHA`, `PHP`, `PLA`, `PLP`, `TSX`, `TXS` - the stack instructions - appear
nowhere in the shipped code. The 6502's stack exists for the calls alone,
which is a legitimate design: a fixed-depth game needs no dynamic stack
gymnastics. `[6502 Card p. 1]`

## Checkpoint

You can answer, without looking:

1. Where does the stack live, and which direction does it grow?
2. What does `JSR` push, in what order, and how many cycles does it take?
3. Why does `RTS` add one to the pulled address?
4. What shares the 2600's RAM with the stack?
5. How deep is the game's call chain, and how much stack does it need?

## Exercises

1. Trace the pushes for `jsr VerticalBlank` inside the frame loop.
2. Why does the game use `Temp` instead of `PHA`?
3. Compute the stack depth if `UpdateSound` called a routine that called
   another.
4. Which two bytes does the deepest chain occupy?
5. Explain why `TXS` would be dangerous in a running kernel.

## Next

[Preamble 24 - Branches](preamble-24-branches.md)

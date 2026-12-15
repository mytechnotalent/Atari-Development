# Preamble 24 - Branches

> **Before you start:** [Preamble 23 - The Stack](preamble-23-the-stack.md)
>
> **Goal:** know all eight branch instructions, which flags each tests, and
> what a taken branch costs in the kernel.

## What you'll learn

Branches are the 6502's only conditionals. Eight of them exist, each
testing one flag, and their timing - two cycles, three when taken, four
across a page - is part of every cycle ledger in the book. `[6502 Card
p. 1]` `[Leventhal Ch. 3]`

There is no code to build in this preamble. Use any chapter ROM as a
reference while you read.

## The eight branches

| Branch | Name | Branches when |
|--------|------|---------------|
| `BEQ` | branch if equal | `Z = 1` |
| `BNE` | branch if not equal | `Z = 0` |
| `BCC` | branch if carry clear | `C = 0` |
| `BCS` | branch if carry set | `C = 1` |
| `BMI` | branch if minus | `N = 1` |
| `BPL` | branch if plus | `N = 0` |
| `BVC` | branch if overflow clear | `V = 0` |
| `BVS` | branch if overflow set | `V = 1` |

`[6502 Card p. 1]`

The names are the classic ones, and the book reads them in both dialects:
`BCC` and `BCS` as "less than" and "greater or equal" after a comparison,
`BMI` and `BPL` as "negative" and "positive" - or, after a `bit` test, as
"bit 7 clear" and "bit 7 set".

## How a comparison feeds a branch

`cmp` subtracts and sets the flags; the branch then reads one. The game's
standard pairs: `[Leventhal pp. 3-50-3-59]`

| Test | Pair |
|------|------|
| equal | `beq` |
| not equal | `bne` |
| below / less than | `bcc` |
| at least / greater or equal | `bcs` |
| negative | `bmi` |
| positive | `bpl` |

The bounds in `UpdatePlayer` are two such pairs; the row windows in the
kernel are `sbc` feeding `bcs`; the button test in `ReadInput` is `bit`
feeding `bpl`.

## The cost

A branch is two cycles. Taken, it adds one - and if the target crosses a
page boundary, it adds a second. `[6502 Card p. 1]`

In the kernel, that means a branch is not free, and the book's ledgers
count it: the missile tests' `bne` paths differ by one cycle between hit
and miss, and the kernel's timing survives exactly because both paths were
accounted. `[Stella §3.2]`

## The reach

A branch reaches 127 bytes forward or 128 back. Longer skips take `jmp` -
which is why the kernel's loop-back is a `jmp`, and why the book's routines
use local dot labels that live close to their branches. `[6502 Card
p. 1]`

## The game's branch vocabulary

The shipped code uses six of the eight: `beq`, `bne`, `bcc`, `bcs`, `bmi`,
`bpl`. The overflow branches - `bvc` and `bvs` - never appear, because no
part of the game does signed arithmetic that could overflow. A smaller
vocabulary, fully understood. `[6502 Card p. 1]`

## Checkpoint

You can answer, without looking:

1. Which flag does each of the eight branches test?
2. What are the cycle costs of a branch - plain, taken, page-crossed?
3. Which pair tests "greater or equal" after a `cmp`?
4. How far can a branch reach?
5. Why does the game never use `bvc`?

## Exercises

1. Rewrite `beq` with the flag it tests named instead of the mnemonic.
2. Count the branches in `UpdatePlayer` and name each one's flag.
3. Which branch in the kernel costs one cycle more when taken?
4. Why is the kernel's `jmp .VisibleFrame_SpaceLoop` not a `bne`?
5. Find the one place `bmi` appears and explain the test it performs.

## Next

[Preamble 25 - Arithmetic](preamble-25-arithmetic.md)

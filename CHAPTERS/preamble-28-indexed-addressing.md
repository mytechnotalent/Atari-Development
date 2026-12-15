# Preamble 28 - Indexed Addressing

> **Before you start:** [Preamble 27 - Shifts and Rotates](preamble-27-shifts-and-rotates.md)
>
> **Goal:** know the 6502's indexed forms - `n,X`, `n,Y`, and `(n),Y` - and
> why the kernel's sprite reads use the indirect one.

## What you'll learn

The 6502's index registers exist to reach into tables. Three addressing
forms do the reaching, each with its own cost and purpose - and the
game's kernel depends on the most powerful of them. `[6502 Card p. 1]`
`[Leventhal Ch. 3]`

There is no code to build in this preamble. Use the Chapter 27 ROM as a
reference while you read.

## Zero page indexed

```asm
    lda BandLen,X
```

The base is a zero-page byte; the index register is added to it before
the read - one extra cycle over a plain zero-page load, and no page-cross
penalty ever, because the sum stays inside the zero page. Every table
walk in the game uses it: the band arrays by `BandIndex`, the HUD tables
by `X`. `[6502 Card p. 1]`

`n,Y` works the same way, and the game leans on it for the sprite rows:
`lda PlayerShip,Y` indexes the eight art bytes with the row offset.
`[6502 Card p. 1]`

## Absolute indexed

```asm
    lda HudColorRows,X
```

The same addition, but the base is a full address - one more byte, and a
cycle penalty when the addition crosses a page. The game has almost no
use for it, because its tables live in RAM and ROM is read through
pointers instead. `[6502 Card p. 1]`

## Indirect indexed: (n),Y

```asm
    lda (PlayerGfxPtr),Y
```

The two-byte pointer names a base address; `Y` is added to the pointer's
*value* to form the address. Five cycles, six when the addition crosses a
page. `[6502 Card p. 1]`

This is the kernel's signature load. The pointer is `PlayerGfxPtr` or
`EnemyGfxPtr` - two RAM bytes that `SelectSprites` repoints every frame -
and `Y` is the row offset. The kernel reads whichever sprite the state
demands without knowing which: the pointer decides, the code stays
identical. `[6502 Card p. 1]`

The same form walks the HUD's digit patterns through `HudScorePtr` and
the level's bands through `PfPtr` - three pointers, one addressing mode,
every table the game reads from ROM. `[6502 Card p. 1]`

## Indexed indirect: (n,X)

The fourth form - the pointer table indexed by `X` - the game never uses.
No part of the code needs an *array of pointers*, so the mode stays
unused. The omission is the design. `[6502 Card p. 1]`

## The cost table

| Form | Bytes | Cycles | Page-cross add |
|------|------:|-------:|---------------:|
| `n,X` / `n,Y` | 2 | 4 | never |
| `nn,X` / `nn,Y` | 3 | 4 | +1 |
| `(n),Y` | 2 | 5 | +1 |

`[6502 Card p. 1]`

The game's tables sit in zero page or behind pointers precisely so the
page-cross penalty never appears - the addressing choices are cycle
budgeting in disguise. `[Stella §3.2]`

## Checkpoint

You can answer, without looking:

1. What does `n,X` cost, and why can it never cross a page?
2. What does `(n),Y` add to, and what does it cost?
3. Which three pointers does the game's indirect addressing use?
4. Why does `SelectSprites` only change two bytes to swap sprites?
5. Which indexed form does the game never use, and why?

## Exercises

1. Trace `lda (PlayerGfxPtr),Y` for a pointer at `$C6/$C7` holding
   `$F6E9` and `Y` = 3 - which address is read?
2. Why do the band arrays live in zero page instead of ROM?
3. Which load would the level table use without `PfPtr`?
4. Compute the cycle difference between `n,X` and `(n),Y` across a page.
5. Explain why the kernel never sees `EnemyType` directly.

## Next

[Preamble 29 - Tables](preamble-29-tables.md)

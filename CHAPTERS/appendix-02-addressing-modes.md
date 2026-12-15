# Appendix 02 - Addressing Modes

> **Part of:** the appendices, after [Appendix 01](appendix-01-instruction-dictionary.md).
>
> **Purpose:** every addressing mode SimpleInvaders uses, and how each one
> shapes the code.

## The modes used

The 6502 has thirteen addressing modes. The game uses eight, and the choice
of mode is never casual - it buys cycles, bytes, or flexibility:

| Mode | Syntax | Game example | Why there |
|------|--------|--------------|-----------|
| Immediate | `#n` | `lda #HIDDEN_ROW` | constants |
| Zero page | `n` | `sta GRP0` | TIA registers and variables, fastest |
| Zero page indexed | `n,X` `n,Y` | `lda BandLen,X` | the tables |
| Absolute | `nn` | `lda SWCHA` | the RIOT at `$280` |
| Indirect indexed | `(n),Y` | `lda (PlayerGfxPtr),Y` | the sprite reads |
| Implied | - | `tax` `rts` | no operand needed |
| Accumulator | `A` | `asl` `rol` | the LFSR |
| Relative | `label` | `bne .HudLoop` | every branch |

`[6502 Card p. 1]`

## Immediate

```asm
    lda #HIDDEN_ROW
```

The operand is in the instruction itself: two bytes, two cycles. The game's
170 immediate loads carry every constant - colors, counters, rows, masks.

## Zero page

```asm
    sta GRP0
```

The operand names a byte in the first 256 addresses. The TIA's registers all
live there, so every hardware write is zero page: three cycles, two bytes.
The game's RAM variables at `$80-$F4` share the privilege. `[6502 Card
p. 1]`

## Zero page indexed

```asm
    lda BandLen,X
    lda HudPF0,Y
```

An index register is added to the zero-page base before the read - one cycle
extra, no page-crossing penalty, because the result never leaves the zero
page. Every table walk in the game uses it. `[6502 Card p. 1]`

## Absolute

```asm
    lda SWCHA
    lda INTIM
```

The RIOT's registers sit at `$280` and above, past the zero page, so they
take the four-byte absolute form - four cycles instead of three. The game
touches absolute addressing only for the switches and the timer, which is
why its timing does not depend on page boundaries anywhere else. `[Stella
§3.0, §4.0]`

## Indirect indexed

```asm
    lda (PlayerGfxPtr),Y
```

The two-byte pointer names a base; `Y` is added to the pointer's value to
form the address. Five cycles, plus one when the addition crosses a page.
This is the game's only indirection - the sprite reads in the kernel, the
HUD's digit reads, the level table's band reads - and it is what lets
`SelectSprites` swap an entire picture by changing two bytes. `[6502 Card
p. 1]`

## Implied and accumulator

```asm
    tax
    rts
    asl
    rol
```

Transfers, flag controls, and single-register shifts name no operand at all.
The LFSR's five `asl`s and one `rol` work entirely in the accumulator and
the carry. `[6502 Card p. 1]`

## Relative

```asm
    bne .UpdateGame_SpawnNext
```

Branches reach about 127 bytes in either direction - which is why the
game's labels are local dots, and why a long skip takes `JMP` instead. The
cost matters: a taken branch adds a cycle, a page-crossing branch two, and
the kernel's ledgers count them. `[6502 Card p. 1]`

## The modes not used

`(n,X)` - indexed indirect - has no use, because the game never walks an
array of pointers. Indirect `JMP` is absent, because no computed jump is
needed. Absolute indexed addressing never appears, because the only
absolute operand - the RIOT - is never indexed. The omission is the design:
every load and store costs the minimum cycles its job allows. `[6502 Card
p. 1]`

## Mode cost table

| Mode | Bytes | Cycles | Page-cross add |
|------|------:|-------:|---------------:|
| Immediate | 2 | 2 | - |
| Zero page | 2 | 3 | - |
| Zero page,X / ,Y | 2 | 4 | - |
| Absolute | 3 | 4 | - |
| Indirect (n),Y | 2 | 5 | +1 |
| Implied / accumulator | 1 | 2 | - |
| Relative | 2 | 2 | +1 taken, +2 cross |

`[6502 Card p. 1]`

## Next

[Appendix 03 - The TIA Register Map](appendix-03-tia-register-map.md)

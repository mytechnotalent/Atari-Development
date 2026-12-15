# Appendix 12 - The ROM Budget

> **Part of:** the appendices, after [Appendix 11](appendix-11-troubleshooting.md).
>
> **Purpose:** every byte of the 4K cartridge, accounted for.

## The whole 4,096

| Region | Bytes | What |
|--------|------:|------|
| Code | 1,697 | instruction bytes, `Start` through `UpdateSound` |
| `Digits` | 60 | ten digits, five rows and a color each |
| `Times6` | 10 | the row-offset table |
| `Rev4` | 16 | the bit-reversal table |
| `LivesBars` | 8 | the lives-bar patterns |
| Base sprites | 54 | six records of nine bytes |
| The 84 enemy types | 756 | 84 records of nine bytes |
| `EnemyDXTable` | 4 | the four directions |
| `LevelPtrLo`/`Hi` | 2 | the level pointer |
| Page-align padding | 209 | 91 before `VisibleFrame`, 118 before `$FB00` |
| `PlayfieldData` | 22 | background byte, four band records, and a terminator |
| Reset vectors | 4 | `Start`, twice |
| **Used** | **2,842** | - |
| **Free** | **1,254** | `$FB16` to `$FFFB` |

The cartridge is the 4K window from `$F000`; the 6507's 13 address lines see
nothing else. `[Stella §3.0]`

## Where the weight is

Three items account for more than four-fifths of the ROM:

| Item | Bytes | Share |
|------|------:|------:|
| The code | 1,697 | 41% |
| The enemy type table | 756 | 18% |
| Everything else | 395 | 10% |

The 84-type table is the game's largest single asset, and it buys the
game's variety: twelve shapes in seven luminances, selected by one index
and one multiply. `[Stella §6.3]`

## The page-align cost

Two `align $100` directives spend 209 bytes of empty cartridge. The 91-byte
gap before `VisibleFrame` places the picture on a page boundary, so the HUD
loop's backward branch never crosses a page and its taken-branch cost stays
three cycles. The 118-byte gap before `PlayfieldData` places the level table
on a page boundary, so the level pointer's `(PfPtr),Y` reads never cross a
page - saving the one-cycle penalty that would otherwise ride every band
read. 209 bytes of empty cartridge against predictable timing is the game's
own trade. `[6502 Card p. 1]`

## What the free space could hold

1,254 bytes - nearly a third of the cartridge - buys, at the game's own
rates:

| Item | Bytes |
|------|------:|
| 139 more enemy types | 9 each |
| 57 more level records | 22 per full level |
| 200 more instructions | ~3 bytes each |

The game ships with room to grow, which is the honest meaning of a budget:
not a limit, but a statement of what the design chose to spend. `[Stella
§3.0]`

## The RAM budget

The other 128 bytes live in the RIOT:

| Region | Bytes | What |
|--------|------:|------|
| Variables | 117 | `$80-$F4` |
| Stack | 11 | `$F5-$FF` |

The stack's eleven bytes cover the deepest call chain - five `JSR`s, ten
pushed addresses - with one to spare. The layout is exact, and the audit in
Chapter 36 verified it. `[Stella §3.0]`

## Next

[Appendix 13 - Code Style](appendix-13-code-style.md)

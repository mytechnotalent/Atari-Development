# Appendix 15 - Sources

> **Part of:** the appendices, after [Appendix 14](appendix-14-glossary.md).
>
> **Purpose:** the manuals behind every citation in this book. The files
> live in `ATARI Manuals & Notes/` in the project root; the full mapping is
> in [`sources.md`](sources.md).

## The citation keys

| Key | Document |
|-----|----------|
| `[Stella]` | *Stella Programmer's Guide*, Steve Wright, 1979; reconstructed 1993 |
| `[Stella 1979]` | *Stella Programmer's Guide*, original 1979-1988 scan |
| `[TIA]` | *2600 TIA Manual (Confidential)* |
| `[TIA Notes]` | *TIA Hardware Notes*, Andrew Towers, 2003 |
| `[6502 Card]` | *6502 (65xx) Microprocessor Instant Reference Card* |
| `[Leventhal]` | *6502 Assembly Language Programming*, Lance A. Leventhal, 1979 |
| `[FSM 1983]` | *Atari 2600/2600A Field Service Manual*, 1983 |
| `[FSM 2024]` | *Atari 2600 Field Service Manual (USA)*, 2024 |
| `[Determinism]` | *The Impact of Determinism on Learning Atari 2600 Games*, Hausknecht and Stone, 2015 |
| `[Patent]` | *Atari 2600 Design Patent* |

## What each source gave the book

### The Stella guide

The frame's arithmetic - 262 lines, 228 clocks, 76 cycles - the register
model, the kernel, the two-line habit, the RIOT, the joysticks, and the
switches. The canonical reference behind most `[Stella]` citations.

### The TIA manual

The chip itself: the playfield's three registers, the position counters,
the motion registers and the `HMOVE` constraint, vertical delay, the
collision latches, the priority encoder, the color shifter, and the audio
circuits - the 30 kHz divider, the taps, the volume.

### The TIA Hardware Notes

The exact counter behavior the guide glosses: the 57-count horizontal
counter, the 1/4-clock position counters, the five-pixel offset after a
reset, and the `HMOVE` stuffing rules.

### The 6502 card and Leventhal

Every instruction in the book: its bytes, its cycles, its flags. The card
for the numbers, Leventhal for the semantics - the borrows, the BCD mode,
the addressing modes, the branches.

### The Field Service Manuals

The machine: the 6507, the 6532, the TIA, the RF modulator, the board
revisions, the power and video paths.

### Determinism

Why an LFSR is standard, why its seed is hard-coded, and why sampling it
once per frame - title screens included - turns the player's own delay
into the seed the machine cannot provide.

## The verification rule

Every technical claim in this book traces to one of these documents through
[`research-notes.md`](research-notes.md), the verified-fact index. A claim
found in no source is either labeled an observation from testing or
removed. Nothing ships on memory.

## Next

[Appendix 16 - Cheat Sheet](appendix-16-cheat-sheet.md)

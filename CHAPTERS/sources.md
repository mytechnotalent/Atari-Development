# Sources

Every technical claim in this book traces back to one of these documents. The
files live in `ATARI Manuals & Notes/` in the project root.

---

## Citation keys

| Key | Document |
|-----|----------|
| `[Stella]` | *Stella Programmer's Guide*, Steve Wright, 1979; reconstructed 1993 |
| `[Stella 1979]` | *Stella Programmer's Guide*, original 1979-1988 scan (OCR) |
| `[TIA]` | *2600 TIA Manual (Confidential)* |
| `[TIA Notes]` | *TIA Hardware Notes*, Andrew Towers, 2003 |
| `[6502 Card]` | *6502 (65xx) Microprocessor Instant Reference Card* |
| `[Leventhal]` | *6502 Assembly Language Programming*, Lance A. Leventhal, 1979 |
| `[FSM 1983]` | *Atari 2600/2600A Field Service Manual*, 1983 |
| `[FSM 2024]` | *Atari 2600 Field Service Manual (USA)*, 2024 |
| `[Determinism]` | *The Impact of Determinism on Learning Atari 2600 Games*, Hausknecht & Stone, 2015 |
| `[Patent]` | *Atari 2600 Design Patent* |

---

## What each source gives the book

### `[Stella]` - the canonical programmer's reference

- The 262-line frame: 3 VSYNC + 37 VBLANK + 192 visible + 30 overscan.
- 228 color clocks per line, 68 HBLANK + 160 visible.
- 76 CPU cycles per line (228 / 3).
- WSYNC, the kernel concept, and the two-line update habit.
- The TIA register model: playfield, players, missiles, ball, colors, sound.
- PIA/RIOT: 128 bytes of RAM at `$80-$FF`, the timer, the I/O ports.
- Joystick bit layout at `SWCHA`, console switches at `SWCHB`.
- The address summary tables.

Used in: Preambles 1-13, Parts 1-9.

### `[Stella 1979]` - the original text

- The same material in Wright's original voice and diagrams.
- Historical framing for the "kernel" and the TV protocol.

Used in: Preambles 7-12.

### `[TIA]` - the chip manual

- The playfield register: 20 bits, PF0 4 bits, PF1 8, PF2 8.
- Normal and reflected playfield output.
- Player position counters and multiple copies.
- Horizontal motion registers and the `HMOVE` constraint.
- Vertical delay and the two-line update.
- The 15 collision latches and `CXCLR`.
- Input ports, priority encoder, color phase shifter.
- Audio: 30 kHz divided by 1-32, 4-bit control, 4-bit volume.

Used in: Preambles 4, 7; Parts 1-6.

### `[TIA Notes]` - the exact counter behavior

- The 57-count HSync counter and the 228-clock line.
- Player/missile/ball position counters at 1/4 CLK.
- The **5-pixel** offset after `RESPn`.
- `HMOVE`: 8 pixels right, 0-15 clock-stuffs left, 24-cycle constraint.
- The retrigger trick and the 6-digit score trick.

Used in: Preambles 7, 11; Part 2 (positioning), Part 4 (HUD).

### `[6502 Card]` - the instruction card

- All 56 instructions, addressing modes, bytes, and cycles.
- Flags `NV-BDIZC`.
- Decimal mode for BCD.
- The reset vector at `$FFFC`.

Used in: Preambles 2-6; every chapter that explains an instruction.

### `[Leventhal]` - the 6502 textbook

- Instruction-by-instruction semantics.
- Addressing modes with examples.
- Arithmetic, BCD, loops, tables, subroutines, interrupts.
- Programming patterns used in the game.

Used in: Preambles 2-6; Parts 1-9.

### `[FSM 1983]` / `[FSM 2024]` - the hardware

- 6507 MPU, 6532 RAM-I/O, TIA, RF modulator.
- 2600 vs 2600A revisions.
- Power, video, controllers, schematics.
- Troubleshooting and diagnostics.

Used in: Preamble 1, Preamble 4, and the hardware appendix.

### `[Determinism]` - random numbers

- LFSR pseudo-random generation.
- Seeding by sampling once per frame during title/end screens.
- Why the player's delay randomizes the first enemy.

Used in: Part 3 (random spawn), Part 7 (start gate).

### `[Patent]` - the industrial design

- The physical console and its context.

Used in: Preamble 1.

---

## Verification rule

If a chapter makes a claim that is not in one of these sources, the claim is
either marked as an observation from testing, or it is removed.

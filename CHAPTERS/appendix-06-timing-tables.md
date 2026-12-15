# Appendix 06 - Timing Tables

> **Part of:** the appendices, after [Appendix 05](appendix-05-ntsc-palette.md).
>
> **Purpose:** every timing number in the book, in one place.

## The frame

| Quantity | Value |
|----------|-------|
| Scanlines per NTSC frame | **262** |
| Color clocks per line | 228 at 3.58 MHz |
| Machine cycles per line | 76 (228 / 3) |
| Horizontal blank per line | 68 color clocks |
| Visible picture per line | 160 color clocks |

`[Stella §1.0, §3.1, §3.2]`

The game's frame:

| Region | Lines | Cycle budget | What runs |
|--------|------:|-------------:|-----------|
| VSYNC | 3 | 228 | the `VERTICAL_SYNC` macro |
| Vertical blank | 37 | 2,368 | `VerticalBlank` |
| Picture | 193 | 14,668 | `VisibleFrame` |
| Overscan | 29 | 2,204 | `UpdateGame` |
| **Total** | **262** | 19,912 | - |

The picture's 193 lines break down as 20 HUD lines, 162 play-area lines -
81 rows of two - and 11 slip lines absorbed by the frame's budget. `[Stella
§3.2, §3.3]`

## The CPU's clock

| Quantity | Value |
|----------|-------|
| CPU clock | 1.19 MHz |
| Cycles per scanline | 76 |
| Cycles per color clock | 3 |
| Cycles per frame | 19,912 |

The 6507 divides the 3.58 MHz color clock by three; every cycle is three
color clocks, so an instruction's cycle count is also a pixel count.
`[Stella §3.2]` `[FSM 1983 §1]`

## Synchronization

| Fact | Value |
|------|-------|
| `WSYNC` release | at the start of the 68-clock horizontal blank |
| Horizontal counter | counts 0-56, wraps - 57 counts at 1/4 clock |
| TIA registers per line update | the kernel's customary two-scanline cadence |

`[Stella §3.2]` `[TIA Notes, "Horizontal Sync Counter"]` `[Stella §1.0]`

## The kernel's row

| Row piece | Cycles |
|-----------|-------:|
| Band check and `WSYNC` | 5 |
| Band write (band rows) | 20 |
| The two sprite windows | up to 42 |
| Row and band countdown | 12 |
| Band load (band-change rows) | 58 |
| The second `WSYNC` | 4 |
| The register writes | 24 |
| The missile tests and loop check | up to 30 |

A quiet row fits its two scanlines; a band-change row overflows into a
third - the honest slip the frame's budget absorbs. `[6502 Card p. 1]`

## Horizontal positioning

| Fact | Value |
|------|-------|
| Reset strobe granularity | 15 color clocks |
| Fine motion range | +7 to -8 pixels, two's complement |
| Player start offset | ~5 pixels right of the reset point |
| `HMOVE` rule | must immediately follow `WSYNC` |
| HM register quiet time | 24 cycles after `HMOVE` |
| `HMOVE` displacement | 8 clocks right, then 0-15 left per object |

`[Stella §7.0, §8.0]` `[TIA Notes, "CPU Clock to Player Pixel Table"]`
`[TIA Notes, "Playing with the HMOVE registers"]`

`SetObjectXPos` turns this into a recipe: `WSYNC`, then repeated
subtracts of 15 for the coarse part, six `NOP`s that left-align the reset
stroke, a store to the reset register, then an `EOR #7` and four shifts for
the fine part and a store to the motion register. `[Stella §7.0]`

## The timer windows

| Window | Register | Count | Cycles | Lines |
|--------|----------|------:|-------:|------:|
| Blank | `TIM64T` | 37 | 2,368 | 37 |
| Overscan | `TIM64T` | 29 | 1,856 | 29 |

At 64 cycles per count, the count is the line count. At zero the counter
holds 0 for one interval, then flips to `$FF` and decrements once per
clock. `[Stella §3.1, §3.2]`

## Motion rates

| Movement | Rate |
|----------|------|
| The ship | 1 pixel per frame |
| The shot | 3 rows per frame, upward |
| The enemy | 1 pixel and 1 row per 4 frames |
| The bomb | 1 row per frame, downward |
| The explosion | 24 frames, blast frames on bit 2 |
| The respawn window | 30 frames |
| The bomb re-arm | 60 frames |
| The game-over hold | 60 frames |

`[Stella §6.3]`

## Next

[Appendix 07 - The Sprite Format](appendix-07-sprite-format.md)

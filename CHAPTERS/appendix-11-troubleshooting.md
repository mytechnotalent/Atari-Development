# Appendix 11 - Troubleshooting

> **Part of:** the appendices, after [Appendix 10](appendix-10-debugging.md).
>
> **Purpose:** the failure modes this book actually hit, and their fixes.

## The frame is 263 or 264

**Symptom:** the frame checker reports one line too many, on every frame or
on some.

**Cause:** a row of the kernel overflows its scanline. Either new work
landed between the two `WSYNC`s of a row, or the work after the second
`WSYNC` - the missile tests - grew past 76 cycles on a specific row, like
the bomb's row.

**Fix:** move the work to slack, or reorder it the way the game does. The
book hit this twice: the missile test had to move *after* the sprite
writes, and the `ldx CurENAM0 / ldy CurENAM1` pair had to move *before* the
`sta WSYNC`. Six cycles of placement is the difference between a 262 frame
and a 263 one. `[Stella §3.2]`

## The frame is 261

**Symptom:** one line short.

**Cause:** the pad loop is bigger than the slips it absorbs, or the timer
budgets moved while a pad remained. The book's pad shrank 5, to 4, to 2,
and finally vanished when the real game's 37/29 budgets arrived.

**Fix:** count the slips, count the pad, make the sum 193 picture lines.
`[Stella §3.2]`

## A sprite draws at the left edge

**Symptom:** the enemy hugs column zero.

**Cause:** the object's position was never written. The TIA starts every
object at the left edge, and a missing `SetObjectXPos` call - or a missing
variable - leaves it there.

**Fix:** position every object every frame in the vertical blank. The book
caught this when the enemy gained its `EnemyX`. `[Stella §7.0]`

## A sprite repeats down the screen

**Symptom:** the ship prints every eight rows.

**Cause:** the sprite-row counter wraps, and nothing gates it - the
Chapter 18 behavior, before the Chapter 19 window test.

**Fix:** derive the row index from the beam's position with the `SBC` and
`CMP #8` window, and blank the register outside it. `[Stella §6.3]`

## The screen rolls

**Symptom:** the picture tears and rolls.

**Cause:** the frame is not 262 lines. Every roll is a frame-length bug in
disguise.

**Fix:** measure, then apply the first two entries. `[Stella §3.2]`

## Everything is black

**Symptom:** the ROM builds, the frame is fine, the screen is dark.

**Cause:** `VBLANK` never cleared, or every color register holds zero - a
missing `sta COLUBK` path, or a blanking write that never ends.

**Fix:** trace `VBLANK` first - bit 1 of `$01` must return to zero before
the picture - then the colors. `[Stella §3.2, §4.0]`

## The sound never starts

**Symptom:** silent game, correct picture.

**Cause:** the play routine's call site is missing, or the timer is never
read by `UpdateSound`. The book caught this when a failed edit left the
`jsr PlayPlayerShotSound` out of `UpdateFire`.

**Fix:** watch the timer byte in RAM - if it never arms, the call is
missing; if it arms and never falls, the tick is missing. `[Stella
§11.0]`

## Unresolved symbols

**Symptom:** DASM reports `Unresolved Symbol List`.

**Cause:** a label renamed or removed while a reference remained - the
book's `.HudLoop` to `.VisibleFrame_HudLoop` rename left one reference
behind.

**Fix:** read the unresolved list; every entry is a reference without a
home. `[6502 Card p. 1]`

## The ROM is too large

**Symptom:** DASM reports an origin overflow past `$FFFC`.

**Cause:** data grew past the 4K cartridge window. The 84-type table alone
is 756 bytes.

**Fix:** find the fat first - duplicate tables, unused data, unshared art.
The game's own answer was twelve shapes sharing seven luminances instead of
84 separate arts. `[Stella §3.0]`

## The golden rule

Each symptom maps to a chapter of this book. The frame to the timing
chapters, the sprite to the window chapters, the sound to the sound
chapters. Troubleshooting a 2600 game is rereading the book with a bug in
hand. `[Stella §1.0]`

## Next

[Appendix 12 - The ROM Budget](appendix-12-rom-budget.md)

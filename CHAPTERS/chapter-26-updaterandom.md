# Chapter 26 - UpdateRandom

> **Before you start:** [Chapter 25 - The Enemy Position](chapter-25-the-enemy-position.md)
>
> **Goal:** build the game's random generator - an 8-bit linear-feedback
> shift register that steps once per frame.

## What you'll build

Nothing visible changes on screen. This chapter is about a RAM byte that
turns itself through 255 different states, one step per frame, forever - the
generator the enemy spawn will draw from in the next chapters. You verify it
with the debugger, not with your eyes.

The complete source is in
[`examples/ch26/SimpleInvaders.asm`](examples/ch26/SimpleInvaders.asm).

## New idea: an LFSR in eleven instructions

The 2600 has no random number hardware, so games build one from a shift
register and an XOR. The game's generator:

```asm
UpdateRandom
    lda Random
    asl
    eor Random
    asl
    eor Random
    asl
    asl
    eor Random
    asl
    rol Random
    rts
```

This is a *linear-feedback shift register*, or LFSR. Each step shifts the
byte left one bit and slides a fresh feedback bit into bit 0. The feedback
bit is the XOR of four of the old byte's bits - the *taps*:

```text
feedback = bit7 XOR bit5 XOR bit4 XOR bit3
```

The dance of `asl` and `eor` computes exactly that XOR into the carry flag,
and `rol Random` - rotate left through carry - moves the carry into bit 0
while everything else shifts left. `[6502 Card p. 1]`

## The taps, worked out

Watch how the taps accumulate. Write the byte's bits as r7 through r0. After
`lda Random`, `A` holds all eight. One `asl` plus one `eor Random` turns bit
i of `A` into `r(i-1) XOR ri` - each bit becomes the XOR of itself and its
left neighbor. A second `asl` and `eor` adds one more layer: bit i becomes
`r(i-2) XOR r(i-1) XOR ri`. Two more shifts without an XOR slide the pattern
up, and the last `eor Random` folds in the top bits again. `[6502 Card p. 1]`

At the final `asl`, bit 7 of `A` - the bit the shift is about to push into
the carry - is:

```text
r7 XOR r5 XOR r4 XOR r3
```

Bit 6 cancelled out: the folding XORs it in twice, and any bit XORed with
itself vanishes. The four surviving taps are bits 7, 5, 4, and 3.

## Why 255 states

An 8-bit byte has 256 values, and this particular tap choice visits 255 of
them before repeating - every value except zero. Run the generator from the
seed `$D4` and it returns to `$D4` exactly 255 steps later, having passed
through each nonzero byte once. `[Determinism]`

Zero is the trap. If `Random` ever holds zero, every step keeps it zero -
there are no 1 bits to shift. That is why the start-up code checks:

```asm
    lda Random
    bne .Start_SeedDone
    lda #$D4
    sta Random
.Start_SeedDone
```

## The seed story

The 6507 has no clock to read, so the seed must be hard-coded in ROM. The
game uses `$D4`, and it checks first: if `Random` already holds a nonzero
value, that value is kept. This matters on the real machine because the
console's `CLEAN_START` clears all RAM - so a cold start always plants `$D4`
- while a soft reset through the game's own path can preserve the running
state. `[Determinism]`

A hard-coded seed means the game *is* deterministic: the first enemy always
spawns the same way. The escape is time. `UpdateRandom` runs once per frame,
in the overscan, from the very first frame - and a human player's delay
before starting is not fixed. By the time the second enemy spawns, the
register has stepped through an unpredictable number of states. Randomness
arrives from the player, not the machine. `[Determinism]`

## The code

The full listing is in
[`examples/ch26/SimpleInvaders.asm`](examples/ch26/SimpleInvaders.asm). The
new pieces:

### In the variables

```asm
Random                         .byte
```

### In Start

```asm
    lda Random
    bne .Start_SeedDone
    lda #$D4
    sta Random
.Start_SeedDone
```

### In the overscan

```asm
    jsr UpdateRandom
    jsr ReadInput
    jsr UpdatePlayer
    jsr UpdateFire
    jsr UpdateShot
```

### The new routine

```asm
UpdateRandom
    lda Random
    asl
    eor Random
    asl
    eor Random
    asl
    asl
    eor Random
    asl
    rol Random
    rts
```

## Line by line

### `Random                         .byte`

One byte of RAM, `$D4` at power-up, a different value every frame after. The
enemy spawn will read it directly; the generator itself only ever touches
this one byte.

### `lda Random` / `bne .Start_SeedDone`

Look at the byte. `CLEAN_START` zeroed all RAM, so the very first run sees
zero and seeds; any later reset that kept the byte skips the seeding.

### `lda #$D4` / `sta Random`

Plant the seed. `$D4` is one of the 255 usable states, so the sequence
begins immediately.

### `.Start_SeedDone`

Both the seeded and the preserved paths land here.

### `jsr UpdateRandom` in the overscan

Step the generator first, before input and movement. One step per frame,
every frame - the constant sampling that turns human timing into
unpredictability. `[Determinism]`

### `lda Random`

Load the current state into `A`. The whole routine works in the accumulator;
the byte in RAM is only rewritten at the very end.

### `asl` / `eor Random`, three rounds

Fold the taps. Each `asl` shifts `A` left one place, pushing the top bit into
the carry; each `eor Random` XORs the shifted value with the untouched byte
in RAM. The alternating pattern is what accumulates the tap XORs. `[6502
Card p. 1]`

### the double `asl`

Two shifts in a row with no XOR between them - this pair moves the
accumulated taps up two places without folding in another copy, which is why
bit 6 cancels out of the final result.

### the last `asl`

Shift once more. The carry now holds bit 7 of `A`, the four-tap XOR - the
feedback bit.

### `rol Random`

Rotate the RAM byte left through the carry: every bit moves up one place,
and the feedback bit lands in bit 0. The generator has stepped. `[6502 Card
p. 1]`

### `rts`

Back to the overscan. Nothing reads `Random` yet - that changes with the
spawn chapter.

## Cycle ledger

The routine is fixed-cost: `lda` 3, five `asl` 10, three `eor` 9, `rol` 5,
`rts` 6 - thirty-three cycles, no branches. It runs in the overscan timer
window. The frame stays at 262 lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch26/`:

```sh
make
stella SimpleInvaders.bin
```

The picture looks exactly as it did. Open Stella's debugger, find the `Random`
label in RAM, and watch the byte change every frame.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. `Random` holds `$D4` at power-up.
3. `Random` changes every frame, never repeating within 255 steps.
4. `Random` never holds zero while the game runs.
5. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| LFSR | A shift register with XOR feedback |
| The taps | Bits 7, 5, 4, and 3 |
| Cancellation | Bit 6 folded in twice and vanished |
| The period | 255 steps, all nonzero states |
| The trap | Zero reproduces zero forever |
| The seed | `$D4`, planted only when RAM is zero |
| Per-frame sampling | Human delay becomes randomness |

## Exercises

1. Change the seed from `$D4` to `$01`. How long before the sequence
   repeats?
2. Remove the `bne .Start_SeedDone` check. What changes on a soft reset?
3. Work out by hand what `UpdateRandom` does to the value `$01`.
4. Change the third `asl` to an `eor Random`. What happens to the sequence?
5. Predict how the spawn routine will turn `Random` into an enemy position.

## Next

[Chapter 27 - The 84 Enemy Types](chapter-27-the-84-enemy-types.md)

# Preamble 17 - Missiles and the Ball

> **Before you start:** [Preamble 16 - Player Basics](preamble-16-player-basics.md)
>
> **Goal:** know the TIA's one-bit objects - the two missiles and the ball -
> and the width and color rules the game's shot and bomb follow.

## What you'll learn

Besides the players, the TIA offers three more objects, and they are
minimal: one bit each. The missiles carry the game's shot and bomb; the
ball goes unused. `[Stella §6.1, §6.2]`

There is no code to build in this preamble. Use the Chapter 22 ROM as a
reference while you read.

## The one-bit objects

| Object | Enable register | Width register | Color |
|--------|-----------------|----------------|-------|
| Missile 0 | `ENAM0` | `NUSIZ0` bits 4-5 | `COLUP0` |
| Missile 1 | `ENAM1` | `NUSIZ1` bits 4-5 | `COLUP1` |
| Ball | `ENABL` | `CTRLPF` bits 4-5 | `COLUPF` |

Writing a 1 to the enable bit draws the object for the rest of the
scanline; writing 0 turns it off. There is no pattern - the object is a
single pixel, stretched wider by its width bits. `[Stella §6.1, §6.2]`

## Width

The width bits stretch the pixel over 1, 2, 4, or 8 color clocks. The game
sets both `NUSIZ` registers to `$10` - bits 4-5 give width 2 - so its shot
and bomb are two pixels wide. A full line is 160 clocks, so even the
widest missile is a sliver. `[Stella §6.1]`

## Color by family

A missile takes its player's color: missile 0 paints in `COLUP0`, missile 1
in `COLUP1`. The gold shot and the enemy-colored bomb cost the game no
color writes - the family rule does it. `[Stella §4.0]`

## Enabling on one row

The game's shot is not a sprite; it is a row test:

```asm
    cpx ShotY
    bne .VisibleFrame_NoShot
    lda #2
    sta CurENAM0
.VisibleFrame_NoShot
```

Bit 1 is `ENAM0`'s enable bit, so the value 2 turns the missile on for
exactly the shot's row - a one-line object defined in code instead of
data. The bomb works the same way through `ENAM1`. `[Stella §6.1]`

## What the game does not use

The ball - `ENABL` - is never written. The missile-reset strobes,
`RESMP0` and `RESMP1`, are never used either: they would snap a missile to
its player's center, and the game positions the shot and bomb from their
own coordinates instead. A register map with reasons is a design document.
`[Stella §6.2, §7.0]`

## Checkpoint

You can answer, without looking:

1. Which registers enable the two missiles and the ball?
2. Which bits set the missiles' width, and what is the game's width?
3. What color is missile 1, and why?
4. Which bit of `ENAM0` is the enable, and what value does the game store?
5. Why does the game never write `RESMP0`?

## Exercises

1. Change both `NUSIZ` writes to `$20` and measure the shot's new width.
2. Which register would enable a ball, and what color would it be?
3. Why does the bomb need `ENAM1` written every row, not once per frame?
4. What would `RESMP0` do to the shot if the game used it?
5. Explain why the missile tests live after the row's second `WSYNC`.

## Next

[Preamble 18 - Horizontal Positioning](preamble-18-horizontal-positioning.md)

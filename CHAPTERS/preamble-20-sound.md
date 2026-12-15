# Preamble 20 - Sound

> **Before you start:** [Preamble 19 - Collisions](preamble-19-collisions.md)
>
> **Goal:** know the TIA's two audio circuits - the three registers that
> drive each, and how the game's four sounds are configured.

## What you'll learn

The TIA's sound is two identical, independent audio circuits, each driven
by three registers: a frequency, a timbre, and a volume. The game's whole
voice is eleven lines of assembly built on them. `[TIA p. 12, p. 13]`
`[Stella §11.0]`

There is no code to build in this preamble. Use the Chapter 34 ROM as a
reference while you read.

## The three registers

| Register | Bits | What it sets |
|----------|------|--------------|
| `AUDF0`/`AUDF1` | 5 | the frequency: a 30 kHz reference divided by 1 through 32 |
| `AUDC0`/`AUDC1` | 4 | the timbre: the noise-tone generator's feedback taps and count length |
| `AUDV0`/`AUDV1` | 4 | the volume, 0 meaning off |

`[TIA p. 12, p. 13]`

Small divisors are high pitches - the shot's 5 is the brightest note in
the game, the player explosion's 24 the lowest. The control code picks
between noise and tone qualities; the volume is how every sound ends, by
writing 0. `[TIA p. 12]`

## The game's four recipes

| Sound | Channel | `AUDC` | `AUDF` | `AUDV` | Frames |
|-------|---------|-------:|-------:|-------:|-------:|
| Shot | 0 | 12 | 5 | 10 | 6 |
| Player explosion | 0 | 8 | 24 | 12 | 18 |
| Bomb drop | 1 | 4 | 18 | 8 | 8 |
| Enemy explosion | 1 | 8 | 2 | 12 | 14 |

The channels are split by owner - the player's sounds on channel 0, the
enemy's on channel 1 - so a new event replaces its owner's old sound
automatically. `[Stella §11.0]`

## The enemy explosion's sweep

Three of the four sounds are flat: set once, count down, silence. The
enemy explosion sweeps. It declares itself with a flag:

```asm
    lda #1
    sta EnemyExpl1
```

And the sound tick then raises the frequency while the volume falls with
the timer - a dying whistle, fourteen frames long. The flag is what tells
the tick which channel-1 sound it is servicing. `[TIA p. 12]`

## The sound tick

`UpdateSound` runs once per frame in the overscan:

```text
channel 0:  dec SoundTimer; at 0, AUDV0 = 0
channel 1:  dec SoundTimer1
            if EnemyExpl1:  inc Sound1Freq -> AUDF1, AUDV1 = SoundTimer1
            at 0: AUDV1 = 0, EnemyExpl1 = 0
```

The timers are the sounds' lengths; the tick is their clock. `[Stella
§11.0]`

## Checkpoint

You can answer, without looking:

1. Which three registers drive one audio circuit?
2. What does a small `AUDF` value mean, and what does `AUDV` 0 mean?
3. Which channel does the enemy's explosion use, and why?
4. What does `EnemyExpl1` declare?
5. Where does `UpdateSound` run?

## Exercises

1. Design a fifth sound: pick a channel, a timbre, a pitch, a volume, and
   a length.
2. What would the bomb sound like with `AUDF1` set to 2?
3. Why is the player explosion's volume higher than the shot's?
4. Trace the sweep: what is `Sound1Freq` after seven frames?
5. What happens if two channel-0 sounds are started on one frame?

## Next

[Preamble 21 - Input](preamble-21-input.md)

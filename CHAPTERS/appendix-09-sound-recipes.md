# Appendix 09 - Sound Recipes

> **Part of:** the appendices, after [Appendix 08](appendix-08-playfield-format.md).
>
> **Purpose:** the four sounds, their registers, and how to cook new ones.

## The four recipes

| Sound | Channel | `AUDC` | `AUDF` | `AUDV` | Frames | Shape |
|-------|---------|-------:|-------:|-------:|-------:|-------|
| Shot | 0 | 12 | 5 | 10 | 6 | flat chirp |
| Player explosion | 0 | 8 | 24 | 12 | 18 | flat roar |
| Bomb drop | 1 | 4 | 18 | 8 | 8 | flat thump |
| Enemy explosion | 1 | 8 | 2 | 12 | 14 | rising sweep |

`[TIA p. 12]`

Three of the four are flat: the registers are set once, and `UpdateSound`
only counts the timer down before silencing the channel. The enemy
explosion sweeps - `EnemyExpl1` flags it, and the tick raises `Sound1Freq`
into `AUDF1` each frame while `AUDV1` tracks the falling timer. `[TIA
p. 12]`

## The registers

| Register | Meaning | Game's range |
|----------|---------|--------------|
| `AUDF` | 30 kHz / divisor, 1-32 | 2 through 24 |
| `AUDC` | noise-tone taps and count length | 4, 8, 12 |
| `AUDV` | volume, 0 = off | 8, 10, 12 |

`[TIA p. 12, p. 13]`

Small `AUDF` is high pitch. The shot's 5 is the brightest note in the game;
the player explosion's 24 is the lowest. `AUDC` picks the timbre - 12 for
the shot's buzz, 8 for the explosions' noise, 4 for the bomb's soft tone.
`[TIA p. 12]`

## The clockwork

`UpdateSound` runs once per frame, at the end of `UpdateGame`:

```text
channel 0:  dec SoundTimer; at 0, AUDV0 = 0
channel 1:  dec SoundTimer1
            if EnemyExpl1:  inc Sound1Freq -> AUDF1, AUDV1 = SoundTimer1
            at 0: AUDV1 = 0, EnemyExpl1 = 0
```

Every sound declares its length in a timer byte, and the tick does the
rest. Two sounds on one channel simply replace each other - a new event
cuts the old one short, which is the game's rule. `[Stella §11.0]`

## Channel etiquette

| Channel | Owner | Sounds |
|---------|-------|--------|
| 0 | the player | shot, explosion |
| 1 | the enemy | bomb, explosion |

The split is by owner, not by type - each circuit is one fighter's voice.
And every channel-1 sound must set or clear `EnemyExpl1`, because the tick
cannot tell a thump from a sweep without the flag. `[Stella §11.0]`

## Cooking a new sound

1. Pick a channel by owner.
2. Set `AUDC`, `AUDF`, `AUDV` for the character.
3. Store the length in `SoundTimer` or `SoundTimer1`.
4. Declare `EnemyExpl1` - 0 for flat, 1 for sweep.
5. Call the routine from the event.

Six instructions and a timer byte. The tick already knows what to do with
it. `[Stella §11.0]`

## Next

[Appendix 10 - Debugging](appendix-10-debugging.md)

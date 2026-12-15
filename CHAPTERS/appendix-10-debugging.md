# Appendix 10 - Debugging

> **Part of:** the appendices, after [Appendix 09](appendix-09-sound-recipes.md).
>
> **Purpose:** the tools and habits used to find faults in a 2600 game.

## The first instrument: the frame counter

Most 2600 bugs announce themselves as a wrong frame length. Stella's
debugger counts frames for you: run the ROM, open the debugger, and the
status line reports the scanline count of every frame. A steady 262 is the
first green light. Anything else - 261, 263, a mix - means a timing fault,
and the chapter cycle ledgers are the place to start counting. `[Stella
§3.2]`

Every chapter's checkpoint was verified the same way: build the ROM, run
it, and read the frame count. The measurement is the book's standard of
done because it is the television's own standard. `[Stella §3.3]`

## Stella's debugger

Stella ships a debugger. The four commands that matter most:

| Command | What it does |
|---------|--------------|
| `break label` | break when the program counter reaches a routine |
| `watch label` | break when a variable changes |
| `dump` | the RAM, the registers, the TIA state |
| `step` | one instruction at a time |

Watch the game's state bytes - `GameState`, `EnemyExpl`, `JetExpl`,
`ShotY`, `BombY`, `Random` - and the game tells its own story: a stuck
explosion is a timer that never decrements; a silent shot is a `SoundTimer`
that never arms. `[6502 Card p. 1]`

## The symbol file

DASM exports every label:

```sh
dasm SimpleInvaders.asm -f3 -sSimpleInvaders.sym -oSimpleInvaders.bin
```

Each line is a name and an address. The harness reads the file to reach
variables by name, and the debugger's labels come from the same place. A
name for everything is the 2600 programmer's first luxury. `[6502 Card
p. 1]`

## Reading a variable mid-game

The harness reaches any variable through the symbol table:

```python
mem.ram[sym['Lives']-0x80]
```

And sets it:

```python
mem.ram[sym['Lives']-0x80] = 1
```

Driving the game by poking its state - one life, a held joystick, a forced
button - turns a rare bug into a reproducible one. The book's verifications
did exactly this to catch a bomb hit, a game over, and a restart in a few
hundred frames instead of a few minutes of play. `[6502 Card p. 1]`

## The printout habit

When the behavior is mysterious, print the state every frame:

```python
print(rd('EnemyY'), rd('EnemyExpl'), rd('EnemyCount'))
```

Ten lines of state at the failure beat ten minutes of guessing. The game
has no secrets - every byte is reachable, every register is named, and the
frame count never lies. `[Stella §3.0]`

## The book's verification loop

Every chapter example followed one loop:

1. `make` - the ROM assembles.
2. The harness - the frame measures 262.
3. The state poke - the new behavior happens.
4. `verify.sh` - every example still builds.

The loop catches regressions the moment a chapter touches shared code. Run
it after every change. `[6502 Card p. 1]`

## Next

[Appendix 11 - Troubleshooting](appendix-11-troubleshooting.md)

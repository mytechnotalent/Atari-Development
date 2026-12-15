# Appendix 04 - The RIOT Register Map

> **Part of:** the appendices, after [Appendix 03](appendix-03-tia-register-map.md).
>
> **Purpose:** the 6532's 128 bytes of RAM, its interval timer, and its
> switch ports - the console's other chip.

## The chip

The 2600 carries three chips: the 6507 microprocessor, the 6532 RAM-I/O
Timer (RIOT), and the TIA. The RIOT provides the only 128 bytes of RAM in
the machine, a programmable interval timer, and the ports that read the
console switches. `[FSM 1983 §1]` `[Stella §3.0]`

## RAM: `$80-$FF`

| Region | Use in the game |
|--------|-----------------|
| `$80-$F4` | the variables - HUD tables, kernel state, object state, game state |
| `$F5-$FF` | the stack, growing down from `$FF` |

The variables grow up from `$80`; the stack grows down from `$FF`. The
game's deepest call chain is five `JSR`s - ten stack bytes - which never
reaches the top variable. `[Stella §3.0]`

The variable layout itself, in the game's order:

| Addresses | Variables |
|-----------|-----------|
| `$80-$8F` | `Score`, `ScoreHi`, `Lives`, the digit offsets, `DigitColor` |
| `$90-$AF` | the HUD tables: `HudPF0`, `HudLPF1`, `HudRPF1`, `HudColorRows` |
| `$B0-$C5` | the kernel state: `Row`, bands, `PfPtr`, the `Cur` registers |
| `$C6-$D9` | the objects: positions, pointers, timers, types |
| `$DA-$F4` | the game state: `Temp`, `Random`, states, input, sound, background |

`[Stella §3.0]`

## The interval timer

| Register | Address | Interval |
|----------|---------|----------|
| `TIM1T` | `$294` | 1 cycle per count |
| `TIM8T` | `$295` | 8 cycles per count |
| `TIM64T` | `$296` | 64 cycles per count |
| `T1024T` | `$297` | 1024 cycles per count |
| `INTIM` | `$284` | the read-back |

The game writes `TIM64T`: one count per 64 cycles, so a count of 29 spans
2,204 cycles - the overscan's window. Writing the register starts the
countdown immediately; reading `INTIM` reports what is left. `[Stella
§3.1]`

At zero the counter holds 0 for one interval, then flips to `$FF` and
decrements once per clock. The `TIMER_WAIT` macro polls until it sees zero -
the flip to `$FF` never tricks it, because the wait checks for equality
with zero, not for the end of a range. `[Stella §3.2]`

The game's two timer windows:

| Region | Count | Cycles |
|--------|------:|-------:|
| Vertical blank | 37 | 2,368 |
| Overscan | 29 | 1,856 |

`[Stella §3.2]`

## The switch ports

| Register | Address | Reads |
|----------|---------|-------|
| `SWCHA` | `$280` | both joysticks |
| `SWACNT` | `$281` | the joystick port direction (write) |
| `SWCHB` | `$282` | the console switches |
| `SWBCNT` | `$283` | the console port direction (write) |

The game reads `SWCHA` for the joysticks - `0` means a switch is closed -
and `SWCHB` for the reset switch, which `lsr SWCHB` polls every frame: bit
0 of `SWCHB` is the reset switch, `lsr` moves it into the carry, and the
reset branch jumps back to `Start` when carry is clear. `[Stella §5.3,
§4.1]`

## The RIOT's role in the game

Three jobs, all small: hold the variables, clock the blank and the overscan,
and report the switches. Everything else is the TIA and the 6507 - which is
why the game can be read in terms of those two chips alone, with the RIOT
as the quiet infrastructure between them. `[FSM 1983 §1]`

## Next

[Appendix 05 - The NTSC Palette](appendix-05-ntsc-palette.md)

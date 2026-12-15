# Chapter 27 - The 84 Enemy Types

> **Before you start:** [Chapter 26 - UpdateRandom](chapter-26-updaterandom.md)
>
> **Goal:** replace the single enemy sprite with the game's table of 84
> enemy types and select one by its index.

## What you'll build

The enemy looks the same, but its color now comes from a table of 84
records - the game's full enemy set. A new variable, `EnemyType`, picks the
record, and `SelectSprites` converts the index into an address with
shift-and-add arithmetic. The ship you see is type 0: dark gray.

The complete source is in
[`examples/ch27/SimpleInvaders.asm`](examples/ch27/SimpleInvaders.asm).

## New idea: 84 records of nine bytes

Since Chapter 21 every sprite has been nine bytes: eight art rows, then a
color byte. The game applies that format 84 times:

```asm
ENEMY_TYPES                    EQU 84
```

`EnemyShip0` through `EnemyShip83` sit back to back in ROM, nine bytes each,
756 bytes in all. The kernel's pointer arithmetic needs no gaps: the type
index, times nine, plus the base address, is the record. `[6502 Card p. 1]`

The 84 types are twelve ship shapes in seven luminances each:

| Hue | Shape | Luminances |
|-----|-------|------------|
| 0 | gray ship | 2, 4, 6, 8, 10, 12, 14 |
| 2 through 12 | eleven more shapes | the same seven |

The colors are the even codes from `$02` to `$CE`. The TIA's 128 colors are
16 hues by 8 luminances with bit 0 ignored, so the even codes are exactly the
usable ones. `[TIA p. 11]`

Three restrictions shape the set:

1. **No hue 1.** Hue 1 is gold - the player's own color. An enemy in the
   player's hue would read as friendly, so the enemy set skips it entirely.
2. **No hues 13 through 15.** The last three hues are left unused.
3. **No luminance 0.** Luminance 0 is so dark it barely shows; the table
   starts at 2.

`[TIA p. 11]` `[Stella §4.0]`

## The code

The full listing - all 84 records - is in
[`examples/ch27/SimpleInvaders.asm`](examples/ch27/SimpleInvaders.asm). Here
is the shape of it:

### In the constants

```asm
ENEMY_TYPES                    EQU 84
```

### In the variables

```asm
EnemyType                      .byte
```

### In Start

```asm
    lda #0
    sta EnemyType
```

### In SelectSprites, replacing the fixed pointer

```asm
.SelectSprites_EnemyNormal
    lda #0
    sta EnemyGfxPtr+1
    lda EnemyType
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
    asl
    rol EnemyGfxPtr+1
    sta EnemyGfxPtr
    lda EnemyGfxPtr
    clc
    adc EnemyType
    sta EnemyGfxPtr
    lda EnemyGfxPtr+1
    adc #0
    sta EnemyGfxPtr+1
    lda EnemyGfxPtr
    clc
    adc #<EnemyShip0
    sta EnemyGfxPtr
    lda EnemyGfxPtr+1
    adc #>EnemyShip0
    sta EnemyGfxPtr+1
```

### In DATA, the first and last records

```asm
EnemyShip0
    .byte %00100100
    .byte %01111110
    .byte %11111111
    .byte %11011011
    .byte %11111111
    .byte %01111110
    .byte %00100100
    .byte %01000010
    .byte $02
```

```asm
EnemyShip83
    .byte %10000001
    .byte %01000010
    .byte %00111100
    .byte %00011000
    .byte %00011000
    .byte %00111100
    .byte %01000010
    .byte %10000001
    .byte $CE
```

## Line by line

### `ENEMY_TYPES                    EQU 84`

The size of the set. Later, the spawn routine keeps its chosen index below
this number with repeated subtracts.

### `EnemyType                      .byte`

The current type, 0 through 83. Zero at start-up; the spawn routine will
change it.

### `lda #0` / `sta EnemyType`

Start with type 0 - the gray ship, hue 0, luminance 2.

### `lda #0` / `sta EnemyGfxPtr+1`

Clear the high byte of the working pointer. The multiplication that follows
will fill it.

### `lda EnemyType`

Load the index. The next six instructions multiply it by eight.

### `asl` / `rol EnemyGfxPtr+1`, three times

Shift-and-add. Each `asl` doubles `A` and pushes its top bit into the carry;
each `rol` rotates that bit into the pointer's high byte. Three rounds shift
the eight-bit index left three places - multiplied by eight - with the
overflow landing in the high byte. `[6502 Card p. 1]`

### `sta EnemyGfxPtr`

The low byte of `EnemyType * 8`.

### `lda EnemyGfxPtr` / `clc` / `adc EnemyType` / `sta EnemyGfxPtr` / `lda EnemyGfxPtr+1` / `adc #0` / `sta EnemyGfxPtr+1`

Add the index once more: eight times plus one is nine. The `adc #0` carries
any overflow from the low byte into the high byte - a sixteen-bit add. The
pointer now holds `EnemyType * 9`. `[6502 Card p. 1]`

### `adc #<EnemyShip0` / `sta EnemyGfxPtr` / `adc #>EnemyShip0` / `sta EnemyGfxPtr+1`

Add the base address of the table, low byte first, then high byte with carry.
The pointer is now `EnemyShip0 + EnemyType * 9` - the chosen record's first
byte. The color read that follows, `ldy #8` and `lda (EnemyGfxPtr),Y`, picks
up the record's ninth byte, exactly as in Chapter 21.

### `EnemyShip0` through `EnemyShip83`

The table. Each record is eight art rows and a color. Type 0 is the familiar
ship in `$02`; type 83 is the diamond shape in `$CE` - green, luminance 14.
Twelve shapes and seven luminances divide the 84 records evenly.

## Why the index arithmetic lives in SelectSprites

The kernel has no idea there are 84 types. It reads `(EnemyGfxPtr),Y` on
every row of the enemy's window, exactly as it has since Chapter 20. The
arithmetic that turns `EnemyType` into the right pointer runs once per frame
in the vertical blank, inside the timer window, where its forty-odd cycles
are free. The kernel's contract - a pointer to nine bytes - never changed.
`[Stella §3.2]`

## Reused lines

The frame skeleton, the kernel, `UpdateRandom`, `ReadInput`, `UpdatePlayer`,
`UpdateFire`, `UpdateShot`, `SetObjectXPos`, `BuildPlayfield`, `PrepareHud`,
and the rest of `SelectSprites` are unchanged from Chapter 26. The full
listing is in
[`examples/ch27/SimpleInvaders.asm`](examples/ch27/SimpleInvaders.asm).

## Cycle ledger

The new arithmetic costs about 45 cycles in `SelectSprites` - all inside the
vertical blank's timer window, none in the kernel. The frame stays at 262
lines. `[6502 Card p. 1]`

## Build and run

From `examples/ch27/`:

```sh
make
stella SimpleInvaders.bin
```

The enemy is the same ship, now dark gray - type 0's record. In Stella's
debugger, set `EnemyType` to 83 and watch the enemy turn bright green and
change shape.

## Checkpoint

1. `make` produces a 4096-byte ROM with no errors.
2. The enemy shows type 0: the ship shape, color `$02`.
3. `EnemyType` 83 selects the diamond shape, color `$CE`.
4. The frame is still **262 scanlines**.

## What you learned

| Concept | What you did |
|---------|--------------|
| The type table | 84 records of 8 art rows plus color |
| The 9-byte stride | `EnemyShip0 + EnemyType * 9` |
| Shift-and-add | `asl`/`rol` three rounds, then one `adc` |
| The even codes | Bit 0 of every color is zero |
| No gold | Hue 1 belongs to the player |
| Pointer contract | The kernel never changes |

## Exercises

1. In the debugger, step `EnemyType` from 0 to 13. What changes every seven
   steps?
2. Add a type 84 by hand and run. What happens, and why does the spawn
   routine's subtract loop matter?
3. Change type 0's color to `$1E`. Why does the game's design avoid this?
4. Rewrite the multiply in four instructions using only `asl` and `rol`.
   Compare the cycle counts.
5. Predict what the spawn chapter must do with `Random` and `ENEMY_TYPES`.

## Next

[Chapter 28 - SpawnEnemy](chapter-28-spawnenemy.md)

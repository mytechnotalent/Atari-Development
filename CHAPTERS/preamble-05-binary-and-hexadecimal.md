# Preamble 5 - Binary and Hexadecimal

> **Before you start:** [Preamble 4 - The TIA](preamble-04-the-tia.md)
>
> **Goal:** read and write bits, bytes, binary, and hexadecimal fluently -
> the 2600's only two languages for numbers.

## What you'll learn

The 6507 knows nothing but bits. Everything this book writes - colors,
patterns, positions, masks - is expressed as groups of bits, and the
convenient shorthand for a group of eight is hexadecimal. This preamble
builds that fluency from zero. `[Leventhal Ch. 1]`

There is no code to build in this preamble. Use the Chapter 1 ROM as a
reference while you read.

## Bits and bytes

A bit is one switch: 0 or 1. The 6502's registers, memory cells, and data
bus are all eight bits wide, and a group of eight bits is a byte:

```text
D7 D6 D5 D4 D3 D2 D1 D0
 1  0  0  0  0  1  0  0
```

The bits are numbered from the right: bit 0 is the least significant, bit 7
the most. The byte above is the value 132, because each bit is a power of
two - bit 2 worth 4 and bit 7 worth 128, and 4 + 128 = 132. `[Leventhal
Ch. 1]`

Every number in the machine is eight bits, so the machine's arithmetic
wraps: 255 + 1 is 0, 0 - 1 is 255. The book leans on this wrap constantly -
it is the reason a hidden object's row is `$FF` and the reason the row
counters can count down through zero and back. `[6502 Card p. 1]`

## Binary literals in DASM

The book writes bits with `%`:

```asm
    lda #%00000011
```

DASM translates the `%` literal to the value 3. The leading zeros are not
required, but the book keeps all eight positions so each bit's meaning is
visible - a mask is documentation when every position is written out.
`[Leventhal Ch. 1]`

## Hexadecimal

Eight binary digits are hard to read. Hexadecimal groups them four at a
time: each group of four bits is one hex digit, 0 through F:

```text
binary  0000 0001 0010 0011 0100 0101 0110 0111
hex        0    1    2    3    4    5    6    7

binary  1000 1001 1010 1011 1100 1101 1110 1111
hex        8    9    A    B    C    D    E    F
```

`[Leventhal Ch. 1]`

A byte is two hex digits. `%10000100` is `$84`. The `$` prefix marks a hex
literal in DASM, the same way `%` marks binary:

```asm
    lda #$84
```

Two conversions matter every day in this book:

- **Hex to bits:** each digit is four bits. `$C8` is `%11001000`.
- **Bits to hex:** group four at a time. `%11110000` is `$F0`.

The 6502 reference card lists both forms side by side for a reason.
`[6502 Card p. 1]`

## The byte as a bundle of fields

The machine does not care, but the programmer sees a byte as several
smaller fields packed together. A TIA color byte is the classic case:

```text
$1E = %00011110
      hue 0001, luminance 111, bit 0 ignored
```

The high four bits choose the hue, the next three the luminance, and bit 0
is discarded - 16 hues times 8 luminances, the 128-color palette. `[TIA
p. 11]`

Fields are extracted and built with the logic instructions the next
preambles cover: `AND` pulls a field out, `ORA` merges a field in, and the
shifts move fields between positions. `[6502 Card p. 1]`

## Two's complement

Negative numbers in the 6502 are two's complement: flip every bit, then add
one. `%00000001` is 1, so -1 is `%11111111` - flip to `%11111110`, add one.
`[Leventhal pp. 1-8-1-10]`

Two facts follow:

- Bit 7 is the sign bit: `$80` and above are negative, `$7F` and below are
  not.
- Negation is `eor #$FF` followed by `adc #1` - a two-instruction idiom the
  game uses for direction bounces and absolute distances.

The horizontal motion registers use two's complement directly: +7 through
-8 in a four-bit field. `[Stella §8.0]`

## Arithmetic with a limit

The 6502 has no multiply or divide. Multiplication by small constants is
shifts and adds - the enemy-type arithmetic multiplies by nine as
eight-plus-one - and division by constants is shifts or repeated
subtraction, the way `SetObjectXPos` divides a position by 15. Knowing the
byte's powers of two is what makes those tricks legible. `[6502 Card
p. 1]`

## Checkpoint

You can answer, without looking:

1. What is `%10100000` in hex? What is `$2E` in binary?
2. Which bits of `$84` are set?
3. What is the two's complement of `%00000101`?
4. Which nibble of a color byte holds the hue?
5. Why does the book write masks with all eight bit positions?

## Exercises

1. Convert `$FF`, `$F0`, `$0F`, and `$1E` to binary and back.
2. Work out -3 in two's complement, then add 3 and show the sum is zero.
3. The color `$46` - name its hue and luminance in binary.
4. Which bit pattern would a joystick report if right is pressed? (Hint:
   pressed is 0.)
5. Add one to `$FF` on paper, keeping eight bits. What is the result?

## Next

[Preamble 6 - The Memory Map](preamble-06-the-memory-map.md)

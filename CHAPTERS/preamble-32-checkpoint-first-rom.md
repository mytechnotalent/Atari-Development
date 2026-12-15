# Preamble 32 - Checkpoint: First ROM

> **Before you start:** [Preamble 31 - The Build](preamble-31-the-build.md)
>
> **Goal:** prove the foundations in one act - build the book's first ROM
> and confirm it is a complete, 262-line frame.

## What you'll do

The preambles end the way the book began: with a working ROM. This
checkpoint assembles the complete minimal frame from
[`examples/ch01/`](examples/ch01/) - the same 262-line skeleton the whole
game will be built on. `[Stella §3.3]`

## Build it

```sh
cd examples/ch01
make
```

The result is `SimpleInvaders.bin` - 4,096 bytes, the first complete
cartridge of the book. `[Stella §3.0]`

## Run it

```sh
stella SimpleInvaders.bin
```

A full screen of color - the frame's proof. The 6507 is syncing, blanking,
drawing 192 lines, and overscanning, sixty times a second. `[Stella §3.3]`

## Prove the frame

The book's standard of done is arithmetic, not opinion. The harness
measures the frame:

```text
frames: [262.0]
```

Forty frames, every one 262.0 lines - the sync edges exactly 19,912
cycles apart. That number is the checkpoint every later chapter must keep
passing. `[Stella §3.2]`

## What you now know

The preambles' thirty-two stops, in one breath: the 6507's registers and
flags, the RIOT's RAM and timer, the TIA's objects and colors, the memory
map, the television's arithmetic, DASM's grammar, the template, the frame
loop, `WSYNC`, the kernel, the emulator, and the build. Every fact from
here on is a chapter of that foundation being spent. `[Stella §1.0]`

## Checkpoint

You can answer, without looking:

1. Why is the ROM exactly 4,096 bytes?
2. Where in the frame does the visible loop run?
3. Which two registers does the frame's timing depend on?
4. What would a 261-line frame do on a real television?
5. Which preamble explained each of the Chapter 1 ROM's lines?

## Exercises

1. Change the ROM's color and rebuild - the first edit of the book.
2. Move the visible loop's `WSYNC` and describe the new picture.
3. Change `TIMER_SETUP 36` to 37 and measure the frame again.
4. In Stella's debugger, watch the program counter cross `NextFrame`.
5. List, in order, the preambles you would assign to each line of the
   Chapter 1 source.

## Next

[Chapter 1 - Your First ROM](chapter-01-first-rom.md)

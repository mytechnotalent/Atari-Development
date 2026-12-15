# Preamble 0 - Setup

> **Before you start:** nothing. This is the first chapter.
>
> **Goal:** install DASM, Stella, and Make, then build and run your first
> Atari 2600 ROM.

## What you'll build

You will build the Chapter 1 ROM and see a solid blue screen in Stella. That
proves the toolchain works before you write a single line of your own.

## The tools

The Atari 2600 has no operating system and no built-in assembler. You need three
pieces of software:

| Tool | What it does |
|------|--------------|
| **DASM** | Assembles 6502 source into a 4K ROM image |
| **Stella** | Emulates the console so you can run and debug the ROM |
| **Make** | Runs the build commands from a `Makefile` |

A text editor is also useful. VS Code is recommended, but any editor works.

## macOS

Install the tools with Homebrew:

```sh
brew install dasm
brew install --cask stella
```

If Homebrew does not have a DASM formula on your machine, build it from source:

```sh
git clone https://github.com/dasm-assembler/dasm.git
cd dasm
make
sudo make install
```

Verify:

```sh
dasm
make --version
```

`dasm` with no arguments prints its usage. `make --version` prints the GNU Make
version.

Open Stella once from Applications so macOS finishes registering it.

## Linux

Use your distribution's package manager, or build DASM from source as above.
Stella is usually available as `stella`.

## Windows

Use WSL2 and follow the Linux instructions. Stella also has a native Windows
build if you prefer.

## The repository

The book lives in `CHAPTERS/`. Every chapter has a complete, buildable ROM in
`examples/`:

```
CHAPTERS/
├── README.md
├── 6502-syllabus.md
├── preamble-00-setup.md
├── preamble-01-what-is-a-2600.md
├── chapter-01-first-rom.md
├── chapter-02-the-frame.md
├── examples/
│   ├── ch01/
│   │   ├── SimpleInvaders.asm
│   │   ├── Makefile
│   │   ├── macro.h
│   │   └── vcs.h
│   └── ch02/
├── final-game/
└── verify.sh
```

Each `examples/chNN/` folder is self-contained. You can copy it anywhere and
build it.

## Build the first ROM

```sh
cd CHAPTERS/examples/ch01
make
stella SimpleInvaders.bin
```

`make` runs:

```sh
dasm SimpleInvaders.asm -f3 -v0 -oSimpleInvaders.bin
```

- `-f3` selects the raw 4K ROM output format.
- `-v0` suppresses the verbose listing.
- `-o` names the output file.

You should get a 4096-byte `SimpleInvaders.bin`. Stella should show a blue
screen.

## Build every example

From `CHAPTERS/`:

```sh
./verify.sh
```

This walks every `examples/chNN/` folder, runs `make clean`, and rebuilds the
ROM. If any chapter is broken, the script stops.

## Troubleshooting

**`dasm: command not found`** - Homebrew did not link it, or the source build
did not install it. Run `brew link dasm` or check `/usr/local/bin`.

**Stella opens but the screen is black** - the ROM may be the wrong size, or the
reset vector may be wrong. Check that `SimpleInvaders.bin` is exactly 4096
bytes.

**`make: *** No rule to make target`** - you are in the wrong directory. `cd`
into the chapter folder that contains the `Makefile`.

**The picture rolls or tears** - the frame is not 262 lines. This is a timing
bug; later chapters show how to verify it in Stella.

## Checkpoint

Before moving on:

1. `dasm` prints its usage.
2. `stella` opens.
3. `make` in `examples/ch01` produces a 4096-byte ROM.
4. Stella shows a blue screen.

## Next

[Preamble 1 - What Is an Atari 2600?](preamble-01-what-is-a-2600.md)

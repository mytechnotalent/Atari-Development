# =============================================================
# FILE: Makefile
#
# DESCRIPTION:
# Build the SimpleInvaders ROM with DASM.
#
# BRIEF:
# Builds the 4K ROM image used by the book.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 1, 2026
# UPDATE DATE: December 14, 2026
# =============================================================

# Assembler and ROM image
DASM := dasm
ROM := SimpleInvaders.bin
ASM := SimpleInvaders.asm

# Header dependencies
HEADERS := vcs.h macro.h

# Phony targets
.PHONY: all clean run

# Default target
all: $(ROM)

# ROM rule
$(ROM): $(ASM) $(HEADERS)
	$(DASM) $(ASM) -f3 -v0 -o$(ROM)

# Run target
run: $(ROM)
	stella $(ROM)

# Clean target
clean:
	rm -f $(ROM)

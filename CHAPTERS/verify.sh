#!/bin/bash

#
# FILE: verify.sh
#
# DESCRIPTION:
# Build verification script for Atari Development.
#
# BRIEF:
# Rebuilds every example ROM in the book with DASM and reports success
# or failure. Each example is self-contained: it carries its own
# Makefile, macro.h, and vcs.h, so the script simply walks the
# examples directory and runs make in every chapter folder. The script
# stops at the first failed build so the failing chapter is obvious.
#
# REQUIREMENTS:
#   dasm      The 6502 assembler.
#   make      The build tool.
#
# Examples:
#   ./verify.sh
#
# Exit status: 0 = every example ROM built. 1 = at least one build failed.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 14, 2026
# UPDATE DATE: December 15, 2026
#

# Exit on any error
set -euo pipefail

# Change to the script directory
cd "$(dirname "$0")"

# Build every example ROM
for d in examples/ch*/; do
    name=${d%/}
    echo "== $name/"
    ( cd "$name" && make >/dev/null )
done

# Report success
echo "All example ROMs built."

@echo off
REM ==============================================================================
REM FILE: verify.bat
REM
REM DESCRIPTION:
REM Build verification script for Atari Development.
REM
REM BRIEF:
REM Rebuilds every example ROM in the book with DASM and reports success
REM or failure. Each example is self-contained: it carries its own
REM Makefile, macro.h, and vcs.h, so the script simply walks the
REM examples directory and runs make in every chapter folder.
REM
REM AUTHOR: Kevin Thomas
REM CREATION DATE: December 14, 2026
REM UPDATE DATE: December 15, 2026
REM ==============================================================================

REM Change to the script directory
cd /d "%~dp0"

REM Build every example ROM
for /d %%d in (examples\ch*) do (
    echo == %%d
    pushd %%d
    make >nul
    if errorlevel 1 goto error
    popd
)

REM Report success
echo All example ROMs built.
goto end

REM Error handling
:error
echo.
echo BUILD FAILED!
echo.
exit /b 1

:end

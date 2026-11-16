@echo off
rem Run in a cmd terminal: tools\env.cmd
rem Puts the portable Node.js (installed by tools\setup.ps1) first in this terminal's PATH.
if not exist "%LOCALAPPDATA%\slides-toolchain\node\node.exe" (
  echo No portable Node.js found: run setup.cmd first
  exit /b 1
)
set "PATH=%LOCALAPPDATA%\slides-toolchain\node;%PATH%"
node --version

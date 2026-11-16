@echo off
rem One-time local setup (once per machine): portable Node.js + repository dependencies.
rem Extra arguments are passed to tools\setup.ps1, e.g.: setup.cmd -Force
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1" %*
if errorlevel 1 pause

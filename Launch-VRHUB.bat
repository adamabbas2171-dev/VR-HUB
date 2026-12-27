
@echo off
title VR HUB Ultimate
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0VR-HUB.ps1"
pause

@echo off
chcp 65001 >nul
powershell.exe -NoLogo -NoProfile -File "%~dp0Welcome.ps1" -Shell CMD
prompt $E[36m   ~$_$E[96m❯$E[0m$S

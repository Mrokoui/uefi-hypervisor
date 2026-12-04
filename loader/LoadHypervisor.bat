@echo off
rem ============================================================
rem  LoadHypervisor.bat  --  "odpal gdy chce"
rem  Dwuklik = komputer RAZ zabootuje z MiniVisorem (Windows wejdzie pod nim),
rem  a kolejny normalny restart bedzie juz czysty.
rem  Wymaga wczesniejszego jednorazowego setupu (Setup-Loader.ps1 + README).
rem ============================================================
>nul 2>&1 net session || (
  echo Wymagane uprawnienia administratora - podnosze...
  powershell -NoProfile -Command "Start-Process -Verb RunAs -FilePath '%~f0'"
  goto :eof
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LoadHypervisor.ps1"

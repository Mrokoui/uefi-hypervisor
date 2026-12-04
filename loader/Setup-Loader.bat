@echo off
rem Jednorazowy setup launchera. Dwuklik - podniesie uprawnienia admina.
>nul 2>&1 net session || (
  powershell -NoProfile -Command "Start-Process -Verb RunAs -FilePath '%~f0'"
  goto :eof
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-Loader.ps1"

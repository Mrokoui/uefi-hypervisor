@echo off
rem ============================================================
rem  Update-ESP.bat  --  wgrywa aktualny MiniVisorDxe.efi, Shell.efi
rem  i startup.nsh na partycje ESP (\EFI\MiniVisor) i sprawdza hashe.
rem  Uzyj po kazdym rebuild.bat, przed LoadHypervisor.bat.
rem ============================================================
>nul 2>&1 net session || (
  echo Wymagane uprawnienia administratora - podnosze...
  powershell -NoProfile -Command "Start-Process -Verb RunAs -FilePath '%~f0'"
  goto :eof
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Update-ESP.ps1"

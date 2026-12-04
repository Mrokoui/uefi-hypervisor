# startup.nsh
# Shell UEFI uruchamia ten plik automatycznie przy starcie z wpisu "MiniVisor Loader".
# Shell startuje BEZ biezacego katalogu (prompt "Shell>"), wiec sciezki musza byc pelne
# (fsN:\...). Skrypt sam szuka partycji z MiniVisorem na fs0..fs15, laduje go
# i startuje Windows z tej samej partycji (ESP).
# Po "load" jest 3 s pauzy, zeby dalo sie przeczytac wynik (Success / blad).
@echo -off
echo.
echo ================================
echo   MiniVisor loader
echo ================================
for %i in 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
  if exist fs%i:\EFI\MiniVisor\MiniVisorDxe.efi then
    fs%i:
    echo Ladowanie hypervisora z fs%i:\EFI\MiniVisor ...
    load fs%i:\EFI\MiniVisor\MiniVisorDxe.efi
    stall 3000000
    echo Start Windows...
    fs%i:\EFI\Microsoft\Boot\bootmgfw.efi
  endif
endfor
echo BLAD: nie znaleziono MiniVisorDxe.efi albo Windows nie wystartowal.
echo Wpisz exit, aby wrocic do firmware - nastepny wpis to Windows Boot Manager.

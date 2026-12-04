# Loader „odpal gdy chcę" — MiniVisor

Cel: zamiast wchodzić do BIOS/UEFI shell za każdym razem — **dwuklik w Windowsie**
= komputer **raz** bootuje z hypervisorem, a następny normalny restart jest już czysty.

## Jak to działa
1. Na partycji **ESP** leżą: `MiniVisorDxe.efi`, `Shell.efi`, `startup.nsh` (w `\EFI\MiniVisor`).
2. Istnieje wpis startowy UEFI **„MiniVisor Loader"** wskazujący na `Shell.efi`.
3. `LoadHypervisor.bat` ustawia **jednorazowy** boot na ten wpis i restartuje.
4. Firmware startuje shell → `startup.nsh` ładuje MiniVisor → startuje Windows (już **pod** hypervisorem).
5. Następny normalny restart — bez hypervisora.

## Wymagania (jednorazowo)
- **Secure Boot = OFF** (w UEFI/BIOS) — niepodpisany `.efi` inaczej się nie załaduje.
- Masz **BitLocker**? Miej **klucz odzyskiwania** pod ręką (zmiana Secure Boot go wywoła).

## Setup (raz)
1. Wyłącz **Secure Boot** w UEFI/BIOS (jedyny krok, którego `.bat` nie zrobi — to ustawienie firmware).
2. Reszta jest **automatyczna**: przy pierwszym dwukliku `LoadHypervisor.bat` loader sam skopiuje pliki na ESP i utworzy wpis „MiniVisor Loader". (`Setup-Loader.bat` robi dokładnie to samo osobno, jeśli wolisz zrobić setup bez restartu.)

## Użycie (gdy chcesz odpalić hypervisor)
- Dwuklik **`LoadHypervisor.bat`** → potwierdź admina → komputer zrestartuje się **raz** z MiniVisorem.
- (Pierwszy dwuklik dodatkowo instaluje loader; każdy kolejny już tylko ustawia boot + restart.)
- Weryfikacja: `CheckHvVendor` → `CPUID 0x40000000` zwraca „MiniVisor".

## Cofnięcie (deinstalacja)
- Usuń wpis: `bcdedit /enum firmware` (znajdź „MiniVisor Loader") → `bcdedit /delete {GUID}`
- Usuń pliki: folder `\EFI\MiniVisor` z partycji ESP.

## Ważne / ryzyko
- Pierwszy boot z MiniVisorem to **realny test na Twoim sprzęcie**. Opcja jest **jednorazowa**,
  więc zły build psuje najwyżej ten jeden boot — następny restart wraca do normy.
- Zanim ruszymy na goły sprzęt, warto sprawdzić w VM, że MiniVisor ładuje się czysto.
- `startup.nsh` zakłada standardową ścieżkę `\EFI\Microsoft\Boot\bootmgfw.efi` i bieżący dysk
  shella. Jeśli na Twoim sprzęcie litery `fs#` się różnią, dostroimy to przy setupie.

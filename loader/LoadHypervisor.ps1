# LoadHypervisor.ps1
# Dwuklik (przez LoadHypervisor.bat, jako admin):
#   -> ustawia "zaladuj MiniVisor przy nastepnym starcie" i restartuje.
#   -> MiniVisor wstaje PRZED Windowsem, Windows wchodzi pod nim.
#   -> nastepny normalny restart jest juz czysty (jednorazowe).
# Pierwsze uruchomienie SAMO sie instaluje (kopiuje pliki na ESP + tworzy wpis startowy).
$ErrorActionPreference = 'Stop'
$EntryName = 'MiniVisor Loader'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$proj = Split-Path -Parent $here   # folder UEFI-Hypervisor

# --- Secure Boot musi byc OFF (firmware nie odpali niepodpisanego .efi) ---
try {
    if (Confirm-SecureBootUEFI) {
        Write-Host "[X] Secure Boot jest WLACZONY." -ForegroundColor Red
        Write-Host "    Wylacz go RAZ w UEFI/BIOS i uruchom ten plik ponownie."
        Write-Host "    (Tego nie da sie zrobic z poziomu Windowsa - to ustawienie firmware.)"
        Read-Host 'Enter, aby zamknac'; exit 1
    }
} catch {
    Write-Host "[!] Nie moge odczytac stanu Secure Boot - upewnij sie recznie, ze jest OFF." -ForegroundColor Yellow
}

function Get-EntryGuid {
    $id = $null; $found = $null
    foreach ($l in (bcdedit /enum firmware)) {
        if ($l -match 'identifier\s+(\{[0-9a-fA-F-]+\})') { $id = $Matches[1] }
        elseif ($l -match '^\s*description\s+(.+?)\s*$' -and $Matches[1] -eq $EntryName) { $found = $id }
    }
    $found
}

# --- Jesli wpisu nie ma -> pierwsza instalacja ---
$guid = Get-EntryGuid
if (-not $guid) {
    Write-Host "[*] Pierwsze uruchomienie - instaluje loader na ESP..." -ForegroundColor Cyan
    $efi   = Join-Path $proj 'MiniVisorDxe.efi'
    $shell = Join-Path $here 'Shell.efi'
    $nsh   = Join-Path $here 'startup.nsh'
    foreach ($f in @($efi, $shell, $nsh)) {
        if (-not (Test-Path $f)) { Write-Host "[X] Brak pliku: $f" -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
    }
    $mounted = $false
    if (Test-Path 'S:\') {
        Write-Host "[!] Dysk S: istnieje - zakladam, ze to ESP (jesli nie, zmien litere w skrypcie)." -ForegroundColor Yellow
    } else {
        mountvol S: /S; $mounted = $true
    }
    New-Item -ItemType Directory -Force -Path 'S:\EFI\MiniVisor' | Out-Null
    Copy-Item $efi, $shell, $nsh -Destination 'S:\EFI\MiniVisor' -Force
    $out  = bcdedit /copy "{bootmgr}" /d $EntryName
    $guid = ([regex]'\{[0-9a-fA-F-]+\}').Match(($out -join ' ')).Value
    if (-not $guid) { Write-Host "[X] Nie udalo sie utworzyc wpisu startowego." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
    bcdedit /set $guid path \EFI\MiniVisor\Shell.efi | Out-Null
    if ($mounted) { mountvol S: /D }
    Write-Host "[OK] Zainstalowano wpis '$EntryName'  $guid" -ForegroundColor Green
}

# --- Ustaw jednorazowy boot na hypervisor i zrestartuj ---
bcdedit /set "{fwbootmgr}" bootsequence $guid | Out-Null
Write-Host ""
Write-Host "[OK] Przy nastepnym starcie zaladuje sie MiniVisor, potem Windows (pod nim)." -ForegroundColor Green
Write-Host "Restart za 5 sekund...  (zamknij to okno, aby anulowac)"
Start-Sleep -Seconds 5
Restart-Computer -Force

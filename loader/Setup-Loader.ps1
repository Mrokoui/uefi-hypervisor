# Setup-Loader.ps1 - JEDNORAZOWY setup launchera "odpal gdy chce".
# Kopiuje pliki na partycje ESP i tworzy wpis startowy UEFI "MiniVisor Loader".
# URUCHOM JAKO ADMIN. Wymaga Secure Boot = OFF.
$ErrorActionPreference = 'Stop'

$EntryName = 'MiniVisor Loader'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$proj = Split-Path -Parent $here   # folder UEFI-Hypervisor

$efi   = Join-Path $proj 'MiniVisorDxe.efi'
$shell = Join-Path $here 'Shell.efi'
$nsh   = Join-Path $here 'startup.nsh'

foreach ($f in @($efi, $shell, $nsh)) {
    if (-not (Test-Path $f)) { Write-Host "[X] Brak pliku: $f" -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
}

# Secure Boot musi byc OFF (niepodpisany .efi sie nie zaladuje).
try {
    if (Confirm-SecureBootUEFI) {
        Write-Host "[X] Secure Boot jest WLACZONY. Wylacz go w UEFI/BIOS i uruchom ponownie." -ForegroundColor Red
        Read-Host 'Enter'; exit 1
    }
} catch {
    Write-Host "[!] Nie udalo sie odczytac stanu Secure Boot - upewnij sie recznie, ze jest OFF." -ForegroundColor Yellow
}

# Zamontuj ESP jako S: (jesli S: zajete, zmien litere w skrypcie).
$mounted = $false
if (Test-Path 'S:\') {
    Write-Host "[!] Dysk S: juz istnieje - zakladam, ze to ESP. Jesli nie, zmien litere w skrypcie." -ForegroundColor Yellow
} else {
    mountvol S: /S
    $mounted = $true
}

$espDir = 'S:\EFI\MiniVisor'
New-Item -ItemType Directory -Force -Path $espDir | Out-Null
Copy-Item $efi, $shell, $nsh -Destination $espDir -Force
Write-Host "[OK] Pliki skopiowane na ESP: $espDir" -ForegroundColor Green

# Czy wpis juz istnieje?
$exists = $false
foreach ($line in (bcdedit /enum firmware)) {
    if ($line -match '^\s*description\s+(.+?)\s*$' -and $Matches[1] -eq $EntryName) { $exists = $true }
}
if ($exists) {
    Write-Host "[i] Wpis '$EntryName' juz istnieje - pomijam."
} else {
    $out  = bcdedit /copy "{bootmgr}" /d $EntryName
    $guid = ([regex]'\{[0-9a-fA-F-]+\}').Match(($out -join ' ')).Value
    if (-not $guid) { Write-Host "[X] Nie udalo sie utworzyc wpisu." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
    bcdedit /set $guid path \EFI\MiniVisor\Shell.efi | Out-Null
    Write-Host "[OK] Utworzono wpis startowy '$EntryName'  $guid" -ForegroundColor Green
}

if ($mounted) { mountvol S: /D }

Write-Host ""
Write-Host "Gotowe. Od teraz: dwuklik LoadHypervisor.bat = jeden boot z MiniVisorem." -ForegroundColor Cyan
Write-Host "Cofniecie: bcdedit /delete {GUID}  oraz usun folder \EFI\MiniVisor z ESP."
Read-Host 'Enter, aby zamknac'

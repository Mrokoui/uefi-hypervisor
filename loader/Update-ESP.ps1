# Update-ESP.ps1
# Kopiuje aktualne pliki loadera na partycje ESP (\EFI\MiniVisor) i sprawdza hashe:
#   ..\MiniVisorDxe.efi, Shell.efi, startup.nsh
# Uzyj po kazdym rebuild.bat - LoadHypervisor.ps1 kopiuje pliki tylko przy pierwszej instalacji.
# Uruchamiaj przez Update-ESP.bat (podnosi uprawnienia administratora).
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$proj = Split-Path -Parent $here

$files = @(
    (Join-Path $proj 'MiniVisorDxe.efi'),
    (Join-Path $here 'Shell.efi'),
    (Join-Path $here 'startup.nsh')
)
foreach ($f in $files) {
    if (-not (Test-Path -LiteralPath $f)) { Write-Host "[X] Brak pliku: $f" -ForegroundColor Red; Read-Host 'Enter, aby zamknac'; exit 1 }
}

$esp = Get-Partition | Where-Object GptType -eq '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' | Select-Object -First 1
if (-not $esp) { Write-Host "[X] Nie znaleziono partycji ESP." -ForegroundColor Red; Read-Host 'Enter, aby zamknac'; exit 1 }
$vol = $esp.AccessPaths | Where-Object { $_ -like '\\?\Volume*' } | Select-Object -First 1
$dstDir = $vol + 'EFI\MiniVisor'
New-Item -ItemType Directory -Force -Path $dstDir | Out-Null

$ok = $true
foreach ($f in $files) {
    $name = Split-Path -Leaf $f
    $dst = Join-Path $dstDir $name
    Copy-Item -LiteralPath $f -Destination $dst -Force
    $h1 = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash
    $h2 = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash
    if ($h1 -eq $h2) {
        Write-Host ("[OK] {0,-18} {1,8} B  {2}" -f $name, (Get-Item -LiteralPath $f).Length, (Get-Item -LiteralPath $f).LastWriteTime) -ForegroundColor Green
    } else {
        Write-Host "[X] $name - hash sie nie zgadza po kopiowaniu!" -ForegroundColor Red
        $ok = $false
    }
}

Write-Host ""
if ($ok) {
    Write-Host "Gotowe. ESP ma aktualne pliki. Teraz mozesz odpalic LoadHypervisor.bat." -ForegroundColor Cyan
} else {
    Write-Host "Cos poszlo nie tak - nie restartuj z loaderem, dopoki to nie jest naprawione." -ForegroundColor Red
}
Read-Host 'Enter, aby zamknac'

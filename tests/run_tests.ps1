# Build and run the tigr-win32 tests (Windows x64).
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Compiler daomai.exe] [-Out out]
param(
    [string]$Compiler = 'e:\github\Tigr\work\release\v0.2.4\payload\daomai.exe',
    [string]$Out = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if ($Out -eq '') { $Out = Join-Path $root 'out' }
New-Item -ItemType Directory -Force $Out | Out-Null
Set-Location $root
foreach ($t in @(@('tests/helper.tg', 'helper'), @('tests/test_win32.tg', 'test_win32'))) {
    & $Compiler build $t[0] --release --path $root -o (Join-Path $Out "$($t[1]).exe")
    if ($LASTEXITCODE -ne 0) { Write-Host "build failed: $($t[0])"; exit 1 }
}
& (Join-Path $Out 'test_win32.exe') (Join-Path $Out 'test_work') (Join-Path $Out 'helper.exe')
exit $LASTEXITCODE

# Qord - Google Play Store (.aab) Tek Tikla Derleme Scripti
# Windows "Masaustu" (Turkce karakter 'u') ve OneDrive dosya kilidi sorunlarini otomatik cozer.

$ErrorActionPreference = "Stop"
$projectDir = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "Qord Play Store App Bundle (.aab) derlemesi baslatiliyor..." -ForegroundColor Magenta

cmd /c "subst Q: /D" 2>$null
cmd /c "subst Q: `"$projectDir`""

try {
    Push-Location "Q:\"
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed!" }
    flutter build appbundle --release
    if ($LASTEXITCODE -ne 0) { throw "flutter build appbundle failed!" }
    Write-Host ""
    Write-Host "BASARILI! Play Store AAB dosyan hazir:" -ForegroundColor Green
    Write-Host "$projectDir\build\app\outputs\bundle\release\app-release.aab" -ForegroundColor Cyan
} finally {
    Pop-Location
    cmd /c "subst Q: /D" 2>$null
}

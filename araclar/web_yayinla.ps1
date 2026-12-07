# Web surumunu disa aktarir ve GitHub Pages reposuna (theshield-web) gonderir.
# Rehber: docs/iphone-rehberi.md. Calistirma:
#   powershell -ExecutionPolicy Bypass -File araclar\web_yayinla.ps1
$godot = "C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
$proje = Split-Path $PSScriptRoot -Parent
$web = Join-Path $proje "build\web"

& $godot --headless --path $proje --export-release Web (Join-Path $web "index.html")
if (-not (Test-Path (Join-Path $web "index.wasm"))) {
    Write-Error "Disa aktarma basarisiz: build\web\index.wasm yok."
    exit 1
}
Set-Location $web
New-Item -ItemType File -Force ".nojekyll" | Out-Null
git add -A
git commit -m ("Web surumu " + (Get-Date -Format "yyyy-MM-dd HH:mm"))
git push

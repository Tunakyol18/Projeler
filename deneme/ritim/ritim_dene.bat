@echo off
rem Ritim denemesi: cift tikla -> sarki secme penceresi acilir.
rem Bir sarkiyi bu dosyanin ustune surukleyip birakirsan dogrudan o sarki acilir.
rem Zorluk icin: ritim_dene.bat sarki.mp3 kolay   (kolay / orta / zor)
rem Analiz JSON'u yoksa once Python analizi calisir (build\ritim\py ortami).
setlocal EnableExtensions
set "KOK=%~dp0..\.."
for %%I in ("%KOK%") do set "KOK=%%~fI"
set "GODOT=C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
set "PY=%KOK%\build\ritim\py\Scripts\python.exe"
set "ZORLUK=%~2"
if "%ZORLUK%"=="" set "ZORLUK=orta"
set "SARKI=%~1"
if "%SARKI%"=="" (
  for /f "usebackq delims=" %%F in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; $d.InitialDirectory='%KOK%\build\ritim\sarkilar'; $d.Filter='Ses dosyalari|*.mp3;*.ogg;*.wav|Tum dosyalar|*.*'; if($d.ShowDialog() -eq 'OK'){Write-Output $d.FileName}"`) do set "SARKI=%%F"
)
if "%SARKI%"=="" exit /b 1
for %%I in ("%SARKI%") do set "AD=%%~nI"
set "ANALIZ=%KOK%\build\ritim\%AD%_beat_this_analiz.json"
if not exist "%ANALIZ%" (
  echo [ritim] Analiz uretiliyor: %AD%
  "%PY%" "%KOK%\araclar\ritim_analiz\analiz.py" "%SARKI%" --yontem beat_this
  if errorlevel 1 (
    echo [ritim] Analiz basarisiz.
    pause
    exit /b 1
  )
)
"%GODOT%" --path "%KOK%" res://deneme/ritim/ritim_deneme.tscn -- --sarki "%SARKI%" --analiz "%ANALIZ%" --zorluk %ZORLUK%

@echo off
rem Ritim denemesi: cift tikla -> sarki secme penceresi acilir.
rem Bir sarkiyi bu dosyanin ustune surukleyip birakirsan dogrudan o sarki acilir.
rem Zorluk icin: ritim_dene.bat sarki.mp3 kolay   (kolay / orta / zor)
set GODOT=C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe
set ZORLUK=%~2
if "%ZORLUK%"=="" set ZORLUK=orta
if "%~1"=="" (
  "%GODOT%" --path "%~dp0..\.." res://deneme/ritim/ritim_deneme.tscn -- --zorluk %ZORLUK%
) else (
  "%GODOT%" --path "%~dp0..\.." res://deneme/ritim/ritim_deneme.tscn -- --sarki "%~1" --zorluk %ZORLUK%
)

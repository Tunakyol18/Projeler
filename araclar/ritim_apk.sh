#!/usr/bin/env bash
# Ritim denemesini ayrı bir Android uygulaması olarak ("TheShield Ritim", com.example.theshield.ritim)
# derler, tablete kurar ve build/ritim/sarkilar içindeki şarkıları uygulamanın kendi klasörüne kopyalar.
# Şarkılar APK'ya girmez (telif): yalnız kullanıcının kendi cihazına adb ile konur.
# Kullanım (çalışma kopyası kökünden): bash araclar/ritim_apk.sh "kısa değişiklik notu"
set -euo pipefail
NOT="${1:-}"
GODOT="/c/Users/tunak/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
ADB="/c/Users/tunak/AppData/Local/Android/Sdk/platform-tools/adb.exe"
PAKET="com.example.theshield.ritim"
SARKILAR="C:/Users/tunak/Projeler/build/ritim/sarkilar"
APK="C:/Users/tunak/Projeler/build/theshield-ritim.apk"
KOK="$(pwd -W 2>/dev/null || pwd)"  # git (Windows programı) için C:/ biçimi.
echo "Son güncelleme: $(date '+%d.%m.%Y %H:%M')${NOT:+ · $NOT}" > deneme/ritim/surum.txt
sed -i 's|^run/main_scene="res://sahneler/oyun.tscn"|run/main_scene="res://deneme/ritim/ritim_deneme.tscn"|' project.godot
trap 'git -C "$KOK" checkout -q project.godot; rm -f "$KOK/deneme/ritim/surum.txt"' EXIT
"$GODOT" --headless --path . --export-debug AndroidRitim "$APK" 2>&1 | grep -iE "error|fail" || true
export MSYS_NO_PATHCONV=1
"$ADB" install -r "$APK" | tail -1
"$ADB" shell run-as "$PAKET" mkdir -p files/sarkilar
for f in "$SARKILAR"/*.mp3; do
	ad="$(basename "$f")"
	"$ADB" push "$f" "/data/local/tmp/$ad" >/dev/null
	"$ADB" shell chmod 644 "/data/local/tmp/$ad"
	"$ADB" shell run-as "$PAKET" cp "/data/local/tmp/$ad" "files/sarkilar/$ad"
	"$ADB" shell rm "/data/local/tmp/$ad"
done
"$ADB" shell run-as "$PAKET" ls files/sarkilar
"$ADB" shell monkey -p "$PAKET" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
cat deneme/ritim/surum.txt

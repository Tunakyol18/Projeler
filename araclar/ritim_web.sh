#!/usr/bin/env bash
# Ritim denemesinin web sürümünü derler ve GitHub Pages'e (build/web, theshield-web) yükler.
# Kullanım (çalışma kopyasının kökünden): bash araclar/ritim_web.sh "kısa değişiklik notu"
# Gri başlangıç sayfasının köşesine "Son güncelleme: <tarih saat> · <not>" yazılır (kullanıcı isteği);
# şarkı başlayınca gizlenir (ritim_deneme.gd WEB_GIZLE). Şarkı dosyaları pakete girmez.
set -euo pipefail
NOT="${1:-}"
GODOT="/c/Users/tunak/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
WEB="C:/Users/tunak/Projeler/build/web"
HTML="$WEB/ritim/index.html"
# Web sürümünün ana sahnesi ritim denemesi: dışa aktarma süresince geçici değiştirilir.
sed -i 's|^run/main_scene="res://sahneler/oyun.tscn"|run/main_scene="res://deneme/ritim/ritim_deneme.tscn"|' project.godot
KOK="$(pwd)"
trap 'git -C "$KOK" checkout -q project.godot' EXIT
"$GODOT" --headless --path . --export-release WebRitim "$HTML" 2>&1 | grep -iE "error|fail" || true
ZAMAN="$(date '+%d.%m.%Y %H:%M')"
METIN="Son güncelleme: $ZAMAN${NOT:+ · $NOT}"
python -I - "$HTML" "$METIN" <<'PY'
import sys, html, pathlib
yol, metin = pathlib.Path(sys.argv[1]), sys.argv[2]
t = yol.read_text(encoding="utf-8")
div = ('<div id="ritimSurum" style="position:fixed;bottom:10px;right:10px;z-index:10;padding:6px 12px;'
       'border-radius:12px;font:14px sans-serif;background:Canvas;color:CanvasText;opacity:.8">'
       + html.escape(metin) + '</div>')
assert t.count("</body>") == 1
yol.write_text(t.replace("</body>", div + "\n</body>"), encoding="utf-8", newline="\n")
PY
cd "$WEB"
git add ritim
git commit -q -m "Ritim denemesi: ${NOT:-guncelleme} ($ZAMAN)"
for i in 1 2 3 4; do git push -q && break; sleep $((i * 5)); done
git log --oneline -1
echo "$METIN"

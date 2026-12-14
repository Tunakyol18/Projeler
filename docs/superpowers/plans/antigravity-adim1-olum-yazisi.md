TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md dosyalarını oku. Bu taslağın yalnızca **1. maddesini** yapacaksın; diğer maddelere dokunma. `uzun-oyun` dalındasın (`git branch --show-current` ile doğrula);
dal değiştirme, commit atma, push yapma.

## Görev: Ölüm ekranındaki söz hâlâ çok büyük, bazen sığmıyor

Kod: `arayuz/bitis_ekrani.gd`
- Satır ~23-29: `SOZ_BUYUTME` (1.6), `SOZ_EN_PAYI`, `SOZ_SATIR_PAYI`, `SOZ_SATIR_SINIRI` (2).
- Satır ~407: `soz.max_lines_visible = SOZ_SATIR_SINIRI` → sığmayan satır kesilip kayboluyor.
- Satır ~416-428: söz boyu = min(temel boy × ölçek, `_soz_en_buyuk_boy(ust.size.x)`).
- `_soz_en_buyuk_boy()` (~1029): sığmayı **tahminle** hesaplıyor (toplam genişlik × 0.8 payı).
  Kelime kaydırması tahmini tutmayınca metin 3 satıra taşıyor ve 2. satırdan sonrası kayboluyor.

Yapılacak:
1. `_soz_en_buyuk_boy()` tahmin yerine **gerçek ölçüm** yapsın: aday boydan başlayıp,
   `font.get_multiline_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, en, boy, -1, TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY)`
   (ya da TextParagraph ile satır sayısı) ile satır sayısı ≤ `SOZ_SATIR_SINIRI` ve en uzun kelime
   ≤ en olana kadar boyu küçültsün (ikili arama ya da %5'lik adımlar). En küçük 12.
   Ölçümde söz fontunun (`_soz_fontu()`) ve label'ın gerçek genişliğinin kullanıldığından emin ol
   (outline payı dahil).
2. `SOZ_BUYUTME` 1.6 → 1.3 (genel olarak daha küçük dursun).
3. Test: `testler/` altında söz testi varsa (`test_bitis_sozleri.gd` vb.) genişlet; yoksa ekle:
   en uzun Türkçe ve İngilizce sözler, telefon (ör. 360 px genişlik) ve tablet ekranında,
   seçilen boyla satır sayısı ≤ 2 olmalı.
4. Kurallar: sabit piksel yok (oranlar), renk sabiti yok, adlar/yorumlar Türkçe, ayar sayıları dosyanın
   başındaki sabitlerde.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bitis_sozleri` (ilgili test)
- Bitince tam koşu: `--script res://testler/calistir.gd` → `TUMU GECTI`,
  ve `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: ne değiştirdiğini kısaca özetle, `docs/PLAN.md` → "İlerleme" bölümüne bir satır ekle.
Ayrıca fikrini de söyle: taslaktaki sıra (1 → 4 → 6 → 3+5 → 2) ve Bumerang tasarımında gördüğün
bir risk ya da daha iyi bir yol var mı?

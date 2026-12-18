# TheShield

Undyne savaşından ilham alan Android refleks oyunu (Godot 4.7, GL Compatibility).
Tasarım, kararlar ve ilerleme: **[docs/PLAN.md](docs/PLAN.md)** — işe başlamadan oku.
Bitmiş bölümler (§10 eski liste, §11–47, §49, §50) [docs/PLAN-arsiv.md](docs/PLAN-arsiv.md)'de; numaralar aynı.
Yalnız gerekince oku; güncel kurallar PLAN.md §10a "Kalıcı kararlar özeti"nde. Yeni bölüm PLAN.md'nin sonuna eklenir.

## Çalışma şekli
- Her seferinde küçük, ayrı test edilebilir bir adım. Adım bitince kullanıcıya **nasıl test
  edeceğini** söyle ve `docs/PLAN.md` → "İlerleme" bölümünü güncelle.
- Ana test cihazı Poco Pad (tablet, genelde yatay). Kullanıcı Türkçe konuşur.
- Commit/push sadece kullanıcı isteyince.

## Kurallar
- **Sabit piksel koordinatı yok.** Konum/boyutlar ekran merkezine ve kısa kenara göre
  hesaplanır (bkz. PLAN.md §5.4).
- **Renkler sadece tema tanımından** gelir; scriptlerde renk sabiti yazma.
  - İstisna: skin çizimlerinin (cekirdek_cizim, kalkan_cizim, halka_cizim, ok_cizim) kendi kimlik renkleri.
- Temalar `Tema.TEMALAR`'da (2026-12-11); yeni tema = tüm anahtarları dolduran sözlük + `Tema.SIRA`'ya ekleme,
  `test_tema` denetler. Skin çizimleri temadan bağımsız kalır.
- Ekranda görünen her metin `tr()` ile çeviri tablosundan gelir (Türkçe + İngilizce).
  Merkezdeki şekle metinlerde **"çekirdek"** denir ("kalp" değil; skinle değişir).
- Görseller kodla çizilir (`_draw()`); yeni PNG ekleme. İstisna: öğretici eli `gorseller/el_touch_app.svg`
  (Material Symbols, Apache 2.0).
- Çarpışma fizikle değil mesafe + yön ile (PLAN.md §7).
- Oyun ayarı sayıları (hız, aralık, eşik) tek bir yerde toplanır.
- Değişken/fonksiyon adları ve yorumlar Türkçe (eski kodla ve kullanıcıyla uyumlu);
  Godot API'si olduğu gibi.

## Araçlar
- Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- Script hatası kontrolü (başsız):
  `"<godot_console>" --headless --path C:/Users/tunak/Projeler --quit`
- Testler: `"<godot_console>" --headless --path . --script res://testler/calistir.gd` → `TUMU GECTI`
  (yeni `class_name` eklediysen önce `--headless --path . --import`)
  Çalışırken yalnızca ilgili dosyalar: `... calistir.gd -- test_akis test_saldiri`; tam koşu adım sonunda bir kez.
- Uçtan uca duman testleri: `--script res://testler/duman_oyun.gd` → `DUMAN GECTI` (oyun döngüsü),
  `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI` (pause/geri tuşu/güvenli alan)
- Yetenek ekran görüntüleri (başsız **çalışmaz**): `"<godot_console>" --path . --script res://araclar/yetenek_goruntu.gd [-- [<klasör>] [yuk|ulti|ogretici]]` (mod sözcüğü de `--`dan sonra) → `build/goruntu/*.png`
- Tablete yükleme (Claude yapar; Godot'daki Remote Deploy simgesine gerek yok):
  1. `"<godot_console>" --headless --path . --export-debug Android build/theshield-debug.apk`
  2. `adb install -r build/theshield-debug.apk` (adb: `C:/Users/tunak/AppData/Local/Android/Sdk/platform-tools/adb.exe`)
  3. `adb shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1`
  - `adb devices` boşsa: `adb kill-server && adb start-server`.
  - Kablosuz: tablette Kablosuz hata ayıklama → "Eşleme kodu ile eşle" penceresindeki ip:port + kodla `adb pair`,
    sonra ana ekrandaki ip:port ile `adb connect`. Godot dışa aktarma adb'yi yeniden başlatıp bağlantıyı düşürür:
    **önce APK'yı derle, sonra bağlan.** Port her açılışta değişir.
  - Kendi kontrolün için: `adb exec-out screencap -p > dosya.png`, `adb shell input swipe x1 y1 x2 y2 250`.
- Eski sürüm git etiketi: `eski-surum`.

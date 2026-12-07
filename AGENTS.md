# TheShield — ajan kuralları (Gemini / Antigravity ve diğer ajanlar)

Undyne savaşından ilham alan Android refleks oyunu (Godot 4.7, GL Compatibility). Kalbin çevresinde
dönen kalkanla dört yönden gelen okları karşılarsın.
Tasarım, kararlar ve ilerleme: **[docs/PLAN.md](docs/PLAN.md)**, işe başlamadan ilgili bölümünü oku.
Bu dosya `CLAUDE.md` ile aynı kuralları taşır; ikisi çelişirse kullanıcıya sor.

## Kullanıcı ve dil
- Kullanıcı Türkçe konuşur. **Her yanıtın Türkçe.**
- Ana test cihazı Poco Pad (tablet, genelde yatay); telefonlarda dikey de oynanır.

## Çalışma şekli
- Sana verilen plan dosyasını (`docs/superpowers/plans/…`) **adım adım** uygula. Her adımın "Beklenen"
  satırını gerçek çıktıyla karşılaştır. Plan yanlışsa ya da bir şey belirsizse en küçük makul
  çözümü seç ve kullanıcıya bildir. Zevk kararı gerekiyorsa (renk, his, metin) kullanıcıya sor.
- **Test önce:** testi yaz, kaldığını gör, uygula, geçtiğini gör.
- **Tek seferde tek plan.** Bir planı bitirince dur. Kullanıcıya özet, nasıl test edeceği ve kendi
  kararlarının listesini ver. Claude değişiklikleri gözden geçirmeden sonraki plana geçme.
- Her plan kendi dalında: `saldiri-kimlikleri` dalının güncel hâlinden `gemini/<plan-adı>`
  (ör. `gemini/bolumler-surukleme`).
- **Commit/push yalnızca kullanıcı açıkça isteyince.** Merge, rebase, force-push yok.
- Adım bitince `docs/PLAN.md` → ilgili "İlerleme" bölümünü güncelle.

## Kurallar
- **Sabit piksel koordinatı yok.** Konum ve boyutlar ekran merkezine ve kısa kenara (S) göre
  hesaplanır (PLAN.md §5.4).
- **Renkler sadece tema tanımından** (`Tema.renk("...")`, `Tema.efekt("...")`); scriptlerde renk sabiti
  yazma.
- Ekranda görünen her metin `tr()` ile `ceviri/metinler.csv`'den gelir (TR + EN).
  - Sütunlar `keys,en,tr`.
  - Virgül içeren metni çift tırnakla sar.
  - Satır sonu gerekiyorsa **tek satırda `\n` kaçışı** yaz; hücre içinde gerçek satır sonu kullanma.
- Görseller kodla çizilir (`_draw()`); yeni PNG ekleme.
- Çarpışma fizikle değil mesafe + yön ile (PLAN.md §7).
- Oyun ayarı sayıları (hız, aralık, eşik, oran) dosyanın başında `const`, tek bir yerde.
- Değişken/fonksiyon adları ve yorumlar **Türkçe** (eski kodla uyumlu); Godot API'si olduğu gibi.
- Dosyaları **LF** satır sonuyla ve UTF-8 yaz.

## Araçlar
- Godot (Windows): `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
  (aşağıda `<godot>`). Çalışma dizini `C:\Users\tunak\Projeler`.
- Script hatası kontrolü: `<godot> --headless --path . --quit`
- Testler: `<godot> --headless --path . --script res://testler/calistir.gd` → son satır `TUMU GECTI`.
  - Yalnızca ilgili dosyalar: `... calistir.gd -- test_ses test_kayit`.
  - Tam koşuyu iş sonunda bir kez yap.
- Duman testleri:
  - `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`;
  - `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`.
- Ses üretici: `python araclar/ses_uret.py` (üretir), `python araclar/ses_uret.py --denetle`
  (→ `DENETIM GECTI`).
- Ekran görüntüsü: `--resolution 1280x800` (tablet yatay) ve `540x1200` (telefon dikey) ile bir
  `SceneTree` betiği (örnek: `araclar/telefon_goruntu.gd`). Geçici betikleri proje dışında bir
  karalama klasörüne koy.

## Bilinen tuzaklar
- **Duman testi "GECTI" basıp yine de `SCRIPT ERROR` içerebilir.** Çıktıyı her zaman
  `grep -E "^\s+-|DUMAN|SCRIPT ERROR"` ile oku.
- Yeni `class_name` ekleyince önce `<godot> --headless --path . --import` çalıştır.
- Yeni `.ogg` ya da `.csv` değişikliğinden sonra da `--import` gerekir.
- `Tema`'ya (autoload) bağlı betikler test betiklerinde sınıf adıyla derlenmez. Testte
  `load("res://...gd")` ile yükle, türünü `get_script().resource_path` ile denetle.
- `FontVariation.variation_transform` devrik uygulanır. Eğik yazı:
  `Transform2D(Vector2(1.0, EGIM), Vector2(0.0, 1.0), Vector2.ZERO)`.
- Saydam yaylarda yuvarlak uç daireleri üst üste binip parlak nokta yapar; alfa < 0,95 ise uç çizme.
- `ses_uret.py` her çalışmada **tüm** eski `.ogg`'leri yeniden yazar. Ses bit bit aynıdır ama baytlar
  farklıdır. Yeni dosyaları ürettikten sonra eskileri çözüp karşılaştır, aynıysa
  `git checkout -- sesler/` ile git'teki hâllerine döndür (bitiş planı Task 1 Adım 4'teki betik).
- `Input.parse_input_event` ile verilen `InputEventScreenDrag` olaylarında `velocity` kendiliğinden
  gelmez; testte açıkça ver.
- `Engine.time_scale`'i oyun mantığı için kullanma: dumanlar onu hızlandırmak için kullanıyor.

## Tablete yükleme
- Önce APK: `<godot> --headless --path . --export-debug Android build/theshield-debug.apk`.
- adb: `C:/Users/tunak/AppData/Local/Android/Sdk/platform-tools/adb.exe`. Cihaz kablosuz,
  `192.168.1.177:39317`. Her komutta bağlan ve cihazı açıkça seç:
  `adb connect 192.168.1.177:39317 && adb -s 192.168.1.177:39317 install -r build/theshield-debug.apk`.
- Başlat:
  `adb -s 192.168.1.177:39317 shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1`.
- **Tablet kilitliyse ekrana dokunma, kaydırma yapma, şifre girme.** Yalnızca yükle ve başlat; denemeyi
  kullanıcı yapar.
- `adb devices` boşsa: `adb kill-server && adb start-server`, sonra yeniden `connect`.

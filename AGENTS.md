# Proje Özeti ve Ajan Talimatları

- **Motor ve Dil:** Godot 4.7 (2D Oyun), GDScript 2.0
- **Mimari Hedef:** Temiz, modüler, sinyal tabanlı (Signal Up, Call Down) 2D sahne mimarisi.

## Kesin Kurallar
1. **Sadece Godot 4.x Sözdizimi Kullan:** Asla Godot 3.x sınıfları veya sözdizimi (`KinematicBody2D`, `yield`, `export var`, `connect("signal", self, "func")`) kullanma.
2. **Önce Planla:** Büyük bir özellik veya birden fazla dosyayı etkileyen bir değişiklik yapmadan önce mutlaka kısa bir uygulama planı sun ve onay bekle.
3. **Mevcut Sahne Ağacına Sadık Kal:** `.tscn` dosyalarını doğrudan metin olarak düzenlerken UID'leri veya düğüm (node) yollarını bozma; mümkünse değişiklikleri `.gd` scriptleri üzerinden yönet veya sahne ağacında yapmam gereken adımları bana net listele.
4. **Hata Kontrolü:** Yeni bir kod yazdığında statik tipleme hatalarını, eksik `preload`/`load` yollarını ve null referans ihtimallerini kendin kontrol et.
5. **Superpowers Kullan:** `.agents/skills/` klasöründeki becerileri (özellikle yeni özelliklerde `brainstorming` ve `writing-plans`, hatalarda `systematic-debugging`) aktif olarak uygula.

---

Undyne savaşından ilham alan Android refleks oyunu (Godot 4.7, GL Compatibility). Merkezdeki
çekirdeğin çevresinde dönen kalkanla dört yönden gelen okları karşılarsın.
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
- **Commit/push yalnızca kullanıcı açıkça isteyince.** Merge, rebase, force-push yok.
- Adım bitince `docs/PLAN.md` → ilgili "İlerleme" bölümünü güncelle.

## Kurallar
- **Sabit piksel koordinatı yok.** Konum ve boyutlar ekran merkezine ve kısa kenara (S) göre
  hesaplanır (PLAN.md §5.4).
- **Renkler sadece tema tanımından** (`Tema.renk("...")`, `Tema.efekt("...")`); scriptlerde renk sabiti
  yazma.
  - İstisna: skin çizimlerinin (cekirdek_cizim, kalkan_cizim, ok_cizim) kendi kimlik renkleri.
- Temalar `Tema.TEMALAR`'da (neon, synthwave, zumrut, kehribar; hepsi ücretsiz, Mağaza → Temalar).
  Yeni tema = tüm anahtarları dolduran sözlük + `Tema.SIRA`'ya ekleme; `test_tema` denetler.
  Skin çizimleri temadan bağımsız kalır.
- Oyuncuya görünen metinlerde merkezdeki şekle **"çekirdek"** de ("kalp" değil): skinle değişir.
- Ekranda görünen her metin `tr()` ile `ceviri/metinler.csv`'den gelir (TR + EN).
  - Sütunlar `keys,en,tr`.
  - Virgül içeren metni çift tırnakla sar.
  - Satır sonu gerekiyorsa **tek satırda `\n` kaçışı** yaz; hücre içinde gerçek satır sonu kullanma.
  - Yeni dil ekleme: CSV'ye o dilin sütununu ve `DIL_ADI` satırında dilin kendi adını ekle.
  - Sonra `--headless --path . --import` çalıştır.
  - `project.godot` → `locale/translations`'a yeni `.translation` dosyasını ekle.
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
  farklıdır. Yeni dosyaları ürettikten sonra değişmiş görünen her dosyayı HEAD ile çözüp karşılaştır,
  hepsi aynıysa git'teki hâllerine döndür (sonra yeni `.ogg`'ler için `--import`):
  ```bash
  S=<karalama dizini>; fark=0
  for f in $(git status --short sesler | awk '$1=="M"{print $2}'); do
    git show HEAD:$f > "$S/eski.ogg"
    r=$(python -c "
  import soundfile as sf, numpy as np, sys
  a,_=sf.read(sys.argv[1]); b,_=sf.read(sys.argv[2])
  print('ok' if len(a)==len(b) and np.abs(a-b).max()==0 else 'FARK')" "$S/eski.ogg" "$f")
    [ "$r" != ok ] && { echo "$f $r"; fark=1; }
  done
  [ $fark = 0 ] && git checkout -- sesler/
  ```
- `Input.parse_input_event` ile verilen `InputEventScreenDrag` olaylarında `velocity` kendiliğinden
  gelmez; testte açıkça ver.
- `Engine.time_scale`'i oyun mantığı için kullanma: dumanlar onu hızlandırmak için kullanıyor.

## Tablete yükleme
- Önce APK: `<godot> --headless --path . --export-debug Android build/theshield-debug.apk`.
- adb: `C:/Users/tunak/AppData/Local/Android/Sdk/platform-tools/adb.exe`.
  Yükle: `adb install -r build/theshield-debug.apk`.
- Başlat: `adb shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1`.
- **Tablet kilitliyse ekrana dokunma, kaydırma yapma, şifre girme.** Yalnızca yükle ve başlat; denemeyi
  kullanıcı yapar.
- `adb devices` boşsa: `adb kill-server && adb start-server`.

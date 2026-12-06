# Arayüz, logo ve optimizasyon — Uygulama planı

> **Uygulayan ajan için:** Önce `CLAUDE.md` (araç yolları, test/duman komutları, tablete yükleme)
> ve `docs/PLAN.md` §17'yi oku. Görevleri sırayla yap; her görevde önce testi yaz, kırmızıyı gör,
> sonra kodu yaz. Adımlar `- [ ]` ile izlenir. **Kullanıcı kararları:**
> - 2026-12-06: Apple/web sürümü iptal; ölçüm yalnızca Poco Pad'de.
> - 2026-12-07: Bulanıklık kaldırıldı (görsel beğenilmedi); arkada demo net oynar, Görev 4/6/7'de
>   bulanıklık ve bulanıklığın kendiliğinden kapanması uygulanmaz.

**Amaç:** Menüleri oyunun dünyasına taşımak (arkada bulanık, kendi kendine oynayan demo; kaydırınca
netleşip yakınlaşma), logo ve ikon eklemek, parlamayı iki temaya yaymak ve performansı ölçerek
iyileştirmek.

**Mimari:** Saf hesaplar (kare ölçer, yerleşim, geçiş eğrisi, logo geometrisi, demo kalkan seçimi)
ayrı `class_name` betiklerinde ve birim testli; `oyun.gd` bunları bağlar. Bulanıklık, ekran
dokusunun mipmap'inden okuyan tek bir canvas shader'ı (ilk görevde doğrulanır). Dünya (arena,
oklar, kalkan) viewport dönüşümüyle ölçeklenir/kayar, arayüz katmanı etkilenmez.

**Teknoloji:** Godot 4.7.2, GDScript, GL Compatibility; testler `testler/calistir.gd`.

**Tasarım (spec):** `docs/PLAN.md` §17 — plan oradan türetilir; çelişkide §17 geçerlidir.

## Genel kısıtlar (CLAUDE.md'den)
- Sabit piksel koordinatı yok: konum/boyut ekran merkezine ve kısa kenara göre.
- Renkler yalnızca `Tema`'dan; betiklerde renk sabiti yok (shader'da da renk sabiti yok).
- Ekranda görünen her metin `tr()` ile, `ceviri/metinler.csv`'de TR + EN.
- Görseller kodla (`_draw()`); yeni PNG yok. Tek istisna (kullanıcı onayladı): uygulama ikonu,
  aynı çizim kodundan üretilen SVG.
- Ayar sayıları tek yerde (ilgili betiğin başında `const`).
- Adlar ve yorumlar Türkçe; Godot API olduğu gibi.
- Çalışırken yalnızca ilgili test dosyaları (`calistir.gd -- test_x`); her görevin sonunda bir kez
  tam koşu + iki duman testi + tablete yükleme. Commit yalnızca kullanıcı isteyince.
- Yeni `class_name` eklenince önce `--headless --path . --import`.

## İnceleme odağı (testlerin kapsamadığı, en çok ısırabilecek durumlar)
1. Dikey telefon / çok dar ya da çok geniş ekran: sütun–panel ve arena üst üste binmemeli.
2. Geçiş sürerken Android geri tuşu, duraklatma ya da ekran döndürme: yarım kalmış dönüşüm kalmamalı.
3. Menüde tema ya da parlama değişince demo ve bulanıklık doğru renk/yoğunlukta sürmeli.
4. Oyun bitti → menü → tekrar oyna döngüsünde demo okları ve dönüşüm sıfırlanmalı (eski ok kalmasın).
5. Parlama kapalı + siyah-beyaz tema: hiçbir ışıma katmanı çizilmemeli (performans anahtarı).
Her biri ilgili görevin duman testine bir senaryo olarak eklenir.

---

### Görev 1: FPS sayacı ve ilk ölçüm

**Dosyalar:**
- Oluştur: `scriptler/kare_olcer.gd`, `arayuz/fps_gostergesi.gd`, `testler/test_kare_olcer.gd`
- Değiştir: `autoload/kayit.gd`, `arayuz/ayarlar_ekrani.gd`, `arayuz/hud.tscn` (gösterge düğümü),
  `ceviri/metinler.csv`, `testler/test_kayit.gd`,
  `testler/duman_durum.gd`

**Arayüzler:**
- Üretir: `class_name KareOlcer extends RefCounted` — `const PENCERE := 1.0`;
  `func ekle(delta: float) -> void`; `func ortalama_fps() -> float`;
  `func en_kotu_kare_ms() -> float` (son PENCERE saniyedeki kareler üzerinden).
- Üretir: `Kayit.fps_goster: bool` (varsayılan false, `[ayarlar] fps_goster`).

- [x] **Test yaz:** `test_kare_olcer.gd`
  - `test_sabit_60`: 120 kez `ekle(1.0/60)` → `ortalama_fps()` 60 ± 0,5; `en_kotu_kare_ms()` 16,7 ± 0,2.
  - `test_takilma_gorunur`: 59 × 1/60 + 1 × 0,05 → `en_kotu_kare_ms()` 50 ± 0,1.
  - `test_eski_kareler_duser`: 1 sn boyunca 0,05'lik kareler, sonra 1 sn 1/60 → ortalama ~60.
  - `test_kayit.gd`: `fps_goster` varsayılan false; bozuk değer (ör. `"evet"`) → false; yaz/oku.
- [x] **Kırmızıyı gör:** `calistir.gd -- test_kare_olcer test_kayit` → `Script bulunamadı` / alan yok.
- [x] **Uygula:** `KareOlcer` (kare süreleri kuyruğu, toplamı PENCERE'yi aşınca baştan düşer).
  `fps_gostergesi.gd`: HUD'da sol üstte bir `Label`, güvenli alan içinde; her 0,25 sn'de
  `tr("FPS_GOSTERGE") % [fps, ms]` ("%d FPS · %d ms" / "%d FPS · %d ms"); `Kayit.fps_goster`
  kapalıyken gizli; her durumda (menü, oyun, duraklat) çalışır. Ayarlar'a `FPS_SAYACI` satırı
  (Açık / Kapalı), mevcut `_satir` / `_secenek` kalıbıyla.
- [x] **Yeşil:** `calistir.gd -- test_kare_olcer test_kayit test_ceviri` → TUMU GECTI.
- [x] **Duman:** `duman_durum.gd`'ye `_fps_sayaci_ayardan_acilir()`: Ayarlar'da Açık → gösterge
  görünür ve `Kayit.fps_goster == true`; Kapalı → gizli.
- [x] **Ölçüm:** Poco Pad'de FPS sayacı açılır; ana menüde ve Bölümler → Kuşatma Hız 4/4'te
  ortalama FPS ve en kötü kare okunur (kullanıcıya sor ya da `adb exec-out screencap` ile ekrandan
  oku). Sonuçlar §17.8'e yazılır.
- [x] **Bitiş:** tam koşu + iki duman + tablete yükleme; PLAN §17.8 güncellenir.

### Görev 2: Parlama iki temada ve Ayarlar'da açma/kapama

**Dosyalar:** Değiştir: `autoload/tema.gd`, `autoload/kayit.gd`, `arayuz/ayarlar_ekrani.gd`,
`ceviri/metinler.csv`, `testler/test_tema.gd`, `testler/test_kayit.gd`, `testler/duman_durum.gd`

**Arayüzler:**
- Üretir: `Kayit.parlama: bool` (varsayılan true, `[ayarlar] parlama`);
  `Tema.parlama_ayarla(acik: bool) -> void` (Kayit'a yazar, kaydeder, `degisti` yayar).
- Değişir: `Tema.efekt("isima")` parlama kapalıyken 0 döner; `EFEKTLER["siyah_beyaz"]["isima"]`
  0 → **0,8** (Claude'un kararı; beyaz parlama neondan biraz yumuşak).

- [x] **Test yaz:** `test_tema.gd`
  - `test_siyah_beyazda_parlama_var`: `EFEKTLER["siyah_beyaz"]["isima"] > 0`.
  - `test_parlama_kapaliyken_isima_sifir`: iki temada `parlama_ayarla(false)` → `efekt("isima") == 0`,
    `efekt("iz")` ve `efekt("kivilcim")` değişmez; `parlama_ayarla(true)` geri getirir.
    (Test, Kayit'ın dosya yolunu geçici bir yola çevirir ve sonda eski değerleri geri yükler.)
  - `test_kayit.gd`: `parlama` varsayılan true; bozuk değer → true; yaz/oku.
- [x] **Kırmızı → uygula → yeşil:** `calistir.gd -- test_tema test_kayit test_ceviri`.
  Ayarlar'a `PARLAMA` satırı (Açık / Kapalı). Işıma çizen düğümler `Tema.degisti` ile zaten
  yeniden çiziliyorsa ek iş yok; değilse ilgili `queue_redraw` bağlanır (`ok.gd`, `kalkan.gd`,
  `ok_uretici.gd`, `efektler.gd`, `kaybetme.gd` — hepsi `Tema.efekt("isima")` üzerinden okur).
- [x] **Duman:** `_parlama_ayardan_kapanir()`: Ayarlar'da Kapalı → `Tema.efekt("isima") == 0`
  ve `Kayit.parlama == false`; geri Açık.
- [x] **Bitiş:** tam koşu + duman + tablet; iki temanın ekran görüntüsü (parlama açık/kapalı) alınıp
  kullanıcıya gösterilir; §17.8.

### Görev 3: Bulanıklık denemesi ve arkadaki demo

**Dosyalar:**
- Oluştur: `sahneler/bulaniklik.gdshader`, `scriptler/demo.gd`, `testler/test_demo.gd`
- Değiştir: `sahneler/oyun.tscn` (dünya ile arayüz arasında bulanıklık katmanı), `scriptler/oyun.gd`,
  `testler/duman_durum.gd`

**Arayüzler:**
- Üretir: `bulaniklik.gdshader` — `uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap;`
  `uniform float miktar = 0.0;` `COLOR = textureLod(ekran, SCREEN_UV, miktar);` (renk sabiti yok).
- Üretir: `class_name Demo extends RefCounted` — `const HIZ_SANIYESI := 0.0` (ilk saniyelerin
  yavaşlığı); `static func kalkan_yonu(oklar: Array) -> int` (kalbe en önce varacak okun yönü;
  boşsa `Yon.YOK`).
- Değişir: `oyun.gd` MENU durumunda demo akışı çalışır (aşağıda).

- [x] **Deneme (spike, önce):** Shader'ı tam ekran bir `ColorRect`'e uygula, `miktar` 0 → 5;
  tablette ekran görüntüsü (`adb exec-out screencap`) al. Görüntü yumuşak bulanıksa yol 2 doğrulanır.
  Bulanıklaşmıyorsa (Compatibility mipmap üretmiyor) → **yol 3**: dünya düşük çözünürlüklü bir
  `SubViewport`'ta çizilip büyütülür, netleşme çapraz geçişle; kullanıcıya bildirilir ve
  defterde `Ruling:` olarak yazılır.
- [x] **Test yaz:** `test_demo.gd` — `test_en_yakin_oka_doner` (farklı `kalan_sure`'li 3 sahte ok →
  en küçüğün yönü), `test_ok_yoksa_yok`.
- [x] **Kırmızı → uygula → yeşil:** `calistir.gd -- test_demo`.
  `oyun.gd`: MENU'de `uretici` ve okların `ilerle`'si `Demo.HIZ_SANIYESI` ile çalışır; kalkan her
  karede `Demo.kalkan_yonu` yönüne döner; BLOK → yalnızca `_blok_efekti` (skor/hak sayılmaz);
  VURUS → ok sessizce silinir. Oyuna başlarken, menüye dönerken ve tekrar oynarken demo okları
  `_oklari_temizle()` ile silinir. Bulanıklık katmanı MENU'de açık, OYUN'da kapalı (geçiş Görev 4'te).
- [x] **Duman:** `_menude_demo_oynar()`: ana menüde 6 sn → en az bir ok doğdu, `skor == 0`,
  `Kayit.rekor` değişmedi, `cifte.sayac == 0`, durum hâlâ MENU; oyuna başlayınca demo oku kalmaz.
- [x] **Bitiş:** tam koşu + duman + tablet (menüde bulanık demo görünür); Görev 1'deki FPS ile menü
  ölçümü tekrarlanır, §17.8.

### Görev 4: Ana menü C düzeni ve netleşme geçişi

**Dosyalar:**
- Oluştur: `scriptler/yerlesim.gd`, `testler/test_yerlesim.gd`
- Değiştir: `arayuz/ana_menu.tscn`, `arayuz/ana_menu.gd`, `scriptler/oyun.gd`,
  `ceviri/metinler.csv` (`OYNA`), `testler/duman_durum.gd`, `testler/duman_oyun.gd`

**Arayüzler:**
- Üretir: `class_name Yerlesim` —
  `const SUTUN_ORANI := 0.38`, `const PANEL_ORANI := 0.4`, `const MENU_OLCEGI := 0.72`,
  `const GECIS_SURESI := 0.6`, `const EN_COK_BULANIKLIK := 5.0` (LOD);
  `static func menu(ekran: Vector2) -> Dictionary` → `{ "sutun": Rect2, "arena_merkez": Vector2,
  "arena_olcek": float }` (en ≥ boy: sağ sütun; değilse alt panel);
  `static func gecis(p: float, ekran: Vector2) -> Dictionary` → `{ "bulaniklik", "olcek",
  "merkez": Vector2, "sutun_alfa" }`, p 0 → menü değerleri, p 1 → `{0, 1, ekran/2, 0}`,
  kübik yavaşlayan eğri.

- [x] **Test yaz:** `test_yerlesim.gd` — yatay (1280×800) ve dikey (800×1280) için: sütun/panel ekranın
  içinde ve beklenen kenarda; arena merkezi sütunun/panelin dışında; `arena_olcek * kısa kenar`
  kalan alana sığar. `gecis`: uç değerler, `bulaniklik` ve `sutun_alfa` azalan, `olcek` artan.
- [x] **Kırmızı → uygula → yeşil:** `calistir.gd -- test_yerlesim`.
  Ana menü sahnesi: sütun (`VBoxContainer`) içinde logo yeri (Görev 5'e kadar başlık yazısı),
  Rekor, **Oyna** (tek dolu buton, `ArayuzStil`), Bölümler, Ayarlar; çark ve köşe Bölümler
  butonu kalkar; test kısayolu kalır. `oyun.gd`: menüde dünya `Yerlesim.menu` dönüşümüyle çizilir
  (viewport canvas dönüşümü; `$Arayuz` etkilenmez — `_donusum_uygula`'dan ayrı bir yol);
  kaydırma (yalnızca ana menüde) ve Oyna `gecisi_baslat()` çağırır: GECIS_SURESI boyunca
  `Yerlesim.gecis` uygulanır, sonra `oyunu_baslat()`. Geçişte geri tuşu/duraklatma geçişi bitirip
  oyunu başlatır ya da menüye döner (yarım dönüşüm kalmaz); ekran dönerse menü yerleşimi yeniden hesaplanır.
- [x] **Duman:** `_oyna_gecisle_baslar()` (Oyna → 0,7 sn sonra OYUN, dönüşüm birim, demo oku yok,
  skor 0), `_kaydirma_gecisle_baslar()`, `_dikeyde_alt_panel()` (pencere boyutu dikey → sütun altta),
  `_geciste_geri_tusu()` (yarım dönüşüm kalmaz). `duman_oyun.gd` başlangıcı geçişi bekleyecek biçimde uyarlanır.
- [x] **Bitiş:** tam koşu + duman + tablet (yatay ve dikey); ekran görüntüleri kullanıcıya; §17.8.

### Görev 5: Logo ve uygulama ikonu

**Dosyalar:**
- Oluştur: `scriptler/logo.gd`, `araclar/ikon_uret.gd`, `ikon.svg` (üretilir), `testler/test_logo.gd`
- Değiştir: `arayuz/ana_menu.tscn`/`.gd`, `project.godot` (`application/config/icon`), `export_presets.cfg`

**Arayüzler:**
- Üretir: `class_name Logo extends Control` — `static func isaret(k: float) -> Dictionary`:
  `{ "kalp": PackedVector2Array, "yay": [merkez, yaricap, bas_aci, son_aci, kalinlik],
  "ok_parcalari": [[a, b], ...], "uc": PackedVector2Array, "kivilcimlar": [[a, b], ...] }`,
  k = işaretin kenar uzunluğu; `_draw()` bunu Tema renkleriyle çizer (yay `kalkan`, kalp `kalp`,
  ok `ok`, kıvılcım `siradaki_ok`), yanında "THE" `yazi` + "SHIELD" `kalkan` rengi Archivo Black.
- Üretir: `araclar/ikon_uret.gd` (SceneTree betiği): `Logo.isaret(432)`'i neon renkleriyle
  (`Tema.TEMALAR["neon"]`) `ikon.svg`'ye yazar. Çalıştırma:
  `--headless --path . --script res://araclar/ikon_uret.gd`.

- [x] **Test yaz:** `test_logo.gd` — kırık ok parçalarının tüm noktaları yay çemberinin dışında;
  iki gövde parçası ayrı (aralarında boşluk); geometri k ile oranlı (k=100 ve k=200'de oranlar
  aynı); `ikon_uret`'in ürettiği metin `<svg` ile başlar ve 4 renk içerir.
- [x] **Kırmızı → uygula → yeşil:** `calistir.gd -- test_logo`. Menü sütununda başlık yazısı
  yerine `Logo`. İkon üretilir, `project.godot`'a bağlanır; Android dışa aktarımındaki
  "No project icon" uyarısının kalktığı doğrulanır.
- [x] **Bitiş:** tam koşu + duman + tablet (başlatıcıda ikon, menüde logo); §17.8.

### Görev 6: Diğer ekranlar C düzeninde

**Dosyalar:** Değiştir: `arayuz/bolumler_ekrani.*`, `arayuz/ayarlar_ekrani.*`, `arayuz/pause_ekrani.*`,
`arayuz/bitis_ekrani.*`, `arayuz/arayuz_stil.gd`, `scriptler/oyun.gd`, `testler/duman_durum.gd`

**Arayüzler:**
- Tüketir: `Yerlesim.menu(ekran)["sutun"]` (Bölümler'de gerekirse `genis := true` parametresiyle
  daha geniş sütun — `static func menu(ekran: Vector2, genis := false)`).
- Üretir: `ArayuzStil.tepki(buton: Button) -> void` — basınca kısa parlama + %5 büyüme (Tween).

- [x] **Test yaz:** `test_yerlesim.gd`'ye `genis` sütunun normalden geniş ve ekranda olduğu testi.
- [x] **Uygula:** Bölümler ve Ayarlar sütunda (içerik kayarak değişir, Geri döner); Duraklat: oyun
  donar, bulanıklık `EN_COK_BULANIKLIK`'a çıkar, sütun kayar; Oyun Bitti: kaybetme canlandırması
  bitince dünya menü dönüşümüne geri döner, demo yeniden başlar, sütunda skor/rekor/Tekrar/Menü;
  bölüm sonu ekranları aynı sütunda. Tüm butonlara `ArayuzStil.tepki`.
- [x] **Duman:** mevcut tüm akışlar geçer; ek: `_duraklatinca_bulanik()`, `_oyun_bitince_demoya_doner()`
  (dönüşüm menü değerinde, demo oku doğar, skor rekora yazıldı).
- [x] **Bitiş:** tam koşu + duman + tablet; tüm ekranların görüntüsü kullanıcıya; §17.8.

### Görev 7: Son ölçüm, bulanıklığın kendiliğinden kapanması, düzeltmeler

**Dosyalar:** Değiştir: `scriptler/kare_olcer.gd`, `scriptler/oyun.gd`, `testler/test_kare_olcer.gd`,
`testler/duman_durum.gd`; ölçüm gerektirirse `project.godot`, `scriptler/ok.gd`

**Arayüzler:**
- Üretir: `KareOlcer.BULANIKLIK_ESIGI := 45.0`, `KareOlcer.OLCUM_SURESI := 2.0`;
  `static func bulaniklik_acilsin_mi(ortalama_fps: float) -> bool`.

- [x] **Test yaz:** *(atlandı — bulanıklık kullanıcı kararıyla kaldırıldı)* eşik altı → false, üstü → true; duman: `_zayif_cihazda_bulaniklik_kapanir()`
  (ölçer 30 FPS'lik karelerle beslenir → bulanıklık yerine koyu örtü).
- [x] **Kırmızı → uygula → yeşil.** *(atlandı — bulanıklık kullanıcı kararıyla kaldırıldı)* Menüye her girişte ilk OLCUM_SURESI ölçülür; eşik altıysa
  oturum boyunca bulanıklık kapalı, yerine `arka_plan` renginde yarı saydam örtü.
- [x] **Ölçüm:** Görev 1'deki iki senaryo Poco Pad'de tekrar. Darboğaz varsa §17.4'teki sırayla
  (60 FPS sınırı → `Ok.IZ_NOKTA_SAYISI` azaltma → zayıf cihazda parlama varsayılan kapalı), her biri
  ölçümle doğrulanır; değişmeyen bir düzeltme geri alınır.
- [x] **Bitiş:** tam koşu + duman + tablet; §17.8'de önce/sonra sayıları; kullanıcıya özet.

### Görev 8: Zayıf cihaz için ek optimizasyon (kullanıcı: "yapabildiğin en iyi optimizasyon")
Tek test cihazı güçlü bir tablet olduğundan zayıf telefonu ölçemeyiz; bu yüzden ölçümden bağımsız,
riski düşük iyileştirmeler de uygulanır. Her biri ayrı yapılır, testler geçer, tablette FPS düşmez.
- [x] **Kare hızı sınırı:** `project.godot` → `application/run/max_fps=60` ve dikey senkron açık
  (pil ve ısınma; 120 Hz ekranlarda boşa çizim yok).
- [x] **Gereksiz yeniden çizim:** `queue_redraw()` yalnızca bir şey değişince (`arena_cizim.gd`,
  `kalkan.gd` her karede çağırıyorsa koşula bağla). Oklar zaten her karede çizilmek zorunda.
- [x] **Ok izi:** `Ok.IZ_NOKTA_SAYISI` 32 → 16 dene; ekran görüntüsünde iz kırık görünmüyorsa kalsın.
- [x] **Işıma dokuları:** `Isima` dokuları bir kez kurulur (doğrula); her karede yeni `Gradient`
  ya da dizi üretilmesin (`ok.gd` `_iz_ciz` içindeki `PackedColorArray`/`PackedVector2Array`
  ayırmalarını okun üyesinde tekrar kullan).
- [x] **Silinen düğümler:** okların, kıvılcımların `queue_free` ile temizlendiğini, uzun oyunda
  düğüm sayısının artmadığını duman testine ekle (`get_child_count()` 3 dakikalık koşuda sınırlı).
- [x] **Android dışa aktarım:** sürüm derlemesi (`--export-release`) için ayarlar: yalnızca
  `arm64-v8a` mimarisi (boyut), `ETC2/ASTC` sıkıştırma açık.
- [x] **Bitiş:** tam koşu + duman + tablet; yapılanlar ve tabletteki FPS §17.8'e.

# Öğretici kartları yenilemesi: tek düzen, adım göstergesi, izlerken kart kalır

Tarih: 2026-12-14 · Planlayan: Claude · Uygulayan: Gemini 4 Neon (Antigravity)

## 0. Başlamadan önce (zorunlu)

1. `CLAUDE.md` ve `docs/PLAN.md` (§25–26 öğretici) dosyalarını oku. Kurallar bu plandan önce gelir:
   - Sabit piksel kullanılmaz, her ölçü kısa kenar `s` ile hesaplanır.
   - Renkler yalnızca `Tema.renk(...)` ile alınır.
   - Metinler `tr()` ile gelir; yeni anahtarlar TR+EN olarak eklenir.
   - Adlandırma ve yorumlar Türkçe yazılır.
   - Bir oyun ayarı sayısı tek yerde, `const` olarak durur.
2. Test komutları `CLAUDE.md` → "Araçlar" bölümünde. Çalışırken yalnızca ilgili testleri çalıştır. Tam
   koşu en sonda bir kez yapılır.
3. Önce şu dosyaları baştan sona oku: `scriptler/ogretici.gd`, `arayuz/hud.gd` (öğretici kısmı: `tanitim*`,
   `gec_*`, `_tanitimi_yerlestir`, `_gec_yerlestir`, `_kart_zemini_stili`, "Sıra sende!"),
   `scriptler/oyun.gd` (`_ogretici_karti_goster`, `_ogretici_durumu_uygula`, `_deneme_*`),
   `scriptler/hayalet_gosterim.gd`.
4. Commit atma. İki adımın her birinin sonunda dur, tablette test et ve kullanıcıya nasıl test edeceğini
   Türkçe anlat.

## 1. Sorun (kullanıcı: "kötü görünüyor, tutarsız")

- Kart her adımda başka bir yerde açılıyor. Tanıtımda ekranın ortasında, arenanın üstüne biniyor. Denemede
  en üstte. Gösterimde kart hiç yok.
- "Geç" düğmesi bir kartın hemen altında, bir sonraki adımda ekranın en altında duruyor.
- Oyuncu kaçıncı adımda olduğunu ve kaç adım kaldığını görmüyor.
- Gösterim (hayalet) sırasında ekranda hiçbir açıklama yok, oyuncu neyi izlediğini bilmiyor.
- Görev satırı ("Dört yöne de kaydır.") düz sarı bir yazı; ilerleme göstermiyor.

## 2. Hedef tasarım (kullanıcıya önizlendi)

Bütün öğretici adımlarında **aynı düzen** kullanılır:

- **Kart hep üstte**, mevcut `ust == true` konumunda: güvenli alanın üstünde, duraklat tuşuyla
  çakışıyorsa onun altında. Arena ve çekirdek hiçbir adımda kartın altında kalmaz.
- **Alt düğme hep ekranın en altında**, ortada ve aynı boyda (mevcut `_gec_kart_altinda == false` yolu).
  "Geç"in kartın altına gelmesi tamamen kaldırılır.
- Kartın içeriği yukarıdan aşağı şöyle sıralanır:
  1. **Üst etiket satırı:** Solda küçük, harf aralıklı, büyük harfli bir etiket: tanıtımda `ÖĞRETİCİ`,
     denemede `DENE`, gösterimde `İZLE`. Sağda adım sayacı `2 / 4`. Renk `Tema.renk("kalkan")`.
  2. **Başlık:** Mevcut eğik başlık stili aynen kalır (`_egik_baslik_stili`).
  3. **Açıklama:** `yazi` rengi, %80 opaklık.
  4. **Görev şeridi** (yalnızca denemede): `vurgu` renginde, `vurgu` %13 opaklık zeminli, köşeleri
     yuvarlatılmış bir şerit. Solda görev metni, sağda sayaç (`2/4`: yapılan yön / 4).
  5. **İlerleme çizgisi:** Kartın en altında, adım sayısı kadar eşit parçaya bölünmüş ince bir çizgi.
     Geçilen ve o anki adımın parçaları `kalkan`, kalanlar `kilavuz` rengindedir. Gösterim adımında o
     adımın parçası, gösterimin ilerlemesine göre soldan sağa dolar.
- **Kart zemini:** `arka_plan_ic` %93 opaklık. Kenar `kalkan` %55 opaklık, kalınlık mevcut
  `KART_ZEMIN_KENAR`. Köşe yarıçapı mevcut sabitin 1.5 katı. Hafif ışıma için
  `StyleBoxFlat.shadow_color = kalkan %20` ve `shadow_size` kısa kenarın %1.5'i. `Tema.parlama`
  kapalıysa gölge 0 olur.
- **Alt düğme:**
  - Tanıtım kartlarında yazısı **"Devam"** olur ve dolu çizilir (`kalkan` zemin, `arka_plan` yazı).
  - Deneme ve gösterimde yazısı **"Geç"** olur ve çerçeveli çizilir: zemin saydam, kenar ve yazı
    `kalkan`.
  - İlk `ASGARI_KART` saniyesinde düğme pasif kalır, mevcut davranış korunur.
- **Gösterimde kart kaybolmaz.** Etiket `İZLE` olur; başlık ve açıklama aynı kalır. "Sıra sende!"
  anında kart kapanır (mevcut davranış).
- **Geçişler:** Kart ilk açılırken yukarıdan kısa kenarın %2'si kadar kayarak 0.25 sn'de belirir. Adım
  değişince kart yerinde kalır; yalnızca metinler 0.15 sn'de solup yenisi belirir. Kart titremez,
  zıplamaz.

## 3. Adım 1: Adım bilgisi ve tek düzen

### 3.1 `scriptler/ogretici.gd`
- `func adim_no() -> int`: o anki adımın 1 tabanlı sırası. SIRA_SENDE adımı sayılmaz.
- `func adim_sayisi() -> int`: `_adimlar` içinde SIRA_SENDE dışındaki adımların sayısı. TEMEL için 4
  (kart, deneme, kart, gösterim), saldırı öğreticileri için 2 (kart, gösterim) olur. HALKA ve MAVI_OK
  dahil her öğretici için bu yolla hesaplanır, elle yazılmaz.
- `func deneme_sayisi() -> int`: `_deneme_yapilan.size()`.
- **Test:** `testler/test_ogretici.gd` (yoksa oluştur). TEMEL'de ilk adım 1/4, `gec()` sonrası 2/4.
  Bir saldırı öğreticisi 1/2 ile başlar, gösterimde 2/2 olur.

### 3.2 `arayuz/hud.gd`
- `tanitim_goster(baslik, aciklama, gorev, ust)` imzası
  `tanitim_goster(baslik, aciklama, etiket: String, adim: int, adim_sayisi: int, gorev := "")`
  olarak değişir. Kart her zaman üstte açılır; `ust` parametresi ve orta konum mantığı kaldırılır
  (`TANITIM_YUKSEKLIK*` ve "kart+tuş bloğu kalkanın üstünde kalsın" kodu dahil). Artık kullanılmayan
  sabitleri sil.
- Kartın içine iki yeni düğüm ekle: üst satır için iki `Label` (etiket ve sayaç) ve ilerleme çizgisi
  için `_draw()` ile çizen küçük bir `Control` (`TanitimIlerleme`). Bu Control'e
  `parca_sayisi`, `dolu` (tamamlanan parça) ve `ara_oran` (o anki parçanın doluluğu, 0–1)
  değişkenlerini ver.
- Görev şeridi: mevcut `tanitim_gorev` etiketi bir `PanelContainer` (ya da Panel + Label) içine alınır,
  sağına sayaç `Label`ı eklenir. Yeni fonksiyon: `func gorev_sayaci(yapilan: int, toplam: int)`.
- `func tanitim_etiketi(etiket: String, adim: int)`: kart açıkken etiketi ve sayacı değiştirir, metin
  geçişini oynatır.
- `func tanitim_ilerleme(oran: float)`: gösterimde o anki parçanın doluluğunu ayarlar.
- `gec_goster(kart_altinda)` yerine `alt_dugme_goster(devam: bool)` gelir. `devam` true ise "Devam" ve
  dolu stil, false ise "Geç" ve çerçeveli stil. Konum her zaman ekranın altında. `_gec_kart_altinda`
  ve ona bağlı kod silinir.
- Kart zemini ve geçiş animasyonu yukarıdaki §2 tarifine göre yapılır. Bütün oranlar dosyanın
  başındaki sabitlerde durur (ör. `KART_KAYMA := 0.02`, `KART_ACILIS := 0.25`, `METIN_GECIS := 0.15`,
  `GOREV_ZEMIN_ALFA := 0.13`, `KART_GOLGE := 0.015`).

### 3.3 `scriptler/oyun.gd`
- `_ogretici_karti_goster()` artık etiket, adım no ve adım sayısını da gönderir. TANITIM →
  `tr("OGRETICI_ETIKET")`, DENEME → `tr("OGRETICI_DENE")`, GOSTERIM → `tr("OGRETICI_IZLE")`.
- `_ogretici_durumu_uygula()`:
  - TANITIM: kart ve `alt_dugme_goster(true)`.
  - DENEME: kart (görevli) ve `alt_dugme_goster(false)`.
  - GOSTERIM: `hud.tanitim_gizle()` **çağrılmaz**. Kart `İZLE` etiketiyle kalır ve
    `alt_dugme_goster(false)` çağrılır.
  - SIRA_SENDE: kart gizlenir (mevcut).
- Denemede her yeni yön yapıldığında `hud.gorev_sayaci(ogretici.deneme_sayisi(), Ogretici.DENEME_YON_SAYISI)`.
- Gösterimde her karede `hud.tanitim_ilerleme(oran)`. Oranı `hayalet_gosterim.gd`'den al: gösterimin
  geçen süresi / toplam süresi. Böyle bir değer yoksa ekle (`func ilerleme() -> float`). Bulunamazsa
  `geçen / Ogretici.AZAMI_GOSTERIM` kullan.
- Gösterim sırasında kart, hayalet çizimlerinin (dokunuş halkası, oklar) üstünü örtmemeli. Gösterimin
  ilk oku kartın altında kalıyorsa kullanıcıya bildir, kendi başına arena yerleşimini değiştirme.

### 3.4 Çeviri (`ceviri/metinler.csv`)
`OGRETICI_ETIKET` (Tutorial / ÖĞRETİCİ), `OGRETICI_DENE` (Try it / DENE),
`OGRETICI_IZLE` (Watch / İZLE), `OGRETICI_DEVAM` (Continue / Devam). Ekledikten sonra `--import` çalıştır.

### 3.5 Testler
- `test_ogretici.gd` (yukarıdaki maddeler).
- HUD testleri (`ls testler | grep -i hud`) ve `duman_durum.gd`. Öğretici akışını sınayan mevcut
  testler `gec_goster` veya `tanitim_goster` imzasına bağlıysa yeni imzaya güncelle; testin amacını
  değiştirme.
- Yeni test: 720×1559 (telefon dikey), 1559×720 ve 1280×800 ekranlarda, bütün adımlarda kartın alt kenarı
  arena kalkan çemberinin üst ucunun (`merkez.y - kalkan_yaricapi`) üstünde kalmalı. Alt düğmenin
  konumu adımlar arasında değişmemeli.

**Bu adımın sonunda:** APK'yı tablete yükle ve dur. Tablette ayarlardan "Öğreticiler → Sıfırla" yapıp
yeni oyun başlatılarak test edilir.

## 4. Adım 2: Cila

- Kartın ilk açılış animasyonu ve metin geçişleri (§2) yapılır.
- Denemede, yapılan yöne ait ok işareti (mevcut `_deneme_isaretlerini_guncelle`) yandığı an küçük bir
  "pop" yapar: 0.15 sn içinde 1.25 katına büyüyüp geri döner. Görev sayacı aynı anda `vurgu` renginde
  kısa bir parlama yapar.
- Dört yön tamamlanınca görev şeridi 0.3 sn boyunca `kalkan` rengine döner ve sayaç yerine ✓
  gösterilir. ✓ işareti `_draw()` ile iki çizgi olarak çizilir, font karakteri kullanılmaz.
- Kart sesi: kart ilk açıldığında mevcut `Ses.an_cal("kart")` çalar. Adım değişimlerinde
  `Ses.cubuk_tiki(adim_no)` çalar (mevcut, yükselen kısa nota). Yeni ses dosyası üretilmez.

**Test:** İlgili testler, ardından tam koşu (`calistir.gd`, `duman_oyun.gd`, `duman_durum.gd`).
`docs/PLAN.md`'ye kısa bir "§51 Öğretici yenilemesi" bölümü ve İlerleme satırı ("Gemini Neon uyguladı")
ekle. APK'yı tablete yükle ve dur.

## 5. Kapsam dışı

- Öğretici metinlerini, adım sırasını ve hayalet gösterimin kendisini değiştirmek.
- Yeni öğretici eklemek.
- Arena ve kalkan yerleşimini değiştirmek.

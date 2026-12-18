# TheShield — Tasarım ve Plan

> Bu dosya projenin tek doğruluk kaynağıdır. Kararlar burada; ilerleme §10'da.
> **Bitmiş bölümler (§10 eski liste, §11–47, §49, §50) `docs/PLAN-arsiv.md`'de** (2026-12-17);
> numaraları değişmedi. Gerekmedikçe arşivi okuma; önce aşağıdaki "Kalıcı kararlar özeti".
> "(Claude'un kararı)" ile işaretli maddeler konuşmada önerilen ve itiraz edilmeyen,
> gerektiğinde değiştirilebilecek varsayılanlardır.
> Bölümler tarih sırasıyla eklenir; iki bölüm çelişirse **sonraki bölüm geçerlidir**.
> Kaldırılan özelliklerin (Siyah-beyaz tema, ses stili seçimi, Kademe Atla, test kısayolu)
> eski kuralları belgeden silindi (2026-12-11).

## 1. Amaç ve neden

TheShield, Undertale'deki Undyne savaşının "yeşil ruh" bölümünden ilham alan bir
Android refleks oyunu. Ortada bir kalp var, dört yönden oklar geliyor, oyuncu kalkanı
doğru yöne çevirerek okları blokluyor.

Proje ~12 ay önce yarım kaldı; en büyük sebebi oyunun tek bir ekran boyutuna göre
yazılmış olması ve telefonda keyifsiz hissettirmesiydi. Şimdiki hedef:

1. **Önce çalışan, sahibinin gurur duyacağı bir oyun.**
2. **Her cihazda oynanabilir** (telefon, tablet; dikey ve yatay).
3. İleride **Play Store**'a çıkabilecek temelde olması (ama şimdilik mağaza işleri yok).

Ana test cihazı: **Poco Pad** (tablet, ~16:10, genelde yatay tutuluyor).

## 2. Hedefler, hedef olmayanlar, anti-hedefler

**Hedefler**
- Sonsuz mod: zorluk yumuşakça artar, amaç rekor kırmak.
- Tepki süresi **her cihazda aynı** olmalı (ekran boyu oyunu değiştirmemeli).
- Kontrol anında tepki vermeli (parmak kalkmayı beklememeli).
- Modern, sade, kodla çizilmiş görünüm; seçilebilir temalar.
- İyi oynayan biri **birkaç dakika** dayanabilmeli; ~3. dakikada iyi oyuncu bile zorlanmalı.

**Hedef olmayanlar (bu aşamada)**
- Market, reklam, satın alma, liderlik tablosu, hesap sistemi.
- Müzik.
- Ok desenleri (2. aşama — aşağıda).
- Play Store yayın hazırlığı (imzalama, ikon, gizlilik politikası) — sonra.

**Anti-hedefler (çalışsa bile başarısızlık sayılır)**
- Oyuncunun tepki vermek yerine **renk/kural okumak** zorunda kalması.
- Cihaza göre okların farklı sürede gelmesi.
- Kalkanın gecikmeli dönmesi.
- Kalabalık, PNG yığını arayüz.

## 3. Kısıtlar

- Motor: **Godot 4.7** (yerelde `Godot_v4.7.2-stable_win64`), renderer **GL Compatibility**.
- Hedef platform: **Android**. Masaüstünde test için klavye de çalışmalı.
- İki ekran yönü desteklenir; oyun sırasında yön değişirse oyun **duraklar**.
- Görseller kodla çizilir; PNG'ler kaldırılır.

## 4. Değerlendirilen yaklaşımlar

| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Aynı projede temiz baştan yazım** ✅ seçildi | Kararların çoğu eski kodu zaten siliyor; temiz, küçük dosyalı yapı 2. aşamayı kolaylaştırır | İlk adımlarda oyun "eksik" görünür |
| B) Mevcut kodu adım adım dönüştürmek | Her an eski oyunun daha iyi hali elde | Sonunda silinecek kodu düzeltmekle uğraşılır; tek dev dosya kalır |
| C) Ayrı yeni Godot projesi | — | Git zaten eski hali saklıyor; iki proje kafa karıştırır |

Eski sürüm git'te `eski-surum` etiketiyle saklanır. (Claude'un kararı) Etiket son eski
commit olan `eda0342`'ye konur; yeniden yazım mevcut `refactor` dalında yapılır.
`main`'e ne zaman birleştirileceğine o zaman birlikte karar verilir.

## 5. Oyun tasarımı (karar verilenler)

### 5.1 Çekirdek döngü
- Ekranın ortasında **kalp**, önünde 4 yöne dönebilen **kalkan** (kalbin önünde kalın bir yay).
- **Tek tip ok.** Renk yok, özel kural yok. Çeşitlilik hız ve ritimden gelir.
- **Tek vuruşta ölüm:** Kalkan dışından kalbe değen ok oyunu bitirir.
- **Skor = bloklanan ok sayısı.** Çarpan yok.
- **Rekor skor** cihazda saklanır.

### 5.2 Koruma halkası
- Her **25 başarılı blokta** kalbin etrafında bir halka oluşur.
- Halka kalbe değen **bir oku yutar**, sonra kaybolur (ses + kısa efekt).
- En fazla **1** halka birikir. (Claude'un kararı: halka aktifken sayaç durur; halka
  kullanılınca 0'dan tekrar sayılır.)

### 5.3 Kontroller
- **Hızlı kaydırma:** Ekranın herhangi bir yerinde parmak bir yöne ~**6 mm** hareket ettiği
  **anda** kalkan o yöne döner; parmağı kaldırmak gerekmez. Dönüşten sonra referans nokta
  parmağın o anki yerine taşınır, böylece parmak kalkmadan yön değiştirilebilir.
- **Her parmak ayrı takip edilir** (son gözden geçirmeden sonra kararlaştırıldı): ekranda
  duran bir parmak (ör. tableti tutan başparmak) diğer parmağın kaydırmasını engellemez;
  hangi parmak eşiği geçerse kalkanı o çevirir.
- Android geri tuşu: oyunda duraklatır, pause ekranında devam eder, Game Over'da menüye
  döner, menüde çıkar. Pause'dan Menü/Tekrar ile bırakılan koşunun skoru rekora sayılır.
  (Claude'un kararı: eşik milimetre cinsinden, ekran DPI'ı ile piksele çevrilir; DPI
  okunamazsa kısa kenarın ~%4'ü.)
- Yön, hareketin baskın eksenine göre seçilir (yatay mı dikey mi).
- Masaüstü: ok tuşları ve WASD.

### 5.4 Ekrana uyum (en önemli mantık düzeltmesi)
- Her şey **ekran merkezine** ve **kısa kenara** göre hesaplanır; sabit piksel koordinatı yok.
- Oklar kalbin etrafındaki görünmez bir **doğma çemberinden** gelir; yarıçap kısa kenara
  göre belirlenir. Dört yön **eşit mesafede**.
- Ok hızı "çemberden kalbe kaç saniyede ulaşır" (**varış süresi**) olarak tanımlanır.
  Böylece tepki süresi her cihazda aynıdır.
- Uzun kenardan gelen oklar ekranın içinde belirir; belirmeden kısa süre önce o noktada
  **parıltı/uyarı** gösterilir (tüm yönler için aynı).
- Arayüz (skor, pause) köşelere sabitlenir ve çentik/güvenli alanı (safe area) dikkate alır.
- (Claude'un kararı) Godot ayarı: `stretch/mode = canvas_items`, `aspect = expand`,
  taban boyut **720×720** — böylece her yönde kısa kenar 720 birim olur ve arayüz
  ölçeği tutarlı kalır. Ekran yönü: `sensor` (iki yön).

### 5.5 Zorluk eğrisi
- Zaman tabanlı, sürekli ve yumuşak artış: hem varış süresi kısalır hem ok sıklığı artar.
  (2026-12-18'den beri ana oyunda süre yerine skordan hesaplanan eşdeğer saniye, §64.)
- Başlangıç rahat; ~3 dakikada iyi oyuncu zorlanır. Sayılar tek bir yerde durur ve test
  ederek ayarlanır.
- (Claude'un kararı, başlangıç değerleri) Varış süresi **1.6 sn → 0.7 sn**, ok aralığı
  **1.1 sn → 0.4 sn**, ~180 saniyede tabana yaklaşır. Farklı yönden art arda gelen iki ok
  arasında, kalkanı çevirmeye yetecek **asgari bir boşluk** korunur.
- Belirli eşiklerde kısa bir "Daha hızlı!" bildirimi (opsiyonel, sade).
- (Claude'un kararı) Taban değerlere ulaşınca zorluk orada sabit kalır.
- (Claude'un kararı) Ok belirmeden önceki uyarı parıltısı ~0.3 sn.

### 5.6 Ekranlar
- **Ana menü (§35):** üstte rekor, arkada oyun boyutunda demo; **Oyna / Bölümler / Mağaza** kapsül
  tuşları, köşede Ayarlar ikonu. Kaydırarak başlatma da çalışır. Tema Mağaza → Temalar'dan seçilir.
- **Oyun içi:** skor (sol üst), pause (sağ üst). Pause butonu sadece oyun sırasında görünür.
- **Pause:** devam et, yeniden başla, ana menü. Uygulama arka plana atılınca veya ekran
  yönü değişince otomatik pause. (Claude'un kararı) Devam edince kısa bir 3-2-1 geri
  sayımı olur; klavyede Esc pause yapar. Butonlara dokunmak kaydırma sayılmaz.
- **Game Over:** skor, rekor (yeni rekorsa vurgulu), yeniden başla, ana menü.

### 5.7 Görsel stil ve temalar
- Modern, sade, kodla çizilmiş şekiller. Tüm renkler tek bir tema tanımında toplanır.
- **Neon** (varsayılan): lacivert arka plan, camgöbeği kalkan, pembe kalp, beyaz oklar.
- **Çoklu tema (2026-12-11, Proje 2):** `Tema.TEMALAR` + `Tema.SIRA` = neon, synthwave, zumrut,
  kehribar (hepsi ücretsiz). Seçim `Kayit.tema`'da (`ayarlar/tema`); bilinmeyen/eski değer → neon.
  `Tema.sec(ad)` kaydeder ve `degisti` yayar. Yeni tema = tüm anahtarları dolduran sözlük
  (`test_tema` anahtarları ve okunabilirliği denetler).
  Tema Mağaza'daki Temalar sekmesinden seçilir.
- (Claude'un kararı) Yazı tipi: başlık/skor için mevcut `ArchivoBlack`, geri kalan için
  Godot varsayılan fontu. Diğer fontlar kaldırılır.

### 5.8 Dil
- Oyun **Türkçe ve İngilizce**. Cihaz dili Türkçe ise Türkçe, değilse İngilizce açılır.
- Tüm yazılar en baştan Godot'nun çeviri sisteminden geçer (`tr()` + tek bir CSV tablo);
  scriptlere ekranda görünen metin sabiti yazılmaz.
- Ayarlar → DİL'den elle seçilir (§29, §34); diller çeviri tablosundan okunur (`Kayit.diller()`).

### 5.9 Ses
- Tüm sesler `araclar/ses_uret.py` ile üretilen `.ogg` dosyalarıdır (§18, §33b); hazır `.wav` yok.
- Blok sesi müzikal nota (oka göre: `sesler/oklar/<ok>/`), arka müzik seçili çekirdekten
  (`sesler/cekirdek/<çekirdek>/arka_1..4.ogg`), hız kademesiyle sertleşir (§21).
- Konumsal olmayan oynatıcı (`AudioStreamPlayer`) ve küçük bir havuz; sesler birbirini kesmez.

## 6. Eski koddan kaldırılanlar
Canlar ve kalp göstergesi, 2X/3X çarpanı, yeşil/mor ok, Ghost Mode, acil durum (ulti)
butonu, Level 1-2-3 / "Completed" sistemi, kombo rakam görselleri (hit/Perfect),
boşluk tuşu hilesi, tüm PNG arayüz ve rakam görselleri, kullanılmayan fontlar.

## 7. Kod yapısı (Claude'un kararı, uygulama sırasında netleşir)
- Küçük, tek işi olan scriptler: oyun durumu (menü/oyun/pause/bitti), arena geometrisi ve
  çizim, kalkan, ok, ok üretici + zorluk, girdi, arayüz ekranları.
- Autoload'lar: kayıt (rekor + seçili tema), tema, ses.
- Çarpışma fizik motoru yerine **mesafe + yön** ile hesaplanır: ok kalkan yarıçapına
  geldiğinde kalkan o yöne bakıyorsa blok; bakmıyorsa ok devam eder ve kalbe ulaşırsa
  vuruş. Ok kalkan ile kalp arasındayken kalkan o yöne çevrilirse yine blok sayılır
  (son an kurtarışı). Bu yöntem çözünürlükten bağımsızdır.

## 8. Sonraki aşamalar (şimdi yapılmayacak)
- Daha fazla tema (ör. açık pastel), skorla açılan temalar.
- Play Store hazırlığı (paket adı şu an varsayılan `com.example.theshield`, değişmeli).
- Ayna kalkan yükseltmeleri (daha uzun süre, daha çok ok) — §13.
- **Açılabilir tınılar ve melodiler** (kullanıcı, 2026-12-07): Fiziksel/Neon'a ek tınılar ve
  başka melodiler/akor dizileri; oyunda ilerledikçe açılan "ses kostümleri" — oyunun nasıl
  hissettirdiğini değiştiren, oynamaya devam ettiren özellikler. Üretici (`araclar/ses_uret.py`)
  yeni tını/melodi eklemeye hazır; açılma koşulu ve ekranı o aşamada tasarlanır.
- **İki kişilik mod (asimetrik)** — oyun mekanikleri tamamlandıktan sonra (kullanıcı kararı,
  2026-12-06). Bir telefon saldırır (saldırı/taraf/zaman seçer), öteki kalkanı tutar. İlk
  fikirler: aynı Wi‑Fi'de ENet; oklar ve çarpışma savunanın cihazında, saldıran yalnızca kısa
  komut yollar (gecikme uyarı + uçuş süresine gömülür); §12'deki varışa göre adillik
  karşılanamaz dizileri zaten engeller; saldırana enerji barı, kazanma koşulu ve rol
  değişimli turlar gerekir. Ayrıntılar o aşamanın tasarımında netleşecek.
  Kullanıcı: oyunda **hem tek kişilik hem iki kişilik mod** mutlaka olmalı (ana menüde seçim).
- **Saldırı adının sesle bildirilmesi** (kullanıcı, 2026-12-07): düşünülebilir.
- **Saldırıların daha havalı girişi** (kullanıcı, 2026-12-07): saldırı ortama daha gösterişli girsin.
  Henüz konuşulmadı; §25'e dahil değil.

## 9. Açık konular
- Sayısal değerler (varış süresi, aralık, eşik, yarıçaplar) test edilerek ayarlanacak.
- **Parmakla sürekli döndürme** (kalkanı daire çizerek hep döndürüp okları rastgele yakalamak)
  bilinçli olarak **kalıyor** (kullanıcı, 2026-12-07): "Kuşatma çok zor, onu geçmenin bir yolu
  olur." Engelleme yapılmayacak.

## 10. İlerleme

Görev 0–9 ve 2026-12-14'e kadar tamamlananlar: `docs/PLAN-arsiv.md` §10 ve §50.2. Açık `[ ]` işler §48'de.

- [x] Ses Mimarisi ve Yenileme — Paket 1 (2026-12-15, tasarım: `docs/superpowers/specs/2026-12-15-ses-mimarisi-ve-tasarimi-design.md`, plan: `docs/superpowers/plans/2026-12-15-ses-paket1-mimari-ui-kalkan.md`) — 5 bus (`Master [HardLimiter -1 dB] ← MusicDuck ← Music`, `SFX`, `UI`), `Kayit.muzik_duzeyi` / `efekt_duzeyi` + eski kayıt göçü, Ayarlar'da ayrı Müzik/Efekt kaydırıcıları, HTML dinleme atölyesi (`build/ses_deneme/paket1_ui_kalkan_seri.html`), 9 UI sesi, 0 ms darbeli `kil_payi`, doğal La minör `seri_basamak_1..5` ve temiz `kirilma` (kalkan hareket sesleri tablet denemesinde kullanıcı isteğiyle kaldırıldı). `check_audio_buses.gd` (0 hata), `TUMU GECTI (605 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Zorunlu kontrol öğreticisi (2026-12-16, Claude, tasarım: `docs/superpowers/specs/2026-12-15-zorunlu-kontrol-ogreticisi-design.md`, ayrıntı §56) — 15–20 kişilik denemede oyuncular basılı tutunca kalkanın o açıda kalacağını sandı ve çift dokunuşu anlamadı. Kodla çizilmiş el (`ParmakCizim`), Geç'siz zorunlu adımlar, yanlış harekete anında uyarı, Kıskaç'ta oyun içi "Çift dokun!" hatırlatması.
- [x] Öğretici cilası (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-ogretici-cila.md`, ayrıntı §56.2) — `ParmakCizim` Curve2D kapalı tek silüet + gölge şeridi/tırnak/iç çizgiler, önizleme betiği ve testi; öğretici kartı sadeleşti (eğimsiz başlık, dar/ince kart, sıkı satır, ortalanmış metinler, görev şeridi); 16 metin kısaltıldı; el ve kaydırma izi büyüdü. `TUMU GECTI (612 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Öğretici eli ikonu (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-el-ikonu.md`, ayrıntı §56.2) — Kodla çizilen el kaldırıldı; `ParmakCizim` Google Material Symbols "touch_app" ikonunu (`gorseller/el_touch_app.svg`, Apache 2.0) kullanıyor. `TUMU GECTI (611 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Öğretici yeniden kurgu — geri sarma (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-ogretici-yeniden.md` ve `docs/superpowers/plans/gemini-prompt-ogretici-c-d.md`, ayrıntı §57) — TEMEL 2 adım (`CEVIR → PRATIK`, yanlış yön uyarısı yok, kenarda nabız yayı, el çekirdekten geçmez), kaçan okta ölüm yerine 0,7 sn `GeriSarma`, saldırı öğreticileri `OKUMA (2,2 sn) → GOSTERIM → DENEME` (`SIRA_SENDE` yok, bitince bekleyen saldırı iptal, Geç tüm öğreticiyi atlar; `HALKA`'da DENEME atlanır), kompakt kart + tek sürekli ilerleme çubuğu. `TUMU GECTI (623 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Leveller altyapısı ve Bölümler akordeonu (2026-12-16, plan: `docs/superpowers/plans/gemini-prompt-leveller.md`) — `LevelTablolari` (ilk 3 öğretici level; kalan 17 leveli kullanıcı tasarlayacak), sabit adımlı deterministik `LevelAkisi` (`test_level_tablolari`, `test_level_akisi`), `oyun.gd` tek can + hedef göstergesi (`LevelGostergesi`) + ayrı `LevelSonuEkrani` (bitiş ekranı açılmaz), `Kayit` level ilerleme/deneme/ilk geçiş mavi ok ödülü (`test_kayit`), `BolumlerEkrani` simetrik iki durumlu akordeon (üstte tam genişlikte Leveller bandı ↔ altta Ustalıklar bandı, tek `acilma` 0..1) + 20 kutuluk `LevelIzgarasi` (5×4 / 4×5). `TUMU GECTI (638 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Kalkan paketi (2026-12-17, plan: `docs/superpowers/plans/gemini-prompt-kalkan-paketi.md`, ayrıntı §58) — blok geri tepmesi, Ustalıklarda kıl payı + arka halkalar, tam kalkan kazanma animasyonu ve Kurtarıcı (güçlenmiş) tam kalkan. **Gemini uyguladı.** `TUMU GECTI (654 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Yetenekler (2026-12-18, Claude, dal `yetenekler`, tasarım: `docs/superpowers/specs/2026-12-18-yetenekler-design.md`, plan: `docs/superpowers/plans/2026-12-18-yetenekler.md`, ayrıntı §64) — skora bağlı zorluk (`Ilerleme`), düğmeyle takılan tam kalkan + 4 yükte Kurtarıcı, Zaman Baloncuğu ulti (kopya kalkan, patlama, 1 sn nefes), kademe 2/3/4 kilitleri, kılpayı ×3, yetenek öğreticileri (ISARET), Geç düzeltmesi, `HALKA` öğreticisi kalktı, yetenek sesleri + ulti müzik filtresi. `TUMU GECTI (730 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

## 10a. Kalıcı kararlar özeti (2026-12-18)

Arşivdeki bölümlerden bugün geçerli olan kurallar. Ayrıntı için parantezdeki § arşive bakar.

- **Tam kalkan (halka), ana oyun (2026-12-18, §64):** kendiliğinden gelmez; eski 50/25 blok kuralı ana oyunda yok.
  Kademe 2'den itibaren her 25 blokta düğmeye **kalkan hakkı** gelir (en fazla 1, hak beklerken sayaç durur);
  oyuncu düğmeye (masaüstü/web: **Q**) basınca düğmeden çekirdeğe ışık izi ve halka. Kademe 3'ten itibaren kalkan
  kırılmadıkça her 25 blokta **1 yük** (yük düğmede 4 noktayla görünür, uçan parça yok); **4 yükte düğme HAZIR**,
  basınca Kurtarıcı patlar (§65). Basmadan ok değerse normal kırılır. Kırılınca yükler gider. Kıskaç'ın verdiği hak halkayı yine doğrudan doldurur, var olan güçlenmeyi silmez.
- **Tam kalkan, Ustalık (2026-12-19, §65):** kalkan düğmesi var (ulti yok); blokla düğmeye hak: 5–6. seviye 50,
  7. seviye ve boss 25 blok. Boss girişinde düğmeye hak; boss'ta her 6 blokta 1 yük, 4 yükte elle Kurtarıcı.
- **Ulti (Zaman Baloncuğu):** kademe 4'ten itibaren 100 blokta dolar, düğme / **E**; 10 sn (§64, §65).
- **Kılpayı:** kalkan ve ulti sayaçlarında 3 blok, seride 2 (§64).
- **Hızlı başlangıç (2026-12-19, §66):** ana menüde Ayarlar'ın solunda seçici; rekor 250/500/1000/2000'de
  Hızlı 1–4 açılır, kademe 1–2'yi kısaltır. Skor gerçek, yetenekler kademeyle erken gelir.
- **Zorluk skora bağlı (2026-12-18, §64):** ana oyunda kademe, ok hızı, saldırı ve mavi ok olasılıkları geçen süreye
  değil skordan hesaplanan eşdeğer saniyeye (`Ilerleme.esdeger_saniye`) bağlı; kademe 2/3/4 skor 50/146/278'de
  başlar. Bölüm ve Level kendi sabit hız saniyesini kullanır.
- **Ayna kalkan:** yalnız Kıskaç saldırısı verir, Kıskaç bitince kullanılmayan hak silinir; 8 sn / 6 ok (§43).
- **Ustalıklar (bölümler, `bolum_adi != ""`):** skor, görev sayacı ve ayna hakkı yok (§14.4); kıl payı ve
  seriyle büyüyen arka halkalar var, seri sayısı ve müzik katmanı yok (§58). Tam kalkan yukarıdaki Ustalık satırı (§65).
- **Ustalık uzunluğu:** 7 seviye + boss; boss 3 aşama × [1, 1, 2] dalga (her aşamanın son dalgaları); boss'ta ekran
  kenarı uyarı çerçevesi yok (§62).
- **Tam kalkan animasyonu:** halka takılınca yerinde büyür; yük o çeyreği hemen parlatır (4.de Kurtarıcı parıltısı);
  Kurtarıcı patlamasında 4 skinli parça fırlar, süzülür, hızlanıp çıkar (0,9 sn) (§61, §64, §65).
- **Leveller:** tek can; halka verilmez; deterministik akış (Leveller altyapısı, §10).
- **Seri:** ana oyunda 2. kademeden sayar, her 10'da basamak; kıl payı +2; 10/25/50'de müzik ve halka katmanları;
  ok kaçınca (halka kırılınca) ve Devam'da sıfırlanır (§47, §50).
- **Yayın ve gelir:** önce Google Play, sonra App Store; yalnız oyuncunun seçtiği ödüllü reklam + tek seferlik
  destek satın alımı; zorunlu reklam yok; mağaza sayfasında Undertale/Undyne adı yok (§42).
- **Kaldırılanlar:** mağaza eşyaları (2026-12-14, §43); ritim modu ve Rush E ayrı projede, BeatShield (§37, §49).
- **Arşiv dizini:** §10 İlerleme · §11 2. aşama — Saldırılar · §12 Ok başına hız ve varışa göre adillik (kısa tasarım) · §13 3. aşama — Saldırı kimlikleri ve ayna kalkan (tasarım, 2026-12-06) · §14 4. aşama — Bölümler (tasarım, 2026-12-06) · §15 Canlandırma (kısa tasarım, 2026-12-06) · §16 Ayarlar menüsü (kısa tasarım, 2026-12-06) · §17 Arayüz, logo ve optimizasyon (tasarım, 2026-12-06) · §18 Ses — müzikal kalkan (tasarım, 2026-12-07) · §19 Ekran düzeni — skor kutusu, hız oku, yetenekler, saldırı adı (tasarım, 2026-12-07) · §20 Bölümler ekranı — saldırı dizisi ve saldırı sayfası (tasarım, 2026-12-07) · §21 Hıza göre sertleşen arka tını (tasarım, 2026-12-07) · §22 Bitiş ekranı — kırık kalp ve Ant melodisi (tasarım, 2026-12-07) · §23 Saldırı öğreticileri (tasarım, 2026-12-07) · §24 Bölümler dizisinde sürükleme (tasarım, 2026-12-07) · §25 Hayalet öğretici, Kıskaç uyarısı, Kuşatma ve ölüm müziği (tasarım, 2026-12-07) · §26 Öğretici eki — boş alan, tanıtım kartı, tam kalkan (tasarım, 2026-12-07) · §27 Arayüz Yenilemesi ve 4 Kademeli Ok Renkleri (2026-12-08) · §28 Dinamik Bitiş Müzikleri ve 4 Kademeli Blok Notaları (2026-12-08) · §29 Aşama 1 — Sinematik Bitiş Ekranı, "Ama Reddetti" Kalp Tamiri ve Ayarlar (2026-12-08) · §30 Aşama 2 — Nadir Mavi Ok ve Ana Menü Yenilemesi (2026-12-09) · §31 Oynanış Dengeleme ve Hologram Düzeltmesi (2026-12-09) · §32 3 Sekmeli "Skinler" Mağazası — 6 Çekirdek, 6 Kalkan, 12 Ok ve Mavi Ok Fiyatlandırması (2026-12-09) · §33 Skin Bazlı Parçalanma & Darbe Animasyonları + Kalkan Uç Cilası (2026-12-09) · §34 Tema sadeleştirme, Ayarlar düzeni, Skinler düzeltmeleri, Menü demosu (2026-12-10) · §35 Proje 2: Arayüz ve temalar (2026-12-11, bitti) · §36 Öğreticiler yenilemesi (2026-12-11) · §37 Ritim modu → ayrı proje: BeatShield (2026-12-11) · §38 Tam kalkan kalkan skiniyle aynı stilde (2026-12-11) · §39 Görevler — fikir listesi (taslak, 2026-12-11) · §40 Bölümler 2.0 — seviyeli bölümler ve boss (tasarım, 2026-12-11) · §41 Görevler ve başarımlar (2026-12-12) · §42 Yayın ve gelir kararları (2026-12-12) · §43 Mağaza eşyaları ve ayna yalnız Kıskaç'ta (2026-12-12) · §44 Ödül döngüsü — ilk 5 dakika ve oyun içi tatmin (tasarım, 2026-12-12) · §45 Çekirdek müzikleri yenileme ve İnci düzeltmeleri (fikir, 2026-12-12) · §46 Cila turu ve Kalkan Savurması dolum yeteneği (2026-12-13) · §47 Paket 2 — oyun içi: seri sayacı, kıl payı, ölüm ekranı (2026-12-13) · §49 Rush E modu — özel dal `rush-e` (2026-12-13) · §50 Tatmin paketi — seri şarkıyı kurar (2026-12-13).

## 48. Yol haritası — Paket 2 sonrasından yayına (2026-12-13)

Sıra: **A font → B seri görevleri → C sağ/sol el → D yetenekler → E müzik/İnci → F temizlik → G Paket 3 (yayın)**.
G1 (paket adı) kararı erken verilmeli; kod gerektirmez, diğerlerini beklemez. Her adım sonunda ilgili testler +
tam koşu + `DUMAN GECTI` + `DUMAN DURUM GECTI`, APK tablete, web sürümü telefona. Commit/push kullanıcı isteyince.
**(K)** = kullanıcı kararı gerekir; karar gelmeden o adımın kodu yazılmaz.

### A. Font (yarım gün)
1. Adaylar Google Fonts'tan (OFL lisans), geçici klasöre: gösterişli için Russo One, Chakra Petch, Exo 2 (Black),
   Audiowide; okuma için Exo 2, Saira, Rajdhani. Türkçe denetimi: İ ı Ş ş Ğ ğ Ç ç Ö ö Ü ü glifleri var mı, kesilmiyor mu.
2. Karşılaştırma görseli (`araclar/font_karsilastir.gd`): "Oyun Bitti", "Yeni rekor!", "128", "SERİ 20",
   "Kıl Payı!", "Tekrar", bir ölüm sözü, bir görev açıklaması; koyu zeminde tema renkleriyle. **(K)** seçim.
3. Uygulama: `Fonts/` altına yalnız seçilenler + `OFL.txt`. `ArayuzStil.BASLIK_FONTU` ve `IkonCizim.YAZI_FONTU`
   tek yerden; okuma fontu için `ArayuzStil.GOVDE_FONTU` + proje varsayılan teması (`gui/theme/custom_font`):
   söz, açıklamalar, ayarlar, öğretici kendiliğinden değişir.
4. Sığma: `test_arayuz_stil`, `test_bitis_ekrani`, `test_gorev_kuyrugu`, `test_skinler_ekrani`, `test_yerlesim`;
   gerekirse yazı oranları düzeltilir. Menü, ölüm, mağaza, görevler, ayarlar dikey + yatay ekran görüntüsüyle kontrol.
- Bitti: tüm ekranlar yeni fontla, taşma yok, web + tablette bakıldı.

### B. Seri görevleri (yarım gün)
1. `Gorevler`'e kademeli satır "tek oyunda en uzun seri": **(K)** hedefler — öneri 20 / 40 / 70 / 100; ödül öneri
   2 / 3 / 5 / 8 mavi ok (diğer kademelerle aynı ölçek).
2. Ölçüm: `SeriSayaci` koşudaki en yükseği tutar; ölümde `Kayit.sayac_en_az("seri_tek", n)`. Devamla dirilince
   seri sıfırdan başlar, koşunun en yükseği korunur.
3. Bildirim mevcut oyun içi görev kutusuyla, o an. Çeviri `GOREV_SERI_*` TR + EN.
4. Testler: `test_seri_sayaci` (en yüksek), `test_gorevler` (kademe/ödül), duman: 20 seri → görev biter.
- İsteğe bağlı **(K)**: ölüm ekranında küçük "En uzun seri 34" satırı.

### C. Sağ el / sol el ayarı (yarım gün)
1. Ayarlar'a "Kontroller: Sağ el / Sol el" (`Kayit.sol_el`, varsayılan sağ el).
2. `Yerlesim.hud()` alt köşe düğmelerinin (Savurma, D'deki yetenekler) tarafını tercihe göre verir; skor kutusu,
   duraklat ve seri yerinde kalır.
3. `test_yerlesim`: iki tercihte düğmeler ekran içinde, ok koridorlarına ve birbirine binmiyor.

### D. Yetenekler (tasarım + 1–2 gün)
Bugünkü kararlar: oyundan önce seçilir, bir oyunda en çok 2, düğmeler alt köşede (C'ye göre), Kalkan Savurması
bu sisteme taşınır.
1. Tasarım konuşması **(K)**:
   - Liste: Savurma (var), 3'lü kalkan dalgası, yavaşlatma; başka aday: kısa süreli geniş kalkan, tek ok silme.
   - Dolum: Savurma gibi blokla mı, oyun başına sabit hak mı.
   - Açılma: mavi okla mı, görevle mi; başlangıçta hangisi açık.
   - Seçim yeri: Oyna'ya basınca küçük seçim şeridi mi, menüde kalıcı seçim mi.
   - Bölümler'de olacak mı (öneri: hayır; bölüm zorluğu korunur).
2. İskelet: `scriptler/yetenekler.gd` (tanımlar ve sayılar tek yerde), `arayuz/yetenek_dugmesi.gd` (Savurma
   düğmesinden genelleştirilir), seçim arayüzü, `Kayit` alanları, çeviriler.
3. Her yetenek ayrı küçük adım: mantık + `_draw` çizimi + ses + `test_yetenekler` + duman.
- Bitti: 2 düğme alt köşede, seçim kalıcı, sol elde yer değiştirir, öğretici bir kez anlatır.

### E. Müzik ve İnci (§45'in kalanı, yarım gün)
1. Çekirdek müzikleri oyunda deneme olarak duruyor → **(K)** hangisi kalıcı, hangisi değişecek.
2. İnci ölümü: çatlama yerine kararma, geri sarınca aydınlanma (`cekirdek_cizim.gd`) + test.

### F. Temizlik (1–2 saat)
- PLAN.md'deki eski "tablette deneme" maddeleri: oynanmış olanlar kapatılır, açık kalanlar tek listede.
- Kullanılmayan kod ve çeviri anahtarı taraması.
- Ses boyutu: ok notaları 6,4 MB; ogg kalitesi düşürülürse indirme küçülür (kulakla karşılaştırma, **(K)**).

### G. Paket 3 — yayına hazırlık
**G1. Paket adı ve oyun adı (K, hemen):** şu an `com.example.$genname`; Play kabul etmez ve yayından sonra
değişmez. Biçim önerisi `com.<ad-ya-da-stüdyo>.theshield`. Mağaza adı Undertale/Undyne çağrışımı taşımamalı.
Android'de paket değişince cihazdaki kayıt sıfırlanır (yayından önce sorun değil).

**G2. Sürüm derlemesi:**
- Yükleme anahtarı (keystore) oluşturulur, **repo dışında** saklanır, kullanıcıda yedeği olur; Play App Signing açılır.
  Şifreler koda ve commit'e girmez.
- Export: paket adı, `version/code` her yüklemede +1, `version/name` 1.0.0, hedef SDK Play'in o günkü şartına göre,
  arm64 (+ armeabi-v7a eski telefonlar için **(K)**), Gradle build ile **AAB**.
- `internet` izni reklam için açılır; başka izin yok.
- Ölçüm: indirme boyutu, açılış süresi, orta seviye telefonda FPS.

**G3. Reklam (AdMob, yalnız ödüllü, §42):**
- Godot 4 AdMob eklentisi (Gradle build gerekir), geliştirmede test reklam kimlikleri.
- Yerler: ölünce "Videoyla devam" (ana oyunda oyun başına 1, mavi okla devamın yanında; Bölümler'de yok) ve
  günde 2 video → mavi ok **(K: video başına 2 mi 3 mü)**. Reklam yüklenmemişse düğme görünmez.
- Rıza penceresi (Google UMP) AB/TR için; kişiselleştirilmemiş reklam seçeneği.
- Web sürümünde reklam yok.

**G4. Satın alma:** tek seferlik "Geliştiriciyi destekle" (özel skin): Google Play Billing eklentisi, satın almayı
geri yükleme, test hesabıyla deneme. **(K)** fiyat ve verilecek skin.

**G5. Mağaza sayfası ve yasal:**
- 512 px ikon (`ikon.svg`'den), 1024×500 öne çıkan görsel, telefon + tablet ekran görüntüleri (araçla),
  kısa/uzun açıklama TR + EN.
- Gizlilik politikası sayfası (reklam kimliği; GitHub Pages'te), veri güvenliği formu, içerik derecelendirme,
  hedef yaş 13+.
- Gelir başlamadan mali müşavir görüşmesi (§42).

**G6. Kapalı test ve yayın:** Play Console bireysel hesap (25 $). Yeni bireysel hesaplarda üretime çıkmadan önce
kapalı test şartı var (tester sayısı ve süre o gün Console'dan kontrol edilir; bilinen ~12 kişi, 14 gün).
Testçiler arkadaş çevresinden, kısa geri bildirim formuyla. Sonra üretim; tutunma iyiyse App Store (§42).

### 48.1 İlerleme
- [ ] G1 paket adı + oyun adı (K)
- [x] A font (2026-12-13): Exo 2 seçildi (`Fonts/Exo2-Variable.ttf` + `Exo2-OFL.txt`); başlık/sayı/tuş
  `Fonts/baslik.tres` (ağırlık 800), okuma fontu proje teması `Fonts/govde.tres` (500), ölüm sözü 700. Archivo Black
  silindi. Karşılaştırma: `araclar/font_karsilastir.gd`, görseller `docs/font-secimi/`; `olum_goruntu.gd` aday fontla
  menü/ayarlar/mağaza/görevler/ölüm çeker. Aynı turda: seri ve kıl payı düz yazı, sırayla 30° sol/30° sağ/40° sol/
  40° sağ açıyla iner; seri notası 5. basamaktan sonra orta perdede döner (incelmez), her 50'de akor; ölüm sözü
  büyüdü + pankart şeridi (uç elmaslar, geçen ışık, koyu ince kenar); üst alan kırık çekirdeğe biraz yaklaştı.
- [x] B seri görevleri (2026-12-13): `GOREV_SERI_1..4` (sayaç `seri_tek`, tek oyunda en uzun seri, ekrandaki
  basamak): 20 / 40 / 70 / 100 → 2 / 3 / 5 / 8 mavi ok; adlar Zincirleme / Kesintisiz / Duvar Gibi / Geçilmez.
  Görevler sekmesinde Kademe satırının hemen altında. Duman: 1. kademede sayılmaz, 2. kademede 20 blokta biter.
  Aynı satırda devamı (imkânsızlar): `GOREV_SERI_5..7` 200 / 500 / 1000 → 12 / 25 mavi ok / **Katana kalkanı**
  (Dokunulmaz / Yaşayan Efsane / İmkânsız). Katana (ilk denenen Şimşek'in yerine, kullanıcı isteği): satılmaz
  (`fiyat -1`); 90° yayın kendisi kavisli kılıç — sivri uç, parlak ağız + dalgalı hamon, koyu sırt, altın tsuba,
  kırmızı sargılı sap, namluda süzülen ışık; tam kalkan halkası çelik + hamon + 4 sargı. Kilit yazısı skine özel
  (`SKIN_GOREV_KILIDI_<AD>`).
- [ ] C sağ/sol el
- [x] D yetenekler (2026-12-18): yukarıdaki D taslağı yerine Kalkan düğmesi + yükler + Zaman Baloncuğu ulti, §64.
- [ ] E müzik kararı (K) + İnci kararma
- [x] F temizlik (2026-12-13): planın eski açık maddeleri kapatıldı (oyun o hallerle tablette/telefonda oynandı;
  açık kalan tek liste §48.2). Hiç kullanılmayan 6 tanım silindi (`KALP_PARLAMA_KATI`, `BolumAkisi.boss_dalga_sayisi`,
  `HayaletAkis.uretim_bitti()`, `Odul.AZ_KALDI_ORANI`, `Hud.TANITIM_KAPANIS`, `Ses.STILLER`); proje kökündeki boş
  `pip-*` klasörleri silindi. Çeviri tablosunda ölü anahtar yok (görünüşte kullanılmayanlar ön ek + ad ile kurulur).
  Ses dosyaları adla taranamıyor (adlar parça parça kurulur); boyut küçültme kulakla karşılaştırma ister **(K)**, bekliyor.
- [ ] G2 sürüm derlemesi → G3 reklam → G4 satın alma → G5 mağaza sayfası → G6 kapalı test

### 48.2 Tablette denenecekler (tek liste)
- [ ] Exo 2 fontu bütün ekranlarda (menü, ayarlar, mağaza, görevler, ölüm), dikey ve yatay.
- [ ] Seri ve kıl payı yazılarının 30°/40° açılı inişi; uzun seride seri sesi.
- [ ] Ölüm sözü pankartı (çizgiler, elmaslar, geçen ışık).
- [ ] Seri görevleri (20…1000) ve Katana kalkanı (mağazada kilit yazısı, açılınca kalkan + tam kalkan halkası).

## 56. Zorunlu kontrol öğreticisi (2026-12-16)

- **El çizimi** (`scriptler/parmak_cizim.gd`): işaret parmağı uzatılmış yumruk silüeti, dolgu `yazi`, kontur
  `arka_plan`. Kaydırma ipucu: el belirir → bastırır (halka) → istenen yöne kayar, arkasında `vurgu` renkli ok başlı iz →
  kalkar (`hayalet_gosterim._parmak_ciz`). Çift dokunuş ipucu: el çekirdeğin altında iki kez bastırır, iki halka
  (`cift_ipucu_oynat(dongu)`); Kıskaç hayalet gösteriminde de bu el kullanılır.
- **TEMEL akışı** (`Ogretici`): Kart 1 → **Kalkanı Çevir** (DENEME; yönler rastgele sırayla tek tek istenir, istenen işaret
  büyük/parlak, diğerleri soluk; yalnız istenen yön sayılır) → **Oku Durdur** (yeni `PRATIK`; tek yavaş ok
  `hayalet.pratik_baslat`, oyuncunun gerçek kalkanıyla çarpışır, kaçarsa yenisi gelir, oyun bitmez) → Kart 3 → gösterim →
  Sıra sende. Adım sayısı 5.
- **KISKAC akışı:** kart → gösterim → **Çift Dokun** (yeni `CIFT`; ayna açılınca ayna kalkanı 1 sn görünür, sonra Sıra
  sende). Adım sayısı 3.
- **Zorunlu adımlar** (DENEME/PRATIK/CIFT) Geç tuşu göstermez, `gec()` false, süreyle bitmez.
- **Anında uyarı** (`Hud.ogretici_uyari`): görev şeridi çekirdek renginde yanar, kart sallanır, 1,8 sn sonra görev
  metni döner. Durumlar: 0,45 sn kaymadan basılı tutma (`KaydirmaAlgilayici.durgun_basili`), yerinde tek dokunuş, yanlış
  yön, kaçan ok; Çift Dokun'da tek dokunuş / yavaş ikinci dokunuş ve kaydırma. Oyuncunun parmak izi ve dokunuş halkaları
  zorunlu adımlarda çizilir (`DenemeIsaretleri.iz_ac`).
- **Oyun içi hatırlatma:** `Kayit.kiskac_hatirlatma` (3, `[ogretici] kiskac_hatirlatma`, Öğreticileri sıfırla geri
  getirir): Kıskaç başında bir hak düşer; ayna kapalı ve hak varken ısırık oku yolun %60'ına inince çekirdeğin altında
  "Çift dokun!" (`Hud.ipucu_goster`) + el bir kez. Kıskaç'ta ölünce 1 hak geri gelir (`_olum_say`).
- **Metinler:** `TEMEL_2_METIN/GOREV` yenilendi; `TEMEL_4_*`, `CIFT_*`, `UYARI_*` (6), `IPUCU_CIFT_DOKUN` (TR+EN).
- **Testler:** `test_ogretici` (zorunlu adımlar geçilmez, istenen sıra, 5 adım), `test_kaydirma`
  (`test_durgun_basili_ve_tek_dokunus`), duman `_temel_ogretici_akisi` (Geç yok, yanlış yön uyarısı, pratik oku bloklanır)
  ve Kıskaç öğreticisini bitiren döngüler Çift Dokun'u geçer.

### 56.1 Tablette nasıl denenir
1. Ayarlar → Öğreticileri sıfırla → Oyna → "Geç".
2. **Kalkanı Çevir:** alt tarafta Geç yok. El parlayan yöne kayıyor. Parmağı ekrana basılı tut → "Basılı tutmak işe
   yaramaz" uyarısı, kart sallanır. Bir yere dokun → "Dokunmak yetmez". Yanlış yöne kaydır → "Yanlış yön". Parlayan yöne
   kaydır → işaret yeşillenir, sıradaki yön parlar. Dört yön → Oku Durdur.
3. **Oku Durdur:** bir ok gelir; bekle → "Kaçtı!" ve yeni ok; oka doğru kaydır → bloklanır, sonraki karta geçer.
4. İlk Kıskaç (öğreticiler sıfırken oynamaya devam et): kart → gösterim (el iki kez dokunur) → **Çift Dokun**: tek dokun →
   "İki kez, daha hızlı dokun"; kaydır → "Kaydırma"; çift dokun → ayna kalkanı görünür → Sıra sende.
5. Sonraki 3 Kıskaç'ta ısırık okları yaklaşırken ayna açmazsan "Çift dokun!" yazısı ve el çıkar.

### 56.2 Cila
- **El çizimi** (`scriptler/parmak_cizim.gd`): daire+dikdörtgen yığını kalktı; birim el tek parça kapalı `Curve2D` silueti
  olarak `tessellate()` ile çıkarılıp statik önbellekte tutuluyor. İşaret parmağı ince uçlu (≈0,20 genişlik, ≈0,50 boy),
  sağda avuca kıvrık üç tümsek (alttaki en küçük), solda çapraz başparmak, daralan avuç ve kısa düz bilek; 2 boğum +
  1 avuç iç çizgisi, tırnak hattı (alfa 0,5), sağda gölge şeridi (alfa 0,12). Dolgu `draw_colored_polygon`, kontur
  kapalı `draw_polyline` (`KONTUR * olcek`, antialiased). `EGIM`, `BASINC_KUCULME` korunur; basınçta el uca doğru
  `BASINC_INME = 0.03` boy iner. `araclar/el_onizleme.gd` 4 tema × 3 basıncı `build/el_onizleme.png` olarak çizer
  (oyuna girmez); `testler/test_parmak_cizim.gd` önbellek poligonunu (≥40 nokta, kapalı, üçgenlenebilir, uç orijinde) denetler.
- **El ikonu (2026-12-16):** Kodla çizilen el kaldırıldı; `ParmakCizim` artık Google Material Symbols "touch_app"
  ikonunu (`gorseller/el_touch_app.svg`; Apache 2.0, `gorseller/LISANS.md`) `DOKU` olarak kullanıyor. Tek renkli
  siyah ikon bir kez beyaza çevrilip (`_beyaz_doku`) `modulate` ile `dolgu`/`kontur` rengine boyanıyor; kontur
  8 yönde `boy*0.025` kaydırılarak çiziliyor, parmak ucu `UC_ORANI = (0.3646, 0.1875)`'e oturtuluyor; `EGIM`,
  `BASINC_KUCULME`, `BASINC_INME` korunuyor. `.import`: `svg/scale=4`, mipmaps açık. `test_parmak_cizim` DOKU'yu
  ve UC_ORANI'yı denetliyor; `CLAUDE.md` görsel kuralına istisna eklendi.
- **Kart** (`arayuz/hud.gd`): `_kart_baslik_stili` ile öğretici başlığı eğimsiz ve harf aralığı 0 (`_egik_baslik_stili`
  saldırı adı için kaldı); `TANITIM_AZAMI_EN = 0.85`, `TANITIM_ETIKET_ARALIK = 0.04`, `TANITIM_BASLIK_YAZI = 0.056`,
  `KART_ZEMIN_KOSE = 0.035`, `KART_ZEMIN_PAYI = 0.026`, `KART_KENAR_ALFA = 0.18` (`yazi`), `KART_GOLGE_ALFA = 0.0`,
  `TANITIM_ACIKLAMA_ALFA = 0.72`, `GOREV_ZEMIN_ALFA = 0.10`. Açıklama ve görev yazılarına `SATIR_SIKILIK = -0.08`
  satır aralığı; tüm metin etiketleri ortada (üst etiket/sayaç satırı hariç). Görev metni `yazi`, sayaç `vurgu`.
- **Metinler** (`ceviri/metinler.csv`, `--import`): TEMEL_1/2/3/4, CIFT ve UYARI satırları kısa cümlelerle değiştirildi
  (TR "çekirdek"); `test_ceviri` tablosu yeni metinlere uyarlandı.
- **İpucu** (`scriptler/hayalet_gosterim.gd`): `EL_ORANI = 0.1955` (%15 büyük); kaydırma izi ok başı %25 büyük
  (`IZ_OK_UC`, `IZ_OK_GERI`, `IZ_OK_KANAT`), iz alfası 0.85. Dolgu/kontur çağrıları (`yazi` / `arka_plan`) aynı.
- **Doğrulama:** hedefli 48 test (`test_parmak_cizim test_ogretici test_ceviri test_kaydirma`) geçti;
  `TUMU GECTI (612 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`; `build/el_onizleme.png` üretildi.
- **Tablette deneme:** Ayarlar → Öğreticileri sıfırla → Oyna → "Geç".

## 57. Öğretici yeniden kurgu — geri sarma (2026-12-16)

Plan: `docs/superpowers/plans/deepseek-prompt-ogretici-yeniden.md` (Aşama A–B) ve `docs/superpowers/plans/gemini-prompt-ogretici-c-d.md` (Aşama C–D).

- **Aşama A — TEMEL eğitimi (2 adım):** `Ogretici.basla("TEMEL")` doğrudan `CEVIR → PRATIK` akışıyla açılır (eski 1./3. kartlar, "Önce Parlayan" ve `SIRA_SENDE` kaldırıldı; TEMEL'de Geç yok). `CEVIR`'de `OKUMA_SURESI = 1.2` sn sonra girdi ve el ipucu açılır; ilk istenen yön kalkanın mevcut yönünden farklıdır, sayım algılanan kaydırmaya bağlıdır, istenmeyen yönler sessizce yok sayılır (`UYARI_YON` kalktı). `DenemeIsaretleri` dört ok yerine yalnız istenen kenarda nabız atan yay çizer; `HayaletGosterim._parmak_ciz` eli çekirdeğin üstünden geçirmez. `PRATIK` 3 yavaş tek oku bloklayınca biter.
- **Aşama B — Geri sarma (`scriptler/geri_sarma.gd`, `GeriSarma`):** Öğretici denemesinde ok çekirdeğe değince ölüm/hasar olmaz; kaçan ok sahnede kalır ve `GERI_SARMA_SURESI = 0.7` sn boyunca vurgu örtüsü, 4 yatay VHS şeridi (alfa ≤ 0,25), ortada `GERI_SAR` ("Tekrar!" / "Again!") yazısı ve `Ses.kirilma()` eşliğinde geldiği yola doğru hızla geri akar. Bitince deneme aynı başlangıç durumundan yeniden kurulur (`test_geri_sarma.gd`).
- **Aşama C — Saldırı öğreticileri:** Tüm saldırılarda (KISKAC dahil) akış `OKUMA` (`SALDIRI_OKUMA_SURESI = 2.2` sn) → `GOSTERIM` (hologram) → `DENEME` (`HayaletGosterim.deneme_baslat`: oyuncunun gerçek kalkanı + KISKAC'ta çift dokunuşla açılan deneme aynası). Kaçan okta ölüm yerine `GeriSarma` → `DENEME` baştan kurulur; `DENEME` başarmadan bitmez. `SIRA_SENDE` ve ayrı `CIFT` adımı kaldırıldı; bitince `SaldiriAkisi.saldiri_iptal()` bekleyen gerçek saldırıyı iptal eder ve oyun serbest aralıktan devam eder. Geç tuşu saldırı öğreticilerinde kalır ve tüm öğreticiyi atlar. `HALKA` pasif koruma olduğundan `DENEME` yalnız `HALKA`'da atlandı (`OKUMA → GOSTERIM`); `MAVI_OK`'ta `DENEME` korundu (bloklamak geri sarar, çekirdeğe almak geçer).
- **Aşama D — Kompakt kart ve tek sürekli ilerleme çubuğu (`arayuz/hud.gd`):** `TANITIM_AZAMI_EN = 0.62`, `TANITIM_BASLIK_YAZI = 0.046`, açıklama boyları ×0,85 (`0.0289` / `0.0357`), `KART_ZEMIN_PAYI = 0.02`. Üst etiket ve adım sayacı satırı ("1/5") kaldırıldı; bölümlü çubuk yerine 0–1 arası tween ile yumuşak dolan tek sürekli çubuk (`Hud.tanitim_ilerleme(oran)`, `Ogretici.ilerleme(alt_oran)`) geldi.
- **Doğrulama:** `--import`, tam birim test koşusu `TUMU GECTI (623 test)`, `duman_oyun.gd` (`DUMAN GECTI`) ve `duman_durum.gd` (`DUMAN DURUM GECTI`), `SCRIPT ERROR` yok.

### 57.1 Tablette nasıl denenir
1. Ayarlar → Öğreticileri sıfırla → Oyna: temel eğitim kartı küçülmüş ve tek ilerleme çubuğuyla doğrudan `CEVIR` adımında başlar (Geç yok).
2. 4 yönü kaydır → `PRATIK` başlar; bir oku bilerek kaçır → ölüm olmadan 0,7 sn geri sarma ("Tekrar!") ve aynı okun yeniden gelmesi görülür; 3 oku bloklayınca normal oyun başlar.
3. İlk saldırıda (ve ilk Kıskaç'ta): 2,2 sn okuma → hologram gösterim → gerçek kalkanla deneme (Kıskaç'ta çift dokunuşla ayna açıp ısırıkları karşıla; kaçırırsan geri sarar); bitince "Sıra sende!" çıkmadan serbest aralıktan devam eder. Geç tuşu saldırı öğreticisinin tamamını atlar.

## 58. Kalkan paketi — geri tepme, Ustalık göstergeleri, Kurtarıcı tam kalkan (2026-12-17)

Kullanıcı istekleri (2026-12-17). Uygulama planı ve Gemini prompt'u: `docs/superpowers/plans/gemini-prompt-kalkan-paketi.md`.

1. **Blok geri tepmesi:** blok anında kalkan çekirdeğe doğru kısa itilir (`0.012 × kısa kenar`, `0.12 sn`),
   yaylanıp döner. Yalnız görüntü; ayna kalkan da kendi tarafında tepki verir; art arda bloklarda yeniden başlar.
2. **Ustalıklarda kıl payı + arka halkalar:** ana oyundaki kıl payı (yavaşlama, yazı, parlama, titreşim, ses) ve seri
   katmanına göre büyüyen arka halkalar + blok dalgaları Ustalıklarda da çalışır. İç seri baştan sayar ama sayısı
   gösterilmez; skor, görev sayacı, blokla hak kazanma, müzik katmanı ve süreye bağlı ızgara etkileri Ustalıkta yok.
   Leveller dışarıda (tek can).
3. **Tam kalkan kazanma animasyonu:** 4 çeyrek yay ekran kenarlarından gelip çekirdeğin çevresinde birleşir, ışık
   dalgası + kalkan parlaması.
4. **Kurtarıcı (güçlenmiş) tam kalkan:** tam kalkan varken kırılmadan kademe 1–2'de +50, 3–4'te +25 blok daha →
   kalkan güçlenir (kısa nabız + kalıcı vurgu renkli parıltı, halkada dönen 4 parlak nokta). Güçlü halkaya ok
   değince ok yutulur, halka 4 parçaya ayrılır, parçalar üst/sağ/alt/sol kenara 0,35 sn'de uçar ve kendi
   çeyreklerindeki (±45°) okları temizler. Yalnız ana oyunda kazanılır.

**Varsayılan kararlar (kullanıcı değiştirebilir):** temizlenen oklar skor/seri saymaz; mavi oklar temizlenmez; Kurtarıcı
patlamasında seri normal kırılmadaki gibi **sıfırlanır** (kullanıcı kararı); `tam_kalkan` görev sayacı normal kırılma gibi sayılır.

### 58.1 İlerleme
- [x] Aşama 1 — Blok geri tepmesi (`kalkan.gd`, `oyun.gd`, `test_kalkan`)
- [x] Aşama 2 — Ustalıklarda kıl payı + arka halkalar (`oyun.gd`, `duman_oyun.gd`)
- [x] Aşama 3 — Kazanma animasyonu, güçlenme, Kurtarıcı patlaması (`cifte_kalkan.gd`, `arena_cizim.gd`, `kurtarici.gd`, `oyun.gd`, `test_cifte_kalkan`, `test_kurtarici`)
- [x] Tam koşu: `TUMU GECTI (654 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (`SCRIPT ERROR` yok).

- [x] Claude incelemesi (2026-12-17): Kıskaç'ın verdiği hak (`hak_ver`) halka zaten varken güçlenmeyi siliyordu → halka varsa `guclu` ve sayaç korunur (test güncellendi); Ustalıkta tam kalkan kırılınca hiç görünmeyen seri sayacı için sıfırlanma animasyonu oynuyordu → kapatıldı. `TUMU GECTI (654 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

### 58.2 Tablette nasıl denenir
1. Ana oyunda herhangi bir oku blokla: kalkan bir an çekirdeğe doğru itilip geri döner (menü demosunda da görünür).
2. Ustalıklar → bir ustalık aç: okları son anda karşıla → "Kıl payı!" + yavaşlama; 10/25/50 blok kaçırmadan →
   arkada halkalar çoğalır; skor ve seri sayısı görünmez.
3. Ana oyunda 50 blokla tam kalkan kazan: 4 parça kenarlardan gelip birleşir, ışık dalgası.
4. Tam kalkanı kaybetmeden 50 blok daha (3. kademeden sonra 25): halka parlar, üzerinde 4 nokta döner.
5. Bir oku bilerek çekirdeğe bırak: halka 4 parçaya ayrılıp kenarlara uçar, yoldaki oklar kırılır, mavi oklar kalır.

## 59. Azim, Gardını Al ve Adaletin Mızrağı + 4 Kademe Müzik (2026-12-17)

Kullanıcının yüklediği Undertale esintili 3 görsel, oyunun vektör çizim tarzına uyarlanarak Mağaza'nın en yüksek prestijli (en pahalı) içerikleri olarak eklendi:

1. **Çekirdek — Azim (`"ruh"`, 150 mavi ok):** Çizgisiz, 9×8 düşük çözünürlüklü iri piksel neon yeşil kalp (`#46FF18` + hafif 3D `#159908` derinlik + kontrollü neon parıltı). Kendi 4 kademe senkron müziğine (`sesler/cekirdek/ruh/arka_1..4.ogg`, F minör) sahiptir.
2. **Undertale 2 aşamalı kırılma (`kaybetme.gd`, `bitis_ekrani.gd`, `oyun.gd`):** Ölüm anında ortadan piksel zikzak yarıkla ikiye çatlar ve **Devam Et** butonuna basma süresi bitene kadar çatlak hâlde kalır (süre dolmadan basılırsa "Ama reddetti" ile birleşir). Süre bitince (`devam_suresi_bitti`) veya devam hakkı yoksa `kaybetme.parcalan()` ile 6 yeşil piksel parçaya bölünüp yerçekimiyle dağılır.
3. **Kalkan — Gardını Al (`"ruh"`, 120 mavi ok):** İnce (`0.40 × kalinlik`), düzleştirilmiş 90° mavi yay, keskin köşe ve yayın kirişine tam paralel dümdüz iç kol; ok değdiğinde (`parlama > 0`) **yalnızca eğik yay tarafı** anlık kırmızı (`#FF2424`) parlar, düz iç kol mavi kalır.
4. **Ok — Adaletin Mızrağı (`"mizrak"`, 100 mavi ok):** Uzun, keskin geriye yatık ikiz çentikli, beyaz enerji omurgalı epik camgöbeği mızrak. Gövde her zaman ikonik camgöbeği/mavi kalır; hız kademesi arttıkça (`siradaki_ok_1..4`) yalnızca dış ışığı ve parıltısı renk değiştirir. Kendi 56 notalık metalik blok sesine (`sesler/oklar/mizrak/nota_<midi>_<1..4>.ogg`, La minör 14 nota × 4 kademe, +3 oktav, tiz kulak dengesi ve oyun içi mikse göre kısılmış seviye) sahiptir.

### 59.1 İlerleme
- [x] `cekirdek_cizim.gd`, `ses.gd`, `sesler/cekirdek/ruh/arka_1..4.ogg`: Azim (9×8 piksel kalp, 150 mavi ok) + 4 kademe senkron müzik
- [x] `kaybetme.gd`, `bitis_ekrani.gd`, `oyun.gd`: Undertale 2 aşamalı çatlama → devam süresi bitince parçalanma
- [x] `kalkan_cizim.gd`, `ok_cizim.gd`, `ok.gd`: Gardını Al (120 mavi ok, blokta yalnız eğik tarafı kırmızı) + Adaletin Mızrağı (100 mavi ok, yalnız ışığı kademe renginde)
- [x] `ceviri/metinler.csv` + `--import` (`SKIN_RUH`, `KALKAN_RUH`, `OK_MIZRAK`)
- [x] Testler (`test_cekirdek`, `test_ses`, `test_kaybetme`, `test_kayit`): `TUMU GECTI (657 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (`SCRIPT ERROR` ve `ERROR` yok).
- [x] Hata taraması ve düzeltmeler: `kayit.gd` skin listeleri senkronlandı (satın alma/kaydetme açıldı), `kalkan_cizim.gd` açık yay `Isima.serit` taşması giderildi, `halka_cizim.gd`'ye Gardını Al tam kalkanı eklendi, `ok_cizim.gd` + `skinler_ekrani.gd` mızrak ışıma/önizleme düzeltildi, `oyun.gd` ücretsiz devam anahtarı ve level kaybında parçalanma eklendi, `kaybetme.gd` titreme-çatlama zamanlaması ve parçalanma sonrası gereksiz redraw düzeltildi, `ses.gd` boş Tween hatası giderildi.
- [x] Adaletin Mızrağı özel blok sesi (`sesler/oklar/mizrak/nota_<midi>_<1..4>.ogg`, 56 dosya, +3 oktav, kademe 1→4 `-11.0..-8.6 dB` + tiz notalarda `-3.5 dB`'ye kadar yumuşatma): `ok_cizim.gd` `SES_KAYNAGI` eşlemesi kaldırıldı, `--import` ve `test_mizrak_kendi_blok_sesleri` eklendi. Tam koşu: `TUMU GECTI (658 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (`SCRIPT ERROR` yok).

## 60. Telif uyarısı — yayın öncesi kontrol (2026-12-17)

**Kullanıcı notu:** Oyunda telifli (Undertale/Undyne kaynaklı) müzik kullanılıyor. Mağazaya (Play / App Store) çıkmadan önce çözülmeli.

- **Etkilenen dosyalar:** `sesler/cekirdek/ruh/arka_1..4.ogg` (Azim çekirdeği 4 kademe müziği) ve Undertale esintili `"ruh"` / `"mizrak"` içerikleri (§59; `sesler/oklar/mizrak/` notaları). Kullanıcının yüklediği Undertale görsellerinden esinlenen çizimler de aynı risk grubunda.
- **Yayın öncesi yapılacak (biri):** (a) bu müzikleri özgün/lisanslı parçalarla değiştir, ya da (b) içerikleri mağaza sürümünden çıkar, ya da (c) hak sahibinden izin al. Mağaza sayfasında Undertale/Undyne adı zaten geçmemeli (§42).
- **Durum:** Açık — yayın engelleyici. İç test / tablet denemesi için sorun yok.

### 60.1 Ses güncellemesi (2026-12-17)
- **Mızrak notaları (son hâl, kullanıcı "E derin tok" seçti):** 56 nota sentezlendi: alçalan tok vuruş (f/2) + yumuşak nota (f), 2,4 kHz alçak geçiren, 0,40 sn; arkasında `deltarune-sound-effect.mp3` (4 kHz filtreli; son hâl: ana ses ~+8,5 dB, Deltarune katmanı ~−12 dB kısık (2. tur ayarı)) ince bir katman olarak gömülü. Orijinal uzun notalar git geçmişinde yok (yalnız commit'lenmiş sürüm); kullanıcı dosyaları Masaüstü'nde.
- **Azim kırılma sesleri:** `sesler/cekirdek/ruh/kirilma.ogg` (`snd_break1.wav`, ok çekirdeğe değince `Ses.ruh_catladi()`), `parcalanma.ogg` (`snd_break2.wav`, devam edilmeyip parçalanırken `Ses.ruh_parcalandi()`).
- **Telif:** `deltarune-sound-effect.mp3`, `snd_break1/2.wav` Undertale/Deltarune kaynaklı → §60 uyarısına dahil, yayın öncesi değiştirilecek.

### 60.2 Mızrak blokta kalkana yapışır (2026-12-17)
- `Efektler.blok(..., yapisarak)`: Adaletin Mızrağı ("mizrak") blokta parçalanmaz; `yapisanlar` listesinde kalkanın üstünde `YAPISAN_OMUR = 0.42` sn kalır (ilk %50 tam görünür, sonra şeffaflaşır). Saplanma efekti: kalkana hızla gömülür ve yaylanıp biraz geri çıkar, yana ±9° titreyip söner, çarpış anında beyaz parlama + şok halkası + dışa kıvılcım çizgileri. Aynı anda en çok `YAPISAN_AZAMI = 2` (en eskisi atılır). Kalkan dönerse mızrak onunla döner (`efektler.kalkan`). Kıvılcım ve kalkan darbesi/parlaması/geri tepmesi aynen sürer; diğer oklar eskisi gibi parçalanır.
- Testler: `test_efektler` (+3). Tam koşu ve iki duman testi geçti.

### 60.3 Ustalıkta mavi devam ve "Baştan başla" (2026-12-17)
- **Kural (kullanıcı):** Ustalık seviyesinde ölünce mavi okla **kaldığın yerden** devam edilir (seviye akışı korunur, baştan başlamaz). Bedel `Oyun.bolum_devam_maliyeti(seviye, devam_sayisi)` = seviye numarası × 2^devam sayısı → 7. seviyede 7, 14, 28 … Eski sabit tablo bedeli (`BolumTablolari.devam_bedeli`) artık kullanılmıyor.
- **Baştan başla:** Kayıp ekranındaki "Baştan başla" ölünen seviyenin başından açar (1. seviyeden değil) ve devam sayacını sıfırlar. Zaferde "Yeniden" ve pause'daki Tekrar bölümü baştan açar. Ustalık sayfasındaki "Baştan başla / Devam et" düğmeleri aynen duruyor.
- **Teknik:** `_mavi_okla_devam_et` bölümde `_kalp_tamiriyle_devam_et` yolunu kullanır (ana oyundaki gibi kalp tamiri + 3-2-1); akış `uretici.baslat(bolum_akisi)` ile sürer. Devam alınabiliyorsa Azim kalbi çatlak kalır, parçalanma `devam_suresi_bitti`'de olur.
- **Levellere dokunulmadı** (önce yanlışlıkla leveller için yapıldı, geri alındı).
- Ustalıklardan "Test: tümü açık" düğmesi kaldırıldı.

## 61. Ustalıkta seviyeye bağlı tam kalkan + skinli Kurtarıcı animasyonu (2026-12-17)
Tasarım: `docs/superpowers/specs/2026-12-17-ustalik-kalkan-design.md`, plan: `docs/superpowers/plans/2026-12-17-ustalik-kalkan.md`.
- **Kural (kullanıcı):** Ustalıkta blokla yalnız tam kalkan. 1–4. seviye yok; 5–6 → 50 blok; 7 → 25; 8 ve boss → 25 +
  Kurtarıcı (doluyken 25 blok daha). Sayaç seviyeler arası sürer, 5. seviyeden önceki bloklar sayılmaz.
  Boss girişi halkası ve Kıskaç'ın hakkı aynen.
- **Animasyon (kullanıcı):** ilk tam kalkanda 4 yönden gelme yok, halka yerinde büyür (`HALKA_BELIRME`) + ışık dalgası.
  Kurtarıcı kazanılınca kalkan skininin 4 kopyası kenarlardan gelip halkada birleşir, sonra nabız + parıltı.
  Kurtarıcı patlamasında fırlayan 4 parça da kalkan skini (`KalkanCizim.ciz`). Ana oyunda da geçerli.
- **Teknik:** `CifteKalkan.ustalik_gereken(seviye)`, `ustalik_guclenme_acik(seviye)`, `blok_kaydet_esik(gereken, guclenme_acik)`
  (eşikler `USTALIK_*` sabitleri, 0 tabanlı); `oyun.gd` `_kazanci_goster` ana oyun + ustalık ortak.
- [x] Uygulandı: `TUMU GECTI (668 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

## 62. Ustalıklar kısaldı (2026-12-18)
- **Kullanıcı:** "ustalık bölümleri çok uzun" → 8. seviye kaldırıldı (7 seviye + boss), boss'lar yarıya indi, boss'taki
  ekran kenarı parlaması (KenarUyarisi) kaldırıldı.
- **Teknik:** `BolumTablolari.ISKELET` 7 satır, her saldırının 8. seviye tanımı silindi; `BOSS_DALGA_SAYISI := [1, 1, 2]`
  her aşamanın son (en sert) dalgalarını tutar → 9 yerine 4 dalga, final dalgası korunur. `DEVAM_BEDELLERI` 8 eleman.
  `oyun._boss_asamasi` artık `hud.kenar_uyarisi` çağırmaz (`KenarUyarisi` sınıfı duruyor, kullanılmıyor).
  `Kayit.bolum_seviyesi` eski kayıtları en fazla boss'a kırpar (eski 8. seviye/boss → boss). Seçici düğme sayısı
  `ISKELET.size() + 1`.
- **Kalkan:** Kurtarıcı artık yalnız boss'ta (USTALIK_KURTARICI_SEVIYE = 7 = boss).
- [x] `TUMU GECTI (668 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

## 63. Reaktör ve Kara Delik çekirdeğinde halka derinliği (2026-12-18)
- **Kullanıcı:** iki çekirdek ortada daire + etrafında dönen halkalardan oluşuyor ama halkalar dairenin önüne geçip
  derinlik vermesi gereken yerde geçmiyordu; reaktöre bir halka daha.
- **Çözüm:** `CekirdekCizim._egik_elips_katmani` eğik elipsi ön (sin(a) ≥ 0, alt yarı) / arka yarıya ayırır. Çizim
  sırası: arka yarılar (sönük, ince) → küre / olay ufku → ön yarılar. Reaktör düğümleri bulundukları yarıyla çizilir.
  Kara deliğin ölüm (çöküş) animasyonu da aynı sırada.
- **Reaktör:** `REAKTOR_HALKALAR` tablosu (3 halka); üçüncüsü mor, daha geniş/basık, yavaş.
- Not: kullanıcı ileride çekirdeğe özel oyun içi animasyonlar planlıyor.
- [x] `TUMU GECTI (668 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.


### 63.1 Donma düzeltmesi (2026-12-18)
- **Belirti:** oyun bir süre sonra tamamen donuyordu (kara delik çekirdeğiyle; ekran piksel piksel aynı kalıyordu).
- **Kök neden:** `_egik_elips_katmani`'ndaki `while` döngüsü PI katına çok yakın açıda (ör. 10π'nin hemen altı) kayan nokta yuvarlaması yüzünden ilerlemiyordu → sonsuz döngü.
- **Düzeltme:** `_elips_dilimleri(bas, son)` tam sayı indeksli sınırlı döngü; test `test_elips_dilimleri_pi_sinirinda_kilitlenmez`. `TUMU GECTI (669 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

## 64. Yetenekler (2026-12-18)
Tasarım: [`docs/superpowers/specs/2026-12-18-yetenekler-design.md`](superpowers/specs/2026-12-18-yetenekler-design.md),
plan: `docs/superpowers/plans/2026-12-18-yetenekler.md`. Dal `yetenekler` (main'e birleşmedi). Yalnız ana oyun;
Ustalık ve Leveller değişmedi.

- **Skora bağlı zorluk:** ana oyunda kademe, ok hızı, saldırı ağırlıkları, mavi ok ve ızgara geçen süre yerine
  `Ilerleme.esdeger_saniye(skor)` ile çalışır (eski saniye tabloları aynen kaldı). Kalibrasyon: 20 tohumla 500 sn
  simülasyonda kusursuz oyuncunun blok sayısı, yani ortalama tempo değişmez. Kademe 2/3/4 skor 50/146/278'de.
  Hayalet gösterim o anki zorluk saniyesiyle; menü demosu sabit saniyede.
- **Kalkan (kademe 2+):** her 25 blokta soldaki kalkan düğmesine hak (en fazla 1; hak beklerken sayaç durur).
  Basınca (Q) düğmeden çekirdeğe 0,2 sn ışık izi, iz bitince halka belirir (mantık hemen işler). Halka varken düğme
  basmaz. Görev `halka_kazan` takınca sayar, metni "Kalkan kullan".
- **Yük ve Kurtarıcı (kademe 3+):** takılı kalkan kırılmadıkça her 25 blokta 1 yük; her yük sırayla bir kenardan
  (üst/sağ/alt/sol) uçup halkaya oturur, kendi sesiyle (`yuk_1..4`, perdesi yükselir). 4. yükte Kurtarıcı
  (güçlü halka); ok değince patlar, 4 parça çeyreklerini temizler (§58). Kırılınca yükler gider.
- **Zaman Baloncuğu ulti (kademe 4+):** çubuk ulti açıldıktan sonra dolar, 100 blokta hazır; sağdaki ulti düğmesi (E).
  5 sn boyunca çekirdeğin çevresinde baloncuk, içine giren normal ve bumerang oklar neredeyse durur (mavi oklar
  yavaşlamaz). Kalkanın baktığı yöne yeniden kaydırınca (yeni dokunuşun ilk yönü; klavyede her basış) kopya kalkan
  ileri gider, yolundaki okları siler: skor ve seri sayar, yetenek sayaçları saymaz. Ulti sırasında üretim sürer,
  çubuk 0'da durur. Sonunda baloncuk patlar, ekrandaki normal okları sayılmadan temizler, ardından 1 sn **nefes**
  (ok doğmaz, yarım saldırı iptal, kalkan/çekirdek nabzı), sonra serbest oklarla devam. Duraklatmada donar; ölünce
  yarıdaki ulti iptal, dolu çubuk korunur.
- **Kılpayı:** kalkan sayacında ve ulti çubuğunda 3 blok, seride 2 (değişmedi).
- **Arayüz:** kalkan solda, ulti sağda; yatayda alt köşelerde, dikey ekranda arenanın altında ortada yan yana
  (Geç'in üstünde). Kilitliyken görünmez, kademe eşiğinde açılış
  animasyonu; üstte kademe göstergesi. Dikey telefonda üst satır dengelendi (skor | gösterge | duraklat), Kıl Payı
  seri satırına simetrik taşındı. Q/E harfi yalnız klavyeli platformda çizilir. Düğmede başlayan kaydırma kaydırma
  sayılır (düğme basılmaz); düğmeye dokunuş çift dokunuşa (ayna) girmez.
- **Öğreticiler:** `KALKAN_DUGME` (ilk hak), `YUK` (ilk yük, yalnız kart), `ULTI` (ulti ilk dolunca); sahne boşalınca
  açılır, her biri bir kez (`Kayit.ogretici_gorulmus`). Yeni `ISARET` aşaması: oyun durur, el düğmeyi gösterir, yalnız
  o düğme (ve tuşu) çalışır; basınca yetenek gerçekten çalışır. Ultide ilk kopyaya kadar "Aynı yöne kaydır!" ipucu.
  Öğretici açıkken ulti/nefes saati durur; ulti sırasında bekleyen öğretici ulti + nefes bitince açılır.
  Öğretici sahnenin boşalmasını beklerken oyuncu yeteneği kendisi kullanırsa (Q/E, düğme) öğretici görülmüş
  sayılır ve bekleme kalkar (son inceleme; yoksa her yeni hak üretimi yeniden durdururdu).
- **Geç düzeltmesi:** Geç ile atlanan saldırı öğreticisinden sonra anlatılan saldırı artık gelir (kendiliğinden biten
  öğreticide eski iptal kuralı kalır). Ana oyundaki `HALKA` öğreticisi kaldırıldı; hayalet gösterimdeki HALKA modu
  ve onun için olan `HalkaAkis` (+ `test_halka_akis`) da silindi.
- **Ses:** `kalkan_hak`, `kalkan_tak`, `yuk_1..4`, `ulti_hazir`, `ulti_ac`, `kopya`, `ulti_bitis`
  (`araclar/yetenek_sesleri.py`, seviyeler `ses_olc.py` ile `hak`'a ±2 dB). Ulti boyunca MusicDuck bus'ına alçak
  geçiren filtre: pad ve bitiş melodisi boğulur; blok notaları ve seri katmanları (SFX) filtrelenmez.

| Sabit | Değer | Yer |
|---|---|---|
| `KALKAN_ESIK` | 25 blok (hak ya da yük) | `scriptler/yetenekler.gd` |
| `AZAMI_YUK` | 4 | 〃 |
| `KIL_PAYI_PUANI` | 3 (seri 2) | 〃 |
| `ULTI_ESIK` | 100 blok | 〃 |
| `KALKAN_KADEME` / `YUK_KADEME` / `ULTI_KADEME` | 2 / 3 / 4 | 〃 |
| `ULTI_SURE` | 5,0 sn | 〃 |
| `KALKAN_IZ_SURE` | 0,2 sn | 〃 |
| `BALON_ORANI` | 2,2 × kalkan yarıçapı | `scriptler/zaman_baloncugu.gd` |
| `GECIS_BANDI` | 0,15 × baloncuk yarıçapı | 〃 |
| `ULTI_YAVAS` | 0,005 (kenara takılan ok 5 sn'de yarıçapın %17–24'ü) | 〃 |
| `KOPYA_MENZIL` | 2,6 × kalkan yarıçapı | 〃 |
| `KOPYA_SURE` / `KOPYA_ARALIGI` | 0,3 / 0,15 sn | 〃 |
| `ULTI_NEFES` | 1,0 sn | 〃 |
| `ACILIS_SURE` / `BITIS_SURE` | 0,35 / 0,3 sn | 〃 |
| `ESDEGER` | [skor, sn] noktaları: 0–0, 30–25, 50–40, 66–50, 105–75, 146–100, 195–125, 278–160, 377–200, 612–300, 1083–500 (sonrası son eğimle) | `scriptler/ilerleme.gd` |
| `ULTI_FILTRE_KESIM_HZ` | 650 Hz (giriş 0,25 sn, çıkış 0,4 sn) | `autoload/ses.gd` |

**Tablette ayarlanacak adaylar (uygulamada verilen kararlar):** `GECIS_BANDI` 0,15 / `ULTI_YAVAS` 0,005 (takılma
sert gelirse); baloncuk örtüsü çok hafif (özellikle koyu temada); filtre kesimi 650 Hz; SFX'in filtrelenmemesi;
4. yükte ekran sarsıntısı yok (istenirse eklenir).

**Testler:** `test_ilerleme`, `test_yetenekler`, `test_zaman_baloncugu`, `test_yetenek_dugmesi`, `test_arena_yuk`,
`test_baloncuk_cizim`, `test_ogretici` (ISARET, Geç), `test_kaydirma` (dokunuşun ilk yönü), `test_akis`
(üretim durdurma), `test_mavi_ok`, `test_ses`, `test_ceviri`, `test_bumerang`; `duman_oyun` (gerçek karelerde ulti,
patlama, nefes), `duman_durum` (düğmeler, dikey telefon yerleşimi, çentik). Görüntü: `araclar/yetenek_goruntu.gd`
(başsız çalışmaz; `-- [<klasör>] [yuk|ulti|ogretici]`, mod sözcüğü de `--`dan sonra; telefon/tablet × kademe 1/2/4, `yuk`, `ulti`, `ogretici` kareleri → `build/goruntu`).
- [x] `TUMU GECTI (730 test)` (`test_halka_akis`'in 3 testi silindi), `DUMAN GECTI`, `DUMAN DURUM GECTI` (`SCRIPT ERROR` yok).

### 64.1 Tablette nasıl denenir
Cihazda skordan başlatma kısayolu yok; kademe 4 için ~278 skora oynamak gerekir. Öğreticileri yeniden görmek için
Ayarlar → Öğreticileri sıfırla.
1. Kademe 1'de (skor < 50) altta yetenek düğmesi ve arayüzü yok.
2. Skor 50: kalkan düğmesi açılış animasyonuyla belirir; 25 blokta hak gelir (`kalkan_hak` sesi), ilk seferde
   `KALKAN_DUGME` öğreticisi: el düğmeyi gösterir, basınca düğmeden çekirdeğe ışık izi ve halka. Geç'e basılırsa hak
   düğmede kalır.
3. Skor 146 sonrası, kalkan takılıyken 25 blokta bir yük: her biri başka kenardan uçup oturur, perdesi yükselen ses;
   ilk yükte `YUK` kartı. 4. yükte Kurtarıcı parıltısı; bir oku çekirdeğe bırak → halka 4 parçaya ayrılıp patlar.
4. Skor 278 sonrası ulti çubuğu dolar (100 blok), ilk dolumda `ULTI` öğreticisi; basınca baloncuk açılır, müzik
   boğuklaşır, oklar baloncukta neredeyse durur. Kalkanın baktığı yöne yeniden kaydır → kopya kalkan okları siler
   (`kopya` sesi), "Aynı yöne kaydır!" ipucu ilk kopyada kaybolur. 5 sn sonra baloncuk patlar, oklar temizlenir,
   1 sn hiç ok gelmez (nefes), müzik açılır.
5. Düğmenin üstünden başlayarak kaydır → kalkan döner, düğme basılmaz.
6. Ulti sırasında duraklat → baloncuk ve süre donar, devam edince kaldığı yerden sürer.
7. Bir saldırı öğreticisinde Geç'e bas → anlatılan saldırı kartı ve okları yine gelir.
8. Her öğretici yalnız bir kez çıkar; dikey telefonda üst satır (skor | kademe göstergesi | duraklat) dengeli, düğmeler
   Geç ile çakışmıyor; kılpayı yazısı seri satırında simetrik.

## 65. Kurtarıcı elle, yük düğmede, Ustalıkta kalkan düğmesi, ulti saati (2026-12-19)
Tasarım: [`docs/superpowers/specs/2026-12-19-kurtarici-elle-design.md`](superpowers/specs/2026-12-19-kurtarici-elle-design.md),
plan: `docs/superpowers/plans/2026-12-19-kurtarici-elle.md`. Dal `yetenekler`.

- **Yük:** kenardan uçan kalkan skini kalktı; yük gelince halkanın o çeyreği hemen parlar, asıl gösterge kalkan
  düğmesi: 4 nokta büyüdü (`YUK_NOKTA_ORANI` 0,13), dolu nokta ışımalı, yeni dolan nokta pop yapar.
- **Kurtarıcı elle:** 4 yükte kalkan düğmesi HAZIR (pop, dalga, nefes + 4 nokta); basınca (Q) patlar. Seri
  sıfırlanmaz, `tam_kalkan` görevi saymaz, temizlenen oklar skor/seri saymaz, mavi oklar kalır. Basmadan ok değerse
  normal kırılma (yükler gider). Hareket `Kurtarici.yaricap_orani`: 0,9 sn; %25'te yarıçap ×1,6'ya fırlar, %60'a dek
  ×1,75'e süzülür, sonra ease-in ile ekran dışına; parçalar süzülürken tam görünür.
- **Ustalık:** kalkan düğmesi (ulti ve kademe göstergesi yok). Blokla düğmeye hak (5–6. seviye 50, 7. seviye ve boss
  25); 1–4. seviyede düğme yok. Boss girişinde düğmeye hak (eskiden takılı halka). Boss'ta takılı kalkana her
  `USTALIK_YUK_ESIK` = 6 blokta 1 yük. Kıskaç'ın hakkı (`hak_ver`) dokunulmadı (kullanıcı ayrıca bakacak).
- **Ulti:** `ULTI_SURE` 10 sn (kullanıcı). Açılışta baloncuğun üstünde yarı saydam saat: 0,5 sn akrep (0,9 tur/sn)
  ve yelkovan (5 tur/sn) hızlı döner, 0,08 sn'de ikisi birden %2 hıza frenler, 0,4 sn'de solar (`BaloncukCizim.SAAT_*`).
- **Öğretici:** `YUK_METIN` "4 yükte kalkan düğmesine bas" (TR + EN).
- **Testler:** `test_yetenekler` (eşikli kayıt, `patlat`), `test_kurtarici` (eğri), `test_arena_yuk`, `test_yetenek_dugmesi`
  (yük pop, HAZIR), `test_baloncuk_cizim` (saat), `test_zaman_baloncugu` (10 sn'de yol sınırı %45), `duman_durum`
  (elle patlama, dolu yükte kırılma, Ustalık düğmesi, boss hakkı ve yükleri).

### 65.1 Tablette nasıl denenir
1. Ana oyun, skor 146 sonrası kalkanı tak: her 25 blokta düğmedeki bir nokta parlayıp pop yapar, arenada uçan parça
   yok. 4. yükte düğme parlar ve nefes alır, halkada dönen 4 nokta.
2. Düğmeye bas: 4 parça fırlar, biraz ötede yavaşlar, sonra hızlanıp ekrandan çıkar; yoldaki oklar kırılır, seri sürer.
3. 4 yükteyken basma, bir oku çekirdeğe bırak: halka normal kırılır, patlama yok.
4. Ulti: açılınca baloncukta saat, ibreler hızlı dönüp aniden yavaşlar; ulti 10 sn sürer.
5. Ustalık → bir ustalık 5. seviyeden: altta kalkan düğmesi, 50 blokta hak; bas → kalkan takılır. Boss'ta girişte
   düğmede hak; takınca her 6 blokta yük, 4'te bas → patlama. Ulti düğmesi yok.

## 66. Hızlı başlangıç seçici (2026-12-19)
Kullanıcı isteği: iyileşen oyuncu her koşuda 0'dan başlamak istemiyor. Tasarım sohbette onaylandı (kısa).

- **Seçici:** ana menü sağ üst, Ayarlar'ın hemen solunda; Ayarlar boyunda, eni 2 katı (`BaslangicDugmesi`). İçinde
  tür adı (Normal, Hızlı, Hızlı 2, Hızlı 3, Hızlı 4; TR + EN), altında 5 çizgi: seçili kalın/parlak, açık normal,
  kilitli çok sönük. Her basış sıradaki açık türe geçer, sonuncudan sonra Normal. Seçim `Kayit.baslangic_turu`
  (ayarlar). Rekor 250'ye dek gizli. Yeni tür açılınca kendiliğinden seçilmez.
- **Türler** (`Ilerleme.BASLANGIC_UZUNLUK`, `BASLANGIC_REKOR`): kademe 1 / kademe 2 blok — Normal 50/96,
  Hızlı 25/96 (rekor 250), Hızlı 2 20/58 (500), Hızlı 3 0/58 (1000), Hızlı 4 0/38 (2000).
- **Oyuna etkisi:** `Ilerleme.zorluk_skoru(skor, tür)` gerçek skoru sıkıştırılmış zorluk skoruna çevirir; ana oyunun
  zorluk saniyesi ve kademe göstergesi bunu kullanır (`oyun.gd _zorluk_skoru`). Skor ve rekor gerçek blok sayısı;
  yetenek kilitleri kademeyle erken açılır. Tür koşu başında okunur, koşu boyunca sabit; kayıtlı tür kilitliyse en
  yüksek açık türe iner. Ustalık ve Leveller etkilenmez.
- **Testler:** `test_ilerleme` (eşleme, kademe sınırları, açılma), `duman_durum` `hizli_baslangic_secici`.

### 66.1 Tablette nasıl denenir
1. Rekor 250'nin altındaysa menüde seçici yok.
2. Rekor 250+ ise Ayarlar'ın solunda "Normal" yazan uzun düğme; bas → "Hızlı", alttaki çizgilerde seçili kalınlaşır,
   kilitliler sönük. Uygulamayı kapatıp aç: seçim korunur.
3. "Hızlı" ile oyna: kademe 2 yaklaşık 25. blokta gelir; skor her blokta 1 artar.

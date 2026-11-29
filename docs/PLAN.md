# TheShield — Tasarım ve Plan

> Bu dosya projenin tek doğruluk kaynağıdır. Kararlar burada; ilerleme en altta.
> "(Claude'un kararı)" ile işaretli maddeler konuşmada önerilen ve itiraz edilmeyen,
> gerektiğinde değiştirilebilecek varsayılanlardır.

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
- Başlangıç rahat; ~3 dakikada iyi oyuncu zorlanır. Sayılar tek bir yerde durur ve test
  ederek ayarlanır.
- (Claude'un kararı, başlangıç değerleri) Varış süresi **1.6 sn → 0.7 sn**, ok aralığı
  **1.1 sn → 0.4 sn**, ~180 saniyede tabana yaklaşır. Farklı yönden art arda gelen iki ok
  arasında, kalkanı çevirmeye yetecek **asgari bir boşluk** korunur.
- Belirli eşiklerde kısa bir "Daha hızlı!" bildirimi (opsiyonel, sade).
- (Claude'un kararı) Taban değerlere ulaşınca zorluk orada sabit kalır.
- (Claude'un kararı) Ok belirmeden önceki uyarı parıltısı ~0.3 sn.

### 5.6 Ekranlar
- **Ana menü:** oyun adı, "Kaydırarak başla", rekor skor, tema butonu. İlk kaydırma oyunu başlatır.
- **Oyun içi:** skor (sol üst), pause (sağ üst). Pause butonu sadece oyun sırasında görünür.
- **Pause:** devam et, yeniden başla, ana menü. Uygulama arka plana atılınca veya ekran
  yönü değişince otomatik pause. (Claude'un kararı) Devam edince kısa bir 3-2-1 geri
  sayımı olur; klavyede Esc pause yapar. Butonlara dokunmak kaydırma sayılmaz.
- **Game Over:** skor, rekor (yeni rekorsa vurgulu), yeniden başla, ana menü.

### 5.7 Görsel stil ve temalar
- Modern, sade, kodla çizilmiş şekiller. Tüm renkler tek bir tema tanımında toplanır.
- **Neon** (varsayılan): lacivert arka plan, camgöbeği kalkan, pembe kalp, beyaz oklar.
- **Siyah-beyaz:** siyah arka plan, beyaz kalkan ve oklar, tek renk olarak kırmızı kalp.
- Tema ana menüden değiştirilir ve kaydedilir. Yeni tema eklemek birkaç satır olmalı.
- (Claude'un kararı) Yazı tipi: başlık/skor için mevcut `ArchivoBlack`, geri kalan için
  Godot varsayılan fontu. Diğer fontlar kaldırılır.

### 5.8 Dil
- Oyun **Türkçe ve İngilizce**. Cihaz dili Türkçe ise Türkçe, değilse İngilizce açılır.
- Tüm yazılar en baştan Godot'nun çeviri sisteminden geçer (`tr()` + tek bir CSV tablo);
  scriptlere ekranda görünen metin sabiti yazılmaz.
- (Claude'un kararı) Elle dil seçme butonu bu aşamada yok; gerekirse sonra eklenir.

### 5.9 Ses
- Küçük `.wav` efektleri: blok, halka kırılması, ölüm, menü tıklaması.
- Mevcut `Shield.wav`, `hitHurt.wav`, `Click.wav` uygunsa korunur.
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
- **2. aşama — desenler:** aynı yönden hızlı seri, saat yönünde dönen seri, son anda yön
  değiştiren oklar; rastgele seçilen hazır mini desenler.
- Ek temalar (ör. açık pastel), skorla açılan temalar.
- Müzik.
- Play Store hazırlığı (paket adı şu an varsayılan `com.example.theshield`, değişmeli).

## 9. Açık konular
- Sayısal değerler (varış süresi, aralık, eşik, yarıçaplar) test edilerek ayarlanacak.

## 10. İlerleme

Ayrıntılı adımlar: [UYGULAMA_PLANI.md](UYGULAMA_PLANI.md). Her görev tablette test edilip
onaylanınca işaretlenir.

- [x] Görev 0 — Hazırlık ve Android'e yükleme hattı (eski oyun tablette açılıyor) — 2026-11-29
- [x] Görev 1 — Temizlik, iskelet, test çalıştırıcı, Tema ve Kayit — 2026-11-29
- [x] Görev 2 — Arena, kalp, kalkan ve hızlı kaydırma — 2026-11-29
- [x] Görev 3 — Oklar, uyarı parıltısı, çarpışma — 2026-11-29
- [x] Görev 4 — Skor, ölüm, Game Over, rekor, çeviri altyapısı — 2026-11-29
- [x] Görev 5 — Ana menü, pause, geri sayım, otomatik pause, güvenli alan — 2026-11-29
- [x] Görev 6 — Zorluk eğrisi ve "Daha hızlı!" — 2026-11-29
- [x] Görev 7 — Koruma halkası — 2026-11-29
- [x] Görev 8 — Tema seçimi — 2026-11-29
- [x] Görev 9 — Sesler (1. aşama tamam) — 2026-11-29

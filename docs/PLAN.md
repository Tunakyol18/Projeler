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
- ~~2. aşama — desenler~~ → kararlaştırıldı, bkz. **§11 Saldırılar**.
- Ek temalar (ör. açık pastel), skorla açılan temalar.
- Müzik.
- Play Store hazırlığı (paket adı şu an varsayılan `com.example.theshield`, değişmeli).
- Çifte kalkan yükseltmeleri (daha uzun süre, daha çok ok) — §13.
- **İki kişilik mod (asimetrik)** — oyun mekanikleri tamamlandıktan sonra (kullanıcı kararı,
  2026-12-06). Bir telefon saldırır (saldırı/taraf/zaman seçer), öteki kalkanı tutar. İlk
  fikirler: aynı Wi‑Fi'de ENet; oklar ve çarpışma savunanın cihazında, saldıran yalnızca kısa
  komut yollar (gecikme uyarı + uçuş süresine gömülür); §12'deki varışa göre adillik
  karşılanamaz dizileri zaten engeller; saldırana enerji barı, kazanma koşulu ve rol
  değişimli turlar gerekir. Ayrıntılar o aşamanın tasarımında netleşecek.
  Kullanıcı: oyunda **hem tek kişilik hem iki kişilik mod** mutlaka olmalı (ana menüde seçim).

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

## 11. 2. aşama — Saldırılar

### 11.1 Amaç ve neden
1. aşama sonunda oyun çalışıyor ama **eğlenceli değil**: oklar tek tek ve rastgele geliyor,
ritim yok. Undyne savaşını çekici yapan şey, **adı olan saldırı kalıpları**: oyuncu ne
geleceğini kabaca bilir, hazırlanır, yine de şaşırır. 2. aşama bunu getirir.

### 11.2 Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Adı olan, sabit kalıplı **saldırılar**; her saldırıdan önce adı ekranda belirir.
- Saldırıların **kendi içinde rastgelelik**: aynı saldırı her seferinde farklı taraftan /
  farklı dönüş yönüyle gelir.
- **Kademeli havuz:** başta kolay saldırılar; zamanla zorları havuza katılır.
- Saldırı olmayan **tekli rastgele oklar kalır** (serbest bölümler).

**Hedef olmayanlar**
- Havada yön değiştiren tek tek oklar (yön değişimi **desenin** kendisinde olur, ör. Girdap).
- Farklı ok türleri / renkleri (tek tip ok kararı korunur).
- Saldırıları editörde düzenleme, boss/bitiş.

**Anti-hedefler**
- Fiziksel olarak karşılanamayan diziler (farklı yönlerden çok kısa aralıklı iki ok).
- Oyunun alanını kapatan veya dikkati dağıtan isim kartları.
- Oyuncunun kural/renk ezberlemek zorunda kalması.

### 11.3 Kısıtlar
1. aşamanın tüm kararları geçerli (tek vuruşta ölüm, 25 blokta halka, skor = blok sayısı,
her cihazda aynı varış süresi, renkler Tema'dan, metinler `tr()` ile, mantık saf sınıflarda
ve testli). Saldırılar duraklatmaya uyar: yalnızca OYUN durumunda ilerler.

### 11.4 Değerlendirilen yaklaşımlar
| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Saldırıları veri olarak tanımlamak** ✅ seçildi | Yeni saldırı = bir satır; açılımı oyun çalışmadan test edilir; tüm saldırılar aynı kurallarla oynar | Listeye sığmayan çok özel davranış için oynatıcı genişletilir |
| B) Her saldırı ayrı kod | Sınırsız esneklik | Daha çok kod; ortak kurallar saldırıdan saldırıya kayar |
| C) Godot kaynak dosyaları (.tres) | Editörde fareyle düzenleme | Kurulum uzun, editör sürprizleri, metin olarak test zor |

### 11.5 Akış
```
[serbest bölüm: rastgele tekli oklar] → [isim kartı] → [saldırı] → [serbest bölüm] → ...
```
- Oyun serbest bölümle başlar; **ilk saldırı ~10. saniyede**.
- Serbest bölüm süresi zamanla kısalır. (Claude'un kararı) **8 sn → 3 sn**, 180. saniyede
  tabana iner (1. aşamadaki zorluk eğrisiyle aynı yumuşak geçiş).
- **İsim kartı ~1 sn:** bu sırada yeni ok doğmaz; havadaki oklar yoluna devam eder.
- (Claude'un kararı) Saldırının son oku doğunca serbest bölüm sayacı başlar.
- Okların **varış süresi** her zaman 1. aşamadaki zorluk eğrisinden gelir (tekli de saldırı da).

### 11.6 Saldırı tanımı (veri biçimi)
- Her saldırı: **ad**, **havuza giriş saniyesi** ve **adımlar** listesi.
- Her adım: **göreli yön** + **bir sonraki oka kadar bekleme çarpanı**.
  - Göreli yön: `0` = A tarafı, `1` = A'dan bir sonraki taraf, `2` = karşısı,
    `3` = bir önceki taraf, `R` = her ok için rastgele taraf.
  - Bekleme = çarpan × o anki normal ok aralığı (1. aşama zorluk eğrisi).
- Saldırı her başladığında **A tarafı** (üst/sağ/alt/sol) ve **dönüş yönü** (saat yönü/tersi)
  rastgele seçilir. Saat yönünün tersinde göreli yön `k`, `(4 - k) % 4` olur.
  Böylece her saldırının 8 hali vardır.
- **Adillik sınırı:** gerçek bekleme, yön değişiyorsa en az **0,25 sn** (1. aşamanın
  `ASGARI_BOSLUK`'u), aynı yön tekrarlanıyorsa (Claude'un kararı) en az **0,12 sn**.
- Aynı saldırı art arda iki kez seçilmez (havuzda tek saldırı varken hariç).
- Her saldırının **ağırlığı** (`agirlik`) var; havuzdan ağırlığa göre seçilir (1,0 = normal).
  (Claude'un kararı, 2026-12-06 — Kuşatma çok sık geliyordu) Kuşatma 0,5, Çifte Girdap 0,7,
  diğerleri 1,0. Sıklık ayarı yalnızca `saldirilar.gd`'den yapılır.

### 11.7 Başlangıç saldırıları
Sayılar başlangıç değeri; tablette oynayarak ayarlanır. Gösterim: `yönler (çarpan)`.

| # | Ad (TR / EN) | Adımlar | Havuza giriş |
|---|---|---|---|
| 1 | Kıskaç / Pincer | `0 0 0` (0,6), sonra `1 3 1 3 1 3` (0,7) | 0. sn |
| 2 | Yağmur / Rain | `0 0 0 0 0 0` (0,4) | 0. sn |
| 3 | Girdap / Whirlpool | `0 1 2 3 0 1` (0,7), sonra ters: `0 3 2 1` (0,7) | 45. sn |
| 4 | Ping-Pong / Ping-Pong | `0 2 0 2 0 2 0 2`, çarpan 1,0'dan 0,5'e iner | 45. sn |
| 5 | Aldatmaca / Feint | `0 1 2 0 1 2 3` (0,8) — 4. adımda ritim bozulur | 90. sn |
| 6 | Fırtına / Storm | `R R R R R R` (0,5) | 90. sn |
| 7 | Çifte Girdap / Double Whirl | `0 1 2 3` (0,8), `2 1 0 3` (0,65), `0 1 2 3` (0,5) | 150. sn |

### 11.8 Görünüm ve ses
- İsim kartı üst-ortada, büyük yazı (`ArchivoBlack`), `Tema` renkleriyle; ~1 sn görünüp
  kaybolur. (Claude'un kararı) "Daha hızlı!" bildirimiyle çakışmaması için ayrı bir satırda.
- Her saldırı okunda da uyarı parıltısı görünür.
- Sonraya not (kullanıcı şimdilik A'yı seçti): isim saldırı boyunca üstte kalsın ve altında
  **kalan okları gösteren bir bar** olsun (B); istenirse saldırı sırasında kenarlarda hafif
  tema parıltısı (C).
- Saldırıların adları çeviri tablosundan: `SALDIRI_<AD>` (TR + EN); her saldırının çevirisi
  olduğunu bir test denetler.

### 11.9 Okuyucu kontrolünden sonra netleştirilenler (Claude'un kararı)
- İlk serbest bölüm 10 sn; sonrakiler 8 sn → 3 sn eğrisini izler.
- Aldatmaca'daki "ritim bozulması" yöndedir: `0 1 2` sonrası oyuncu 3 bekler, 0 gelir.
- Ping-Pong'un çarpanı 8 ok boyunca doğrusal olarak 1,0'dan 0,5'e iner.
- `R` adımı bir önceki tarafı tekrar edebilir (o zaman 0,12 sn sınırı geçerlidir).
- Son adımın bekleme çarpanı kullanılmaz; serbest bölüm sayacı son ok doğunca başlar.
- İsim kartı sırasında yalnızca **yeni** uyarı başlamaz; zaten başlamış bir uyarı okunu doğurur.

### 11.10 Uygulayıcıya kalanlar
Kod yapısı (saldırı tanımlarının ve oynatıcının hangi dosyalarda olduğu), isim kartının
animasyonu, serbest bölüm ile saldırı arasındaki geçişin tam zamanlaması.

### 11.11 İlerleme
Ayrıntılı adımlar: [UYGULAMA_PLANI_2.md](UYGULAMA_PLANI_2.md). Her görev tablette test edilip
onaylanınca işaretlenir.

- [x] Görev 1 — Saldırı mantığı ve oyuna bağlanması (seriler görünür, isim yok) — 2026-11-29
- [x] Görev 2 — İsim kartı, çeviriler, duman testleri — 2026-11-29
- [x] Görev 3 — Ok başına hız, varışa göre adillik ve Kuşatma saldırısı (§12) — 2026-12-06
- [x] Saldırı ağırlıkları (sıklık ayarı) — 2026-12-06

## 12. Ok başına hız ve varışa göre adillik (kısa tasarım)

**Neden:** Undyne tarzı saldırılar için ekranda aynı anda çok sayıda yavaş ok olmalı; oyuncu
kalkanı okların **kalbe varış sırasına** göre çevirmeli. Bunun için oklar farklı hızlarda
gelebilmeli, ama "karşılanamaz" anlar oluşmamalı.

**Yaklaşımlar:** (✅) Akış her oku doğurmadan önce kalbe varış anını hesaplar ve yoldaki bir
okun varışına çok yakınsa doğuşu erteler — tekli okları, saldırıları, rastgele yönleri ve
ileride birleşik saldırıları birlikte kapsar. (✗) Yalnızca saldırı verisini testle denetlemek —
tekli okların saldırıyla çakışmasını ve rastgele yönleri yakalayamaz.

**Kararlar (kullanıcı onayladı):**
- Saldırı adımına isteğe bağlı üçüncü değer: **süre çarpanı** `[yön, bekleme, süre]`;
  okun varış süresi × çarpan (2,0 = iki kat yavaş). Yazılmazsa 1,0; mevcut 7 saldırı aynı kalır.
- Varış anı = doğuş anı + 0,3 sn uyarı + varış süresi × çarpan.
- Yoldaki okların varışlarıyla çakışan yeni okun doğuşu, çakışma kalmayana kadar ertelenir:
  farklı yönde en az **0,25 sn**, aynı yönde en az **0,12 sn** (adillik artık varışa göre).
- İlk kullanan saldırı **Kuşatma / Siege**: `0 2 1 3 0 1 2 3`, bekleme 0,35, süre 2,0;
  havuza **60. saniyede** katılır; ekranda aynı anda ~5–8 ok.
- Varış sırası okunabilsin diye kalbe **ilk varacak ok** temadaki `siradaki_ok` rengiyle
  (sarı) çizilir.

## 13. 3. aşama — Saldırı kimlikleri ve çifte kalkan (tasarım, 2026-12-06)

### 13.1 Amaç ve neden
Saldırılar şu an yalnızca yön sırası ve ritimle ayrışıyor; Kuşatma dışında hepsi tekli oklarla
aynı hızda ve düz geliyor. Ekranda birbirine benziyorlar, adlarının bir anlamı kalmıyor
(kullanıcı: "diğer oklar kadar yavaş ve sıradan geliyorlar"). Ayrıca oyuncunun kendi
kararıyla kullandığı bir koz yok; halka kendiliğinden oluşup kendiliğinden kırılıyor.
Bu aşama her saldırıya **görünce tanınan bir kimlik** ve oyuncunun **ne zaman harcayacağına
kendisinin karar verdiği** bir güç (çifte kalkan) getirir.

### 13.2 Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Her saldırı adını ekrandaki davranışından hak eder (aşağıdaki tablo).
- Çifte kalkan: kazanılır, oyuncu istediği an açar; açmazsa hak bir kez ölümden kurtarır.
- Kuşatma, Çifte Girdap ve hakla gelen Kıskaç, çifte kalkanın "yeri" olan saldırılardır.

**Hedef olmayanlar (bu aşamada)**
- Çifte kalkan yükseltmeleri (süre, ok sayısı) — §8'e not edildi.
- Kalkana çapraz yön eklemek; kalkan yine 4 yönlü.
- İki kişilik mod (§8).

**Anti-hedefler**
- Oyuncunun **elinde olmayan bir güç olmadan** karşılanamayacak bir an (hakkı yokken eş zamanlı
  karşılıklı oklar).
- Okun **nereden vuracağının** uçuş sırasında belirsiz olması. Her okun vuracağı taraf
  doğduğu anda bellidir ve görünür bir kurala bağlıdır.
- Gerçek fizikle uçan, cihaza göre farklı süren oklar.

### 13.3 Bilinçli olarak değişen eski kararlar
- §5.1 "Tek tip ok": okun **görünüşü** tek tip kalır; artık **yolu** farklı olabilir
  (düz / açılı / sarmal).
- §11.2 "havada yön değiştiren ok yok": sarmal oklar kalbin etrafında döner, ama hep kalbe bakar
  ve vuracağı taraf doğduğu anda bellidir.
- §5.2 Koruma halkası: kendiliğinden halka kalkar; yerini **çifte kalkan hakkı** alır (13.5).

### 13.4 Değerlendirilen yaklaşımlar
| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Saldırı verisini genişletmek** ✅ (Claude'un seçimi; kullanıcı "nasıl"ı bıraktı) | §11.4'teki veri yaklaşımıyla aynı; çarpışma ve adillik değişmez, açılım testle denetlenir | Akış ve ok birkaç yeni alan öğrenir |
| B) Her saldırıya kendi kodu | Sınırsız esneklik | Adillik kuralları saldırıdan saldırıya kayar; §11.4'te reddedildi |
| C) Okları gerçek fizikle eğri yolda uçurmak | Serbest yörüngeler | Vuruş tarafı belirsizleşir, "her cihazda aynı varış süresi" bozulur |

**Temel fikir:** Her okun bir **vuruş yönü** (4 yönden biri) vardır; çarpışma ve adillik yalnızca
buna bakar (§7 aynen geçerli). Yol yalnızca **çizimi** değiştirir: ok `oran` ile kalbe yaklaşırken
açısı `vuruş açısı + kayma(oran)` olur ve hep merkeze bakar. Varış süresi oran üzerinden
tanımlı kaldığı için tüm yollarda aynıdır.

### 13.5 Çifte kalkan
- **Hak:** Her **40 blokta** 1 hak (en fazla 1). Hak varken blok sayacı durur; hak harcanınca
  sıfırdan sayılır. Hak varken kalbin etrafındaki halka görünür (bugünkü halka çizimi "hak var"
  göstergesi olur) ve buton parlar.
- **Açma:** Ekranın alt köşesinde (güvenli alan içinde, başparmağın yetiştiği yerde) kodla
  çizilmiş bir buton; masaüstünde **Boşluk** tuşu. Butona dokunmak kaydırma sayılmaz.
  Hak yokken buton sönük ve işlevsizdir.
- **Açıkken:** Kalkanın tam karşısında ikinci bir kalkan belirir, asıl kalkanla birlikte döner.
  **5 sn** dolunca ya da karşı taraf **3 ok** blokladığında (hangisi önce) kapanır. Yalnızca
  karşı tarafın blokları sayılır. Kalan süre karşı kalkanın incelmesi/solmasıyla görünür.
  Açılınca hak harcanmış olur: çifte kalkan açıkken üçüncü bir taraftan gelen ok öldürür.
- **Açılmazsa:** Hak, eski halka gibi kalbe değen **bir oku yutar** ve gider (mevcut kırılma
  efekti ve sesi).
- Karşı kalkanın blokları da skora ve yeni hakkın 40'lık sayacına sayılır.
- Sayılar (40, 5 sn, 3 ok) tek yerde durur ve tablette ayarlanır.

### 13.6 Ok yolları
- **Düz:** bugünkü gibi (kayma 0).
- **Açılı (Yağmur):** ok, vuruş yönünden en fazla **±30°** sapmış bir noktada doğar ve düz bir
  çizgiyle merkeze iner (kayma sabit). Kalkan yayı ±45° olduğu için ok görünür olarak kalkana çarpar.
- **Sarmal (Girdap, Çifte Girdap):** ok vuruş yönünün **karşısında** doğar ve **yarım tur**
  döner (kayma ±180° → 0). Dönüş yönü saldırının dönüş yönüdür. (Tablet testinden sonra,
  kullanıcı "fazla zor" dedi, 2026-12-06) Dönüş **yolun yarısında** tamamlanır, kalanını düz
  gelir; sarmal okların süre çarpanı **1,5** (daha yavaş).
- Uyarı parıltısı okun **gerçekten doğduğu noktada** yanar (Aldatmaca hariç). Doğma çemberi
  kısa kenarın %45'i olduğundan her açıdaki nokta ekranın içindedir.
- Sarı "sıradaki ok" oran/varış süresine göre çalıştığından tüm yollarda aynen geçerli.

### 13.7 Saldırıların yeni halleri
| # | Saldırı | Yeni hali | Havuz |
|---|---|---|---|
| 1 | **Kıskaç** | "Isırıklar": her ısırıkta **iki ok aynı anda doğar**, ~3–4 ısırık (~8 ok). Hak yoksa ve çifte kalkan kapalıysa oklar arka arkaya varır (aralık 0,4 sn'den zorluk eğrisiyle 180. sn'de 0,25 sn'ye); sarı ok sırayı gösterir. Hak varsa ya da çifte kalkan açıksa ısırık **karşılıklı iki taraftan aynı anda** varır: ya çifte kalkan açılır ya da hak bir oku yutar. Hak durumu **her ısırığın doğuşunda** yeniden bakılır; açık çifte kalkan ancak kalan süresi çiftin varışına yetiyorsa ve kalan blok hakkı yoldaki karşılıklı çiftlerden fazlaysa "açık" sayılır. | 0. sn |
| 2 | **Yağmur** | Seçilen tek taraftan, **açılı** yollarla (±30°, her ok rastgele açı) 8–10 ok (bekleme ~0,35); uyarılar o tarafa serpilir. Hepsi aynı vuruş yönünde (aralık sınırı 0,12 sn). | 0. sn |
| 3 | **Girdap** | ~6 **sarmal** ok (1,5 kat yavaş); doğuş tarafları sırayla döner (üst, sağ, alt, sol…), her ok doğduğu yerin karşısından vurur. | 45. sn |
| 4 | **Ping-Pong** | Oyun bir **eksen** seçer (yatay/dikey). **Duyuru:** o eksenin iki tarafında uyarı ışıkları sırayla, her biri bir sesle yanar; sırayı ve sayıyı (5–8, rastgele) bildirir. Duyuru bitince oklar **aynı sırayla** gelir (bugünkü hızlanan ritimle). Duyuru sırasında yeni ok doğmaz. | 45. sn |
| 5 | **Kuşatma** | 60. sn'den **kolay hali**: 5 yavaş ok, daha geniş aralık (Claude'un kararı: bekleme 0,6, süre 2,0). **120. sn'den** sonra bugünkü tam hali (8 ok). İkisi aynı adla görünür. | 60 / 120 sn |
| 6 | **Aldatmaca** | Düz oklar; ama uyarı ışığı okun **tam karşı tarafında** yanar (tüm oklarda). Kural isim kartıyla bildirilir. | 90. sn |
| 7 | **Fırtına** | Rastgele taraflardan düz oklar, tekli oklardan **~%20 hızlı** (süre çarpanı ~0,83). | 90. sn |
| 8 | **Çifte Girdap** | **Sarmal** oklar (1,5 kat yavaş) sırayla **karşılıklı iki taraftan** doğar (iki kollu girdap), ~8 ok, giderek hızlanır. | 150. sn |

Ağırlıklar (§11.6) korunur; yeni haller tablette denenip yeniden ayarlanır.

### 13.8 Adillik (§12'ye ek)
- Varışa göre adillik **vuruş yönüne** bakar (doğuş tarafına değil).
- Tek istisna: hak/çifte kalkan varken Kıskaç'ın **karşılıklı eş zamanlı çifti**. Çiftin iki oku
  birbirine karşı sınır denetiminden muaftır; diğer oklara karşı ikisi de denetlenir. Çiftin
  biri ertelenmesi gerekirse ikisi birlikte ertelenir.
- Ping-Pong duyurusu ve isim kartı sırasında yeni uyarı başlamaz (§11.9 ile aynı kural).

### 13.9 Görünüm ve ses
- Çifte kalkan butonu, karşı kalkan ve hak göstergesi kodla çizilir; renkler temadan
  (gerekirse yeni tema anahtarları her temaya eklenir, `test_tema` denetler).
- Duyuru sesi ve çifte kalkan açılma sesi mevcut `.wav`'ların farklı perdeleriyle (`Ses.SESLER`).
- Yeni ekran metni gerekirse `tr()` ile (TR + EN).

### 13.10 Sıra (her adım tablette ayrı test edilir)
1. Çifte kalkan + hak (halkanın yerini alır).
2. Ok yolları: açılı (Yağmur), sarmal (Girdap, Çifte Girdap).
3. Uyarı türleri: Aldatmaca'nın ters ışığı, Ping-Pong'un duyurusu.
4. Kıskaç ısırıkları (hakka göre), Kuşatma'nın kolay/tam hali, Fırtına'nın hızı.

### 13.11 Uygulayıcıya kalanlar
Veri biçiminin tam hali (yeni alan adları, Kuşatma'nın iki halinin nasıl yazılacağı), butonun
tam yeri ve çizimi, duyuru temposu, karşı kalkanın solma animasyonu, Kıskaç ısırıklarında
hangi taraf çiftlerinin seçileceği.

### 13.12 İlerleme
Ayrıntılı adımlar: [UYGULAMA_PLANI_3.md](UYGULAMA_PLANI_3.md). Her adım tablette test edilip
onaylanınca işaretlenir.

- [x] Adım 1 — Çifte kalkan + hak — 2026-12-06
- [x] Adım 2 — Ok yolları — 2026-12-06 (kullanıcı: Girdap hissi ileride daha iyileştirilebilir)
- [ ] Adım 3 — Uyarı türleri
- [ ] Adım 4 — Kıskaç, Kuşatma, Fırtına

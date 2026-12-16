# TheShield — Tasarım ve Plan

> Bu dosya projenin tek doğruluk kaynağıdır. Kararlar burada; ilerleme en altta.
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

Her görev tablette test edilip onaylanınca işaretlenir.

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
Her görev tablette test edilip onaylanınca işaretlenir.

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

## 13. 3. aşama — Saldırı kimlikleri ve ayna kalkan (tasarım, 2026-12-06)

### 13.1 Amaç ve neden
Saldırılar şu an yalnızca yön sırası ve ritimle ayrışıyor; Kuşatma dışında hepsi tekli oklarla
aynı hızda ve düz geliyor. Ekranda birbirine benziyorlar, adlarının bir anlamı kalmıyor
(kullanıcı: "diğer oklar kadar yavaş ve sıradan geliyorlar"). Ayrıca oyuncunun kendi
kararıyla kullandığı bir koz yok; halka kendiliğinden oluşup kendiliğinden kırılıyor.
Bu aşama her saldırıya **görünce tanınan bir kimlik** ve oyuncunun **ne zaman harcayacağına
kendisinin karar verdiği** bir güç (ayna kalkan) getirir.

### 13.2 Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Her saldırı adını ekrandaki davranışından hak eder (aşağıdaki tablo).
- Ayna kalkan: kazanılır, oyuncu istediği an açar; açmazsa hak bir kez ölümden kurtarır.
- Kuşatma ve Kıskaç ayna kalkanın "yeri" olan saldırılardır (Çifte Girdap çıkarıldı). Kıskaç
  yalnızca hak varken gelir ve ayna bitince biter.

**Hedef olmayanlar (bu aşamada)**
- Ayna kalkan yükseltmeleri (süre, ok sayısı) — §8'e not edildi.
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
- §5.2 Koruma halkası: kendiliğinden halka kalkar; yerini **ayna kalkan hakkı** alır (13.5).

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

### 13.5 Ayna kalkanı
- **Ad (kullanıcı, 2026-12-06):** eski adı "çifte kalkan"; plan ve ekranda **Ayna kalkanı**.
  Kodda sınıf adı `CifteKalkan` olarak kaldı (gereksiz büyük yeniden adlandırma olmasın).
- **Hak:** Her **40 blokta** 1 hak (en fazla 1). Hak varken blok sayacı durur; hak harcanınca
  sıfırdan sayılır. Hak varken kalbin etrafındaki halka görünür (bugünkü halka çizimi "hak var"
  göstergesi olur) ve buton parlar.
- **Açma:** Ekranın alt köşesinde (güvenli alan içinde, başparmağın yetiştiği yerde) kodla
  çizilmiş bir buton; masaüstünde **Boşluk** tuşu. Butona dokunmak kaydırma sayılmaz.
  **Çift dokunuş (2026-12-06):** ekranın herhangi bir yerine kaydırmasız iki hızlı dokunuş
  (bitişleri arası ≤ 0,3 sn, aralarında ≤ 4 kaydırma eşiği) da açar (`KaydirmaAlgilayici.bitir`);
  buton hak göstergesi olarak kalır.
  Hak yokken buton sönük ve işlevsizdir.
- **Açıkken:** Kalkanın tam karşısında ikinci bir kalkan belirir, asıl kalkanla birlikte döner.
  **8 sn** dolunca ya da karşı taraf **6 ok** blokladığında (hangisi önce) kapanır. Yalnızca
  karşı tarafın blokları sayılır. Kalan süre karşı kalkanın incelmesi/solmasıyla görünür.
  Açılınca ayna hakkı harcanır. **Halka ayrı (kullanıcı, 2026-12-07, tablet):** her 40 blok
  ayna hakkını da halkayı da doldurur; aynayı açmak halkayı harcamaz, ayna açıkken üçüncü bir
  taraftan gelen oku halka yutar. Halka kırılınca ayna hakkı kalır. İkisi doluyken sayaç durur,
  biri eksikken sayar; 40'ta eksik olan dolar. Bölümün verdiği hak da ikisini birden verir.
- **Açılmazsa:** Hak, eski halka gibi kalbe değen **bir oku yutar** ve gider (mevcut kırılma
  efekti ve sesi).
- Karşı kalkanın blokları da skora ve yeni hakkın 40'lık sayacına sayılır.
- Sayılar (40, 8 sn, 6 ok) tek yerde durur (`CifteKalkan`) ve tablette ayarlanır. Tablet
  geri bildirimi (2026-12-06, Kıskaç): 3 okluk ayna yüksek hızda ~1,2 sn'de doluyordu (arkadan
  gelen yan ısırık okları da sayılıyor), "ok toleransını uzat" → 3 → 6 ok, süre 5 → 8 sn.
  Ardından Kıskaç aynaya bağlandı (§13.7): yalnızca hak varken gelir, açmayan ölür, ayna bitince
  biter.

### 13.6 Ok yolları
- **Düz:** bugünkü gibi (kayma 0).
- **Açılı (Yağmur):** ok, vuruş yönünden en fazla **±30°** sapmış bir noktada doğar ve düz bir
  çizgiyle merkeze iner (kayma sabit). Kalkan yayı ±45° olduğu için ok görünür olarak kalkana çarpar.
- **Sarmal (Girdap):** ok vuruş yönünün **karşısında** doğar ve **yarım tur**
  döner (kayma ±180° → 0). Dönüş yönü saldırının dönüş yönüdür. (Tablet testinden sonra,
  kullanıcı "fazla zor" dedi, 2026-12-06) Dönüş **yolun yarısında** tamamlanır, kalanını düz
  gelir; sarmal okların süre çarpanı **1,5** (daha yavaş).
- Uyarı parıltısı okun **gerçekten doğduğu noktada** yanar. Doğma çemberi
  kısa kenarın %45'i olduğundan her açıdaki nokta ekranın içindedir.
- Sarı "sıradaki ok" oran/varış süresine göre çalıştığından tüm yollarda aynen geçerli.
- **Hafif açılı (2026-12-06):** serbest oklar ve yolu yazılmamış saldırıların (Kıskaç, Ping-Pong,
  Kuşatma, Aldatmaca, Fırtına) **her** oku aynı kenardan 0 ile ±10° arası rastgele açıyla gelir
  (`OkYolu.ACILI_HAFIF`). İlk sürüm (okların %25'i, 3–15°) yerine kullanıcı kararı: oran sınırı
  yok, açı 10°; tablette denenip daraltılabilir ya da kaldırılabilir. Vuruş yönü değişmez;
  Yağmur ±30°, Girdap sarmal kalır.

### 13.7 Saldırıların yeni halleri
| # | Saldırı | Yeni hali | Havuz |
|---|---|---|---|
| 1 | **Kıskaç** | Ayna kalkanının saldırısı (kullanıcı kararı, 2026-12-06). **Yalnızca ayna kalkanı hakkı varken** havuza girer (ağırlığı 1,0); hak yoksa hiç gelmez. Oyuncu "Kıskaç" kartını görünce aynayı açar (kart bittikten sonra ilk ısırığa **0,5 sn pay**, `"kart_sonrasi"`); **açmazsa ölür** (ısırıklar beklemeden sürer; hak bir oku yutar, sonraki öldürür). Yalnızca **ısırıklardan** oluşur: iki ok karşılıklı taraflardan **tam 180° simetrik** (aynı sapma, aynı doğru), aynı anda doğar ve varır; başka ok yok. Asıl kalkan bir ısırığın **yalnızca bir okunu** durdurur (birini bloklayıp karşıya dönmek kurtarmaz); eşini ancak ayna durdurur. Açık ayna yalnızca kendisinin karşılayabileceği ısırığı gönderir (süresi varışa yetiyor, bloğu kalkana değmemiş çiftlerden fazla). **Bu saldırıda açılan ayna bitince** (6 blok ya da 8 sn) Kıskaç biter. Önceki saldırıdan kalan ayna hâlâ açıksa kapanana kadar bekler. | 0. sn (hakla) |
| 2 | **Yağmur** | Seçilen tek taraftan, **açılı** yollarla (±30°, her ok rastgele açı) 8–10 ok (bekleme ~0,35); uyarılar o tarafa serpilir. Hepsi aynı vuruş yönünde (aralık sınırı 0,12 sn). | 0. sn |
| 3 | **Girdap** | ~6 **sarmal** ok (1,5 kat yavaş); doğuş tarafları sırayla döner (üst, sağ, alt, sol…), her ok doğduğu yerin karşısından vurur. | 45. sn |
| 4 | **Ping-Pong** | Oyun bir **eksen** seçer (yatay/dikey). **Duyuru:** o eksenin iki tarafında uyarı ışıkları sırayla, her biri bir sesle yanar; sırayı ve sayıyı (3–5, rastgele; tablet testinden sonra 5–8'den indirildi) bildirir. Duyuru bitince oklar **aynı sırayla** gelir. Duyuru sırasında yeni ok doğmaz. (Tablet testinden sonra, 2026-12-06) Duyuru ışıkları normal uyarının iki katı büyüklükte, hemen parlak yanıp sönen flaşlar; iki tarafın sesi perde 0,8 / 1,6. Sıra bilindiği için oklar hızlı: süre çarpanı 0,65 (~1,5 kat hızlı), bekleme çarpanı 0,45 → 0,25. | 45. sn |
| 5 | **Kuşatma** | Üç halde zorlaşır (kullanıcı, 2026-12-06; sayılar Claude'un): **60. sn** 5 ok, 1,5 kat yavaş, bekleme 0,65; **120. sn** 8 ok, 2 kat yavaş, bekleme 0,6; **180. sn** 12 ok, 3 kat yavaş, bekleme 0,6 (adillik sınırı 0,25 sn'ye iner). Aynı anda yoldaki ok ~3 → ~5 → ~7-8. Hepsi aynı adla görünür; tanımda `"haller"`, seçim `Saldiri.hal(tanim, t)`. | 60 / 120 / 180 sn |
| 6 | **Aldatmaca** (yeni) | Eskisi çıkarıldı ("sevmedim"). **Yenisi (2026-12-06, §15), iki tur:** A tarafından ~3 kat yavaş bir ok (süre 3,2); o yolun **1/4'ündeyken** onu sollayan normal hızda 3 ok (ilki aynı taraftan). Hızlılar bitince karşıdan 2. yavaş ok çıkar; zamanı öyle ki 1. yavaş ok kalbe vardığında 2. yavaş ok yolun 1/4'ündedir ve o an 2. turun 3 hızlısı çıkar. Adımlara "çapa" eklendi: `[j, oran]` = j. ok yolun o kadarını alınca çık. **Sarı yalan söyler:** yavaş ok yoldayken sarı (önce varacak) yavaş oktadır (`"yalanci_sari"`), beyazlar önce çarpar ve beyaz kırılır. Yalan yalnızca Aldatmaca'nın kendi oklarını kapsar (`Ok.aldatmaca`). Her hızda zincir ve adillik testli. İlk sürüm (2,5 kat yavaş + 0,6 süreli 3–4 ok tek tur) tablette "çok zor" bulundu. | 60. sn |
| 7 | **Fırtına** | Karışık taraflardan **Yağmur'umsu sağanaklar** (kullanıcı, 2026-12-06; sayılar Claude'un): 6 sağanak, her biri **2, 3 ya da 4 ok** aynı taraftan hızlı hızlı (bekleme 0,35, Yağmur gibi ±30° açılı); taraf her sağanakta değişir, sağanaklar arası 0,9. Toplam 12–24 ok (biraz uzun). Tanımda `"saganak"`. Eski "~%20 hızlı oklar" fikri bunun yerine bırakıldı. | 90. sn |
| 8 | ~~**Çifte Girdap**~~ | **Çıkarıldı** (kullanıcı, 2026-12-06: "sevmedim"; zorluğu ayarlansa da beğenilmedi). Ayna kalkanın yeri artık Kuşatma ve (Görev 4'ten sonra) Kıskaç. | - |

Ağırlıklar (§11.6) korunur; yeni haller tablette denenip yeniden ayarlanır.

### 13.8 Adillik (§12'ye ek)
- Varışa göre adillik **vuruş yönüne** bakar (doğuş tarafına değil).
- Tek istisna: Kıskaç'ın **karşılıklı eş zamanlı çifti** (ısırık). Çiftin iki oku
  birbirine karşı sınır denetiminden muaftır; diğer oklara karşı ikisi de denetlenir. Çiftin
  biri ertelenmesi gerekirse ikisi birlikte ertelenir.
- Ping-Pong duyurusu ve isim kartı sırasında yeni uyarı başlamaz (§11.9 ile aynı kural).

### 13.9 Görünüm ve ses
- Ayna kalkan butonu, karşı kalkan ve hak göstergesi kodla çizilir; renkler temadan
  (gerekirse yeni tema anahtarları her temaya eklenir, `test_tema` denetler).
- Duyuru sesi ve ayna kalkan açılma sesi mevcut `.wav`'ların farklı perdeleriyle (`Ses.SESLER`).
- Yeni ekran metni gerekirse `tr()` ile (TR + EN).

### 13.10 Sıra (her adım tablette ayrı test edilir)
1. Ayna kalkan + hak (halkanın yerini alır).
2. Ok yolları: açılı (Yağmur), sarmal (Girdap).
3. Uyarı türleri: Ping-Pong'un duyurusu (Aldatmaca çıkarıldı).
4. Kıskaç ısırıkları (hakka göre), Kuşatma'nın kolay/tam hali, Fırtına'nın hızı.

### 13.11 Uygulayıcıya kalanlar
Veri biçiminin tam hali (yeni alan adları, Kuşatma'nın iki halinin nasıl yazılacağı), butonun
tam yeri ve çizimi, duyuru temposu, karşı kalkanın solma animasyonu. Kıskaç'ta tablette
ayarlanabilecekler: ısırık arası çarpan (0,8), adım sayısı (10, aynanın 6 bloğundan fazla),
`SaldiriAkisi.AYNA_YOKLAMA` / `AYNA_PAYI`.

### 13.12 İlerleme
Her adım tablette test edilip onaylanınca işaretlenir.

- [x] Adım 1 — Ayna kalkan + hak — 2026-12-06
- [x] Adım 2 — Ok yolları — 2026-12-06 (kullanıcı: Girdap hissi ileride daha iyileştirilebilir)
- [x] Adım 3 — Uyarı türleri
- [x] Adım 4 — Kıskaç, Kuşatma, Fırtına (kullanıcı kararı: §14 Bölümler'den sonra)
  - Kıskaç ısırıkları + çift dokunuşla ayna kalkanı — kodlandı, tablet testi bekliyor (2026-12-06).
    Kullanıcının yeniden tanımı: Kıskaç **ayna şartlı** (`"ayna_sart": true`): `Saldiri.havuz/sec`
    hak yoksa onu dışarıda bırakır. 10 adımlı (`R`) ısırık listesi; her ısırık karşılıklı, aynı
    anda, aynı sapmayla (180°). `SaldiriAkisi.ayna_durumu` her ısırıkta GONDER / BEKLE / BITIR
    der: ayna açılmadıysa GONDER (açmayan ölür), bu saldırıda açılan ayna yetmiyorsa BITIR.
    Yoldaki çiftler kalkana değme anına (+ `AYNA_PAYI`) kadar sayılır ki ayna 6 bloğun hepsini
    kullansın. `Carpisma.ok_kontrol`: eşi asıl kalkanla durdurulan ısırık okunu asıl kalkan
    durduramaz (ok `cift` numarası taşır). Bölümde Kıskaç'ın **her tekrarından önce** `"hak"`
    olayı → `OkUretici.hak_verildi` → oyuncuya hak. Benzetim: aynayı açan otomatik oyuncu 4 hızı
    da tamamlıyor (her tekrarda tam 6 ısırık); açmayan her hızda ölüyor.
    Kart sonrası 0,5 sn pay (kullanıcı, 2026-12-06): `"kart_sonrasi"` alanı, yalnızca Kıskaç'ta.
    Test çalıştırıcı artık dosya süzebilir: `calistir.gd -- test_akis test_saldiri`.
  - Kuşatma üç hali — kodlandı, tablet testi bekliyor (2026-12-06). Bölümde 1–2. hız ilk hal,
    3. hız ikinci, 4. hız üçüncü (kademe saniyesi 0/60/120/180).
  - Fırtına sağanakları — kodlandı, tablet testi bekliyor (2026-12-06).

## 14. 4. aşama — Bölümler (tasarım, 2026-12-06)

### 14.1 Amaç ve neden
Her saldırı için kısa, "atıştırmalık" bir bölüm. Ana menüde **Bölümler** ekranı saldırıları
listeler; birine dokununca o saldırı oyundaki hızlarda art arda gelir. İki amacı var
(kullanıcı): **kullanıcının saldırıları tek tek, istediği hızda kolayca test etmesi** ve
**oyuncunun bir saldırının nasıl davrandığını görüp öğrenmesi**. Ana oyunda karşılaşınca açılan
bölümler oyuncuya bir ödül gibi de gelir.

### 14.2 Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Her saldırı için 4 hız kademesi olan bir bölüm; ulaşılan kademeden devam edilebilir.
- Bölüm **meydan okumadır**: ok değerse (hak yoksa) bölüm biter (kullanıcı kararı).
- Bir saldırının bölümü, ana oyunda o saldırıyla **ilk karşılaşınca** açılır (kullanıcı kararı).
- Test sürümünde her şey açık olabilir; kullanıcı 180 hızını anında deneyebilir.

**Hedef olmayanlar (bu aşamada)**
- Yıldız/puan sistemi, bölüm skor rekoru. Yalnızca "ulaşılan kademe" ve "tamamlandı".
- Saldırıların karışık geldiği bölümler; her bölüm tek saldırıdır.
- Görev 4 değişiklikleri (Kıskaç ısırıkları, Kuşatma kolay/tam, Fırtına hızı) — bölümlerden
  **sonra** yapılır (kullanıcı kararı, 2026-12-06); bölümler onları test etmeye yarar.

**Anti-hedefler**
- Ana oyunun kurallarından **ayrışan** bir bölüm oyunu: kalkan, çarpışma, adillik, ok yolları,
  uyarılar ve ayna kalkan ana oyundakiyle **aynı kodla** çalışır.
- Ana oyunu bozma riski: bölüm mantığı ana oyunun saldırı akışına dallanma olarak girmez.
- Test etmeyi yoran akış (her denemede baştan başlamak) — bu yüzden ulaşılan kademeden başlanır.

### 14.3 Değerlendirilen yaklaşımlar
| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Ayrı `BolumAkisi` sınıfı + mevcut oyun sahnesi** ✅ (kullanıcı seçti) | Kalkan, çarpışma, ayna kalkan, pause, geri tuşu aynen çalışır; yeni mantık tek, testli bir sınıfta | Oyun sahnesine bir "bölüm modu" eklenir |
| B) `SaldiriAkisi`'na bölüm bayrağı | Daha az dosya | Ana oyunun kalbine "bölüm müyüz?" dalları girer; ana oyunu bozma riski |
| C) Bölüm için ayrı oyun sahnesi | Tam bağımsız | Oyun döngüsü kopyalanır; her kalkan değişikliği iki yerde yapılır |

### 14.4 Bölümün akışı
- **Kademeler:** Hızlar ana oyunun saniyesine göre: **0, 60, 120, 180** (`Zorluk` bu
  saniyelerdeki varış süresi ve aralığı verir). Bir kademe içinde hız **sabittir**.
- **Kademe:** Başında üstte "Hız 2/4" bildirimi ve kısa bir nefes; sonra saldırı **2 kez**
  oynar (her seferinde isim kartı + yeni rastgele taraf/dönüş). İkinci tekrarın son oku kalbe
  vardıktan kısa bir süre sonra kademe geçilmiş sayılır. *(2 tekrar ve süreler Claude'un önerisi;
  tablette ayarlanır.)*
- **Bitiş:** Ok değerse ve ayna kalkan hakkı yoksa bölüm biter → bölüm sonu ekranı:
  "Hız 3/4'e ulaştın", butonlar **Bu hızdan tekrar** ve **Bölümler**. 4. kademe geçilirse
  "Tamamlandı" ekranı, butonlar **Tekrar** ve **Bölümler**.
- **Ayna kalkan:** Kuşatma'da **her kademe başında hak hazır verilir** (önceki kademeden kalan
  hak da yenilenmiş olur); Kıskaç'ta (2026-12-06) **her tekrarın başında**, isim kartından
  hemen önce. Diğer saldırılarda hak hiç verilmez. Bölümde bloklarla hak **kazanılmaz**;
  saldırı saf haliyle denenir. Hangi saldırının hak alacağı saldırı tanımında bir alanla
  belirtilir. *(Claude'un kararı.)*
- Kıskaç ve Kuşatma'nın kolay/tam halleri (Görev 4) zaten oyun saniyesine bakar; kademe
  saniyesi verildiği için ilk iki kademede kolay, son ikisinde tam hal gelir (kullanıcı onayladı).
- Bölümde skor rekoru değişmez; HUD'da skor yerine saldırının adı ve kademesi görünür
  (ör. "Girdap · Hız 2/4"). Süreyle gelen "Daha hızlı!" bildirimi bölümde çıkmaz.
- "Bu hızdan tekrar" ve pause'daki **Tekrar**, oyuncunun **o an bulunduğu** kademeden başlatır
  (bölüme hangi kademeden girdiğinden değil).
- Pause ekranı aynen çalışır: **Devam**, **Tekrar**, **Menü** (Bölümler ekranına döner). Android geri tuşu: bölümdeyken duraklatır; bölüm sonu ekranında ve
  Bölümler ekranında bir önceki ekrana (Bölümler → ana menü) döner.

### 14.5 Bölümler ekranı
- Ana menüde yeni **Bölümler** butonu. Bölümler ekranı `Saldirilar.LISTE` sırasıyla her
  saldırı için bir satır gösterir. Konum/boyutlar kısa kenara göre; tablette yatayda 8 satır
  sığmazsa liste kaydırılır.
- **Açık satır:** saldırının adı + 4 kademe butonu (1–4). Ulaşılan kademeye kadar olanlar
  basılabilir, sonrakiler sönük. Tamamlanan saldırıda "Tamamlandı" işareti (yazı ya da
  kodla çizilmiş işaret; font'ta olmayabilecek özel karakter kullanılmaz).
- **Kilitli satır:** ad yerine "?" ve "90. sn'de çıkar" gibi bir ipucu; dokunulmaz.
- Üstte **Geri** butonu (ana menüye).
- **Test sürümü:** Bölümler ekranında yalnızca test sürümünde görünen **"Test: tümü açık"**
  aç/kapa butonu. Açıkken tüm saldırılar ve tüm kademeler oynanabilir (kayda yazılmaz);
  kapalıyken gerçek kilitler görünür, böylece kilit davranışı da tablette denenebilir.
  Bu düğme açıkken oynanan bölümler kayda **hiçbir şey yazmaz**; böylece kilit denemesi
  bozulmaz. Varsayılan: açık. *(Claude'un kararı; §8'deki "kısayolu kaldır" notuna eklenir.)*

### 14.6 Kayıt
- Her saldırı için tek bir sayı ("ulaşılan"): **0** = görülmedi (kilitli), **1–4** = o
  kademeye kadar açık, **5** = tamamlandı. `ayarlar.cfg`'de `bolumler` bölümünde, saldırı adı
  anahtarıyla. Bozuk/eksik değer 0 sayılır (mevcut `Kayit` davranışıyla aynı).
- Ana oyunda bir saldırının isim kartı çıktığında (test kısayoluyla başlanan oyun dahil)
  değeri 0 ise 1 olur.
- Bölümde bir kademe geçilince değer en az bir sonraki kademe olur; 4. kademe geçilince 5.
  Değer hiç azalmaz.

### 14.7 Kod yapısı (Claude'un kararı, uygulamada netleşir)
- **`BolumAkisi`** (yeni, `RefCounted`, testli): içeride bir `SaldiriAkisi` kullanır,
  `saldiri_kur(tanim, kademe_saniyesi)` ile saldırıyı başlatır, serbest bölümü hiç
  çalıştırmaz. Ok üreticinin tükettiği arayüzün aynısını sunar (`ilerle(delta, t) -> Array`,
  aynı olay biçimleri) ve iki yeni olay ekler: `{ "tur": "kademe", "no": int }` (kademe
  başladı) ve `{ "tur": "tamamlandi" }`. Hangi hızda olduğunu oyun döngüsüne bildirir
  (oyun, `uretici.varis_suresi` ve `t` için ana oyunun `gecen_sure`'si yerine bunu kullanır).
  "Son ok kalbe vardı" bilgisi `SaldiriAkisi`'nın zaten tuttuğu varış listesinden okunur.
- **Ok üretici** akışı kendisi kurmak yerine dışarıdan alabilir (ana oyun: `SaldiriAkisi`,
  bölüm: `BolumAkisi`).
- **Oyun** (`oyun.gd`): bölüm modu (hangi saldırı, hangi kademe). Vuruşta oyun sonu yerine
  bölüm sonu; ayna kalkanın blokla kazanılması bölümde kapalı; isim kartı olayında ana oyunda
  "görüldü" kaydı.
- **Durum:** Bölümler ekranı için yeni bir durum (geri tuşu buna göre davranır).
- **Arayüz:** yeni `bolumler_ekrani` (liste), bölüm sonu için mevcut bitiş ekranının bölüm
  metinleriyle gösterilmesi (ayrı ekran gerekmez). Tüm metinler `tr()` ile TR + EN; renkler
  temadan; çizimler `_draw()`.
- **Ayar sayıları** (kademe saniyeleri, tekrar sayısı, nefes süreleri) `BolumAkisi`'nın başında
  tek yerde.

### 14.8 Sıra (her adım tablette ayrı test edilir)
1. **Bölüm oynanır:** `BolumAkisi`, oyunun bölüm modu, bölüm sonu/tamamlandı ekranı ve basit
   Bölümler ekranı — **her şey açık**, kayıt yok. *Tablette:* Bölümler → bir saldırı → istenen
   kademe; vurulunca bölüm sonu; "Bu hızdan tekrar" aynı kademeden başlar.
2. **Kilit ve ilerleme:** kayıt (görüldü, ulaşılan kademe, tamamlandı), kilitli satırlar,
   "Test: tümü açık" düğmesi. *Tablette:* düğme kapalıyken ana oyunda 45 sn'yi geçince Girdap ve
   Ping-Pong açılır; bölümde 2. kademeyi geçince 3. kademe butonu açılır; uygulama kapanıp
   açılınca ilerleme durur.

### 14.9 Testler
- `BolumAkisi`: olay sırası (kademe → kart → oklar → … → sonraki kademe → … → tamamlandı),
  her kademenin doğru hızda olması, 3. kademeden başlayınca ilk olayın kademe 3 olması, son ok
  varmadan sonraki kademeye geçilmemesi, serbest bölümün tekli oklarının hiç gelmemesi,
  ana oyundaki adillik testinin bölüm olaylarında da geçmesi.
- `Kayit`: bölüm değerleri yaz/oku, bozuk değer 0, değer azalmaz.
- Duman testi: menü → Bölümler → bölüm başlar → vurulma → bölüm sonu → "Bu hızdan tekrar";
  pause → Menü Bölümler ekranına döner; geri tuşu zinciri; ana oyunda isim kartı "görüldü"
  yazar.

### 14.10 Uygulayıcıya kalanlar
Bölümler ekranının tam yerleşimi ve kademe butonlarının çizimi, nefes süreleri, "son ok vardı"
sonrası bekleme, `SaldiriAkisi`'nda varış listesini dışarı açan küçük yardımcı, ok üreticiye
akışın nasıl verileceği, bitiş ekranının bölüm metinleri için nasıl genişleyeceği.

### 14.11 İlerleme

- [x] Adım 1 — Bölüm oynanır (her şey açık) — kodlandı, tablet testi bekliyor. Ana menüde
  Bölümler ve Tema butonları kalbe binmesin diye yan yana alt satırda.
- [x] Adım 2 — Kilit ve ilerleme

## 15. Canlandırma (kısa tasarım, 2026-12-06)

**Neden:** Oyun durağan ve sıkıcı görünüyor; kullanıcı "animasyonlar şart" dedi. Saldırılar
beğenildi; bu tur yalnızca **görüntü ve ses** — oynanış, çarpışma ve zamanlama değişmez.

**Tarz (kullanıcının kararı):** neon (ışıma, bol kıvılcım, uzun iz). Animasyonlar her temada aynı;
farkı `Tema`'daki **efekt ayarları** belirler (renklerin yanında, temaya göre: ışıma, iz uzunluğu,
kıvılcım sayısı). Böylece "renk ve görünüm yalnızca temadan" kuralı korunur.

**Değerlendirilen yaklaşımlar:** (a) her temaya ayrı çizim kodu — iki kat iş, tutarsızlaşır;
(b) GPUParticles/shader — GL Compatibility'de ağır ve tabletteki performansı belirsiz;
(c) **seçilen:** `_draw()` ile aynı şekiller, temadan gelen birkaç sayıyla. Işıma, düşük
saydamlıkta üst üste çizilen daha kalın şekillerle taklit edilir.

**Parçalar:**
1. **Uyarı:** büyüyen dolu daire yerine dışarıdan içeri **daralan bir halka**; halka tam ok
   doğarken kapanır, ortada parlayan bir çekirdek. Ping-Pong duyuru flaşı da aynı dilde.
2. **Oklar:** doğarken küçükten büyüyerek belirir; arkasında yolunu izleyen (sarmal oklarda
   kıvrılan), solan bir **iz**. İz, okun yolundan hesaplanır (geçmiş konum tutulmaz).
3. **Blok:** kıvılcımlar, ok parçalara ayrılıp savrulur; kalkan kısa bir an parlar ve şişer.
4. **Kalkan dönüşü:** çarpışma için anında; ekranda ~0,08 sn yumuşak dönüş (en kısa yoldan,
   180°'de saat yönünde, yarıda gelen yeni kaydırma o anki açıdan devam eder; karşı kalkan da
   aynı açıyla döner).
5. **Kaybetme:** ekran sarsılır, kalp titreyip parçalanır, sonra görüntü **tüplü televizyon
   kapanır gibi** yatay bir çizgiye ezilir, çizgi bir noktaya küçülüp söner (~0,8 sn), sonra
   bitiş ekranı.
6. ~~**Sesler**~~ — **iptal (kullanıcı, 2026-12-06):** "ses işine şimdi girmeyelim"; tüm ses
   efektleri (dosyalar ve `araclar/` üreticileri) kaldırıldı, sesler için daha profesyonel bir
   çözüm aranacak. `Ses.cal` çağrıları ve ayarlardaki ses satırları yer tutucu olarak kaldı
   (`Ses.SESLER` boş).

**Ek istekler (kullanıcı, 2026-12-06, 1. adımın tablet testinden sonra):**
- **"Fiyuv" sesi:** ok doğarken kısa, kısık bir hava yarma sesi; perdesi her okta biraz değişir
  (Yağmur'da tekdüze olmasın). **Girdap** oklarında daha uzun, dalgalanan bir versiyonu.
- **Yeni Aldatmaca:** önce çok yavaş bir ok, hemen ardından onu sollayan 3–4 hızlı ok.
  **Sarı yalan söyler (kullanıcının kararı):** bu saldırıda sarı, kalbe ilk varacak oku değil
  yavaş oku gösterir; beyaz oklar önce çarpar. (Diğer saldırılarda sarı dürüst kalır.)
- **Açılı oklar:** serbest okların bir kısmı aynı kenardan hafif açıyla (±15°'ye kadar) gelir;
  Yağmur geniş açısını (±30°) korur; diğer saldırılar da arada bir açılı ok gönderebilir.

**Sıra (her adım tablette ayrı test edilir):** 1+2 → 3+4 → fiyuv sesleri → 5 + TV sesi →
yeni Aldatmaca ve açılı oklar (oynanış değiştiği için ayrı adım).

**Uygulayıcıya kalanlar:** süreler, parça sayıları, ışıma katman sayısı, eğriler.

### 15.1 İlerleme
- [x] Adım 1 — Uyarı halkası, ok doğuşu ve izi — tablette onaylandı (2026-12-06). Efekt ayarları
  `Tema.EFEKTLER` (ışıma, iz, kıvılcım); iz okun ucundan yol boyunca çizilir.
- [x] Adım 2 — Blok efekti ve kalkan dönüşü — tablette onaylandı (2026-12-06). Dönüş 0,08 sn
  (`Kalkan.DONUS_SURESI`), efektler `scriptler/efektler.gd`.
  Tablet geri bildirimi: neon ışıma "pixel pixel" → kodla üretilen Gauss geçiş dokularıyla
  yumuşak ışıma (`scriptler/isima.gd`); iz ekranda sabit uzunlukta (Girdap'ta uzamıyor).
- [x] Adım 3 — Fiyuv sesleri — tablette onaylandı (2026-12-06). İlk deneme (inceden kalına
  kayan tiz fiyuv, hızlı dalgalanan Girdap) beğenilmedi; 8 çeşit tablette dinlendi
  (`araclar/ses_denemeleri.py`). **Seçim:** ok için yumuşak rüzgar + savurma (her okta biri
  rastgele), Girdap için dönen rüzgar. Üretim `araclar/ses_uret.py`; `Ses.SESLER`'de
  "dosyalar" ile rastgele dosya, fiyuv -8 dB, perde ±%12. Ses havuzu 8.
  Aynı turda: ok hangi renkteyse (sarı/beyaz) o renkte kırılır (yeni Aldatmaca'da beyaz).
  (Rüzgar/savurma fiyuv sesleri sonra §18'deki müzikal sistemle değişti.)
- [x] Adım 4 — Kaybetme (sarsıntı, kalp, TV kapanması) — kodlandı, tablet testi bekliyor.
  `scriptler/kaybetme.gd`: 0–0,3 sn sönen sarsıntı; kalp 0,18 sn titreyip 8 dilime ayrılıp
  savrulur; 0,35–0,55 sn görüntü (HUD dahil) dikeyde çizgiye ezilir, 0,7 sn'de noktaya küçülür,
  0,85 sn'de söner; 0,15 sn sonra bitiş ekranı. Ezilme `viewport.canvas_transform` + arayüz
  katmanına uygulanır, çizgi ekran koordinatında çizilir. Bölümde vurulunca da aynı.
  TV sesi ve melodi iptal (parça 6).
- [x] Adım 5 — Yeni Aldatmaca (yalancı sarı) ve açılı oklar — kodlandı, tablet testi bekliyor.
  Aldatmaca 60. sn'den havuzda ve Bölümler'de; yalancı ok `Ok.yalanci`, `Ok.siradaki` onu seçer.
  Tablet geri bildirimi ("çok zor, hızlılar fazla hızlı"): iki turlu zincir haline getirildi
  (§13.7 satır 6); yavaş ok 3,2, hızlılar normal hız (1,0).
  Serbest ve yolu yazılmamış saldırı oklarının hepsi 0–±10° arası açılı. (Adım 4 sonraya kaldı.)

## 16. Ayarlar menüsü (kısa tasarım, 2026-12-06)

> **Güncel Ayarlar düzeni §34'te** (SES / DİL / GÖRÜNTÜ / OYUN başlıklı tek liste); tema artık
> Mağaza'dan seçilir (§35). Bu bölümde yalnızca hâlâ geçerli olan ilk kararlar kaldı.

**Neden:** Kullanıcı ses efektlerini açıp kapatmak ve ses düzeyini seçmek istedi; "zaten bir
ayarlar menüsü şarttı".

**Yerleşim (kullanıcı onayladı):**
- Duraklat menüsünde **Ayarlar** butonu (Devam / Tekrar / Ayarlar / Menü).
- Ayarlar ekranı üstte açılan bir katman: oyunun durumunu değiştirmez (duraklatılmış oyun
  duraklatılmış kalır); Geri ya da Android geri tuşu açıldığı ekrana döner.

**Kayıt:** `Kayit`'a `ses_acik` (varsayılan açık), `ses_duzeyi` (0–1, varsayılan 1).
Bozuk değer → varsayılan. Ses düzeyi algıya uygun olsun diye karesiyle uygulanır
(yarım → yaklaşık −12 dB).

### 16.1 İlerleme
- [x] Ayarlar menüsü ve duraklat menüsünde Ayarlar — tablette onaylandı (2026-12-06). Seçili
  seçenek vurgu rengiyle dolu (`ArayuzStil.secenek`).

## 17. Arayüz, logo ve optimizasyon (tasarım, 2026-12-06)

### 17.1 Amaç ve neden
Kullanıcı: menüler sade ama "çok çekmiyor", oyunun bir kimliği ve logosu yok; ayrıca oyun başka
telefonlarda da takılmadan çalışmalı. Refleks oyununda oyun alanı ana karakterdir: menü ayrı bir
sayfa değil, arenanın üstünde durmalı. Kullanıcının fikri: ana menüdeyken arkada kalbin etrafına
yavaş oklar gelir, kalkan kendi kendine savuşturur; görüntü uzaktan ve bulanıktır; kaydırınca
**netleşir ve yakınlaşır**, oyun oradan başlar.

### 17.2 Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Arkada kendi kendine oynayan bulanık demo; kaydırınca netleşip yakınlaşan geçiş.
- Tüm menü ekranlarında tek görsel dil (C düzeni, neon çizgi, Archivo Black, buton tepkisi).
- Logo (işaret + yazı) ve uygulama ikonu.
- Parlama her temada; Ayarlar'da **Parlama: Açık / Kapalı**.
- Ölçerek optimizasyon: ekranda FPS sayacı; Poco Pad ve web sürümüyle Apple cihazlarda test.

**Hedef olmayanlar (bu aşamada)**
- Ortada kalp yerine savaşçı/2B karakter, skinler (kullanıcı: "çok sonranın işi"; belki ayrı oyun).
- Oyun içi HUD'un (skor, duraklat butonu) yeniden tasarımı; sesler; yerel iOS sürümü (Mac+Xcode
  ister, sonra konuşulur).

**Anti-hedefler**
- Menü oyunu geciktirmesin: ekranda herhangi bir yerde kaydırmak her zaman hemen başlatır.
- Bulanıklık ya da demo zayıf cihazda takılma yaratmasın (gerekirse kendiliğinden kapanır).
- Demo skora, rekora, blokla hak kazanmaya sayılmaz; demoda ölüm yok.
- Mevcut kurallar bozulmaz: sabit piksel yok, renk yalnızca temadan, metin `tr()`, çizim kodla.

### 17.3 Değerlendirilen yaklaşımlar
**Menü yerleşimi** (taslaklarla gösterildi, kullanıcı **C**'yi seçti): A) logo üstte, butonlar
köşelerde; B) demonun kalbi logonun parçası; **C) sağda menü sütunu** — yatay tablete uygun,
büyük butonlar. Bedeli: arena solda durur, geçişte merkeze kayar.

**Logo** (kullanıcı **A**'yı seçti): yay+kalp, arma kalkanı, kuşatılmış kalp denendi; kullanıcı
"okun kalkana değip kırıldığı an"ı istedi. Üç hal: **A) çaprazdan gelen ok kalkana çarpar, gövde
ikiye kırılıp savrulur**, kıvılcım; B) uç kıymıklara ayrılır; C) çarpışma ışığı.

**Bulanıklık** (kullanıcı **2**'yi seçti): 1) iki geçişli gerçek bulanıklık — en güzel, en
pahalı; **2) ekran dokusunun küçültülmüş kopyalarından okuma (mipmap)** — ucuz, miktarı kademeli
değişir; risk: GL Compatibility'de çalıştığı önce küçük bir denemeyle doğrulanacak; çalışmazsa
3) düşük çözünürlükte çizip büyütme + çapraz geçiş (kullanıcıya söylenir).

### 17.4 Kararlar
**Ana menü (C düzeni).**
- Yatay ekranda menü sağda bir sütun (ekran genişliğinin ~%38'i); arena sol bölgenin ortasında,
  küçük (~%72) ve bulanık. Dikey ekranda (en < boy) sütun alt panele dönüşür, arena üst yarıda.
  *(Claude'un kararı.)*
- Sütun: logo (işaret + yazı), Rekor, **Oyna** (tek dolu, vurgulu buton), **Bölümler**,
  **Ayarlar**. Çark ve köşedeki Bölümler butonu kalkar. Test kısayolu yayına kadar kalır.
- Kaydırma (ana menüde, ekranın her yerinde) ve Oyna aynı işi yapar; Bölümler/Ayarlar açıkken
  kaydırma oyunu başlatmaz. Android geri tuşu bugünkü gibi çalışır. Geçiş ~0,6 sn: sütun dışarı kayar ve solar,
  bulanıklık 0'a iner, arena büyüyüp merkeze kayar; demo okları bu sırada silinir, oyun temiz
  başlar. *(süre ve oranlar Claude'un, tablette ayarlanır)*

**Demo.** Gerçek oyun kodunu kullanır: yavaş okların (ilk saniyelerin hızı) geldiği bir akış ve
sıradaki oka dönen otomatik kalkan. Skora, rekora, hakka sayılmaz; kalbe ok değmez (kalkan hep
yetişir; yetişmezse ok sessizce silinir).

**Diğer ekranlar** (aynı sütun, arkada bulanık arena) *(Claude'un kararı, kullanıcıya sunuldu)*:
- Bölümler ve Ayarlar: sütunun içeriği kayarak değişir (Geri ile döner). Bölümler listesi (7
  saldırı × 4 hız) sığmazsa sütun bu ekranda genişler. *(Claude'un kararı)*
- Duraklat: oyun olduğu yerde donar ve bulanıklaşır, sütun kayarak gelir (Devam / Tekrar /
  Ayarlar / Menü).
- Oyun Bitti: kaybetme canlandırması (TV kapanması) biter, ardından arena uzaklaşıp bulanık demo
  olarak geri gelir; sütunda skor, rekor, Tekrar / Menü. Bölüm sonu ekranları da aynı sütunda.
- Butonlar her yerde aynı neon çerçeve; dokununca kısa parlama + hafif büyüme.

**Logo.** İşaret A kodla çizilir (`_draw()`), menüde Archivo Black yazıyla ("THE" beyaz, "SHIELD"
vurgu rengi). **Uygulama ikonu bir dosya olmak zorunda** (Android başlatıcı ikonu): aynı çizim
kodundan bir araç betiğiyle üretilen SVG olur — elle çizilmiş PNG değil. *(kural istisnası;
kullanıcı onayına sunuldu)*

**Parlama.** `Tema.efekt("isima")` her temada parlama verir. Ayarlar'a **Parlama: Açık / Kapalı** satırı; `Kayit`'ta saklanır (varsayılan açık).
Kapalıyken tüm ışıma katmanları çizilmez — performans anahtarı da budur.

**Optimizasyon.**
- FPS sayacı (kare hızı + kare süresi), Ayarlar'dan açılır; yayında da kalabilir. *(Claude'un kararı)*
- Web sürümü (Godot web dışa aktarımı, tek iş parçacıklı): bilgisayardan yerel ağda yayınlanır,
  iPhone/iPad'de Safari'den açılır. Tarayıcı daha yavaştır: web'de akıcıysa telefonda rahattır.
- Ölçüm senaryosu: ana menü (demo + bulanıklık) ve en kalabalık saldırı (Kuşatma 3. hal, Hız 4/4).
- Bulanıklık kendiliğinden kapanma: menüde ilk ~2 sn ortalama FPS 45'in altındaysa bulanıklık
  yerine koyu bir örtü kullanılır. *(eşik Claude'un)*
- Ölçüm darboğaz gösterirse sırayla: kare hızını 60'ta sabitlemek, ok izinin nokta sayısını
  azaltmak, parlamayı zayıf cihazda varsayılan kapalı yapmak.

### 17.5 Sıra (her adım tablette ayrı test edilir)
1. FPS sayacı + web dışa aktarımı ve yerel yayın → Poco Pad ve iPhone'da **ilk ölçüm**.
2. Parlama her temada + Ayarlar'da Parlama düğmesi.
3. Bulanıklık denemesi (mipmap, Compatibility) + arkadaki demo.
4. Ana menü C düzeni, Oyna, netleşme/yakınlaşma/kayma geçişi, dikey ekranda alt panel.
5. Logo (menüde) + uygulama ikonu (SVG).
6. Diğer ekranlar C düzeninde: Bölümler, Ayarlar, Duraklat, Oyun Bitti / bölüm sonu; buton tepkisi.
7. Son ölçüm ve gereken düzeltmeler; bulanıklığın kendiliğinden kapanması.

### 17.6 Testler
Saf hesaplar birim testiyle: yerleşim (yatay/dikey sütun–panel alanları, arena merkezi ve ölçeği),
geçiş eğrisi (0 → 1: bulanıklık, ölçek, kayma), demo (skor/rekor/hak değişmez, ölüm yok), parlama
ayarının kaydı ve bozuk değer, FPS ortalaması ve kapanma eşiği, logo geometrisi (ok parçaları
kalkan yayının dışında). Duman: menü → kaydır → oyun (geçiş biter, demo okları silinir), duraklat
→ devam, oyun bitti → menü, Ayarlar'da parlama değişince kayıt.

### 17.7 Uygulayıcıya kalanlar
Sütunun tam oranları ve yazı boyları, geçiş eğrisinin biçimi, bulanıklık yarıçapı (LOD), demo
akışının hız ayarı, buton tepkisinin süresi, FPS sayacının yeri ve görünümü, SVG üretim betiğinin
yeri (`araclar/` gibi).

### 17.8 İlerleme
- [x] Tasarım onaylandı (2026-12-06).
- Kullanıcı kararı (2026-12-06): **Apple/web sürümü iptal**, ölçüm yalnızca Poco Pad'de; zayıf cihaz
  ölçülemediği için planın 8. görevi ölçümden bağımsız optimizasyonları içerir. Uygulama başka bir
  ajana (Antigravity/Gemini) devredildi.
- [x] **Görev 1 — FPS sayacı** (2026-12-06): `KareOlcer` (son 1 sn'lik kare kuyruğu), alt ortada
  `FpsGostergesi` ("60 FPS · 17 ms": ortalama + en kötü kare, 0,25 sn'de bir yazılır, gerçek saatle
  ölçer), Ayarlar'da **FPS sayacı: Açık / Kapalı** (`Kayit.fps_goster`, varsayılan kapalı). Testler
  + duman (`_fps_sayaci_ayardan_acilir`) geçti. Tablette kapatınca kayboluyor (kullanıcı onayladı).
  *Ruling:* gösterge plandaki gibi HUD'un içine değil, `Arayuz` katmanının son çocuğu olarak kondu —
  HUD menüde gizli ve diğer ekranların altında kalıyor; böylece menü/Ayarlar/oyun/duraklatmada
  hep en üstte. Güvenli alanı `oyun.gd` HUD ile birlikte uygular. Sol üstte skorla çakıştığı için
  (kullanıcı) **alt ortaya** taşındı; skor yerinde kaldı.
  - **İlk ölçüm (Poco Pad, 120 Hz ekran):** ana menü ve Kuşatma Hız 4/4 — **sabit 120 FPS**.
    Darboğaz yok; Görev 8'deki 60 FPS sınırı pil/ısınma için hâlâ anlamlı (120 Hz'de iki kat çizim).
- [x] **Görev 2 — Parlama ve Ayarlar'da açma/kapama** (2026-12-07):
  `Tema.parlama_ayarla(acik)` (`Kayit.parlama` varsayılan `true`, kaydeder, `degisti` yayar;
  kapalıyken `Tema.efekt("isima")` 0 döner). Ayarlar'da **Parlama: Açık / Kapalı**
  satırı (`PARLAMA`, TR + EN). `_tema_degisti()` artık `efektler` ve `kaybetme`'yi de yeniden çizer.
  Testler (174) + duman (`_parlama_ayardan_kapanir`) geçti, tablete yüklendi.
- [x] **Görev 3 — Arkadaki demo (bulanıklık kullanıcı kararıyla kaldırıldı)** (2026-12-07):
  - **Spike (yol 2 teknik olarak çalıştı, kullanıcı beğenmedi):** `bulaniklik.gdshader` Poco Pad'de
    çalıştı ve 120 FPS korundu, ancak kullanıcı görüntüyü beğenmediği için **bulanıklık tamamen
    kaldırıldı** (kullanıcı kararı 2026-12-07). Demo arkada net çizilir; Görev 4/6/7'de bulanıklık
    ve bulanıklığın kendiliğinden kapanması uygulanmayacak.
  - `Demo` (`scriptler/demo.gd`): `HIZ_SANIYESI = 0.0`, `kalkan_yonu(oklar)` kalbe en önce varacak
    okun yönünü seçer. `oyun.gd` MENU durumunda demoyu yürütür (blok yalnızca görsel efekt, skor/rekor/hak
    sayılmaz, vuruş sessizce silinir, oyuna geçince oklar temizlenir).
  - Testler (177) + duman (`_menude_demo_oynar`) geçti, tablete yüklendi.
  - **Menü ölçümü (Poco Pad, demo + parlama açık):** **120 FPS · 9 ms** (sabit 120 FPS).
- [x] **Görev 4 — Ana menü C düzeni ve yakınlaşma/kayma geçişi** (2026-12-07):
  - `Yerlesim` (`scriptler/yerlesim.gd`): yatayda sağ sütun (%38), dikeyde alt panel (%40),
    arena kalan alanın merkezinde (≤ %72 ölçek, dar/geniş oranlarda çakışmasız); `gecis(p, ekran)`
    kübik yavaşlayan eğriyle arena büyüyüp merkeze kayar, sütun dışarı kayıp solar (`GECIS_SURESI = 0,6 sn`);
    `dunya_donusumu()` yalnızca oyun dünyasını dönüştürür (`$Arayuz` etkilenmez).
  - `ArayuzStil.vurgulu_buton()` eklendi; `AnaMenu` C düzeninde yeniden kuruldu (başlık, Rekor,
    vurgulu **Oyna**, **Bölümler**, **Ayarlar**, kaydırma ipucu; çark `ayarlar_butonu.gd` ve köşe
    Bölümler kaldırıldı, test kısayolu kaldı). `OYNA` çevirisi (TR + EN) eklendi.
  - `oyun.gd`: Oyna ve ana menüde kaydırma `gecisi_baslat()` çağırır; geçişte geri tuşu ve odak
    kaybı temizce menüye döner, ekran dönüşünde yerleşim güncellenir (yarım dönüşüm kalmaz).
  - Testler (182) + duman (`_oyna_gecisle_baslar`, `_kaydirma_gecisle_baslar`, `_dikeyde_alt_panel`,
    `_geciste_geri_tusu`, `duman_oyun.gd` geçişle başlar) geçti; Poco Pad'e yüklendi (**120 FPS · 9 ms**).
- [x] **Görev 5 — Logo ve uygulama ikonu** (2026-12-07):
  - `Logo` (`scriptler/logo.gd`): İşaret A saf geometrisi (`Logo.isaret(k)` — kalp, kalkan yayı,
    ikiye kırılıp savrulmuş ok parçaları, ok ucu, 4 kıvılcım) + `_draw()` Tema renkleriyle ve
    yanında Archivo Black `"THE"` (`yazi`) + `"SHIELD"` (`kalkan`). Parlama kapalıyken ışıma çizilmez.
  - `araclar/ikon_uret.gd`: aynı `Logo.isaret(432)` geometrisi ve `Tema.TEMALAR["neon"]`
    renkleriyle `res://ikon.svg` üretir (`project.godot` → `config/icon` ve `export_presets.cfg`
    Android başlatıcı ikonlarına bağlandı; "No project icon" uyarısı kalktı).
  - `AnaMenu` sütununda başlık yazısı `Logo` ile değiştirildi. Testler (186) + duman testleri geçti.
- [x] **Görev 6 — Diğer ekranlar C düzeninde** (2026-12-07):
  - `Yerlesim.menu(ekran, genis := false)`: Bölümler ve Ayarlar için geniş sütun (%56 yatay / %62
    dikey), arena yine kalan alana sığar.
  - `ArayuzStil.tepki(buton)` (basınca kısa parlama + %5 büyüme, tüm butonlara bağlı), ortak
    `ArayuzStil.sutun_stili()` ve `ArayuzStil.sutun_kaydir()` kayarak açılma geçişi.
  - `BolumlerEkrani`, `AyarlarEkrani`, `PauseEkrani`, `BitisEkrani` C düzenine taşındı: Bölümler
    ve Ayarlar geniş sütunda (arkada demo), Duraklat'ta oyun olduğu yerde donar (hafif karartma +
    sütun kayar), Oyun Bitti / bölüm sonu canlandırması bitince dünya menü dönüşümüne döner ve demo
    yeniden başlar.
  - Testler (187) + duman (`_duraklatinca_sutun_acilir`, `_oyun_bitince_demoya_doner`) geçti;
    kablosuz ADB (`192.168.1.177:39317`) ile Poco Pad'e yüklendi.
- [x] **Görev 7 — Son ölçüm ve bulanıklık kapanması (kısmen iptal)** (2026-12-07):
  - Bulanıklık kullanıcı kararıyla kaldırıldığı için `KareOlcer.bulaniklik_acilsin_mi` ve koyu örtü
    düşüşü atlandı.
  - Görev 8 öncesi ölçüm (Poco Pad, 120 Hz sınırsız): ana menü + demo + parlama açık **120 FPS · 9 ms**;
    darboğaz yok.
- [x] **Görev 8 — Zayıf cihaz için ek optimizasyonlar** (2026-12-07):
  - **60 FPS sınırı + VSync:** `project.godot` → `application/run/max_fps=60`, `window/vsync/vsync_mode=1`
    (120 Hz ekranlarda boşa iki kat çizim yok; pil ve ısınma düşer).
  - **Gereksiz redraw denetimi:** `arena_cizim.gd` (`kalp_gorunur` setter'ı değer değişmeden çizmez),
    `efektler.gd` (`temizle()` boşken çizmez); `kalkan.gd`, `ok_uretici.gd`, `kaybetme.gd`, `logo.gd`
    zaten yalnızca değişiklikte `queue_redraw()` çağırır.
  - **Ok izi:** `Ok.IZ_NOKTA_SAYISI` 32 → 16 (sarmal Girdap'ta kırıklık olmadan iz/ışıma çizimi yarıya indi).
  - **Işıma dokuları ve bellek ayırmaları:** `Isima` dokularının tek sefer kurulduğu birim testle
    (`test_dokular_bir_kez_kurulur`) doğrulandı; `Isima.serit()` paylaşılan UV/dörtgen tamponları
    kullanır; `Ok._iz_ciz()` ve `_draw()` her karede yeni `PackedVector2Array`/`PackedColorArray`
    ayırmaz (üye diziler tekrar kullanılır).
  - **Düğüm sızıntısı koruması:** `duman_durum.gd`'ye 3 dakikalık (180 oyun sn) koşuda ok/kıvılcım/çocuk
    düğüm sayısının artmadığını doğrulayan `_uzun_oyunda_dugum_artmaz()` eklendi.
  - **Android sürüm ayarları doğrulandı:** `export_presets.cfg` yalnızca `arm64-v8a`, `project.godot`
    `import_etc2_astc=true`.
  - Tüm testler geçti (188 birim + iki duman); kablosuz ADB ile Poco Pad'e yüklendi.
    **Son ölçüm (60 FPS sınırı sonrası, Poco Pad):** **sabit 60 FPS · 18 ms** (kullanıcı onayladı).

### 17.9 Kullanıcı düzeltmeleri — Ayarlar penceresi, tam ekran Bölümler, dikeyde eski düzen (2026-12-07)
Kullanıcı tablette denedi: yatay ana menü iyi; ama Ayarlar/Bölümler'in aynı yan sütunda (genişleyerek)
açılması istenmedi, dikey görünüm "berbat", menüde logoya gerek yok. Kararlar:
- **Ayarlar** ekranın ortasında **pencere** olarak açılır (`Yerlesim.pencere(ekran)`: en = kısa kenar
  × 1,1, boy = kısa kenar × 0,9, ekranın %92'sini aşmaz); arkası karartılır, arkadaki menü/duraklat
  düzeni kıpırdamaz. `ArayuzStil.pencere_stili()` (dört kenar çizgi, yuvarlak köşe).
- **Bölümler** opak **tam ekran sayfa** (`ArayuzStil.sayfa_stili()`, liste eni kısa kenar × 1,2,
  ortalı); arkada demo oynamaz.
- **Dikey ekran = eski düzen:** panel yok, arena **tam ortada** (menü ölçeği 0,72), Rekor üstte, ipucu
  arenanın altında, **Bölümler ve Ayarlar sağ altta** (aynı buton düğümleri `Dikey/Kose`'ye taşınır;
  Oyna yok, kaydırınca başlar). Dikeyde duraklat ve bitiş ekranları da ortada küçük pencere
  (`KUCUK_PENCERE_EN 0,8`, `KUCUK_PENCERE_BOY 0,95`). Yatayda sütun düzeni aynen kaldı.
- **Logo ana menüden kaldırıldı** (`Logo` betiği uygulama ikonu üretimi için duruyor).
- Kaldırılanlar: `Yerlesim.menu(ekran, genis)` geniş sütun ve dikey alt panel.
- Testler: `test_yerlesim` (dikeyde arena ortada, pencere ortada/ekranda), duman (`_dikeyde_eski_duzen`,
  `_ayarlar_ortada_pencere`, `_bolumler_tam_ekran`, `_dikeyde_pause_ortada_pencere`). 188 test + iki
  duman testi geçti.

## 18. Ses — müzikal kalkan (tasarım, 2026-12-07)

### 18.1 Amaç ve neden
Kullanıcı: "Ses bu oyunun ruhunu belirleyecek; kendine has ve unutulmaz olmalı." Önceki iki deneme
beğenilmedi: kodla üretilmiş tek tek sesler (2026-12-06, kaldırıldı) ve Kenney CC0 kütüphanesinden
seçilen 60 aday ("berbat"). Ortak kusur: sesleri bağlayan bir fikir yoktu. Bu tasarımda ses bir
**sistem**: kalkan bir müzik aletidir, oyuncu blokladıkça farkında olmadan müzik çalar.

### 18.2 Kararlar (kullanıcı, deneme sayfasında dinleyerek — `build/ses_deneme/muzikal.html`)
- **Her blok bir nota çalar; notalar sıralı bir melodiyi izler** (16 notalık La minör ezgi, sonunda
  başa döner). "Yön = nota" ve "rastgele uyumlu" seçenekleri dinlendi, sıralı melodi seçildi.
- **Altta yumuşak, ritimsiz bir ses örtüsü (pad)** akorları taşır: La minör i–VI–III–VII
  (Am – F – C – G); akor **her yeni saldırıda** bir sonrakine geçer.
- **İki tını, Ayarlar'dan seçilir:** **Fiziksel** (çan / metal kalimba: uyumsuz kısmi tonlar + metal
  tıkı) ve **Neon** (iki hafif kaydırılmış testere + kare dalga, kapanan filtreyle parlak synth).
- **Deneme sayfasındaki sesler aynen kullanılır.** Diğer anlar aynı akordan türetilir: ayna açıldı
  (akorun hızlı yukarı arpeji), ayna kırıldı (akor aşağı kayarak dağılır + cam kırığı), hak
  kazanıldı (kök–beşli–oktav çınlaması), ölüm (bozuk akor + alçak gümbürtü + TV çizgisinin düşen
  vınlaması; pad 0,9 sn'de söner).

### 18.3 Hedefler, hedef olmayanlar, anti-hedefler
- Hedef: oyundaki ses, deneme sayfasında onaylanan sesle **kulakla ayırt edilemeyecek kadar aynı**.
- Hedef: blok sesi blok anında çalar (gecikme hissedilmez); Fırtına'nın hızlı serilerinde sesler
  birbirini kesmez, ses patlamaz.
- Hedef olmayan (şimdilik): oyunu müziğin temposuna bağlamak (oklar ritme göre gelmez); arka plan
  müzik parçası; ses tasarımcısı (ileride bu sistemin üstüne cila olabilir).
- Anti-hedef: uzun koşuda bıktıran ya da yoran ses; zayıf cihazda kare düşüren ses; ayarlar kapalıyken
  herhangi bir sesin çalması.

### 18.4 Değerlendirilen yaklaşımlar
1. **Oyunda gerçek zamanlı sentez** (`AudioStreamGenerator`): deneme sayfasıyla aynı mantık ama
   GDScript'te örnek örnek hesap zayıf cihazda kare düşürür, Android'de takılma riski yüksek. Elendi.
2. **Sesleri önceden çizmek (seçilen):** deneme sayfasındaki ses grafiği Python'a (numpy) birebir
   taşınır; her nota, her akorun pad döngüsü ve her an `.ogg` olarak bir kez üretilir, oyunda yalnızca
   çalınır. İşlemci yükü ~sıfır, ses her cihazda aynı. Bedeli: yeni bir nota/akor eklemek için
   üreticiyi yeniden çalıştırmak.
3. **Kütüphane sesleri (Kenney):** denendi, reddedildi.

### 18.5 Nasıl (uygulayıcının bilmesi gerekenler)
- **Üretici** `araclar/ses_uret.py` (numpy + scipy + soundfile): deneme sayfasının grafiği aynen —
  çan kısmi tonları `[oran, genlik, süre] = [1,1,1,6] [2,0,45,0,9] [2,76,0,3,0,6] [5,4,0,16,0,3]
  [8,93,0,08,0,15]`, metal tıkı (3,2 kHz bant geçiren gürültü, 30 ms), synth (±7 cent testere + kare,
  7000→700 Hz kapanan alçak geçiren filtre Q 6, 0,55 sn), yankı (2,6 sn sönen gürültü tepkisi, payı
  0,32; sabit tohumla üretilir ki her çalıştırma aynı sonucu versin), aynı düzey ve yankı payları.
  Çıktı (`sesler/fiziksel/`, `sesler/neon/`, Vorbis `.ogg`, 44,1 kHz mono):
  - `nota_<midi>.ogg` — melodideki 7 farklı nota (57, 59, 60, 62, 64, 67, 69), yankı kuyruğuyla.
  - `pad_<akor>.ogg` — her akor için kesintisiz döngü (yaklaşık 8 sn, uçları çapraz geçişli).
  - `<an>_<akor>.ogg` — `ayna_ac`, `ayna_kir`, `hak`, `olum`; her akor için ayrı.
- **Doğrulama sayfası:** üretici "Bir koşu" dizisini dosyalardan bir `.wav`'a da birleştirir;
  `muzikal.html`'e "canlı / dosyadan" karşılaştırması eklenir. Kullanıcı ikisini aynı duyana kadar
  oyuna geçilmez.
- **`Muzik`** (`scriptler/muzik.gd`, düğümsüz, test edilebilir): `MELODI`, `AKORLAR`, `blok_notasi()`
  (sıradaki nota, sonra ilerler, sonda başa döner), `akor_ilerlet()`, `akor` (o anki), `sifirla()`.
- **`Ses`** (autoload): `stil` (`"fiziksel"` / `"neon"`); `nota_cal(midi)`, `an_cal(ad)` (o anki
  akorla), pad için iki oynatıcıyla çapraz geçiş (`pad_akor(akor)`, `pad_sustur(sure)`). Notalar için
  oynatıcı havuzu 16'ya çıkar (yankı kuyrukları uzun); havuz dolarsa en eski kesilir. Ses düzeyi ve
  Açık/Kapalı ayarı pad dahil her şeye uygulanır.
- **Bağlantılar (`oyun.gd`):** blok ve karşı blok → melodi notası (ana oyun ve bölüm); yeni saldırı
  (`saldiri_basladi`) → akor ilerler, pad geçer; ayna açıldı / kırıldı / hak kazanıldı / ölüm → ilgili
  an. Yeni koşu ve yeni bölüm melodiyi ve akoru başa alır. Menüdeki demo sessizdir (bloklar nota
  çalmaz).
- **Ayarlar:** "Ok sesi (Rüzgar / Savurma)" satırı kaldırılır; eski rüzgar sesleri dönmez.
  (Burada eklenen "Ses stili" seçimi §33b'de kaldırıldı: ses dünyası seçili çekirdekten gelir.)

### 18.6 Benim kararlarım (kullanıcı düzeltebilir)
- Pad **menüde de** çalar (oyunun havası ilk ekranda başlar); duraklatmada sürer, ölümde söner,
  bitiş ekranında ve menüye dönünce yeniden başlar.
- Melodi her yeni koşuda baştan başlar.
- Ok doğuş sesi (fiyuv) şimdilik yok; melodiyle çakışmaması için. İstenirse sonra aynı paletten eklenir.

### 18.7 Sıra (her adım ayrı dinlenir / tablette denenir)
1. Üretici + doğrulama sayfası → kullanıcı "aynı" der.
2. Oyunda: blok melodisi, pad, dört an → tablette.
3. Kalan anlar aynı paletten (kademe geçişi, yeni rekor, bölüm tamamlandı, saldırı adı, 3-2-1, buton
   tıklaması, Ping-Pong duyurusu, Girdap, menüden oyuna geçiş): önce deneme sayfasında dinlenir,
   seçilenler oyuna girer.

### 18.8 Testler
`Muzik` (melodi sırası, başa dönüş, sıfırlama, akor ilerlemesi), `Ses` (dosya yolu, kapalıyken
çalmama, eksik dosyada sessizce geçme, havuz dolunca en eskiyi kesme), duman: blokta nota çalar,
yeni saldırıda akor ilerler, ölümde pad söner. Üreticinin çıktısı için: dosyalar var, uzunluklar ve tepe düzeyi
sınırlarda (patlama yok).

### 18.9 İlerleme
- [x] Tasarım (2026-12-07): deneme sayfası dinlendi, kullanıcı "böyle duyulacaksa harika" dedi.
- [x] **Adım 1 — Üretici** (2026-12-07): `araclar/ses_uret.py` deneme sayfasının grafiğini birebir
  çizer (WebAudio zarfları, bant sınırlı dalgalar, WebAudio biquad formülleri, ConvolverNode
  normalizasyonu); 54 `.ogg` (`sesler/fiziksel/`, `sesler/neon/`, 1,4 MB), `--denetle` geçti.
  Çevrimdışı karşılaştırmada canlı ile fark ort. 0,3 dB; kullanıcı canlı/dosyadan dinledi: "aynı".
  Ana kanal kazancı (0,8) dosyalara işlendi (ölüm sesi taşmasın). Kullanıcı ek isteği: **menüde
  pad daha kısık** çalsın.
- [x] **Adım 2 — Melodi/akor mantığı** (2026-12-07): `scriptler/muzik.gd` (`Muzik`: sıralı melodi,
  akor sırası Am–F–C–G, sıfırlama); `test_muzik.gd`.
- [x] **Adım 3 — Ses düğümü** (2026-12-07): `autoload/ses.gd` baştan yazıldı: 16 oynatıcılı nota
  havuzu, iki oynatıcıda çapraz geçen döngülü pad, `blok()`, `an_cal()`, `kosu_basladi()`,
  `saldiri_degisti()`, `pad_baslat/sustur`, `menu_modu` (menüde pad −8 dB), kapalı/düzey
  pad dahil. Master kanalında sıkıştırıcı (`default_bus_layout.tres`, eşik −16, oran 4). Ok sesi
  ayarı kaldırıldı. Oynatıcılar `_init`'te kurulur;
  mantık ağaç dışında da test edilebilir.
- [x] **Adım 4 — Oyuna bağlama** (2026-12-07): blok → melodi notası; blokla hak → `hak`; yeni saldırı
  kartı → akor ilerler (yalnızca oyunda); ayna aç/kır; ölüm → ölüm sesi + pad 0,9 sn'de söner;
  bölüm tamam → `hak` (bölüm sonu sesi ayrı adımda); oyun/bölüm başı → melodi ve akor baştan;
  menü ve bitiş ekranı → pad kısık, demo nota çalmaz. "Ses efektleri" etiketi "Ses" oldu. `duman_durum.gd`'ye 6 ses senaryosu.
  Testler: 197 test, iki duman testi geçti. Tablette dinlenmedi (bağlantı yok) — bekliyor.
- [x] **Girdap sesi** (2026-12-07, kullanıcı isteği): sarmal ok doğarken (uzakta yarım tur dönerken)
  o anki akorla `girdap_<akor>` çalar: dönerek yükselen rüzgâr + akor notalarıyla hafif kıvrım
  (0,9 sn, notaların ~4 dB altında). Yalnızca oyunda; menü demosu sessiz. Dinleme sayfası:
  `build/ses_deneme/girdap.html`.
- [x] **Arka tını ayarı ve menü notaları** (2026-12-07, kullanıcı isteği): Ayarlar'da **Arka tını:
  Açık / Kapalı** (`Kayit.arka_tini`; kapalıyken notalar ve anlar çalar, pad susar). Menü ve
  bitiş ekranındaki demoda kalbe gelen oklar (blok da vuruş da) melodinin notasını çalar; menüde
  notalar da pad gibi −8 dB kısık. (Önceki karar "demo sessiz" böylece değişti.)
- [x] **Adım 5 — Kalan anlar** (2026-12-07): aynı paletten, o anki akorla: saldırı adı kartı
  (`kart`: yeni akorun kökü kabarır + vuruş), hız kademesi (`kademe`: iki oktav koşu + hışırtı),
  yeni rekor (`rekor`: arpej + akor + parıltı, bitiş ekranı açılınca), 3-2-1 (`sayim` ×3 +
  `sayim_son`), Ping-Pong ışıkları (A `ping` tiz, B `pong` pes; `OkUretici.duyuru_yandi`).
  Akordan bağımsız (`Ses.TEKLER`): buton `tik`, `bolum_sonu` (Sol→La minör kadans), `gecis`
  (menüden oyuna 0,6 sn kabarma). Gürültülü seslerin tohumu dosya adından (yeni ses eklemek
  eskileri değiştirmez). Dinleme: `build/ses_deneme/anlar.html` (her an bağlamıyla).


## 19. Ekran düzeni — skor kutusu, hız oku, yetenekler, saldırı adı (tasarım, 2026-12-07)

### 19.1 Amaç ve neden
Kullanıcı: saldırılar ve bilgi yazıları daha güzel ve anlaşılır olmalı; "ben bile Kıskaç yazısını
görünce çift dokunmayı aklıma getiremiyorum". Bugün oyunda: skor sol üstte düz yazı, ortada ~1 sn
soluk büyük saldırı adı (kalkanın üstüne biniyor), "Daha hızlı!" / "Hız 2/4" düz bildirimleri, sağ
altta ayna butonu. Bu tasarım oyun ekranını baştan düzenler: bilgiler kendine has bir kutuda, hız
oyunun kendi diliyle (bir okla), kalkanın durumu dokunulmayan bir göstergede, saldırı adı kısa bir
hareketle. Taslaklar tarayıcıda görülerek kararlaştırıldı.

### 19.2 Kararlar (kullanıcı; taslaklar `build/ses_deneme/yerlesim2.html`, `saldiri_gorselleri.html`)
- **Saldırı görselleri oyun sırasında gösterilmez**, yalnızca **Bölümler ekranında** resim olarak.
  Görseller: oyunun parçalarıyla (kalp, 90°'lik kalkan yayı, beyaz oklar, sarı sıradaki ok) çizilmiş,
  **durağan** (hareketsiz) birer resim, `saldiri_gorselleri.html`'deki son hal: Kıskaç (kalkan + ayna,
  iki yandan kırılan oklar), Kuşatma (net kalkan + tur boyunca solan hayaletleri + hız çizgileri),
  Girdap (oyundaki sarmal yolla dönerek inen oklar), Ping-Pong (üst-alt ışıklar), Yağmur (tek taraftan
  açılı oklar; arka plan yağmuru yok), Aldatmaca (yavaş çift görüntülü sarı + onu sollayan beyazlar),
  Fırtına (farklı taraflardan ok kümeleri; şimşek yok).
- **Skor kutusu (sol üst):** yatay, kareye yaklaşmayan bir dikdörtgen, **üçe bölünmüş**: üst satırın
  solunda **skor (beyaz)**, sağında **rekor (mavi)** — üstlerinde "skor/rekor" yazısı yok; alt satırda
  **hız oku**.
- **Hız oku (4 kademe, sarı ok):** 1) yalnızca ok, sarı neon ışığı yavaşça yanıp söner; 2) arkasında
  neon kuyruk; 3) kuyruk biraz uzar, uçtan geriye 2-3 **rüzgâr çizgisi**; 4) ok iyice parlar, rüzgâr
  çizgileri çoğalır. Rüzgâr çizgileri **beyaz**. Hız artınca oyuncu bunu **sesle** de anlar.
- **Ayna butonu kalkar.** Ayna yalnızca çift dokunuşla (bilgisayarda Boşluk) açılır.
- **Yetenekler göstergesi (sol alt, dokunulmaz):** ayna "( • )" ve yedek can halkası (içinde kalp
  değil **yuvarlak**). Bir sonraki hakka ilerleme (dolum) çizgisi **yok**.
- **Telefonda** (uzun ekran) kutu biraz aşağıda, yetenekler biraz yukarıda.
- **Saldırı adı:** kutunun **altında** belirir — sağdan hızlıca gelir, orada durur, sonra sola gidip
  ekrandan çıkar. (Ses mi, yazı mı, animasyon mu henüz kesin değil; şimdilik bu.)
- Saldırı öğreticileri bu aşamada yok (§8'e not edildi). Bitiş ekranına görsel konmaz (§8).

### 19.3 Hedefler, hedef olmayanlar, anti-hedefler
- Hedef: bir bakışta skor, rekor ve hız; hızın arttığı hem görülür hem duyulur.
- Hedef: tablet ve telefon, yatay ve dikey — dört ekran şeklinde de aynı düzen, ölçüler kısa kenara
  göre.
- Hedef olmayan: sıradaki saldırıyı önceden gösteren alan (şimdilik yok); bir sonraki hakka ilerleme
  göstergesi; arka tınının hızla sertleşmesi (ayrı ses işi, §8).
- Anti-hedef: oyun alanının (doğma çemberinin) içine binen gösterge; oyunun ortasında dikkati dağıtan
  büyük görsel/yazı; her karede gereksiz yeniden çizimle kare düşürmek.

### 19.4 Değerlendirilen yaklaşımlar
1. **Kendini çizen ayrı parçalar (seçilen):** skor kutusu, hız oku ve yetenekler birer `Control`,
   `_draw()` ile çizilir; sayılar `Label` (bugünkü yazı tipi ve `ArayuzStil` aynen). Konumlar tek bir
   saf fonksiyondan (kısa kenar oranları). Duraklat/ayna butonları da bugün böyle çiziliyor; her parça
   ayrı test edilir ve ayrı adımda eklenir.
2. **Hazır arayüz kutuları** (`PanelContainer` + `StyleBoxFlat`): az çizim kodu ama kutunun oranını ve
   iç bölmelerini ekran şekline göre tutmak zor, hız oku yine ayrı çizilir. Elendi.
3. **Tüm göstergeyi tek `_draw()`:** tek dosyada her şey, test ve değişiklik zor. Elendi.

### 19.5 Nasıl (uygulayıcının bilmesi gerekenler)
Ölçüler kısa kenar `S` oranıdır (viewport birimi; `canvas_items` 720 tabanlı). Sayılar tek yerde
(parçaların kendi `const`'larında, konumlar `Yerlesim`'de).
- **Konumlar** — `Yerlesim.hud(ekran: Vector2) -> Dictionary` (saf, testli): `kenar = 0.045·S`;
  telefon = uzun/kısa kenar > **1.8**; telefonda kutu ve duraklat **+0.05·S** aşağı, yetenekler
  **0.06·S** yukarı. Döndürür: `kutu: Rect2` (sol üst, en **0.36·S**, boy en × **0.34**),
  `duraklat` (sağ üst, kutunun üst kenarıyla hizalı), `yetenek: Rect2` (sol alt, en **0.28·S**, boy en ×
  **26/60**), `ad_y` (saldırı adının satırı: kutunun altından **0.065·S**). Güvenli alan bugünkü gibi
  HUD'un kenar boşluklarıyla uygulanır (`guvenli_alan_uygula`); bu fonksiyon HUD'un iç alanına göre
  hesaplar. Değişmez: dört ekran şeklinde (16:10, 20:9 yatay/dikey) kutu ve yetenekler doğma
  çemberinin (merkez, `0.45·S`) dışında.
- **`SkorKutusu`** (`arayuz/skor_kutusu.gd`, `Control`): iç düzen 100×34 birimlik kutuya göre
  (`yerlesim2.html` ile aynı): çerçeve köşe 6, kenar rengi `kalkan` α 0,55, dolgu `kilavuz` α 0,35;
  yatay ayraç y=19 (x 8–92, α 0,3), dikey ayraç x=50 (y 4,5–15,5); skor ve rekor `Label`, ortaları
  x=25 / x=75, yazı boyu ≈ 11 birim; hız oku alt satırda x 22–78, y 20–33,5. Renkler: skor `yazi`
  (beyaz), rekor **yeni tema anahtarı `rekor`** (neon `#4DA3FF`). Gösterilen rekor = `max(skor,
  Kayit.rekor)`; skor rekoru ilk geçtiği an rekor yazısı bir kez parlar (~0,4 sn). `Kayit.rekor`
  bugünkü gibi yalnızca oyun sonunda yazılır. **Bölümde** üst satır tek parça: bölümün adı
  (`tr("SALDIRI_<AD>")`, büyük/küçük harf değiştirilmez — Türkçe İ/ı için), ok = kademe.
- **`HizOku`** (`arayuz/hiz_oku.gd`, `Control`; kutunun içinde): `kademe` 1–4. Çizim 60×24 birimlik
  kutuda: uç (52, 12), gövde 18, baş `u` 5, kalınlık 2,8, renk `siradaki_ok`; 2. kademede 4, 3–4'te 7
  parçalık solan kuyruk (parça 3,5); 3. kademede 3, 4.'de 6 beyaz (`ok`) rüzgâr çizgisi (değerler
  taslaktaki `hizOkuIc`); 4.'de güçlü ışıma + beyaz çekirdek; 1.'de ok α 0,45↔0,85 arası ~1,2 sn'de
  yanıp söner (yalnızca bu kademede her karede çizilir). Kademe atlayınca ok 0,25 sn'de 1,25× büyüyüp
  parlar ve yeni hale geçer; aynı anda `Ses.an_cal("kademe")`.
  **Kademe:** saf `HizOku.kademe_bul(t: float) -> int`: ana oyunda `BolumAkisi.KADEMELER`
  (0/60/120/180 sn) — `t ≥ 180` → 4, `≥ 120` → 3, `≥ 60` → 2, yoksa 1. Böylece ana oyunun okları ile
  bölüm kademeleri aynı hızı anlatır. Bölümde `bolum_kademe + 1`. "Daha hızlı!" (`DAHA_HIZLI`) ve
  "Hız x/4" bildirimleri ile `Zorluk.BILDIRIM_ESIKLERI` kalkar; `HIZ` çevirisi başka yerde
  kullanılmıyorsa silinir (`ULASILAN_HIZ` kalır).
- **`YetenekGostergesi`** (`arayuz/yetenek_gostergesi.gd`, `Control`, `MOUSE_FILTER_IGNORE`): 60×26
  birimlik kutu. Ayna (merkez 14, 13): iki karşılıklı yay r 9, 90°, kalınlık 2,6, `kalkan` + ortada
  `kalp` renginde yuvarlak r 2,6. Hazır: parlak; açık: yaylar `90° × kalan_oran` (kalan_oran =
  `cifte.kalan_sure / CifteKalkan.SURE`) + arkada tam yay α 0,18; yok: yaylar α 0,22, yuvarlak α 0,3.
  Halka (merkez 40, 13): çember r 6,5 kalınlık 1,8 `kalkan` + pembe yuvarlak r 2,6; yoksa kesik çizgili
  çember α 0,3, yuvarlak α 0,3. Yalnızca durum değişince yeniden çizilir (ayna açıkken her karede).
- **Ayna butonu kaldırılır:** `CifteKalkanButonu` düğümü ve `cifte_kalkan_butonu.gd`, `Hud`'daki
  `cifte_kalkan_istendi` ve `cifte_kalkan_hazir()`; yerine `hud.yetenekleri_goster(ayna: String,
  kalan_oran: float, halka: bool)` (`ayna` = "hazir" / "acik" / "yok"). `oyun.gd` bugün butonu
  güncellediği her yerde bunu çağırır.
- **Saldırı adı:** `Hud`'da kutunun altında bir `Label` (yazı `yazi` renginde, ≈ 0,046·S, harf aralığı
  geniş). `hud.saldiri_adi_goster(metin)`: ekranın sağ kenarının dışından 0,28 sn'de (yavaşlayarak)
  kutunun sol hizasına gelir, 1,4 sn durur, 0,35 sn'de (hızlanarak) sola ekrandan çıkar; yeni ad
  gelirse eskisi kesilir; `temizle()` gizler. Eski `SaldiriKarti` ve `Bildirim` etiketleri ve
  `saldiri_karti_goster` / `bildirim_goster` kalkar. `kart` sesi bugünkü gibi bu anda çalar.
- **Bağlantılar ve küçük kurallar:** `hud.skor_goster(skor)` ve `hud.bolum_goster(ad)` kutuyu
  günceller (bölüm yazısındaki "· Hız x/4" kalkar). Ana oyunda kademe her karede `gecen_sure`'den
  bulunur, yalnızca yükselince parlama + ses; yeni koşu/bölüm başında ok sessizce o kademeye döner.
  Bölümde `kademe` sesi bugünkü gibi `_kademe_basladi`'da çalar (iki kez çalmasın). Duraklat butonu
  bugünkü boyunda (≈ 0,12·S dokunma alanı) ve çiziminde kalır, yalnızca konumu `Yerlesim.hud`'dan.
  Tüm parçalar `Tema.degisti`'nde yeniden çizilir. FPS göstergesi alt ortada kalır (çakışma yok).
- **Bölümler ekranı:** `SaldiriGorseli` (`arayuz/saldiri_gorseli.gd`, `Control`, `ad`): yedi görsel,
  `saldiri_gorselleri.html`'deki çizimlerin GDScript'e taşınmışı (200 birimlik kutu, tema renkleri,
  `Isima` ile ışıma; HTML'deki bulanık hayaletler düşük alfalı kalın yaylarla). Her satırın başında,
  satır yüksekliğinde kare (bugünkü ekranda kilitli satır yok).

### 19.6 Benim kararlarım (kullanıcı düzeltebilir)
- Ana oyunda hız oku kademeleri bölümle aynı sınırlar: 60 / 120 / 180. sn (eski 30/75/120/180
  bildirimleri yerine).
- Rekor geçilince rekor skorla birlikte artar ve bir kez parlar; bölümde kutunun üst satırında bölüm adı.
- Saldırı adı büyük harfe çevrilmez (çevirideki gibi yazılır).

### 19.7 Sıra (her adım tablette denenir)
1. `Yerlesim.hud` + `SkorKutusu` (skor | rekor, bölümde bölüm adı); eski skor etiketi kalkar; duraklat
   yeni konuma.
2. `HizOku` + kademe mantığı + `kademe` sesi ana oyunda; eski hız bildirimleri kalkar.
3. `YetenekGostergesi`; ayna butonu kalkar.
4. Saldırı adının kayması; eski kart ve bildirim etiketleri kalkar.
5. Bölümler ekranında `SaldiriGorseli`.

### 19.8 Testler
`Yerlesim.hud` (dört ekran şeklinde kutu sol üstte, yetenekler sol altta, telefonda paylar, doğma
çemberiyle çakışma yok); `HizOku.kademe_bul` (0 → 1, 59,9 → 1, 60 → 2, 120 → 3, 180 → 4, 500 → 4);
`SkorKutusu` gösterilen rekor ve "rekor geçildi" anı (bir kez); `YetenekGostergesi` durumları;
`Kayit`/`Tema` `rekor` anahtarı her temada. Duman: buton yok, çift dokunuşla ayna açılınca gösterge
"açık"; saldırı kartında ad etiketi görünür ve ~2 sn sonra gizli; ana oyunda 60. sn'de ok 2. kademe +
`kademe` sesi; bölümde kutu bölüm adını gösterir; Bölümler ekranında her satırda görsel. Eski testlerdeki
`cifte_kalkan_butonu`, `bildirim`, `saldiri_karti`, `skor_etiketi` kullanımları yeni parçalara taşınır.

### 19.9 İlerleme
- [x] Tasarım (2026-12-07): taslaklar tarayıcıda görüldü; kullanıcı belgeyi onayladı ("başla").
- [x] Yerleşim + skor kutusu (2026-12-07): `Yerlesim.hud`, `SkorKutusu` (skor | mavi rekor), tema `rekor`;
  duraklat kutuyla hizalı; telefonda kutu aşağı, yetenekler yukarı.
- [x] Hız oku + kademe sesi (2026-12-07): `HizOku` 4 kademe (60/120/180 sn); yükselişte `kademe` sesi ve
  atlama; "Daha hızlı!" / "Hız x/4" bildirimleri kalktı.
- [x] Yetenekler (2026-12-07): sol altta `YetenekGostergesi` (ayna "( • )", halka); ayna butonu kalktı,
  çift dokunuş ve Boşluk aynen.
- [x] Saldırı adı (2026-12-07): kutunun altında sağdan kayıp gelir, 1,4 sn durur, sola çıkar; eski kart ve
  bildirim etiketleri kalktı.
- [x] Bölümler görselleri (2026-12-07): `SaldiriGorseli` 7 saldırının durağan resmi, satır başında.
- [x] Tablette deneme (kullanıcı).
- [x] Düzeltmeler (kullanıcı, 2026-12-07; ayrıntı §19.10).

### 19.10 Düzeltmeler (kullanıcı, 2026-12-07)
- Kutuda **rekor solda** (mavi), **skor sağda** (beyaz).
- Hız oku hep canlı: ok ve tam boy kuyruğu çerçevede **ortalanır** (1. kademede artık sağda kalmıyor;
  kademe değişince yumuşakça kayar). 2. kademeden itibaren **kuyruk uzayıp kısalır** (boyun %50–100'ü;
  bir nabız 0,9 / 0,7 / 0,55 sn). 3–4. kademede **rüzgâr çizgileri sola akar** (14 birim akıp başa
  sarar, 26 / 40 birim/sn), akışın başında belirip sonunda söner.
- Saldırı adı **eğik** yazılır (`AD_EGIM` 0,22) ve **soldan gelip yine sola çıkar**.
- Olmayan yetenek: renksiz, ince gri taslak (`yazi` rengi α 0,4): ayna yayları ince çizgi, nokta içi
  boş; halka ince düz çember (kesik çizgi kalktı). Claude'un kararı.
- Bölümler ekranı ileride baştan düzenlenecek; şimdilik olduğu gibi.

## 20. Bölümler ekranı — saldırı dizisi ve saldırı sayfası (tasarım, 2026-12-07)

### 20.1 Kullanıcının kararları
- Bölümler iki menüdür. **Birinci menü (saldırı dizisi):** yatay, zorluk sırasına göre; ortada
  saldırının büyük, çerçeveli resmi, altında adı; yanlarda komşuların küçük, yarı saydam resimleri.
  Her kaydırma bir saldırı ilerletir. Sıra: **Yağmur → Fırtına → Ping-Pong → Girdap → Aldatmaca →
  Kıskaç → Kuşatma**, sonunda birkaç **"Pek yakında"** önizlemesi. İlk açılışta odak Yağmur'da.
- **İkinci menü (saldırı sayfası):** seçilen saldırıya basınca açılır; 4 hız kademesinden biri
  seçilir, oyun o kademeden 4'e kadar sürer (bugünkü bölüm akışı).
- **Kilitler oyunda görüldükçe açılır:** saldırı ana oyunda karşılaşılınca açılır; kademeleri de o
  hızda görüldükçe açılır.
- Her menüde **Ana menü** tuşu.
- Bölüm oynarken kutuda bölüm adı yazmaz: rekor ve skor yerinde **"–"**; saldırının adı normal oyundaki
  gibi kayarak gelip gider.
- Fırtına ana oyunda daha erken gelebilir.

### 20.2 Yaklaşımlar
1. **İki görünüm + oyunun kendi kaydırma algılayıcısı (seçilen, Claude'un önerisi).** Dizi açıkken
   oyunun sola/sağa kaydırma girdisi sonraki/önceki saldırı olur; kartlar kısa bir kaymayla yer
   değiştirir; yandaki karta dokunmak da onu ortaya getirir. "Bir kaydırma = bir saldırı" tarifine
   birebir uyar; ok tuşlarıyla da çalışır, testi kolay.
2. Parmağı takip eden dizi: daha "telefon gibi", ama kendi sürükleme/oturma mantığı ve testi ister.
   §8'e park edildi.
3. Hazır `ScrollContainer` + oturma: ortadaki kartın büyümesi ve "bir kaydırma = bir kart" zor tutar.

### 20.3 Nasıl (S = kısa kenar)
- **Kayıt (`Kayit`):** `gorulen: Dictionary` — saldırı adı → görülen en yüksek kademe (1–4).
  `saldiri_gordu(ad: String, kademe: int) -> bool`: daha yüksekse günceller, kaydeder, yeni bir şey
  açıldıysa true. `kademe_acik(ad, kademe) -> bool` (kademe ≤ görülen), `saldiri_acik(ad) -> bool`.
  ConfigFile'da `[bolumler] gorulen`. Eski kayıtlarda alan yoksa hiçbir şey açık değildir.
- **Ne zaman görülmüş sayılır:** ana oyunda bir saldırı başlayınca (`saldiri_basladi`, durum OYUN,
  demo değil) `saldiri_gordu(ad, HizOku.kademe_bul(gecen_sure))`; bölümde bir kademe başlayınca
  `saldiri_gordu(bolum_adi, kademe + 1)`. Bir hızda görmek altındaki kademeleri de açar.
- **Sıra:** `Saldirilar.SIRA := ["YAGMUR", "FIRTINA", "PINGPONG", "GIRDAP", "ALDATMACA", "KISKAC",
  "KUSATMA"]`. Fırtına'nın ana oyuna giriş saniyesi **90 → 30**.
- **`BolumlerEkrani` yeniden yazılır**, iki görünümü taşır (durum `BOLUMLER` aynı kalır):
  - **Dizi:** kartlar = `SIRA` + 3 "Pek yakında". Odaktaki kart ortada: kare çerçeve **0,44·S**
    (`kilavuz` dolgu α 0,35, `kalkan` çerçeve α 0,55, köşe 0,04·S — skor kutusuyla aynı dil), içinde
    `SaldiriGorseli`; altında ad (**0,055·S**, kalın). Komşular merkezden **±0,46·S**'de, kare **0,2·S**,
    α **0,35**, adsız. Kaydırınca 0,22 sn'de kayarak yer değiştirir. İlk kartta sola, son kartta sağa
    gitmez. Dikey ekranda komşular kısmen ekran dışında kalabilir.
  - **Kilitli saldırı:** resim gri ve soluk (α 0,25), ortasında kodla çizilmiş kilit; ad yazar, altında
    küçük "Oyunda karşılaşınca açılır". Basınca bir şey olmaz.
  - **Pek yakında:** soluk çerçeve içinde büyük "?" ve "Pek yakında"; basılmaz.
  - **Sayfa:** üstte saldırının resmi (çerçeveli, **0,34·S**) ve adı; altında 4 kademe butonu (bugünkü
    stil). Görülmemiş kademe soluk ve basılmaz, üzerinde küçük kilit; en az biri kilitliyse altta
    "Kilitli hızlar oyunda o hızda karşılaşınca açılır". Butona basınca `bolum_secildi(ad, kademe)`.
  - **Tuşlar:** dizide sol üstte **Ana menü**; sayfada sol üstte **Ana menü**, yanında **Geri** (diziye,
    aynı saldırıda). Telefon geri tuşu: sayfa → dizi → ana menü.
- **Oyun bağlantıları:** `_yon_girdisi` durum `BOLUMLER`'de SOL → sonraki, SAĞ → önceki (sayfa
  açıkken yok sayılır). Bitiş/pause ekranındaki "Bölümler" o saldırının sayfasını açar.
- **Bölümde kutu:** `SkorKutusu.bolum_goster(ad)` yerine `bolumde_goster()`: iki satır da "–", ayraç
  durur. Kayan ad bölümde de çalışır (zaten çalışıyor).
- **Yeni metinler:** `YAKINDA` (Pek yakında / Coming soon), `KILITLI_IPUCU` (Oyunda karşılaşınca açılır /
  Unlocks when you meet it in the game), `KADEME_IPUCU` (Kilitli hızlar oyunda o hızda karşılaşınca
  açılır / Locked speeds unlock when you meet them at that speed). Ana menü tuşu mevcut `ANA_MENU`.
- Bugünkü satır listesi ve `GORSEL_KAT` kalkar; `SaldiriGorseli` aynen kullanılır (kilitli çizim için
  `kilitli: bool` eklenir).

### 20.4 Claude'un kararları
- Fırtına 30. saniyede girer.
- Bir hızda görmek alt kademeleri de açar; bölümde ulaşılan kademe de "görülmüş" sayılır.
  **Düzeltme (kullanıcı, 2026-12-07):** bölüm açık olan son kademede biter (kilitli kademeye bölümde
  geçilmez); bitiş ekranında "Sonraki hız, ana oyunda o hızla karşılaşınca açılır" notu çıkar.
- Kilitli saldırının adı görünür (oyuncu neyin geleceğini bilsin); "Pek yakında" 3 kart.
- Eski kayıtlar sıfırdan başlar; Yağmur ve Kıskaç ilk saniyelerde geldiği için ilk oyunda açılır.
  Test sürümündeki "Test: 130 sn" kısayolu aynı kuralla 3. kademeye kadar açar (ayrı hile yok).
- Bitiş/pause'dan "Bölümler" o saldırının sayfasına döner (yeniden denemek kolay olsun).

### 20.5 Testler
- Birim: `Kayit.saldiri_gordu` (yükseltir, düşürmez, yeni açılışta true, kaydet/yükle); `kademe_acik`;
  `Saldirilar.SIRA` LISTE'deki her adı bir kez içerir; dizinin odak sınırları; kilitli ve "Pek yakında"
  kartı sayfa açmaz.
- Duman: Bölümler → odak Yağmur → kaydır → Fırtına → sayfa → açık kademe → bölüm başlar; kilitli
  kademe basılmaz; geri tuşu sayfa → dizi → ana menü; ana oyunda saldırı başlayınca kayıt; bölümde
  kutu "–"; bitişte "Bölümler" o saldırının sayfasını açar.

### 20.6 İlerleme
- [x] Tasarım onayı (2026-12-07, "Onaylıyorum, başla")
- [x] Kayıt ve sıra (2026-12-07): `Kayit.gorulen`, `saldiri_gordu`; `Saldirilar.SIRA`; Fırtına 30 sn.
- [x] Bölümde kutuda "–" (2026-12-07).
- [x] Saldırı dizisi ve sayfası (2026-12-07): kaydırma/dokunma ekranın kendi `_input`'unda (butonlar
  dokunuşu yutmasın, oyunun algılayıcısıyla çift sayılmasın); ok tuşları `_yon_girdisi`'nden (sağ ok
  = sonraki). Bitiş/pause'dan "Bölümler" o saldırının sayfasını açar; aynı oturumda dizi son odakta açılır.
- [x] Tablette deneme (kullanıcı).

## 21. Hıza göre sertleşen arka tını (tasarım, 2026-12-07)

### 21.1 Amaç ve kararlar (kullanıcı, `build/ses_deneme/hiz_tinisi.html` sayfasında dinleyerek)
Hız kademesi arttıkça arkadaki pad de sertleşsin; oyuncu hızlandığını kulağıyla da duysun.
- **Neon → Karışım:** örtü vuruşla atar (2: dörtlük, 3–4: sekizlik, 4'te vuruş başı vurgulu) ve
  kademe arttıkça açılır (alçak geçiren kesimi 1100 → 1900 → 3200 → 5500 Hz, Q 1 → 2,5 → 4,5 → 7,
  sapma 9 → 11 → 14 → 18 sent, düzey 1 → 1,1 → 1,2 → 1,3). 4. kademede ayrıca on altılık metal tıkırtı.
- **Fiziksel → Kalabalık:** örtü aynı kalır, katman eklenir. 2: alçak bas (kök − 24, 220 Hz alçak
  geçiren); 3: sekizlik arpej, **bir oktav aşağıda ve kısık** (blok notalarıyla karışmasın); 4: arpej
  her iki ölçüde bir oktav sıçrar + on altılık metal tıkırtı.
- 1. kademe bugünkü pad'in aynısı. Tempo 120 (pad döngüsü 8 sn = 16 vuruş).

### 21.2 Nasıl (Claude'un kararı)
- **Önceden üretilmiş döngüler:** `araclar/ses_uret.py` her stil ve akor için kademe 2–4'ü ayrı döngü
  üretir: `pad_<akor>_<kademe>.ogg` (24 yeni dosya; 1. kademe `pad_<akor>`). Atış, arpej ve tıkırtı
  dosyanın içinde; döngü vuruşa hizalı olduğu için dikiş ritmi bozmaz. Çalışma anında filtre/zamanlama
  yok (Android'de kare atlamasında ritim kaymaz). Neden çalışma anı değil: sapma ve arpej oyunda
  üretilemez, ritim `_process` ile oynar.
- `Ses.kademe`: `kosu_basladi(kademe := 1)` koşuyu o kademede başlatır; `hiz_kademesi(k)` değişince
  çalan pad aynı akorun yeni kademesine çapraz geçer; yeni dosya eskisinin **çalma konumundan**
  başlar (atışlar kaymaz). Menü/bitiş (`menu_modu(true)`) kademe 1'e döner. Pad kapalıyken kademe
  yalnızca hatırlanır.
- Oyun: ana oyunda her karede `Ses.hiz_kademesi(HizOku.kademe_bul(gecen_sure))` (aynı değerde iş
  yapmaz); bölümde `_kademe_basladi`'da `kademe + 1`.

### 21.3 İlerleme
- [x] Tasarım: deneme sayfası dinlendi; kullanıcı neon'da Karışım'ı, fizikselde Kalabalık'ı ve iki
  ayarı (fizikselde arpej oktav aşağı/kısık, neon 4'te tıkırtı) seçti.
- [x] Üretici (2026-12-07): `pad_kademeli()` — neon atış zarfı + filtre/sapma/düzey, fiziksel bas +
  arpej (oktav aşağı, güç 0,2) + tıkırtı (2 ms yumuşak girişli: dikişte çıt yok); 24 yeni döngü,
  `--denetle` geçti (148 dosya). Eski dosyaların sesi bit bit aynı (ogg baytları farklı çıktığı için
  git'teki hâlleri korundu).
- [x] `Ses` kademe bağlantısı (2026-12-07): `kademe`, `hiz_kademesi()`, `pad_adi()`,
  `kosu_basladi(kademe)`, menüde kademe 1; yeni döngü eskisinin çalma konumundan başlar. `oyun.gd`
  ana oyunda her karede, bölümde kademe başında bildirir. Testler: `test_ses` (+4), duman_durum
  (60. sn'de pad_x_2, 130. sn'den başlayınca _3, Tekrar'da sakin pad, bölüm kademesi).
- [x] Tablette deneme (kullanıcı).

## 22. Bitiş ekranı — kırık kalp ve Ant melodisi (tasarım, 2026-12-07)

### 22.1 Amaç ve kararlar (kullanıcı)
Ölüm, savaşmış bir canın kaybı gibi hissettirsin ve "kalk, bir daha dene" desin.
- Kalp ortadan **ikiye çatlar** ve ekranda kalır; **tüplü TV kapanması kalkar**. Arkadaki demo kalkar.
- **Yan sütun/pencere yok:** başlık, skor, rekor ve butonlar oyun alanının üstünde, kırık kalbin
  çevresinde durur (yatay ve dikey taslak aşağıda).
- Döngüde çalan **gururlu ve hüzünlü melodi: "Ant"** (`build/ses_deneme/bitis_melodisi.html`, aday 3):
  84 vuruş/dk, 8 ölçü, La–Sol–Fa–Mi inişi, her vuruşta atan bas. Ezgi bizim; hissi örnekten alındı.
- Butonlar şimdilik **Tekrar dene** ve **Menü**; ileride "Devam et" / "Kalkan ile devam et" gelecek
  (yer bırakılır, şimdi yapılmaz).

```
 yatay:   Oyun Bitti                 dikey:   Oyun Bitti
          128     Rekor 240                      128
              💔                              Rekor 240
   [Tekrar dene]   [Menü]                         💔
                                             [Tekrar dene]
                                                [Menü]
```

### 22.2 Claude'un kararları (kullanıcı düzeltebilir)
- **Kırık kalp** melodinin vuruşuyla hafifçe atar (her vuruşta %8 büyüyüp söner); tempo tek yerde:
  `Muzik.KAYBETME_TEMPO` (= üreticideki `ANT_TEMPO`, 84).
- **Ses akışı:** ölüm sesi + pad söner (bugünkü gibi) → canlandırma biter, bitiş yazıları ve butonlar
  belirir, **aynı anda** Ant döngüsü 1 sn'de açılır ve kalp atmaya başlar. Tekrar/Menü/Bölümler'e
  geçişte Ant 0,6 sn'de söner; menüde pad bugünkü gibi kısık başlar. Pad, Ant çalarken susar.
  Ant, ses kapalıysa çalmaz; "arka tını" ayarından etkilenmez (o yalnızca pad).
- **Bölüm "Tamamlandı" ile bittiyse** kalp kırılmaz: kalp sağlam ortada durur, Ant çalmaz;
  `bolum_sonu` sesi, ardından pad menü düzeyinde (bugünkü gibi). Bölümde ölünce ana oyunla aynı.
- Bitişte kalkan ve oklar görünmez; skor kutusu ve duraklat butonu zaten gizli (HUD BITTI'de kapalı).
- Arka plan karartılmaz (oklar temizlendiği için alan zaten boş).
- Ekran dönerse kırık kalp ve yazılar yeni yerleşime geçer.

### 22.3 İlerleme
- [x] Ant döngüsü (üretici) ve `Ses` (2026-12-07): `ant_dongusu()` (84 BPM, 32 vuruş, 22,86 sn dikişsiz
  döngü, iki stil, `--denetle` 150 dosya geçti, önizleme WAV'ları kullanıcı onayladı); `Muzik.KAYBETME_TEMPO`,
  `Ses.kaybetme_baslat()` / `kaybetme_sustur()` / `kaybetme_caliyor()` (1 sn giriş, 0,6 sn sönme,
  stil değişiminde konum korunur, `arka_tini`'den bağımsız).
- [x] Kırık kalp canlandırması (2026-12-07): TV kapanması kalktı; `Kaybetme.kalbi_yar()` (sivri alt uçta
  kenarı kesmemesi için yarı genişlik sınırı + merkez girişi), `atmaya_basla()`, `atis_olcegi()`,
  `yerlesim_guncelle()`, `gorunur()`.
- [x] Yeni bitiş yerleşimi ve oyun akışı (2026-12-07): `Yerlesim.bitis()`, panelsiz `BitisEkrani`
  (0,35 sn belirme), `oyun.gd`'de demo kalktı, ölümde kırık kalp + Ant, bölüm tamamlanınca sağlam
  kalp + kısık pad. Tüm testler (232) ve iki duman testi geçti; yatay/dikey ekran görüntüleri doğrulandı.
- [x] Tablette deneme (kullanıcı).

## 23. Saldırı öğreticileri (tasarım, 2026-12-07)

> İlk tasarım (yavaş çekim + cümle + ipucu çizimi) tablette işe yaramadı ve kaldırıldı; yerine §25
> hayalet gösterim, §26 tanıtım kartı ve §36 öğretici yenilemesi geldi. Bu bölümden geçerli kalanlar:

- Ana oyunda her saldırının öğreticisi **bir kez** oynar; Bölümler'de öğretici yoktur.
- Görülenler `Kayit.ogretilen`'de (`[ogretici] gorulen`) tutulur; Bölümler kilitlerini tutan
  `gorulen`den ayrıdır (sıfırlama kilitleri kapatmaz).
- Ayarlar → **Öğreticiler → Sıfırla** hepsini geri getirir.
- Öğretici yarıda kalırsa (ölüm, menüye dönüş) görülmemiş sayılır.
- Yavaşlatma `Engine.time_scale` ile değil, `oyun._process`'teki yerel oyun deltasıyla (`od`) yapılır.

## 24. Bölümler dizisinde sürükleme (tasarım, 2026-12-07)

### 24.1 Kararlar
- Kartlar parmağı birebir takip eder; bırakınca en yakın karta oturur (0,22 sn).
- **Fiske (kullanıcı: yol B):** hızlı fiske hıza göre 1–4 kart atlatır; yavaş bırakış en yakın karta.
- (Claude'un kararı) Uçlarda lastik direnci (taşan kısım × 0,35), bırakınca geri gelir. Dokunuş eşiği
  bugünkü gibi (`KAYDIRMA_ESIGI` 0,06 S); eşiği geçmeyen dokunuş kartı açar. Sayfa açıkken sürükleme
  yok; ok tuşları bugünkü gibi birer kart.
- (Claude'un kararı) Sayılar: fiske eşiği 1,2 S/sn; her 1,2 S/sn bir kart (en çok 4); çok kartlık
  oturma süresi 0,22 + 0,07 × (kart − 1) sn.

### 24.2 İlerleme
- [x] Sürükleme + fiske (2026-12-07): `lastikli_kayma`, `birakma_hedefi`, parmağı birebir takip
  eden `_input`, hızla 1–4 kart fiske, uçlarda lastik direnci ve geri oturma, çoklu dokunuş / ekran
  dönüşü / geri tuşu koruması. Testler (230) + iki duman testi geçti. İnceleme düzeltmesi (Claude):
  kayan diziye dokunup sayfa açılınca dönüşte dizi yarıda kalmıyor (`_bolumler_kayarken_sayfa`); iptal
  yalnızca parmak dizideyken oturtur. · [ ] Tablette deneme (kullanıcı).

## 25. Hayalet öğretici, Kıskaç uyarısı, Kuşatma ve ölüm müziği (tasarım, 2026-12-07)

### 25.1 Kararlar (kullanıcı)
- **Hayalet gösterim:** ana oyunda bir saldırı ilk kez gelince yarı saydam oklar gelir, yarı saydam
  bir kalkan onları kendisi tutar, sonra ekranda **"Sıra sende!"** yazar ve gerçek saldırı başlar.
  **Kıskaç'ta** önce kalbin üstünde yarı saydam **iki dokunuş** görünür, yarı saydam **ayna kalkanı**
  açılır, okları yakalar, sonra "Sıra sende!".
- **Kıskaç uyarısı:** Kıskaç her geldiğinde kalbin üstünde bir **ünlem tam 2 kez yanıp söner**, kalp
  de onunla **eşzamanlı parlayıp söner** (4. kademede aynayı kullanman gerektiğini anlamak zordu).
- **Kuşatma:** başta olay anlaşılmıyor; ilk seviyelere **2'şer ok** eklenir.
- **Ölüm müziği (Ant):** **1,5 kat hızlı**; arka katmanı biraz değişir.
- **Arka tını (pad):** ana menüde ve bitiş ekranında **çok kısık**.

### 25.2 Claude'un kararları (kullanıcı düzeltebilir)
- **Gösterim sırasında gerçek oyun durur** (hız çarpanı 0): gerçek oklar ve uyarı ışıkları soluk (alfa
  0,2), gerçek kalkan gizli, girdi kapalı. Hayalet, saldırının **gerçek tanımıyla kendi
  `SaldiriAkisi`'nda** ve o anki zorluk saniyesiyle oynar; gösterilen desen gerçeğin aynısıdır. Hayalet
  katmanı (oklar, uyarılar, kalkan) alfa 0,5. Kıskaç dışında isim kartı beklemesi hayalette atlanır
  (ilk uyarı 0,3 sn'de), boş ekran "takıldı" gibi görünmesin. Hayalet kalkan menü demosu gibi kalbe en önce varacak
  oka döner (`Demo.kalkan_yonu`).
- **Ses:** hayalette blok sesi yok (blok melodisi ilerlemesin). Ping-Pong'un duyuru ping/pong sesleri
  çalar (sıra sesle de öğrenilir).
- **Bitiş:** saldırının kendi okları (serbest oklar değil) varıp hayalet oklar bitince → "Sıra sende!"
  0,9 sn (oyun hâlâ durur ama **girdi açık**, gerçek oklar belirir, gerçek kalkan görünür) → oyun
  sürer. Güvenlik: gösterim en çok 14 sn.
- **Kıskaç hayaleti:** isim kartı süresinde iki hayalet dokunuş (genişleyen halka + parmak ucu,
  0,35 ve 0,6 sn), 0,75 sn'de hayalet ayna açılır; ısırıkların biri kalkana, eşi aynaya çarpar.
- Gösterim yarıda menüye dönülürse görülmemiş sayılır.
- **Kıskaç uyarısı ayrıntısı:** ünlem Tema "vurgu" renginde, kalkan çeperinin hemen üstünde. Her
  yanma 0,3 sn (yumuşak açılıp kapanır), arada 0,15 sn → toplam 0,75 sn; isim kartı süresine (1,5
  sn) sığar. Sol alttaki ayna simgesi de aynı anda parlar. Ana oyunda ve bölümde **her** Kıskaç'ta.
  O Kıskaç'ın hayalet gösterimi varsa uyarı "Sıra sende!" ile birlikte başlar.
- 4. kademede ilk ısırığı yavaşlatma fikri şimdilik **yok**: uyarı kart süresine sığıyor. Tablette hâlâ
  zorsa Kıskaç'ın `kart_sonrasi` süresi artırılır.
- **Kuşatma:** 60. sn hali 5 → 7 ok, 120. sn hali 8 → 10 ok; 180. sn hali (12 ok) aynı. Bölümde 1. ve 2.
  kademe temel hali (7), 3. kademe 10, 4. kademe 12 ok oynar.
- **Ant:** 84 → 126 BPM; döngü 32 vuruş = 15,238 sn (672.000 örnek). Arka katman (akorlar) için üç aday
  üretilir, kullanıcı dinleyip seçer: **aynı** (yalnızca hız), **yumuşak** (daha kısık, daha koyu,
  sapmasız), **nabız** (sürekli akor yerine her vuruşta kısa akor vuruşu). Melodi ve bas aynı.
- **Menü pad'i:** `MENU_PAD_DB` −8 → −22 dB (menü ve "Tamamlandı" bitişi). Menü demosunun notaları
  ayrı sabitle −8 dB'de kalır.
- Saldırıların "daha havalı girişi" bu işe dahil değil; ayrıca konuşulacak (§8).
- **(uygulayıcı)** `araclar/ses_uret.py`: seçilen `"yumusak"` arka katmanı `ANT_ARKA` sabiti yapıldı; 6
  aday önizleme `.wav` üretimi normal çalıştırmayı yavaşlatmaması için `--adaylar` bayrağına alındı.
- **(uygulayıcı)** `testler/test_bolum_akisi.gd`: Kuşatma'nın yeni 7/10/12 ok sayılarına göre
  `test_kusatma_kademeye_gore_hal` beklenen değerleri `[14, 14, 20, 24]` olarak güncellendi.
- **(uygulayıcı)** `scriptler/arena_cizim.gd`: Kıskaç ünleminin gövdesi saydamlıkta uç daireleri üst
  üste binip parlak nokta yapmasın diye tek parça yuvarlak uçlu kapsül çokgeni olarak çizildi.
- **(uygulayıcı)** `scriptler/hayalet_gosterim.gd`: hayalet ok/kalkan/üretici `0,5` alfalık `_katman`
  çocuk düğümüne, parmak dokunuşları ise tam parlaklıkta ayrı `_dokunus` düğümüne ayrıldı; parmak ucu
  dolgusu α 0,35 + tam parlak dış çizgi ve kalkan renginde `Isima` parıltısıyla kalbi örtmeden çizilir
  (kullanıcı onayıyla). Ayna öğreticisi (`cift_dokunus_goster`) aktif saldırı gösterimiyle çakışmaz ve
  duman testi için `dokunus_aktif()` eklendi.

### 25.3 İlerleme
- [x] **Ant 126 BPM ve arka katman** (2026-12-07): 126 BPM (32 vuruş = 15,238 sn), kullanıcı `"yumusak"`
  arka katmanını seçti; yalnızca iki `kaybetme_dongusu.ogg` yenilendi (`--denetle` geçti).
- [x] **Menüde pad çok kısık** (2026-12-07): `MENU_PAD_DB = -22 dB`, menü notaları ayrı `MENU_NOTA_DB = -8 dB`.
- [x] **Kuşatma +2 ok** (2026-12-07): 60. sn hali 5 → 7, 120. sn hali 8 → 10, 180. sn hali 12 ok.
- [x] **Kıskaç uyarısı** (2026-12-07): `YanipSonme` (2× 0,3 sn + 0,15 sn ara = 0,75 sn), kalkan üstü
  ünlem + kalp parlaması + sol alt ayna simgesi vurgusu eşzamanlı; hem ana oyunda hem bölümde.
- [x] **Hayalet akış ve öğretici durum makinesi** (2026-12-07): `HayaletAkis` (serbest ok yok, Kıskaç
  dışında kart beklemesi atlanır) ve `Ogretici` (`YOK → GOSTERIM → SIRA_SENDE`, 0,9 sn, 14 sn sınır).
- [x] **Hayalet gösterim, HUD ve temizlik** (2026-12-07): `hayalet_gosterim.gd` (`_katman` α 0,5 +
  `_dokunus` tam parlak, `Isima` parıltılı halka ve şeffaf parmak ucu), `"İzle"` ve `"Sıra sende!"`,
  eski `ogretici_cizim.gd` ile 7 eski metin kaldırıldı, 40 blokta ayna öğreticisi korundu. Tam test
  (257 test) + iki duman testi geçti.
- [x] Tablette deneme (kullanıcı, 2026-12-07): "nerdeyse çok güzel"; düzeltmeler §26'da.

## 26. Öğretici eki — boş alan, tanıtım kartı, tam kalkan (tasarım, 2026-12-07)

### 26.1 Kararlar (kullanıcı)
- İlk kez görülen saldırının öğreticisinden önce ekranda **hiç ok kalmaz**.
- Öğretici hemen başlamaz: önce **saldırı adı + nasıl bir saldırı olduğu** (tanıtım kartı), sonra
  hayalet gösterim, sonra "Sıra sende!".
- Soldaki **"İzle" yazısı kalkar**.
- **Tam kalkan** (halka, yedek can) ilk kez kazanılınca oyun durur ve ne işe yaradığı gösterilir.
- Sayaçlar ayrılır: **ayna hakkı her 30 blokta**; **tam kalkan hız kademesi 1–2'de 50, 3–4'te 25
  blokta bir**.
- Tam kalkan görünümü: **"3 · Nabızlı"** — kalın halka hafifçe nefes alır, çevresinde parlak bir
  ışık kuyruğuyla dolaşır; belirirken büyür, kırılınca 12 parçaya ayrılıp dışa savrulur.
- İlk ayna hakkında ayrı "Ayna hazır" uyarısı **yok**; bu bilgi Kıskaç tanıtımıyla verilir.

### 26.2 Claude'un kararları (kullanıcı düzeltebilir)
- **Boş alan beklemesi:** serbest bölüm bitip sıradaki saldırı seçildiğinde, öğreticisi gerekiyorsa
  (ana oyun, görülmemiş) akış o saldırıyı tutar; yeni serbest ok gelmez, yoldakiler bitince
  (`kalan_varis() = 0`) kart gelir. Akış öğreticiyi bilmez; oyun bir `Callable` bağlar.
- **Öğretici aşamaları:** `YOK → TANITIM → GOSTERIM → SIRA_SENDE` (kart süresiz, "Geç" ile kapanır,
  §36). Tanıtım ve gösterimde oyun durur ve girdi kapalıdır. Tanıtım kartı ekran ortasında: büyük ad + altında tek satır açıklama.
  Öğretici olan saldırıda üstteki saldırı adı ayrıca gösterilmez (kart zaten adı söyler).
- **Tam kalkan öğreticisi:** halka kazanılınca hemen değil, **bir sonraki saldırı kartında** (alan
  boşaltılarak) çalışır; o an halka hâlâ varsa gösterilir, kırıldıysa bir sonraki kazanışa kalır.
  Aynı kartta saldırının kendi öğreticisi de gerekiyorsa **ikisi art arda** oynar (tam kalkan önce;
  ilk Kıskaç'ta Kıskaç önce), "Sıra sende!" yalnızca sonuncusunda çıkar, saldırı ikisinden sonra
  başlar (§36.6). Gösterim: hayalet kalkan bir yöne sabit bakar, başka yönden tek hayalet
  ok gelir, hayalet halkaya çarpar, halka kırılır, kalp sağ kalır. Kayıt adı `"HALKA"`.
- Açıklama metinleri: §36.1.
- **Halka çizimi** tek yerde (`HalkaCizim`): oyun halkası ve hayalet halka aynı kodu kullanır.

### 26.3 İlerleme
- [x] **Gemini uyguladı** (2026-12-07): ayrı sayaçlar (`CifteKalkan`: ayna 30, tam kalkan 50/25; ilk ayna
  öğreticisi kalktı), boş alan beklemesi (`SaldiriAkisi.ogretici_bekle`), `Ogretici` `TANITIM` (2,5 sn),
  ortada tanıtım kartı (`Hud.tanitim_goster`, `"İzle"` ve sol öğretici kalktı, TR+EN açıklamalar),
  "Nabızlı" `HalkaCizim` (kullanıcı onayıyla `arena_cizim` belirme tween'i `TRANS_LINEAR`), `HalkaAkis`
  ve hayalet `"HALKA"` gösterimi. Tam koşu: 277/277 birim testi (`TUMU GECTI`), `duman_oyun.gd`
  (`DUMAN GECTI`) ve `duman_durum.gd` (`DUMAN DURUM GECTI`), `SCRIPT ERROR` yok. Plan:
- [x] Tablette deneme (kullanıcı).

---

## 27. Arayüz Yenilemesi ve 4 Kademeli Ok Renkleri (2026-12-08)

- **Bölümler & Ekran Kilidi (`arayuz/bolumler_ekrani.gd`, `scriptler/yerlesim.gd`, `scriptler/oyun.gd`):** Bölümler ekranında Menü ve Geri butonları sağ alt köşeye (güvenli alana saygılı) alındı; telefonlar `SCREEN_SENSOR_PORTRAIT` ile dikeye kilitlendi, tablet ve masaüstü serbest bırakıldı (`Yerlesim.tablet_mi`).
- **Skor Kutusu & Saldırı Duyurusu (`arayuz/skor_kutusu.gd`, `arayuz/saldiri_duyurusu.gd`, `arayuz/hud.gd`):** `HizOku` görsel olarak gizlendi, `SkorKutusu` büyütülüp tam yükseklik sayılara ayrıldı; dikeyde üst boşlukta eğik neon `SaldiriDuyurusu` + dışa açılan yan çizgiler eklendi (yatayda sol üstten kayan şerit korundu).
- **4 Kademeli Ok Renkleri (`autoload/tema.gd`, `scriptler/ok.gd`):** Sıradaki (kalbe ilk varacak) ok hız kademesine göre renk değiştirir: `1 = Yeşil (#38E54D) → 2 = Sarı (#FFD166/#FFD60A) → 3 = Turuncu (#FF8C24) → 4 = Kırmızı (#FF3B3B)`. Aldatmaca açıklaması "Renkli ok" olarak güncellendi.

---

## 28. Dinamik Bitiş Müzikleri ve 4 Kademeli Blok Notaları (2026-12-08)

- **4 Bitiş Döngüsü (`araclar/ses_uret.py`, `scriptler/muzik.gd`, `autoload/ses.gd`):** Oyun sonu durumuna göre dinamik döngü seçilir:
  - `bitis_rekor` (**Taç**, 132 BPM) — yeni rekor,
  - `bitis_yakin` (**Kıl Payı**, 138 BPM) — eski rekora yakın ölüm,
  - `bitis_erken` (**Ufak Takılma**, 116 BPM) — çok erken ölüm,
  - `kaybetme_dongusu` (**Ant**, 126 BPM) — standart ölüm ve hayal kırıklığı.
- **42 Kademeli Blok Notası (`sesler/neon/`, `sesler/fiziksel/`):** `nota_<midi>_2/3/4.ogg` dosyaları üretilerek hız kademesi arttıkça blok melodisinin tınısı sertleşip zenginleşir.

---

## 29. Aşama 1 — Sinematik Bitiş Ekranı, "Ama Reddetti" Kalp Tamiri ve Ayarlar (2026-12-08)

- **Sinematik Bitiş Ekranı (`arayuz/bitis_ekrani.gd`, `scriptler/kaybetme.gd`):** Kenar vinyeti, eğik başlık, iki ucu şeffafa eriyen geçişli neon şerit, sert kontursuz 3 halkalı yumuşak Gauss neon parıltısı (`_etiket_neonu_ciz`), kırık kalp arkasında durum rengi halesi ve 4× yavaşlatılmış ağır kalp atışı.
- **"BAM!" + Ağlayan Eski Rekor:** Yeni rekor kırıldığında sabit eski rekor satırı gizlenir; yeni skor yukarıdan inip eski rekoru kıvılcımlarla ezer. *"Eski Rekorun Köşede Ağlıyor!"* seçildiğinde sağ alt köşede titreyen ve mavi gözyaşı döken eski rekor görünür (butonlarla ve güvenli alanla çakışmaz).
- **Özel Söz Motoru (`scriptler/bitis_sozleri.gd`):** 250 / 500 / 1000 / 2000+ ilk rekor eşik mesajları; ardışık tekrar etmeyen `rekor` / `yakin` / `erken` / `normal` havuzları; rekora yakın ölümde %20 nadir ücretsiz devam (*"Burdan Bırakamazsın, İzin Vermiyorum"*); devam sonrası rekor kırılmazsa ciddi kırmızı *"Beni Hayal Kırıklığına Uğrattın..."* (`Ant` müziği), kırılırsa *"BİLİYORDUM, YAPABİLECEĞİNİ BİLİYORDUM!"*.
- **"Ama Reddetti" Kalp Tamiri (`scriptler/kaybetme.gd`, `scriptler/oyun.gd`):** Kırık kalp yarımları titreyip hızla birleşir (`tamir_birlesti` / `tamir_bitti`), parlama + halka + `ayna_ac` sesi ardından mevcut skor, süre/hız ve ayna/halka yükleri korunarak 3–2–1 geri sayımla oyun sürer.
- **Ayarlar (`arayuz/ayarlar_ekrani.gd`, `autoload/kayit.gd`):** **Dil (`Türkçe` / `English`)** seçici ve 2 dokunuşlu **Rekor Sıfırlama (`Sıfırla` → `Emin misin?` → `Sıfırlandı`)** eklendi.

---

## 30. Aşama 2 — Nadir Mavi Ok ve Ana Menü Yenilemesi (2026-12-09)

- **Kalıcılık, Tema & Çeviri (`autoload/kayit.gd`, `autoload/tema.gd`, `ceviri/metinler.csv`):** `Kayit.mavi_ok` (`mavi_ok_ekle`, `mavi_ok_harca`; `rekoru_sifirla` stoğa dokunmaz), her temada `mavi_ok` (`#38B6FF`), `mavi_ok_parilti` (`#7C4DFF`) ve `mavi_ok_cekirdek` (`#D6F5FF`) renkleri, `MAVI_OK_ADI` ve `ACIKLAMA_MAVI_OK` çevirileri.
- **Doğma, Yavaş Hız & Adillik (`scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok_uretici.gd`):** Yalnızca ana sonsuz modun serbest aralıklarında hız kademesiyle artan nadir şans (`%0,5 → %1,5 → %3,0 → %5,0`, `15 sn` soğuma), `1,55×` yavaş varış (`MAVI_SURE_CARPANI`), yön fark etmeksizin `Saldiri.ASGARI_MAVI_BOSLUK = 0,35 sn` çakışma koruması (normal oklar kendi hızında akmaya devam eder ama aynı anda değmez), mavi ok yoldayken saldırı erteleme, ilk doğuşta alan boşaltıp tek seferlik `mavi_ogretici` tetikleme.
- **Büyülü Görsel, Çarpışma & Hologram Öğretici (`scriptler/mavi_ok_cizim.gd`, `scriptler/ok.gd`, `scriptler/efektler.gd`, `scriptler/mavi_ok_akis.gd`, `scriptler/hayalet_gosterim.gd`):** Minecraft büyülü oku tarzında çapraz parlayan ortak ok çizimi (`MaviOkCizim`), `Ok.siradaki()` muafiyeti, kalbe ulaşınca aktif koruma halkasını kırmadan toplama + `Efektler.mavi_topla` + `hak` sesi (bloklanırsa toplanmadan normal blok sayılır), ilk çıkışta `"MAVI_OK"` hologram öğreticisi (hayalet kalkan bilerek kenara çekilir).
- **HUD `+1` & Bitiş Devam Akışı (`arayuz/hud.gd`, `arayuz/bitis_ekrani.gd`, `scriptler/bitis_sozleri.gd`, `scriptler/oyun.gd`):** Oyun içinde sabit sayaç yok; toplama anında skor kutusunun altında `+1` + çapraz büyülü ok belirip yavaşça solar (yatayda saldırı duyurusuyla çakışmaz). Bitiş ekranında ücretsiz devam öncelikli (tek seferlik tepki); ücretsiz devam çıkmadığında yeterli stok varsa katlanan maliyetle (`1 → 2 → 4 → 8...`) `DEVAM [ikon ×N]` kalp tamiriyle devam edilir (`_kosu_basi_rekor` kıyaslaması korunur).
- **Ana Menü Yenilemesi (`arayuz/ana_menu.gd`):** "Başlamak için kaydır" ipucu gizlendi (kaydırarak başlatma sürer); `Rekor` büyütülüp 3 halkalı yumuşak neon parıltıyla üst ortaya alındı, hemen altında büyülü mavi ok rozeti (stok `> 0` veya öğretici görüldüyse); dikeyde `Bölümler` ve `Ayarlar` orta aşağı taşındı; güvenli alan uygulandı.
- **Doğrulama:** 341/341 birim testi (`TUMU GECTI`), `duman_oyun.gd` (`DUMAN GECTI`), `duman_durum.gd` (`DUMAN DURUM GECTI`), Android debug APK + Web sürümü (`theshield-web`).

---

## 31. Oynanış Dengeleme ve Hologram Düzeltmesi (2026-12-09)

- **Godot Açılış Ekranı Kaldırıldı (`project.godot`, `export_presets.cfg`):** `boot_splash/show_image=false`, arka plan `#0f1024`; Android `disable_godot_boot_splash=true`, Web `#status-splash` / `#status-progress` gizli.
- **Yağmur Sıklığı Kademeyle Azalır (`scriptler/saldirilar.gd`, `scriptler/saldiri.gd`):** `Saldiri.sec()` saldırının o saniyedeki hal ağırlığını (`Saldiri.hal(tanim, t)["agirlik"]`) okur; Yağmur ağırlığı kademeler boyunca düşer (`1,0 → 0,7 → 0,45 → 0,25`).
- **Ping-Pong Tek Taraftan Gelmez & Blok Sesi Eşleşir (`scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok.gd`, `scriptler/ok_uretici.gd`, `scriptler/oyun.gd`, `scriptler/hayalet_gosterim.gd`):** `Saldiri.ac()` tüm adımların aynı yöne düşmesini engeller (en az bir adımı karşı yöne çevirir) ve her adıma `"ping"` / `"pong"` ses anahtarı ekler; kalkana çarpınca duyuru noktasıyla aynı ses çalar.
- **Kıskaç 90° Dik Geliş (`scriptler/saldiri.gd`):** Isırık (`KISKAC`) okları `OkYolu.DUZ` ve `sapma = 0.0` ile tam 90° eksenlerden gelir.
- **Tam Kalkan vs Kıskaç Hologram Düzeltmesi (`scriptler/oyun.gd`):** Tüm hologram gösterimleri sırasında oyuncunun gerçek tam kalkan halkası gizlenir (`arena_cizim.halka_gizli = true`), ilk kez Kıskaç geldiğinde Kıskaç öğreticisi Tam Kalkan'dan önce oynar, Tam Kalkan hemen ardından gelir (§36.6).
- **1. Kademe Kısaldı (`scriptler/bolum_akisi.gd`, `scriptler/zorluk.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/saldirilar.gd`):** Kademe sınırları `[0, 40, 100, 160]` sn, `Zorluk.TABAN_SURESI = 160` sn; saldırı giriş ve hal eşikleri buna hizalandı (`FIRTINA: 25`, `GIRDAP/PINGPONG: 35`, `KUSATMA/ALDATMACA: 40`, `KUSATMA` halleri `100 / 160`).

---

## 32. 3 Sekmeli "Skinler" Mağazası — 6 Çekirdek, 6 Kalkan, 12 Ok ve Mavi Ok Fiyatlandırması (2026-12-09)

- **Ortak Çizim Modülleri (`scriptler/cekirdek_cizim.gd`, `scriptler/kalkan_cizim.gd`, `scriptler/ok_cizim.gd`):**
  - **6 Çekirdek:** `kristal` (ücretsiz), `kalp` (Yumuşak uçlu Parlak Cam Kalp, `5`), `alev` (`5`), `reaktor` (`6`), `nova` (`8`), `hilal` (`8`) — her birinin kendi özel ölüm + *"Ama reddetti"* tamir animasyonu var (`scriptler/kaybetme.gd`).
  - **6 Kalkan:** `kalp` (Klasik Cam, ücretsiz), `alev` (`4`), `kristal` (`4`), `reaktor` (`5`), `nova` (`6`), `hilal` (`6`) — 90° çarpışma alanı ve Ayna Kalkanı uyumu korunur (`scriptler/kalkan.gd`).
  - **12 Ok:** `kalp` (Klasik Neon, ücretsiz), **6 Zıt / Nemesis Ok** (`su: 4`, `sonik: 4`, `glitch: 5`, `karadelik: 5`, `gunes: 5`, `diken: 4`) ve **5 Tematik Ok** (`alev: 3`, `kristal: 3`, `reaktor: 4`, `nova: 4`, `hilal: 4`) — hız kademesi renkleri ve büyülü Mavi Ok %100 korunur (`scriptler/ok.gd`).
- **Kalıcı Envanter & 2 Dokunuşlu Satın Alma (`autoload/kayit.gd`, `arayuz/skinler_ekrani.gd`, `arayuz/ana_menu.gd`, `scriptler/oyun.gd`, `ceviri/metinler.csv`):** `skin`, `kalkan_skin`, `ok_skin` seçimleri ve açılan listeler (`acik_skinler`, `acik_kalkanlar`, `acik_oklar`) kalıcı kaydedilir. 3 sekmeli (**Çekirdek | Kalkan | Ok**) kaydırılabilir Skinler ekranında üstte Mavi Ok bakiyesi görünür; kilitli skinler 2 dokunuşla (`Aç? ×N`) açılıp otomatik takılır ve menü demosuna anında yansır.
- **Görsel Cila (`scriptler/kalkan_cizim.gd`, `scriptler/hayalet_gosterim.gd`, `scriptler/cekirdek_cizim.gd`, `scriptler/ok.gd`, `autoload/tema.gd`, `arayuz/skinler_ekrani.gd`):** Kalkanların içindeki sert beyaz şeritler ve uç ek yerleri temizlendi; hologram öğreticiler tek arabellekli `CanvasGroup` ile üst üste binme izi olmadan yarı saydam çizilir; Damla/Su oku (`su`) açık mavi (`#7CE0FF`) gelip sıradaki ok olunca kademe rengine döner; 1. kademe ok yeşili yumuşatıldı (`#8CF29E`); Enerji Reaktörü halkaları iç çekirdek küresinin üstünde dış katmanda çizilir.

---

## 33. Skin Bazlı Parçalanma & Darbe Animasyonları + Kalkan Uç Cilası (2026-12-09)

- **12 Ok Parçalanması + 6 Kalkan Darbesi + 6 Özel Zıt (Nemesis) Tepkisi (`scriptler/efektler.gd`, `scriptler/oyun.gd`, `testler/test_efektler.gd`):**
  - Blok anında `oyun.gd` artık `ok.skin` ve `Kayit.kalkan_skin` bilgisini `Efektler.blok()` çağrısına iletir.
  - Her ok skini kendi malzemesine göre ve kademe rengini koruyarak dağılır (`su` damlacıklar + su yayı, `sonik` 3 ses halkası, `glitch` 90° piksel blokları, `karadelik` içe çöken çekirdek + vakum halkası, `gunes` flaş + keskin ışınlar, `diken` diken kıymıkları, `alev` yükselen korlar, `kristal` elmas fasetleri, `reaktor` plazma arkları, `nova` yıldızcıklar, `hilal` ay bıçağı parçaları, `kalp` klasik).
  - Her kalkan skini çarpma noktasında kendi kısa darbe imzasını ekler; 6 zıt çiftte (`su+alev` buhar bulutu, `sonik+kristal` buz çatlakları, `glitch+reaktor` kısa devre arkları + tarama şeritleri, `karadelik+nova` süpernova diski, `gunes+hilal` güneş tutulması, `diken+kalp` yoğun sektirme yelpazesi) özel birleşik tepki tetiklenir.
- **Kalkan Uç Tasarımları (`scriptler/kalkan_cizim.gd`):** Alev kalkanındaki yüzen uç noktaları kıvrılan sivri alev dilleriyle, Enerji Reaktörü uçlarındaki yuvarlak düğümler açılı ray şevron kapaklarıyla, Hilal kalkanı uçlarındaki yıldızlar ise keskin hilal boynuzları ve merkezde tek ay parıltısıyla değiştirildi.
- **Yeni Uygulama İkonu ve Logo — Neon Arma Kalkan (`scriptler/logo.gd`, `araclar/ikon_uret.gd`, `ikon.svg`, `testler/test_logo.gd`):** Eski kırılan ok ikonu, cam dokulu altıgen neon kalkanın merkezinde yumuşak uçlu parlak cam kalp ve tepe yıldızı bulunan **Neon Arma Kalkan** tasarımıyla yenilendi; Android ve iPhone/Web PWA ikonları otomatik güncellendi.

### §33b — Ses kimlikleri (2026-12-09)

- **Çekirdeğe özel arka müzik (`autoload/ses.gd`):** her çekirdeğin kendi müziği var: `sesler/cekirdek/<çekirdek>/arka_1..4.ogg` (`Ses.cekirdek_arka_yolu`, hız kademesi 1..4). Çekirdeğin ses dünyası `Ses.CEKIRDEK_STILLERI` ile belirlenir (`kristal`/`hilal`/`alev` fiziksel, `kalp`/`reaktor`/`nova` neon).
- **Oka özel blok notaları:** her okun kendi notaları `sesler/oklar/<ok>/nota_<midi>_<k>.ogg` (`Ses.ok_nota_yolu`); standart ok (`kalp`) neon notalarını kullanır.
- **Ayarlar:** ses stili seçimi kaldırıldı; müzik artık seçili çekirdekten gelir. Varsayılan çekirdek `kristal`.
- **Skinler (`arayuz/skinler_ekrani.gd`):** Ok sekmesinde karta dokununca okun sesi dinletilir (`Ses.ok_onizle`); Çekirdek sekmesinde kilitli çekirdeğe dokununca müziği dinletilir, sekmeden çıkınca kayıtlı çekirdeğe dönülür.

---

## 34. Tema sadeleştirme, Ayarlar düzeni, Skinler düzeltmeleri, Menü demosu (2026-12-10)


### 34.1 Yapılanlar

- `test_muzik` ok skin nota yollarını kontrol ediyor; `duman_oyun` botu Kıskaç'ta ayna kalkanı kullanıyor (rastgele düşme bitti).
- Belge onarımı: `AGENTS.md`, `CLAUDE.md`, `araclar/web_yayinla.ps1`, `docs/PLAN.md`.
- Dil altyapısı: diller çeviri tablosundan okunuyor (`Kayit.diller()`, `DIL_ADI` satırı); yeni dil = `metinler.csv`'ye sütun.
- `DikeyKaydirma` yardımcısı (`scriptler/dikey_kaydirma.gd`): sürükleme eşiği, fiske, lastik.
- Ayarlar: SES / DİL / GÖRÜNTÜ / OYUN başlıklı tek liste.
- Skinler: geri tuşu sağ altta, telefonda büyük kartlar ve sekmeler, "Bitişi önizle" tuşu kalktı, yeni kaydırma; Skinler/Ayarlar açıkken menü tuşları (ve debug Test tuşu) gizli.
- Kısa dokunuş asla satın almaz: ok kartı → ses, çekirdek → bitiş önizlemesi + müziği, sahip olunan → takılır; kilitli karta 0,8 sn basılı tutma → soldan sağa dolgu → satın alma; sürükleme / erken bırakma / uygulamadan çıkma iptal eder; bakiye yetmezse kart titrer.
- Menü arka demosu oyun boyutunda (`MENU_OLCEGI` 1.0; yatay tablette sığma sınırı ~0.893).

### 34.2 İlerleme

- [x] Task 1–9: kod, test ve belge değişiklikleri (yukarıdaki liste)
- [x] Belge (§34) yazıldı
- [x] Tam koşu ve tablet denemesi Proje 2 (§35) ile birlikte yapıldı.

### 34.3 Tablette ve telefonda nasıl denenir

1. **Ayarlar:** 4 başlık (SES / DİL / GÖRÜNTÜ / OYUN) tek listede görünür; liste kaydırılır.
2. **Dil:** dili değiştir; tüm metinler anında yeni dile geçer.
3. **Ayarlar kaydırma:** "Rekor Sıfırla" tuşunun üstünden başlayarak listeyi iki kez sürükle — rekor sıfırlanmamalı, hiçbir seçenek değişmemeli.
4. **Skinler kaydırma:** kart üstünden başlayan sürükleme satın almaz / takmaz; hızlı fiske listeyi bir süre kaydırmaya devam ettirmeli.
5. **Ok kartı:** art arda dokun — yalnızca ok sesi çalar, satın alma olmaz.
6. **Kilitli kart:** 0,8 sn basılı tut — soldan sağa dolgu dolar, sonra satın alınır.
7. **Erken bırakma:** dolgu dolmadan bırak — iptal olur, satın alma olmaz. Bakiye yetmiyorsa kart titrer.
8. **Çekirdek kartı:** dokununca bitiş önizlemesi ve müziği çalar.
9. **Yerleşim:** geri tuşu sağ altta; altta menü tuşları (ve debug Test tuşu) görünmez.
10. **Menü:** arka demo oyun boyutunda görünür (yatay tablette taşma / kırpılma yok).

### 34.4 Sonradan düzeltme: Skinler'de takılma (2026-12-10)
- Hilal çekirdeğinin çokgeni uçlarda kendini kesiyordu → Godot her karede "triangulation failed"
  basıp çizmiyordu; Çekirdek sekmesinde kare ~50 ms, sekmeye geçiş 116–197 ms sürüyordu (webde daha kötü).
  Dış ve iç yay artık çemberlerin kesişiminde buluşuyor (uçlar sivri); kare ~16 ms.
  Test: `test_hilal_ve_yildiz_cokgenleri_ucgenlenebilir`; duman: `_skinler_sekme_sonrasi_kaydirma`.

## 35. Proje 2: Arayüz ve temalar (2026-12-11, bitti)

### 35.1 İlerleme
- [x] Görev 1: Test 130 sn kısayolu kaldırıldı.
- [x] Görev 2: Çoklu tema (`Tema.TEMALAR/SIRA/sec`, `Kayit.tema`).
- [x] Görev 3: Kapsül tuş stili + `IkonCizim` (oyna, liste, elmas, çark).
- [x] Görev 4: Ana menü yeni düzeni (dikeyde arena yukarıda, Oyna/Bölümler/Mağaza, köşe Ayarlar ikonu), ızgara arka plan.
- [x] Görev 5: Mağaza'da Temalar sekmesi (4 ücretsiz tema, tek dokunuşla seçim; başlık MAĞAZA).
  Test: `test_cekirdek` (`test_tema_*`), `test_ceviri`, duman `_tema_degisince_menu_yenilenir`, `_magaza_dar_ekranda_dort_sekme`.
  Dar ekranda (540 px) 4 sekme sığsın diye sekme kapsülünün yan boşluğu `SEKME_YATAY_PAY` ile daraltıldı.
- [x] Görev 6: Diğer ekranlar yeni stile uydu — Ayarlar ve duraklat penceresi daralan ekranda eski
  (geniş) ölçülerin asgari enine kilitlenip taşmıyor: ölçüler boyuttan **önce** uygulanıyor.
  Yeni duman denetimi `_diger_ekranlar_tasmaz` dört boyutta (1280×800, 800×1280, 720×1600, 540×1200)
  Ayarlar, Duraklat, Oyun Bitti (normal + bölüm sonu) ve Bölümler (dizi + sayfa) tuşlarını ekran/pencere
  içinde ve çakışmasız denetler; kaydırılan liste kırpılan kısmıyla sayılır. Tam koşu: 395 birim testi,
  `duman_oyun`, `duman_durum` geçti. (Ayrıca `_yarida_birakilan_kosu_rekora_sayilir` önceki testlerin
  rekorunu devraldığı için sıra bağımsız hale getirildi.) Tablette elle deneme kullanıcıda.
- [x] Saha düzeltmeleri (2026-12-11, tablet): **tema kartı önizlemesi** (elmas + kapsül) artık adın
  üstünde kalan alana sığdırılıp ortalanıyor (`tema_onizleme_yerlesimi`; elmas 0,30 → 0,18, kapsül
  0,32×0,13 → 0,30×0,12), böylece "Neon" / "Zümrüt" yazıları okunuyor. **Kapsül dolgusu** artık
  arka planla karıştırılıp **opak** boyanıyor (`ArayuzStil._kutu`); gölge kutunun altına çizildiği için
  yarı saydam dolgu parlamayı içeriden gösterip tuşları dolu gösteriyordu ve Ayarlar'da seçili/seçili
  olmayan ayırt edilemiyordu. Testler: `test_cekirdek::test_tema_onizlemesi_adin_ustunde_kalir`,
  `test_arayuz_stil` (opak dolgu + parlaklık farkı).
- [x] Tema adı ve kart önizlemesi (2026-12-11): başka bir oyuna ait karakter adı taşıyan tema
  **zumrut** ("Zümrüt" / "Emerald") olarak yeniden adlandırıldı; eski kayıttaki değer `Kayit`
  yüklenirken yeni ada taşınır (`Kayit.ESKI_TEMA_ADI`, `test_kayit`). Tema kartı önizlemesi artık
  **ana menünün minyatürü**: `arka_plan_ic`→`arka_plan` ışıması, ince `izgara`, `kalkan` yayı,
  `kalp`, `oyna` kapsülü (üçgenli) ve iki `dugme` kenarlı ikincil kapsül; hepsi adın üstünde,
  oranlar `TEMA_*` sabitlerinde ve alan darsa grup orantılı küçülüyor
  (`test_cekirdek::test_tema_onizlemesi_adin_ustunde_kalir`).
- [x] Mağaza saha düzeltmeleri (2026-12-11): (1) **lastik payı görünür** — kaydırma sınırda kalır,
  taşan kısım `DikeyKaydirma.tasma()` ile ızgaraya görsel kayma olarak uygulanır ve bırakınca yayla
  tam sıfıra döner (`DONUS_ESIGI`; ızgara kayması `-konum`, yani parmakla aynı yönde — ilk sürümde
  işaret tersti, tablette görüldü); (2) **kayan listeye dokunmak** `DikeyKaydirma.hareketli()` ile
  ayrılır: yalnızca listeyi durdurur, kısa dokunuş sayılmaz (yanlışlıkla takma/önizleme olmaz);
  (3) `skinler_ekrani.gd`'de kalan **sabit renkler** Tema'ya taşındı (karartma `arka_plan`, kilitli ad
  `yazi`+alfa, demo halkası `yazi`, kart zemini `arka_plan.darkened`); (4) **sekme yazısı** hedefi
  0,042, dört sekme sığmazsa `sekme_yazi_boyu()` ölçüp küçültür (TR + EN, 540 px dahil; Geri taşmaz).
  Testler: `test_dikey_kaydirma` (taşma/hareketli), `test_cekirdek::test_sekme_yazi_boyu_dort_sekme_sigar`,
  duman `_kayan_listeye_dokunus_takmaz` ve `_magaza_dar_ekranda_dort_sekme` (EN + 540 px).
- [x] Uzun telefon düzeni (2026-12-11): arayüz ölçüsü artık `Yerlesim.ui_taban()` = kısa kenar × f;
  f, en-boy oranı 1,6'ya kadar **1,0** (tablet ve yatay değişmez), 2,1'de **1,3** (arada yumuşak geçiş).
  Ana menü, bitiş ekranı ve pencereler bu tabanı kullanıyor: menüde arena, üst blok (Rekor + rozet) ile
  alt blok (Oyna + Bölümler/Mağaza) arasında ortalanıp f ile büyüyor; bitiş ekranında yazılar üstte,
  butonlar altta (menüyle aynı %6 alt pay); Ayarlar/Mağaza pencereleri telefonda en az ekran
  yüksekliğinin %62'sini kullanıyor, Bölümler ve Mağaza yazı/kart boyları da tabanla büyüyor.
  Testler: `test_yerlesim::test_ui_olcek_uzun_ekran`, duman `_uzun_ekranda_menu_ve_bitis`
  (780×1688 ve 720×1600: tuşlar ekran içinde/çakışmasız, Oyna en az ekran yüksekliğinin %7'si).

## 36. Öğreticiler yenilemesi (2026-12-11)

Tasarım: `docs/superpowers/specs/2026-12-11-ogreticiler-design.md`;
plan: `docs/superpowers/plans/2026-12-11-ogreticiler.md`. Uygulayıcı: DeepSeek.

Amaç: ilk kez oynayan biri zorluk çekmesin. Oyunun nasıl oynandığını anlatan **temel öğretici** eklendi,
bütün öğretici metinleri daha resmî ve kısa cümlelerle yeniden yazıldı, kartlar artık süreyle değil
**"Geç" / "Skip"** tuşuyla kapanıyor ve **"Kademe Atla"** butonu tamamen kaldırıldı.

### 36.1 Metinler (tasarım §4 tabloları, birebir)

| Anahtar | TR | EN |
|---|---|---|
| `TEMEL_1_BASLIK` | Çekirdeği Koru | Protect the Core |
| `TEMEL_1_METIN` | Oklar dört yönden çekirdeğe gelir. Bir ok çekirdeğe değerse oyun biter. | Arrows come at the core from four sides. If one hits it, the game ends. |
| `TEMEL_2_BASLIK` | Kalkanı Çevir | Turn the Shield |
| `TEMEL_2_METIN` | Parmağını bir yöne kaydır. Kalkan o yöne döner. | Swipe in any direction. The shield turns that way. |
| `TEMEL_2_GOREV` | Dört yöne de kaydır. | Swipe in all four directions. |
| `TEMEL_3_BASLIK` | Önce Parlayanı Karşıla | Block the Glowing One First |
| `TEMEL_3_METIN` | Çekirdeğe ilk varacak ok renkli parlar. Kalkanı önce ona çevir. | The arrow that arrives first glows. Turn the shield to it first. |
| `OGRETICI_GEC` | Geç | Skip |
| `ACIKLAMA_YAGMUR` | Oklar art arda aynı yönden gelir. | Arrows come one after another from one side. |
| `ACIKLAMA_FIRTINA` | Oklar kısa gruplar hâlinde gelir. Her grup başka bir yönden gelir. | Arrows come in short groups. Each group comes from a new side. |
| `ACIKLAMA_PINGPONG` | Işıklar sırayı gösterir. Oklar aynı sırayla gelir. | The lights show the order. Arrows follow the same order. |
| `ACIKLAMA_GIRDAP` | Oklar dönerek yaklaşır. Çekirdeğe vardıkları yöne odaklan. | Arrows spiral in. Watch the side where they land. |
| `ACIKLAMA_ALDATMACA` | Renkli ok seni yanıltır. Önce hızlı beyaz oklar çarpar. | The colored arrow is a decoy. The fast white arrows hit first. |
| `ACIKLAMA_KISKAC` | İki ok, zıt yönlerden aynı anda gelir. Ekrana çift dokun; ayna kalkanı arkanı korur. | Two arrows come from opposite sides at once. Double-tap; the mirror shield guards your back. |
| `ACIKLAMA_KUSATMA` | Oklar yavaş ama her yönden gelir. Hepsini sırayla karşıla. | Arrows are slow but come from every side. Block them one by one. |
| `ACIKLAMA_HALKA` | Çekirdeğe değen bir oku senin yerine durdurur. Sonra kırılır. | It stops one arrow that reaches the core. Then it breaks. |
| `ACIKLAMA_MAVI_OK` | Mavi oku karşılama, çekirdeğe ulaşsın. Mavi oklarla devam edebilir ve skin alabilirsin. | Don't block the blue arrow; let it reach the core. Blue arrows buy continues and skins. |

### 36.2 Yapılanlar

- **"Kademe Atla" kalktı** (`scriptler/oyun.gd`, `arayuz/hud.gd`, `ceviri/metinler.csv`,
  `testler/test_mavi_ok.gd`, `testler/test_ceviri.gd`, `testler/duman_durum.gd`): sinyal, buton, bütün
  `_kademe_atla_*` fonksiyon/değişkenleri, çeviri anahtarı ve testleri silindi; PLAN.md §31'deki madde
  "kaldırıldı" notuyla işaretlendi. Kaynakta `kademe_atla` izi yok.
- **`Ogretici` adım listesine çevrildi** (`scriptler/ogretici.gd`): aşamalar
  `YOK, TANITIM, DENEME, GOSTERIM, SIRA_SENDE`; `TEMEL` üç sayfalıdır
  (`TANITIM(1) → DENEME(2) → TANITIM(3) → GOSTERIM → SIRA_SENDE`), diğerleri kart → gösterim.
  `sayfa`, `gec()`, `gec_etkin()`, `deneme_yon()`, `deneme_yapilan()` eklendi; `TANITIM_SURESI` kalktı.
  Kartlar süreyle kapanmaz; "Geç" TANITIM/DENEME'de 0,6 sn sonra etkinleşir (`ASGARI_KART`), gösterimi
  hemen atlar. Dört yön tamamlanınca 0,4 sn sonra (`DENEME_BITIS`) kendiliğinden 3. sayfaya geçilir.
- **Kart zemini ve "Geç" tuşu** (`arayuz/hud.gd`): kartın arkasında yarı saydam koyu yuvarlak zemin
  (`KART_ZEMIN_ALFA = 0.85`, Tema `arka_plan`), açıklamanın altında görev satırı, kartın altında (ya da
  gösterimde ekranın altında, güvenli alan içinde) kapsül "Geç" tuşu. Tuş bir `Button`'dır: dokunuşu
  tükettiği için kalkan dönmez, çift dokunuş sayılmaz. Masaüstünde Enter da "Geç" sayılır. Uzun başlık
  kart enine sığsın diye yazı boyu ölçülüp küçültülür (`BASLIK_SIGMA`); kart açıkken skor kutusu gizlenir.
- **Temel öğretici** (`scriptler/temel_akis.gd`, `scriptler/hayalet_gosterim.gd`,
  `scriptler/deneme_isaretleri.gd`, `scriptler/oyun.gd`): ilk ana oyunda (`Kayit.ogretici_gorulmus("TEMEL")
  == false`) oklar başlamadan başlar. 2. sayfada kart üst kısma kayar, dört yönde işaret görünür, kalkan
  girdisi açıktır ve tamamlanmamış ilk yöne hayalet parmak ipucu döngüde kayar; tamamlanan işaret onay
  rengine döner. Gösterimde `TemelAkis` dört yavaş tek ok verir (ilk saniyenin varışından yavaş, aralarında
  boşluk), hayalet kalkan sıradakine döner. TEMEL yalnızca "Sıra sende!" bitince görülmüş sayılır (Geç ile
  atlamak da sayılır); yarıda menüye dönülürse görülmemiş kalır. Ayarlar → Öğreticileri sıfırla TEMEL'i de
  geri getirir; bölümlerde hiç açılmaz.
- **Metinler** (`ceviri/metinler.csv`): §36.1 tablosu birebir; `KADEME_ATLA` silindi.
- **Testler:** `testler/test_ogretici.gd` yeniden yazıldı, `testler/test_temel_akis.gd` eklendi,
  `testler/test_ceviri.gd` yeni metinleri birebir ve her CSV satırının 3 sütun olduğunu denetliyor
  (virgüllü hücre tırnaklanmazsa yakalar), `testler/duman_durum.gd` yeni denetimlerle genişletildi:
  `_tanitim_suresiz_ve_gec`, `_gec_tusu_kalkani_cevirmez`, `_ogretici_kart_tasmaz`, `_temel_ogretici_akisi`,
  `_temel_yarida_menu`, `_temel_bolumde_yok`, `_temel_duraklat_devam`; bot (`duman_oyun.gd`) kartlarda
  "Geç"e basıyor.
- **§31'deki "Kademe Atla" maddesi** silindi.

### 36.3 (uygulayıcı) kararları

- `testler/test_mavi_ok.gd` içindeki iki "kademe atla" testi de silindi (plan dosya listesinde yoktu ama
  silinen API'ye bağımlıydılar).
- Duman testlerinde varsayılan "bütün öğreticiler görülmüş" yapıldı; TEMEL'e özel testler listeyi kendi
  kuruyor. Böylece TEMEL eklenince eski senaryolar takılmıyor.
- "Geç" tuşu DENEME adımında ekranın altına konuldu (kartın altına değil): kart üstteyken tuş arenala
  çakışmasın.
- Kart açıkken **skor kutusu gizlenir**: kart geniş olduğu için kutunun üstüne biniyordu; öğreticide skor
  zaten donmuş durumda. `tanitim_gizle()` kutuyu geri getirir.
- Kart + "Geç" bloğu kalbin üstünde kalacak biçimde yukarı kaydırılır (dikeyde `TANITIM_YUKSEKLIK_DIKEY`);
  üst kart dar ekranda duraklat tuşunun altına iner.
- Uzun başlıklar (`Önce Parlayanı Karşıla`, `Block the Glowing One First`) kart enine sığsın diye başlık
  yazı boyu ölçülerek küçültülür.
- `test_ceviri.gd`'ye `test_temel_metinleri_tabloyla_ayni` ve `test_her_satir_uc_sutun` eklendi; ilki
  TEMEL_1_METIN'deki tırnaksız virgülün CSV'yi bozduğunu yakaladı ve düzeltildi.
- Ekran görüntüleri geçici bir `SceneTree` betiğiyle (`build/ogretici_cek.gd`, git'e girmez) alındı:
  `build/ogretici_goruntuler/` (1280×800 ve 540×1200; TEMEL 1–3, gösterim, Kıskaç kartı TR + EN).

### 36.4 Test sonuçları

- Tam koşu (`calistir.gd`): **TUMU GECTI (408 test)**.
- `duman_oyun.gd` ×3: `DUMAN GECTI`; `duman_durum.gd`: `DUMAN DURUM GECTI`; `SCRIPT ERROR` yok.

### 36.5 Tablette nasıl denenir

1. Ayarlar → Öğreticileri sıfırla → Oyna. Oklar gelmeden "Çekirdeği Koru" kartı çıkar; "Geç" yarım saniye
   soluk, sonra basılır.
2. "Kalkanı Çevir": kart üstte, dört yönde işaret, hayalet parmak ipucu. Dört yöne kaydır → her işaret
   onaylanır, sonra kendiliğinden ilerler.
3. "Önce Parlayanı Karşıla" → Geç → hayalet kalkan dört oku tutar; alttaki "Geç" ile atlanabilir →
   "Sıra sende!" → oyun başlar.
4. İlk saldırı kartı yazı okunana kadar bekler; "Geç" → gösterim → "Sıra sende!".
5. "Geç"e iki kez hızlı dokun: ayna kalkanı açılmamalı, kalkan dönmemeli.
6. Oyunu bitir, tekrar Oyna: Temel öğretici bir daha çıkmaz. Oyun başında "Kademe Atla" butonu yok.
7. Telefonda dikey: kart, görev satırı ve "Geç" ekrana sığar; İngilizce'de de.
8. Öğreticileri sıfırla, tam kalkan kazanılana kadar oyna: sonraki saldırı yeniyse önce "Tam kalkan"
   kartı ve gösterimi, hemen ardından o saldırının kartı ve gösterimi gelir; "Sıra sende!" bir kez,
   sonda çıkar. Saldırı ikisinden önce başlamaz.

### 36.6 Claude incelemesi ve düzeltmeleri (2026-12-11)

- **Öğreticiler art arda** (kullanıcı tableti: "Aldatmaca öğreticisi gösterilmedi"): yeni saldırı
  başlarken oyun tek öğretici seçiyordu; tam kalkan hazırsa HALKA, saldırının kendi öğreticisinin
  **yerine** geçiyor, saldırı anlatılmadan başlıyordu. Artık `oyun._ogretici_kuyrugu` gereken
  öğreticileri sırayla oynatır (ilk Kıskaç → KISKAC, tam kalkan hazırsa → HALKA, saldırı görülmemişse →
  saldırı). `Ogretici.basla(ad, sira_sende)`: sonuncusu dışındakilerde "Sıra sende!" yok; öğretici
  gösterim bitince (ya da Geç ile) biter, `Ogretici.biten_al()` biteni bir kez verir. Öğreticiler
  arasında hologram kapanır, gerçek kalkan ve halka görünür. Testler: `test_ogretici`
  (`test_sira_sendesiz_zincir_halkasi`, `test_gosterim_gec_ile_biten_okunur`), duman
  `_halka_ogreticisi` (HALKA → YAGMUR) ve `_halka_ve_kiskac_hologrami_karismaz` (KISKAC → HALKA).
- **"Kalp" yerine "çekirdek"**: merkezdeki çekirdek farklı skinler aldığı için öğretici ve açıklama
  metinleri ile bir bitiş sözü (`SOZ_NORMAL_3`) çekirdekten söz ediyor (TR + EN). "Cam Kalp" skin adı
  aynı kaldı.
- Bitiş ekranı mavi devam tuşu kapsül stiline geçti (`_mavi_buton_stili` → `ArayuzStil._kutu`).

## 37. Ritim modu → ayrı proje: BeatShield (2026-12-11)

Ritim modu denemesi (eski §37–38: analiz, koreografi, yay modu, uzun/kıvrık notalar, dokunma kontrolü) TheShield'den
çıkarıldı ve ayrı proje oldu: **BeatShield** (`C:\Users\tunak\BeatShield`, gizli GitHub deposu). Kullanıcı: "bambaşka
bir proje oldu… ana oyun için de ritim özelliğinden vazgeçiyorum." TheShield'de kalan iz yok: `deneme/ritim`,
ritim testleri, `araclar/ritim_*`, export ön ayarları ve `oyun.gd`'deki deneme kancası (`deneme_olumsuz`) silindi.
Ritim geçmişi BeatShield'in `docs/PLAN.md`'sinde.

## 38. Tam kalkan kalkan skiniyle aynı stilde (2026-12-11)
Kullanıcı: çekirdeğin etrafındaki tam kalkan (halka) seçili kalkan skiniyle aynı temada olsun. Seçenek B seçildi:
her kalkan skininin kendi halka çizimi var (`HalkaCizim.ciz(..., stil)`); belirme, nefes ve kırılma ortak, kırılma
parçaları stilin ana rengini alır (`HalkaCizim.ana_renk`). Kalkan yayından daha sakin/ince tutuldu ki okları örtmesin.
- Kalp: eski nabızlı halka + dönen ışık · Alev: hafif dalgalanan turuncu bant, altın kenar, dönen kıvılcım ·
  Kristal: yavaş dönen 12 kenarlı yüzeyli çerçeve + yıldız · Reaktör: iki ray, plazma, dönen 3 mor düğüm ·
  Nova: altın bant, krem kenarlar, izli dönen yıldız · Hilal: bir yanı kalın, yavaşça dönen ay bandı + yıldız.
- `arena_cizim.halka_stil` = `Kayit.kalkan_skin` (`oyun._skinleri_uygula`). Hayalet öğretici varsayılan kalkanla
  oynadığı için halkası da varsayılan (Kalp) kalır.

### 38.1 İlerleme
- [x] Stiller çizildi, önizleme görseli kullanıcıya gönderildi (2026-12-11). Kullanıcı onayı / ince ayar bekleniyor.
- [x] Kullanıcı geri bildirimi (2026-12-11): standart (Kalp) kalkan yayının uçları sivrildi (çokgen, uçlara
  doğru incelen kalınlık); Alev kalkan ve Alev halkaya içte altın katman, dışa kırmızı kenar eklendi; Alev oku
  alev topu oldu (`OkCizim._alev_topu`: önde yuvarlak baş, titreyen kuyruk, 3 katman — dış kademe rengi, orta açık
  ton, iç beyaz; beyaz okta katmanlar saydamlıkla ayrılır; gövde şeridi ışıması yerine başta yuvarlak parıltı).
  Uç (0,0) başın ön kenarı, çarpışma değişmedi.
- [x] Alev oku sesi (2026-12-12): eski ses "hüsran"dı. 5 tur seçenek (patlama, puf, whoosh, derin whoosh
  ailesi, ejderha nefesi) bir dinleme sayfasında sunuldu; kullanıcı "Ejderha 5 — Kükreyen"i seçti
  (`araclar/ok_sesleri.py::_alev`: süpüren bant geçiren alev whoosh'u + alçak gürleme + 9 Hz dalgalanma +
  yuvarlak gümp, nota 0,08 düzeyde geri planda). 28 dosya `sesler/oklar/alev/` yeniden üretildi, tablete yüklendi.
- [x] Tablette oyun içinde deneme; tam test koşusu.

## 39. Görevler — fikir listesi (taslak, 2026-12-11)
Kullanıcının onayladığı görevler (sayılar kullanıcıdan). Nerede gösterileceği ve ödülü henüz kararlaştırılmadı
(Claude'un önerisi: ana menüde Görevler ekranı + oyun bitti ekranında en yakın görev + oyun içi kısa bildirim;
ödül mavi ok). Yeni bölüm yapısı (§40) bitince oradan da görev eklenecek.
- **Skor (tek oyunda):** 250 / 500 / 1000 / 2000 puan.
- **Tam kalkan kırılması (toplam):** 20 / 100 / 200 / 500 kez.
- **Mavi ok topla (toplam):** kademeli, sayılar sonra.
- **Saldırıda öl:** Kıskaç'ta 5 / 20 / 50 / 100 kez öl; Kuşatma'da 5 / 20 / 50 / 100 kez öl.
- **Gizli:** ilk okta öl.
- Claude'un önerdiği diğer fikirlerin bir kısmını kullanıcı "mantıksız" buldu; onaylananlar yalnızca yukarıdakiler.

### 39.1 Kararlar (2026-12-12)
- Tasarım: [specs/2026-12-12-gorevler-design.md](superpowers/specs/2026-12-12-gorevler-design.md), plan: [plans/2026-12-12-gorevler.md](superpowers/plans/2026-12-12-gorevler.md) (DeepSeek uygulayacak).
- Ödül B: görevler mavi ok; 7 boss başarımı (Şemsiye, Fırtınanın Gözü, Ping-Pong Ustası, Başım Döndü, Aldanmaz, Sıkıysa Sık, İsterse Ordu Gelsin) mavi ok; "Kimmiş Patron?" (hepsi) özel "patron" kalkanı.
- Ekonomi şişirildi (skin fiyatları ~25–60); bölüm devam bedelleri eskisi gibi kalır (kullanıcı: bölümler zaten zor); boss'un doğrudan +5'i kalktı.
- Görünüm: ana menü Görevler düğmesi (pembe nokta), Görevler ekranı (Başarımlar/Görevler, Topla), duraklatmada en yakın 3 görev + Tüm görevler, oyun içi 2 sn bildirim, oyun bitti "Sıradaki".
- Sonraki adım: mağaza eşyaları (kalkan savurması, hızlı başlangıç, mavi ok şansı ×2) — Bölümler'de kullanılamaz.

## 40. Bölümler 2.0 — seviyeli bölümler ve boss (tasarım, 2026-12-11)
§14'ün yerine geçer. Tam tasarım: [docs/superpowers/specs/2026-12-11-bolum-seviyeleri-design.md](superpowers/specs/2026-12-11-bolum-seviyeleri-design.md).
Özet: her saldırıya 8 seviye + boss (5–10 dk), üstte skor yerine kesikli seviye çizgisi, araya normal oklar,
kaybedince baştan ya da seviyeyle orantılı mavi okla devam; yaklaşım A (ortak motor + saldırı başına tablo).
İlk uygulama yalnızca Ping Pong.

### 40.1 İlerleme
- [x] Tasarım yazıldı; kullanıcı "iyice planlayıp kodu DeepSeek'e ver" dedi (2026-12-11).
- [x] Uygulama planı: [docs/superpowers/plans/2026-12-11-bolum-seviyeleri.md](superpowers/plans/2026-12-11-bolum-seviyeleri.md)
  (9 görev). Claude'un ek kararı: tablosu olmayan saldırılar eski bölümü taklit eden varsayılan tabloyla
  (4 seviye, boss yok) oynar, böylece hepsi oynanabilir/test edilebilir kalır.
- [x] Görev 1–8 uygulandı (DeepSeek, 2026-12-11): `SaldiriAkisi` bölüm kancaları; `BolumTablolari`
  (Ping Pong 8 seviye + 3 aşamalı boss, diğerleri varsayılan 4 seviye); `BolumAkisi` (seviye/boss
  olayları, devam bedeli); `Kayit.bolum_ilerleme` (seviye + boss yenilgisi); `SeviyeCizgisi` ve HUD;
  oyuna bağlama (kaybet/devam/zafer, boss'ta tam kalkan); boss gerilimi (ızgara nabzı, kenar uyarısı,
  ağır çekim + kırılma + ışık patlaması); Bölümler ekranında tek **Oyna**, ilerleme çizgisi ve debug
  **Test: tümü açık** seviye seçicisi.
- [x] Tam test koşusu `TUMU GECTI (435 test)`; `duman_oyun` ve `duman_durum` geçti; `--quit` temiz.
- [x] Tablette deneme (aşağıdaki adımlar). **Not:** Bu oturumda `adb devices` boş döndü; tablet bağlı
  değilse/kilitliyse yükleme yapılmadı, zorlanmadı.

**Tablette nasıl denenir**
1. Tablet USB ile bağlı ve hata ayıklama açıkken:
   - `adb install -r build/theshield-debug.apk`
   - `adb shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1`
   (`adb devices` boşsa tablet bağlantısını kontrol et; zorlama.)
2. Ana menü → **Bölümler** → **Ping-Pong** → **Oyna**. Oyun hemen 1. seviyeden başlar; üstte skor
   kutusu yerine **8 kısa + 1 uzun** kesikli çizgi görünür.
3. Her seviyede önce normal tekli oklar, sonra 3 Ping-Pong saldırısı gelir; seviye bitince çizgide bir
   parça dolar. Seviye başında kısa "Seviye N", boss'ta "Boss" yazısı çıkar.
4. Bilerek öl: bölüm sonu ekranında **Baştan başla** 1. seviyeye döner; **Devam et (N mavi ok)** aynı
   seviyeden başlatır ve N mavi ok harcar. Yeterli mavi ok yoksa devam düğmesi görünmez.
5. Boss'a ulaş: boss başında tam kalkan verilir; 2. aşamada arka plan ızgarası nabız gibi atar;
   3. aşamada ekran kenarları titrer; son dalgada ağır çekim, boss parçasının kırılması ve ışık
   patlamasından sonra **Zafer** ekranı gelir. Boss ilk kez yenilince +5 mavi ok verilir.
6. Duraklat → **Menü** Bölümler sayfasına döner; Android geri tuşu pause/bölüm sonu/Bölümler zincirinde
   beklendiği gibi çalışır.
7. Debug sürümde sayfada **Test: tümü açık** düğmesi vardır: açınca 1–8 + Boss seçicisi görünür.
   Test modunda oynanan bölüm ilerlemeye yazılmaz, boss ödülü vermez.

- [x] Claude kontrolü (2026-12-11): `--quit` hatasız, `TUMU GECTI (435 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`;
  ana oyun kancaları varsayılanda etkisiz, `Engine.time_scale` tüm çıkışlarda 1'e dönüyor.
- [x] Web sürümü yayınlandı (theshield-web, d28b241). Tablete kablosuz hata ayıklamayla yüklendi (2026-12-11).
- [x] Geri bildirim (2026-12-11): "sadece Ping Pong 8 seviye olmuş; 3'ten sonra belirgin, 5'ten sonra illallah;
  çizgiler üstte soldan sağa ince ve uzun olsun".
  - Yedi saldırının hepsi 8 seviye + 3 aşamalı boss (`BolumTablolari`, ortak `ISKELET`; saldırı başına üreticiler).
  - Hız: 0 / 30 / 60 / 110 / 160 sn, 6–8 ana oyunun tavanını aşar (`Zorluk.asiri` 0,35 / 0,65 / 1;
    `VARIS_ASIRI` 0,56, `ARALIK_ASIRI` 0,3). Boss aşamaları 0,5 / 0,8 / 1. Ana oyunda asiri hep 0.
  - Saldırı sayısı 3→6, serbest 6→3 sn; her saldırının kendi zorlaşması (ok sayısı, aralık, yön deseni).
  - Süre: Kıskaç ~4, Yağmur/Girdap/Ping-Pong/Kuşatma ~6–7, Fırtına/Aldatmaca ~9 dk (oyuncusuz benzetim).
  - Kuşatma boss'unda her dalga öncesi ayna hakkı; tablo varken ana oyunun hıza bağlı "haller"i silinir.
  - Seviye çizgisi: üstte soldan duraklat düğmesine kadar ince şerit (`Yerlesim.SEVIYE_CIZGI_KALINLIK`),
    şu anki parça kart kart soldan sağa dolar (`BolumAkisi.seviye_ilerleme`).
  - `TUMU GECTI (439 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`. Sonra tablete (USB) ve web'e yüklendi; commit 97e5cf2.

## 41. Görevler ve başarımlar (2026-12-12)
§39'daki fikir listesinin uygulaması. Tasarım: [specs/2026-12-12-gorevler-design.md](superpowers/specs/2026-12-12-gorevler-design.md),
uygulama planı: [plans/2026-12-12-gorevler.md](superpowers/plans/2026-12-12-gorevler.md) (7 görev, DeepSeek uyguladı).

Özet: hedefler tek bir statik tabloda (`Gorevler.LISTE`, 8 başarım + 21 görev); ilerleme sayaçları ve
toplananlar `Kayit`'ta kalıcı (`[gorevler]` bölümü). Ödül kendiliğinden verilmez; oyuncu Görevler
ekranında **Topla**'ya basınca mavi ok (ya da "Kimmiş Patron?" için "patron" kalkanı) eklenir.
Görevler ana menüde, duraklatmada (en yakın 3) ve oyun bitti ekranında ("Sıradaki") görünür; oyun içinde
2 sn'lik ince bir şerit görev bitince haber verir.

### 41.1 Kararlar
- **Ödüller:** başarımlar (boss'u ilk kez yen) 15–30 mavi ok; skor 2/4/8/15; tam kalkan 3/6/12/25;
  mavi ok 2/5/10/20; Kıskaç ve Kuşatma ölümleri 1/3/6/10; gizli "Talihsiz" (ilk okta öl) 3.
  Yedi boss'un hepsi yenince **Kimmiş Patron?** yalnızca özel **"patron" kalkanı** verir (mavi ok vermez).
- **Ekonomi:** çekirdek 35–60, kalkan 30–50, ok 25–40 mavi ok; bölüm devam bedelleri eskisi gibi (1, 1, 1, 2, 2, 2, 3, 3, 4; kullanıcı: bölümler zaten zor);
  boss'un eski doğrudan +5 ödülü kalktı. Patron kalkanı satılmaz (`fiyat = -1`), yalnızca başarımla açılır.
- **Sayım:** ana oyunda skor, tam kalkan kırılması, mavi ok ve ölümler sayılır; Bölümler'in "Test: tümü açık"
  modunda hiçbir sayaç artmaz (ana oyun bu bayraktan etkilenmez), öğretici gösterilirken sayılmaz.
  Ölüm anında, menüye dönüşte ve uygulama arka plana gidince sayaçlar bir kez diske yazılır.
- **Geçmişe dönük:** rekor ve önceden yenilmiş boss'lar yüklemede tamam sayılır; ödül yine "Topla" ile alınır.
- **Bildirim:** üstte skor kutusunun hemen altında, yatayda arenanın solunda kalacak kadar dar, 2 sn görünür;
  okların koridorlarına girmez, dokunuşu yemez, aynı anda biten görevler sıraya alınır.
- **Patron kalkanı/halkası:** altın gövde, koyu altın kenar, 5 (yay) / 8 (halka) taç dişi, ortada kırmızı taş;
  skin çizimlerinin kendi kimlik renkleri (CLAUDE.md istisnası).

### 41.2 İlerleme
- [x] Görevler ekranı Mağaza gibi parmakla kaydırılır (DikeyKaydirma, fiske + lastik). Kilit simgesi kalktı: ödül
  düğmesi "+N" + çizilmiş mavi ok (`arayuz/odul_rozeti.gd`); toplanabilirse parlak ve basılır, değilse soluk ve
  basılamaz. Duraklatma panelindeki ödüller de aynı rozet. Ölüm ekranı: bitmemiş görev gruplarının şu anki
  kademelerinden rastgele biri, kartta (Sıradaki görev + ad + ödül, açıklama, kademeli çubuk + kalan).
- [x] Görevler ekranı yeniden düzen: Geri sağ altta (Mağaza gibi), sekmeler büyük ve aralı, satırlar iri.
  Duraklatma (dikey): pencere içeriği kadar kısalır, görev paneli altında, ikisi birlikte ortalanır ve skor
  kutusunun altında kalır; sığmazsa son görev satırları gizlenir, "Tüm görevler" hep görünür. Paneldeki çubuklar da kademeli.
- [x] Kademeli görev satırları (kullanıcı isteği): Görevler sekmesinde her grup tek satır (6 satır), çubuk 4 parça;
  sonraki kademenin adı/hedefi öncekisi bitene kadar gizli (`Gorevler.grup_simdiki`). Kademe adları: puan Gelişen
  Refleksler / Gözünü Kırpma / Hacker / Çimlere Dokun; kalkan Çıt! / Kırık Dökük / Yıkım Ekibi / Kalkan Mezarlığı;
  mavi ok İlk Ganimet / Biriktirmeye Değer / Mavi Hazine / DAHA FAZLA!; Kıskaç Sıkıştım / Nefes Alamıyorum /
  Mengene Müdavimi / Şah Mat; Kuşatma Kuşatıldım / Kaçış Yok / Beyaz Bayrak / KUŞATILDIM.
- [x] Claude kontrolü: bölüm devam bedelleri eskisine döndü (DeepSeek yükseltmişti); dikey ana menüde
  butonlar artık küçülmüyor (`KOSE_BOY` 0.105), blok alta yaslı, sığmazsa arenanın alt yarısına taşar
  (`DIKEY_ARENA_TABANI`). 455 test, iki duman geçti; tablette görüldü.
- [x] Görev tablosu ve kalıcı sayaçlar (`scriptler/gorevler.gd`, `autoload/kayit.gd`), çeviriler
  (`ceviri/metinler.csv`: 74 yeni satır, tr + en).
- [x] Oyundaki sayaç kancaları (skor, tam kalkan, mavi ok, ölüm, boss) ve HUD görev şeridi (`hud.gorev_bildirimi`).
- [x] Yeni fiyatlar, devam bedelleri ve patron kalkanı (`KalkanCizim`/`HalkaCizim` "patron" stili, Mağaza
  ekranında "başarımla açılır" notu).
- [x] Görevler ekranı (`arayuz/gorevler_ekrani.gd`) + ana menüde "Görevler" düğmesi ve pembe nokta.
- [x] Duraklatmada bitmeye en yakın 3 görev + "Tüm görevler" düğmesi.
- [x] Oyun bitti ekranında "Sıradaki" satırı; bölüm zaferinde açılan başarımlar.
- [x] Testler: `test_gorevler`, `test_gorevler_ekrani`, `test_kayit`, `test_bitis_ekrani`, `test_halka_cizim`,
  `test_bolum_tablolari`, `test_cekirdek` güncellendi; `duman_durum` ve `duman_oyun` yeni adımlarla geçiyor.
- [x] Tablette deneme (aşağıdaki adımlar). **Not:** Bu oturumda `adb devices` boş döndü; yükleme atlandı.

**Tablette nasıl denenir**
1. Ana menüde **Bölümler/Mağaza**'nın altında **Görevler** düğmesi olmalı; toplanacak ödül varsa sağında
   pembe nokta yanar.
2. Görevler → **Başarımlar** sekmesinde 8 satır (en altta altın vurgulu **Kimmiş Patron? 1/7**),
   **Görevler** sekmesinde 21 satır; kilitli satırlarda kilit ve ödül, bitmişte **Topla** yazar.
   **Topla**'ya bas: mavi ok artar, satır ✓ olur, ödül bir daha alınamaz.
3. Oyun oyna: görev bitince üstte 2 sn "Görev tamamlandı · … · +N" şeridi çıkar (oyunu durdurmaz).
4. Duraklat: sağda/solda **Bu oyunda** paneli en yakın 3 görevi canlı ilerlemeyle gösterir;
   **Tüm görevler** görevler ekranını açar, geri tuşu duraklatmaya döner.
5. Öl: oyun bitti ekranında skorun altında "Sıradaki: … — N kaldı" satırı görünür.
6. Mağaza → Kalkan: **Patron** kartı kilitli, fiyat yerine "Kimmiş Patron? başarımla açılır" yazar;
   basılı tutmak satın almaz. Yedi boss'u yenip ödülü toplayınca kart açılır ve seçilebilir.

- [x] Tam koşu `TUMU GECTI (455 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`, `--quit` hatasız (2026-12-12).
- [x] Claude kontrolü gerekmedi: uygulama DeepSeek tarafından yapıldı, kullanıcı gözden geçirip tablete yükler.

## 42. Yayın ve gelir kararları (2026-12-12)
- Hedef: önce Google Play (25 $ bir kez), kapalı testte oyuncular geri geliyorsa App Store (99 $/yıl, Mac gerekir).
  Şirket gerekmiyor; bireysel hesap. Gelir başlamadan mali müşavire danışılacak (mobil uygulama kazanç istisnası).
- Gelir modeli: yalnızca oyuncunun kendi seçtiği ödüllü reklam, zorunlu reklam YOK.
  - Ölünce videoyla dirilme: ana oyunda oyun başına 1 kez, mavi okla devamın yanında. Bölümler'de yok.
  - Günde 2 video, her biri 2–3 mavi ok (öneri).
  - Tek seferlik "geliştiriciyi destekle" satın alımı (ör. özel skin) — kullanıcı onayladı.
- Zamanlama: AdMob + satın alım altyapısı ilk yayına yakın; 13 yaş altı hedeflenmeyecek; mağaza sayfasında Undertale/Undyne adı yok.

## 43. Mağaza eşyaları ve ayna yalnız Kıskaç'ta (2026-12-12)
> **2026-12-14: Mağaza eşyaları (Eşyalar sekmesi, Mavi Ok Şansı ×2, Kalkan Savurması, oyun başı penceresi) kaldırıldı** (git geçmişinde duruyor; "ayna yalnız Kıskaç'ta" kuralı korunur).

Görevlerle şişen mavi ok ekonomisine harcama yeri. Tasarım:
[specs/2026-12-12-magaza-esyalari-design.md](superpowers/specs/2026-12-12-magaza-esyalari-design.md), uygulama planı:
[plans/2026-12-12-magaza-esyalari.md](superpowers/plans/2026-12-12-magaza-esyalari.md) (6 görev, DeepSeek uyguladı).

Özet: Mağaza'ya 5. sekme **Eşyalar** (skinler gibi basılı tutarak alınır, stok birikir): **Hızlı Başlangıç** (3),
**Mavi Ok Şansı ×2** (5), **Kalkan Savurması** (6 mavi ok). Sahip olunan *başlangıç* eşyaları oyunun ilk 4 saniyesinde
ekranın altında (yatayda çemberin sağında) düğme olarak çıkar; dokunulursa o oyunda etkinleşir (en çok 2 eşya),
dokunulmazsa kaybolur ve stokta kalır. Ayna kalkanı artık yalnızca Kıskaç'ta açılabilir; sol alttaki yetenek ikonları kalktı.

### 43.1 İlerleme
- [x] Ayna yalnız Kıskaç'ta: blok sayacı kalktı (`CifteKalkan.blok_kaydet` yalnız halka sayar), Kıskaç kartı
  `hak_ver()`, Kıskaç bitince (ya da başka saldırıya geçilince) `hak_sil()`; `ayna_sayac`/`AYNA_BLOK`/`KAZANC_AYNA` silindi.
  `oyun.kiskac_aktif()` eklendi (ana oyunda akışın aktif saldırısı, bölümde bölümün kendisi). `YetenekGostergesi`
  (sol alt ikonlar) ve testi silindi; `Yerlesim.hud()` içindeki `"yetenek"` alanı kalktı.
- [x] Eşya verisi (`scriptler/esyalar.gd`): fiyatlar, `LISTE` (sıra = Mağaza ve düğme sırası), azami stok 9,
  oyun başı azami 2, başlangıç penceresi 4 sn, hızlı başlangıç 40. oyun saniyesi, mavi ok çarpanı 2, savurma 1,2 sn.
  Kalıcı stok `Kayit.esya_stok` + `esya_al`/`esya_harca`/`esya_sayisi` (bozuk değer 0 sayılır).
- [x] Mağaza'da **Eşyalar** sekmesi (5. sekme; beş sekme dört ekranda tek satıra sığar): 3 kart `Esyalar.LISTE`
  sırasıyla, kodla çizilmiş ikonlar (`ikon_cizim.gd`: hizli/mavi_sans/savurma), tek satır açıklama (autowrap yok;
  sığmazsa yazı küçülür, yine sığmazsa "…" ile kırpılır), fiyat (sayı + mavi ok) ve sağ üstte stok "x2" (0 ise gizli).
  Satın alma skinlerle aynı basılı tutma yolu; stok doluyken tutma başlamaz ve kart soluk görünür.
- [x] Oyun başı düğmeleri (`arayuz/esya_cubugu.gd`): dikeyde çemberin altında yan yana, yatayda çemberin sağında alt
  alta; düğme en az 0,30·taban en / 0,11·taban boy (hedef 0,34·taban), yazı 0,032·taban; altında kalan süre çubuğu.
  Dokunuş ham okunur ve TÜKETİLİR: kalkan dönmez, çift dokunuş sayılmaz, ayna/savurma açılmaz. Düğmede kısa ad
  (`ESYA_<ID>_KISA`) kullanılır (uzun ad 0,30·taban enine 0,028·taban yazıyla sığmıyordu).
- [x] Başlangıç penceresi: 4 sn ve yalnızca OYUN durumunda işler (duraklatınca durur); ok gelmez, `gecen_sure` artmaz.
  Süre bitince, 2 eşya seçilince ya da seçilebilir eşya kalmayınca kapanır, çubuk gizlenir ve akış kurulur.
  Öğretici açıkken, stok yokken ve bölümlerde/test modunda açılmaz. Duraklatmada çubuk gizlenir, devam edince
  kalan eşyalarla geri gelir.
- [x] Hızlı başlangıç: `gecen_sure = 40` (2. hız kademesi); arena, HUD hız oku ve müzik o kademeye geçer; skor 0'dan başlar;
  akış pencere kapanınca `SaldiriAkisi.serbest_suresi` ile kurulur.
- [x] Mavi ok şansı ×2: `SaldiriAkisi.mavi_carpani`; serbest tekli okta mavi olasılığı iki katı, 15 sn soğuma aynı.
- [x] Kalkan savurması (`scriptler/kalkan_savurmasi.gd`): Kıskaç dışında çift dokunuş, oyun başına 1 kez; kalkan
  yarıçapından doğma çemberine 1,2 sn'de giden 3 yay yolundaki normal okları siler (skor/blok/görev sayılmaz), mavi oku
  toplar. Çizim seçili kalkan stiliyle (`arena_cizim.savurma_*`), sona doğru saydamlaşıp incelir. Ölüm, menü ve
  duraklatma savurmayı durdurur.
- [x] Testler: yeni `test_esyalar`, `test_skinler_ekrani`, `test_esya_cubugu`, `test_kalkan_savurmasi`; güncellenen
  `test_cifte_kalkan`, `test_akis`, `test_yerlesim`, `test_mavi_ok`, `test_kayit`, `test_arayuz_stil`; `duman_durum`
  (5 yeni adım) ve `duman_oyun`; `test_yetenek_gostergesi` silindi.
- [x] Tam koşu `TUMU GECTI (473 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`, `--quit` hatasız (2026-12-12).

**Tablette nasıl denenir**
1. Mağaza → **Eşyalar**: 3 kart (Hızlı Başlangıç, Mavi Ok Şansı ×2, Kalkan Savurması). Kartı basılı tut →
   stok artar ("x2"), bakiye düşer; stok 9'da kart soluk ve tutma başlamaz.
2. Ana menü → **Oyna**: altında (yatayda çemberin sağında) sahip olduğun eşyaların düğmeleri 4 sn çıkar, altında ince
   süre çubuğu. Düğmeye dokun → stoktan 1 düşer, o oyunda etkisi başlar, çubuk kalanlarla güncellenir. Dokunmazsan
   pencere kapanır, stok kalır.
3. **Hızlı Başlangıç**: oyun 2. hız kademesinde başlar (HUD hız oku 2, müzik sertleşir), skor 0'dan sayılır.
4. **Mavi Ok Şansı ×2**: mavi oklar belirgin sık gelir; iki mavi ok arası bekleme yine 15 sn.
5. **Kalkan Savurması**: oyun başında düğmesi çıkmaz (başlangıç eşyası değil); oyunda **çift dokun** → kalkanın baktığı
   yön dışındaki 3 yöne kalkan yayları ilerler ve yollarındaki okları siler (skor artmaz, mavi ok toplanır). Oyun başına
   bir kez; ikinci çift dokunuş bir şey yapmaz, duraklat/devam sonrası da kullanılamaz.
6. **Kıskaç**'ta çift dokunuş yine ayna kalkanını açar; Kıskaç dışında ayna açılmaz (Kalkan Savurması varsa o kullanılır).
   Sol alttaki ayna/halka ikonları yok; halka ve ayna arenada görünüyor.
7. **Bölümler**'de eşya düğmesi, başlangıç penceresi ve savurma yoktur.

## 44. Ödül döngüsü — ilk 5 dakika ve oyun içi tatmin (tasarım, 2026-12-12)

### 44.1 Amaç ve neden
Oyun eğlenceli ama "bir şey eksik" hissi var (kullanıcı). Teşhis: **kötü geçen oyun hiçbir şey
kazandırmıyor.** Tek gelir nadir mavi ok (1. kademede %0,5), en ucuz skin 25 mavi ok, ilk skor görevi
250 blok istiyor. Yeni oyuncu ilk yarım saatte mağazaya yaklaşamıyor. Oyunlardaki iki kural:
- **İlk 5 dakika:** oyuncu eğlenmekle kalmamalı, *ilerlediğini hissetmeli*.
- **İlk hafta:** yarın tekrar açmak için bir sebep olmalı.

İlke (kullanıcı: "ucuz dopamin oyuncuya haz verir"): **hazzı ödülün büyüklüğü değil, sıklığı ve
gürültüsü verir.** Ama ödül hep kazanılmış olmalı (bloklarla dolar, bedava dağıtılmaz).

### 44.2 Kararlar (kullanıcı)
**Paket 1 — ilk 5 dakika**
- **Mavi Ok Çubuğu:** yalnızca **bloklanan oklarla** dolar (süre katkı vermez). Doldurulan kısım oyunlar
  arasında kalır; dolunca +1 mavi ok, çubuk sıfırlanır. İlk çubuklar çok kısa (~20 blok; yeni oyuncu ilk
  oyununda ilk mavi okunu alır), her doluşta uzar, bir yerde sabitlenir (~100). Gerçek mavi ok aynen kalır.
  İkramiyeler: yeni rekor, günün ilk oyunu ×2. Kesin sayılar simülasyonla bulunur.
- **Bitiş ekranı anı:** çubuk tık tık dolar, her tıkta kalkan notası **bir öncekinden tiz** çalar; dolunca
  mavi ok parlayıp kopar, sayaca uçar, "hak" sesi, sayaç zıplar (iyi oyunda art arda). Dolmazsa
  "Sonraki mavi oka N ok"; az kaldıysa parlar. Oyun sırasında çubuk görünmez; ana menüde ince çubuk.
- **Çaylak görevleri:** mevcut görev sistemine (§41) yeni grup; ilk 10–15 dakikada biten 8–10 kısa görev,
  aynı anda 3'ü görünür, biri bitince yenisi gelir; ödüller 1–3 mavi ok. Taslak liste: ilk 10 oku blokla,
  dört yönden blokla, bir oyunda 30 skor, 3 oyun oyna, ilk saldırıyla karşılaş, koruma halkası kazan,
  mağazadan bir şey al, 2. hız kademesine ulaş, tam kalkan kazan, bir oyunda 75 skor, Bölümler'de 1. seviyeyi geç
  (mavi ok yakalama görevi bilinçli olarak yok: 1. kademede şansı %0,5, yeni oyuncuyu bekletirdi).
  (2026-12-12: ayrı sekme kalktı, Görevler'de kademeli; ana oyun ölümünde biten görevler kendiliğinden toplanır).
  (2026-12-12 akşamı: bu karar geri alındı — ölümde hiçbir ödül toplanmaz, biten görevler bitiş ekranının sol
  üstündeki "Görev Tamam" kuyruğunda gösterilir; ödülü oyuncu Görevler'den elle toplar. Bkz. §44.4.)
- **Başlangıç rafı (A + B karışık):** fiyat merdiveni **5** (yeni, sade skinler — ör. klasiklerin renk
  varyasyonları) → **10–15** (mevcut birkaç skin ucuzlar — ör. Alev/Kristal oku, Alev kalkanı) → **25–60**
  (geri kalanı aynen). Ana menüde "Alabileceğin bir şey var" işareti.
- **Satın alma gösterisi:** skin alınınca ekran kararır, skin ortada döner, kendi blok efekti ve sesi bir
  kez oynar, "Takıldı".

**Paket 2 — her oyunun içi**
- **Kıl payı:** son an kurtarışında (§7) çok kısa donma + parlama + "Kıl payı!" yazısı.
- **Seri nabzı:** art arda bloklarda her 25'te skor kutusu kısa nabız atar.
- **Hızlı tekrar:** bitiş ekranında Tekrar tuşu ölümden hemen sonra basılabilir; sinematik arkada sürer.
- **Önceki kademeden başla:** ana oyunda ölünce bitiş ekranında ek tuş; öldüğün hız kademesinin bir
  öncekinin başından başlatır (ör. 3. kademede öldün → 2. kademenin başı). **Skor 0'dan**, rekora
  sayılır (kolay bloklar kaçtığı için avantaj sağlamaz). 1. veya 2. kademede ölünce tuş yok (normal Tekrar ile aynı).
  **Not:** §43'teki Hızlı Başlangıç eşyası (3 mavi ok, 2. kademeden başlar) buna benziyor; Paket 2 planlanırken
  ikisinin ilişkisi kullanıcıyla netleşecek.
- **Font seçimi (2026-12-13):** şu an her yerde Archivo Black (kalın ama neon havasına göre düz/ağır).
  OFL adaylar: **Russo One** (köşeli arcade; başlık/skor), **Chakra Petch** (bilim kurgu; başlık+metin),
  **Exo 2** (fütüristik, çok kalınlık), **Lilita One** (yuvarlak, sevimli). Claude'un önerisi: Russo One (başlık
  ve sayılar) + Chakra Petch (görev adları, sözler, düğmeler). Önce indirme izni → "OYUN BİTTİ / Yeni rekor! /
  128 / Gelişen Refleksler" karşılaştırma görseli → kullanıcı seçer; Türkçe harfler (İ, ş, ğ) denetlenir.
  Font değişince sığdırma testleri (görev kutuları, bitiş ekranı, eşya düğmeleri) yeniden koşulur.
- **Bitiş ekranı tablet düzeni (isteğe bağlı, düşük öncelik):** dikey tablette her şey ortada yığılı; telefon
  öncelikli olduğu için ertelendi.

**Paket 3 — ilk hafta (yayına hazırlık aşamasında)**
- Günlük 3 kolay görev + 7 günlük seri takvimi (7. gün özel skin); günlük 2 ödüllü videoyla (§42) aynı yerde.
  "Görevlerin yenilendi" yerel bildirimi yayına yakın düşünülür.

### 44.3 Hedefler olmayanlar, anti-hedefler
- Rastgele sandık / loot box yok (mağaza kuralları ve §42'deki "tuzak yok" çizgisi).
- İyi oyuncu tek oyunda servet kazanmamalı; ödüllü video (2–3 ok) değerini korumalı.
- Devam bedelinin katlanması (1 → 2 → 4…) ve gerçek mavi okun nadirliği değişmez.
- Oyun sırasında okları kapatan veya dikkati dağıtan büyük yazılar yok.

### 44.4 İlerleme
- [x] Tasarım konuşuldu, kararlar yazıldı (2026-12-12).
- [x] Paket 1 uygulama planı: [plans/2026-12-12-odul-dongusu.md](superpowers/plans/2026-12-12-odul-dongusu.md)
  (7 görev; DeepSeek istemi: `plans/deepseek-prompt-odul-dongusu.md`). Sayılar simülasyonla: çubuk 20 → +5 → 100,
  rekor +10, günün ilki ×2; çaylak görevleri toplam 22 mavi ok. Tahmin: yeni oyuncu ~1,5 dk'da 5 ok (ilk ucuz skin),
  ~7–8 dk'da 25 ok; iyi oyuncu tavanda oyun başına birkaç ok.
- [x] Paket 1 uygulama (DeepSeek, 2026-12-12): `Odul` (20→+5→100, rekor +10, günün ilki ×2, `[cubuk]` kalıcı),
  bitiş ekranında tık tık dolan çubuk + uçan mavi ok + çaylak satırları (`arayuz/odul_cubugu.gd`), 10 çaylak görevi
  (`CAYLAK_*`, aynı anda 3'ü görünür; ölümde kendiliğinden toplanır), başlangıç rafı (İnci/Tel/İğne 5; Alev oku 10,
  Kristal oku 12, Alev kalkanı 12, Kalp çekirdeği 15), mağaza noktası ve satın alma gösterisi
  (`arayuz/satin_alma_gosterisi.gd`). Çaylak ödüllerinin tablo toplamı 21 mavi ok (planda "22" yazıyordu; satır
  değerleri uygulandı). `TUMU GECTI (523 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (2026-12-12).
- [x] Claude kontrolü → tablette deneme. **Not:** Bu oturumda `adb devices` boş döndü; yükleme atlandı
  (APK `build/theshield-debug.apk` hazır).
- [x] Claude kontrolü (2026-12-12): çaylak görevleri Görevler sekmesinde kademeli satır oldu (ayrı sekme kalktı;
  32 yeni kademe, grup anahtarı `skor_kolay`; eski `CAYLAK_*` toplananları yeni ilk kademelere taşınır). Ana oyun
  ölümünde biten **tüm** görevler kendiliğinden toplanır (başarımlar hariç). Ölçüm: `saldiri_cesit` (görülen farklı
  saldırı), `halka_kazan` artık toplam, `bolum_seviye` geçilen seviye sayısı. Ödül çubuğu 4'ten fazla ödülde tek
  özet satırı yazar (`GOREV_ODULLERI`). `TUMU GECTI (526 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (2026-12-12).
- [x] Bitiş ekranı sadeleşti (2026-12-12, plan `plans/2026-12-12-bitis-ekrani-sade.md`): **sıradaki görev kartı
  kalktı**, sol üstte **Görev Tamam** kuyruğu (`arayuz/gorev_kuyrugu.gd`), mavi ok çubuğu **büyük yatay mavi ok**
  (`MaviOkCizim.yatay_ok_ciz`, "9/35" sayacı), rekor "Rekor" kelimesi yerine kupa ikonu + sayı, söz vurgu renginde ve
  1,4 katı. Ödüller yine Görevler'den **elle** toplanır (uçan mavi oklar + bakiye hapı, `arayuz/toplama_gosterisi.gd`);
  ölümde hiçbir ödül kendiliğinden toplanmaz, biten görevler yalnız kuyrukta gösterilir.
  `TUMU GECTI (532 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI` (2026-12-12).
- [x] Claude kontrolü → tablette deneme (2026-12-12 akşamı; yatay ve dikey ekran görüntüleriyle denetlendi).
- [x] APK derlemesi ve tablette deneme — **kullanıcıya bırakıldı** (bu oturumda APK derlenmedi).
- [x] Paket 2: plan → uygulama → tablette deneme.
- [x] Paket 3 → §48 G'ye taşındı.

**Tablette nasıl denenir**
1. Ayarlar'dan rekoru sıfırlamak yetmez; temiz deneme için uygulama verisini sil (ya da `ayarlar.cfg`'yi kaldır).
2. İlk oyunu oyna, ~20 blokta öl: bitiş ekranında büyük yatay mavi ok tık tık yükselen notalarla dolar, sağındaki
   sayaç artar, dolunca mavi ok uçup alttaki stok sayacına girer; "Günün ilk oyunu ×2" rozeti okun üstünde durur.
   Ölümde biten görevler sol üstteki **Görev Tamam** kuyruğunda sırayla belirir (ödül toplanmaz; Görevler'den
   elle alınır). Boş yere dokununca animasyon atlar; Tekrar her an basılabilir.
3. 2–3 oyun sonra ana menüde Mağaza noktası yanar; Mağaza'da 5'lik İnci/Tel/İğne'den birini basılı tutarak al:
   gösteri oynar, "Takıldı". Görevler ekranında yalnız iki sekme vardır (Başarımlar / Görevler); Görevler
   sekmesinde çaylak görevleri en üstte kademeli satırlar olarak durur.
4. Oyun sırasında görev bitince üstte "Görev tamamlandı" şeridi çıkar.

## 45. Çekirdek müzikleri yenileme ve İnci düzeltmeleri (fikir, 2026-12-12)

- **Neden (kullanıcının arkadaşları):** müziklerin hepsi chill; her çekirdeğin müziği farklı karakterde olmalı
  (agresif, bilim kurgu, retro, doğu…), ama bugünkü sadelikte (blokta nota + arka müzik + hız kademesiyle sertleşme).
- Müzik zaten çekirdekten seçiliyor (`sesler/cekirdek/<çekirdek>/arka_1..4.ogg`); çekirdek müzikleri yeniden üretilecek.
  Önce web'de dinlenebilir örnekler (stil başına 2), kullanıcı seçince çekirdeklere eşlenip `araclar/ses_uret.py` ile üretilir.
- **İnci'nin kendi müziği yok** (şu an `SES_KAYNAGI` ile Kristal'inkini kullanıyor) → İnci'ye kendi müziği yapılacak.
- **İnci'nin ölüm animasyonu:** ortadan çatlama değil **kararma** olacak (inci sönüp kararır; geri sarınca aydınlanır).
  (`cekirdek_cizim.gd` İnci ölümü/tamiri.)
- **Kural (kullanıcı, web denemesi):** arka müzikte okun kalkana çarpma sesine benzeyen kısa, tınlayan notalar
  (tel/çan arpejleri) olmaz; arka müzik pad, bas, davul ve uzun tınılardan kurulur. Tüm müzikler La minörde
  (okların sabit melodisiyle uyum). Ok sesleri müzikten bağımsız, oktan gelir.
- Web denemesi: https://claude.ai/artifact/DLQmbnuwasHQL5Z85DvHCe (`docs/muzik-deneme/index.html`). Elenen: Boss Odası, Fısıltı.
  Beğenilen: Sinyal.
- **Oyunda deneme (2026-12-12, geri alınabilir):** web motoruyla üretilip `sesler/cekirdek/<çekirdek>/arka_1..4.ogg`'ye yazıldı:
  Kristal=Yörünge, İnci=Chill (kendi klasörü `sesler/cekirdek/inci/`), Kalp=Gece Otoyolu, Alev=Demir, Reaktör=Sinyal,
  Nova=Kalkan Duvarı, Hilal=Kum Fırtınası. Kademeler aynı tempoda, hizalı; uzunluk tempoya göre 13–23 sn (test 8–32 sn ve eşit uzunluk ister).
  `Ses.cekirdek_arka_yolu`: kendi klasörü olan çekirdek onu kullanır. **Geri alma:** `git checkout -- sesler/cekirdek` +
  `sesler/cekirdek/inci/` klasörünü sil (İnci yine Kristal'inkine düşer). Üretim: scratchpad `muzik/render.html` + `cevir.py`.
- [x] Kalan işler (stil–çekirdek eşlemesi, İnci kararma) → §48 E'ye taşındı.
- [x] **Yeni çekirdek müzikleri (2026-12-15):** İnci, Prizma, Gözcü, Karadelik'e ikişer, Alev Özü'ne (Demir yerine) iki aday.
  Deneme sayfası `docs/muzik-deneme/cekirdekler.html` (https://claude.ai/artifact/NtEurfq5ZYbv4UJYxtrT2z):
  İnci = Derin Mercan / Kıyı Lo-fi · Prizma = Kırılma / Spektrum · Gözcü = Nöbet / Kara Kule ·
  Karadelik = Olay Ufku / Çekim · Alev = Kor Dansı / Volkan. Kullanıcı seçince `sesler/cekirdek/<ad>/arka_1..4.ogg`
  üretilip Prizma/Gözcü/Karadelik `SES_KAYNAGI` eşlemesinden çıkar.
  Seçilen: İnci = Kıyı Lo-fi, Prizma = Spektrum, Gözcü = Kara Kule. Karadelik = Çekim ama fazla gürültülü →
  "Çekim (yumuşak)" denemede. Alev: ilk ikisi fazla keskin; akıcı, rock'u anımsatan yeni adaylar Ateş Yolu / Kor Baladı.
  **Son:** Karadelik = Çekim (yumuşak), Alev = Ateş Yolu. 5 çekirdeğin `arka_1..4.ogg`'si üretildi (web motoru
  çevrimdışı render, kademeler aynı tempoda; düzey kalp/alev/reaktör arka_2 RMS'ine eşit). `SES_KAYNAGI` yalnız vuruş
  ses dünyası (fiziksel/neon) için kaldı; müzik kendi klasöründen gelir. `TUMU GECTI (607 test)`, APK tablette.

## 46. Cila turu ve Kalkan Savurması dolum yeteneği (2026-12-13)
> **2026-12-14: Kalkan Savurması dolum yeteneği ve düğmesi eşyalarla birlikte kaldırıldı** (diğer cila düzeltmeleri korunur).

Tablet denemesinden gelen istekler; plan [plans/2026-12-13-cila-ve-savurma.md](superpowers/plans/2026-12-13-cila-ve-savurma.md)
(DeepSeek kredisi bittiği için Claude uyguladı).

### 46.1 İlerleme
- [x] Alev müziği sessizdi: Demir stilinin bozucu (distortion) bası büyük DC kayması üretiyordu. Bozucudan sonra
  30 Hz yüksek geçiren eklendi (web deneme sayfası + render), alev arka_1..4 yeniden üretildi.
- [x] Uzun mavi okun kuyruğu: iki çizgi yerine iki çift geriye yatık dolu tüy kanadı + damar + yuvarlak gez
  (`MaviOkCizim.kuyruk_cokgenleri`); dolum 0'da soluk.
- [x] Bitiş ekranı Görev Tamam kutuları küçüldü (en 0,36 → 0,30 kısa kenar, yazılar orantılı). Ortak
  `GorevKuyrugu.sigdir`: sığmayan yazı en çok %65'e küçülür, yine sığmazsa "…" ile kırpılır.
- [x] Oyun içi görev bildirimi: tek satır şerit yerine bitiş kutusunun küçüğü (aynı zemin `GorevKuyrugu.kutu_stili`,
  tik ikonu, "Görev Tamam"/"Başarım Açıldı" başlığı, görev adı, sağda "+N" + mavi ok); yazılar sığdırılır.
- [x] Toplama sesleri: ayrı ödül ailesi `sesler/arayuz/topla_*.ogg` (`araclar/topla_sesleri.py`; ses_uret.py'den
  bağımsız). Basınca pop + vuuş, varışlarda La minör pentatonik yükselen çan (A5…D7), son varışta La majör akor.
- [x] Eşya adı "2x Mavi Ok" (kısa "2x Mavi").
- [x] Kalkan Savurması artık dolum yeteneği: stokta varsa sol altta yuvarlak düğme (`SavurmaDugmesi`, dolum halkası,
  doluyken nabız). Koşu dolu başlar; koşudaki ilk kullanım stoktan 1 düşer, sonra her `Esyalar.SAVURMA_DOLUM` = 100
  blokta yeniden dolar ve bedava kullanılır. Çift dokunuş artık savurmaz (yalnız Kıskaç'ta ayna). Kıskaç'ta, bölümde,
  öğreticide ve test modunda kullanılamaz; devam dolumu korur. Oyun başı 2 eşya sınırına ilk kullanımda sayılır.
- [x] Satın alma gösterisinde kalkan dönüş tıkları kaldırıldı (dönüş görüntüsü kaldı).
- [x] İlk oyunda (eski rekor 0) puan alınca bitiş başlığı "Yeni rekor!" (müzik/söz seçimi aynı kaldı).
- [x] Bitiş ekranı: başlık sığdırmada öncelikli (en az %80); yer varsa yazılar %20'ye kadar büyür, yığın boş
  alanda ortanın biraz üstüne çıkar (alt hizalı değil). Yazı neonu tek ince haleye indi (28 kopya bulanıktı).
- [x] Oyun içi görev kutusu içeriği kadar geniş (en az 0,30 kısa kenar).
- [x] Web sürümü güncellendi (2026-12-13).
- [x] Tam koşu `TUMU GECTI (543 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

## 47. Paket 2 — oyun içi: seri sayacı, kıl payı, ölüm ekranı (2026-12-13)
§44'teki Paket 2 kullanıcıyla yeniden konuşuldu; kararlar:
- **Seri sayacı (sağ üst, skor satırında duraklat tuşunun solu):** skoru katlamaz; kaçırmadan bloklanan
  okları sayar, her 10'da bir basamak: **10x, 20x, 30x…** Yalnız ana oyunda, **2. hız kademesinden** itibaren
  sayar. BLOK ve KARSI_BLOK +1; savurmanın sildiği oklar sayılmaz; mavi ok toplamak kaçırma değildir.
  Basamak atlayınca sayaç yukarıdan "bam" diye düşer, kalp gibi atar, parıldar. **Koruma halkası kırılınca
  (ok kaçınca) sıfırlanır:** harfler aşağı düşerken saydamlaşır, parıltılar söner. Devam edilince de sıfırlanır.
  Renk temadan gelir: her temanın kendi seri rengi (`seri` anahtarı; 4 temada 4 seçenek).
  Basamak, sayı 10'un katını *geçince* atlar (kıl payı 9'dan 11'e sıçratabilir). Seri görevleri sonra.
  §44'teki "seri nabzı" bunun yerine geçti.
- **Kıl payı:** gerçek son an kurtarışı: ok kalkan yarıçapının içine girdiği karede kalkan başka yöne
  bakıyordu (DEVAM), sonra kalkan dönünce BLOK oldu **ve** ok kalbe çok yaklaşmıştı. Kısa donma + parlama,
  "Kıl payı!" yazısı sayacın üstüne aynı düşüş animasyonuyla çarpar; o ok seriye **+2** sayar. Bekleme süresi
  var (Kuşatma'da art arda kıl payında her seferinde çıkmaz); bekleme sırasında +2 de yok (sayaç görünmeden
  sıçramasın). Eşikler tek yerde, tablette ince ayar.
- **Ölüm ekranı:** ek tuş yok.
  - **Tekrar** ana oyunda öldüğün kademenin bir öncesinden başlatır, skor 0'dan, rekora sayılır:
    4. kademede "Tekrar · 3. kademe", 3. kademede "Tekrar · 2. kademe", 1–2. kademede "Tekrar".
    Duraklat ekranındaki Tekrar ve bölümler baştan başlar.
  - **Hızlı tekrar:** Tekrar ölümden hemen sonra basılabilir; sinematik kesilir.
  - **Mavi Devam** (mavi okla ödenen) tuşunun çevresinde ince halka: üst ortadan azalır, yeşilden kırmızıya
    döner (5 sn); bitince tuş söner. Ücretsiz "İzin Vermiyorum" devamında halka yok.
- **Hızlı Başlangıç eşyası kalktı** (Tekrar'ın kademe dönüşüyle çakışıyordu). Kayıtta kalan stok kullanılmaz.
- **Font:** Russo One / Chakra Petch karşılaştırma görseli → kullanıcı seçer.
- **İleride:** yetenekler oyun öncesi seçilir (en çok 2), sağ altta (sol el ayarıyla sola) düğme; alt şerit
  onlara ayrılır. Ayrıca konuşulacak.

### 47.1 İlerleme
- [x] Hızlı Başlangıç eşyası kaldırıldı (`Esyalar.LISTE` 2 eşya; ikon ve çeviriler silindi).
- [x] Seri sayacı: `SeriSayaci` (mantık, `scriptler/seri_sayaci.gd`) + `SeriGostergesi` (`arayuz/`), yeri
  `Yerlesim.hud()["seri"]`; tema anahtarı `seri`.
- [x] Kıl payı: `Ok.son_an` + `Carpisma.kil_payi_mi` (oran 0,5; bekleme 5 sn; donma 0,08 sn),
  `Efektler.kil_payi` halka/kıvılcım. Ses yok (tablette bakılacak).
- [x] Ölüm ekranı: `_bitis_tekrar` + `tekrar_kademesi()`; bitiş ekranı 0,3 sn'de açılır (müzik ve ağır atış
  eski zamanda); mavi Devam halkası 5 sn, renkler tema kademe renkleri (`siradaki_ok_1..4`).
- [x] Tam koşu `TUMU GECTI (555 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Tablet geri bildirimi (2026-12-13): "10x" çarpan gibi okunuyordu → küçük "SERİ" başlığı + büyük sayı.
  Sayaç duraklatın altına indi (`SERI_EN` 0,3 × `SERI_BOY` 0,17), sürekli kalp atışı (seri büyüdükçe hızlanır),
  nefes alan hale, yükselen ışıltılar; basamakta şok halkası + sarsıntı + 28 kıvılcım. Ölüm ekranında uzun
  Tekrar yazısı satırı sağa itiyordu → tuş enleri yazıya göre paylaşılır; sönen mavi Devam'ın "disabled"
  stili soluk mavi (tamamen saydam oluyordu). Görüntü aracı: `araclar/olum_goruntu.gd`.
- [x] Tablet geri bildirimi 2 (2026-12-13): rekor sayısı ve söz satırına ortam parıltısı; seri basamağında
  `topla_N` (her basamak tizleşir) + `topla_patla`, kıl payında `topla_son` sesi. Dikey ölüm ekranında uzun
  Tekrar satırı tüm bloğu sağa taşıyordu → blok yazılar kadar genişleyip ortalanır. Sayaç eğik (çapraz),
  ortaya doğru (`SERI_YATAY` 0,3), renk basamakla ısınır (tema `seri_1..4`). Kıl payı yazısı sayacın
  simetriğine (sola) düşer; eşik 0,75'e açıldı, bekleme kalktı (her kıl payı +2).
- [x] Tablet/telefon geri bildirimi 3 (2026-12-13): kademe Tekrar'ı kalktı (Tekrar hep baştan). Ölüm ekranı:
  yazı arkası kopya haleler kalktı (webde bulanıktı), skor ortada + altında küçük kupa/rekor, mavi ok bakiyesi
  en üstte ortada kapsülde, ödül çubuğu düğmelerin hemen üstünde (yatayda düğmeler ekranın altına iner).
  Ölüm ekranında görev kuyruğu yok (bölüm zaferi başarımları kalır); oyun içi görev kutusu büyüdü, o an
  kıl payı gelirse yazı kutunun altına düşer.
- [x] Font seçimi.
- [x] Tablette deneme → §48.2.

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
- [ ] D yetenekler: tasarım (K) → kod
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

## 49. Rush E modu — özel dal `rush-e` (2026-12-13)

> **2026-12-13: TheShield'den çıkarıldı.** Kod, araçlar, şarkı verisi (`rush_e/`) ve MIDI'ler
> `C:\Users\tunak\BeatShield\rush_e_tasinan\` klasörüne kopyalandı; oyuna bağlantı noktaları
> `BAGLANTILAR.txt`'de. Ayarlardaki BeatShield beta anahtarı ve menü düğmesi kaldırıldı. (Not: `rush_e/`
> klasörü export filtresinde dışlanmadığı için APK'ya giriyordu; artık yok.)
Yalnız kullanıcıya özel; `main`'e birleşmez, yayına girmez. Tasarım: `docs/superpowers/specs/2026-12-13-rush-e-modu-design.md`,
plan: `docs/superpowers/plans/2026-12-13-rush-e-modu.md`.
- [x] Üretim hattı (gitignore'daki `rush_e/` + `rush_e_real.mid`): `python araclar/rush_e_harita.py rush_e_real.mid rush_e/harita.json`,
  sonra `python araclar/rush_e_ses.py` (eşlik, hayalet melodi, perde başına piyano notası, `dinle.wav`). Python testleri:
  `cd araclar && python -m unittest test_rush_e_midi test_rush_e_harita test_rush_e_ses`.
- [x] Oyun: `RushE` (sabitler), `RushEAkisi` (bölüm akışı arayüzü), `RushECalar` (şarkı saati + notalar); ok `nota` taşır,
  `_blok_say(..., nota)` o perdeyi çalar. Bölüm yolu kullanılır (`bolum_adi = "RUSH_E"`): skor/rekor/görev yok. Menüde "Rush E"
  düğmesi (yalnız `rush_e/` üretilmişse). Bir ok kaçarsa ölüm.
- [x] Testler: `test_rush_e_akisi`, `test_rush_e_calar`, `duman_durum` Rush E senaryosu; tam koşu 566 test geçti.
- [ ] Tablette denenecek: ok varışı ile nota hissi (gecikme), zorluk (tek ok kaçınca ölüm), piyano tınısı, menü düğmesi yerleşimi (yatay).
  Ayar: `scriptler/rush_e.gd` (`VARIS_SURESI`, aralıklar); değişince haritayı yeniden üret.

## 50. Tatmin paketi — seri şarkıyı kurar (2026-12-13)

Tanı: seri sayacı ve kıl payı köşede kalıyor ve kendi sesleri yok (görev "topla" seslerini
kullanıyorlar). Müzik seriyle büyümüyor, arka tını çok kısık. Karar: seri 10/25/50'de bas, armoni ve
nakarat katmanları eklenir; arena arkasında seriyle büyüyen dairesel halkalar olur (önizlemede beğenildi);
seri kırılınca kaset durması sesi gelir ve halkalar çöker. Bütün yeni sesler tek bir "kalkan motifi"nden
türer; oyunun ses kimliği bu motif olur. Ok skinleri melodinin solo enstrümanı olarak kalır.
Ayrıntılı uygulama planı: `docs/superpowers/plans/2026-12-13-tatmin-paketi.md` (Gemini uyguladı).

### 50.1 Mimari ve sabitlerin yerleri
- **Seri katmanı (`scriptler/seri_sayaci.gd`):** `KATMAN_ESIKLERI = [10, 25, 50]`, `katman_bul()`, `katman()`.
  0 = çıplak melodi, 1 = bas, 2 = armoni, 3 = nakarat (`MELODI_B`) + parıltı. Bölüm ve Rush E'de kapalı.
- **Kalkan motifi ve müzik (`scriptler/muzik.gd`):** `KALKAN_MOTIFI = [64, 69, 71, 72]` (Mi–La–Si–Do),
  `MELODI_B` (katman 3 nakaratı, `_nota` sayacını `MELODI` ile paylaşır), `LA_MINOR` (57..79),
  `BAS_KOKLERI = {"am": 45, "f": 41, "c": 48, "g": 43}`, `armoni_notasi()`, `bas_notasi()`.
- **Ses dosyaları (`araclar/katman_sesleri.py` → `sesler/katman/`):** 15 `.ogg` (`bas_45/41/48/43`,
  `parilti`, `kirilma`, `katman_1..3`, `seri_basamak_1..5`, `kil_payi`). `MELODI_B` ve armoni için eksik
  7 MIDI notası (`65, 71, 72, 74, 76, 77, 79`) `araclar/ok_sesleri.py` ve `araclar/ses_uret.py --eksik-notalar`
  ile `neon` ve 11 özel ok skinine tamamlandı (eski `.ogg`'lere dokunulmadı). Ölçüm aracı: `araclar/ses_olc.py`.
- **Arka halkalar ve blok dalgaları (`scriptler/izgara_arka_plan.gd`):** `HALKA_*`, `DALGA_*`, `COKUS_SURESI`,
  `canli`, `katman`, `ayarla()`, `dalga_baslat()`, `cokus_baslat()`. Menüde kapalı (`canli = false`).
- **Pad kazancı ve ses katmanları (`autoload/ses.gd`):** `ARKA_KAZANC_DB = 6.0`,
  `CEKIRDEK_ARKA_DUZELTME_DB = {"kalp": 9.0}`, Master bus'a `AudioEffectHardLimiter` (`-1.0 dB`),
  `NOTA_HAVUZU = 24`, `BAS_DB = -3.0`, `ARMONI_DB = -7.0`, `PARILTI_DB = -6.0`,
  `KIRILMA_SUSMA_DB = -12.0` (`0.8 sn`), `KIL_PAYI_SUSMA_DB = -10.0` (`0.51 sn`).
- **Kıl payı ve titreşim (`scriptler/carpisma.gd`, `scriptler/kalkan.gd`, `scriptler/efektler.gd`, `scriptler/oyun.gd`):**
  `KIL_PAYI_DONMA = 0.06`, `KIL_PAYI_YAVAS = 0.25`, `KIL_PAYI_YAVAS_SURE = 0.45` (`_zaman_olcegi`, `Engine.time_scale`
  kullanılmaz); 1.6× halka (`0.55 sn`), 28 kıvılcım, `0.35 sn` kenar vinyeti, çekirdek üstü `0.5 sn` küçük
  `"Kıl payı!"`, renkli kalkan parlaması (`kil_parla()`, `0.3 sn`). `Kayit.titresim` (varsayılan açık, Ayarlar →
  Titreşim, `TITRESIM` TR+EN, `export_presets.cfg` `permissions/vibrate=true`): kıl payı `35 ms`, seri basamağı `20 ms`.
- **Seri sayacı (`arayuz/seri_gostergesi.gd`, `arayuz/hud.gd`):** `ilerleme_goster()` ile `sayi % 10` dolum yayı
  (ilk 10'dan önce de görünür), basamakta merkez dalgası (`1.6`, katman eşiğinde `2.5`) + kalkan parlaması +
  katman eşiğinde `2×` şok halkası, kendi sesi (`seri_basamak_<n>.ogg`, katman eşiğinde `katman_<k>.ogg` ile
  çakışmaz), sıfırlanmada `uyari` parlaması.

### 50.2 İlerleme
- [x] Tatmin paketi (A Arka halkalar + blok dalgası · B Pad kazancı + kalp +9 dB + sınırlayıcı · C Ses katmanları + kırılma · D Kıl payı + titreşim ayarı · E Seri sayacı) — **Gemini uyguladı** (2026-12-13); `TUMU GECTI (589 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- 2026-12-13 (Claude): Ölüm ekranı sözü telefonda 2 satıra sığmayıp kesiliyordu → `SOZ_BUYUTME` 2,1 → 1,6 ve
  söz boyu genişliğe göre sınırlanıyor (`_soz_en_buyuk_boy`; test `test_soz_telefonda_ekrana_sigar`).
  Kıskaç hep 1. ya da 2. saldırıydı (başta havuzda yalnız Yağmur + Kıskaç) → Kıskaç `giris` 0 → 30 sn,
  Fırtına 25 → 8 sn: ilk saldırı Yağmur/Fırtına rastgele.
- [x] Öğretici yenileme (2026-12-14, plan: docs/superpowers/plans/2026-12-14-ogretici-yenileme.md) — Adım 1 (tek düzen kart üstte, alt düğme altta, ÖĞRETİCİ/DENE/İZLE etiketi, n/N sayacı, ilerleme çizgisi, görev şeridi) **Gemini uyguladı**; Adım 2 cila Claude: yön işareti pop, sayaç pop, 4/4 olunca şerit kalkan rengi + çizilmiş ✓, adım değişiminde yükselen nota (`Ses.cubuk_tiki`). `TUMU GECTI (579 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Seri sayacı ve Kıl Payı yenilemesi (2026-12-14, tasarım: `docs/superpowers/specs/2026-12-14-seri-kilpayi-yenileme-design.md`, plan: `docs/superpowers/plans/2026-12-14-seri-kilpayi-yenileme.md`) — **Gemini uyguladı**: sürekli `SERİ` etiketi ve dolum dairesi kalktı; ilk 10'da tek başına `"SERİ!" → 10` girişi; her blokta kısa parlama ve nabız; hafif eğimli düşüş (`±7°/±5°`); telefon dikey öncelikli yeni Seri konumu (çemberin üst-sağında biraz aşağı-sola), Kıl Payı sol üstte; her 50'de bir ısınan 8 renkli skala (`seri_1..seri_8`, tüm temalarda) ve artan parlama (`1.0× → 2.05×`). `TUMU GECTI (583 test)`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 1 — Ölüm ekranı söz boyutlandırması (2026-12-14, plan: `docs/superpowers/plans/antigravity-adim1-olum-yazisi.md`) — `SOZ_BUYUTME` `1.6 → 1.3`, `_soz_en_buyuk_boy()` tahmin yerine `TextParagraph` ile gerçek kelime kaydırma + kenar payı ölçümü ve ikili arama yapıyor (`SOZ_EN_KUCUK_BOY = 12`); `test_bitis_ekrani.gd` uzun TR/EN sözlerle 360 px telefon ve tablet ekranlarında doğrulandı. `TUMU GECTI (584 test)`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 2 (Madde 4) — 500. sn sonrası rastgele saldırı halleri (2026-12-14, plan: `docs/superpowers/plans/antigravity-adim2-rastgele-saldirilar.md`) — `Saldiri.varyant()` + `cesitli_den: 500.0` ile her gelişte yeniden üretilen Ping-Pong (4 kenar + duyuru/ses uyumlu), Girdap (tek yönlü `"sag"` + rastgele adım sayısı/tempo; yön değiştiren `"karisik"`/`"zikzak"` kullanılmadı) ve Aldatmaca (rastgele tur/hızlı ok sayısı/yavaş hızı ve taraflar); bölüm modu `saldiri_tanimi()` içinde yalıtıldı. `TUMU GECTI (588 test)`, `DUMAN GECTI`.
- [x] Uzun oyun Adım 3 — Mağaza eşyalarının kaldırılması (2026-12-14, plan: `docs/superpowers/plans/antigravity-adim3-esya-kaldirma.md`) — `Esyalar`, `KalkanSavurmasi`, `EsyaCubugu`, `SavurmaDugmesi` ve testleri silindi; Mağaza 4 sekmeye döndü (skinler/temalar ve mavi ok bakiyesi korundu); eski kayıt dosyasındaki `[esyalar]` bölümü sessizce yok sayılıyor (`test_eski_kayitta_esya_bolumu_yok_sayilir`). `TUMU GECTI (570 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 4 (Madde 6) — Süreye bağlı ızgara kademeleri (2026-12-14, plan: `docs/superpowers/plans/antigravity-adim4-izgara.md`) — `IzgaraArkaPlan.sure_kademesi()` ile ayrı kademe hesabı (100+: hafif dalgalanma, 250+: yavaş nabız, 500+: nadir yavaş hücre bloğu kayması, 1000+: `"izgara" ↔ "vurgu"` yavaş renk kayması); kalkan içi koruma maskesi, ≥2 sn yumuşak geçişler, `IZGARA_KADEMELERI_ACIK` / `IZGARA_ETKI_GUCU` ile tek yerden kapatılabilir/geri alınabilir; yalnızca sonsuz modda etkin. `TUMU GECTI (574 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 5 — Izgara performans optimizasyonu (2026-12-14, plan: `docs/superpowers/plans/antigravity-adim5-izgara-optimizasyon.md`) — görünüş değişmeden `GradientTexture2D` önbelleklendi (her kare GPU yüklemesi kalktı), tüm düz/dalgalı/kayma çizgileri önceden ayrılmış `PackedVector2Array` ile tek `draw_multiline` çağrısında toplandı (62–75 → 4 çağrı), kalkan içi kare mesafe ön-kontrolü + tek `sqrt` eklendi, yavaş kademelerde yeniden çizim ~24 Hz ile sınırlandı (kare başı `_draw` süresi 3.0–3.5× düştü). `TUMU GECTI (574 test)`, `DUMAN GECTI`.
- [x] Uzun oyun Adım 6 (Madde 2 / 5a) — Bumerang okunun yaşam döngüsü (2026-12-15, plan: `docs/superpowers/plans/antigravity-adim6-bumerang-a-ok-dongusu.md`) — `Bumerang` sabitleri (`SEKME_ORANI`, `DONUS_GECIKMESI`, `SEKME_PAYI`, `DONUS_SURE_CARPANI`, `ikinci_varis_suresi`), `Ok` durum makinesi (`RUZGARLI → SEKIYOR → BEKLIYOR → DONUYOR`), kare hızından bağımsız sekme+bekleme toplamı ve dönüş varış hesabı; `Carpisma.ok_kontrol` sekme/beklemede kapalı; `Oyun` kalkan/ayna/çevre kalkanı sekme ve çift `_blok_say`; `SaldiriAkisi` iki varışı ve `_saldiri_son_varis`'i birlikte izler (`test_bumerang.gd`, 11 test). Henüz saldırı tanımı ve görsel yok (5b–5d). `TUMU GECTI (585 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 7 (Madde 2 / 5b) — Bumerang sarı/okunurluk (2026-12-15, plan: `docs/superpowers/plans/antigravity-adim7-bumerang-b-sari.md`) — `Bumerang` soluk sabitleri (`SOLUK_ALFA_TABAN`, `SOLUK_ALFA_NABIZ`, `SOLUK_NABIZ_HIZI`, `SOLUK_ISIMA_CARPANI`), `Ok.soluk_siradaki_mi`, `Ok.siradaki_isaretle()` ve `Ok.cizim_alfasi()` ile bekleyen/seken bumeranglar tema sıradaki rengini soluk nabızla taşırken hareket eden sıradaki ok tam parlak kalır; `Saldiri.ac()` `"yalanci_sari": true` bumerang adımlarına `yalanci`+`aldatmaca` uygular; `oyun.gd` ve `hayalet_gosterim.gd` tek merkezden işaretler (`test_bumerang.gd`, +5 test). Saldırı tanımı ve rüzgar çizimi henüz yok (5c–5d). `TUMU GECTI (590 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 8 (Madde 2 / 5c) — Bumerang rüzgar kalkanı ve dağılma (2026-12-15, plan: `docs/superpowers/plans/antigravity-adim8-bumerang-c-ruzgar.md`) — 4 temaya `"ruzgar"` anahtarı eklendi; `Bumerang` rüzgar/dağılma sabitleri ve `Ok` üzerinde önceden ayrılmış `PackedVector2Array` ile 3 ince akan şeffaf rüzgar yayı (`RUZGARLI` durumda, `olcek()` uyumlu, `ruzgar_gorunur()`) + ilk çarpmada çarpma noktasından yanlara/dışa savrulup 0,35 sn'de sönen tek `draw_multiline` dağılma efekti (`ruzgar_dagiliyor_mu()`); rüzgarlı ilk blokta ok kırılma parçaları yerine yalnız kalkan parlaması + rüzgar dağılması + mevcut blok sesi (`test_bumerang.gd`, +2 test; görsel kontrol: `build/bumerang_ruzgarli.png`, `build/bumerang_dagilma.png`). Saldırı tanımı 5d'de. `TUMU GECTI (592 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 9 (Madde 2 / 5d) — `BUMERANG` saldırısı (2026-12-15, plan: `docs/superpowers/plans/antigravity-adim9-bumerang-d-saldiri.md`) — ok başına `donus_gecikmesi` (`Bumerang.adim_donus_gecikmesi`, `SEKME_AZAMI_SURE = 0.45`, `DONUS_SURE_CARPANI = 1.35`); `Saldirilar.LISTE`'ye `"BUMERANG"` (`giris: 250.0`, `yalanci_sari: true`, `cesitli_den: 500.0`; `SIRA`'ya eklenmedi); 250–500'de rastgele başlangıçtan saat yönünde 4 bumerang + 4. bloktan sonra sırayla dönüş ve kenar başına 2 hızlı düz ok (`HIZLI_SURE_CARPANI = 0.55`, `HIZLI_ARASI = 0.135`); 500+'da yön (saat/ters) ve hızlı ok sayısı (1–3) rastgele; `SaldiriAkisi` son bumerang dönene dek `SERBEST`'e geçmez; `SALDIRI_BUMERANG` + `ACIKLAMA_BUMERANG` çevirileri ve `SaldiriGorseli` çizimi eklendi (`test_bumerang.gd`, +7 test). `TUMU GECTI (599 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Adım 10 (Madde 2 revizyon) — Kesintisiz Bumerang ve 3 Figür (2026-12-15, plan: `docs/superpowers/plans/antigravity-adim10-bumerang-figurler.md`) — tablet geri bildirimiyle bekleme (`BEKLIYOR`), ok başına gecikme ve 2 hızlı düz ok kaldırıldı; `SEKIYOR → DONUYOR` tek sabit `DONUS_GECIKMESI = 0.85 sn` içinde duraksamasız ease-out tepe dönüşü, `DONUS_SURE_CARPANI = 1.20`; sarı dürüst (`yalanci_sari` kaldırıldı, seken bumeranglarda soluk sarı korundu); 3 figür (**A Çağrı/cevap**, **B Örgü**, **C Yankı**; 250–500 tek figür, 500+ 2–3 figür zincir); `ACIKLAMA_BUMERANG` ve taslak dokümanı güncellendi (`test_bumerang.gd`, kesintisiz + figür + adillik + dürüst sarı + bot testleri). `TUMU GECTI (600 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Uzun oyun Bumerang zorluk + hibrit (2026-12-15, Claude) — tablet geri bildirimi: 250–500 2–3 figür, 500+ 3–4 figür; figürler iç içe (yeni bumerang öncekiler yoldayken başka kenardan); nefes payları kaldırıldı. 600 test geçti. Test: Bumerang 250. sn'den sonra gelir; hızlı denemek için `saldirilar.gd` BUMERANG `giris` 0, `agirlik` 50 (geri almayı unutma).
- [x] Ses Mimarisi ve Yenileme — Paket 1 (2026-12-15, tasarım: `docs/superpowers/specs/2026-12-15-ses-mimarisi-ve-tasarimi-design.md`, plan: `docs/superpowers/plans/2026-12-15-ses-paket1-mimari-ui-kalkan.md`) — 5 bus (`Master [HardLimiter -1 dB] ← MusicDuck ← Music`, `SFX`, `UI`), `Kayit.muzik_duzeyi` / `efekt_duzeyi` + eski kayıt göçü, Ayarlar'da ayrı Müzik/Efekt kaydırıcıları, HTML dinleme atölyesi (`build/ses_deneme/paket1_ui_kalkan_seri.html`), 9 UI sesi, 0 ms darbeli `kil_payi`, doğal La minör `seri_basamak_1..5` ve temiz `kirilma` (kalkan hareket sesleri tablet denemesinde kullanıcı isteğiyle kaldırıldı). `check_audio_buses.gd` (0 hata), `TUMU GECTI (605 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Zorunlu kontrol öğreticisi (2026-12-16, Claude, tasarım: `docs/superpowers/specs/2026-12-15-zorunlu-kontrol-ogreticisi-design.md`, ayrıntı §56) — 15–20 kişilik denemede oyuncular basılı tutunca kalkanın o açıda kalacağını sandı ve çift dokunuşu anlamadı. Kodla çizilmiş el (`ParmakCizim`), Geç'siz zorunlu adımlar, yanlış harekete anında uyarı, Kıskaç'ta oyun içi "Çift dokun!" hatırlatması.
- [x] Öğretici cilası (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-ogretici-cila.md`, ayrıntı §56.2) — `ParmakCizim` Curve2D kapalı tek silüet + gölge şeridi/tırnak/iç çizgiler, önizleme betiği ve testi; öğretici kartı sadeleşti (eğimsiz başlık, dar/ince kart, sıkı satır, ortalanmış metinler, görev şeridi); 16 metin kısaltıldı; el ve kaydırma izi büyüdü. `TUMU GECTI (612 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Öğretici eli ikonu (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-el-ikonu.md`, ayrıntı §56.2) — Kodla çizilen el kaldırıldı; `ParmakCizim` Google Material Symbols "touch_app" ikonunu (`gorseller/el_touch_app.svg`, Apache 2.0) kullanıyor. `TUMU GECTI (611 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Öğretici yeniden kurgu — geri sarma (2026-12-16, plan: `docs/superpowers/plans/deepseek-prompt-ogretici-yeniden.md` ve `docs/superpowers/plans/gemini-prompt-ogretici-c-d.md`, ayrıntı §57) — TEMEL 2 adım (`CEVIR → PRATIK`, yanlış yön uyarısı yok, kenarda nabız yayı, el çekirdekten geçmez), kaçan okta ölüm yerine 0,7 sn `GeriSarma`, saldırı öğreticileri `OKUMA (2,2 sn) → GOSTERIM → DENEME` (`SIRA_SENDE` yok, bitince bekleyen saldırı iptal, Geç tüm öğreticiyi atlar; `HALKA`'da DENEME atlanır), kompakt kart + tek sürekli ilerleme çubuğu. `TUMU GECTI (623 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [x] Leveller altyapısı ve Bölümler akordeonu (2026-12-16, plan: `docs/superpowers/plans/gemini-prompt-leveller.md`) — `LevelTablolari` (ilk 3 öğretici level; kalan 17 leveli kullanıcı tasarlayacak), sabit adımlı deterministik `LevelAkisi` (`test_level_tablolari`, `test_level_akisi`), `oyun.gd` tek can + hedef göstergesi (`LevelGostergesi`) + ayrı `LevelSonuEkrani` (bitiş ekranı açılmaz), `Kayit` level ilerleme/deneme/ilk geçiş mavi ok ödülü (`test_kayit`), `BolumlerEkrani` simetrik iki durumlu akordeon (üstte tam genişlikte Leveller bandı ↔ altta Ustalıklar bandı, tek `acilma` 0..1) + 20 kutuluk `LevelIzgarasi` (5×4 / 4×5). `TUMU GECTI (638 test)`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.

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

# Bölümler 2.0 — seviyeli bölümler ve boss savaşı (tasarım, 2026-12-11)

PLAN.md §14'teki "4 hız kademesi" bölümlerinin yerine geçer. İlk uygulama yalnızca **Ping Pong**;
diğer saldırılar aynı motorla, her biri ayrı adımda kendi tablosuyla eklenir.

## 1. Amaç ve neden
- Kullanıcı: oyuna **çeşitlilik** katmak ve **görevlere yeni malzeme** çıkarmak (§39).
- Her saldırının, 5–10 dakikalık, gerçekten zorlaşan bir bölümü olur; sonunda o saldırının
  desenleriyle kurulmuş bir **boss savaşı** gelir. Boss'ta **gerilim artar, sonunda büyük bir zafer
  hissi** olur (kullanıcı).
- Kullanıcı ileride saldırı sayısını artıracak → bölüm motoru ortak, saldırıya özgü olan yalnızca tablo.

## 2. Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler**
- Bölüme girince oyun **hemen** başlar (kademe seçimi yok).
- Üstte skor kutusu **hiç yok**; yerine seviyeleri gösteren **kesikli çizgi** (8 seviye + uzun boss parçası).
- Bölümde araya **normal tekli oklar** girer; saldırı olarak **yalnızca o bölümün saldırısı** gelir.
- Seviyeler gerçekten zorlaşır; Ping Pong'da akılda tutma yükü artar (2 kenar → 4 kenar, daha uzun
  sıra, daha hızlı duyuru, duyuru sırasında da gelen oklar).
- Kaybedince: **baştan başla** ya da **ulaşılan seviyeyle orantılı mavi ok** ödeyip o seviyenin
  başından devam.
- Bölümler menüsünde oyuncu **yalnızca ilerlemesini** görür.

**Hedef olmayanlar (bu adımda)**
- Ping Pong dışındaki saldırıların tabloları (her biri sonra ayrı adım).
- Görev sistemi (§39) — yalnızca ileride bağlanacak sayaçlar düşünülür, uygulanmaz.
- Bölümde mavi ok toplamak (bölümde mavi ok çıkmaz; bugünkü gibi).

**Anti-hedefler**
- Ana sonsuz oyunun davranışını değiştirmek. Saldırı tanımına eklenen yeni alanlar yalnızca bölüm
  tablolarında kullanılır; ana oyun tanımları aynı kalır.
- Kalkan, çarpışma, adillik (varış çakışma kontrolü), uyarı ışıkları ve ayna kalkanı için ayrı kod:
  hepsi ana oyunun koduyla çalışır (§14.2'deki ilke sürer).
- Saldırı başına kopya motor kodu (yaklaşım B'nin sorunu).

## 3. Kısıtlar (CLAUDE.md)
Sabit piksel yok (ekran merkezi + kısa kenar oranı) · renkler yalnızca temadan · ekrandaki her metin
`tr()` ile (TR + EN) · görseller kodla · oyun ayarı sayıları tek yerde (seviye tabloları) · Türkçe adlar.

## 4. Yaklaşımlar
| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Tablodan okunan seviyeler + ortak motor** ✅ (kullanıcı seçti) | Yeni saldırı = yeni tablo; zorluk sayılarla ayarlanır; tek motor testlenir | Baştaki iş daha büyük |
| B) Saldırı başına ayrı bölüm scripti | Her boss'a tamamen özgü koreografi | 7+ kez benzer kod; kural değişikliği her dosyada |
| C) 4 kademeyi 9'a çıkarmak | En az iş | Normal oklar, 4 kenar ezberi ve boss oturmaz |

Kullanıcı A'yı seçti: "İlerde saldırı sayısını artıracağım." Bir boss gerçekten özel bir davranış
isterse tabloya küçük bir "özel" alanı eklenebilir (şimdilik gerek yok).

## 5. Bölümün akışı
### 5.1 Seviye
- Bölüm = sıralı seviyeler + boss. Ping Pong: **8 seviye + boss**, toplam ~7–9 dk (kullanıcı: 5–10 dk).
- Bir seviye ≈ 40–50 sn: başta kısa "Seviye 4" bildirimi ve nefes, sonra **serbest bölüm (normal
  tekli oklar) → saldırı → serbest → saldırı …**; tablodaki saldırı sayısı bitince ve son ok kalbe
  varınca seviye geçilir, çizgide bir parça dolar.
- Hız seviye boyunca **sabit**, seviyeden seviyeye artar (tablodaki "hız saniyesi" = ana oyunun o
  saniyesindeki varış süresi/aralık, bugünkü `KADEMELER` gibi).
- Saldırının isim kartı her saldırıda bugünkü gibi çıkar.

### 5.2 Kaybetme ve devam
- Ok değince (tam kalkan / ayna hakkı yoksa) bölüm durur → bölüm sonu ekranı:
  "Seviye 5'e ulaştın", butonlar **Baştan başla**, **Devam et (2 mavi ok)**, **Bölümler**.
- Devam bedeli (Claude'un önerisi, kullanıcı itiraz etmedi): seviye 1–3 → 1, 4–6 → 2, 7–8 → 3,
  boss → 4 mavi ok. Mavi ok yetmiyorsa Devam sönük. Devam, **o seviyenin başından** başlatır;
  boss'ta boss'un 1. aşamasından. Devam sayısı sınırsız (her biri ücretli).
- Pause → **Tekrar** = bölümü baştan başlatır; **Menü** = Bölümler ekranı. Bölümden çıkan, sonraki
  girişte baştan başlar (ulaştığı en yüksek seviye kayıtta kalır).

### 5.3 Ayna kalkanı ve tam kalkan
- Seviye tablosundaki bir alanla seviye başında ayna hakkı verilebilir (Kıskaç/Kuşatma tabloları için;
  Ping Pong'da yok). Bölümde bloklarla hak/halka **kazanılmaz** (bugünkü gibi).
- **Boss'a girerken oyuncuya bir tam kalkan verilir** (Claude'un önerisi, kullanıcı onayladı:
  "Evet güzel"). Boss'ta devam edilince yeniden verilir.

## 6. Ping Pong seviye tablosu (ilk değerler; tablette ayarlanır)
Yeni saldırı alanları (yalnızca bölüm tablolarında):
- `kenar`: `"eksen"` (bugünkü: A tarafı ya da karşısı) / `"dort"` (her adım rastgele 4 kenardan biri).
- `adet`: [en_az, en_cok] (var olan alan) — sıra uzunluğu.
- `duyuru_araligi`: ışıklar arası süre (bugün sabit 0,4 sn → `SaldiriAkisi.DUYURU_ARALIGI`).
- `duyuru_serbest`: true → duyuru sürerken normal tekli oklar da gelmeye devam eder (adillik kontrolü
  aynen; Ping Pong oklarıyla çakışan tekli ok ertelenir).

| Seviye | Hız sn | Saldırı sayısı | kenar | adet | duyuru_araligi | duyuru_serbest |
|---|---|---|---|---|---|---|
| 1 | 0 | 3 | eksen | 3 | 0,40 | – |
| 2 | 15 | 3 | eksen | 4–5 | 0,40 | – |
| 3 | 35 | 3 | eksen | 4–5 | 0,40 | – |
| 4 | 55 | 3 | dört | 3–4 | 0,40 | – |
| 5 | 75 | 3 | dört | 5–6 | 0,40 | – |
| 6 | 100 | 3 | dört | 5–6 | 0,28 | – |
| 7 | 130 | 3 | dört | 4–5 | 0,40 | evet |
| 8 | 160 | 3 | dört | 6–7 | 0,28 | evet |

Serbest bölüm süresi seviye başına tabloda (ilk değer 7 sn; boss'ta ~1 sn nefes).

## 7. Boss
- Hız 160 sn (son aşama ana oyunun en üst hızı). Dalgalar arasında yalnızca ~1 sn nefes.
- **1. aşama (ısınma):** 3 dalga, eksen, 5 ok. Ekran sakin.
- **2. aşama (tırmanış):** 3 dalga, dört kenar, 5–6 ok, duyuru 0,28. Arka plan ızgarası nabız gibi
  atar, müzik hızlanır/tizleşir.
- **3. aşama (doruk):** 2 dalga dört kenar 6 ok + duyuru_serbest; son dalga **8–10 ok**. Ekran
  kenarları uyarı renginde titrer.
- **Boss çizgisi:** her dalga atlatıldıkça boss parçası çatlar; son dalgada kırılır.
- **Zafer:** son ok bloklanınca ~0,5 sn ağır çekim → boss parçası tam kalkanın kırılması gibi
  parçalanır → büyük ışık patlaması, yoldaki oklar dağılıp kaybolur → kısa sessizlik → zafer sesi →
  "Zafer" yazısı ve ekranı (**Tekrar**, **Bölümler**). Boss **ilk kez** yenilince +5 mavi ok
  (Claude'un önerisi).
- Akış olayları (öneri): `seviye`, `boss_asama`, `boss_darbe` (dalga bitti), `zafer`; görsel/ses
  tepkileri oyun sahnesinde bu olaylara bağlanır.

## 8. Ekranlar
- **HUD (bölümde):** skor kutusu gizli; üst ortada kesikli seviye çizgisi (8 kısa + 1 uzun parça;
  geçilen dolu, şu anki yanıp söner, sonrakiler sönük; boss parçası çatlak gösterebilir). Boyut kısa
  kenar oranıyla, renkler temadan. Seviye başında kısa "Seviye N" / "Boss" bildirimi.
- **Bölümler ekranı:** 4 kademe butonu kalkar. Sayfada saldırının resmi, adı, aynı kesikli çizginin
  küçük hali (ulaşılan en yüksek seviyeye kadar dolu, boss yenildiyse boss parçası dolu) ve tek
  **Oyna** butonu. Kilit kuralı aynı: bölüm, ana oyunda o saldırı ilk görülünce açılır.
- **Test sürümü:** "Test: tümü açık" açıkken sayfada **seviye seçici** (1–8 + Boss) görünür; oyuncu
  sürümünde yok. Test modunda oynanan bölüm kayda yazmaz (§14.5 kuralı sürer).

## 9. Kayıt
- Saldırı başına `en_yuksek_seviye` (0–8, 9 = boss'a ulaştı) ve `boss_yenildi`.
- Eski kademe kaydı yalnızca "bölüm açık mı" için okunur; kademe değerleri artık kullanılmaz.
- İleride görevler için (§39) şimdiden sayılabilir ama bu adımda zorunlu değil: boss yenilme sayısı.

## 10. Builder'a bırakılanlar
- Motorun sınıf yapısı (öneri: `BolumAkisi` yeniden yazılır, seviye tabloları ayrı bir veri dosyasında,
  ör. `scriptler/bolum_tablolari.gd`). `SaldiriAkisi`'na bölümün saldırısını zorla seçtirme ve yeni
  alanlar (`kenar`, `duyuru_araligi`, `duyuru_serbest`) — ana oyun yolunu değiştirmeden.
- Ağır çekim, nabız, titreme ve ses tepkilerinin teknik uygulaması (mevcut `Efektler`, `Isima`,
  `HalkaCizim` kırılması, `Ses`).
- Çeviri anahtarları (`SEVIYE_N`, `BOSS`, `ZAFER`, `BASTAN_BASLA`, `DEVAM_ET` …).
- Testler: tablo doğrulama (her satır geçerli), seviye geçişi, devam bedeli, boss aşamaları ve zafer
  olayı, ana oyunun etkilenmediği (mevcut testler + duman testleri geçer).

## 11. Sıra
1. Motor + Ping Pong tablosu + HUD çizgisi + kaybet/devam (boss'suz) → tablette dene.
2. Boss aşamaları + zafer anı → tablette dene.
3. Bölümler ekranı (ilerleme + Oyna + test seçici) → tablette dene.
4. Sonra: diğer saldırıların tabloları (her biri ayrı adım), görevlerin bölüme bağlanması.

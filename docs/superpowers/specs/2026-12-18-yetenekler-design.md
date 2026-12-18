# Yetenekler: Kalkan düğmesi, yükler, Zaman Baloncuğu ulti, skora bağlı ilerleme

Tarih: 2026-12-18 · Durum: kullanıcı onayladı (2026-12-18)

## 1. Niyet

Oyun bugün yalnızca kaydırma refleksi istiyor. Uzun koşularda ve zor anlarda oyuncu sıkılmasın diye,
reflekse **basit ama işe yarayan bir strateji katmanı** ekleniyor: "şimdi mi harcayayım, bekleyip
büyüğünü mü alayım?" Bugünkü tam kalkan ve Kurtarıcı kendiliğinden geliyor ve rastgele harcanıyor;
bundan sonra ne zaman harcanacağına **oyuncu karar verecek**.

İkinci amaç telefonda ekranın alt ve üst yarısındaki boşluk. Alt kısım başparmak için yetenek düğmelerine,
üst kısım da kademe ve kilit ilerlemesine ayrılıyor.

Oyunun başı sade kalacak. Yetenekler kademe ilerledikçe birer birer açılacak.

## 2. Hedefler, kapsam dışı, başarısızlık sayılanlar

**Hedefler**
- Ana oyunda iki aktif yetenek: **Kalkan** (tam kalkanı oyuncu takar ve yükler) ve **Ulti**
  (Zaman Baloncuğu).
- Kademe, ok hızı, saldırı olasılıkları ve bunlara bağlı her şey **süreye değil skora** bağlı olacak.
- Kılpayı kurtarış anlam kazanacak: yetenek sayaçlarında 3 blok değerinde.
- Her yetenek ilk açıldığında kısa bir öğretici gösterilecek.
- Öğreticide "Geç"e basınca anlatılan saldırının hiç gelmemesi düzeltilecek (kullanıcının bulduğu hata).

**Kapsam dışı (şimdilik)**
- Ustalıklar (Bölümler) ve Leveller değişmiyor. Ustalıklarda 2026-12-17/18'de kurulan seviyeye bağlı
  otomatik kalkan ve Kurtarıcı aynen kalıyor. Levellerde zaten kalkan yok (tek can).
- Meta (koşu dışı yetenek seçimi ya da güçlendirme). Tasarım buna kapı açık bırakıyor ama yapmıyor.
- Seriye yeni anlam vermek. Seri bugünkü gibi kalıyor; ulti sırasında kopya kalkanın sildiği oklar da
  seriye sayılıyor.
- Ayna kalkanı (Kıskaç, çift dokunuş / Boşluk). Dokunulmuyor.

**Başarısızlık sayılanlar** (çalışsa bile kabul edilmez)
- Düğmeye basmaya çalışırken kaydırmanın kaçması ya da yön yanlış algılanması. Kaydırma her şeyden önce gelir.
- Ultinin sonunda ekrana yığılmış oklarla ölüm. Ulti rahatlatmalı, tuzağa dönüşmemeli.
- Oyunun başında (1. kademe) ekranda kafa karıştıran yetenek arayüzü.
- Ultinin kendi kendini doldurup sonsuz döngüye girmesi.
- Oyunun ilk 2–3 dakikasının hissinin değişmesi. Skora geçiş, ortalama bir oyuncu için bugünkü temponun aynısını vermeli.

## 3. Yaklaşımlar

1. **Tek seferde büyük değişiklik, alt ajan ekibiyle (seçilen).** Bütün sistem tek tasarım ve tek planla,
   sırayla çalışan görev ajanları ve her görevden sonra bir inceleyici ile yapılır. Sonunda en güçlü
   modelle bütün değişiklik incelenir.
   - Kullanıcı bunu seçti: maliyet yüksek olsa da iyi iş çıksın, sistem bir bütün olarak hissedilsin.
2. **Dört aşamalı uygulama, her aşama tablete.** Daha güvenli, ama kullanıcı sistemi bir bütün olarak
   görmek istedi.
3. **Önce ulti prototipi.** His riski en yüksek parçayı önce denemek; atılacak fazladan iş çıkardığı için seçilmedi.

## 4. Kullanıcının verdiği kararlar

Bu bölümdeki her madde kullanıcının sözüdür. Sayılar "ince ayar"dır; §9'daki tek yerde tutulur.

### 4.1 Kalkan
- Tam kalkan artık kendiliğinden gelmez. **25 blokta bir** düğmeye **kalkan hakkı** gelir. "50" kuralı
  ana oyundan tamamen kalkar.
- Oyuncu düğmeye basınca tam kalkan çekirdeği sarar. Bu bugünkü halka (yedek can): çekirdeğe değen
  bir oku yutar.
- Kalkan kırılmadıkça her 25 blokta bir **yük** alır. **4 yükte** patlamaya hazır kalkan olur (bugünkü
  Kurtarıcı).
- Patlamaya hazır kalkana ok değerse kalkan kırılmaz, **patlar**. Bu bugünkü Kurtarıcı patlamasıdır.
- Kalkan kırılırsa yükler gider.
- Yük animasyonlarına ve patlamaya özen gösterilecek.

### 4.2 Ulti: Zaman Baloncuğu
- Çekirdeğin hemen çevresinde bir baloncuk açılır. Oklar baloncuğa girince **çok yavaşlar**.
- Ulti sırasında oyuncu **kalkanın zaten baktığı yöne tekrar kaydırırsa**, kalkanın bir **kopyası** o
  yönde kısa bir mesafe ileri gider ve şeffaflaşarak hemen kaybolur.
- Kopyanın yolda sildiği oklar **skora ve seriye sayılır**. Ulti çubuğuna ve kalkan sayacına sayılmaz.
- Bu bölüm rahatlatıcı olmalı ve oyuncuya dopamin vermeli.
- Ulti **100 blokta** dolar. Ulti çubuğu, ulti açıldıktan sonra dolmaya başlar.

### 4.3 Kılpayı
- Kılpayı kurtarış, kalkan sayacında ve ulti çubuğunda **3 blok** sayılır. Seri sayacındaki değeri
  bugünkü gibi 2 kalır.

### 4.4 Kademeye göre açılma
| Kademe | Açılan |
|---|---|
| 1 | Hiçbiri. Sayaçlar çalışmaz, düğmeler görünmez. |
| 2 | Kalkan düğmesi (hak kazanma ve takma) |
| 3 | Kalkanın yük biriktirmesi (ve dolayısıyla patlama) |
| 4 | Ulti |

### 4.5 Skora geçiş
- Kademe, ok hızı ve saldırıların gelme olasılıkları **skora** bağlanır. "Her şey skora geçsin."

### 4.6 Diğer kararlar
- **Görevler:** "Tam kalkan kazan" görevlerinin (GOREV_HALKA_1..4) metni **"Kalkan kullan"** olur.
  Sayaç (`halka_kazan`) düğmeye basılıp kalkan takılınca artar. Ödüller aynı kalır.
- **Öğretici:** Her yetenek ilk açıldığında öğretici gösterilir.
- **Düğme alanında kaydırma:** Düğmenin üstünde başlayan kaydırma da **kaydırma sayılır**.
  Kullanıcının gerekçesi: yanlışlıkla basmak sorun değil, ama kaydırmanın sayılmaması büyük sorun.
- **Duraklatma ve ölüm:** Ulti duraklatmada donar. Ölünce yarıda kalan ulti iptal olur, ama dolu ulti
  çubuğu korunur. (Kullanıcı onayladı.)
- **Hayalet ve Demo:** Görünümleri değişmez (kullanıcı onayladı). Menü demosu bugünkü gibi sabit saniyede kalır; saldırı öğreticisinin hayalet gösterimi bugün o anki oyun saniyesiyle çalışıyor, artık o anki **zorluk saniyesiyle** çalışır — yani oyuncu yine o an karşılaşacağı hızı görür. (Builder check sonrası netleştirme, Claude.)
- **Web:** Klavye tuşları ve diğer ayrıntılar Claude'a bırakıldı.

## 5. Bugünkü durum (değişikliğin dokunduğu yerler)

- `scriptler/cifte_kalkan.gd` — `CifteKalkan`:
  - ayna hakkı ve tam kalkan: `halka_var`, `guclu`, `halka_sayac`, `guclenme_sayac`;
  - `blok_kaydet(kademe)`: hız kademesi 1–2'de 50, 3–4'te 25 blokta kalkanı kendiliğinden verir, sonra
    25 blokta bir güçlendirir;
  - `blok_kaydet_esik` Ustalıkta kullanılıyor ve öyle kalacak.
- `scriptler/oyun.gd`:
  - `_blok_say` sayaçları besler;
  - `_oklari_ilerlet`: `Carpisma.Sonuc.VURUS`'ta `cifte.hakki_kullan()` çağrılır, güçlüyse
    `kurtarici.baslat` ile Kurtarıcı patlaması olur;
  - `_kil_payi_dene` 2 döner (seri puanı);
  - `_unhandled_input`: dokunmada kaydırma ve çift dokunuş, klavyede yön tuşları, Boşluk (ayna), Enter
    (öğreticide Geç), Esc.
- **Süreye bağlı her şey** ana oyunda `gecen_sure` ile çalışıyor:
  - `HizOku.kademe_bul(t)` → `KADEME_SINIRLARI = [0, 40, 100, 160]`;
  - `Zorluk.varis_suresi(t)` / `aralik(t)` → `TABAN_SURESI = 160`;
  - `Saldirilar.AGIRLIK_KADEMELERI[*].den`, her saldırının `giris`'i ve `haller[*].den`'i;
  - `SaldiriAkisi.serbest_suresi(t)`, `MAVI_KADEME_ESIKLERI`;
  - `IzgaraArkaPlan.sure_kademesi(saniye)`;
  - `oyunu_baslat(baslangic)`: yalnız test kısayolları bir saniyeden başlatır (kademeden Tekrar 2026-12-13'te kalktı);
  - `Kayit.saldiri_gordu(ad, kademe)`, `Ses.hiz_kademesi`, `hud.hiz_kademesi`, görev `kademe_en`.
  - Bölüm ve Level kendi sabit `hiz_saniyesi()`'ni verir; bunlara **dokunulmaz**.
- `scriptler/arena_cizim.gd`:
  - `halka_kazanildi()` (belirme), `halka_guclendi()` (4 yönden skinli kalkan birleşmesi,
    `_kazanma_birlesmesi_ciz`), `halka_patlat()` (skinli 4 parça);
  - `KalkanCizim.ciz(...)` her skinde 90°'lik kalkanı çizer.
- `scriptler/kurtarici.gd`: Patlama yarıçapı ve çeyrek temizliği (`ceyrek_yonu`, `temizlenir_mi`).
- `scriptler/ogretici.gd` ve `oyun.gd`:
  - öğretici kuyruğu; `HALKA` öğreticisi pasif tam kalkanı anlatır (DENEME yok);
  - `_ogretici_bitisini_isle`, kuyruk bitince bekleyen gerçek saldırıyı **iptal eder** (§57 C). "Geç"
    de aynı yoldan geçtiği için anlatılan saldırı hiç gelmiyor. Kullanıcının bulduğu hata budur.
- `scriptler/yerlesim.gd`: Bütün HUD ölçüleri kısa kenar oranıyla tutuluyor. `TELEFON_ORANI`, `TELEFON_ALT`,
  güvenli alan.
- Sesler `araclar/*.py` ile üretilip `sesler/` altına yazılıyor; `Ses.an_cal(anahtar)` ile çalınıyor.

## 6. Tasarım

### 6.1 Skora bağlı ilerleme: eşdeğer saniye

**Karar (Claude):** Tabloları tek tek skora çevirmek yerine, ana oyunda zorluk saniyesi `t`,
**skordan hesaplanan eşdeğer saniye** olur.
- Böylece bütün saniye tabloları (kademe, hız, saldırı ağırlıkları, `giris`, `haller`, mavi ok, ızgara) aynen
  kalır. Bölüm ve Level kodu da hiç değişmez.
- Değişen tek şey, ana oyunun bu tablolara verdiği `t`.

- Yeni dosya `scriptler/ilerleme.gd`, `class_name Ilerleme`:
  - `const ESDEGER: Array = [[skor, saniye], ...]`: kalibrasyon noktaları (aşağıda);
  - `static func esdeger_saniye(zorluk_skoru: int) -> float`: noktalar arasında doğrusal ara değer;
    son noktadan sonra son eğimle devam eder; 0'ın altı 0'dır;
  - `static func kademe_skoru(kademe: int) -> int`: o kademenin başladığı skor. Bitiş ekranındaki
    "kademeden Tekrar" ve öğretici metinleri için gerekir.
- **Kalibrasyon** (2026-12-18, Claude ölçtü): Bugünkü `SaldiriAkisi`, 20 tohumla 500 saniye boyunca
  simüle edildi ve kusursuz bir oyuncunun blok sayısı ölçüldü:

  | saniye | 25 | 40 | 50 | 75 | 100 | 125 | 160 | 200 | 300 | 500 |
  |---|---|---|---|---|---|---|---|---|---|---|
  | blok | 30 | 51 | 66 | 105 | 146 | 195 | 278 | 377 | 612 | 1083 |

  - `ESDEGER` bu noktalardan kurulur: `[0,0]`, `[30,25]`, `[50,40]`, `[66,50]`, `[105,75]`, `[146,100]`,
    `[195,125]`, `[278,160]`, `[377,200]`, `[612,300]`, `[1083,500]`.
  - Sonuç: kademe eşikleri kabaca skor **0 / 50 / 146 / 278** olur. Ulti, ortalama bir oyuncuda bugünkü
    160. saniye civarında açılır.
- **Zorluk skoru** = `skor + _bas_skor`. `_bas_skor` normalde 0'dır. "Kademeden Tekrar" özelliği
  2026-12-13'te kaldırıldı (`_tekrar()` her zaman `oyunu_baslat()` çağırır); `oyunu_baslat(baslangic)`'ı
  saniyeyle çağıran yalnızca test kısayolları (`duman_durum`, `araclar/olum_goruntu.gd`). Bu yüzden
  `oyunu_baslat`'ın parametresi **başlangıç skoru**na (`bas_skor: int = 0`) dönüşür ve bu çağıranlar
  `Ilerleme.kademe_skoru(k)` ile güncellenir. Özellik geri getirilmez.
- **Öğretici sırasında** `skor` artmaz, dolayısıyla zorluk sabit kalır. Bugünkü `ogretici.hiz_carpani()`
  davranışı korunur.
- `gecen_sure` gerçek oyun süresi olarak kalır, ama artık zorluğa hiçbir yerde girmez. Onu kullanan her
  zorluk yeri (`HizOku.kademe_bul(gecen_sure)`, `serbest_suresi(gecen_sure)`, `saldiri_iptal(gecen_sure)`,
  `hayalet.baslat(ad, gecen_sure, …)`, `izgara.sure_ayarla(gecen_sure)`, `seri.blok(kademe…)`,
  `cifte.blok_kaydet(kademe)`) yeni `_zorluk_saniyesi()`'ne geçer. Menü `Demo.HIZ_SANIYESI` sabit kalır.
  - Uygulayıcı `oyun.gd` içindeki **her** `gecen_sure` geçişini tek tek gözden geçirip listeler.
- Bitiş ekranı, istatistikler ve Kayıt'ta "kademe" değerleri de zorluk saniyesinden hesaplanır.
- **Menü demosu** (`Demo.HIZ_SANIYESI = 0`) sabit kalır; saldırı öğreticisinin hayaleti zorluk saniyesini alır (§4.6).

### 6.2 Yetenek durumu: `Yetenekler` (yeni, saf mantık)

`CifteKalkan`, Ustalık ve ayna için olduğu gibi kalır. Ana oyunun yeni kuralları ayrı ve test edilebilir
bir sınıfta toplanır. Böylece Ustalık davranışı bozulmaz.

- Yeni dosya `scriptler/yetenekler.gd`, `class_name Yetenekler extends RefCounted`.
- Tam kalkanın kendisi (`halka_var`, `guclu`) **`CifteKalkan`'da kalır**, çünkü çarpışma, Kıskaç ve
  Ustalık onu kullanıyor. `Yetenekler` yalnızca ana oyunda onun **nasıl kazanılıp yüklendiğini** yönetir.
- **Durum:**
  - `sayac: int`: 25'lik kalkan sayacı;
  - `kalkan_hakki: bool`: düğmede bekleyen hak (en fazla 1);
  - `yuk: int`: 0..4;
  - `ulti_dolum: int`: 0..100;
  - `ulti_aktif: bool`, `ulti_kalan: float`.
- **Blok kaydı:** `blok_kaydet(puan: int, kademe: int, halka_var: bool) -> int` bir olay bit maskesi döner.
  `puan` normal blokta 1, kılpayında 3'tür.
  - Kademe 1'de hiçbir şey sayılmaz.
  - `sayac += puan`. Sayaç 25'i her geçtiğinde **bir tık** olur ve fazlası devreder (kılpayı 24'ten 27'ye
    çıkarırsa 1 tık olur, sayaç 2'de kalır).
  - Her tık şunu yapar:
    - halka yoksa ve hak yoksa → `kalkan_hakki = true` (olay `HAK`);
    - halka yoksa ve hak varsa → hiçbir şey (sayaç 25'te durur, düğme "dolu" görünür, sayaç taşmaz);
    - halka varsa ve kademe ≥ 3 ise ve `yuk < 4` → `yuk += 1` (olay `YUK`; 4'e ulaştıysa ayrıca `HAZIR`);
    - halka varsa ve (kademe < 3 ya da `yuk == 4`) → hiçbir şey (sayaç 25'te durur).
  - Ulti: kademe ≥ 4 ise, ulti aktif değilse ve `ulti_dolum < 100` ise `ulti_dolum += puan` (100'de durur;
    100'e ulaştığı an olay `ULTI_HAZIR`).
  - Kademe 4'e ilk kez ulaşıldığında ulti çubuğu 0'dan başlar (öncesinde birikmez).
- **Kalkanı takma:** `kalkan_tak() -> bool`. Hak varsa ve halka yoksa hakkı harcar, `yuk = 0` **ve
  `sayac = 0`** yapar ve true döner. Böylece ilk yük takmadan 25 blok sonra gelir. Çağıran, `cifte.halka_var = true; cifte.guclu = false` yapar.
  - "Hak" düğmede beklerken halka zaten varsa düğme pasiftir. Bu durum normalde oluşmaz (hak yalnız halka
    yokken gelir), ama Kıskaç'ın `hak_ver()`'i halka verebileceği için olası bir durum.
- **Halka kırıldığında:** `halka_kirildi()` → `yuk = 0` **ve `sayac = 0`**. Patladığında da aynı. Böylece kırılan ya da patlayan kalkandan sonra yeni hak için yine 25 blok gerekir; 25'te bekleyen sayaç bedava hak vermez (zorluk korunur, Claude).
- **`HAZIR`:** Çağıran `cifte.guclu = true` yapar (Kurtarıcı). Çarpışma ve patlama kodu bugünkü gibi
  çalışır.
- **Ulti:** `ulti_baslat() -> bool`. `ulti_dolum == 100` ise ve aktif değilse `ulti_dolum = 0`,
  `ulti_aktif = true`, `ulti_kalan = ULTI_SURE` yapar. `ilerle(delta)` süreyi düşürür. Bittiği karede
  true döner.
- **Kaybetme ve devam:** `olum()` → ulti aktifse iptal (`ulti_aktif = false`). `ulti_dolum` korunur
  (aktif değilse; aktifti ve dolum 0'a inmişse 0 kalır). Kalkan hakkı, yük ve sayaç devamda bugünkü
  kurallara göre korunur.
  - **Devam etme yolları** (ücretsiz, mavi ok, kalp tamiri) uygulamada tek tek kontrol edilir. Halkayı ne
    veriyorsa aynen verilmeye devam eder.
- **Tek yer:** Bütün sayılar `Yetenekler` sabitlerinde tutulur (§9).

### 6.3 Kalkan akışı (oyun.gd)
- `_blok_say` (ana oyun dalı): `cifte.blok_kaydet(...)` yerine
  `yetenekler.blok_kaydet(puan, kademe, cifte.halka_var)` çağrılır ve olaylar işlenir:
  - `HAK` → düğme "hazır" animasyonu ve ses;
  - `YUK` → arenada yük animasyonu (§7.2) ve ses;
  - `HAZIR` → `cifte.guclu = true` ve 4. yükün "birleşme" animasyonu (§7.2);
  - `ULTI_HAZIR` → ulti düğmesi "hazır" animasyonu ve ses.
- **Düğmeye basma** (`_kalkan_dugmesi()`): yalnız `Durum.OYUN`'da, öğretici girdiyi açıksa, ana oyunda
  ve kademe ≥ 2 iken çalışır. `yetenekler.kalkan_tak()` true dönerse `cifte.halka_var = true`,
  `_halkayi_goster()`, ses ve görev sayacı `halka_kazan` +1 yapılır.
- **VURUS dalı:** `cifte.hakki_kullan()` true dönerse `yetenekler.halka_kirildi()` de çağrılır. Gerisi
  (Kurtarıcı patlaması, seri sıfırlama, `tam_kalkan` görevi) aynı kalır.
- `_kil_payi_dene` dönüşü seri için 2 kalır. Yetenek puanı ayrıca hesaplanır: kılpayıysa
  `Yetenekler.KIL_PAYI_PUANI` (3), değilse 1. Bunun için `_blok_say` ikinci bir parametre alır, ya da
  kılpayı bilgisi bool olarak geçirilir.
- **Ana oyunda** `CifteKalkan.blok_kaydet(kademe)` artık çağrılmaz. Ustalıktaki `blok_kaydet_esik`
  yolu aynen kalır.
- **Kıskaç** `hak_ver()` halkayı bugünkü gibi bedava verir. Bu halka da yük alabilir (kademe ≥ 3 ise).
  **Karar (Claude):** Kıskaç'ın halka vermesine dokunulmaz, çünkü Kıskaç'ın kendi dengesi o halkaya
  dayanıyor.

### 6.4 Ulti akışı (oyun.gd + yeni `scriptler/zaman_baloncugu.gd`)
- **`ZamanBaloncugu`** (saf mantık, `RefCounted`):
  - `yaricap_orani` → baloncuk yarıçapı = `arena.kalkan_yaricapi * BALON_ORANI`;
  - `yavaslatma(mesafe, balon_r) -> float`: okun hız çarpanı. Baloncuk dışında 1'dir. Kenarda kısa bir
    geçiş bandıyla (`GECIS_BANDI`) `ULTI_YAVAS`'a iner, ki oklar sertçe durmasın, "takılsın";
  - **Hissedilen yavaşlık** (kullanıcı): oklar **tam durmaz**. Durmuş kadar yavaştırlar ama oyuncu hâlâ
    çok az hareket ettiklerini görür. Kabul ölçütü: baloncuk kenarına takılan bir ok 5 sn'lik ulti boyunca
    baloncuk yarıçapının kabaca **%15–25'i** kadar ilerler; hiçbir ok ulti bitmeden çekirdeğe ulaşmaz.
    `ULTI_YAVAS` bu ölçüte göre hesaplanır, başlangıç değeri 0,06'dır. Hareketin sezilmesi için oklar
    baloncuk içinde hafifçe titreşen bir iz ve parıltı taşır (§7.3);
  - kopya kalkanlar: `kopya_gonder(yon)`, `ilerle(delta)`, `kopyalar` (yön, yarıçap, saydamlık), bekleme
    süresi (`KOPYA_ARALIGI`);
  - `kopya_temizler_mi(ok_konum, merkez, yon, kopya_r) -> bool`: `Kurtarici.ceyrek_yonu` ile aynı çeyrek
    kuralı. Ok o yönün çeyreğindeyse ve kopyanın o anki yarıçapından içerideyse true.
- **Okların yavaşlaması:** `_oklari_ilerlet`, ulti aktifken her normal ve bumerang ok için
  `ok.ilerle(od * baloncuk.yavaslatma(mesafe, r))` çağırır.
  - **Mavi oklar yavaşlamaz** ve kopya tarafından silinmez (bugünkü Kurtarıcı kuralı gibi).
  - Okun mesafesi ilerlemeden önce hesaplanır, çünkü bugünkü kod `ok.mesafe(arena)`'yı ilerlemeden
    sonra hesaplıyor; sıra uygulamada netleştirilir.
- **Kopya gönderme:** `_yon_girdisi(yon)` içinde, ulti aktifken `yon == kalkan.yon` ise
  `baloncuk.kopya_gonder(yon)` çağrılır. Farklı yön kalkanı bugünkü gibi çevirir.
  - Klavyede aynı yön tuşuna her basış bir kopyadır.
  - Dokunmada **yalnızca bir dokunuşun ilk yön olayı** kopya gönderebilir. `KaydirmaAlgilayici.hareket`
    parmak hareket ettikçe aynı yönü her eşik mesafesinde (≈6 mm) yeniden üretiyor; bu tekrarlar kopya
    göndermez. Yani bir kopya = parmağı kaldırıp aynı yöne yeniden kaydırmak (kullanıcının "tekrar
    kaydırırsa" sözü). Böylece kalkanı çeviren uzun bir kaydırma yanlışlıkla kopya fırlatmaz.
    `KaydirmaAlgilayici`'ya "bu yön bu dokunuşun ilk yönü mü" bilgisi eklenir ve test edilir. (Claude)
- **Kopyanın sildiği oklar:** efekt ve ses çalar; skor +1 ve seri +1 olur (`_blok_say` benzeri, ama
  yetenek sayaçlarına ve görevlerin "blok_toplam"ına dokunmayan bir yol). **Karar (Claude):** skor ve
  seriyle birlikte "skor_tek" ve seri görevleri de normal ilerler; yalnız yetenek sayaçlarına sayılmaz.
- **Ulti sonu ve nefes payı** (kullanıcı, 2026-12-18: "ulti patladıktan sonra oklar hemen bir anda
  yarışmasın, oyuncu kısa bir süre de olsa 'oh be' diyebilsin"; Subway Surfers'ta jetpack'ten inince
  trenlerin hemen gelmemesi gibi bir hazırlanma süresi):
  1. Baloncuk **patlar** (§7.3). Patlama dalgası ekran kenarına kadar genişler ve ekrandaki **bütün**
     normal ve bumerang okları **sayılmadan** temizler (efektli; mavi oklar kalır). Yalnızca baloncuğun
     içindekileri temizlemek yetmez, çünkü dışarıda yoldaki oklar hemen ardından gelir.
  2. Ardından **`ULTI_NEFES` (1,0 sn; kullanıcı 2026-12-18, ileride değişebilir)** boyunca hiç ok doğmaz ve yarım kalan saldırı iptal edilir
     (`uretici.akis.saldiri_iptal` + bekleme). Kalkan ve çekirdek bu sürede hafifçe parlar ve son
     0,5 sn'de nabız hızlanır; oyuncu oyunun yeniden başlayacağını hisseder.
  3. Nefes bitince oyun **serbest oklarla** devam eder; yeni bir saldırı kartı en erken bir serbest aralık
     sonra gelir. Yani oyuncu nefesten doğrudan ağır bir saldırının içine düşmez.
- **Ulti sırasında üretim sürer:** saldırılar ve kartlar normal devam eder. Gelen oklar baloncukta
  birikir, oyuncu kopya kalkanla temizler. Dopamin buradan gelir.
- **Ulti sırasında:**
  - kalkan ve ayna normal çalışır;
  - kalkan düğmesine basılabilir;
  - yavaşlamış okları normal kalkanla bloklamak normal blok sayılır (kalkan sayacına girer, ulti
    çubuğuna girmez; çubuk ulti boyunca 0'da durur).
- **Duraklatma:** `_process`, `Durum.OYUN` dışında çalışmadığı için ulti kendiliğinden donar. Uygulayıcı
  yeni tween ya da animasyon kullanıyorsa bunların da duraklatmada durduğunu doğrular.
- **Ölüm:** `yetenekler.olum()` ve `baloncuk.sifirla()`, görseller kapanır.
- **Öğretici sırasında** ulti başlatılamaz (ULTI öğreticisinin ISARET aşamasındaki basış hariç; o basış ultiyi başlatır ve öğreticiyi bitirir).

### 6.5 Düğmeler ve girdi
- **Yeni HUD öğesi** `arayuz/yetenek_dugmesi.gd` (`Control`, `_draw()` ile çizilir). İki örnek: Kalkan ve
  Ulti.
- **Durumlar:**
  - `GIZLI`: kademe kilidi açılmamış; hiç görünmez, oyunun başı sade kalır;
  - `DOLUYOR`: dairesel dolum halkası (kalkan: sayaç/25, ulti: dolum/100);
  - `HAZIR`: parlar ve nefes alır;
  - `KULLANIMDA`: kalkan için 4 yük noktası, ulti için kalan süre halkası;
  - `PASIF`: basılamaz (örneğin halka varken kalkan).
- İkon kodla çizilir. Kalkan düğmesi oyuncunun kalkan skininde küçük bir `KalkanCizim` yayı, ulti
  düğmesi baloncuk ve saat motifi.
- Renkler temadan gelir. Yeni tema anahtarları **bütün temalara** eklenir ve `test_tema` bunu denetler.
- **Yerleşim** (`Yerlesim`'e yeni sabitler, kısa kenar oranlı):
  - **Dikey (telefon):** iki düğme alt boşlukta yan yana, merkezin solunda Kalkan, sağında Ulti. Arena ile
    alt kenar arasındaki boşluğun ortasında, güvenli alanın içinde dururlar. Çap kısa kenarın yaklaşık
    %17'si.
  - **Yatay (tablet):** Kalkan sol altta, Ulti sağ altta (iki elle tutuşta başparmak hizası). Seri sayacı
    ve kılpayı yazısıyla çakışmazlar. Uygulayıcı bunu ekran görüntüsüyle doğrular.
- **Üst alan, kademe göstergesi:** bir sonraki kademeye kalan ilerlemeyi ve o kademede **açılacak
  yeteneğin ikonunu** (kilit simgeli) gösterir. 4. kademeden sonra "tüm yetenekler açık" sade haline
  geçer (şerit dolu, ikonlar açık); boşluk bırakmaz.
  - Amaç hem üst boşluğa iş yaptırmak hem de oyuncuya "50'de kalkan açılıyor" diye hedef vermek.
- **Üst alanın dağılımı** (kullanıcı, 2026-12-18): Telefonda dikeyde skor kutusunun **sağında** kalan
  alan da, **altında** kalan alan da boş. Bu alanlar **eşit ve dengeli** dağıtılmalı; her şey bir köşeye
  toplanmamalı.
  - Önerilen düzen (Claude): üst satırda skor kutusu solda, duraklat sağda kalır; aradaki boşluğu kademe
    göstergesi doldurur (skor kutusuyla aynı dikey merkezde). Altındaki satırda kılpayı yazısı ve seri
    sayacı bugünkü gibi ekranın sol ve sağ yarısına simetrik yerleşir. Üst blok ile arena arasındaki
    boşluk eşit paylara bölünür.
  - Ölçüt: dikey telefonda (en-boy 2,0–2,2) ve dikey tablette ekran görüntüsünde sol ve sağ yarıların
    görsel ağırlığı dengeli; satırlar arası boşluklar eşit. Yönetici ekran görüntüsüyle onaylar.
  - Yatayda (tablet) aynı gösterge skor kutusunun altına küçük olarak gelir; yatay düzen bugünkü
    dengesini korur.
- **Girdi kuralı** (kullanıcı: kaydırma her şeyden önce):
  - Düğme üzerinde başlayan dokunuş, `Kaydirma`'nın kaydırma eşiğini geçerse **kaydırmadır** ve düğme
    tetiklenmez.
  - Eşiği geçmeden kalkarsa (kısa dokunuş) düğme tetiklenir.
  - Düğme bu yüzden dokunuşu **yutmaz**: `mouse_filter = IGNORE`. Basma kararı `oyun.gd`'deki dokunma
    akışında, dokunuşun başladığı konum düğme dairesinin içindeyse ve `kaydirma.son_tek_dokunus` ise
    verilir.
  - Düğmeye yapılan tek dokunuş **çift dokunuş sayacına girmez**, yani ayna yanlışlıkla açılmaz.
- **Klavye (masaüstü/web):** **Q** = Kalkan, **E** = Ulti. Boşluk aynada kalır, Enter Geç'te. Düğme
  ikonlarının altında, yalnız klavyeli platformda (web masaüstü ya da editör) küçük bir tuş harfi
  görünür. **Karar (Claude).**

### 6.6 Öğreticiler
- Yeni öğretici adları: `KALKAN_DUGME` (kademe 2'de ilk hak geldiğinde), `YUK` (kademe 3'te ilk yük
  geldiğinde), `ULTI` (kademe 4'te ulti ilk dolduğunda).
- **Zamanlama:** Düğmenin kilit açılış animasyonu kademe eşiğinde oynar (§7.1). Öğretici ise yetenek
  **ilk kez kullanılabilir olduğunda** açılır: `KALKAN_DUGME` ilk hak gelince, `YUK` ilk yük gelince,
  `ULTI` ulti ilk dolunca. Açılmak için bugünkü saldırı öğreticileri gibi **sahnenin boşalmasını**
  (`kalan_varis()` ≈ 0) bekler; beklerken yeni saldırı başlatılmaz.
- **Akış:** Bugünkü öğreticiler oyunu tamamen durdurur (`Ogretici.hiz_carpani()` = 0) ve DENEME bir
  hayalet gösterimidir. Yetenek öğreticileri canlı oyunda deneme gerektirdiği için şu basit akışı kullanır
  (Claude):
  1. **OKUMA:** oyun durur, kart açıklamayı gösterir (bugünkü kart ve Geç).
  2. **ISARET** (yeni aşama): oyun durmuş kalır, sahne boştur; `gorseller/el_touch_app.svg` eli düğmeyi
     işaret eder ve kart "Bas!" görevini gösterir. Bu aşamada yalnız o düğme (ve onun klavye tuşu) girdi
     kabul eder. Basınca yetenek gerçekten çalışır ve öğretici biter, oyun normal hızda devam eder.
  3. Ultide basınca baloncuk açılır, oyun devam eder; baloncuğun üstünde kısa bir "Aynı yöne kaydır!"
     ipucu (HUD yazısı, öğretici aşaması değil) ilk kopya gönderilene ya da ulti bitene kadar görünür.
  - Geç: kartı ve işaret aşamasını atlar; yetenek kullanılmamış olarak düğmede kalır.
- **Sahne boşalınca başlatma** tetiklenmiş ama bekleyen öğreticiyi gerektirir; bekleme sırasında ulti
  başlarsa öğretici ulti bitene kadar ertelenir (§8/7).
- `YUK` öğreticisinde ISARET yoktur, yalnızca kart vardır: "Kalkan kırılmadan her 25 blokta yük alır;
  4 yükte patlar".
- Eski `HALKA` öğreticisi (pasif kalkan) yalnız ana oyunda tetikleniyordu (`_halka_ogretici_hazir`
  `bolum_adi == ""` ister); ana oyunda artık gereksiz olduğu için **kaldırılır** (kod, metin, testler).
- Metinler `ceviri/metinler.csv`'de Türkçe ve İngilizce olarak bulunur. Metinlerde merkezdeki şekle
  "çekirdek" denir.
- **"Geç" hatası:** "Geç" ile atlanan bir **saldırı öğreticisinden** sonra bekleyen gerçek saldırı **iptal
  edilmez**, normal başlar. Kendiliğinden (DENEME tamamlanarak) biten öğreticide bugünkü §57 C davranışı
  (iptal) kalır.
  - `Ogretici` "geçildi mi" bilgisini tutar, ya da `_ogretici_gec` bir bayrak koyar.
  - Bunun için test yazılır: Geç → saldırı kartı ve okları gelir.
- Yetenek öğreticileri `Kayit.ogretici_gorulmus` ile bir kez gösterilir.

### 6.7 Görevler
- `GOREV_HALKA_1..4` başlıkları aynı kalır. Açıklamaları "Kalkan kullan" / "Toplam N kez kalkan kullan"
  olur (TR ve EN).
- Sayaç `halka_kazan` düğmeyle takmada artar (§6.3). Kıskaç'ın verdiği bedava halka sayılmaz.

### 6.8 Ses
- Yeni sesler `araclar/`'daki mevcut Python üretim yöntemiyle üretilir (yeni bir dosya ya da
  `ui_ve_kalkan_sesleri.py`'ye ek).
- Anahtarlar:
  - `kalkan_hak` (düğme hazır);
  - `kalkan_tak`;
  - `yuk_1`..`yuk_4` (yükseldikçe perdesi çıkan; 4. yük tok ve parlak);
  - `ulti_hazir`;
  - `ulti_ac` (zaman bükülmesi: aşağı kayan perde ve uğultu);
  - `kopya` (hafif "vınn");
  - `ulti_bitis` (baloncuk patlaması).
- Ulti boyunca müzik ve pad için bir alçak geçiren filtre ya da yavaşlatma uygulanır. Uygulayıcı `Ses`
  autoload'ındaki bus yapısına bakar; kolay değilse yalnız ses düzeyi azaltılır. **Karar (Claude)**, nihai
  karar uygulayıcının raporuna göre verilir.
- Sesler yüksek ses kontrolünden geçer (`araclar/ses_olc.py` ile mevcut seviyelere uydurulur).

## 7. Animasyonlar (Claude'un tarifleri)

Ortak kurallar:
- Hepsi `_draw()` ile çizilir; renkler temadan, skinler kendi kimlik renklerinden gelir.
- Süreler sabitlerde tutulur. Kare hızından bağımsızdır (`delta` ile ilerler).
- Duraklatmada durur.

### 7.1 Düğmeler
- **Hak geldiğinde (`HAZIR`'a geçiş):**
  - dolum halkası kapanır, düğme 0,25 sn'de %115'e büyüyüp geri döner (ease-out-back);
  - etrafından bir kez halka dalgası yayılır;
  - ardından nefes alır: 1,6 sn periyotla %100–106 ve parlaklık.
- **Basıldığında:** düğme %90'a çöker ve geri gelir. Düğmeden arenadaki çekirdeğe doğru kısa, ince bir ışık
  izi çizilir (0,2 sn) ve kalkan belirmesi onun bitişiyle başlar.
- **Kilit açılışı** (kademe 2 ve 4'te düğme ilk görünür, `DOLUYOR` durumunda):
  - düğme alttan 0,4 sn'de kayarak ve saydamlıktan gelir;
  - üstünde "AÇILDI" etiketi 1,2 sn görünür (`tr()`);
  - öğretici burada değil, yetenek ilk kullanılabilir olunca açılır (§6.6).

### 7.2 Yükler (kademe 3+)
- Tam kalkan halkası 4 çeyreğe bölünmüş olarak düşünülür. Her yük **bir yönden** (sırayla üst, sağ, alt,
  sol) gelir.
  - Bugünkü `_kazanma_birlesmesi_ciz`'in **tek parçalık** hali: o yönde ekran kenarından gelen skinli bir
    `KalkanCizim` kopyası, ease-in-out ile 0,35 sn'de halkaya oturur.
  - Oturduğu anda o çeyrek **kalıcı olarak** daha parlak ve kalın çizilir. Böylece yük sayısı
    arenada da okunur.
  - Çeyrek kısa bir kıvılcım verir ve `yuk_N` sesi çalar.
- **4. yük (`HAZIR`):** 4. parça oturunca bugünkü Kurtarıcı güçlenme parıltısı ve halka dalgası oynar.
  - Ayrıca 0,15 sn'lik çok hafif bir ekran sarsıntısı olur (mevcut efekt varsa).
  - Patlamaya hazır kalkan bundan sonra bugünkü "güçlü" görünümüyle döner ve nabız atar.
- **Kalkan kırılınca** parlak çeyrekler söner (bugünkü kırılma animasyonu aynen).
- **Patlama:** bugünkü skinli 4 parça Kurtarıcı patlaması aynen kalır.

### 7.3 Ulti
- **Açılış (0,35 sn):**
  - çekirdekten baloncuk yarıçapına doğru büyüyen yumuşak bir küre çizilir, kenarında ince bir parlak çizgi
    olur;
  - aynı anda ekranın geri kalanı hafifçe kararır (yarı saydam tema rengi örtü, en fazla %25);
  - `ulti_ac` sesi çalar.
- **Süre boyunca:**
  - baloncuğun kenarı yavaşça dalgalanır (2–3 sinüs bindirmesi);
  - içinde birkaç soluk, yavaş dönen eşmerkezli halka zaman motifini verir;
  - baloncuğa giren oklar yavaşladıkça arkalarında uzayan **soluk bir iz** bırakır ve rengi hafifçe
    soğuk tona kayar (tema anahtarı).
- **Kopya kalkan:** kalkanın skininde bir `KalkanCizim` kopyası 0,3 sn'de kalkan yarıçapından
  `KOPYA_MENZIL × kalkan_yaricapi`'na gider (ease-out). Saydamlığı 1'den 0'a iner, hafifçe büyür ve
  arkasında kısa bir iz bırakır. Sildiği her ok, mevcut blok kıvılcımını verir.
- **Bitiş uyarısı:** son 1 sn'de baloncuk kenarı hızlanarak yanıp söner.
- **Bitiş (0,3 sn):** baloncuk dışa doğru hızla, ekran kenarına kadar genişleyip saydamlaşır (pop).
  Geçtiği oklar mevcut blok kıvılcımıyla dağılır, örtü kalkar ve `ulti_bitis` sesi çalar.
- **Nefes (1,0 sn):** ekran sakindir. Kalkan ve çekirdek yumuşak bir parıltıyla durur, son 0,5 sn'de
  nabız hızlanır, ardından oklar yeniden gelir.

### 7.4 Kademe şeridi
- Şerit soldan dolar. Eşiğe gelince ikon kilidini kırar: kilit iki parçaya ayrılıp düşer, 0,4 sn.
- Bu, düğmenin kilit açılışıyla aynı anda olur.

## 8. Uç durumlar ve riskler

| # | Durum | Beklenen |
|---|---|---|
| 1 | Kılpayı sayacı 24 → 27 yapar | 1 tık, sayaç 2 |
| 2 | Hak düğmedeyken bloklar sürer | Sayaç 25'te durur, ikinci hak birikmez |
| 3 | Kademe 2'de halka takılı | Tıklar yük vermez, sayaç 25'te durur |
| 4 | Kademe 2 → 3 geçerken halka takılı | O andan sonraki tıklar yük verir |
| 5 | Kıskaç halka verir, oyuncunun düğmede hakkı var | Halka varken düğme pasif; halka kırılınca hak kullanılabilir |
| 6 | Ulti sırasında yeni saldırı kartı | Kart görünür, oklar baloncukta yavaşlar |
| 7 | Ulti sırasında öğretici tetiklenmesi | Öğretici ulti bitene kadar ertelenir |
| 8 | Öğretici sırasında Q/E ya da düğme | Öğretici o düğmeyi istemiyorsa yok sayılır |
| 9 | Ulti sırasında ölüm (ör. mavi olmayan ok baloncukta yavaş da olsa çekirdeğe değer) | Normal ölüm kuralı (halka varsa yutar). Ulti iptal |
| 10 | Ulti sırasında duraklat ve devam | Donar, kaldığı yerden sürer |
| 11 | Devam (ücretsiz, mavi, tamir) | Ulti iptal, ulti dolumu korunur, hak ve yük bugünkü kurala göre |
| 12 | Bumerang oku baloncukta | Yavaşlar, kopya ya da baloncuk patlaması siler (iki varışını da) |
| 13 | Kıskaç ısırık çifti ulti sırasında | Yavaşlar. Kopya silerse eşi `esi_bloklandi` mantığı bozulmamalı. Uygulayıcı test eder |
| 14 | Aynı yöne hızlı art arda kaydırma | `KOPYA_ARALIGI` içinde ikincisi yok sayılır; tek dokunuşun tekrar eden yön olayları kopya göndermez |
| 15 | Telefonda düğme ve güvenli alan | Düğmeler güvenli alanın içinde (duman_durum genişletilir) |
| 16 | Yatay tablette seri sayacı ve kılpayı yazısıyla çakışma | Ekran görüntüsüyle kontrol |
| 17 | Test kısayoluyla bir kademeden başlama | Zorluk o kademenin skorundan başlar; yetenek kilitleri buna göre açık |
| 18 | Web masaüstü | Q/E çalışır, düğme tıklaması fareyle de çalışır |
| 19 | Dil değişimi | Bütün yeni metinler tr() ile, iki dilde |
| 20 | Tema değişimi oyun sırasında | Düğmeler yeni temayla yeniden çizilir |

**En büyük riskler**
1. **Kaydırma ile düğme çakışması:** girdi kuralı ve testleri. Tablette mutlaka elle denenir.
2. **Ulti dengesi:** fazla güçlüyse oyun kolaylaşır. Süre, yavaşlatma ve 100 blok ince ayar olarak tek
   yerde tutulur.
3. **Skora geçişin hissi:** kalibrasyon ortalamaya göre yapıldı. Çok iyi oyuncu biraz daha hızlı, yavaş
   oyuncu biraz daha yavaş zorlaşır; bu bilinçli bir sonuç.
4. **`oyun.gd`'nin büyüklüğü (2139 satır):** yeni mantık ayrı sınıflara konur, `oyun.gd`'ye yalnız
   bağlantılar eklenir.

## 9. Ayar sayıları (tek yer: `Yetenekler` ve `ZamanBaloncugu` sabitleri)

| Sabit | Değer | Not |
|---|---|---|
| `KALKAN_ESIK` | 25 | kullanıcı |
| `AZAMI_YUK` | 4 | kullanıcı |
| `KIL_PAYI_PUANI` | 3 | kullanıcı (seri 2 kalır) |
| `ULTI_ESIK` | 100 | Claude önerdi, kullanıcı onayladı |
| `KALKAN_KADEME` / `YUK_KADEME` / `ULTI_KADEME` | 2 / 3 / 4 | kullanıcı |
| `ULTI_SURE` | 5,0 sn | Claude, ince ayar |
| `ULTI_YAVAS` | **0,005 (uygulamada)**; 0,06 başlangıçtı, §6.4 kabul ölçütüne göre indirildi (kenara takılan ok 5 sn'de yarıçapın %17–24'ü) | kullanıcı: tam durmasın, durmuş kadar yavaş ama hareket sezilsin |
| `BALON_ORANI` | 2,2 × kalkan yarıçapı | Claude |
| `GECIS_BANDI` | baloncuk yarıçapının **%15'i (uygulamada)**; %25'te yolu bant aldırıyor, §6.4 hedefi kaçıyordu | Claude |
| `KOPYA_MENZIL` | 2,6 × kalkan yarıçapı | Claude: baloncuk kenarını biraz geçer |
| `KOPYA_SURE` | 0,3 sn | Claude |
| `KOPYA_ARALIGI` | 0,15 sn | Claude |
| `ULTI_NEFES` | 1,0 sn | kullanıcı: "oh be" diyebileceği hazırlanma süresi |
| `Ilerleme.ESDEGER` | §6.1 tablosu | Claude ölçtü |

## 10. Test stratejisi
- **Birim testleri:**
  - `test_ilerleme` (eşdeğer saniye, kademe skoru, uçlar);
  - `test_yetenekler` (§8'in 1–5 ve 11 numaralı satırları, kademe kilitleri, kılpayı devri, ulti dolum
    kuralları);
  - `test_zaman_baloncugu` (yavaşlatma eğrisi, kopya temizleme çeyreği, aralık);
  - `test_yetenek_dugmesi` (durumlar, yerleşim oranları);
  - Öğretici testinde Geç → saldırı gelir;
  - `test_tema` yeni anahtarları denetler.
- **`duman_oyun`:** skor ilerledikçe kademenin değiştiği; kalkan hakkı → takma → yük → patlama; ulti
  aç → kopya → bitiş.
- **`duman_durum`:**
  - düğmelerin güvenli alanda ve dikey/yatayda doğru yerde olduğu;
  - ulti sırasında duraklat ve devam;
  - ölüm ve devamda ulti iptali;
  - düğme üstünde kaydırmanın kaydırma sayıldığı.
- **Kalibrasyon doğrulaması:** Kademe 2/3/4'e ulaşma süresinin bugünkü 40/100/160 sn'ye ±%15 içinde
  kaldığını gösteren bir simülasyon testi.
- **Görsel kontrol:** her animasyon için `araclar/` altında bir görüntü üretme betiği ya da tablet
  ekran görüntüsü. Yönetici (Claude) bakar.

## 11. Ekip ve iş bölümü (yönetici: Claude)

Görevler **sırayla** yapılır: her biri bir öncekinin arayüzüne dayanıyor ve iki ajan aynı dosyaya aynı
anda yazmıyor.
- Her görev = 1 taze **uygulayıcı ajan** + 1 **görev inceleyicisi**. Sonunda **bütün değişiklik için bir
  son inceleme** (en güçlü model) yapılır.
- Kesin görev listesi ve sınırları planda belirlenir. Taslak:

| # | Görev | Ana dosyalar |
|---|---|---|
| 1 | Skora bağlı ilerleme (`Ilerleme`, `oyun.gd` `t` geçişi, `oyunu_baslat(bas_skor)` ve test kısayolları) + kalibrasyon testi | ilerleme.gd, oyun.gd, testler, araclar/olum_goruntu.gd |
| 2 | `Yetenekler` saf mantığı + testleri | yetenekler.gd |
| 3 | Kalkan akışı: oyun.gd bağlantısı, VURUS, görev sayacı, eski otomatik kazanmanın ana oyundan kalkması | oyun.gd, cifte_kalkan.gd (yalnız yorum), gorevler metni |
| 4 | Yetenek düğmesi HUD'u + yerleşim + girdi kuralı + klavye + tema anahtarları | yetenek_dugmesi.gd, hud.gd, yerlesim.gd, tema, oyun.gd girdi |
| 5 | Yük animasyonları (arena) + kademe şeridi | arena_cizim.gd, hud |
| 6 | `ZamanBaloncugu` mantığı + oyun.gd ulti akışı (yavaşlatma, kopya, bitiş, nefes, ölüm ve duraklatma) | zaman_baloncugu.gd, oyun.gd |
| 7 | Ulti görselleri (baloncuk, örtü, iz, kopya, pop) | arena_cizim.gd ya da yeni çizim dosyası |
| 8 | Öğreticiler (3 yeni) + Geç hatası + metinler | ogretici.gd, oyun.gd, metinler.csv |
| 9 | Sesler (Python üretimi) + `Ses` bağlantıları + ulti müzik filtresi | araclar/, sesler/, autoload/ses.gd |
| 10 | PLAN.md (§10a ve yeni bölüm) + duman testlerinin genişletilmesi | docs, testler |

- Sonunda yönetici (Claude) tam test koşusunu yapar, APK'yı tablete yükler ve ekran görüntüleriyle
  kontrol eder.

## 12. Uygulayıcıya bırakılanlar
- Hangi sınıfın hangi yardımcıyı kullanacağı, `oyun.gd`'deki bağlantıların tam yeri.
- Kaydırma sınıfında "dokunuşun ilk yönü" bilgisinin nasıl ekleneceği.
- Ulti müzik filtresinin teknik yolu (§6.8).

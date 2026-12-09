# Ok ve Çekirdek Ses Kimliği Tasarımı

**Tarih:** 2026-12-09
**Kapsam:** 12 ok skinine özgü 4 kademeli blok sesleri, 6 çekirdeğe özgü 4 kademeli melodik arka plan müzikleri, ayarlardan ses stili seçiminin kaldırılması ve varsayılan çekirdeğin `kristal` yapılması.

---

## 1. Amaç ve Neden

Oyundaki 12 ok skini ve 6 çekirdek skini görsel olarak birbirinden tamamen ayrışmış durumda (özel çizimler ve parçalanma efektleri mevcut), ancak tüm oklar aynı blok sesini çalıyor ve arka plan yalnızca ayarlardan elle seçilen soyut iki tınıdan (`Fiziksel` / `Neon`) ibaret.

Bu tasarımın amacı:
1. **Ses kimliğini donanıma bağlamak:** Ayarlardaki soyut `Ses Stili` seçimini kaldırıp arka plan müziğini ve ses dünyasını doğrudan seçili **Çekirdek** skinine, blok tınısını ise seçili **Ok** skinine bağlamak.
2. **Aynı notalar, farklı hisler:** Tüm 12 ok skini oyunun mevcut 16 adımlı La minör melodisini (`Muzik.MELODI`, 7 benzersiz MIDI notası: `57, 59, 60, 62, 64, 67, 69`) çalmaya devam eder, fakat her ok bambaşka bir enstrüman/dokuda tınlar.
3. **Yaşayan çekirdek müzikleri:** Her çekirdeğin arka planı tekdüze bir pad olmaktan çıkıp, kimi yerde yükselip alçalan özgün bir melodik döngüye kavuşur ve hız kademesi `1→4` arttıkça senkron biçimde katmanlanır.
4. **Başlangıç çekirdeği değişimi:** Oyunun standart çekirdeği artık **Ruh Kristali (`kristal`)** olur (ücretsiz); **Cam Kalp (`kalp`)** çekirdeği mağazadan satın alınabilir (5 Mavi Ok) hale gelir.

---

## 2. Hedefler, Kapsam Dışı ve Anti-Hedefler

### Hedefler
- **11 özel ok skini** (`su`, `sonik`, `glitch`, `karadelik`, `gunes`, `diken`, `alev`, `kristal`, `reaktor`, `nova`, `hilal`) için 7 MIDI notası × 4 hız kademesi = **308 yeni `.ogg`** blok sesi üretmek.
- **Standart ok (`kalp`)** için mevcut **Neon synth** notalarını (`sesler/neon/nota_<midi>[_<kademe>].ogg`) kullanmak.
- **6 çekirdek skini** (`kristal`, `kalp`, `alev`, `reaktor`, `nova`, `hilal`) için 4 hız kademesinde senkron katmanlanan, yükselip alçalan melodik arka plan döngüleri = **24 yeni `.ogg`** üretmek.
- Ayarlar ekranından `Ses Stili` satırını kaldırmak (`Arka Tını` Açık/Kapalı kalır).
- Olay anları (`anlar`), bitiş müzikleri (`bitis_*`) ve tek sesler (`tik`, `gecis`, `bolum_sonu`) için seçili çekirdeğin ses dünyasını (`fiziksel` veya `neon`) otomatik seçmek.
- Çekirdek varsayılanını `kristal` (0 Mavi Ok), `kalp` çekirdeğini ücretli (5 Mavi Ok) yapmak; eski kayıt dosyalarını sorunsuz taşımak.
- Nihai `.ogg` setini mühürlemeden önce tüm 12 ok ve 6 çekirdek sesinin birlikte dinlenebileceği etkileşimli bir tarayıcı önizleme sayfası (`build/ses_deneme/ok_ve_cekirdek_sesleri.html`) hazırlamak.
- Skinler mağazasında ok ve çekirdek seçerken/incelerken canlı ses önizlemesi sunmak.

### Kapsam Dışı
- Kalkan skinlerine özel ses eklemek.
- Olay anları (`ayna_ac`, `olum`, `rekor`, `girdap` vb.), bitiş müzikleri (`kaybetme_dongusu`, `bitis_*`) veya `tik`/`gecis`/`bolum_sonu` için 6 ayrı yeni set bestelemek (mevcut `fiziksel` ve `neon` setleri çekirdek eşlemesiyle kullanılır).
- Melodi dizilimini (`Muzik.MELODI`), çarpışma fiziğini, zorluk eğrisini veya zıt (Nemesis) görsel efektlerini değiştirmek.

### Anti-Hedefler (Başarısızlık Ölçütleri)
- **Akortsuz/bulanık ok notaları:** Bir ok skini efekt uğruna temel MIDI perdesini kaybederse veya hızlı saldırılarda (Fırtına, 0,11 sn aralık) çamurlaşırsa başarısızdır.
- **Armonik çatışma veya baskın arka plan:** Herhangi bir çekirdeğin arka plan melodisi blok notalarıyla disonans yaratırsa ya da blok sesini bastırırsa başarısızdır.
- **Dikiş/ritim kayması:** Hız kademesi `1→4` geçişinde veya döngü sonunda duyulur çıt/kopma/vuruş kayması kabul edilmez.
- **Kayıt bozulması:** Eski `user://ayarlar.cfg` ile oyunu açan bir oyuncunun oyunu hata vermemeli, `kristal` çekirdeği kilitli görünmemeli ve eski `ses_stili` anahtarı sessizce yok sayılmalıdır.

---

## 3. Değerlendirilen Yaklaşımlar ve Seçimler

### A. 11 Özel Ok Sesi Üretimi
1. **Yaklaşım A — Ok başına 1 kademe (77 `.ogg`, ~1,3 MB) + oyunda dinamik vurgu:** Boyut küçük kalır ama hız `1→4` tını dönüşümü sadeleşir.
2. **Yaklaşım B — Ok başına 4 kademe ayrı render (308 `.ogg`, ~5,5 MB) *(Seçilen)*:** Mevcut `nota_<midi>_<kademe>` kalıbının birebir devamı. Her ok skini 4 hız kademesinde kendine özgü harmonik/katman büyümesi kazanır, Godot tarafında ek DSP veya karmaşık miks gerekmez. Uygulama boyutundaki artış bilinçli olarak kabul edildi.
3. **Yaklaşım C — Mevcut notaların üstüne 11 kısa doku efekti (~150 KB):** Enstrüman hissi aynı kalır, "aynı notalar, farklı hisler" hedefini karşılamaz.

### B. 6 Çekirdek Arka Plan Müziği
1. **Seçenek 1 — Çekirdek başına tek dosya (6 `.ogg`):** En yalın yapı, ama hız `1→4` yükseldikçe arka plan enerjisi sabit kalır.
2. **Seçenek 2 — Çekirdek başına 1 melodik beste × 4 hız kademesi (24 `.ogg`) *(Seçilen)*:** Her çekirdek tek bir özgün yükselip-alçalan melodik besteye sahiptir; hız `1→4` yükseldikçe aynı beste çalma konumunu koruyarak (`get_playback_position()`) senkron katmanlanır.

---

## 4. Detaylı Tasarım

### 4.1. Çekirdek Varsayılanı, Fiyatlar ve Kayıt (`CekirdekCizim`, `Kayit`)

- **`scriptler/cekirdek_cizim.gd`:**
  - `VARSAYILAN: String = "kristal"`
  - `SIRA: Array[String] = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]`
  - `FIYATLAR: Dictionary = {"kristal": 0, "kalp": 5, "alev": 5, "reaktor": 6, "nova": 8, "hilal": 8}`
- **`autoload/kayit.gd`:**
  - Varsayılan sabitleri kategori bazlı ayrılır:
    - `VARSAYILAN_CEKIRDEK: String = "kristal"`
    - `VARSAYILAN_KALKAN: String = "kalp"`
    - `VARSAYILAN_OK: String = "kalp"`
    - `VARSAYILAN_SKIN` geriye dönük test/okuma kırılmaması için gerekirse kaldırılır veya `VARSAYILAN_CEKIRDEK` ile netleştirilir (tüm çağrılar açıkça kategori varsayılanını kullanır).
  - `skin_acik(kategori, ad)`:
    - `"cekirdek"` için `"kristal"` her zaman `true`, `"kalkan"` ve `"ok"` için `"kalp"` her zaman `true`.
  - `_acik_liste_yukle(deger, gecerli, varsayilan)`: Her kategorinin kendi varsayılanını her zaman açık listeye ekler.
  - **Eski kayıt uyumluluğu:** Eski bir `user://ayarlar.cfg` dosyasında `skin = "kalp"` ve `acik_skinler = ["kalp"]` kayıtlıysa, yükleme sırasında `acik_skinler` içine `"kristal"` otomatik eklenir ve `"kalp"` de listede olduğu için mevcut oyuncunun seçili `kalp` çekirdeği bozulmadan korunur. Temiz yeni kurulumda `acik_skinler = ["kristal"]` ve `skin = "kristal"` başlar.
  - `ses_stili` alanı `Kayit`'tan kaldırılır; eski `ayarlar.cfg` dosyasında `ayarlar/ses_stili` anahtarı varsa `yukle()` sırasında görmezden gelinir, hata üretmez.
- **Kalkan ve Ok varsayılanları değişmez:** Her ikisinde de `kalp` ücretsiz varsayılan olarak kalır.

### 4.2. Çekirdek → Ses Dünyası Eşlemesi ve Ayarlar (`Ses`, `AyarlarEkrani`)

- **Olay anları (`anlar`), bitiş müzikleri (`bitis_*`) ve tekler (`tik`, `bolum_sonu`, `gecis`) için çekirdek → stil eşlemesi:**

| Çekirdek | Olay / Bitiş Stili | Gerekçe |
|---|---|---|
| `kristal` *(varsayılan)* | `fiziksel` | Cam/çan dünyası |
| `hilal` | `fiziksel` | Sakin, akustik gece tınısı |
| `alev` | `fiziksel` | Organik, sıcak tını |
| `kalp` | `neon` | Klasik neon cam kalp kimliği |
| `reaktor` | `neon` | Elektronik / plazma enerjisi |
| `nova` | `neon` | Parlak kozmik synth |

- **`arayuz/ayarlar_ekrani.gd`:**
  - `SES_STILI` satırı, `_stil_butonlari`, `ses_stili_butonu()` ve `_ses_stili_sec()` kaldırılır.
  - `ARKA_TINI` (Açık / Kapalı) satırı aynen kalır ve çekirdek arka plan müziğini açıp kapatır.
- **`ceviri/metinler.csv`:**
  - Kullanılmayan `SES_STILI`, `SES_STILI_FIZIKSEL`, `SES_STILI_NEON` satırları kaldırılır (`test_ceviri.gd` güncellenir).
- **`autoload/ses.gd`:**
  - Yeni durum alanları:
    - `cekirdek: String = CekirdekCizim.VARSAYILAN` (`"kristal"`)
    - `ok_skin: String = OkCizim.VARSAYILAN` (`"kalp"`)
  - `stil` artık doğrudan kullanıcı ayarı değil, seçili çekirdeğin türetilmiş ses dünyasıdır (`CEKIRDEK_STILLERI[cekirdek]` → `"fiziksel"` veya `"neon"`).
  - `cekirdek_sec(yeni: String) -> void`:
    - Geçersizse yok sayar.
    - `cekirdek = yeni` ve `stil = cekirdek_stili(yeni)` günceller.
    - Arka plan (`_pad_istendi`) açıksa hemen yeni çekirdeğin mevcut `kademe` döngüsüne çapraz geçer (`pad_baslat()`).
    - Bitiş müziği (`_kaybetme_istendi`) çalıyorsa yeni stile geçer (`kaybetme_baslat(_kaybetme_turu)`).
  - `ok_skin_sec(yeni: String) -> void`:
    - Geçersizse yok sayar; `ok_skin = yeni` ayarlar.
  - `ok_onizle(skin_adi: String, midi: int = 64, kademe_: int = 1) -> void`:
    - Skinler mağazasında tıklanan okun örnek bir notasını çalar (mevcut `ok_skin` state'ini bozmadan, kilitli oklar dahil!). Menü kısık seviyesi yerine mağazada net duyulacak bir seviyede (tam veya `MENU_NOTA_DB` — karar: normal/net seviye, `0.0 dB` tabanıyla `duzey` uygulanarak çalınır ki kullanıcı satın almadan önce tınıyı net duysun).
  - `blok() -> void`:
    - `muzik.blok_notasi()` ile sıradaki MIDI notasını alır.
    - `ok_skin == "kalp"` ise `res://sesler/neon/<nota_adi(midi, kademe)>.ogg` çalar.
    - Diğer 11 ok skininde `res://sesler/oklar/<ok_skin>/nota_<midi>_<kademe>.ogg` çalar.
  - `pad_baslat() -> void`:
    - Artık `res://sesler/cekirdek/<cekirdek>/arka_<kademe>.ogg` dosyasını döngüyle çalar.
    - Çekirdek değiştiğinde `konum = 0.0`'dan başlar (farklı besteler); aynı çekirdekte yalnızca `kademe` değiştiğinde önceki oynatıcının `get_playback_position()` konumundan başlar (aynı bestenin 4 katmanı birebir hizalıdır!).
  - `saldiri_degisti() -> void`:
    - `muzik.akor_ilerlet()` çağrısını korur (olay anları `kart`, `hak`, `ayna_ac`, `ping`, `pong`, `girdap`, `olum` 4 akordan çeşitleme almaya devam eder), ancak arka plan müziği kendi 8 ölçülük akor yürüyüşüne sahip olduğu için `pad_baslat()` aynı dosyayı gördüğünde kesinti yapmaz.
  - `scriptler/oyun.gd`:
    - `_ready()` / `_skinleri_uygula()` içinde `Ses.cekirdek_sec(Kayit.skin)` ve `Ses.ok_skin_sec(Kayit.ok_skin)` senkronize edilir.
    - `_skin_degisti()` tetiklendiğinde bu senkronizasyon otomatik çalışır.
- **`arayuz/skinler_ekrani.gd` ve `autoload/ses.gd` (Mağaza Dinleme Modu — *tasarım kararı*):**
  - Skinler ekranı açıkken menüdeki arka plan demo oklarının `Ses.blok()` sesleri geçici olarak susturulur (oyuncunun incelediği ok veya çekirdek sesini bastırmasın diye).
  - Skinler ekranı açıkken çekirdek arka plan müziği menüdeki çok kısık `-22 dB` seviyesinden net dinlenebilir bir düzeye çıkarılır: `cekirdek` sekmesinde `-4 dB` (müzik önde), `ok` ve `kalkan` sekmelerinde `-10 dB` (ok önizlemesine nazik eşlik). Ekran kapanınca normal menü düzeyine (`-22 dB`) ve kayıtlı çekirdeğe döner.
  - **Kilitli ve bakiyesi yetmeyen skinler dahil önizleme (*tasarım kararı*):**
    - `ok` sekmesinde herhangi bir ok kartına dokunulduğunda (açık, satın alınabilir veya bakiyesi yetersiz kilitli olsun) `Ses.ok_onizle(ad)` çağrılır; arka arkaya dokunuşlarda `[64, 62, 60, 67, 69]` kısa döngüsünden sıradaki notayı çalar. Bakiyesi yetmeyen kartlar satın alma onayına girmez ama sesini dinletir.
    - `cekirdek` sekmesinde açık bir çekirdek seçildiğinde `skin_degisti` → `Ses.cekirdek_sec(ad)` ile kalıcı geçer. Kilitli bir çekirdeğe (bakiye yetsin veya yetmesin) dokunulduğunda geçici `_onizlenen_cekirdek` olarak `Ses.cekirdek_sec(ad)` ile müziği canlı dinletilir; başka sekmeye geçilince veya ekran kapanınca `Ses.cekirdek_sec(Kayit.skin)` ile kayıtlı çekirdeğe dönülür.

### 4.3. 6 Çekirdek Arka Plan Müziği (Melodik + 4 Hız Kademesi)

- **Ortak teknik kurallar:**
  - **Ton:** La minör (`A minor` doğal minör: A, B, C, D, E, F, G — `Muzik.MELODI` ile %100 armonik uyum, disonans yok).
  - **Tempo & Süre:** `120 BPM` (`1 vuruş = 0,5 sn`), **32 vuruş = 8 ölçü = tam 16,000 saniye** (`705.600` örnek @ 44.1 kHz).
  - **Dikişsiz döngü:** `ant_dongusu()` yöntemindeki gibi 3 tur sentezlenip ortadaki 2. tur (`[n_tur : 2 * n_tur]`) kesilir; yankı kuyrukları döngü başına doğal taşar, sıfır çıt/dikiş.
  - **Hacim dengesi:** Blok notalarının önünde kalmayacak şekilde mevcut `pad_*` RMS/tepe bandında mikslenir (menüde mevcut `MENU_PAD_DB = -22 dB` otomatik uygulanır).
  - **Dosya adı:** `sesler/cekirdek/<cekirdek>/arka_<kademe>.ogg` (`kademe` ∈ `1..4`).
- **4 Hız Kademesi Katman Mimarisi (her çekirdek için aynı 16 sn zaman çizelgesinde):**
  - **Kademe 1:** Temel atmosferik pad + yükselip alçalan ana melodik motif (sakin, nefes alan, seyrek).
  - **Kademe 2:** Bas yürüyüşü / yumuşak nabız eklentisi + ana motifin biraz daha sıcak/belirgin tınısı.
  - **Kademe 3:** İkincil hareket katmanı (arpej veya karşı-motif) + filtre açıklığı artışı.
  - **Kademe 4:** Tam enerji — zengin üst harmonikler + hafif ritmik nabız/tıkırtı vurgusu.
- **6 Çekirdeğin Müzikal Kimlikleri *(La minör doğal dizisiyle %100 uyum için majör `E` yerine `Em` veya açık beşli `E5` kullanılır — tasarım kararı)*:**
  1. **`kristal` (Ruh Kristali):** `Am – F – C – G – Am – F – Dm – G` yürüyüşü; berrak cam pad üzerinde yükselen-alçalan çelesta/cam çanı motifi; üst kademelerde kristal kırılım arpeji.
  2. **`kalp` (Cam Kalp):** `Am – F – C – G – F – C – Dm – Em` yürüyüşü; sıcak analog neon pad, çift vuruşlu kalp-nabzı hissi ve nostaljik synthwave yükselip-alçalan melodi çizgisi.
  3. **`alev` (Alev Çekirdeği):** `Am – G – F – E5 – Am – G – F – G` yürüyüşü; sıcak kavruk alt gövde, tutkulu ve ateş gibi sıçrayıp inen organik/telli motif; üst kademelerde harlı bas darbesi (`E5` açık beşlisi `G#` içermediği için ok melodisindeki `G` ile hiç çatışmaz).
  4. **`reaktor` (Plazma Reaktörü):** `Am – Am – F – G – Am – C – Dm – E5` yürüyüşü; kontrollü elektronik plazma uğultusu ve ölçülü çıkıp inen siber-synth sekans motifi; üst kademelerde endüstriyel nabız.
  5. **`nova` (Süpernova):** `Am – C – G – F – Am – C – G – Em` yürüyüşü; geniş kozmik shimmer pad ve göğe yükselen geniş aralıklı yıldız motifi; üst kademelerde parlak arpej dalgası.
  6. **`hilal` (Gece Hilali):** `Am – Em – F – C – Dm – Am – G – Em` yürüyüşü; huzurlu gece noktürnü, arp/flüt tınılı nazikçe yükselip alçalan dalga motifi; üst kademelerde bile hipnotik, yumuşak akış.

### 4.4. 12 Ok Skininin Blok Sesleri (Aynı 7 Nota, 12 Farklı His)

- **MIDI notaları:** `[57, 59, 60, 62, 64, 67, 69]` (7 nota).
- **Dosya yolları:**
  - `kalp` (standart ok): `sesler/neon/nota_<midi>.ogg` (kademe 1) ve `sesler/neon/nota_<midi>_<kademe>.ogg` (kademe 2–4) — mevcut dosyalar korunur.
  - 11 özel ok: `sesler/oklar/<ok_skin>/nota_<midi>_<kademe>.ogg` (`kademe` ∈ `1..4`, toplam 308 dosya).
- **Ortak sentez kuralları:**
  - Atak süresi 2–6 ms (blok anı gecikmesiz hissedilmeli); gövde ve temel frekans (`midi_hz`) net; kuyruklar hızlı Fırtına saldırısında bile çamurlaşmayacak uzunlukta.
  - Kademe `1→4` yükseldikçe güç çarpanı (`1.0 → 1.20`), parlaklık/harmonik zenginliği artar; kademe 3'te gövde/alt destek, kademe 4'te karakterine uygun üst parıltı veya keskin vurgu eklenir.
  - Tepe ve algılanan ses yüksekliği (RMS/loudness) tüm 12 ok arasında dengelenir ki bir oku takınca oyun aniden kısık veya aşırı yüksek olmasın.
- **11 Özel Okun Ses Karakterleri:**
  1. **`su`:** Akışkan damla/marimba — çok kısa yukarı perde kayması (su damlası "blup") + yuvarlak ahşap/sıvı gövde + hafif su sıçraması filtresi.
  2. **`sonik`:** Rezonanslı sonar/ses dalgası — temiz temel sinüs + titreşen harmonik dalga modülasyonu ("ping-rezonans").
  3. **`glitch`:** 8-bit dijital chiptune — merdivenli/bit-crushed darbe-kare dalgası + mikro dijital çıtırtı.
  4. **`karadelik`:** Derin boşluk emişi — alt oktav destekli yoğun alçak-geçiren süpürme + çekiş hissi veren koyu rezonans.
  5. **`gunes`:** Görkemli sıcak pirinç/altın pluck — zengin sıcak harmonikler + parlak güneş açılışı.
  6. **`diken`:** Keskin metalik tel/iğne çekişi — çok hızlı keskin atak (plucked tel/harpsichord hissi), kuru ve batıcı sönüm.
  7. **`alev`:** Harlı, kıvılcımlı sıcak synth — hafif doygun (soft-clipped) sıcak dalga + kısa ateş çıtırtısı atağı.
  8. **`kristal`:** Saf elmas/cam çınlaması — parlak armonik cam/çan harmonikleri + keskin cam tıkırtısı + şeffaf üst parıltı.
  9. **`reaktor`:** Plazma FM darbesi — frekans modülasyonlu metalik-elektronik enerji vuruşu + kısa ark cızırtısı.
  10. **`nova`:** Kozmik yıldız parıltısı — parlak üst oktav shimmer + ışıltılı synth-çan karışımı.
  11. **`hilal`:** Kadifemsi gece arpı — yumuşak, yuvarlak, nefesli arp/flüt çekişi + sakin yankı kuyruğu.

### 4.5. Eski Dosyaların Temizliği *(2. Aşamada — dinleme onayından sonra)*

- `sesler/fiziksel/pad_*.ogg` (16 dosya) ve `sesler/neon/pad_*.ogg` (16 dosya): Artık kullanılmıyor → 2. aşamada silinir.
- `sesler/fiziksel/nota_*.ogg` (28 dosya): Artık hiçbir ok tarafından kullanılmıyor → 2. aşamada silinir.
- `sesler/neon/nota_*.ogg` (28 dosya): Standart `kalp` oku tarafından kullanılmaya devam eder → korunur.
- `sesler/{fiziksel,neon}/` altındaki tüm `anlar`, `tekler` ve `bitis_*` / `kaybetme_dongusu` dosyaları: Çekirdek eşlemesiyle kullanılmaya devam eder → korunur.
- **Toplam dosya ve boyut tahmini:**
  - Kaldırılan (2. aşama): 60 dosya (~2,1 MB)
  - Eklenen (1. aşama): 308 ok notası (~5,5 MB) + 24 çekirdek arka planı (~3,5–4,5 MB) = 332 yeni dosya (~9–10 MB)
  - Toplam `sesler/` boyutu: ~12,5–13,5 MB (oyun paket büyümesi kabul edildi).

### 4.6. İki Aşamalı Geçiş ve Dinleme Onay Kapısı (`build/ses_deneme/ok_ve_cekirdek_sesleri.html`)

Uygulama kesin olarak **iki aşamada** ilerler:

- **1. Aşama — Sentez + Dinleme ve İnce Ayar (Onay Kapısı):**
  - Mevcut Godot koduna, testlere ve eski 60 `.ogg` dosyasına **hiç dokunulmaz** (oyun ve mevcut testler %100 çalışır kalır).
  - `araclar/ses_uret.py` içine 11 ok (308 `.ogg`) ve 6 çekirdek (24 `.ogg`) sentezleyicileri eklenir ve yeni dosyalar `sesler/oklar/` ve `sesler/cekirdek/` altına üretilir.
  - Etkileşimli tarayıcı dinleme sayfası (`build/ses_deneme/ok_ve_cekirdek_sesleri.html`) hazırlanır:
    - **Çekirdek seçici (6 çekirdek)** + **Hız Kademesi seçici (1–4)** + Çal/Durdur (döngü konumunu koruyarak anlık kademe geçişi).
    - **Ok seçici (12 ok)** + "Tek Nota", "16 Notalık Melodi", "Hızlı Fırtına" ve **"Seçili Çekirdek Üstünde Koşu Önizlemesi"** butonları.
  - **Durma noktası:** Kullanıcı tarayıcıda tüm sesleri dinleyip ince ayar isteklerini bildirir ve ses setini onaylar.
- **2. Aşama — Godot Entegrasyonu, Testler ve Temizlik (1. Aşama Onayından Sonra):**
  - `CekirdekCizim`, `Kayit`, `Ses`, `AyarlarEkrani`, `SkinlerEkrani`, `Oyun` ve `ceviri/metinler.csv` güncellenir.
  - Kullanılmayan eski 60 `.ogg` dosyası (`pad_*.ogg`, `fiziksel/nota_*.ogg`) silinir ve `ses_uret.py --denetle` yeni envantere göre güncellenir.
  - Tüm birim ve duman testleri güncellenip yeni testler eklenerek çalıştırılır.

---

## 5. Uygulayıcıya (Builder) Bırakılanlar

- `araclar/ses_uret.py` içindeki her ok ve çekirdek sentez fonksiyonunun tam DSP katsayıları (kesim frekansları, Q, harmonik oranları, miks seviyeleri, loudness eşitleme katsayıları) ve üretim hızı için opsiyonel CLI filtreleri (`--sadece-oklar`, `--sadece-cekirdek`, `--denetle`).
- `build/ses_deneme/ok_ve_cekirdek_sesleri.html` sayfasının arayüz detayları (üretilen `.ogg`'leri doğrudan veya yerel HTTP sunucusuyla çalacak biçimde).
- Mevcut birim/duman testlerinin (`test_ses.gd`, `test_kayit.gd`, `test_cekirdek.gd`, `test_ceviri.gd`, `duman_durum.gd`) yeni varsayılan (`kristal`), kaldırılan `SES_STILI` ayarı ve yeni dosya yollarına göre güncellenmesi + yeni ses/önizleme testlerinin eklenmesi.
- `araclar/ses_uret.py --denetle` doğrulama listesinin yeni dosya envanteriyle güncellenmesi.

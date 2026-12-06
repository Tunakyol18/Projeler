# TheShield 3. Aşama: Saldırı Kimlikleri ve Çifte Kalkan — Uygulama Planı

> **Ajanlar için:** GEREKLİ ALT YETENEK: superpowers:subagent-driven-development (önerilen) veya
> superpowers:executing-plans. Her görevden sonra **tablet testi için durulur**; kullanıcı onaylayınca
> commit. Adımlar `- [ ]` kutularıyla takip edilir.

**Hedef:** Her saldırıya ekranda tanınan bir davranış (açılı/sarmal yollar, ters ışık, duyuru,
eş zamanlı ısırıklar) ve oyuncunun ne zaman harcayacağına kendisinin karar verdiği çifte kalkanı eklemek.

**Mimari:** Okun **vuruş yönü** (4 yönden biri) çarpışmayı ve adilliği belirlemeye devam eder; yeni
saf `OkYolu` sınıfı yalnızca çizim açısını (`kayma`) hesaplar. Saldırı tanımları yeni isteğe bağlı
alanlar kazanır (`yol`, `isik`, `duyuru`, `adet`, `isirik`, `adimlar_kolay`); `Saldiri.ac` bunları
adım sözlüklerine açar, `SaldiriAkisi` yeni olayları (`duyuru`) ve eş zamanlı çiftleri üretir.
Halka sayacının yerini saf `CifteKalkan` alır; oyun ona göre karşı kalkanı açar/kapatır.

**Teknoloji:** Godot 4.7.2, GDScript.

**Spec:** [docs/PLAN.md](PLAN.md) §13 (ve geçerliliğini koruyan §5, §7, §11, §12).

## Genel Kısıtlar

- Sabit piksel koordinatı yok (§5.4); renkler yalnızca `Tema.renk()`; ekran metni `tr()` (TR + EN); görseller `_draw()`; yeni PNG yok.
- Çarpışma mesafe + **vuruş yönü** (§7). Yol yalnızca çizimi değiştirir; varış süresi tüm yollarda aynı.
- Adillik varışa ve vuruş yönüne göre: farklı yön ≥ **0,25 sn**, aynı yön ≥ **0,12 sn**. Tek istisna: hakla gelen Kıskaç'ın karşılıklı eş zamanlı çifti (§13.8).
- Çifte kalkan: **40 blokta 1 hak** (en fazla 1, hak varken sayaç durur), açıkken **5 sn** veya karşı tarafta **3 blok** (önce olan), açılmazsa hak bir vuruşu yutar.
- Açılı sapma en fazla **±30°**; sarmal **yarım tur**, yolun yarısında (`SARMAL_BITIS_ORANI = 0.5`) tamamlanır; sarmal saldırıların süre çarpanı **1,5**.
- Fırtına süre çarpanı **0,83**; Kuşatma kolay hali **5 ok, bekleme 0,6, süre 2,0**, tam hali **120. sn**'den; Kıskaç haksız aralığı **0,4 → 0,25 sn** (zorluk eğrisiyle, 180. sn'de taban).
- Ayar sayıları kendi sınıfının başında `const` olarak durur (tek yer kuralı).
- Adlar ve yorumlar Türkçe. Komutlar [CLAUDE.md](../CLAUDE.md)'deki gibi; her görev sonunda `calistir.gd` → `TUMU GECTI`, `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`.
- Commit yalnızca kullanıcı tablette onaylayınca.

## İnceleme Odağı

1. **Çifte kalkan açıkken pause:** Süre duraklamada akmamalı, devamda kaldığı yerden sürmeli. → Görev 1 `duman_durum` senaryosu.
2. **Çifte kalkan açıkken ölüm veya Tekrar:** Yeni oyunda karşı kalkan kapalı, hak yok, sayaç 0 olmalı. → Görev 1 `duman_durum` senaryosu.
3. **Çifte kalkan açıkken üçüncü taraftan gelen ok:** Hak harcandığı için öldürmeli. → Görev 1 `test_acikken_hak_yok` + `test_karsi_kalkan_sadece_karsi`.
4. **Hak varken yolda iki karşılıklı çift:** Hak yalnızca bir oku yutabildiği için ikinci çift eş zamanlı gelmemeli. → Görev 4 `test_cift_karsilanir`.
5. **Ping-Pong duyurusu sırasında pause:** Duyuru kaldığı ışıktan sürmeli, oklar duyurudaki sırayla gelmeli. → Görev 3 `test_duyuru_sirasi_oklarla_ayni` (akış yalnızca `ilerle` ile ilerler).

---

### Görev 0: Önceki işin kaydı ve dal

- [ ] **Adım 1:** Kullanıcıya sor: 2. aşama Görev 3 (ok başına hız, Kuşatma, sarı ok) ve saldırı ağırlıkları commit edilsin mi? Onaylarsa `saldirilar` dalında commit et; PLAN.md §11.11'de Görev 3'ü ve ağırlıkları işaretle.
- [ ] **Adım 2:** `git switch -c saldiri-kimlikleri`. `git branch` çıktısında `* saldiri-kimlikleri`.

---

### Görev 1: Çifte kalkan + hak (halkanın yerini alır)

**Dosyalar:**
- Oluştur: `scriptler/cifte_kalkan.gd`, `testler/test_cifte_kalkan.gd`, `arayuz/cifte_kalkan_butonu.gd`
- Sil: `scriptler/halka_sayaci.gd`, `testler/test_halka.gd`
- Değiştir: `scriptler/yon.gd`, `scriptler/carpisma.gd`, `testler/test_carpisma.gd`, `scriptler/kalkan.gd`, `arayuz/hud.gd`, `arayuz/hud.tscn`, `autoload/ses.gd`, `scriptler/oyun.gd`, `testler/duman_oyun.gd`, `testler/duman_durum.gd`

**Arayüzler — Üretir:**
- `Yon.ters(y: int) -> int` → `(y + 2) % 4`.
- `class_name CifteKalkan extends RefCounted`: `const GEREKEN_BLOK := 40`, `const SURE := 5.0`, `const AZAMI_BLOK := 3`; `var sayac := 0`, `var hak_var := false`, `var acik := false`, `var kalan_sure := 0.0`, `var kalan_blok := 0`;
  - `func blok_kaydet() -> bool` — hak bu blokla yeni kazanıldıysa true; hak varken sayaç durur (açıkken sayar).
  - `func ac() -> bool` — hak varsa ve kapalıysa: hak gider, sayaç 0, açılır, `kalan_sure = SURE`, `kalan_blok = AZAMI_BLOK`.
  - `func ilerle(delta: float) -> bool` — açıksa süre düşer; bu çağrıda kapandıysa true.
  - `func karsi_blok() -> bool` — `kalan_blok` bir azalır; 0 olup kapandıysa true.
  - `func hakki_kullan() -> bool` — hak varsa (halka rolü) tüketir, sayaç 0, true.
- `Carpisma.Sonuc` sonuna `KARSI_BLOK` eklenir; `static func kontrol(mesafe: float, ok_yonu: int, kalkan_yonu: int, arena: Arena, karsi_acik := false) -> int` — kalkan yarıçapında `ok_yonu == Yon.ters(kalkan_yonu)` ve `karsi_acik` ise `KARSI_BLOK`.
- `Kalkan`: `var karsi_oran := 0.0`, `func karsi_goster(oran: float) -> void` — 0 = yok; 0–1 arası karşı yay solarak/incelerek çizilir (renk `Tema.renk("kalkan")`).
- HUD: `signal cifte_kalkan_istendi`, `func cifte_kalkan_hazir(hazir: bool) -> void`; `CifteKalkanButonu` (Button, `focus_mode = 0`) sağ altta, duraklat butonuyla aynı boyutta ve aynı kenar boşluklarıyla (anchor sağ-alt); iki karşılıklı yay çizer, hazırken tam opak, değilken soluk ve `disabled`. Yalnızca OYUN durumunda görünür.
- `Ses.SESLER["cifte_ac"] = { "dosya": "res://sesler/blok.wav", "perde": 1.25 }`.
- `oyun.gd`: `var cifte := CifteKalkan.new()` (`halka` yerine), `func cifte_kalkan_ac() -> void` (yalnızca OYUN'da; HUD sinyali ve **Boşluk** tuşu çağırır). Hak kazanılınca `arena_cizim.halka_kazanildi()` + `hud.cifte_kalkan_hazir(true)` + `halka_kazan` sesi; açılınca `arena_cizim.halka_sifirla()` + `kalkan.karsi_goster(1.0)` + `cifte_ac` sesi; hak vuruşu yutunca bugünkü halka kırılma yolu. Her karede (yalnızca OYUN) `cifte.ilerle(delta)` ve `kalkan.karsi_goster(cifte.kalan_sure / CifteKalkan.SURE if cifte.acik else 0.0)`. `KARSI_BLOK` skor ve `blok_kaydet` açısından `BLOK` gibi, ayrıca `cifte.karsi_blok()`. `_sahneyi_temizle` karşı kalkanı ve butonu sıfırlar.

- [ ] **Adım 1: Testleri yaz** (`test_cifte_kalkan.gd`, `test_carpisma.gd`):
  - `test_40_blokta_hak`: 39 blokta `blok_kaydet()` false ve `hak_var` false; 40.'da true.
  - `test_hak_varken_sayac_durur`: 40 bloktan sonra 30 blok daha → hep false, `sayac` değişmez.
  - `test_ac`: hak yokken `ac()` false; hak varken true, `acik`, `hak_var == false`, `sayac == 0`, `kalan_sure == 5.0`, `kalan_blok == 3`; açıkken ikinci `ac()` false.
  - `test_sure_dolunca_kapanir`: açıp `ilerle(4.9)` → false ve açık; `ilerle(0.2)` → true ve kapalı.
  - `test_uc_karsi_blokta_kapanir`: 2 `karsi_blok()` false, 3.'sü true ve kapalı.
  - `test_acikken_hak_yok`: açtıktan sonra `hakki_kullan()` false.
  - `test_acikken_bloklar_yeni_hakka_sayar`: açtıktan sonra 40 blok → yeni hak.
  - `test_hak_vurusu_yutar`: hak varken `hakki_kullan()` true, sonra false; ardından 40 blokta yeni hak.
  - `test_karsi_kalkan_sadece_karsi` (`test_carpisma.gd`, 720×720): `kontrol(79.0, SOL, SAG, arena, true) == KARSI_BLOK`; `kontrol(79.0, SOL, SAG, arena, false) == DEVAM`; `kontrol(35.0, YUKARI, SAG, arena, true) == VURUS`; `kontrol(79.0, SAG, SAG, arena, true) == BLOK`.
  - `test_ters_yon` (`test_carpisma.gd`): `Yon.ters` dört yön için karşısını verir.
- [ ] **Adım 2:** `--import` sonra `calistir.gd` → yeni testler KALDI (script yok).
- [ ] **Adım 3:** `CifteKalkan`, `Yon.ters`, `Carpisma` uzantısı; `halka_sayaci.gd` ve `test_halka.gd` silinir. `calistir.gd` → TUMU GECTI.
- [ ] **Adım 4:** Kalkan çizimi, buton + HUD, ses, `oyun.gd` bağlantıları, Boşluk tuşu.
- [ ] **Adım 5: Duman testleri:** `duman_oyun.gd` halka senaryosu `CifteKalkan.GEREKEN_BLOK` ve `sahne.cifte.hak_var` ile güncellenir (40 blokta hak + halka görünür; ilk kaçış hakkı yer, oyun sürer; ikinci kaçış biter). `duman_durum.gd`'ye: hak verip (`sahne.cifte.hak_var = true`) `cifte_kalkan_ac()` → pause → 2 sn bekle → `kalan_sure` değişmemiş; `oyunu_baslat()` → `cifte.acik == false`, `cifte.hak_var == false`, `kalkan.karsi_oran == 0.0` (Kalkan bu değeri `var karsi_oran` olarak tutar). Üç komut da yeşil.
- [ ] **Tablet testi:** 40 blokta kalbin etrafında halka belirir ve sağ alttaki buton parlar. Butona basınca kalkanın karşısında ikinci kalkan çıkar, kalkanla birlikte döner, ~5 sn'de solarak kaybolur ya da karşıdan 3 ok bloklayınca kapanır. Hak varken butona basmadan bir ok kaçırırsan halka kırılır, oyun sürer. Butona dokunmak kalkanı çevirmez. Masaüstünde Boşluk aynı işi yapar.
- [ ] **Adım 6:** PLAN.md §13.12 Adım 1 işaretle; onayla commit.

---

### Görev 2: Ok yolları (açılı Yağmur, sarmal Girdap ve Çifte Girdap)

**Dosyalar:**
- Oluştur: `scriptler/ok_yolu.gd`, `testler/test_ok_yolu.gd`
- Değiştir: `scriptler/arena.gd`, `scriptler/ok.gd`, `scriptler/saldirilar.gd`, `scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok_uretici.gd`, `testler/test_ok.gd`, `testler/test_saldiri.gd`

**Arayüzler — Tüketir:** `Yon.ters` (Görev 1).
**Arayüzler — Üretir:**
- `Arena.KALKAN_VARIS_ORANI := KALKAN_ORANI / DOGMA_ORANI`; `func dogma_noktasi(y: int, kayma := 0.0) -> Vector2` (açı = `Yon.aci(y) + kayma`).
- `class_name OkYolu`: `enum { DUZ, ACILI, SARMAL }`, `const ACILI_AZAMI := deg_to_rad(30.0)`;
  `static func kayma(yol: int, sapma: float, oran: float) -> float` — DUZ: 0; ACILI: `sapma`; SARMAL: `sapma * clampf((oran - Arena.KALKAN_VARIS_ORANI) / (1.0 - Arena.KALKAN_VARIS_ORANI), 0.0, 1.0)`.
- `Ok`: `var yol := OkYolu.DUZ`, `var sapma := 0.0`; `konum()` açısı ve `rotation` `Yon.aci(yon) + OkYolu.kayma(yol, sapma, oran)` kullanır (ok hep merkeze bakar). `mesafe`, `kalan_sure`, `siradaki` değişmez.
- Tanım alanı `"yol": OkYolu.ACILI | OkYolu.SARMAL` (yoksa DUZ). `Saldiri.ac` her adıma `"yol": int, "sapma": float` ekler: ACILI → `rng.randf_range(-ACILI_AZAMI, ACILI_AZAMI)` her ok için; SARMAL → `-PI` saat yönündeyse, `PI` tersindeyse (ekranda y aşağı: artan açı saat yönü); DUZ → 0.
- "uyari" olayına `"yol"`, `"sapma"` eklenir; `OkUretici` parıltıyı `arena.dogma_noktasi(yon, OkYolu.kayma(yol, sapma, 1.0))`'da çizer ve okun `yol`/`sapma`'sını ayarlar.
- Veri (`saldirilar.gd`): **YAGMUR** `"yol": ACILI`, 9 × `[0, 0.35]`. **GIRDAP** `"yol": SARMAL`, `[[0,0.7],[1,0.7],[2,0.7],[3,0.7],[0,0.7],[1,0.7]]`. **CIFTE_GIRDAP** `"yol": SARMAL`, `[[0,0.9],[2,0.85],[0,0.75],[2,0.7],[0,0.6],[2,0.55],[0,0.5],[2,0.5]]`. Ağırlıklar aynı.

- [ ] **Adım 1: Testleri yaz:**
  - `test_ok_yolu.gd`: `test_duz_kayma_yok` (her oranda 0); `test_acili_sabit` (oran 1.0 ve 0.2'de `== sapma`); `test_sarmal_yarim_tur` (`kayma(SARMAL, PI, 1.0) == PI`, `KALKAN_VARIS_ORANI`'da ve altında 0, ikisinin ortasında `PI/2`).
  - `test_ok.gd`: `test_sarmal_karsidan_dogar` (720×720, `yol = SARMAL`, `sapma = PI`, `yon = SAG`, `oran = 1.0` → `konum` ≈ `arena.dogma_noktasi(Yon.SOL)`, 0,01 tolerans); `test_acili_ok_merkeze_bakar` (`rotation` ≈ `Yon.aci(yon) + sapma + PI`).
  - `test_saldiri.gd`: `test_yagmur_acili` (Sol, 9 adım, hepsi `yon == SOL`, `yol == ACILI`, `absf(sapma) <= ACILI_AZAMI`, en az iki farklı sapma); `test_girdap_sarmal` (saat yönünde hepsi `sapma == -PI`, tersinde `PI`, yönler `[YUKARI, SAG, ASAGI, SOL, YUKARI, SAG]`); `test_duz_varsayilan` (Kuşatma adımları `yol == DUZ`, `sapma == 0`). `test_yagmur_tek_taraf` ve `test_girdap_doner_ve_tersine_doner` yeni veriye göre güncellenir/silinir.
- [ ] **Adım 2:** `--import`, `calistir.gd` → yeni testler KALDI.
- [ ] **Adım 3:** `OkYolu`, `Arena`, `Ok`, `Saldiri.ac`, olay alanları, `OkUretici`, veri. Üç komut yeşil.
- [ ] **Tablet testi:** Yağmur: oklar seçilen tarafın geniş bir alanından, farklı açılarla kalbe iner; kalkanı o tarafta tutmak hepsini bloklar, uyarı ışıkları o tarafa serpilir. Girdap: ok kalbin karşı tarafında doğar, kalbe bakarak yarım tur döner, doğduğu yerin karşısından kalkana dik çarpar; dönüş yönü saldırıdan saldırıya değişir. Çifte Girdap: sarmallar sırayla karşılıklı iki taraftan doğar. Sarı ok sarmallarda da doğru oku gösterir.
- [ ] **Adım 4:** PLAN.md §13.12 Adım 2 işaretle; onayla commit.

---

### Görev 3: Uyarı türleri (Aldatmaca'nın ters ışığı, Ping-Pong'un duyurusu)

**Dosyalar:**
- Değiştir: `scriptler/saldirilar.gd`, `scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok_uretici.gd`, `autoload/ses.gd`, `testler/test_saldiri.gd`, `testler/test_akis.gd`

**Arayüzler — Tüketir:** `Yon.ters` (Görev 1), "uyari" olayının `yol`/`sapma` alanları (Görev 2).
**Arayüzler — Üretir:**
- Tanım alanı `"isik": "ters"` → `Saldiri.ac` her adıma `"isik": Yon.ters(yon)` yazar; yoksa `"isik": yon`. "uyari" olayı `"isik"` taşır; `OkUretici` parıltıyı `isik` tarafında çizer (kayma ile), oku `yon`'dan doğurur.
- `Saldirilar.EKSEN := -2` göreli yönü: saldırının A tarafı veya karşısı, her adımda rastgele. Tanım alanı `"adet": [en_az, en_cok]` → `ac` ilk `rng.randi_range(en_az, en_cok)` adımı tutar.
- Tanım alanı `"duyuru": true`. `SaldiriAkisi.Asama` sonuna `DUYURU` eklenir; `const DUYURU_ARALIGI := 0.4`, `const DUYURU_SONRASI := 0.6`. KART bittikten sonra duyurulu saldırıda her adım için `{ "tur": "duyuru", "yon": int, "a": bool }` olayı (`a` = yön saldırının A tarafı mı) (ilk ışık hemen, sonra 0,4 sn arayla), son ışıktan 0,6 sn sonra SALDIRI başlar. DUYURU'da yeni "uyari" yok.
- `func saldiri_kur(tanim: Dictionary, t: float) -> Array` (public; bugünkü serbest bölüm sonu kurulumunu taşır, "kart" olayını döner). Serbest bölüm bunu `Saldiri.sec` ile çağırır; testler doğrudan çağırır (ileride iki kişilik modda saldıran da bunu kullanır).
- `OkUretici`: "duyuru" olayında `UYARI_SURESI` boyunca o tarafın doğma noktasında parıltı + `Ses.cal("duyuru_a" if olay["a"] else "duyuru_b")`. `Ses.SESLER`: `duyuru_a` = `tik.wav` perde 1.0, `duyuru_b` = `tik.wav` perde 1.5.
- Veri: **ALDATMACA** `"isik": "ters"`, adımlar `[[0,0.8],[1,0.8],[2,0.8],[3,0.8],[0,0.8],[1,0.8],[2,0.8]]`. **PINGPONG** `"duyuru": true`, `"adet": [5, 8]`, 8 × `EKSEN` adım, çarpanlar bugünkü (`1.0 … 0.5`).

- [ ] **Adım 1: Testleri yaz:**
  - `test_saldiri.gd`: `test_aldatmaca_ters_isik` (her adımda `isik == Yon.ters(yon)`); `test_normal_isik_kendi_yonu` (Kıskaç'ta `isik == yon`); `test_pingpong_eksen_ve_adet` (A = SAG, 50 farklı tohumda: adet 5–8, her yön `SAG` veya `SOL`, en az bir açılımda iki taraf da var).
  - `test_akis.gd`: `test_duyuru_sirasi_oklarla_ayni` — `saldiri_kur(PINGPONG tanımı, 50.0)`, sonra `ilerle(0.05, t)`: KART boyunca olay yok; ardından N "duyuru" olayı, ardışık ikisi arası 0,4 ± 0,06 sn, bu sırada "uyari" yok; son duyurudan ≥ 0,6 − 0,06 sn sonra N "uyari", yön sırası duyuru sırasıyla aynı. `test_aldatmaca_olay_isigi` — Aldatmaca kurulunca her "uyari"da `isik == Yon.ters(yon)`. `test_varislar_adil` değişmeden geçer.
- [ ] **Adım 2:** `calistir.gd` → yeni testler KALDI.
- [ ] **Adım 3:** Veri alanları, `ac`, `saldiri_kur`, DUYURU aşaması, `OkUretici` çizimi ve sesler. Üç komut yeşil.
- [ ] **Tablet testi:** Aldatmaca: ışık bir tarafta yanar, ok tam karşısından gelir (hepsi). Ping-Pong: isim kartından sonra bir eksenin iki ucunda ışıklar sesle sırayla yanar (iki taraf farklı perdede), kısa bir sessizlikten sonra oklar aynı sırayla gelir; ok sayısı 5–8 arası değişir. Duyuru ortasında pause → devam: duyuru kaldığı yerden sürer.
- [ ] **Adım 4:** PLAN.md §13.12 Adım 3 işaretle; onayla commit.

---

### Görev 4: Kıskaç ısırıkları, Kuşatma kolay/tam, Fırtına hızı

**Dosyalar:**
- Değiştir: `scriptler/cifte_kalkan.gd`, `scriptler/zorluk.gd`, `scriptler/saldirilar.gd`, `scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok_uretici.gd`, `scriptler/oyun.gd`, `testler/test_cifte_kalkan.gd`, `testler/test_saldiri.gd`, `testler/test_akis.gd`

**Arayüzler — Tüketir:** `CifteKalkan` (Görev 1), `saldiri_kur` (Görev 3).
**Arayüzler — Üretir:**
- `CifteKalkan.cift_karsilanir(varis_kalan: float, yoldaki_cift: int) -> bool` = `(hak_var and yoldaki_cift == 0) or (acik and kalan_sure >= varis_kalan and kalan_blok > yoldaki_cift)`.
- `Zorluk._ilerleme` public olur: `static func ilerleme(t: float) -> float` (çağıranlar güncellenir).
- `Saldiri.KISKAC_ARALIK_BASLANGIC := 0.4`, `KISKAC_ARALIK_TABAN := 0.25`; `static func kiskac_araligi(t: float) -> float` = `lerpf(0.4, 0.25, Zorluk.ilerleme(t))`.
- Tanım alanı `"isirik": true`: adımlar ikişer ikişer bir ısırıktır; çiftin ilk adımının çarpanı kullanılmaz, ikincisininki sonraki ısırığa kadar beklemedir. Isırığın iki oku **aynı karede** doğar.
- `SaldiriAkisi`: `var cift_karsilanir: Callable` — `(varis_kalan: float, yoldaki_cift: int) -> bool`, varsayılan hep false. Her ısırığın doğuşunda sorulur (`varis_kalan` = `UYARI_SURESI + varış süresi × KALP_YOL_ORANI`, `yoldaki_cift` = `_varislar`'da `"cift": true` işaretli, henüz varmamış çift sayısı):
  - **true** → iki ok aynı süre çarpanıyla, aynı anda varır; varış kayıtları `"cift": true`. Çift kendi içinde sınır denetiminden muaf; diğer varışlara karşı iki ok için ayrı ayrı `gereken_gecikme` hesaplanır, büyüğü ikisine birden uygulanır (ikisi birlikte ertelenir).
  - **false** → ikinci okun süre çarpanı `1.0 + kiskac_araligi(t) / (Zorluk.varis_suresi(t) × KALP_YOL_ORANI)`; yine aynı karede doğarlar, ertelemeler yine birlikte.
- `Saldiri.ac(tanim, a_tarafi, saat_yonu, rng, t := 1.0e9)`: tanımda `"adimlar_kolay"` ve `t < tanim["kolay_bitis"]` ise kolay adımları açar. `saldiri_kur` `t`'yi geçirir.
- `oyun.gd`: `uretici.baslat()`'tan sonra `uretici.akis.cift_karsilanir = cifte.cift_karsilanir`.
- Veri: **KISKAC** `"isirik": true`, `[[0,0.0],[2,1.2],[1,0.0],[3,1.2],[0,0.0],[2,1.2],[1,0.0],[3,1.2]]` (hep karşılıklı çiftler, eksen sırayla değişir). **KUSATMA** `"adimlar_kolay"`: `[[0,0.6,2.0],[2,0.6,2.0],[1,0.6,2.0],[3,0.6,2.0],[0,0.6,2.0]]`, `"kolay_bitis": 120.0`; `adimlar` bugünkü 8 adım. **FIRTINA** 6 × `[R, 0.5, 0.83]`.

- [ ] **Adım 1: Testleri yaz:**
  - `test_cifte_kalkan.gd`: `test_cift_karsilanir` — hak yokken/kapalıyken false; hak varken `(1.0, 0)` true, `(1.0, 1)` false; açık + `kalan_sure 5.0` + `kalan_blok 3` iken `(1.0, 2)` true, `(1.0, 3)` false; açık + `kalan_sure 0.5` iken `(1.0, 0)` false.
  - `test_saldiri.gd`: `test_kiskac_karsilikli_ciftler` (SAG, saat yönü: yönler `[SAG, SOL, ASAGI, YUKARI, SAG, SOL, ASAGI, YUKARI]`); `test_kusatma_kolay_ve_tam` (`t = 60` → 5 adım, çarpan 0,6; `t = 120` → 8 adım, çarpan 0,35; hepsi süre 2,0); `test_firtina_hizli` (6 adım, hepsi süre 0,83); `test_kiskac_araligi` (`t=0` → 0,4; `t=180` → 0,25). `test_kiskac_saat_yonu`, `test_kiskac_saat_yonu_tersi`, `test_sure_varsayilan_1` (Yağmur'a taşınır) güncellenir; `test_gec_oyunda_adil` `isirik` tanımlarını atlar (akış testleri kapsar); `test_kusatma_yavas` tam hali (`t` verilmeden) denetlemeye devam eder.
  - `test_akis.gd`: `test_kiskac_haksiz_arka_arkaya` — `cift_karsilanir` false, `saldiri_kur(KISKAC, 60.0)`; her ısırığın iki "uyari"sı aynı `ilerle` çağrısında; hesaplanan varışlar farkı ≥ `kiskac_araligi(60) − 0,01` ve farklı yönler için ≥ 0,25. `test_kiskac_hakli_es_zamanli` — `cift_karsilanir` true; her ısırıkta iki "uyari" aynı karede, aynı `sure`, `yon`lar birbirinin tersi. `test_varislar_adil` (varsayılan false ile) değişmeden geçer.
- [ ] **Adım 2:** `calistir.gd` → yeni testler KALDI.
- [ ] **Adım 3:** `cift_karsilanir`, `Zorluk.ilerleme`, `kiskac_araligi`, `ac`'ın `t` parametresi, akışta ısırık işleme, veri, `oyun.gd` bağlantısı. Üç komut yeşil.
- [ ] **Tablet testi:** Kıskaç: her ısırıkta karşılıklı iki ok aynı anda doğar. Hak yokken biri belirgin şekilde önce varır (sarı ok o), diğerine çevirmeye vakit kalır. Hak varken iki ok aynı anda varır: çifte kalkanı açarsan ikisi de bloklanır; açmazsan biri kalkana, diğeri hakka gider ve oyun sürer. Kuşatma 60–120 sn arası 5 okla rahat gelir, 120'den sonra bugünkü gibi. Fırtına okları belirgin şekilde hızlı.
- [ ] **Adım 4:** PLAN.md §13.12 Adım 4 işaretle, ağırlıkları tablet hissine göre ayarla; onayla commit. Ardından tüm dalın son gözden geçirmesi.

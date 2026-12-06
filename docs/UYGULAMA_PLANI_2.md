# TheShield 2. Aşama: Saldırılar — Uygulama Planı

> **Ajanlar için:** GEREKLİ ALT YETENEK: superpowers:executing-plans (kullanıcı satır içi yürütmeyi
> seçti; her görevden sonra tablet testi için durulur). Adımlar `- [ ]` kutularıyla takip edilir.

**Hedef:** Rastgele tekli okların arasına, adı ekranda beliren ve kendi içinde rastgeleliği olan
saldırı kalıpları eklemek.

**Mimari:** Saldırılar veri olarak `Saldirilar.LISTE`'de durur. Saf `Saldiri` sınıfı bir tanımı
(A tarafı + dönüş yönü ile) somut yönlere açar, bekleme sürelerini adillik sınırıyla hesaplar ve
havuzdan seçim yapar. Saf `SaldiriAkisi` serbest bölüm → isim kartı → saldırı döngüsünü zamanlar
ve "uyarı başlat" / "kart göster" olayları üretir. `OkUretici` bu olayları uyarı parıltısına ve
oklara çevirir; bugünkü kendi zamanlayıcısının yerini `SaldiriAkisi` alır.

**Teknoloji:** Godot 4.7.2, GDScript.

**Spec:** [docs/PLAN.md](PLAN.md) §11 (ve geçerliliğini koruyan 1. aşama bölümleri).

## Genel Kısıtlar

- 1. aşama kuralları: sabit piksel yok, renkler `Tema.renk()`, metinler `tr()`, mantık saf sınıflarda ve testli, Türkçe adlar.
- Göreli yön: `0` = A, `1` = sonraki, `2` = karşı, `3` = önceki, `RASTGELE := -1`. Saat yönünün tersinde `k → (4 - k) % 4`.
- Bekleme = çarpan × `Zorluk.aralik(t)`; en az **0,25 sn** (yön değişiyorsa) / **0,12 sn** (aynı yön).
- İlk serbest bölüm **10 sn**; sonrakiler `serbest_suresi(t)`: **8 sn → 3 sn**, 180 sn'de taban, smoothstep.
- İsim kartı **1,0 sn**; bu sürede yeni uyarı başlamaz, başlamış uyarılar okunu doğurur.
- Havuz girişleri: Kıskaç/Yağmur 0 sn, Girdap/Ping-Pong 45 sn, Aldatmaca/Fırtına 90 sn, Çifte Girdap 150 sn. Art arda aynı saldırı yok (havuzda tek saldırı varken hariç).
- Komutlar 1. aşamadaki gibi ([CLAUDE.md](../CLAUDE.md)); her görev sonunda `calistir.gd`, `duman_oyun.gd`, `duman_durum.gd` yeşil.
- Çalışma `saldirilar` dalında; commit yalnızca kullanıcı tablette onaylayınca.

## İnceleme Odağı

1. **Geç oyunda adillik (t ≥ 180):** Hiçbir saldırıda farklı yönlü iki ok 0,25 sn'den, aynı yönlü iki ok 0,12 sn'den yakın gelmemeli. → Görev 1 `test_gec_oyunda_adil`.
2. **Saldırı ortasında pause / ekran döndürme:** Devam edince saldırı kaldığı adımdan sürmeli, baştan başlamamalı veya atlamamalı. → Görev 1 `test_ilerlemeden_durum_degismez` + Görev 2 duman senaryosu.
3. **Saldırı ortasında ölüm veya Tekrar:** Yeni oyun yine 10 sn serbest bölümle başlamalı, yarım saldırı devam etmemeli. → Görev 1 (`OkUretici.baslat()` yeni `SaldiriAkisi` kurar) + Görev 2 duman senaryosu.
4. **Başta havuzda iki saldırı varken:** Kıskaç ve Yağmur sırayla gelir; bu beklenen davranış. → Görev 1 `test_art_arda_ayni_saldiri_yok`.
5. **Rastgele adımlar (Fırtına):** Yön her zaman geçerli bir taraf (0–3) olmalı. → Görev 1 `test_rastgele_adim_gecerli_yon`.

---

### Görev 0: Dal

- [ ] **Adım 1:** `git switch -c saldirilar` (main'den). `git branch` çıktısında `* saldirilar`.

---

### Görev 1: Saldırı mantığı ve oyuna bağlanması (isim kartı henüz görünmez)

**Dosyalar:**
- Oluştur: `scriptler/saldirilar.gd`, `scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `testler/test_saldiri.gd`, `testler/test_akis.gd`
- Değiştir: `scriptler/ok_uretici.gd`, `scriptler/oyun.gd` (`_process` içindeki `uretici.aralik` ataması ve `uretici.ilerle` çağrısı)

**Arayüzler — Üretir:**
- `class_name Saldirilar`: `const RASTGELE := -1`, `const LISTE: Array` — her öğe `{ "ad": String, "giris": float, "adimlar": Array }`, her adım `[göreli_yön: int, çarpan: float]`. Adlar: `KISKAC, YAGMUR, GIRDAP, PINGPONG, ALDATMACA, FIRTINA, CIFTE_GIRDAP`. Adımlar PLAN §11.7 ve §11.9'daki değerlerle (Ping-Pong çarpanları `1.0, 0.93, 0.86, 0.79, 0.71, 0.64, 0.57, 0.5`).
- `class_name Saldiri`:
  - `static func ac(tanim: Dictionary, a_tarafi: int, saat_yonu: bool, rng: RandomNumberGenerator) -> Array` → `[{ "yon": int, "carpan": float }, ...]`
  - `static func bekleme(carpan: float, aralik: float, onceki_yon: int, yeni_yon: int) -> float`
  - `static func havuz(t: float) -> Array` (girişi `<= t` olan tanımlar)
  - `static func sec(t: float, onceki_ad: String, rng: RandomNumberGenerator) -> Dictionary`
  - `const ASGARI_FARKLI_YON := 0.25`, `const ASGARI_AYNI_YON := 0.12`
- `class_name SaldiriAkisi extends RefCounted`:
  - `enum Asama { SERBEST, KART, SALDIRI }`, `var asama: int`, `var aktif_ad: String`, `func kalan_adim() -> int` (SALDIRI'da henüz uyarısı üretilmemiş adım sayısı, diğer aşamalarda 0)
  - `func _init(rng: RandomNumberGenerator)`
  - `func ilerle(delta: float, t: float) -> Array` → olaylar: `{ "tur": "uyari", "yon": int }` veya `{ "tur": "kart", "ad": String }`
  - `static func serbest_suresi(t: float) -> float`
  - `const ILK_SERBEST := 10.0`, `SERBEST_BASLANGIC := 8.0`, `SERBEST_TABAN := 3.0`, `KART_SURESI := 1.0`, `ILK_TEKLI_GECIKME := 0.6`
- `OkUretici`: `signal saldiri_basladi(ad: String)`; `var akis: SaldiriAkisi` (duman testleri okur); `func ilerle(delta: float, t: float)` (eski `ilerle(delta)` ve `aralik` özelliği kalkar; tekli ok aralığı artık `SaldiriAkisi` içinde `Zorluk.aralik(t)`'den); `baslat()` her çağrıda yeni `SaldiriAkisi` kurar.

- [ ] **Adım 1: Testleri yaz** — `test_saldiri.gd` (sabit tohumlu `RandomNumberGenerator`):
  - `test_kiskac_saat_yonu`: `ac(KISKAC, Yon.SAG, true)` yönleri `[SAG,SAG,SAG,ASAGI,YUKARI,ASAGI,YUKARI,ASAGI,YUKARI]`
  - `test_kiskac_saat_yonu_tersi`: aynı, `saat_yonu=false` → `[SAG,SAG,SAG,YUKARI,ASAGI,YUKARI,ASAGI,YUKARI,ASAGI]`
  - `test_girdap_doner_ve_tersine_doner`: `ac(GIRDAP, Yon.YUKARI, true)` → `[YUKARI,SAG,ASAGI,SOL,YUKARI,SAG,YUKARI,SOL,ASAGI,SAG]`
  - `test_yagmur_tek_taraf`: `ac(YAGMUR, Yon.SOL, true)` → 6 × `SOL`
  - `test_rastgele_adim_gecerli_yon`: `ac(FIRTINA, …)` 6 adım, her `yon` ∈ `Yon.HEPSI`
  - `test_bekleme_sinirlari`: `bekleme(0.4, 0.4, SAG, SOL) == 0.25`; `bekleme(0.4, 0.4, SAG, SAG) == 0.16`; `bekleme(0.1, 0.4, SAG, SAG) == 0.12`; `bekleme(0.7, 1.1, SAG, SOL) ≈ 0.77`
  - `test_havuz_kademeleri`: `havuz(0)` adları `{KISKAC, YAGMUR}`; `havuz(45)` 4; `havuz(90)` 6; `havuz(150)` 7
  - `test_art_arda_ayni_saldiri_yok`: `t=200`, 200 kez `sec(t, onceki)`; hiçbir seçim öncekiyle aynı değil
  - `test_gec_oyunda_adil`: her tanım, her A tarafı ve iki dönüş yönü için, `aralik = Zorluk.aralik(600)` ile ardışık bekleme ≥ 0,25 (yön değişiyorsa) / ≥ 0,12 (aynıysa)

  `test_akis.gd` (sabit tohum, `ilerle(0.05, t)` adımlarıyla, `t` de 0.05 artar):
  - `test_ilk_10_saniye_serbest`: 0–9,9 sn arası hiç `kart` olayı yok, en az 5 `uyari` olayı var
  - `test_kart_sonra_saldiri`: 10,0–10,1 sn arasında tek `kart` olayı; sonraki 1,0 sn'de hiç `uyari` yok; ardından gelen ilk `uyari` sayısı seçilen tanımın adım sayısına eşit olana kadar başka `kart` gelmez
  - `test_saldiridan_sonra_serbest`: saldırının son uyarısından sonra `asama == SERBEST`
  - `test_serbest_suresi`: `serbest_suresi(0) == 8.0`, `serbest_suresi(180) == 3.0`, `serbest_suresi(600) == 3.0`, 0–300 arası artmayan
  - `test_ilerlemeden_durum_degismez`: bir saldırının ortasında `asama`, `aktif_ad` ve kalan adım sayısını kaydet; 2 sn boyunca `ilerle` çağırma; değerler aynı, sonraki `ilerle(0.05)` en fazla 1 uyarı üretir

- [ ] **Adım 2:** `--import`, testleri çalıştır → yeni testler "Script bulunamadı" ile KALDI, eskiler GECTI.
- [ ] **Adım 3:** `Saldirilar`, `Saldiri`, `SaldiriAkisi` yaz → testler GECTI. (Akış: SERBEST'te `ILK_TEKLI_GECIKME` sonra her `Zorluk.aralik(t)`'de rastgele yönlü bir `uyari`; serbest süre dolunca `sec()`, `kart` olayı, KART 1 sn; SALDIRI'da ilk adım hemen, sonrakiler `bekleme()` ile; son adım sonrası SERBEST, süre `serbest_suresi(t)`.)
- [ ] **Adım 4:** `OkUretici`'yi `SaldiriAkisi` olaylarına bağla (`uyari` → mevcut uyarı listesine ekle; `kart` → `saldiri_basladi.emit(ad)`); `oyun.gd`'de `uretici.ilerle(delta, gecen_sure)`. Tüm test grupları yeşil.
- [ ] **Tablet testi:** İlk ~10 sn eskisi gibi tekli oklar. Sonra belirgin seriler gelir: aynı taraftan art arda oklar (Yağmur) veya bir taraftan 3 ok sonra karşılıklı iki taraftan sıralı oklar (Kıskaç). Seriler bitince tekli oklar döner. Henüz isim yazısı yok.
- [ ] **Adım 5:** PLAN.md §11.11 güncelle; onayla commit.

---

### Görev 2: İsim kartı, çeviriler ve duman testleri

**Dosyalar:**
- Değiştir: `arayuz/hud.gd`, `arayuz/hud.tscn`, `scriptler/oyun.gd`, `ceviri/metinler.csv`, `testler/test_ceviri.gd`, `testler/duman_oyun.gd`, `testler/duman_durum.gd`

**Arayüzler:**
- Tüketir: `OkUretici.saldiri_basladi(ad: String)`, `Saldirilar.LISTE`.
- Üretir: `hud.saldiri_karti_goster(metin: String)` — `Bildirim`'den ayrı `SaldiriKarti` etiketi (üst-orta, `Bildirim`'in altında), `ArchivoBlack`, `Tema.renk("kalkan")`; 0,15 sn belirir, toplam ~1,0 sn sonra kaybolur. `stil_uygula()` bu etiketi de kapsar.
- Çeviri anahtarları: `SALDIRI_KISKAC` (Pincer / Kıskaç), `SALDIRI_YAGMUR` (Rain / Yağmur), `SALDIRI_GIRDAP` (Whirlpool / Girdap), `SALDIRI_PINGPONG` (Ping-Pong / Ping-Pong), `SALDIRI_ALDATMACA` (Feint / Aldatmaca), `SALDIRI_FIRTINA` (Storm / Fırtına), `SALDIRI_CIFTE_GIRDAP` (Double Whirl / Çifte Girdap).

- [ ] **Adım 1: Testleri yaz:**
  - `test_ceviri.gd` → `test_her_saldirinin_adi_cevrilmis`: `Saldirilar.LISTE`'deki her `ad` için tabloda `SALDIRI_<ad>` var.
  - `duman_oyun.gd` → `uretici.saldiri_basladi` sayılır; bitişte en az 1 saldırı görülmüş olmalı.
  - `duman_durum.gd` → `_saldiri_ortasinda_pause_kaldigi_yerden_surer`: saldırı başlayana kadar ilerlet, 2 uyarı sonra `duraklat()`, `uretici`'nin akışındaki `aktif_ad` ve kalan adım sayısını kaydet, 1 sn bekle, aynı kalmış olmalı; `_tekrar_yeni_akis_baslatir`: saldırı ortasında `oyunu_baslat()` → akış `SERBEST` ve ilk 10 sn kart yok.
- [ ] **Adım 2:** Çalıştır → yeni testler KALDI.
- [ ] **Adım 3:** CSV satırları, `SaldiriKarti` etiketi, `oyun.gd`'de `uretici.saldiri_basladi` → `hud.saldiri_karti_goster(tr("SALDIRI_" + ad))`. Tüm test grupları yeşil.
- [ ] **Tablet testi:** Her seriden hemen önce üstte saldırının adı (ör. "Kıskaç") görünür ve kaybolur; yaklaşık 45. saniyeden sonra "Girdap" (dönüp tersine dönen seri) ve "Ping-Pong", 90'dan sonra "Aldatmaca" ve "Fırtına", 150'den sonra "Çifte Girdap" çıkabilir. Aynı saldırı her seferinde farklı taraftan başlar. Tablet İngilizceyse adlar İngilizce. Saldırı ortasında pause → devam: saldırı kaldığı yerden sürer.
- [ ] **Adım 4:** PLAN.md §11.11 güncelle; onayla commit. Ardından son bütün-dal gözden geçirmesi (executing-plans).

---

### Görev 3: Ok başına hız, varışa göre adillik ve Kuşatma (PLAN §12)

**Dosyalar:**
- Değiştir: `scriptler/saldirilar.gd` (Kuşatma), `scriptler/saldiri.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/ok_uretici.gd`, `ceviri/metinler.csv`, `testler/test_saldiri.gd`, `testler/test_akis.gd`

**Arayüzler:**
- `Saldiri.ac(...)` her adım için artık `{ "yon": int, "carpan": float, "sure": float }` döner (`sure` = adımın 3. değeri, yoksa 1.0).
- `static func Saldiri.gereken_gecikme(varis: float, yon: int, varislar: Array) -> float` — `varislar` öğeleri `{ "an": float, "yon": int }`; yeni okun varışını yalnızca **ileri** iterek, hiçbir varışla sınır altı (farklı yön 0,25 / aynı yön 0,12) yakınlık kalmayana kadar tekrarlar; toplam ertelemeyi döner.
- `SaldiriAkisi`: `const UYARI_SURESI := 0.3` (OkUretici bunu kullanır); "uyari" olayına `"sure": float` eklenir; akış kendi saatini ve yoldaki varışları tutar, çakışan doğuşu `gereken_gecikme` kadar erteler.
- `OkUretici`: okun `varis_suresi = varis_suresi × olay["sure"]`.
- `Saldirilar.LISTE`'ye `KUSATMA` (giris 60.0): `[[0,0.35,2.0],[2,0.35,2.0],[1,0.35,2.0],[3,0.35,2.0],[0,0.35,2.0],[1,0.35,2.0],[2,0.35,2.0],[3,0.35,2.0]]`. Çeviri `SALDIRI_KUSATMA` (Siege / Kuşatma).

- [ ] **Adım 1: Testleri yaz:**
  - `test_saldiri.gd`: `test_sure_varsayilan_1` (Kıskaç adımlarında `sure == 1.0`); `test_kusatma_yavas` (8 adım, hepsi `sure == 2.0`); `test_gereken_gecikme`: `[{an 5.0, SAG}]` ile `(5.1, SOL)` → 0.15, `(5.05, SAG)` → 0.07, `(6.0, SOL)` → 0; `[{5.0, SAG}, {5.25, ASAGI}]` ile `(5.1, SOL)` → 0.4; `test_havuz_kademeleri` güncellenir: 45 → 4, 60 → 5, 90 → 7, 150 → 8.
  - `test_akis.gd`: `test_varislar_adil` — sabit tohum, 0–400 sn `ilerle(0.05, t)`; her "uyari" için varış = akış saati + 0,3 + `Zorluk.varis_suresi(t) × sure`; varışa göre sıralı ardışık çiftler farklı yönde ≥ 0,25, aynı yönde ≥ 0,12 (−0,001 tolerans).
- [ ] **Adım 2:** Çalıştır → yeni testler KALDI.
- [ ] **Adım 3:** `Saldiri.ac`/`gereken_gecikme`, akıştaki varış takibi ve erteleme, `OkUretici` süre çarpanı, Kuşatma verisi ve çevirisi. Tüm test grupları yeşil.
- [ ] **Tablet testi:** 60. saniyeden sonra "Kuşatma" kartı; dört bir yandan yavaş oklar birikir (ekranda 5+ ok), kalkanı varış sırasına göre çevirerek hepsi karşılanabilir; hiçbir anda iki ok "aynı anda" farklı taraftan kalbe değmez. Diğer saldırılar eskisi gibi.
- [ ] **Adım 4:** PLAN.md §11.11 güncelle; onayla commit.

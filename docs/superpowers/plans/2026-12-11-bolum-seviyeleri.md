# Bölümler 2.0 (seviyeler + boss) Uygulama Planı

> **Uygulayıcı için:** Bu planı görev görev uygula; adımlar `- [ ]` kutularıyla işaretlenir. Önce
> **CLAUDE.md**'yi ve tasarımı (aşağıda) oku. Kod yorumları, değişken/fonksiyon adları **Türkçe**.
> **Commit/push yapma** — kullanıcı isteyince yapılır (CLAUDE.md).

**Amaç:** Bölümleri "4 hız kademesi"nden, tablodan okunan seviyeler + boss savaşı olan bir yapıya
çevirmek; ilk tam tablo Ping Pong.

**Mimari:** Ortak motor `BolumAkisi` (yeniden yazılır) içeride ana oyunun `SaldiriAkisi`'nı kullanır;
saldırıya özgü her şey `BolumTablolari` veri dosyasındadır. Tablosu olmayan saldırılar eski bölümü taklit
eden **varsayılan tabloyla** (4 seviye, boss yok) oynar; böylece tüm saldırılar oynanabilir kalır.

**Teknoloji:** Godot 4.7 (GDScript, GL Compatibility), kendi test çalıştırıcısı (`testler/calistir.gd`).

**Tasarım:** `docs/superpowers/specs/2026-12-11-bolum-seviyeleri-design.md` (planla birlikte oku).

## Araçlar ve komutlar
`<godot>` = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- Yeni `class_name` ekledikten sonra bir kez: `"<godot>" --headless --path . --import`
- Script hatası: `"<godot>" --headless --path . --quit` → çıktıda `SCRIPT ERROR` olmamalı
- İlgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bolum_akisi test_akis`
  → son satır `TUMU GECTI (...)`
- Tam koşu (yalnızca her görevin sonunda): `... calistir.gd` → `TUMU GECTI`;
  `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`; `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`
- Test dosyası kalıbı: `extends TestTemel`, metot adları `test_...`, doğrulama `dogrula(kosul, "mesaj")`.
  `res://testler/` altındaki her `test_*.gd` otomatik çalışır.

## Genel kısıtlar (her görev için geçerli)
- Sabit piksel koordinatı yok: konum/boyut ekran merkezi ve kısa kenar oranıyla.
- Renkler yalnızca `Tema.renk("anahtar")` / `Tema.efekt("isima")`; scriptte renk sabiti yazma
  (beyaz parıltılar için `Color(1, 1, 1, a)` mevcut kodda kullanılıyor, o kadarı serbest).
- Ekrandaki her metin `tr("ANAHTAR")`; yeni anahtarlar `ceviri/metinler.csv`'ye (`keys,en,tr` sırası).
  Merkezdeki şekle metinlerde "çekirdek" denir.
- Görseller kodla (`_draw()`); PNG ekleme. Çarpışma mesafe + yön ile (dokunma).
- Oyun ayarı sayıları tek yerde: bölüm sayıları yalnızca `scriptler/bolum_tablolari.gd`'de.
- **Ana sonsuz oyunun davranışı değişmez.** `SaldiriAkisi`'na eklenen her şeyin varsayılanı bugünkü davranıştır.

## İnceleme odağı (testi aşağıdaki görevlere eklendi)
1. Zafer ağır çekimi sırasında pause / geri tuşu / menü → `Engine.time_scale` 1'e dönmeli (Görev 7).
2. Mavi ok yetmezken "Devam et" → hiçbir şey harcanmaz, bölüm başlamaz (Görev 6).
3. "Test: tümü açık" açıkken oynanan bölüm kayda ilerleme yazmaz, boss ödülü vermez (Görev 6).
4. Ana oyun: yeni alanlar varsayılandayken `SaldiriAkisi` olay dizisi aynı kalır (Görev 1).
5. `duyuru_serbest` tekli okları Ping Pong oklarıyla adillik kuralını bozmaz (Görev 1).

---

### Görev 1: Saldırı akışına bölüm kancaları

**Dosyalar:**
- Değiştir: `scriptler/saldiri.gd` (`Saldiri.ac`)
- Değiştir: `scriptler/saldiri_akisi.gd`
- Test: `testler/test_bolum_kancalari.gd` (yeni)

**Arayüzler (sonraki görevler kullanır):**
- Saldırı tanımında yeni, isteğe bağlı alanlar:
  - `"kenar": "dort"` → `Saldiri.ac` her adımın yönünü `rng.randi_range(0, 3)` yapar (göreli yön yok sayılır).
    Yazılmazsa / `"eksen"` ise bugünkü davranış.
  - `"duyuru_araligi": float` → Ping Pong ışıkları arası süre (yoksa `DUYURU_ARALIGI` = 0.4).
  - `"duyuru_serbest": true` → DUYURU aşamasında normal tekli oklar da doğar.
- `SaldiriAkisi`'na:
  - `var zorunlu_tanim: Dictionary = {}` — boş değilse serbest bölüm bitince `Saldiri.sec` yerine bu tanım kurulur.
  - `var serbest_sabit: float = -1.0` — ≥ 0 ise saldırı bitince `_serbest_kalan` buna eşitlenir (yoksa `serbest_suresi(t)`).
  - `func serbest_baslat(sure: float) -> void` — `asama = SERBEST`, `_serbest_kalan = sure`,
    `_tekli_sayac = ILK_TEKLI_GECIKME`, `_bekleyen_tanim = {}`.

- [ ] **Adım 1: Başarısız testleri yaz** — `testler/test_bolum_kancalari.gd`:
  - `test_kenar_dort_dort_yonu_kullanir`: PINGPONG tanımı `.merged({"kenar": "dort", "adet": [5, 5]}, true)`
    ile `Saldiri.ac(tanim, 0, true, rng)` 200 kez (rng.seed = 3) çağrılır; görülen yönler kümesi
    `{0, 1, 2, 3}` olmalı. Aynı çağrı `"kenar"` olmadan yapılınca yalnızca `{0, 2}` görülmeli (A = 0, eksen).
  - `test_duyuru_araligi`: `kenar: eksen, adet [4,4], duyuru_araligi 0.28` ile `saldiri_kur(tanim, 0.0)` →
    `ilerle(0.01, 0.0)` döngüsünde "duyuru" olaylarının ardışık anları arası `0.28 ± 0.02` olmalı.
  - `test_duyuru_serbest_tekli_ok_dogurur`: `duyuru_serbest: true, adet [6,6]` ile kart bitip DUYURU
    sürerken en az 1 "uyari" olayı gelmeli; `duyuru_serbest` yokken DUYURU sırasında 0 "uyari".
  - `test_duyuru_serbest_adil` (İnceleme odağı 5): aynı saldırı tamamlanana kadar koş; her "uyari"
    için varış = an + `UYARI_SURESI` + `Zorluk.varis_suresi(0) * sure * Arena.KALP_YOL_ORANI`;
    o ana kadarki varışlara karşı `Saldiri.gereken_gecikme(varis, yon, onceki_varislar)` 0 olmalı.
  - `test_zorunlu_tanim_secilir`: `zorunlu_tanim = Saldirilar.bul("PINGPONG")`, `serbest_baslat(1.0)`;
    t = 0 iken 30 sn koş → her "kart" olayının `ad`'ı `"PINGPONG"`.
  - `test_serbest_sabit`: `serbest_sabit = 2.0` iken iki ardışık "kart" arasında, saldırı bitişinden
    sonraki boşluk `serbest_suresi(t)`'ye değil 2.0'a göre olmalı (iki kart arası < 2.0 + saldırı süresi + 1.5).
  - `test_varsayilanlar_ana_oyunu_degistirmez` (İnceleme odağı 4): iki akış aynı seed (7) ile
    `SaldiriAkisi.new(rng)`; birine hiçbir yeni alan dokunulmaz, diğerinde `zorunlu_tanim = {}`,
    `serbest_sabit = -1.0` açıkça atanır; t = saat olacak şekilde 120 sn koş → olay dizileri birebir aynı.
- [ ] **Adım 2:** `... calistir.gd -- test_bolum_kancalari` → BAŞARISIZ (alanlar/metotlar yok).
- [ ] **Adım 3:** `Saldiri.ac`'a `kenar` dalını ekle; `SaldiriAkisi`'na üç üyeyi ve iki iç durumu ekle:
  `_duyuru_araligi` (`saldiri_kur`'da `tanim.get("duyuru_araligi", DUYURU_ARALIGI)`), `_duyuru_serbest`
  (`tanim.get("duyuru_serbest", false)`). `_duyuru_ilerle` sabit yerine `_duyuru_araligi`'ni kullanır.
  `ilerle` içinde `Asama.DUYURU` dalında `_duyuru_serbest` ise yeni `_duyuru_tekli_ilerle(delta, t, olaylar)`:
  kendi sayacıyla (DUYURU'ya girerken `Zorluk.aralik(t) * 0.5`) `Zorluk.aralik(t)` aralıkla, mavi olmayan,
  `Saldiri.hafif_acili(_rng)` yollu tekli oku `_uyari_dene` ile doğurur; erteleme dönerse sayaç = erteleme.
  `_serbest_ilerle`'de saldırı seçimi: `zorunlu_tanim` boş değilse `_bekleyen_tanim = zorunlu_tanim`.
  `_saldiri_ilerle` sonunda `_serbest_kalan = serbest_sabit if serbest_sabit >= 0.0 else serbest_suresi(t)`.
- [ ] **Adım 4:** `... calistir.gd -- test_bolum_kancalari test_akis test_saldiri` → `TUMU GECTI`.
- [ ] **Adım 5:** Tam koşu + iki duman testi geçer (ana oyun değişmedi).

### Görev 2: Bölüm tabloları

**Dosyalar:**
- Oluştur: `scriptler/bolum_tablolari.gd` (`class_name BolumTablolari`)
- Test: `testler/test_bolum_tablolari.gd` (yeni)

**Arayüzler:**
- `const TABLOLAR: Dictionary` — anahtar saldırı adı. Biçim:
  ```
  { "seviyeler": [ { "hiz": float, "saldiri_sayisi": int, "serbest": float, "hak": bool (isteğe bağlı),
                     "saldiri": Dictionary (saldırı tanımının üstüne yazılan alanlar) }, ... ],
    "boss": { "hiz": float, "nefes": float, "asamalar": [ { "dalgalar": [Dictionary, ...] }, ... ] }  // ya da {}
    "devam_bedelleri": Array[int]  // uzunluk = seviye sayısı + (boss varsa 1)
    "zafer_odulu": int }
  ```
- `static func tablo(ad: String) -> Dictionary` — `TABLOLAR`'da varsa o, yoksa `varsayilan_tablo(ad)`.
- `static func varsayilan_tablo(ad: String) -> Dictionary` — eski bölümü taklit eder: 4 seviye, hızlar
  `[0, 40, 100, 160]`, her biri `saldiri_sayisi 2`, `serbest 0.0`, `saldiri {}`,
  `hak = Saldirilar.bul(ad).get("cifte_kalkan", false)`; `boss {}`; `devam_bedelleri [1, 1, 2, 2]`; `zafer_odulu 0`.
- `static func seviye_sayisi(ad: String) -> int`
- `static func boss_var(ad: String) -> bool`
- `static func devam_bedeli(ad: String, seviye: int) -> int` — `seviye` 0 tabanlı; `seviye == seviye_sayisi` boss demek.
- `static func saldiri_tanimi(ad: String, ek: Dictionary) -> Dictionary` — `Saldirilar.bul(ad).merged(ek, true)`.

**PINGPONG tablosu (tasarım §6–7'den, birebir):**
Adım şablonları (const): `PP_EKSEN_10` = 10 adım `[Saldirilar.EKSEN, c, 0.65]`, c sırasıyla
`0.45, 0.4, 0.35, 0.3, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25`. Her seviye ve dalga `"adimlar": PP_EKSEN_10`
yazar (adet 5'i geçebilsin diye; `kenar: dort` yönü zaten değiştirir).

| Seviye | hiz | saldiri_sayisi | serbest | kenar | adet | duyuru_araligi | duyuru_serbest |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 3 | 7.0 | eksen | [3,3] | 0.40 | – |
| 2 | 15 | 3 | 7.0 | eksen | [4,5] | 0.40 | – |
| 3 | 35 | 3 | 7.0 | eksen | [4,5] | 0.40 | – |
| 4 | 55 | 3 | 7.0 | dort | [3,4] | 0.40 | – |
| 5 | 75 | 3 | 7.0 | dort | [5,6] | 0.40 | – |
| 6 | 100 | 3 | 7.0 | dort | [5,6] | 0.28 | – |
| 7 | 130 | 3 | 7.0 | dort | [4,5] | 0.40 | true |
| 8 | 160 | 3 | 7.0 | dort | [6,7] | 0.28 | true |

Boss: `hiz 160.0`, `nefes 1.0`; aşama 1: 3 × `{eksen, [5,5]}`; aşama 2: 3 × `{dort, [5,6], duyuru_araligi 0.28}`;
aşama 3: 2 × `{dort, [6,6], duyuru_serbest true}` + 1 × `{dort, [8,10], duyuru_araligi 0.32}`.
`devam_bedelleri [1,1,1,2,2,2,3,3,4]`, `zafer_odulu 5`.

- [ ] **Adım 1: Başarısız testleri yaz:**
  - `test_pingpong_8_seviye_ve_boss`: `seviye_sayisi("PINGPONG") == 8`, `boss_var("PINGPONG")`,
    boss aşama sayısı 3, toplam dalga 9.
  - `test_tum_tablolar_gecerli`: `Saldirilar.SIRA`'daki her ad için `tablo(ad)`: her seviyede
    `hiz, saldiri_sayisi, serbest, saldiri` var; `hiz` seviyeden seviyeye azalmaz; `saldiri_tanimi(ad, satir.saldiri)`
    `adet` içeriyorsa `adet[1] <= adimlar.size()`; `devam_bedelleri.size() == seviye_sayisi + (1 if boss_var else 0)`.
  - `test_varsayilan_tablo_eski_bolum_gibi`: `tablo("GIRDAP")` 4 seviye, hızlar `[0, 40, 100, 160]`,
    `boss_var == false`; `tablo("KUSATMA").seviyeler[0].hak == true`.
  - `test_devam_bedelleri`: PINGPONG için seviye 0 → 1, 3 → 2, 7 → 3, 8 (boss) → 4.
- [ ] **Adım 2:** `--import`, sonra `... -- test_bolum_tablolari` → BAŞARISIZ.
- [ ] **Adım 3:** `scriptler/bolum_tablolari.gd`'yi yukarıdaki arayüz ve değerlerle yaz.
- [ ] **Adım 4:** `... -- test_bolum_tablolari` → `TUMU GECTI`.

### Görev 3: Yeni bölüm akışı (motor)

**Dosyalar:**
- Değiştir (baştan yaz): `scriptler/bolum_akisi.gd`
- Değiştir: `arayuz/hiz_oku.gd` (aşağıdaki sabit taşıma)
- Test: `testler/test_bolum_akisi.gd` (baştan yaz)

**Önce:** `arayuz/hiz_oku.gd:49` `BolumAkisi.KADEMELER`'i kullanıyor. Bu sabiti `HizOku`'ya
`const KADEME_SINIRLARI := [0.0, 40.0, 100.0, 160.0]` olarak taşı ve oradaki kullanımı değiştir.

**Arayüzler:**
- Tüketir: Görev 1 (`zorunlu_tanim`, `serbest_sabit`, `serbest_baslat`, `saldiri_kur`, `kalan_varis`, `bekle`,
  `asama`), Görev 2 (`BolumTablolari`).
- Üretir:
  - `func _init(rng: RandomNumberGenerator, ad_: String, baslangic_seviye: int = 0) -> void`
  - `var ad: String`, `var seviye: int` (0 tabanlı; `== seviye_sayisi()` → boss), `var tamamlandi := false`
  - `func seviye_sayisi() -> int`, `func boss_var() -> bool`, `func boss_mu() -> bool`,
    `func hiz_saniyesi() -> float`, `func boss_dalga_sayisi() -> int`, `func ayna_bagla(ayna: CifteKalkan) -> void`
  - `func ilerle(delta: float, _t: float) -> Array` — iç akışın olaylarını (uyari, duyuru, kart) geçirir; ek olaylar:
    - `{ "tur": "seviye", "seviye": int, "boss": bool, "hak": bool }` — seviye/boss başladı
    - `{ "tur": "hak" }` — `ayna_sart` saldırıda her "kart" olayından hemen önce
    - `{ "tur": "boss_asama", "asama": int }` — 0, 1, 2; boss'un ilk dalgasından ve her yeni aşamadan önce
    - `{ "tur": "boss_darbe", "dalga": int, "toplam": int }` — bir dalganın son oku kalbe vardığında (1 tabanlı)
    - `{ "tur": "zafer" }` — son seviye (boss yoksa) ya da son boss dalgası atlatılınca; `tamamlandi = true`
  - Sabitler: `SEVIYE_NEFESI := 1.5`, `SEVIYE_ARASI := 0.8`

**Akış:**
- Normal seviye: "seviye" olayı → `SEVIYE_NEFESI` boyunca `_akis.bekle(delta)` → `_akis.zorunlu_tanim =
  BolumTablolari.saldiri_tanimi(ad, satir.saldiri)`, `_akis.serbest_sabit = satir.serbest`,
  `_akis.serbest_baslat(satir.serbest)` → `_akis.ilerle(delta, hiz)` olaylarını geçir, "kart"ları say.
  Sayı `saldiri_sayisi`'na ulaştıktan sonra `_akis.asama == SERBEST` olduğu ilk karede iç akışı artık
  ilerletme (yalnızca `bekle`), `kalan_varis() + SEVIYE_ARASI` bekle → sonraki seviye; son seviyeyse
  boss varsa boss'a geç, yoksa "zafer".
- Boss: "seviye" (boss: true) + "boss_asama" 0 → `SEVIYE_NEFESI` → her dalga `_akis.saldiri_kur(tanim, hiz)` ile
  (serbest yok); `asama == SERBEST` olunca `kalan_varis()` kadar bekle → "boss_darbe"; son dalga değilse
  `nefes` bekle (yeni aşamaya geçiliyorsa önce "boss_asama"); son dalgaysa "boss_darbe" ardından "zafer".

- [ ] **Adım 1: Başarısız testleri yaz** (`testler/test_bolum_akisi.gd`, eskiyi sil; yardımcı: bölümü
  `ADIM = 0.05` ile `tamamlandi` olana dek ya da `AZAMI_SURE` sn koşan `_calistir(ad, baslangic)`):
  - `test_ilk_olay_seviye`: `BolumAkisi.new(rng, "PINGPONG", 3).ilerle(0, 0)` → tek olay `{seviye 3, boss false, hak false}`; `hiz_saniyesi() == 55.0`.
  - `test_pingpong_seviye_sirasi`: tam koşu (AZAMI_SURE = 900): "seviye" olayları 0..8 sırayla, sonuncusu `boss == true`;
    her normal seviyede tam 3 "kart"; olay dizisinin sonu "zafer"; `tamamlandi`.
  - `test_seviyede_normal_ok_gelir`: seviye 0'da ilk "kart"tan önce en az 1 "uyari".
  - `test_saldiri_hep_ayni`: tüm "kart"ların `ad`'ı "PINGPONG".
  - `test_boss_olaylari`: "boss_asama" 0, 1, 2 sırayla; "boss_darbe" 9 kez, `dalga` 1..9, `toplam` 9;
    son "boss_darbe" "zafer"den hemen önce; boss'ta "kart"lar arasında "uyari" olayı yalnızca saldırı oklarıdır
    (boss'ta serbest tekli ok yok: her "uyari" bir "kart"tan sonra ve sonraki "boss_darbe"den önce gelir).
  - `test_zafer_son_ok_varinca`: "zafer" anı ≥ son "uyari"nın varış anı (Görev 1'deki varış formülü, hız = 160).
  - `test_varsayilan_tablo_boss_yok`: "GIRDAP" tam koşu → "seviye" 0..3, her birinde 2 "kart", "boss_asama" yok, sonda "zafer".
  - `test_kusatma_seviye_hak`: "KUSATMA" "seviye" olaylarında `hak == true`.
  - `test_kiskac_her_kart_oncesi_hak`: "KISKAC" koşusunda her "kart"tan hemen önceki olay "hak".
  - `test_baslangic_boss`: `BolumAkisi.new(rng, "PINGPONG", 8)` → ilk olay `{seviye 8, boss true}`, ardından "boss_asama" 0.
- [ ] **Adım 2:** `... -- test_bolum_akisi` → BAŞARISIZ.
- [ ] **Adım 3:** `HizOku` sabit taşımasını yap; `bolum_akisi.gd`'yi yukarıdaki arayüzle yeniden yaz
  (dosya başı yorumunda olayları listele, PLAN.md §40'a atıf).
- [ ] **Adım 4:** `... -- test_bolum_akisi test_bolum_kancalari test_bolum_tablolari test_hiz_oku` → `TUMU GECTI`.
  (Oyun bu görevde derlenmeyebilir: `oyun.gd`/`bitis_ekrani.gd` eski API'yi kullanıyor; Görev 6'da düzelir.
  `--quit` hata kontrolünü Görev 6 sonunda yap.)

### Görev 4: Kayıtta bölüm ilerlemesi

**Dosyalar:**
- Değiştir: `autoload/kayit.gd`
- Test: `testler/test_kayit.gd` (yeni testler ekle; mevcut testlerin kalıbını izle)

**Arayüzler:**
- `var bolum_ilerleme := {}` — ad → `{ "seviye": int, "boss": bool }`; `seviye` = ulaşılan en yüksek
  seviye (0 tabanlı; boss'a ulaştıysa `seviye_sayisi`). Dosyada `[bolumler] ilerleme`. Sıfırlamada temizlenir.
- `func bolum_seviyesi(ad: String) -> int` (kayıt yoksa 0)
- `func bolum_seviye_ulasti(ad: String, seviye: int) -> bool` — yükseldiyse yazar, kaydeder, true
- `func boss_yenildi_mi(ad: String) -> bool`
- `func boss_yenildi_kaydet(ad: String) -> bool` — ilk kezse true (ödül için)
- `saldiri_gordu`, `saldiri_acik` aynen kalır (bölümün açılması); `kademe_acik` artık kullanılmayacak, Görev 8'de kullanımı kalkınca sil.

- [ ] **Adım 1:** Testler: `test_bolum_seviyesi_yukselir_dusmez` (3 sonra 1 → 3 kalır, ikinci çağrı false),
  `test_boss_ilk_kez_true` (ilk true, ikinci false), `test_bolum_ilerleme_kaydedilip_yuklenir`
  (mevcut kayıt testlerinin geçici dosya kalıbıyla: yaz → yeni nesne `yukle()` → aynı değerler).
- [ ] **Adım 2:** `... -- test_kayit` → BAŞARISIZ. **Adım 3:** Uygula. **Adım 4:** `... -- test_kayit` → `TUMU GECTI`.

### Görev 5: Seviye çizgisi (HUD)

**Dosyalar:**
- Oluştur: `arayuz/seviye_cizgisi.gd` (`class_name SeviyeCizgisi extends Control`)
- Değiştir: `arayuz/hud.gd`, `arayuz/hud.tscn` (gerekirse; düğümü kodla da ekleyebilirsin)
- Test: `testler/test_seviye_cizgisi.gd` (yeni)

**Arayüzler:**
- `SeviyeCizgisi`: `var seviye_sayisi: int`, `var boss: bool`, `var seviye: int` (şu anki; dolu < seviye,
  yanıp sönen = seviye), `var boss_hasar: float` (0–1, çatlak), `var kirilma: float` (0 = sağlam, 0–1 parçalanıyor,
  1 = boss parçası yok), `var yanip_sonme := true` (menüde false).
  `static func parcalar(alan: Rect2, seviye_sayisi: int, boss: bool) -> Array[Rect2]` — `seviye_sayisi` kısa
  parça + (boss ise) 1 uzun parça (kısa parçanın 3 katı); parçalar arası boşluk kısa parçanın 0,35'i;
  hepsi `alan` içinde yatay ortalı, yükseklik `alan.size.y`.
  Renkler: dolu `Tema.renk("dugme")`, boş `Tema.renk("kilavuz")`, boss parçası `Tema.renk("uyari")`;
  ışıma açıksa dolu parçalara `Isima` parıltısı. Çatlak: `boss_hasar` oranında boss parçasına kırık çizgiler.
  Kırılma: `HalkaCizim`'in kırılmasına benzer — boss parçası 6 parçaya bölünüp dışa kayar ve söner.
- `hud.gd`: `func bolumde_goster(seviye_sayisi: int, boss: bool) -> void` (skor kutusunu **gizler**, çizgiyi
  skor kutusunun dikdörtgenine yerleştirip gösterir; eski parametresiz sürüm kalkar),
  `func seviye_goster(seviye: int) -> void`, `func boss_hasari(oran: float) -> void`,
  `func boss_kir() -> void` (kirilma'yı 0 → 1, 0,6 sn; tween `set_ignore_time_scale(true)`),
  ana oyuna dönüşte (mevcut skor gösterme/sıfırlama yolunda) çizgi gizlenir, skor kutusu görünür.

- [ ] **Adım 1:** Testler: `test_parcalar_sayisi` (8 + boss → 9 dikdörtgen; boss yok → 4),
  `test_boss_parcasi_uzun` (son genişlik = ilk genişliğin 3 katı ± 0,5),
  `test_parcalar_alanda` (her dikdörtgen `alan.encloses`), `test_parcalar_ortali`
  (ilk sol boşluk ≈ son sağ boşluk ± 1).
- [ ] **Adım 2:** BAŞARISIZ. **Adım 3:** Uygula. **Adım 4:** `... -- test_seviye_cizgisi test_hud` (varsa) → `TUMU GECTI`.

### Görev 6: Oyuna bağlama — başlat, kaybet, devam, zafer (efektsiz)

**Dosyalar:**
- Değiştir: `scriptler/ok_uretici.gd`, `scriptler/oyun.gd`, `arayuz/bitis_ekrani.gd`, `ceviri/metinler.csv`
- Test: `testler/test_bitis_ekrani.gd` (bölüm testlerini güncelle), `testler/duman_durum.gd` (bölüm senaryoları)

**Arayüzler:**
- `ok_uretici.gd`: `kademe_basladi` ve `bolum_tamamlandi` sinyalleri kalkar; yerine
  `signal seviye_basladi(seviye: int, boss: bool, hak: bool)`, `signal boss_asamasi(asama: int)`,
  `signal boss_darbesi(dalga: int, toplam: int)`, `signal zafer`. `hak_verildi` aynen.
- `oyun.gd`: `bolum_kademe` → `var bolum_seviye := 0`; `func bolumu_baslat(ad: String, seviye: int) -> void`
  (`BolumAkisi.new(_bolum_rng, ad, seviye)`, `hud.bolumde_goster(akis.seviye_sayisi(), akis.boss_var())`,
  hız kademesi = `HizOku.kademe_bul(akis.hiz_saniyesi())` ile `arena_cizim.hiz_kademesi`, `hud.hiz_kademesi`,
  `Ses.kosu_basladi`). `_son_acik_kademe` silinir.
- `_seviye_basladi(seviye, boss, hak)`: `bolum_seviye = seviye`; test modu değilse `Kayit.bolum_seviye_ulasti`;
  `hud.seviye_goster(seviye)`; `hud.saldiri_adi_goster(tr("BOSS") if boss else tr("SEVIYE") % (seviye + 1))`;
  hız kademesi + `Ses.an_cal("kademe")` + `Ses.hiz_kademesi(...)`; `hak` ise `_hak_ver()`;
  **boss ise tam kalkan:** `cifte.halka_var = true; _halkayi_goster(); _yetenekleri_guncelle()`.
- `boss_darbesi` → `hud.boss_hasari(float(dalga) / toplam)`. `boss_asamasi` bu görevde yalnızca bağlanır (boş işleyici; Görev 7 doldurur).
- `zafer` → `_bolum_bitir(true)`; test modu değilse ve `Kayit.boss_yenildi_kaydet(bolum_adi)` true ise
  `Kayit.mavi_ok_ekle(BolumTablolari.tablo(bolum_adi)["zafer_odulu"])` (boss'suz tabloda boss kaydı/ödül yok:
  yalnızca `boss_var()` iken).
- "Test modu": Bölümler ekranındaki "Test: tümü açık" açıkken kayda yazılmaması kuralı bugün nasıl
  uygulanıyorsa (bayrağı `bolumler_ekrani.gd` / `oyun.gd`'de bul) aynı kontrolü kullan.
- `bitis_ekrani.gd`: `func bolum_goster(saldiri_metni: String, seviye: int, seviye_sayisi: int, zafer: bool,
  devam_maliyet: int, mavi_ok_stok: int) -> void` — başlık saldırı adı; `skor_basligi` = `tr("ULASILAN_SEVIYE")`;
  `skor_degeri` = boss'taysa `tr("BOSS")`, değilse `"%d/%d" % [seviye + 1, seviye_sayisi]`; zaferde
  `yeni_rekor.text = tr("ZAFER")` görünür; `tekrar_butonu.text` = zafer ? `tr("YENIDEN")` : `tr("BASTAN_BASLA")`;
  `menu_butonu.text = tr("BOLUMLER")`; kaybedişte mavi devam düğmesi ana oyundaki mekanizmayla
  (`_mavi_devam_maliyet = devam_maliyet`, `_mavi_ok_stok = mavi_ok_stok`), zaferde gizli. `kilit_notu` kalkar.
- `oyun.gd` `_bolum_bitir`: yukarıdaki imzayla çağırır (`devam_maliyet = BolumTablolari.devam_bedeli(ad, bolum_seviye)`,
  `Kayit.mavi_ok`). `_tekrar()` bölümde `bolumu_baslat(bolum_adi, 0)`.
  `_mavi_okla_devam_et()` bölümde: bedel `devam_bedeli(bolum_adi, bolum_seviye)`; `Kayit.mavi_ok_harca(bedel)`
  false ise **hiçbir şey yapma** (İnceleme odağı 2); true ise `bolumu_baslat(bolum_adi, bolum_seviye)`.
- Çeviriler (`keys,en,tr`): `SEVIYE,Level %d,Seviye %d` · `BOSS,Boss,Boss` · `ZAFER,Victory,Zafer` ·
  `BASTAN_BASLA,Start over,Baştan başla` · `ULASILAN_SEVIYE,Level reached,Ulaşılan seviye`.
  Kullanılmayan eski anahtarlara (`BU_HIZDAN`, `ULASILAN_HIZ`, `KILIT_NOTU`) `test_ceviri` izin veriyorsa dokunma, vermiyorsa sil.

- [ ] **Adım 1: Testleri güncelle/yaz:**
  - `test_bitis_ekrani.gd`: yeni `bolum_goster` ile: kaybedişte tekrar düğmesi metni `tr("BASTAN_BASLA")`,
    skor değeri `"4/8"` (seviye 3, 8 seviye); boss'ta `tr("BOSS")`; zaferde `yeni_rekor` görünür ve mavi devam gizli.
  - `duman_durum.gd`'de eski kademe davranışını sınayan senaryoları yeni davranışa çevir (diğerlerine dokunma):
    `_bolum_vurulunca_biter_ve_bu_hizdan_tekrar` → "vurulunca biter; Baştan başla 1. seviyeden (`bolum_seviye == 0`)
    açar; mavi okla devam (yeterli stokla) aynı seviyeden açar ve stok bedel kadar azalır";
    yeni `_bolum_mavi_yetmezse_devam_yok` (İnceleme odağı 2): stok < bedel → devam isteği sonrası `durum` hâlâ BITTI, stok aynı;
    `_bolumde_kutu_tire` → "bölümde skor kutusu gizli, seviye çizgisi görünür; ana oyuna dönünce tersi";
    `_bolum_tamamlaninca_kalp_saglam` → zafer sonrası kalp sağlam (boss'suz tabloyla, ör. GIRDAP, hızlı biter);
    yeni `_boss_basinda_tam_kalkan`: `bolumu_baslat("PINGPONG", 8)` → seviye olayı sonrası `cifte.halka_var == true`;
    yeni `_test_modunda_kayit_yazilmaz` (İnceleme odağı 3): test modu açık, PINGPONG seviye 2'den oyna →
    `Kayit.bolum_seviyesi("PINGPONG")` değişmez; zaferde mavi ok artmaz.
    Duman testinde kademe/`BolumAkisi.KADEMELER`/`bolum_kademe` geçen diğer yerleri de yeni API'ye uyarla.
- [ ] **Adım 2:** Çalıştır → BAŞARISIZ. **Adım 3:** Uygula.
- [ ] **Adım 4:** `--quit` hatasız; tam koşu `TUMU GECTI`; `DUMAN GECTI`; `DUMAN DURUM GECTI`.

### Görev 7: Boss gerilimi ve zafer anı

**Dosyalar:**
- Değiştir: `scriptler/oyun.gd`, `scriptler/izgara_arka_plan.gd`, `arayuz/hud.gd`
- Oluştur: `arayuz/kenar_uyarisi.gd` (`class_name KenarUyarisi extends Control`)
- Test: `testler/duman_durum.gd` (yeni senaryolar), `testler/test_kenar_uyarisi.gd`

**Arayüzler ve değerler (tasarım §7):**
- `izgara_arka_plan.gd`: `var nabiz: float = 0.0` (0–1). > 0 iken ızgara çizgilerinin alfası
  `1 + 0.8 * nabiz * (0.5 + 0.5 * sin(zaman * 6.0))` katıyla atar (yeniden çizim `_process`'te yalnızca `nabiz > 0` iken).
- `KenarUyarisi`: `var guc: float` (0–1); ekran kenarlarında `Tema.renk("uyari")` ile titreyen çerçeve
  (kalınlık kısa kenarın 0,02'si × guc; alfa `guc * (0.45 + 0.35 * sin(zaman * 18.0))`; ışıma açıksa `Isima` şeridi).
  `static func cerceve_kalinligi(kisa_kenar: float, guc: float) -> float`.
- `hud.gd`: `func kenar_uyarisi(guc: float) -> void`.
- `oyun.gd` `_boss_asamasi(asama)`: 0 → hiçbir şey; 1 → `izgara.nabiz = 1.0`, `Ses.hiz_kademesi(4)`;
  2 → ek olarak `hud.kenar_uyarisi(1.0)`. Bölüm bitince / menüye dönünce / yeniden başlayınca hepsi 0'a döner.
- `_zafer_ani()` (zafer sinyali artık doğrudan `_bolum_bitir(true)` yerine bunu çağırır):
  1. `Engine.time_scale = 0.3`; `hud.boss_kir()`; ekran merkezinde 0,6 sn'de büyüyüp sönen `Isima.parilti`
     (yarıçap kısa kenarın 0,15'inden 0,9'una, `Tema.renk("vurgu")`) — çizimi `arena_cizim` ya da HUD'da bir
     özelliğe bağla, tween `set_ignore_time_scale(true)`.
  2. Gerçek zamanla 0,5 sn sonra (`get_tree().create_timer(0.5, true, false, true)`) `Engine.time_scale = 1.0`;
     yoldaki oklar kaybolur (`_oklari_temizle()`; varsa mevcut parçalanma efektiyle).
  3. `Ses.pad_sustur(0.2)`, 0,6 sn sessizlik, sonra `_bolum_bitir(true)` (o da `Ses.cal("bolum_sonu")` çalar).
- **İnceleme odağı 1:** `duraklat()`, `_menuye_don()`, `bolumu_baslat()`, `oyunu_baslat()` ve `_bolum_bitir()`
  `Engine.time_scale = 1.0` yapar; bekleyen zafer adımları `_geri_sayim_no` kalıbıyla iptal edilir.

- [ ] **Adım 1:** Testler: `test_kenar_uyarisi.gd` → `cerceve_kalinligi(1000, 1.0) == 20.0`, `cerceve_kalinligi(1000, 0) == 0`.
  Duman: `_zafer_aninda_pause_zaman_olcegi_duzelir` — PINGPONG boss'u başlat, `uretici.zafer.emit()`,
  hemen `duraklat()` → `Engine.time_scale == 1.0`; `_zafer_sonrasi_bitis_ekrani` — `zafer.emit()` sonrası
  ~2 sn içinde bitiş ekranı açık ve `Engine.time_scale == 1.0`; `_boss_asamasi_efekt_sifirlanir` —
  `boss_asamasi.emit(2)` sonra `_menuye_don()` → `izgara.nabiz == 0` ve kenar uyarısı gücü 0.
- [ ] **Adım 2:** BAŞARISIZ. **Adım 3:** Uygula. **Adım 4:** tam koşu + iki duman testi geçer.

### Görev 8: Bölümler ekranı (ilerleme + Oyna + test seviye seçici)

**Dosyalar:**
- Değiştir: `arayuz/bolumler_ekrani.gd` (`.tscn` gerekirse), `scriptler/oyun.gd`, `autoload/kayit.gd` (`kademe_acik`'i sil), `ceviri/metinler.csv`
- Test: `testler/test_bolumler_ekrani.gd`, `testler/duman_durum.gd` (Bölümler ekranı senaryoları)

**Arayüzler:**
- `signal bolum_secildi(ad: String, seviye: int)` (eski `kademe` parametresinin yerine; `oyun.gd` bağlantısı `bolumu_baslat`).
- Sayfa: 4 kademe düğmesi (`_kademeler`, `kademe_butonu()`) kalkar. Yerine küçük bir `SeviyeCizgisi`
  (`yanip_sonme = false`, `seviye = Kayit.bolum_seviyesi(ad)` — dolu parçalar ulaşılana kadar; boss yenildiyse
  `seviye = seviye_sayisi + 1` ile boss da dolu) ve tek **Oyna** düğmesi (`tr("OYNA")`; anahtar yoksa ekle:
  `OYNA,Play,Oyna`) → `bolum_secildi.emit(ad, 0)`.
- Test modu açıkken ("Test: tümü açık") sayfada seviye seçici: `seviye_sayisi` + (boss varsa 1) küçük düğme
  ("1"…"8", sonuncusu `tr("BOSS")`), basınca `bolum_secildi.emit(ad, i)`. Test modu kapalıyken gizli.
  Kilit kuralı aynı (`Kayit.saldiri_acik`). Yerleşim kısa kenar oranıyla, mevcut sayfa düzeninin kademe düğmelerinin yerini kullanır.
- `func oyna_butonu() -> Button`, `func seviye_secici_butonu(i: int) -> Button` (testler için).

- [ ] **Adım 1:** Testler (`test_bolumler_ekrani.gd`'deki kademe testlerini kaldır/çevir):
  `test_oyna_seviye_sifir_yayinlar` (Oyna → sinyal `("PINGPONG", 0)`), `test_test_modunda_seviye_secici`
  (açık → 9 düğme görünür, 5. düğme → `("PINGPONG", 4)`; kapalı → görünmez),
  `test_ilerleme_cizgisi_kayittan` (`Kayit.bolum_ilerleme["PINGPONG"] = {seviye 5, boss false}` → çizginin `seviye == 5`).
  Duman: Bölümler ekranı senaryolarındaki kademe düğmesi kullanımlarını Oyna/seçiciye çevir.
- [ ] **Adım 2:** BAŞARISIZ. **Adım 3:** Uygula; `Kayit.kademe_acik` artık kullanılmıyorsa sil.
- [ ] **Adım 4:** `--quit` hatasız; tam koşu; iki duman testi.

### Görev 9: Kapanış
- [ ] `docs/PLAN.md` §40.1'i güncelle (yapılanlar, tablette nasıl denenir). Tablete yükleme (CLAUDE.md "Tablete yükleme").
- [ ] Kullanıcıya test adımları: Bölümler → Ping Pong → Oyna; üstte 8 kısa + 1 uzun çizgi; seviyeler doldukça
  ilerler; kaybedince "Baştan başla" / "Devam et (N mavi ok)"; boss'ta tam kalkan, 2. aşamada ızgara nabzı,
  3. aşamada kenar titremesi, sonda ağır çekim + kırılma + "Zafer".

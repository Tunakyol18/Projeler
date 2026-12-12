# Çaylak görevleri → kademeli Görevler — Uygulama Planı

> **For agentic workers:** Görevleri sırayla, TDD ile uygula (önce test, kırmızıyı gör, sonra kod). Commit YAPMA.

**Goal (kullanıcı kararı, 2026-12-12):** Ayrı "Çaylak" sekmesi kalkar. Çaylak görevleri **Görevler** sekmesinin en üstüne,
diğer görevler gibi **kademeli satırlar** olarak girer (Dört Bir Yan tek basamak kalır). Ana oyunda ölünce, toplanabilir
**tüm görevlerin** (tur `"gorev"`) ödülü bitiş ekranında kendiliğinden toplanır; başarımlar ve oyun dışında (Bölümler)
toplanmamış kalanlar Görevler ekranında **Topla** ile alınır.

**Bağlam:** `docs/PLAN.md` §41 (görev sistemi) ve §44 (ödül döngüsü — Paket 1, şimdi uygulanmış hali). Proje kuralları `CLAUDE.md`.
Global kurallar ve komutlar `docs/superpowers/plans/2026-12-12-odul-dongusu.md` "Global Constraints" ile aynı
(çalışma klasörü: `C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76`).

## Review Focus
1. Aynı sayacı paylaşan iki grup (`skor_tek`: yeni "Ayak Uydur" 30–200 ve mevcut skor 250–2000) **ayrı satır** olarak
   görünür, kademeleri karışmaz → gruplama `sayac` ile değil **grup anahtarı** ile yapılır.
2. Eski kayıttaki `CAYLAK_*` toplananları yeni ilk-kademe id'lerine taşınır (ödül ikinci kez alınamaz).
3. Otomatik toplama yalnız **ana oyun ölümünde**; başarımlar otomatik toplanmaz; Bölümler'in test modunda sayaç artmaz.
4. Bitiş ekranı taşmaz: ödül satırı tek satır; 4'ten fazla ödül varsa tek özet satırı.

---

### Task 1: Tablo, grup anahtarı, eski id taşıma

**Files:** `scriptler/gorevler.gd`, `autoload/kayit.gd`; Test `test_gorevler.gd`, `test_kayit.gd`.

- `"tur": "caylak"` tamamen kalkar. Aşağıdaki görevler `"tur": "gorev"` olarak `LISTE`'de **mevcut görevlerin önüne**
  (bu sırayla) girer. Aynı sayacı başka bir grupla paylaşan tanımlara `"grup"` alanı eklenir:

| id | sayac | grup | hedef | odul |
|---|---|---|---|---|
| `GOREV_ADIM_1..4` | `blok_toplam` | — | 10 / 20 / 50 / 100 | 1 / 1 / 2 / 3 |
| `GOREV_YON` | `dort_yon` | — | 4 | 1 |
| `GOREV_KOSU_1..4` | `kosu` | — | 3 / 10 / 25 / 50 | 2 / 2 / 3 / 5 |
| `GOREV_SKORK_1..4` | `skor_tek` | `skor_kolay` | 30 / 75 / 125 / 200 | 2 / 3 / 3 / 4 |
| `GOREV_SALDIRI_1..4` | `saldiri_cesit` | — | 1 / 3 / 5 / 7 | 2 / 2 / 3 / 4 |
| `GOREV_SATIN_1..4` | `satin_alma` | — | 1 / 3 / 6 / 10 | 2 / 2 / 3 / 5 |
| `GOREV_KADEME_1..3` | `kademe_en` | — | 2 / 3 / 4 | 3 / 4 / 6 |
| `GOREV_HALKA_1..4` | `halka_kazan` | — | 1 / 5 / 15 / 30 | 2 / 2 / 3 / 5 |
| `GOREV_BOLUM_1..4` | `bolum_seviye` | — | 1 / 5 / 15 / 30 | 3 / 3 / 4 / 6 |

- `static func grup_anahtari(tanim: Dictionary) -> String` = `String(tanim.get("grup", tanim["sayac"]))`.
  `gruplar(tur)`, `grup_kademeleri(...)`, `grup_simdiki(...)` ve `en_yakin` gruplamayı bu anahtarla yapar
  (`grup_kademeleri`/`grup_simdiki` parametresi artık grup anahtarı; çağıranları güncelle: görevler ekranı, duraklatma,
  bitiş kartı). `en_yakin`: her grupta bitmemiş en küçük hedefli kademe aday (mevcut kural, anahtar değişti).
- Silinir: `caylak_gorunenler`, `caylak_bitti`, `panel_gorevleri` (duraklatma doğrudan `en_yakin` kullanır).
- `Kayit`: `const ESKI_GOREV_IDLERI := {"CAYLAK_BLOK": "GOREV_ADIM_1", "CAYLAK_YON": "GOREV_YON", "CAYLAK_KOSU": "GOREV_KOSU_1",
  "CAYLAK_SKOR_30": "GOREV_SKORK_1", "CAYLAK_SKOR_75": "GOREV_SKORK_2", "CAYLAK_SALDIRI": "GOREV_SALDIRI_1",
  "CAYLAK_SATIN": "GOREV_SATIN_1", "CAYLAK_KADEME": "GOREV_KADEME_1", "CAYLAK_HALKA": "GOREV_HALKA_1",
  "CAYLAK_BOLUM": "GOREV_BOLUM_1"}` — yüklemede `toplanan`'daki eski id yenisine çevrilir (yinelenmez).
- Geriye dönük (`_gorevleri_geriye_donuk_tamamla`): `saldiri_cesit` = görülen **saldırı** sayısı (`Kayit.gorulen`'de
  `Saldirilar.LISTE`'deki adlardan kaç tanesi var — anahtarların gerçek biçimini kontrol et).
- `caylaklari_topla()` → `gorevleri_topla() -> Array[String]`: toplanabilir tüm `tur == "gorev"` id'lerini tek `kaydet`
  ile toplar, LISTE sırasıyla döner. Başarımlara dokunmaz.
- [ ] Testler: `grup_kademeleri("skor_kolay")` yalnız SKORK, `grup_kademeleri("skor_tek")` yalnız eski SKOR id'leri;
  `gruplar("gorev")` yeni grupları başta, sırayla verir; eski `CAYLAK_BLOK` toplanmış kayıt → `GOREV_ADIM_1` toplanmış,
  ödülü tekrar alınamaz; `gorevleri_topla` başarımı toplamaz.

### Task 2: Sayaç kancaları

**Files:** `scriptler/oyun.gd`; Test ilgili oyun/duman testleri.
- `saldiri_ilk` kalkar → ana oyunda saldırı başlayınca `sayac_en_az("saldiri_cesit", <görülen saldırı sayısı>, false)`
  (`Kayit.saldiri_gordu` sonrası; Task 1'deki sayımla aynı fonksiyonu kullan, Kayit'e `gorulen_saldiri_sayisi()` ekle).
- `halka_kazan`: her yeni tam kalkan kazanımında `sayac_ekle(..., 1, false)` (artık toplam sayılır).
- `bolum_seviye`: bölümde **bir seviye geçildiğinde** +1 (`sayac_ekle`). Koşunun başladığı seviye sayılmaz; devamla aynı
  seviyeden yeniden başlamak sayılmaz (koşu başındaki seviyeyi sakla, `_seviye_basladi`'da `seviye > o` ise +1 ve o'yu
  güncelle). Test modunda sayılmaz.
- `blok_toplam`, `dort_yon`, `kosu`, `skor_tek`, `kademe_en`, `satin_alma` kancaları aynen kalır.
- `oyunu_bitir`: `_son_caylak = Kayit.caylaklari_topla()` → `_son_gorevler = Kayit.gorevleri_topla()`; `_bitis_hazirla`
  anahtarı `"gorev_odulleri"`, `bakiye_once` bunların ödüllerini düşer. `_siradaki_gorev()`'den çaylak dalı kalkar.

### Task 3: Ekranlar ve çeviri

**Files:** `arayuz/gorevler_ekrani.gd`, `arayuz/pause_ekrani.gd`, `arayuz/bitis_ekrani.gd`, `arayuz/odul_cubugu.gd`,
`ceviri/metinler.csv`; Test `test_gorevler_ekrani.gd`, `test_bitis_ekrani.gd`, `test_odul_cubugu.gd`.
- Görevler ekranı: sekmeler yine **Başarımlar / Görevler** (çaylak sekmesi ve `SEKME_CAYLAK` çevirisi silinir);
  açılış sekmesi eskisi gibi. Görevler sekmesi yeni grupları başta gösterir (kademeli çubuk; KADEME 3 parça, YON tek parça).
- `OdulCubugu`: "çaylak" adları "görev" olur (`baslat(cubuk, bakiye_once, gorevler, gecikme)`); ödül satırı tek satır,
  her ödül öncekinin yerine geçer (mevcut davranış). **4'ten fazla** ödül varsa tek tek göstermek yerine tek satır:
  `tr("GOREV_ODULLERI") % [adet, toplam]` (bakiye bir kez zıplar, bir `"hak"`).
- Bitiş kartı ve duraklatma paneli yeni grup anahtarlı fonksiyonları kullanır.
- **Çeviri** (CSV sütunları `keys,en,tr`). Eski `CAYLAK_*` ve `CAYLAK_*_ACIKLAMA` satırlarını sil. Açıklamalar mevcut
  görevlerin üslubunda (noktasız). "Bölümler"in İngilizcesi CSV'deki mevcut terimle aynı olsun.

| id | EN ad | TR ad | EN açıklama | TR açıklama |
|---|---|---|---|---|
| GOREV_ADIM_1 | First Step | İlk Adım | Block 10 arrows in total | Toplam 10 ok blokla |
| GOREV_ADIM_2 | Find the Rhythm | Ritmi Yakala | Block 20 arrows in total | Toplam 20 ok blokla |
| GOREV_ADIM_3 | Getting Used to It | Alıştın Bile | Block 50 arrows in total | Toplam 50 ok blokla |
| GOREV_ADIM_4 | Century | Yüzlük | Block 100 arrows in total | Toplam 100 ok blokla |
| GOREV_YON | All Sides | Dört Bir Yan | Block arrows from all four sides in one game | Bir oyunda dört yönden de ok blokla |
| GOREV_KOSU_1 | Warm-Up | Isınma Turu | Play 3 games | Toplam 3 oyun oyna |
| GOREV_KOSU_2 | One More Round | Bir El Daha | Play 10 games | Toplam 10 oyun oyna |
| GOREV_KOSU_3 | Regular | Müdavim | Play 25 games | Toplam 25 oyun oyna |
| GOREV_KOSU_4 | Can't Stop | Bırakamıyorum | Play 50 games | Toplam 50 oyun oyna |
| GOREV_SKORK_1 | Keeping Up | Ayak Uydur | Score 30 in one game | Tek oyunda 30 puan yap |
| GOREV_SKORK_2 | Heating Up | Isınıyorsun | Score 75 in one game | Tek oyunda 75 puan yap |
| GOREV_SKORK_3 | Speeding Up | Hızlanıyorsun | Score 125 in one game | Tek oyunda 125 puan yap |
| GOREV_SKORK_4 | On the Edge | Eşikte | Score 200 in one game | Tek oyunda 200 puan yap |
| GOREV_SALDIRI_1 | First Attack | İlk Saldırı | Face an attack | Bir saldırıyla karşılaş |
| GOREV_SALDIRI_2 | Introductions | Tanışma | Face 3 different attacks | 3 farklı saldırıyla karşılaş |
| GOREV_SALDIRI_3 | Collector | Koleksiyoncu | Face 5 different attacks | 5 farklı saldırıyla karşılaş |
| GOREV_SALDIRI_4 | Seen Them All | Hepsini Gördüm | Face 7 different attacks | 7 farklı saldırıyla karşılaş |
| GOREV_SATIN_1 | New Look | Yeni Görünüm | Buy something in the shop | Mağazadan bir şey al |
| GOREV_SATIN_2 | Wardrobe | Gardırop | Buy 3 things in the shop | Mağazadan toplam 3 şey al |
| GOREV_SATIN_3 | Shopping Spree | Alışveriş Turu | Buy 6 things in the shop | Mağazadan toplam 6 şey al |
| GOREV_SATIN_4 | Collection | Koleksiyon | Buy 10 things in the shop | Mağazadan toplam 10 şey al |
| GOREV_KADEME_1 | Shift Up | Vites Yükselt | Reach speed level 2 in one game | Bir oyunda 2. hız kademesine ulaş |
| GOREV_KADEME_2 | Floor It | Gaza Bas | Reach speed level 3 in one game | Bir oyunda 3. hız kademesine ulaş |
| GOREV_KADEME_3 | Top Gear | Son Vites | Reach speed level 4 in one game | Bir oyunda 4. hız kademesine ulaş |
| GOREV_HALKA_1 | Extra Guard | Ek Koruma | Earn a full shield | Tam kalkan kazan |
| GOREV_HALKA_2 | Armored | Zırhlı | Earn a full shield 5 times | Toplam 5 kez tam kalkan kazan |
| GOREV_HALKA_3 | Fortress | Kale | Earn a full shield 15 times | Toplam 15 kez tam kalkan kazan |
| GOREV_HALKA_4 | Unbreakable | Yıkılmaz | Earn a full shield 30 times | Toplam 30 kez tam kalkan kazan |
| GOREV_BOLUM_1 | Level Up | Bölüm Başı | Clear a level in Levels | Bölümler'de bir seviye geç |
| GOREV_BOLUM_2 | Step by Step | Basamak Basamak | Clear 5 levels in Levels | Bölümler'de toplam 5 seviye geç |
| GOREV_BOLUM_3 | The Climb | Tırmanış | Clear 15 levels in Levels | Bölümler'de toplam 15 seviye geç |
| GOREV_BOLUM_4 | Toward the Top | Zirveye Doğru | Clear 30 levels in Levels | Bölümler'de toplam 30 seviye geç |
| GOREV_ODULLERI | %d tasks done  +%d | %d görev tamam  +%d | — | — |

(Açıklama anahtarı = id + `_ACIKLAMA`.)

### Task 4: Bitiriş
- [ ] Tam koşu `TUMU GECTI`, iki duman, `--quit` temiz; APK (`build/theshield-debug.apk`). Tablete yükleme Claude'da kalır, yükleme yapma.
- [ ] `docs/PLAN.md` §44: "Çaylak görevleri" maddesine "(2026-12-12: ayrı sekme kalktı, Görevler'de kademeli; ana oyun
  ölümünde biten görevler kendiliğinden toplanır)" notu ve İlerleme'ye bir satır.
- [ ] Rapor: ne yapıldı, sapmalar, test sonuçları.

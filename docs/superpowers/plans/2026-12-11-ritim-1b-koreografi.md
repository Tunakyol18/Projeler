# Ritim Modu 1b-1 — Koreografi Motoru — Uygulama Planı

> **Uygulayıcı için:** Görevleri sırayla uygula (`- [ ]`). Her görevde önce test yaz, kaldığını gör. Commit yapma.

**Amaç:** `analiz.json`'dan şarkıya özel, **rastgele olmayan** bir ok haritası üreten Godot koreografi motoru ve
onu oynatan deneme sahnesi. Nabız hareketi (B) bu planda **yok** (ayrı plan 1b-2); bölüme göre hız (A) var.

**Mimari:** Python analizi sürüm 2'ye çıkar (vurgular + bölüm kümesi). Godot'da `RitimAnalizi` dosyayı okur,
`RitimKoreografi` bölüm → saldırı → cümle → ok zinciriyle olay listesi üretir, `RitimAkisi` olayları ses saatine göre
`OkUretici`'ye verir. Asıl oyun koduna dokunulmaz (ilk denemedeki `oyun.gd` kancası yeterli).

**Spec:** `docs/superpowers/specs/2026-12-11-ritim-modu-design.md` — özellikle §7.1, §7.2, **§7.2.1 (ritim
desenleri)**. Oku. İlk deneme kodu: `deneme/ritim/` (ses saati ve `RitimAkisi` burada).

## Global Constraints
- Godot kuralları (AGENTS.md): renk yalnız `Tema.renk`, sabit piksel yok, Türkçe adlar, LF + UTF-8.
  Deneme sahnesinin geliştirici yazıları `tr()` muaf (oyuncuya gitmez).
- **Rastgelelik yok:** aynı `analiz.json` + aynı zorluk → birebir aynı harita. Gerekirse tek bir sabit tohumlu
  `RandomNumberGenerator` (tohum = `hash(str(analiz.sure) + str(analiz.vuruslar.size()))`).
- Adillik: ardışık iki varış arası ≥ `Zorluk.ASGARI_BOSLUK` (0,25 sn); ters yön (180°) ≥ 0,35 sn. Kıskaç çiftinin
  iki oku aynı anda varır (istisna).
- Tüm motor sayıları `ritim_koreografi.gd` başında tek `const` bloğunda.
- Testler: Godot `-- test_koreografi test_ritim`; Python `build/ritim/py/Scripts/python -m pytest araclar/ritim_analiz -q`.
  Sonda bir kez `duman_oyun`. Tam koşu yok. APK yok, commit yok. Şarkıları kopyalama.
- Bitince `build/ritim/1b1_rapor.md` yaz (Claude bekliyor).

## Review Focus
1. **Tekrar:** aynı kümedeki iki nakarat, bölüm başına göre göreli zamanlarda birebir aynı (yön, tür, alanlar) ok dizisi.
2. **Vuruşa oturma:** her ok varışı bir vurgu ya da ızgara noktasına (½/¼ vuruş) ±1 ms denk; ızgara dışı ok yok.
3. **Kıskaç oynanabilir:** ayna hakkı ısırıklardan önce verilir; ısırıklar ayna süresi/blok sınırını aşmaz.
4. **Despacito girişi:** vuruş boşluklarında ok yağmuru ya da uzun ölü boşluk yok (ızgara tamamlanır, yoğunluk düşük).
5. **Deneme sahnesi:** şarkı + analiz yoksa çökmeden ne yapılacağını söyler; varsa harita kurulup oynar.

---

### Görev 1: Analiz sürüm 2 (Python)
**Dosyalar:** `araclar/ritim_analiz/analiz.py`, `sema.py`, `tik_kaydi.py` (dokunma gerekmezse dokunma), testler.

- **`kume`:** `bolumleri_bul_ozbenzerlik` içinde zaten hesaplanan `_kume` silinmesin, `kume` olarak yazılsın
  (birleştirilen bölümler çoğunluk kümesini alır). Kümeler 0'dan ardışık numaralanır (ilk görünme sırasına göre).
- **`vurgular`:** `librosa.effects.hpss` ile ayrılan **perkusif** ve **harmonik** sinyallerden
  `librosa.onset.onset_strength` + `librosa.util.peak_pick` (komşuluk ~50 ms, eşik uyarlamalı). Her tepe:
  vuruş ızgarasının ¼ alt bölümlerinin (ardışık iki vuruş arası 4'e bölünür) en yakınına **40 ms içindeyse** oturtulur,
  değilse atılır. `guc` tür içinde 0..1 (95. yüzdelikle ölçekle, 1'de kırp). Aynı noktada aynı türden iki vurgu → güçlüsü.
  `tur`: `"perkusif"` | `"melodik"`.
- `surum: 2`. `sema.dogrula` v1'i de kabul etmeye devam eder; v2'de: `vurgular` zamana göre artan,
  `0 ≤ t ≤ sure`, `guc` 0..1, `tur` kümesi; her bölümde `kume` ≥ 0 tamsayı.
- [ ] Testler: `test_v2_gecerli`, `test_v2_bilinmeyen_vurgu_turu_hata`, `test_v2_kume_eksik_hata`,
  sentetik testte (`@yavas`) **perkusif vurguların ≥ %90'ı beklenen kick/snare zamanlarında** (20 ms) ve
  hepsi ¼ ızgarada.
- [ ] İki şarkı için yeniden üret: `build/ritim/<ad>_beat_this_analiz.json` (v2). Bölüm/küme listesini rapora yaz.

### Görev 2: `RitimAnalizi` (Godot okuyucu)
**Dosya:** `deneme/ritim/ritim_analizi.gd` (`class_name RitimAnalizi`, `RefCounted`); test `testler/test_koreografi.gd`.

**Arayüz:**
- `static func yukle(yol: String) -> RitimAnalizi` (hata → `null`, `hata` metni `static var son_hata: String`).
- `static func sozlukten(veri: Dictionary) -> RitimAnalizi` (testler için).
- Alanlar: `sure: float`, `bpm: float`, `vuruslar: PackedFloat64Array`, `olcu_baslari: PackedFloat64Array`,
  `bolumler: Array[Dictionary]` (`bas, bit, etiket, kume`; v1'de `kume` = etikete göre sıra), `vurgular: Array[Dictionary]`
  (v1'de boş), `enerji_adim: float`, `enerji: PackedFloat32Array`.
- `func enerji_ort(bas: float, bit: float) -> float`
- `func izgara() -> PackedFloat64Array`: vuruşlar + **boşluk tamamlama**: ardışık iki vuruş arası medyan aralığın
  1,5 katından büyükse, aradaki yer medyan aralıkla (sonraki gerçek vuruşa hizalı, geriye doğru) doldurulur.
- `func alt_izgara(bolme: int) -> PackedFloat64Array` (`izgara()`'nın her aralığını `bolme`'ye bölen noktalar).
- [ ] Testler: `test_analiz_v2_okunur`, `test_analiz_bozuk_null`, `test_izgara_bosluk_tamamlanir`
  (vuruşlar 0,0.5,…,2.0, sonra 5.0, 5.5 → 2.5…4.5 eklenir), `test_alt_izgara_ceyrek`.

### Görev 3: `RitimKoreografi` — bölüm → saldırı, cümle, desenler, hız (A)
**Dosyalar:** `deneme/ritim/ritim_koreografi.gd` (`class_name RitimKoreografi`), `deneme/ritim/ritim_desenleri.gd`
(`class_name RitimDesenleri`, saldırı başına cümle deseni fonksiyonları); test `testler/test_koreografi.gd`.

**Arayüz:**
- `const KOLAY := 0, ORTA := 1, ZOR := 2`
- `static func olustur(analiz: RitimAnalizi, zorluk: int) -> Array[Dictionary]` — **varış zamanına** göre sıralı olaylar:
  - ok: `{ "tur": "ok", "zaman": varış (sn), "varis": uçuş süresi (sn), "yon": int, "yol": int, "sapma": float,
    "isirik": bool, "cift": int, "yalanci": bool, "aldatmaca": bool, "pingpong_ses": String,
    "bolum": int, "saldiri": String }`
  - ışık: `{ "tur": "duyuru", "zaman": yanma anı, "yon": int, "a": bool, "bolum": int }`
  - ayna: `{ "tur": "ayna_hakki", "zaman": verilme anı, "bolum": int }`
  - bölüm başı: `{ "tur": "bolum", "zaman": bas, "bolum": int, "saldiri": String }` (deneme sahnesi ekrana yazar)

**Kararlar:**
1. **Bölüm → saldırı (küme bazlı, deterministik):** her kümenin ortalama enerjisi hesaplanır. `intro` → `YAGMUR`,
   `outro` → `KUSATMA`. Diğer kümeler enerjiye göre sıralanır: en yüksek enerjili küme(ler) sırayla
   `KISKAC`, `GIRDAP`, `ALDATMACA`; orta → `FIRTINA`, `PINGPONG`; düşük → `YAGMUR`. **Aynı küme = aynı saldırı.**
   Kolayda `KISKAC` yerine `GIRDAP`.
2. **Cümle:** bölüm, `olcu_baslari`'na göre 2 ölçülük cümlelere bölünür (ölçü başı yoksa 8 vuruş). Bölümün son
   kısa parçası son cümleye katılır.
3. **Ok yuvaları (cümle içi):** adaylar = cümledeki vurgular (perkusif öncelikli) + ızgara vuruşları
   (vurgu yoksa). Yoğunluk = taban × bölüm enerjisi × zorluk çarpanı (kolay 0,5 / orta 0,75 / zor 1,0);
   en güçlü adaylardan seçilir, ölçü başları her zaman aday. Adillik kuralı sağlanmayan aday atlanır.
4. **Tekrar:** desen, **küme + bölüm içi cümle sırası** ile belirlenir; vurgular göreli zamanda biraz farklı olsa
   bile aynı küme aynı yön dizisini alır. Uygulama: her kümenin ilk bölümünün haritası üretilir, aynı kümenin sonraki
   bölümleri o haritayı bölüm başına göre **göreli** kopyalar (zamanlar en yakın ızgara/vurgu noktasına oturtulur;
   bölüm daha kısaysa kesilir, uzunsa cümleler baştan döner).
5. **Yön desenleri (`RitimDesenleri`), cümle başına:**
   - `YAGMUR`: cümle boyunca tek yön; her cümle saat yönünde bir sonraki yön; `yol = ACILI`, `sapma` cümle içinde
     sabit (±ACILI_AZAMI'nın yarısı, tohumdan).
   - `FIRTINA`: 2–4 oklu gruplar; grup sınırı = vurgular arası en büyük boşluklar; her grup başka yön.
   - `PINGPONG`: cümlenin ilk yarısında yuvalarda `duyuru` ışıkları (A/B tarafı dönüşümlü), ikinci yarısında oklar
     **aynı sırayla** (soru–cevap); `pingpong_ses` ping/pong.
   - `GIRDAP`: her okta saat yönünde dönüş, `yol = SARMAL`.
   - `ALDATMACA`: her ölçüde bir yavaş `yalanci` ok (uçuşu ×3,2) ölçünün son vuruşunda varır; arada hızlı beyaz
     oklar vurgularda ve **önce** varır (`aldatmaca = true` hepsinde).
   - `KISKAC`: güçlü yuvalarda (ölçü başı + guc ≥ 0,7) zıt yönden **ısırık çifti** (`isirik`, ortak `cift`),
     diğer yuvalarda tek ok. Bölüm başında `ayna_hakki` olayı; ilk ısırık en erken 1 ölçü sonra; bir ayna
     süresinde (`CifteKalkan.SURE` = 8 sn) en çok `CifteKalkan.AZAMI_BLOK` (6) ısırık; sonra yeni `ayna_hakki` +
     1 ölçü boşluk.
   - `KUSATMA`: dört yön sırayla, uçuş ×1,5.
   - **Güçlü an:** ölçü başı + `guc ≥ 0,85` olan yuvada (Kıskaç dışı) yön, önceki okun **tersi** (ters yön boşluğu
     sağlanmıyorsa komşu).
6. **Hız (A):** bölüm varış süresi = `lerp(1,6, 0,8, bölüm_enerjisi)` × zorluk (kolay 1,2 / orta 1,0 / zor 0,85);
   saldırı çarpanları (Aldatmaca yalancı ×3,2, Kuşatma ×1,5) üstüne. Bir okun varışı hangi bölümdeyse o bölümün süresi.
- [ ] Testler (`analiz` sözlükten kurulur; 120 BPM, 4/4, kurgu bölümler `intro/verse/chorus/verse/chorus/outro`,
  iki chorus aynı kümede; vurgular sentetik):
  - `test_koreografi_deterministik` (iki çağrı birebir aynı)
  - `test_ayni_kume_ayni_desen` (iki chorus'un göreli ok dizileri eşit: yön, saldırı, isirik)
  - `test_oklar_izgarada` (her ok `zaman`ı `alt_izgara(4)` noktasına ±1 ms)
  - `test_adillik_bosluklari` (0,25 / terste 0,35; Kıskaç çifti hariç)
  - `test_kiskac_ayna_once` (ilk ısırıktan ≥ 1 ölçü önce `ayna_hakki`; 8 sn'de ≤ 6 ısırık)
  - `test_pingpong_isik_sirasi_ok_sirasi` (bir cümledeki duyuru yönleri dizisi = ok yönleri dizisi)
  - `test_enerji_hizi` (yüksek enerjili bölümün `varis`'i düşük enerjiliden kısa)
  - `test_zorluk_yogunluk` (ok sayısı KOLAY < ORTA < ZOR)
  - `test_bos_analiz_bos_harita`

### Görev 4: `RitimAkisi` güncellemesi ve deneme sahnesi
**Dosyalar:** `deneme/ritim/ritim_akisi.gd`, `deneme/ritim/ritim_deneme.gd`, `deneme/ritim/ritim_dene.bat`;
test `testler/test_ritim.gd`'deki akış testleri güncellenir.

- `RitimAkisi._init(olaylar: Array[Dictionary], saat: Callable, varis_getir: Callable)`:
  - `ok`: `zaman − saat ≤ UYARI_SURESI + olay.varis` olunca `{"tur":"uyari", "yon", "sure": (zaman − saat − UYARI_SURESI) / varis_getir.call(), "yol", "sapma", "isirik", "cift", "yalanci", "aldatmaca", "pingpong_ses"}` yayar (`sure` ≥ EN_KISA_SURE).
  - `duyuru`: `zaman ≤ saat` olunca `{"tur":"duyuru","yon","a"}` yayar.
  - `ayna_hakki` ve `bolum`: `zaman ≤ saat` olunca `sinyal`le bildirir: `signal ayna_hakki_geldi`, `signal bolum_basladi(no: int, saldiri: String)`.
- `ritim_deneme.gd`: argümanlar `--sarki <yol> [--analiz <json>] [--zorluk …]`. `--analiz` yoksa
  `res://build/ritim/<şarkı adı>_beat_this_analiz.json` aranır; yoksa ekranda tek satır: "Analiz yok: önce
  `ritim_dene.bat` ile aç (Python analizi otomatik çalışır)". Analiz varsa `RitimKoreografi.olustur` → `RitimAkisi`.
  `ayna_hakki_geldi` → `oyun.cifte.hak_ver()`. Sayaç satırına o anki bölüm no + saldırı adı eklenir.
  Eski `VurusBulucu`/`RitimHaritasi` yolu kaldırılmaz ama kullanılmaz (`--eski` ile çalışır).
- `ritim_dene.bat`: sürüklenen/seçilen şarkı için JSON yoksa önce
  `build\ritim\py\Scripts\python araclar\ritim_analiz\analiz.py "<şarkı>" --yontem beat_this` çalıştırır, sonra Godot'u
  `--sarki … --analiz …` ile açar. Şarkı verilmezse önce PowerShell ile dosya seçme penceresi açar
  (`System.Windows.Forms.OpenFileDialog`, başlangıç `build\ritim\sarkilar`). CRLF.
- [ ] Testler (akış): `test_akis_ok_varis_vurusa_denk` (yeni olay biçimiyle), `test_akis_duyuru_zamaninda`,
  `test_akis_ayna_sinyali`, `test_akis_bolum_sinyali`.
- [ ] `-- test_koreografi test_ritim` → `TUMU GECTI`; `duman_oyun` → `DUMAN GECTI`;
  `--headless --path . --quit` → `SCRIPT ERROR` yok.
- [ ] Başsız dene: `ritim_deneme.tscn --quit-after 1200 -- --sarki <GangamStyle.mp3>` → konsolda bölüm/saldırı satırları,
  hata yok.

### Görev 5: Rapor
- [ ] `docs/PLAN.md` §38'in altına "§38.1 1b-1 koreografi" (dosyalar, nasıl oynanır, kısa sonuç).
- [ ] **En son** `build/ritim/1b1_rapor.md`: iki şarkı × orta zorluk için bölüm → küme → saldırı tablosu, ok sayıları
  (zorluk başına), Kıskaç ısırık sayısı, kendi gözlemlerin, komutların son satırları, `git status --short`,
  "(uygulayıcı)" kararları.

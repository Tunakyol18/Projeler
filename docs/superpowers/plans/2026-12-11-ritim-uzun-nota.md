# Ritim Modu — Uzun Notalar (A: düz tutma) — Uygulama Planı

> **Uygulayıcı için:** Görevleri sırayla uygula. Her görevde önce testi yaz, kaldığını gör, sonra kodu yaz.
> Commit yapma. Yalnız bu plandaki dosyalara dokun.

**Amaç:** Müzikte uzayan seslere (vokal uzatması, synth tutması) **uzun nota** eklemek: yay kalkana değer, ardından
gelen kuyruk bitene kadar oyuncu kalkanı o yönde **basılı tutar**. (Açılı sürükleme = B aşaması, bu planda yok.)

**Bağlam (oku):** `docs/superpowers/specs/2026-12-11-ritim-modu-design.md` §7.2.1 ve **§7.2.2 (yay modu)**;
`docs/PLAN.md` §38.6. Ritim modunda **ok yok**: oyunu `deneme/ritim/ritim_yay.gd` (RitimYay) oynatır; harita
`deneme/ritim/ritim_koreografi.gd` (RitimKoreografi), analiz okuyucu `deneme/ritim/ritim_analizi.gd`, Python analizi
`araclar/ritim_analiz/analiz.py` + `sema.py`. Deneme sahnesi `deneme/ritim/ritim_deneme.gd`.

## Global Constraints
- Rastgelelik yok; aynı analiz + zorluk = aynı harita; aynı küme = aynı desen (uzun notalar dahil).
- "Her hamle bir dönüş" kuralı korunur: uzun notadan sonraki hamle başka yönden gelir.
- Tüm sayılar ilgili dosyanın başındaki `const` bloğunda. Renk yalnız `Tema.renk(...)`. Türkçe ad/yorum, LF + UTF-8.
- Asıl oyun koduna (`scriptler/`, `arayuz/`, `autoload/`) dokunma.
- Testler: Python `build/ritim/py/Scripts/python -m pytest araclar/ritim_analiz -q`;
  Godot `--script res://testler/calistir.gd -- test_koreografi test_ritim` → `TUMU GECTI`;
  `--headless --path . --quit` → `SCRIPT ERROR` yok. Yeni `class_name` yoksa `--import` gerekmez; varsa önce `--import`.
  Tam koşu yok, APK yok, commit yok, şarkı kopyalama yok.
- Bitince `build/ritim/uzun_rapor.md` yaz (Claude bekliyor). Raporu yazınca dur, ek iş yapma.

## Review Focus
1. Uzun nota sırasında **başka hamle yok**; bitişten sonraki hamle gereken boşluğa (`gereken_bosluk`, bitişten ölçülür) uyuyor.
2. Kolayda yalnız belirgin ve uzun olanlar (≥ 3 vuruş); cümle (2 ölçü) başına en çok bir uzun nota.
3. Tutma kuralı: yön doğru **ve** basılı (klavyede o yönün tuşu / dokunmatikte parmak ekranda / farede tuş basılı).
4. Gerçek şarkılarda uzun nota sayısı makul (Gangnam/Despacito orta: bölüm başına 0–3); hiç çıkmıyorsa raporda nedenini yaz.

---

### Görev 1: Analiz sürüm 3 — `uzunlar` (Python)
**Dosyalar:** `analiz.py`, `sema.py`, `test_analiz.py`, `test_analiz_sentetik.py`.
- `uzunlar: [{"bas": float, "bit": float, "guc": 0..1}]`, `bas` artan, `0 ≤ bas < bit ≤ sure`.
- Yöntem (öneri; daha iyisini bulursan rapora yaz): HPSS'in **harmonik** sinyali; kare başına harmonik RMS ve
  `chroma_cqt`. Bir melodik vurgudan başlayıp harmonik enerji tepe değerinin ≥ %50'sinde kaldığı **ve** baskın
  chroma sınıfı değişmediği sürece süren bölge = uzun ses. Biter: enerji düşer, baskın ton değişir ya da güçlü yeni
  melodik vurgu gelir. **≥ 2 vuruş** sürenler alınır. `bas` en yakın ¼ ızgara noktasına (40 ms içinde), `bit` en yakın
  **vuruşa** oturtulur. `guc` = bölgenin ortalama harmonik enerjisi, şarkı içinde 95. yüzdelikle 0..1.
  Çakışan iki uzun → güçlüsü kalır.
- `surum: 3`; `sema.dogrula` 1, 2, 3'ü kabul eder; v3'te `uzunlar` zorunlu ve doğrulanır.
- [ ] Testler: `test_v3_gecerli`, `test_v3_uzun_bit_bastan_once_hata`, `test_v3_uzunlar_eksik_hata`;
  sentetikte (`@yavas`): kısa notalar arasında 2 sn süren sabit ton → **tam bir** uzun, `bas`/`bit` beklenenden
  ≤ 1 vuruş farklı; kısa notalardan uzun çıkmaz.
- [ ] İki şarkının analizini yeniden üret (`build/ritim/<ad>_beat_this_analiz.json`) **ve** aynısını
  `deneme/ritim/analizler/` altına kopyala (web sürümü oradan okur). Uzun sayısı ve toplam süreyi rapora yaz.

### Görev 2: Okuyucu ve harita (Godot)
**Dosyalar:** `ritim_analizi.gd`, `ritim_koreografi.gd`, `testler/test_koreografi.gd`.
- `RitimAnalizi.uzunlar: Array[Dictionary]` (`bas, bit, guc`; v1/v2'de boş).
- Ok olayına yeni alan **`bitis: float`** (normal hamlede `0.0`; uzun notada tutmanın bittiği an). Tüm ok olaylarında bulunur.
- Yerleştirme kuralları (const'lar: `UZUN_EN_KISA_VURUS: Array[float] = [3.0, 2.0, 2.0]` kolay/orta/zor,
  `UZUN_EN_AZ_GUC := 0.3`):
  - Her cümlede (2 ölçü) en çok **bir** uzun nota: o cümlede başlayan, uzunluğu yeterli, gücü yeterli uzunlardan en güçlüsü.
  - Uzunun `bas`ına **±yarım vuruş** içindeki hamle uzun nota olur (`bitis = uzun.bit`); yoksa `bas`a yeni hamle eklenir.
  - `(bas, bitis)` aralığındaki diğer hamleler silinir. Bitişten sonraki ilk hamle, `bitis`'ten itibaren
    `gereken_bosluk` kuralına uyar (adillik düzeltmesi uzun notada önceki zaman olarak `bitis`'i kullanır).
  - Ping-Pong bölümlerinde uzun nota yok (ışık–ok eşleşmesi bozulmasın). Aldatmaca yalancı okları uzun olmaz.
  - Tekrar: aynı kümenin sonraki bölümleri uzun notaları da göreli kopyalar (`bitis` dahil).
- [ ] Testler (sentetik analize `"uzunlar": [{"bas": 18.0, "bit": 20.0, "guc": 0.8}]` ekleyen yardımcıyla):
  - `test_analiz_v3_uzunlar_okunur`
  - `test_uzun_nota_haritada` (ORTA: `zaman≈18`, `bitis≈20` olan tek hamle; `(18, 20.22)` arasında başka hamle yok)
  - `test_uzun_nota_kolayda_kisa_atlanir` (2 vuruşluk uzun KOLAY'da yok, ORTA'da var)
  - `test_uzun_sonrasi_bosluk` (bitişten sonraki hamle `gereken_bosluk`'a uyar ve farklı yönde)
  - `test_ayni_kume_uzun_ayni` (iki nakarata göreli aynı uzun konunca ikisinde de göreli aynı `zaman/bitis`)
  - mevcut testler geçmeye devam.

### Görev 3: Yayda kuyruk ve tutma (RitimYay)
**Dosyalar:** `ritim_yay.gd`, `ritim_deneme.gd`, `testler/test_ritim.gd`.
- **Görüntü:** `bitis > 0` olan yayın arkasında, aynı açı aralığında dolu bir **kuyruk bandı** (halka dilimi):
  iç kenar `yay_yaricapi(zaman − simdi)`, dış kenar `yay_yaricapi(bitis − simdi)` (ikisi de `ic`'nin altına inmez;
  `yay_yaricapi` dış sınırı kırpar, kuyruğun görünmeyen kısmı çizilmez). Renk yayın rengi, saydamlık ~0,45.
  Tutulurken kalkan çizgisinde sürekli parlama (`vurgu` rengi).
- **Kural (test edilebilir, saf fonksiyonlarla):**
  - Baş: bugünkü gibi `donus()` ile yargılanır. Baş MÜKEMMEL/İYİ/ERKEN ise yay **tutma** durumuna geçer.
  - `tut(simdi: float, bakilan_yon: int, basili: bool) -> void`: her karede çağrılır. Tutma durumundayken
    `bakilan_yon != yon or not basili` ve `simdi < bitis − IYI_PENCERE` ise **KOPTU** (sayılır, yazı, tutma biter).
    `simdi ≥ bitis − IYI_PENCERE`'ye kadar tutulduysa **TUTTU** (sayılır, yazı, `Ses.blok()`, parlama).
  - Baş ISKA ise kuyruk ayrıca sayılmaz.
  - Tutma sürerken sıradaki yaylar normal görünür; sıradaki yay ancak tutma bitince yargılanabilir hâle gelir.
  - `sayilar`'a `TUTTU` ve `KOPTU` eklenir. Geliştirici satırında görünür.
- **Basılı bilgisi** (`ritim_deneme.gd` sağlar, `RitimYay.kur(..., basili_getir: Callable)` ile; `basili_getir.call(yon) -> bool`):
  klavyede `oyun.gd`'deki `TUS_YONLERI` eşlemesine göre o yönün tuşlarından biri basılı (`Input.is_physical_key_pressed`
  ya da `Input.is_key_pressed`), **veya** ekranda en az bir parmak (InputEventScreenTouch basıldı/bırakıldı sayımı),
  **veya** fare sol tuşu basılı.
- [ ] Testler: `test_uzun_tuttu` (baş mükemmel, bitişe kadar `tut(..., yon, true)` → TUTTU 1),
  `test_uzun_koptu_birakinca` (ortada `basili=false` → KOPTU 1), `test_uzun_koptu_yon_degisince`,
  `test_uzun_basi_iska_kuyruk_sayilmaz`, `test_uzun_sonrasi_sirada_yay_yargilanir`.

### Görev 4: Doğrulama ve rapor
- [ ] Python ve Godot testleri; `--quit` temiz; başsız `ritim_deneme.tscn --quit-after 30 -- --sarki <GangamStyle.mp3> --zorluk orta`
  ve Despacito (hata yok; uzun nota sayısını yazdır).
- [ ] `docs/PLAN.md` §38.6 altına 3–4 satır "uzun notalar (A)".
- [ ] **En son** `build/ritim/uzun_rapor.md`: yöntem, iki şarkı × üç zorluk uzun nota sayısı ve ortalama uzunluğu
  (vuruş), bölüm başına dağılım, örnek 5 uzun notanın zamanı (kulakla kontrol için), "(uygulayıcı)" kararları,
  komut çıktılarının son satırları, `git status --short`.

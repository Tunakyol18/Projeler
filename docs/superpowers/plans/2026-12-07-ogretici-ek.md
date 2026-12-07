# Öğretici eki — boş alan, tanıtım kartı, tam kalkan — Uygulama planı

> **Ajan için:** GEREKLİ ALT BECERİ: superpowers:executing-plans (görev görev, TDD). Adımlar `- [ ]`.

**Amaç:** İlk kez görülen saldırının öğreticisi boş alanda, önce tanıtım kartıyla başlar; "İzle" kalkar;
tam kalkan (halka) ilk kazanılınca öğretilir; ayna ve halka sayaçları ayrılır; halka "Nabızlı" görünür.

**Mimari:** `SaldiriAkisi` bir `Callable` ile sıradaki saldırıyı alan boşalana dek tutar. `Ogretici`
durum makinesine `TANITIM` aşaması eklenir. HUD'a ortada tanıtım kartı gelir. Halka çizimi
`HalkaCizim`'e taşınır; hayalet gösterim `"HALKA"` için `HalkaAkis` ile tek ok oynatır.

**Teknoloji:** Godot 4.7, GDScript, `TestTemel` (`dogrula`).

**Tasarım:** `docs/PLAN.md` **§26** (bağlayıcı). Önceki hayalet tasarımı: §25.

## Genel kurallar (CLAUDE.md)
- Sabit piksel yok: boyutlar kısa kenar `S` (ya da halka yarıçapı) oranı.
- Renkler yalnızca `Tema.renk(...)` / `Tema.efekt(...)`; scriptte renk sabiti yok.
- Ekrandaki her metin `tr()` ile; `ceviri/metinler.csv` TR + EN. CSV değişince `--import`.
- Çizim `_draw()` ile; PNG yok. Ayar sayıları dosyanın başında `const`.
- Türkçe ad ve yorum. Dosyalar **LF** (CRLF yazarsan `sed -i 's/\r$//'`).
- **Commit yapma** (kullanıcı isteyince Claude yapar). Dal: `gemini/hayalet-ogretici`, mevcut
  commitlenmemiş hayalet çalışmasının üstünde devam.
- Testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- <dosyalar>`;
  yeni `class_name` sonrası önce `--headless --path . --import`.

## İnceleme odağı (testlerin kapsamadığı riskler)
1. Alan boşalmasını beklerken akış donup kalmamalı (yolda ok kalmayınca kart mutlaka gelir).
2. Tanıtım sırasında çift dokunuş aynayı açmamalı; pause/geri tuşu tanıtımı bozmamalı.
3. Tekrar/menüye dönüş tanıtım kartını ve hayalet halkayı temizlemeli.
4. Halka öğreticisi beklerken halka kırılırsa öğretici o kartta gösterilmemeli.
5. Yatay ve dikeyde tanıtım kartı kalkan/kalple çakışmamalı (ekran görüntüsüyle kontrol).

---

### Görev 1: Ayrı sayaçlar — ayna 30, tam kalkan 50/25

**Dosyalar:** `scriptler/cifte_kalkan.gd`, `testler/test_cifte_kalkan.gd`, `scriptler/oyun.gd`
(`_blok_say`), `testler/duman_durum.gd`, `testler/duman_oyun.gd` (`GEREKEN_BLOK`/`sayac` kullanımları).

**Arayüz (üretir):**
- `const AYNA_BLOK := 30`, `const HALKA_BLOK_YAVAS := 50`, `const HALKA_BLOK_HIZLI := 25`,
  `const HALKA_HIZLI_KADEME := 3` (kademe ≥ 3 → 25). `GEREKEN_BLOK` ve `sayac` kalkar.
- `var ayna_sayac := 0`, `var halka_sayac := 0`.
- `const KAZANC_AYNA := 1`, `const KAZANC_HALKA := 2`.
- `static func halka_gereken(kademe: int) -> int`.
- `func blok_kaydet(kademe: int) -> int` — bu blokla kazanılanların bit maskesi (0 = yok).
  Ayna sayacı yalnızca `hak_var` iken durur (açıkken sayar); halka sayacı `halka_var` iken durur.
  Kademe yükselince sayaç yeni eşiği zaten geçtiyse o blokta kazanılır. Kazanınca o sayaç 0'lanır.
- `hak_ver()` (bölüm) aynen ikisini de doldurur, iki sayacı 0'lar.

- [x] **Adım 1: Testleri yaz** (eski `test_40_blokta_hak`, `test_hak_varken_sayac_durur`,
  `test_acikken_bloklar_yeni_hakka_sayar` bu yeni testlerle değiştirilir):
  - `test_30_blokta_ayna`: 29 blok → `hak_var` false; 30. blok `KAZANC_AYNA` biti, `hak_var` true, `halka_var` false.
  - `test_halka_yavasta_50`: kademe 1 ile 49 blok → `halka_var` false; 50. blokta `KAZANC_HALKA` biti.
  - `test_halka_hizlida_25`: kademe 3 ile 25. blokta halka; kademe 4 de 25.
  - `test_kademe_yukselince_esik_gecilmisse_hemen`: kademe 2 ile 30 blok (halka yok) → kademe 3 ile
    sıradaki blokta `KAZANC_HALKA`.
  - `test_ayna_dolunca_ayna_sayaci_durur`: ayna doluyken 30 blok daha → `ayna_sayac` 0 kalır, halka saymayı sürdürür.
  - `test_halka_dolunca_halka_sayaci_durur`.
  - `test_acikken_ayna_yeni_hakka_sayar`: `ac()` sonrası 30 blok → yeni `hak_var`.
  - `test_hak_ver_ikisini_doldurur`: `hak_ver()` → ikisi true, iki sayaç 0.
- [x] **Adım 2:** `-- test_cifte_kalkan` → yeni testler KIRMIZI.
- [x] **Adım 3:** `cifte_kalkan.gd`'yi uygula; üst yorumu yeni kurala göre güncelle (PLAN.md §26).
- [x] **Adım 4:** `oyun._blok_say`: `var kazanc := cifte.blok_kaydet(HizOku.kademe_bul(gecen_sure))`;
  `kazanc != 0` ise `_halkayi_goster()`, `_yetenekleri_guncelle()`, `Ses.an_cal("hak")`.
  **İlk ayna öğreticisi bloğunu tamamen sil** (`OGRETICI_AYNA`, `AYNA_OGRETICI_SURESI`,
  `hayalet.cift_dokunus_goster`). `hayalet_gosterim.gd`'de `cift_dokunus_goster` ve `_yalniz_dokunus`
  artık kullanılmıyorsa sil. CSV'den `OGRETICI_AYNA` satırını sil. `duman_durum._ayna_ogreticisi`'ni
  "ilk aynada öğretici/yazı çıkmaz" kontrolüne çevir. Duman testlerindeki `GEREKEN_BLOK` → `AYNA_BLOK`,
  `sayac` → `ayna_sayac`.
- [x] **Adım 5:** `--import`, sonra `-- test_cifte_kalkan test_ceviri test_ogretici` → GEÇER.

### Görev 2: Akış — görülmemiş saldırıdan önce alanı boşalt

**Dosyalar:** `scriptler/saldiri_akisi.gd`, `testler/test_akis.gd`.

**Arayüz (üretir):**
- `var ogretici_bekle: Callable` — `func(ad: String) -> bool`; geçerli değilse hiç beklenmez.
- `var _bekleyen_tanim := {}` — serbest bölüm biterken **bir kez** seçilen saldırı (her karede yeniden seçilmez).
- `_serbest_ilerle` sonu: `_serbest_kalan <= 0` iken tanım boşsa `Saldiri.sec(...)` ile seç; ardından
  `ogretici_bekle` geçerli, `call(tanim["ad"])` true ve `kalan_varis() > 0.0` ise **dön** (kart yok,
  yeni serbest ok yok); değilse `saldiri_kur(tanim, t)` ve tanımı boşalt.

- [x] **Adım 1: Testler** (`test_akis.gd`):
  - `test_ogretici_bekle_yoldaki_ok_bitene_dek_kart_vermez`: `ogretici_bekle = func(_ad): return true`;
    serbest bölümde ok doğduktan sonra serbest süre bitince `kart` olayı **gelmez**, `kalan_varis()`
    0 olunca sonraki `ilerle` çağrısında gelir; bekleme boyunca hiç `uyari` olayı yok.
  - `test_ogretici_bekle_yoksa_hemen_kart`: Callable yokken davranış eskisi gibi (kart, serbest süre biter bitmez).
  - `test_ogretici_bekle_false_ise_beklemez`.
  - `test_beklenen_saldiri_degismez`: bekleme sırasında Callable'a gelen ad her çağrıda aynı ve gelen
    `kart` olayının `ad`'ı o ad.
- [x] **Adım 2:** `-- test_akis` → KIRMIZI. **Adım 3:** uygula. **Adım 4:** `-- test_akis test_hayalet_akis test_bolum_akisi` → GEÇER.

### Görev 3: `Ogretici` — TANITIM aşaması

**Dosyalar:** `scriptler/ogretici.gd`, `testler/test_ogretici.gd`.

**Arayüz:** `enum Asama { YOK, TANITIM, GOSTERIM, SIRA_SENDE }`, `const TANITIM_SURESI := 2.5`.
`basla(ad)` → `TANITIM`. `ilerle(gercek_delta, gosterim_bitti) -> String`: TANITIM süresi dolunca
`GOSTERIM`'e geçer (o karede `gosterim_bitti` yok sayılır); `AZAMI_GOSTERIM` yalnızca GOSTERIM'i sayar.
`girdi_acik()` TANITIM ve GOSTERIM'de false. `hiz_carpani()` aktifken 0 (aynı).

- [x] **Adım 1: Testler:** `test_basla_tanitimla_baslar`; `test_tanitim_suresi_dolunca_gosterim`
  (2,4 sn → TANITIM; 2,5 → GOSTERIM); `test_tanitimdan_gecerken_gosterim_bitti_yok_sayilir`
  (`ilerle(2.5, true)` sonrası asama GOSTERIM, SIRA_SENDE değil); `test_tanitimda_girdi_kapali`.
  Var olan testleri yeni ilk aşamaya göre düzelt (`test_baslayinca_oyun_durur` vb.).
- [x] **Adım 2:** KIRMIZI. **Adım 3:** uygula. **Adım 4:** `-- test_ogretici` → GEÇER.

### Görev 4: HUD — "İzle" ve sol öğretici yazısı kalkar, ortada tanıtım kartı

**Dosyalar:** `arayuz/hud.gd`, `arayuz/hud.tscn`, `ceviri/metinler.csv`, `testler/test_ceviri.gd`.

**Arayüz:**
- Silinir: `Izle` ve `OgreticiYazisi` düğümleri, `izle_goster/izle_gizle`, `ogretici_goster/ogretici_gizle`,
  `IZLE_*`, `OGRETICI_*` sabitleri; CSV'de `OGRETICI_IZLE`.
- Eklenir: `Tanitim` (Control) içinde `TanitimBaslik` ve `TanitimAciklama` (Label, ortalı, sarmalı).
  `func tanitim_goster(baslik: String, aciklama: String) -> void` (belirme 0,25 sn; `Ogretici.TANITIM_SURESI`
  sonunda 0,3 sn'de kaybolur), `func tanitim_gizle() -> void`, `temizle()` de gizler.
- Yerleşim: blok yatay ortada; dikey merkezi kalbin `TANITIM_YUKSEKLIK := 0.3` × S üstünde (Sıra sende
  ile aynı yer); en `minf(ekran.x - 2 × kenar boşluğu, 1.2 × S)`. Başlık `TANITIM_BASLIK_YAZI := 0.085` × S,
  saldırı adıyla aynı font/stil; açıklama `TANITIM_ACIKLAMA_YAZI := 0.04` × S (dikeyde 0.05), renk
  `Tema.renk("yazi")`. Başlık–açıklama arası 0,25 × başlık boyu.
- CSV (TR / EN, §26.2 tablosu): `ACIKLAMA_YAGMUR`, `ACIKLAMA_FIRTINA`, `ACIKLAMA_PINGPONG`,
  `ACIKLAMA_GIRDAP`, `ACIKLAMA_ALDATMACA`, `ACIKLAMA_KISKAC`, `ACIKLAMA_KUSATMA`, `ACIKLAMA_HALKA`,
  ve başlık `HALKA_ADI` = "Tam kalkan" / "Full shield".

- [x] **Adım 1: Test** (`test_ceviri`): her saldırı adı için `ACIKLAMA_<AD>` TR ve EN boş değil;
  `ACIKLAMA_HALKA`, `HALKA_ADI` var; `OGRETICI_IZLE` ve `OGRETICI_AYNA` yok.
- [x] **Adım 2:** KIRMIZI. **Adım 3:** CSV + HUD. `--import`. **Adım 4:** `-- test_ceviri` → GEÇER.

### Görev 5: `HalkaCizim` — "Nabızlı" tam kalkan

**Dosyalar:** oluştur `scriptler/halka_cizim.gd` (`class_name HalkaCizim`), `testler/test_halka_cizim.gd`;
değiştir `scriptler/arena_cizim.gd`.

**Arayüz:**
- `static func ciz(ci: CanvasItem, merkez: Vector2, r: float, zaman: float, belirme: float, kirilma: float) -> void`
  — `belirme` 0→1, `kirilma` 0 = sağlam, 0<k<1 kırılıyor, 1 = hiç çizme. Renk `Tema.renk("halka")`,
  ışık noktaları `Tema.renk("yazi")`, ışıma şiddeti `Tema.efekt("isima")` (0 ise ışıma çizilmez).
- `static func nefes(zaman: float) -> float` = `1 + NEFES_GENLIK * sin(zaman * NEFES_HIZ)`.
- `static func belirme_yaricapi(r: float, belirme: float) -> float` = `r * (0.6 + 0.4 * e)`, `e = 1-(1-belirme)^3`.
- Sabitler (halka yarıçapı `r` oranı; kullanıcının seçtiği önizlemeden):
  `KALINLIK := 0.24`, `NEFES_GENLIK := 0.04`, `NEFES_HIZ := 2.4`, `ISIK_HIZ := 1.6` (rad/sn),
  `KUYRUK := 10`, `KUYRUK_ARA := 0.07` (rad), `NOKTA := 0.12`, `BELIRME_SURESI := 0.45`,
  `KIRILMA_SURESI := 0.5`, `PARCA := 12`, `PARCA_DOLULUK := 0.7`, `KIRILMA_GENISLEME := 0.9`,
  `PARCA_KAYMA := 0.18`, `ISIMA_KATI := 2.2` (ışıma yayının kalınlık katı), `ISIMA_ALFA := 0.35`.
- Çizim: sağlam halka = önce (ışıma açıksa) `ISIMA_KATI × kalınlık`, alfa `ISIMA_ALFA × isima × e`
  yay; sonra `KALINLIK × r` kalın yay, yarıçap `belirme_yaricapi × nefes`, alfa `e`. Işık: açı
  `zaman × ISIK_HIZ`, `KUYRUK` nokta, k. nokta açı `− k × KUYRUK_ARA`, alfa `e × (1 − k/KUYRUK)`,
  yarıçap `NOKTA × r × (1 − k/12)`. Kırılma: `PARCA` yay, her biri dilimin `PARCA_DOLULUK`'u,
  yarıçap `r × (1 + KIRILMA_GENISLEME × k)`, kendi açısı yönünde `PARCA_KAYMA × r × k` kayar,
  kalınlık ve alfa `(1 − k)` ile söner.
- `arena_cizim.gd`: halka çizimi `HalkaCizim.ciz`'e geçer; `halka_kazanildi` tween'i
  `BELIRME_SURESI` (TRANS_CUBIC, EASE_OUT), `halka_kirildi` `KIRILMA_SURESI`. `_zaman` alanı ve
  `_process(delta)`: halka varken ya da kırılırken `_zaman += delta` ve `queue_redraw()`; yoksa çizim yok.
  Eski `HALKA_KALINLIK_ORANI`, `HALKA_NOKTA_SAYISI` kalkar.

- [x] **Adım 1: Testler:** `test_nefes_sinirli` (her zaman 0,96–1,04); `test_belirme_yaricapi_uclari`
  (0 → 0,6r; 1 → r); `test_belirme_monoton`.
- [x] **Adım 2:** `--import`, KIRMIZI. **Adım 3:** uygula. **Adım 4:** `-- test_halka_cizim` → GEÇER.
- [x] **Adım 5: Görsel kapı:** oyunda halka varken, belirirken ve kırılırken (yatay + dikey) 3 ekran
  görüntüsü al, kullanıcıya göster.

### Görev 6: Hayalet `"HALKA"` gösterimi

**Dosyalar:** oluştur `scriptler/halka_akis.gd` (`class_name HalkaAkis`), `testler/test_halka_akis.gd`;
değiştir `scriptler/hayalet_gosterim.gd`.

**Arayüz:**
- `HalkaAkis._init(yon: int)`; `const OK_ANI := 0.6` (halka belirdikten sonra);
  `func ilerle(delta: float, t: float) -> Array` — saati `OK_ANI`'yı geçtiği çağrıda **bir kez**
  `{"tur":"uyari","yon":yon,"sure":1.0,"yol":OkYolu.DUZ,"sapma":0.0,"yalanci":false,"aldatmaca":false}`
  döner, başka hiçbir şey dönmez; `func bitti() -> bool` = olay verildi.
- `hayalet_gosterim.baslat("HALKA", t, arena)`: `HalkaAkis.new(Yon.SOL)` kullanır; hayalet kalkan
  `Yon.YUKARI`'ya bakar ve **otomatik dönmez** (`_kalkan_sabit`); `_katman` içindeki yeni
  `_halka` düğümü `HalkaCizim.ciz` ile hayalet halkayı çizer (baştan belirme canlandırması).
  `VURUS`'ta hayalet halka kırılır (`Ses.an_cal("ayna_kir")`). `bitti()` HALKA'da ayrıca kırılma
  bitti + `HALKA_SON_BEKLEME := 0.5` sn geçti şartını arar. `durdur()` halka durumunu sıfırlar.
  Diğer saldırılarda davranış aynen kalır.

- [x] **Adım 1: Testler** (`test_halka_akis`): `test_tek_uyari_verir` (toplam bir `uyari`, yönü SOL);
  `test_ok_anindan_once_olay_yok`; `test_olaydan_sonra_bitti`.
- [x] **Adım 2:** `--import`, KIRMIZI. **Adım 3:** uygula. **Adım 4:** `-- test_halka_akis test_hayalet_akis` → GEÇER.

### Görev 7: Oyun akışı — boş alan, tanıtım, tam kalkan öğreticisi

**Dosyalar:** `scriptler/oyun.gd`, `testler/duman_durum.gd`.

**Değişiklikler:**
- Ana oyunda akış kurulurken (`uretici.akis.ayna_bagla(cifte)` yanında):
  `uretici.akis.ogretici_bekle = func(ad): return bolum_adi == "" and (_halka_ogretici_hazir() or not Kayit.ogretici_gorulmus(ad))`.
- `func _halka_ogretici_hazir() -> bool`: `bolum_adi == "" and cifte.halka_var and not Kayit.ogretici_gorulmus("HALKA")`.
- `saldiri_basladi` (ana oyun): önce `_halka_ogretici_hazir()` ise `ogretici.basla("HALKA")`; değilse
  görülmemiş saldırıda `ogretici.basla(ad)`. Öğretici başladıysa `_tanitimi_baslat(ogretici.ad)` ve
  — öğretici saldırının kendisiyse — `hud.saldiri_adi_goster` **çağrılmaz**. HALKA öğreticisinde ad,
  `_sira_sende`'de gösterilir. Kıskaç uyarısı koşulu `uretici.akis.aktif_ad == "KISKAC"` olur
  (HALKA öğreticisi bir Kıskaç kartına denk gelirse de çalışır).
- `_tanitimi_baslat(ad)`: başlık `tr("HALKA_ADI")` ya da `tr("SALDIRI_" + ad)`, açıklama
  `tr("ACIKLAMA_" + ad)` → `hud.tanitim_goster`.
- `_process`: TANITIM → GOSTERIM geçişinde `_gosterimi_baslat(ogretici.ad)`; `hayalet.ilerle` yalnız GOSTERIM'de.
- `_gosterimi_baslat` ve `_sira_sende`'den `hud.izle_*` kalkar; `_gosterimi_temizle` `hud.tanitim_gizle()`
  çağırır; `hud.ogretici_gizle()` çağrıları silinir.

- [x] **Adım 1: Duman testleri** (`duman_durum.gd`, İzle kontrollerini kaldırıp):
  - `_ogretici_alan_bos`: görülmemiş saldırıda `ogretici.asama == TANITIM` olduğu anda
    `sahne.oklar` içinde silinmemiş ok yok.
  - `_tanitim_karti`: TANITIM'de `hud.tanitim` görünür, başlık `tr("SALDIRI_<AD>")`, açıklama
    `tr("ACIKLAMA_<AD>")`; `cifte_kalkan_ac()` TANITIM'de aynayı açmaz; 2,5 sn sonra GOSTERIM ve hayalet görünür.
  - `_halka_ogreticisi`: halkayı kazandır (`cifte.halka_var = true`, HALKA görülmemiş), sonraki kartta
    asama TANITIM ve başlık `tr("HALKA_ADI")`; tamamlanınca `Kayit.ogretici_gorulmus("HALKA")`.
  - `_halka_kirildiysa_ogretici_yok`: kazanıp kırılan halkada sonraki kart HALKA öğreticisi başlatmaz.
- [x] **Adım 2:** `duman_durum.gd` → KIRMIZI. **Adım 3:** uygula. **Adım 4:** `duman_durum.gd` →
  `DUMAN DURUM GECTI`.

### Görev 8: Son doğrulama ve belgeler
- [x] Tam koşu: `calistir.gd` → `TUMU GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`;
  `duman_oyun.gd` → `DUMAN GECTI`; `--quit` script hatası yok.
- [x] **Görsel kapı:** tanıtım kartı (yatay + dikey, Kıskaç ve Tam kalkan), hayalet halka gösterimi
  (ok halkaya çarparken), yeni halka. Ekran görüntülerini kullanıcıya göster.
- [x] `docs/PLAN.md` §26.3 ilerlemesini işaretle (`[x]`, tarih, test sayısı); §25.2'deki "İzle" ve
  "40 blokta ayna öğreticisi" anlatımına "§26 ile kalktı" notu ekle.
- [x] Tablete yükle (CLAUDE.md'deki adımlar; `adb -s 192.168.1.177:39317`, kilit ekranına dokunma),
  kullanıcıdan deneme iste. **Commit yapma.**

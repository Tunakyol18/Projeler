# Öğreticiler yenilemesi — Uygulama Planı (2026-12-11)

> **Uygulayıcı için:** Bu planı görev görev uygula (superpowers:executing-plans). Her adımın
> "Beklenen" satırını gerçek çıktıyla karşılaştır. Test önce: testi yaz → kaldığını gör → uygula →
> geçtiğini gör. Görev bitince kısa rapor yaz ve **bir sonraki göreve kendiliğinden geç** (Claude
> sonda toplu inceleyecek). Plan yanlışsa en küçük makul çözümü seç, rapora "(uygulayıcı)" diye yaz.

**Goal:** İlk oyunda Temel öğretici; tüm öğretici metinleri kısa ve resmî; öğretici kartları "Geç"
tuşuyla ilerler (süreyle kapanmaz); "Kademe Atla" butonu kalkar.

**Spec:** `docs/superpowers/specs/2026-12-11-ogreticiler-design.md` — önce baştan sona oku.
Mevcut sistem: `docs/PLAN.md` §25, §26 (hayalet gösterim, tanıtım kartı, boş alan beklemesi), §31.

**Ana dosyalar:** `scriptler/ogretici.gd`, `scriptler/oyun.gd`, `arayuz/hud.gd` (+ `sahneler/oyun.tscn`
içindeki `Hud/Tanitim`, `SiraSende` düğümleri), `scriptler/hayalet_gosterim.gd`, `scriptler/arena_cizim.gd`,
`ceviri/metinler.csv`, `testler/test_ogretici.gd`, `testler/test_ceviri.gd`, `testler/duman_durum.gd`,
`testler/duman_oyun.gd`.

## Global Constraints (AGENTS.md / CLAUDE.md)
- Sabit piksel yok: boyutlar kısa kenar (S) oranı; oranlar dosya başında `const`.
- Renkler yalnızca `Tema.renk(...)`; scriptte renk sabiti yok.
- Ekrandaki her metin `tr()`; `ceviri/metinler.csv` sütunları `keys,en,tr`; virgüllü metin çift tırnakta;
  CSV değişince `<godot> --headless --path . --import`.
- PNG yok, çizim `_draw()`. Çarpışma mesafe + yön. Adlar/yorumlar Türkçe. LF + UTF-8.
- `.tscn`'de UID ve düğüm yollarını bozma; yeni düğümleri tercihen scriptten `add_child` ile kur.
- **Commit/push yapma** (kullanıcı isteyince Claude yapar).
- Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe` (`<godot>`).
  Duman çıktısını her zaman `grep -E "^\s+-|DUMAN|SCRIPT ERROR"` ile oku ("GECTI" basıp hata içerebilir).

## Review Focus (Claude sonda bunlara bakacak)
1. Öğretici boyunca oyuncu ölemez; gerçek oklar ilerlemez (hız çarpanı 0).
2. "Geç" tuşu kalkanı çevirmez, ayna kalkanını açmaz (çift dokunuş sayılmaz).
3. Kart 3 sn sonra hâlâ ekranda (süreyle kapanmaz); "Geç" ilk 0,6 sn etkisiz.
4. `TEMEL` yalnızca bir kez; Ayarlar → Öğreticileri sıfırla onu da geri getirir; Bölümler'de hiç yok.
5. 1280×800, 800×1280, 720×1600, 540×1200'de kart + görev satırı + "Geç" ekran içinde ve çakışmasız (TR ve EN).
6. "Kademe Atla" ile ilgili hiçbir iz kalmadı (`grep -ri "kademe_atla\|KADEME_ATLA"` boş).
7. Duraklat → devam öğreticiyi aynı adımdan sürdürür.

---

### Görev 1: "Kademe Atla" butonunu kaldır

**Files:** `scriptler/oyun.gd` (satır ~20 `KADEME_ATLA_SURESI`, ~42-44 değişkenler, ~103 ve ~670 `_kademe_atla_kapat()`
çağrıları, ~125 bağlantı, ~159, ~295 `_kademe_atla_baslat()`, ~309-361 fonksiyonlar, ~553, `_process` içindeki
`if _kademe_atla_acik:` bloğu), `arayuz/hud.gd` (`kademe_atla_istendi`, `kademe_atla_butonu`, `_kademe_atla_*`,
`kademe_atla_goster/gizle`), `ceviri/metinler.csv` (`KADEME_ATLA`), `testler/duman_durum.gd`
(`_kademe_atlama_butonu_akisi` + satır ~203 çağrısı), varsa `testler/test_ceviri.gd`, `docs/PLAN.md` §31.

- [ ] Adım 1: `grep -rn "kademe_atla\|KADEME_ATLA\|KademeAtla" --include=*.gd --include=*.tscn --include=*.csv .` ile tüm kullanımları listele, hepsini sil.
- [ ] Adım 2: PLAN.md §31 "Oyun Başında Kademe Atlama Tuşu" maddesinin başına `**(Kaldırıldı, 2026-12-11)**` ekle.
- [ ] Adım 3: `<godot> --headless --path . --import` sonra `--headless --path . --quit` → **Beklenen:** SCRIPT ERROR yok.
- [ ] Adım 4: `calistir.gd -- test_ceviri test_akis` → **Beklenen:** `TUMU GECTI`. Adım 1'deki grep → **Beklenen:** boş.

---

### Görev 2: Metinleri yenile ve yeni anahtarları ekle

**Files:** `ceviri/metinler.csv`, `testler/test_ceviri.gd`.

- [ ] Adım 1 (test önce): `test_ceviri.gd`'ye test ekle: spec §4.1'deki 8 yeni anahtar TR ve EN'de boş değil;
  spec §4.2'deki 9 açıklamanın TR değeri tablodakiyle **birebir** aynı; `KADEME_ATLA` yok; her `ACIKLAMA_*` ve
  `TEMEL_*_METIN` TR metninde cümle sayısı ≤ 2 (". " ile böl) ve `→` karakteri yok.
- [ ] Adım 2: Çalıştır → **Beklenen:** yeni test KALIR.
- [ ] Adım 3: CSV'yi spec §4 tablolarına göre güncelle (virgüllü / noktalı virgüllü hücreler çift tırnakta). `--import`.
- [ ] Adım 4: `calistir.gd -- test_ceviri` → **Beklenen:** `TUMU GECTI`.

---

### Görev 3: `Ogretici`'yi adım listesine çevir (mantık, görsel yok)

**Files:** `scriptler/ogretici.gd`, `testler/test_ogretici.gd` (eski testler yeni davranışa göre yeniden yazılır).

Arayüz (spec §7):
```gdscript
enum Asama { YOK, TANITIM, DENEME, GOSTERIM, SIRA_SENDE }
const ASGARI_KART := 0.6        # Kart/deneme açıldıktan sonra "Geç"in etkin olduğu an (sn).
const DENEME_BITIS := 0.4       # Dört yön tamamlanınca bir sonraki adıma kadar (sn).
const SIRA_SENDE_SURESI := 0.9
const AZAMI_GOSTERIM := 14.0
var asama: int
var ad: String
var sayfa: int                  # TEMEL'de 1..3 (kart metni), diğerlerinde 0.
func basla(ad_: String) -> bool
func ilerle(gercek_delta: float, gosterim_bitti: bool) -> String   # biten adı ya da ""
func gec() -> bool              # adım geçtiyse true
func gec_etkin() -> bool        # TANITIM/DENEME'de süre >= ASGARI_KART; GOSTERIM'de true; diğerlerinde false
func deneme_yon(yon: int) -> void
func deneme_yapilan() -> Array  # tamamlanan Yon değerleri
func hiz_carpani() -> float     # aktifken 0
func girdi_acik() -> bool       # TANITIM, GOSTERIM: false; DENEME, SIRA_SENDE, YOK: true
func aktif() -> bool
func iptal() -> void
```

- [ ] Adım 1 (test önce): `test_ogretici.gd`'yi yaz:
  - `basla("YAGMUR")` → TANITIM, `sayfa == 0`; `ilerle(10.0, false)` sonrası **hâlâ TANITIM** (süreyle bitmez).
  - TANITIM'da 0,3 sn sonra `gec()` false ve aşama değişmez; 0,6 sn sonra `gec()` true → GOSTERIM.
  - GOSTERIM'de `gec()` → SIRA_SENDE; `ilerle(0.9, false)` → `"YAGMUR"` döner, aşama YOK.
  - GOSTERIM `gosterim_bitti = true` ile ve `AZAMI_GOSTERIM` ile SIRA_SENDE'ye geçer (eski davranış).
  - `basla("TEMEL")` sırası: TANITIM(sayfa 1) → gec → DENEME(sayfa 2) → gec → TANITIM(sayfa 3) → gec → GOSTERIM → gec → SIRA_SENDE → `"TEMEL"`.
  - DENEME'de `deneme_yon` ile 4 farklı yön → `ilerle(0.39)` hâlâ DENEME, `ilerle(0.02)` → TANITIM(sayfa 3). Aynı yön iki kez sayılmaz.
  - `girdi_acik()`: TANITIM false, DENEME true, GOSTERIM false, SIRA_SENDE true. `hiz_carpani()` aktifken her aşamada 0.
  - Aktifken ikinci `basla` false; `iptal()` her şeyi sıfırlar.
- [ ] Adım 2: `calistir.gd -- test_ogretici` → **Beklenen:** yeni testler KALIR.
- [ ] Adım 3: `ogretici.gd`'yi uygula (TANITIM_SURESI'ni sil). `oyun.gd` / `hud.gd` içindeki `Ogretici.TANITIM_SURESI` kullanımları
  derlensin diye geçici olarak kaldır (Görev 4 bağlayacak).
- [ ] Adım 4: `calistir.gd -- test_ogretici` → **Beklenen:** `TUMU GECTI`; `--quit` → SCRIPT ERROR yok.

---

### Görev 4: Kart zemini + "Geç" tuşu, saldırı öğreticilerine bağla

**Files:** `arayuz/hud.gd`, `scriptler/oyun.gd`, `testler/duman_durum.gd`.

- [ ] Adım 1 (test önce) — `duman_durum.gd`'ye ekle (TEMEL'i `kayit.ogretici_gordu("TEMEL")` ile görülmüş say):
  - `_tanitim_suresiz_ve_gec`: görülmemiş saldırıda TANITIM açılır; 3 sn (gerçek) sonra hâlâ TANITIM ve `hud.tanitim.visible`;
    `hud.gec_butonu.visible`; ilk 0,6 sn içinde `gec_butonu.pressed.emit()` aşamayı değiştirmez; sonra emit → GOSTERIM;
    gösterimde `gec_butonu.visible` ve emit → SIRA_SENDE; sonunda öğretici görülmüş.
  - `_gec_tusu_kalkani_cevirmez`: TANITIM'da kalkan yönünü kaydet, tuşun ortasına `InputEventScreenTouch` bas/bırak
    (iki kez, 0,1 sn arayla) → kalkan yönü aynı, `cifte.acik == false`.
  - `_ogretici_kart_tasmaz`: 1280×800, 800×1280, 720×1600, 540×1200 ve TR + EN'de en uzun metin (`ACIKLAMA_KISKAC`, `ACIKLAMA_MAVI_OK`)
    ile kart zemini, başlık, açıklama ve `gec_butonu` görünür ekran / güvenli alan içinde; tuş metinle çakışmaz
    (`_diger_ekranlar_tasmaz` denetiminin yöntemini örnek al).
  - Mevcut testlerden TANITIM'ın **kendiliğinden** bitmesini bekleyenleri (`while ... Asama.TANITIM` döngüleri, satır ~1453, ~1555
    vb.) "Geç"e basacak şekilde güncelle; `kayit.ogretilen.assign([])` yapan testlerde `TEMEL`'i görülmüş say.
- [ ] Adım 2: Çalıştır → **Beklenen:** yeni denetimler KALIR.
- [ ] Adım 3: `hud.gd`:
  - `signal ogretici_gec_istendi`; `gec_butonu: Button` (scriptten kur, `focus_mode = FOCUS_NONE`, `ArayuzStil.vurgulu_buton`, metin `tr("OGRETICI_GEC")`).
  - Kart zemini: `Tanitim`'in arkasına `Panel`/`PanelContainer` ya da `_draw` ile yarı saydam yuvarlak kutu (Tema `arka_plan`, alfa sabiti `KART_ZEMIN_ALFA := 0.85`).
  - `tanitim_goster(baslik, aciklama, gorev := "", ust := false)`: zamanlı kapanma tween'ini kaldır (yalnızca açılış fade'i kalsın);
    `gorev` doluysa açıklamanın altında ikinci satır; `ust` true ise kart ekranın üst kısmına (arena kalkan çeperinin üstüne) yerleşir.
  - `gec_goster(kart_altinda: bool)`, `gec_gizle()`, `gec_etkin(etkin: bool)` (etkin değilken soluk ve `disabled`).
    Kart altında: kartın hemen altında ortada. Gösterimde: ekran altında ortada, güvenli alan içinde.
  - Yön değişince/yeniden boyutta kart ve tuş yeniden yerleşir (`_tanitimi_yerlestir` genişletilir).
  - Dil değişince tuş metni yenilenir (diğer etiketler nasıl yapıyorsa).
- [ ] Adım 4: `oyun.gd`:
  - `hud.ogretici_gec_istendi.connect(_ogretici_gec)`; `_ogretici_gec()` → `if durum == Durum.OYUN: ogretici.gec()`.
  - Masaüstü: `_unhandled_input` içinde `KEY_ENTER`/`KEY_KP_ENTER` ogretici aktifken `_ogretici_gec()`.
  - `_process`'teki aşama geçişi bloğunu genelleştir: her karede `onceki_asama/onceki_sayfa` ile yeni aşamayı karşılaştıran
    `_ogretici_adim_degisti(onceki, yeni)` fonksiyonu: TANITIM → kart + "Geç" (kart altında); GOSTERIM → kart gizle,
    `_gosterimi_baslat`, "Geç" ekran altında; SIRA_SENDE → `_sira_sende()`, "Geç" gizle. `gec()` ile olan geçişler de buradan geçer
    (yani `gec()` çağrısından sonra aynı kontrol çalışmalı — basitçe `_ogretici_gec` içinde de çağır).
  - Her karede `hud.gec_etkin(ogretici.gec_etkin())`.
  - `_gosterimi_temizle()` "Geç"i de gizler. Duraklatmada kart/tuş durur (mevcut `tanitim_duraklat`).
- [ ] Adım 5: `duman_durum.gd` → **Beklenen:** `DUMAN DURUM GECTI`, SCRIPT ERROR yok. `calistir.gd -- test_ogretici test_ceviri` → `TUMU GECTI`.

---

### Görev 5: Temel öğretici

**Files:** `scriptler/oyun.gd`, `arayuz/hud.gd`, `scriptler/arena_cizim.gd` (ya da yeni `scriptler/deneme_isaretleri.gd`),
`scriptler/hayalet_gosterim.gd`, yeni `scriptler/temel_akis.gd`, `testler/duman_durum.gd`, `testler/duman_oyun.gd`,
yeni birim testi (`testler/test_temel_akis.gd`).

- [ ] Adım 1 (test önce):
  - `test_temel_akis.gd`: `TemelAkis` dört ok üretir, dördü farklı yön; her okun varış süresi ilk saniyenin
    `Zorluk.varis_suresi(0)`'ından uzun; oklar arası boşluk ≥ sabit; dört ok bitince akış "bitti" der
    (`HalkaAkis`/`MaviOkAkis`'in arayüzünü ve testlerini örnek al).
  - `duman_durum.gd` → `_temel_ogretici_akisi`: `kayit.ogretilen.assign([])`, `sahne.oyunu_baslat()`;
    ilk karede `ogretici.ad == "TEMEL"`, TANITIM, `sayfa == 1`, alanda 0 gerçek ok; 5 sn bekle → hâlâ 0 ok, `gecen_sure` değişmedi;
    0,6 sn sonra Geç → DENEME, `sayfa == 2`, kart üstte, görev satırı görünür;
    `sahne._yon_girdisi(Yon.YUKARI)` ve SAG, ASAGI, SOL → `kalkan.yon` her seferinde döner, `deneme_yapilan().size() == 4`,
    0,5 sn sonra TANITIM `sayfa == 3`; Geç → GOSTERIM (hayalet görünür); Geç → SIRA_SENDE → oyun sürer;
    `kayit.ogretici_gorulmus("TEMEL")`. Ardından menüye dön, yeniden başlat → `ogretici.aktif() == false`.
  - `_temel_yarida_menu`: TEMEL sayfa 1'de menüye dön → görülmemiş kalır.
  - `_temel_bolumde_yok`: ogretilen boşken bölüm başlat → TEMEL açılmaz.
  - `_temel_duraklat_devam`: DENEME'deyken `duraklat()` + `devam_et()` (geri sayım bitene kadar bekle) → hâlâ DENEME, yapılan yönler korunur.
  - `_ogretici_sifirla` testi TEMEL'in de sıfırlandığını denetlesin.
  - `duman_oyun.gd` botu: `sahne.hud.gec_butonu.visible and not disabled` iken `pressed.emit()` etsin (TEMEL ve saldırı kartları
    takılmasın). Satır ~91'deki tanıtım başlığı beklentisini TEMEL başlıklarını da kabul edecek şekilde güncelle.
- [ ] Adım 2: Çalıştır → **Beklenen:** yeni testler KALIR.
- [ ] Adım 3: `TemelAkis` (`scriptler/temel_akis.gd`, `class_name TemelAkis`, `HalkaAkis` örneği): sabitler başta
  (`OK_SAYISI := 4`, `ARALIK`, `VARIS_SURESI`). `--import`.
- [ ] Adım 4: `hayalet_gosterim.gd`: `baslat("TEMEL", ...)` → `TemelAkis`, hayalet kalkan `Demo.kalkan_yonu` ile sıradakine döner
  (mevcut genel yol), sıradaki ok kademe renginde (`_siradaki_oku_isaretle(1)`).
  Ayrıca `parmak_ipucu_baslat(yon)` / `parmak_ipucu_durdur()`: `_dokunus` düğümünde parmak ucu kalpten `yon`'a doğru
  kayar, döngüde (süre sabiti `PARMAK_KAYMA_SURESI := 1.0`). Mevcut parmak çizimini (`_dokunus_ciz`) yeniden kullan.
- [ ] Adım 5: Yön işaretleri: dört yönde, kalkan yarıçapının dışında (oran sabiti), Tema `vurgu` renginde küçük ok başı; tamamlanan
  yön Tema'daki uygun onay/sönük renge geçer ve 0,25 sn parlar. Yalnızca DENEME'de çizilir. Boyutlar S oranı.
- [ ] Adım 6: `oyun.gd`:
  - `oyunu_baslat()` sonunda (yalnızca ana oyun, `bolum_adi == ""`): `if not Kayit.ogretici_gorulmus("TEMEL"): ogretici.basla("TEMEL")`
    ve ilk adımı göster. Oyun durduğu için ilk serbest ok doğmaz (doğuyorsa `uretici`'yi hız çarpanı 0 ile ilerlettiğini doğrula).
  - Kart metni: TEMEL'de `tr("TEMEL_%d_BASLIK" % sayfa)`, `tr("TEMEL_%d_METIN" % sayfa)`; DENEME'de `gorev = tr("TEMEL_2_GOREV")`, `ust = true`.
  - DENEME'de `_yon_girdisi` → `kalkan.cevir(yon)` sonrası `ogretici.deneme_yon(yon)`; işaretleri güncelle; parmak ipucunu
    tamamlanmamış ilk yöne taşı. DENEME bitince işaretleri ve ipucunu kapat.
  - TEMEL'in GOSTERIM'i `_gosterimi_baslat("TEMEL")`; `_sira_sende` TEMEL'de saldırı adı göstermez, Kıskaç uyarısı başlatmaz.
  - `saldiri_basladi` öğretici aktifken yeni öğretici açmaz (mevcut `ogretici.basla` false döner — doğrula).
- [ ] Adım 7: `duman_durum.gd` → `DUMAN DURUM GECTI`; `duman_oyun.gd` ×3 → `DUMAN GECTI`; `calistir.gd -- test_temel_akis test_ogretici` → `TUMU GECTI`.

---

### Görev 6: Tam koşu, ekran görüntüleri, belge

- [ ] Adım 1: `calistir.gd` (tam) → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`; hepsinde SCRIPT ERROR yok.
- [ ] Adım 2: Geçici bir `SceneTree` betiğiyle (proje dışında, `araclar/telefon_goruntu.gd` örneği) `--resolution 1280x800` ve
  `540x1200`'de şu anların PNG'sini al: TEMEL sayfa 1, sayfa 2 (deneme, 2 yön tamam), sayfa 3, TEMEL gösterim ("Geç" altta),
  Kıskaç kartı (TR ve EN). Dosyaları `build/ogretici_goruntuler/` altına koy (git'e eklenmez).
- [ ] Adım 3: `docs/PLAN.md` sonuna **§36 Öğreticiler yenilemesi (2026-12-11)** ekle: spec/plan bağlantısı, yapılanlar, "(uygulayıcı)"
  kararları, test sonuçları ve aşağıdaki "Tablette nasıl denenir" listesi. §26.2'deki eski açıklama tablosunun başına
  "(§36 ile yenilendi)" notu düş.
- [ ] Adım 4: APK: `<godot> --headless --path . --export-debug Android build/theshield-debug.apk`, `adb install -r ...`,
  `adb shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1` (adb yolu CLAUDE.md'de). Cihaz yoksa atla, rapora yaz.

**Tablette nasıl denenir (PLAN.md §36'ya da yaz):**
1. Ayarlar → Öğreticileri sıfırla → Oyna. Oklar gelmeden "Kalbi Koru" kartı çıkar; "Geç" yarım saniye soluk, sonra basılır.
2. "Kalkanı Çevir": kart üstte, dört yönde işaret, hayalet parmak ipucu. Dört yöne kaydır → her işaret onaylanır, sonra kendiliğinden ilerler.
3. "Önce Parlayanı Karşıla" → Geç → hayalet kalkan dört oku tutar; alttaki "Geç" ile atlanabilir → "Sıra sende!" → oyun başlar.
4. İlk saldırı kartı yazı okunana kadar bekler; "Geç" → gösterim → "Sıra sende!".
5. "Geç"e iki kez hızlı dokun: ayna kalkanı açılmamalı, kalkan dönmemeli.
6. Oyunu bitir, tekrar Oyna: Temel öğretici bir daha çıkmaz. Oyun başında "Kademe Atla" butonu yok.
7. Telefonda dikey: kart, görev satırı ve "Geç" ekrana sığar; İngilizce'de de.

**Rapor (iş bitince kullanıcıya ve Claude'a):** her görev için ne yapıldı, test çıktılarının son satırları, "(uygulayıcı)"
kararları, atlanan adımlar ve nedeni. Commit yapma.

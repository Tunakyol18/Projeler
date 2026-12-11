# Proje 2 — Arayüz yenilemesi ve ücretsiz temalar — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Neon kapsül tuşlar, yeni ana menü düzeni, Mağaza'da 4 ücretsiz tema; Test 130 sn kısayolu kalkar.

**Architecture:** `Tema` autoload'u tek `RENKLER` yerine `TEMALAR` sözlüğü tutar; seçili tema
`Kayit.tema`'da. Tüm kod zaten `Tema.renk()` ve `Tema.degisti` kullandığı için tema değişimi
mevcut yeniden çizim yolundan akar. Tuş görünümü `ArayuzStil`'de merkezileşir; ikonlar yeni
`arayuz/ikon_cizim.gd`'de `_draw` ile çizilir.

**Tech Stack:** Godot 4.7.2, GDScript, kendi test çalıştırıcısı (`testler/calistir.gd`), duman testleri.

**Spec:** `docs/superpowers/specs/2026-12-11-proje2-arayuz-design.md`
(görsel referans: `.superpowers/brainstorm/1046-1796937801/content/renkler.html`)

## Global Constraints
- Sabit piksel yok: boyutlar kısa kenar oranı; oranlar dosya başında `const`.
- Renkler yalnızca `Tema.renk(anahtar)`; skin çizimleri (cekirdek_cizim, kalkan_cizim, ok_cizim) kendi renklerini korur.
- Ekrandaki her metin `tr()`; yeni anahtar `ceviri/metinler.csv`'ye TR + EN.
- PNG yok; ikonlar `_draw`.
- Adlar ve yorumlar Türkçe.
- Testler: `"<godot_console>" --headless --path . --script res://testler/calistir.gd -- <dosyalar>`; yeni `class_name` sonrası önce `--import`.
- Commit yalnızca kullanıcı isteyince — görev sonundaki "Commit" adımları kullanıcı onayıyla yapılır.

## Review Focus
1. Eski kayıtta `ayarlar/tema = "siyah_beyaz"` ya da bozuk değer → oyun Neon ile açılmalı (Görev 2 testi).
2. Tema oyun ortasında değil, menüde/Mağaza'da değişir; açık Mağaza ekranı ve arkadaki menü anında yeni renge geçmeli (Görev 5 duman testi).
3. Tema kartına dokunmak hiçbir koşulda mavi ok harcamamalı (Görev 5 testi).
4. Yatay tablet (1280×800) ve dar telefon (720×1600) menüde hiçbir tuş ekran/güvenli alan dışına taşmamalı (Görev 4 testi).
5. Her temada `yazi` ile `arka_plan`, `oyna_yazi` ile `oyna` arasında yeterli parlaklık farkı olmalı (Görev 2 testi).

---

### Görev 1: Test 130 sn kısayolunu kaldır

**Files:**
- Modify: `arayuz/ana_menu.gd` (signal `kisayol_istendi`, `kisayol_butonu` tüm kullanımları), `arayuz/ana_menu.tscn` (`KisayolButonu` düğümü)
- Modify: `scriptler/oyun.gd:18,130` (`KISAYOL_SANIYESI`, bağlantı)
- Modify: `ceviri/metinler.csv:11` (`KISAYOL` satırı), `testler/test_ceviri.gd:7`
- Modify: `testler/duman_durum.gd` (`_kisayol_130_saniyeden_baslatir` ve çağrısı satır 36; satır 1988-1991 `kisayol_butonu` denetimleri), `testler/test_mavi_ok.gd:337`
- Modify: `docs/PLAN.md` §5.6 ve §8 "Unutma" notu (kısayol kaldırıldı; Bölümler "Test: tümü açık" düğmesi **kalır**)

`sahne.oyunu_baslat(130.0)` kullanan diğer duman testleri (474, 1204, 1603, 1662, 1695) kalır — onlar kısayol değil, oyunu doğrudan 130. sn'den başlatıyor.

- [ ] **Adım 1:** Yukarıdaki kullanımları sil.
- [ ] **Adım 2:** `--headless --path . --quit` → script hatası yok.
- [ ] **Adım 3:** `calistir.gd -- test_ceviri test_mavi_ok` → TUMU GECTI; `duman_durum.gd` → DUMAN DURUM GECTI.
- [ ] **Adım 4:** Commit: `Test 130 sn kisayolunu kaldir`.

---

### Görev 2: Çoklu tema altyapısı

**Files:**
- Modify: `autoload/tema.gd`, `autoload/kayit.gd`
- Test: `testler/test_tema.gd`, `testler/test_kayit.gd`
- Modify: `CLAUDE.md` (kural: "Temalar `Tema.TEMALAR`'da; yeni tema = tüm anahtarları dolduran sözlük, `test_tema` denetler"), `docs/PLAN.md` §5.7

**Interfaces (Produces):**
- `Tema.TEMALAR: Dictionary` — tema adı → renk sözlüğü. Sıra sabiti `Tema.SIRA: Array[String] = ["neon", "synthwave", "undyne", "kehribar"]`.
- `Tema.secili: String` (varsayılan `"neon"`)
- `Tema.sec(ad: String) -> void` — bilinmeyen ad yok sayılır; `Kayit.tema`'ya yazar, kaydeder, `degisti` yayar.
- `Tema.renk(anahtar: String) -> Color` — seçili temadan.
- `Tema.renk_temadan(tema: String, anahtar: String) -> Color` — Mağaza'daki tema kartı önizlemesi için.
- `Kayit.tema: String` — `ayarlar/tema`; `TEMALAR`'da olmayan değer → `"neon"`.
- Yeni renk anahtarları (her temada): `dugme` (tuş kenar/parlama), `oyna` ve `oyna_koyu` (Oyna dolgusu üst/alt), `oyna_yazi`, `izgara` (arka plan ızgarası, alfa dahil), `arka_plan_ic` (merkez ışıması).

**Renk değerleri** (mevcut Neon anahtarları aynen kalır; yeni anahtarlar eklenir). Tabloda olmayan
anahtarlar (`siradaki_ok_1..4`, `su_ok`, `mavi_ok*`, `vurgu`) tüm temalarda Neon ile aynı.

| Anahtar | neon | synthwave | undyne | kehribar |
|---|---|---|---|---|
| arka_plan | #0f1024 | #0d0618 | #03110f | #05070f |
| arka_plan_ic | #1a2160 | #2a0f44 | #08332c | #141c33 |
| kilavuz | #2a2d5a | #3a1f5c | #0f3d34 | #1f2a4a |
| izgara | #5DE0E61a | #c86bff1f | #3dffb01a | #4d8bff1a |
| kalkan / uyari / halka / dugme | #5DE0E6 | #c86bff | #3dffb0 | #4d8bff |
| kalp | #FF4D8D | #ff3d6e | #ff4f5e | #ff3d5a |
| ok / yazi | #FFFFFF | #f4e8ff | #eafff7 | #e8eeff |
| siradaki_ok | #FFD166 | #FFD166 | #FFD166 | #FFD166 |
| rekor | #4DA3FF | #ff9b3d | #e8ff5a | #ffb43d |
| oyna | #5ff6ff | #ff5fa8 | #e8ff5a | #ffb43d |
| oyna_koyu | #17bfd0 | #d6337f | #b5d12a | #e88a12 |
| oyna_yazi | #0f1024 | #FFFFFF | #03110f | #05070f |

- [ ] **Adım 1: Testleri yaz** (`test_tek_tema` silinir, yerine):
  - `test_tum_temalarda_tum_anahtarlar`: her `SIRA` teması için `TEMALAR["neon"]`'un her anahtarı var.
  - `test_sec_degisti_yayar`: `sec("undyne")` → `renk("kalkan") == Color("#3dffb0")`, `degisti` 1 kez.
  - `test_bilinmeyen_tema_yok_sayilir`: `sec("yok")` → `secili` değişmez.
  - `test_okunabilirlik`: her temada `yazi.get_luminance() - arka_plan.get_luminance() >= 0.5` ve `abs(oyna_yazi.lum - oyna.lum) >= 0.4`.
  - `test_kayit`: `ayarlar/tema = "siyah_beyaz"` yazılmış dosya → `Kayit.tema == "neon"`; `"synthwave"` → korunur ve kaydet/yükle turunda kalır.
- [ ] **Adım 2:** `calistir.gd -- test_tema test_kayit` → FAIL.
- [ ] **Adım 3:** Uygula. `Tema._ready` kayıttan `secili`'yi okur (parlama gibi). Neon'un mevcut değerleri değişmez.
- [ ] **Adım 4:** `calistir.gd -- test_tema test_kayit` → TUMU GECTI; `duman_durum.gd` (Tema.degisti testi) → GECTI.
- [ ] **Adım 5:** Commit: `Coklu tema altyapisi (4 tema, kayitta secim)`.

---

### Görev 3: Kapsül tuş stili ve ikonlar

**Files:**
- Create: `arayuz/ikon_cizim.gd` (`class_name IkonCizim`)
- Modify: `arayuz/arayuz_stil.gd`
- Test: `testler/test_arayuz_stil.gd` (yeni; `calistir.gd` dosyaları otomatik buluyorsa ekleme gerekmez, yoksa listeye ekle)

**Interfaces (Produces):**
- `IkonCizim.ciz(hedef: CanvasItem, ad: String, merkez: Vector2, boy: float, renk: Color) -> void`; `ad` ∈ `"oyna"` (sağa üçgen), `"liste"` (3 çizgi), `"elmas"` (eşkenar dörtgen), `"cark"` (8 dişli halka). Bilinmeyen ad → hiçbir şey çizmez.
- `ArayuzStil.buton(dugme, boyut)` imzası aynı; görünüm kapsül olur: köşe yarıçapı = tuş boyunun yarısı (`StyleBoxFlat.corner_radius` büyük değer, ör. 999), kenar `dugme` rengi, `shadow_color` = `dugme` α 0.6 ve `shadow_size` = boyut×`KAPSUL_PARLAMA` (parlama kapalıysa 0), dolgu `dugme` α 0.08. Sabit `content_margin`/`corner` pikselleri kısa kenara bağlı oranlara dönüşür (`boyut` font boyundan türetilir).
- `ArayuzStil.vurgulu_buton(dugme, boyut)` → dolgu `oyna`, kenar `oyna`, yazı `oyna_yazi`, parlama `oyna` rengi.
- `ArayuzStil.ikon_ekle(dugme: Button, ikon: String) -> void` — tuşa bir kez `draw` bağlar, yazının soluna `IkonCizim.ciz` ile ikon çizer (boy = font boyu × 0.9); metin hizası ikon payı kadar kaydırılır.
- `ArayuzStil.ikon_tusu(dugme: Button, ikon: String, kenar: float) -> void` — yazısız kare tuş, köşe yarıçapı kenar×0.28, ortada ikon (Ayarlar için).
- `secenek()` aynı imza; seçili hali `dugme` dolgulu kapsül.

- [ ] **Adım 1: Test yaz:** `test_buton_kapsul`: `buton()` sonrası `normal` stilinin `corner_radius_top_left >= dugme.size.y/2` (size ayarlanmış tuşta), `border_color == Tema.renk("dugme")`; `Tema.parlama_ayarla(false)` sonrası `shadow_size == 0`. `test_vurgulu_renkler`: font rengi `oyna_yazi`. `test_ikon_bilinmeyen`: `IkonCizim.ciz(..., "yok", ...)` hata vermez.
- [ ] **Adım 2:** `--import`, sonra `calistir.gd -- test_arayuz_stil` → FAIL.
- [ ] **Adım 3:** Uygula.
- [ ] **Adım 4:** `calistir.gd -- test_arayuz_stil test_tema` → GECTI; `duman_durum.gd` → GECTI (tüm ekranlar aynı stili kullanır, çökme yok).
- [ ] **Adım 5:** Commit: `Neon kapsul tuslar ve kodla cizilen ikonlar`.

---

### Görev 4: Ana menü yeni düzeni

**Files:**
- Modify: `arayuz/ana_menu.gd`, `arayuz/ana_menu.tscn`, `scriptler/yerlesim.gd`
- Create: `scriptler/izgara_arka_plan.gd` (`class_name IzgaraArkaPlan extends Control`, tam ekran, `mouse_filter = IGNORE`) — ya da mevcut arka plan çizen düğüme ekle; uygulayıcı `oyun.gd`'de arka planın nerede çizildiğine bakıp oraya bağlar.
- Test: `testler/test_yerlesim.gd` (varsa; yoksa oluştur), `testler/duman_durum.gd`

**Düzen (dikey):** sağ üstte Ayarlar ikon tuşu (kenar = kısa kenar × `AYAR_TUS = 0.11`, güvenli alan + pay içinde); üstte REKOR başlığı + sayı + mavi rozet (mevcut); arena merkezi menüde `MENU_YUKARI = 0.08` × kısa kenar yukarıda; altta OYNA (en = kısa × 0.64, boy = kısa × 0.14, `oyna` ikonu), altında yan yana BÖLÜMLER (`liste`) ve MAĞAZA (`elmas`), her biri yarı en. Ayarlar artık alt satırda değil.
**Düzen (yatay):** sağ sütun kalır; sütun içinde sıra Rekor başlığı, Rekor, rozet, boşluk, OYNA, BÖLÜMLER, MAĞAZA; Ayarlar ikon tuşu ekranın sağ üst köşesinde (sütunun içinde, sağ üst). Sütun içeriği sütun yüksekliğini aşarsa yazı/tuş ölçüsü orantılı küçülür (taşma düzeltmesi).
**Iniş:** `Yerlesim.menu()` dikeyde `arena_merkez = ekran/2 - (0, MENU_YUKARI*kisa)` döndürür; `Yerlesim.gecis()` zaten merkezi `ekran/2`'ye kübik yavaşlayarak taşır — ek animasyon gerekmez.
**Izgara:** aralık = kısa × `IZGARA_ARALIK = 0.03`, çizgi rengi `Tema.renk("izgara")`, merkezden `arka_plan_ic` → kenarda `arka_plan` radyal ışıma (parlama kapalıysa düz `arka_plan`). Menüde ve oyunda görünür.

**Interfaces:**
- Consumes: `ArayuzStil.ikon_ekle/ikon_tusu/vurgulu_buton` (Görev 3), `Tema.renk("izgara"|"arka_plan_ic")` (Görev 2).
- Produces: `AnaMenu.magaza_istendi` sinyali (`skinler_istendi`'nin yeni adı; `oyun.gd` bağlantısı güncellenir); `AnaMenu.magaza_butonu`; `Yerlesim.MENU_YUKARI`.

- [ ] **Adım 1: Testleri yaz:**
  - `test_menu_dikey_arena_yukarida`: `Yerlesim.menu(Vector2(720,1600))["arena_merkez"].y < 800`.
  - `test_gecis_sonunda_merkez`: `Yerlesim.gecis(1.0, Vector2(720,1600))["merkez"] == Vector2(360,800)`.
  - Duman `_menu_tuslari_ekranda`: 1280×800, 800×1280 ve 720×1600'de menü gösterilince `oyna_butonu`, `bolumler_butonu`, `magaza_butonu`, `ayarlar_butonu` `get_global_rect()` ekran içinde ve birbiriyle çakışmıyor; `ayarlar_butonu` sağ üst çeyrekte.
- [ ] **Adım 2:** İlgili testler → FAIL.
- [ ] **Adım 3:** Uygula. `SKINLER` çeviri anahtarı yerine `MAGAZA` (TR "MAĞAZA", EN "SHOP"); `test_ceviri` listesi güncellenir.
- [ ] **Adım 4:** `calistir.gd -- test_yerlesim test_ceviri` ve `duman_durum.gd`, `duman_oyun.gd` → GECTI.
- [ ] **Adım 5:** Tablette (yatay ve dikey) ekran görüntüsü al: `adb exec-out screencap -p`; tuşlar alta taşmıyor.
- [ ] **Adım 6:** Commit: `Ana menu yeni duzen: kapsul tuslar, kose Ayarlar, izgara, inen arena`.

---

### Görev 5: Mağaza ve Temalar sekmesi

**Files:**
- Modify: `arayuz/skinler_ekrani.gd` (dosya/sınıf adı değişmez — gereksiz yeniden adlandırma yok; yalnızca başlık `tr("MAGAZA")`)
- Modify: `ceviri/metinler.csv` (`SEKME_TEMA`: "Temalar"/"Themes"; `TEMA_NEON` "Neon"/"Neon", `TEMA_SYNTHWAVE` "Synthwave"/"Synthwave", `TEMA_UNDYNE` "Undyne Yeşili"/"Undyne Green", `TEMA_KEHRIBAR` "Kehribar Gece"/"Amber Night")
- Test: `testler/test_cekirdek.gd` (Mağaza testleri burada), `testler/duman_durum.gd`

**Davranış:**
- `SEKMELER` → `["cekirdek", "kalkan", "ok", "tema"]`.
- Tema sekmesinde her `Tema.SIRA` için bir kart; kart `_draw` ile o temanın küçük önizlemesi: `arka_plan` zemin, `izgara` çizgileri, ortada `kalp` elması, altta `oyna` dolgulu küçük kapsül; altında `tr("TEMA_<AD>")`. Seçili kart `dugme` kenarlı ve parlak. Renkler `Tema.renk_temadan(ad, anahtar)` ile.
- Kısa dokunuş → `Tema.sec(ad)`. Basılı tutma kaplaması, fiyat, bakiye uyarısı, ok sesi önizlemesi tema sekmesinde **çalışmaz** (`_sekme == "tema"` dalı bunları atlar).
- `Tema.degisti` → Mağaza `_stil_uygula()` + `_kartlari_yenile()`; arkadaki menü `oyun._tema_degisti` üzerinden zaten yenilenir (gerekirse `ana_menu._stil_uygula()` çağrısı eklenir).
- Sekme satırı 4 sekmeye sığmalı: sekme yazı boyu gerekirse küçülür (`SEKME_YAZI_ORANI`), dikeyde Geri tuşu taşmaz.

**Interfaces:** Consumes `Tema.SIRA`, `Tema.sec`, `Tema.secili`, `Tema.renk_temadan` (Görev 2).

- [ ] **Adım 1: Testleri yaz:**
  - `test_tema_sekmesi_tek_dokunus`: Mağaza'yı aç, `sekme_sec("tema")`, `undyne` kartına kısa dokunuş simülasyonu → `Tema.secili == "undyne"`, `Kayit.mavi_ok` değişmedi.
  - `test_tema_basili_tutma_satin_almaz`: tema kartında `SATIN_ALMA_TUTMA + 0.2` sn basılı tut → `Kayit.mavi_ok` değişmedi, hata yok.
  - Duman `_tema_degisince_menu_yenilenir`: menüde Mağaza açık, `Tema.sec("synthwave")` → `ana_menu.oyna_butonu` `normal` stil `bg_color` ≈ `Color("#ff5fa8")`.
  - Duman: 720×1600'de 4 sekme ve Geri tuşu ekran içinde.
- [ ] **Adım 2:** → FAIL.
- [ ] **Adım 3:** Uygula.
- [ ] **Adım 4:** `calistir.gd -- test_cekirdek test_ceviri test_tema` ve `duman_durum.gd` → GECTI.
- [ ] **Adım 5:** Commit: `Magaza: Temalar sekmesi, ucretsiz tek dokunusla tema secimi`.

---

### Görev 6: Diğer ekranlar uyumu, tam doğrulama, belge

**Files:**
- Modify (gerekirse): `arayuz/ayarlar_ekrani.gd`, `arayuz/bolumler_ekrani.gd`, bitiş ve duraklatma ekranları — yalnızca yeni stilde taşan/bozulan ölçüler düzeltilir; Ayarlar penceresinde Geri/Kapat tuşu `ikon_tusu` olmaz, kapsül kalır.
- Modify: `docs/PLAN.md` — yeni bölüm "§35 Proje 2: Arayüz ve temalar (2026-12-11)" + İlerleme; `docs/superpowers/2026-12-10-proje2-arayuz-devir.md` → tamamlandı notu.

- [ ] **Adım 1:** Tam koşu: `calistir.gd` → TUMU GECTI; `duman_oyun.gd` → DUMAN GECTI; `duman_durum.gd` → DUMAN DURUM GECTI.
- [ ] **Adım 2:** APK dışa aktar ve tablete yükle (CLAUDE.md → Araçlar); 4 temada menü, Mağaza, Ayarlar, oyun, bitiş ekran görüntüleri al ve kullanıcıya göster.
- [ ] **Adım 3:** Kullanıcı testi: kullanıcıya nasıl test edeceğini yaz (menü yatay/dikey, Oyna iniş animasyonu, Mağaza → Temalar, uygulamayı kapatıp açınca tema korunuyor mu).
- [ ] **Adım 4:** Commit (kullanıcı isterse): `Proje 2 arayuz yenilemesi: belge ve son duzeltmeler`.

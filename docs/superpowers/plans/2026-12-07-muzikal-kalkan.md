# Müzikal Kalkan Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deneme sayfasında onaylanan müzikal kalkan sesini (sıralı melodi + pad + dört an, Fiziksel/Neon tını) oyuna birebir taşımak.

**Architecture:** `muzikal.html`'deki WebAudio ses grafiği Python'a (numpy) taşınır ve her ses bir kez `.ogg` olarak üretilir; oyun yalnızca çalar. Melodi/akor sırası düğümsüz `Muzik` sınıfında, çalma `Ses` autoload'unda (nota havuzu + iki oynatıcılı pad çapraz geçişi), bağlantılar `oyun.gd`'de.

**Tech Stack:** Godot 4.7 (GDScript), Python 3.12 + numpy + scipy + soundfile (yalnızca üretici).

**Spec:** `docs/PLAN.md` §18 (tasarım) ve onaylanan ses: `build/ses_deneme/muzikal.html`.

## Global Constraints

- Ses = deneme sayfasının sesi: aynı kısmi tonlar, zarflar, filtre, yankı (2,6 sn, pay 0,32), düzeyler; kullanıcı kulakla "aynı" demeden oyuna geçilmez.
- Değişken/fonksiyon adları ve yorumlar Türkçe; ekrandaki her metin `tr()` ile (TR + EN, `ceviri/metinler.csv`).
- Ayar sayıları tek yerde (sabitler); renk sabiti yok; yeni PNG yok.
- Testler: `calistir.gd` → `TUMU GECTI`; duman: `DUMAN GECTI`, `DUMAN DURUM GECTI`. Çalışırken yalnızca ilgili test dosyaları, adım sonunda tam koşu.
- Yeni `class_name` eklenince önce `--headless --path . --import`.
- Commit yalnızca kullanıcı isteyince (her görevin sonunda kullanıcıya sorulur).
- Kaynak/deneme dosyaları `build/` altında kalır (`build/.gdignore` var; APK'ya girmez).

## Review Focus

1. **Fırtına'nın 0,11 sn arayla gelen serileri:** yankı kuyrukları ~4 sn; havuz (16) dolunca en eski nota kesilir, pad asla kesilmez, ses patlamaz. → Task 3 `test_havuz_dolunca_pad_kesilmez`.
2. **Ses kapalı / düzey 0:** pad dahil hiçbir şey duyulmaz; oyun ortasında Açık yapılınca pad o anki akorla geri gelir. → Task 3 `test_kapaliyken_pad_sessiz_acilinca_doner`.
3. **Duraklatmada Ayarlar'dan stil değişince:** pad hemen yeni tınıya geçer, melodi sırası bozulmaz. → Task 4 duman `_stil_degisince_pad_yeni_tiniya_gecer`.
4. **Tekrar / yeni bölüm:** melodi ve akor başa döner, ölümde sönen pad yeniden başlar. → Task 4 duman `_tekrarda_melodi_ve_pad_bastan`.
5. **Menüdeki demo blokları:** nota çalmaz (melodi sırası oyuna başlamadan ilerlemez). → Task 4 duman `_menude_demo_sessiz`.

---

### Task 1: Ses üretici ve doğrulama sayfası

**Files:**
- Create: `araclar/ses_uret.py`
- Create: `sesler/fiziksel/*.ogg`, `sesler/neon/*.ogg` (üretilir)
- Modify: `build/ses_deneme/muzikal.html` (karşılaştırma düğmeleri; git dışı)
- Delete: `araclar/ses_hazirla.py`, `araclar/dinle_sablon.html` (reddedilen Kenney denemesi)

**Interfaces:**
- Produces: `res://sesler/<stil>/nota_<midi>.ogg` (midi ∈ 57, 59, 60, 62, 64, 67, 69), `pad_<akor>.ogg`, `<an>_<akor>.ogg` (an ∈ `ayna_ac`, `ayna_kir`, `hak`, `olum`; akor ∈ `am`, `f`, `c`, `g`); stil ∈ `fiziksel`, `neon`. 44,1 kHz mono Vorbis. Toplam 2 × (7 + 4 + 16) = 54 dosya.
- Produces: `build/ses_deneme/kosu_<stil>.wav` — sayfanın "Bir koşu" dizisinin (eşleme 1, pad açık) dosyalardan birleştirilmiş hali.

- [ ] **Step 1: Üreticiyi yaz.** Sayfadaki fonksiyonların birebir karşılıkları: `can(midi, guc)` (kısmi tonlar `[1,1,1.6] [2.0,0.45,0.9] [2.76,0.3,0.6] [5.4,0.16,0.3] [8.93,0.08,0.15]`, 3 ms doğrusal yükseliş + üstel sönüm 0,0001'e, metal tıkı: 3,2 kHz Q 2 bant geçiren gürültü 0,5 → 0,001 / 30 ms; düzey 0,22·guc, `midi + 12`), `synth(midi, guc)` (±7 cent testere + kare, alçak geçiren Q 6, kesim 7000 → 700 Hz üstel / 0,28 sn — zamanla değişen biquad örnek örnek; 4 ms yükseliş, 0,55 sn sönüm; düzey 0,13·guc, yankı payı 1,3), `pad(akor, stil)` (notalar `asagi-12, sol, sag`, ±9 cent, Fiziksel üçgen / 750 Hz, Neon testere / 1100 Hz, düzey 0,05, yankı payı 1,5; yükseliş YOK — oyunda ses düzeyiyle açılır; 8 sn, son 1 sn başa çapraz geçişli kesintisiz döngü), anlar sayfadaki `olayCal` ile aynı katmanlar (ölümde pad sönmesi dosyada yok; oyunda yapılır). Yankı: sabit tohumlu (`np.random.default_rng(7)`) 2,6 sn `(1 - i/n)^3.2` gürültü tepkisi, `kuru + 0,32 · pay · (sinyal ⊛ tepki)`. Sıkıştırıcı dosyaya uygulanmaz (Task 3'te ana kanalda). Her dosyanın sonundaki sessizlik −60 dB'de kırpılır.
- [ ] **Step 2: Kendi kendini denetleme.** `python araclar/ses_uret.py --denetle`: 54 dosyanın varlığını, her dosyada tepe ≤ 0,99 (patlama yok), nota dosyalarında süre 1,5–5 sn, pad dosyalarında süre 8 sn ± 1 örnek ve döngü dikişinde (son örnek → ilk örnek) sıçrama < 0,02 olduğunu yazdırır.
  Run: `python araclar/ses_uret.py && python araclar/ses_uret.py --denetle`
  Expected: `54 dosya`, `DENETIM GECTI`
- [ ] **Step 3: Karşılaştırma sayfası.** `muzikal.html`'e "Bir koşu — dosyadan (Fiziksel / Neon)" düğmeleri: `kosu_<stil>.wav`'ı çalar. Üretici bu dosyaları da yazar (dizi sayfadaki `DESENLER` + akor ilerlemesiyle aynı zamanlama).
  Run: tarayıcıda `http://localhost:8765/muzikal.html` (sunucu: `.claude/launch.json` → `ses-dinle`), konsolda hata yok.
- [ ] **Step 4: Kullanıcı kulak onayı.** Kullanıcı canlı ve dosyadan sürümleri dinler. Fark duyarsa farkı sor, üreticiyi düzelt, Step 2'den tekrarla.
  Expected: kullanıcı "aynı" der.
- [ ] **Step 5:** `PLAN.md` §18.9'a ilerleme satırı; commit için kullanıcıya sor.

### Task 2: `Muzik` — melodi ve akor sırası

**Files:**
- Create: `scriptler/muzik.gd`
- Test: `testler/test_muzik.gd`

**Interfaces:**
- Produces: `class_name Muzik extends RefCounted`; `const MELODI: Array[int]` (16 nota: `64, 62, 60, 59, 57, 60, 64, 69, 67, 64, 60, 62, 64, 60, 59, 57`); `const AKORLAR := ["am", "f", "c", "g"]`; `var akor: int` (0 tabanlı); `func blok_notasi() -> int`; `func akor_ilerlet() -> void`; `func akor_adi() -> String`; `func sifirla() -> void`.

- [ ] **Step 1: Testleri yaz** (`test_muzik.gd`):
  - `test_melodi_sirayla_calinir`: yeni `Muzik` ile ilk üç `blok_notasi()` → `64, 62, 60`.
  - `test_melodi_sonda_basa_doner`: 16 çağrıdan sonra 17. → `64`.
  - `test_akor_sirasi_ve_donus`: başta `akor_adi() == "am"`; ilerletince `f`, `c`, `g`, sonra yine `am`.
  - `test_sifirla_ikisini_de_basa_alir`: 5 nota + 2 akor ilerlet, `sifirla()` → sıradaki nota `64`, akor `am`.
  - `test_melodi_notalari_dosyalarla_ayni`: `MELODI`'deki her farklı nota için `res://sesler/neon/nota_<m>.ogg` var.
- [ ] **Step 2:** `--import`, sonra `calistir.gd -- test_muzik` → KALDI (Script bulunamadı).
- [ ] **Step 3:** `scriptler/muzik.gd`'yi yaz.
- [ ] **Step 4:** `calistir.gd -- test_muzik` → `TUMU GECTI (5 test)`.

### Task 3: `Ses` autoload'u ve `Kayit.ses_stili`

**Files:**
- Modify: `autoload/ses.gd` (yeniden yazılır), `autoload/kayit.gd`, `default_bus_layout.tres` (yoksa oluştur; `project.godot` → `audio/buses/default_bus_layout`)
- Modify: `scriptler/ok_uretici.gd:102` (fiyuv çağrısı silinir)
- Test: `testler/test_ses.gd`, `testler/test_kayit.gd`

**Interfaces:**
- Consumes: `Muzik` (Task 2), dosya adları (Task 1).
- Produces (`Ses`): `const STILLER := ["fiziksel", "neon"]`; `var stil: String`; `var muzik: Muzik`; `signal calindi(ad: String)` (çalınan her dosyanın kısa adı, ör. `"nota_64"`, `"pad_f"`, `"olum_am"`; testler bununla dinler); `func blok() -> void` (melodi notası); `func an_cal(an: String) -> void` (o anki akorla); `func kosu_basladi() -> void` (`muzik.sifirla()` + pad `am`); `func saldiri_degisti() -> void` (akor ilerler + pad geçişi); `func pad_baslat() -> void`; `func pad_sustur(sure: float) -> void`; `func stil_sec(yeni: String) -> void` (pad yeni tınıya geçer); `func acik_ayarla(acik: bool)`, `func duzey_ayarla(duzey: float)` (pad'e de uygulanır); `static func dosya_yolu(stil: String, ad: String) -> String`; `func cal(ad)` yer tutucu olarak kalır (tik, duyuru vb. — dosyası yoksa sessiz).
- Sabitler: `NOTA_HAVUZU := 16`, `PAD_GECIS := 1.2` (sn, sayfadaki gibi), `PAD_ACILIS := 1.5`, `OLUM_SONMESI := 0.9`.
- Produces (`Kayit`): `const SES_STILLERI := ["fiziksel", "neon"]`, `const VARSAYILAN_SES_STILI := "neon"`, `var ses_stili`; `ok_sesi`, `OK_SESLERI`, `VARSAYILAN_OK_SESI` kaldırılır (dosyada eski `ok_sesi` anahtarı yok sayılır).
- Ana kanala (`Master`) `AudioEffectCompressor` (eşik −16 dB, oran 4) — sayfadaki sıkıştırıcı.

- [ ] **Step 1: Testleri yaz/güncelle.** `test_ses.gd`'de ok sesi testleri (`test_ok_sesleri_tanimli`, `test_ok_sesi_secimi`) silinir; eklenenler:
  - `test_dosya_yolu`: `dosya_yolu("neon", "nota_64") == "res://sesler/neon/nota_64.ogg"`.
  - `test_blok_melodiyi_calar`: `calindi` dinlenir; `kosu_basladi()` + iki `blok()` → `["pad_am", "nota_64", "nota_62"]` (sırayla).
  - `test_saldiri_degisince_akor_ve_pad`: `saldiri_degisti()` → `pad_f` çalındı, sonra `an_cal("hak")` → `hak_f`.
  - `test_kapaliyken_pad_sessiz_acilinca_doner` (Review Focus 2): `acik_ayarla(false)` → `blok()` `calindi` yaymaz ve pad oynatıcıları durur; `acik_ayarla(true)` → `pad_<o anki akor>` yeniden çalar.
  - `test_havuz_dolunca_pad_kesilmez` (Review Focus 1): pad çalarken 20 kez `blok()` → pad oynatıcısı hâlâ `playing`, nota havuzu 16'yı aşmaz.
  - `test_stil_secimi`: `stil_sec("fiziksel")` → sonraki `blok()` `fiziksel` klasöründen çalar; bilinmeyen stil yok sayılır.
  - `test_kayit.gd`: ok sesi satırları `ses_stili` ile değişir (varsayılan `neon`, `fiziksel` yaz/oku, bozuk değer → `neon`).
- [ ] **Step 2:** `calistir.gd -- test_ses test_kayit` → KALDI.
- [ ] **Step 3:** `ses.gd` ve `kayit.gd`'yi yaz; pad iki `AudioStreamPlayer` arasında `PAD_GECIS` sn çapraz geçiş (tween ile `volume_db`), `AudioStreamOggVorbis.loop = true` yüklemede; notalar `NOTA_HAVUZU` oynatıcılı havuzda (`oynatici_sec` aynen); veri yolu bus düzeni ve `ok_uretici.gd`'deki fiyuv çağrısının silinmesi.
- [ ] **Step 4:** `calistir.gd -- test_ses test_kayit` → `TUMU GECTI`.

### Task 4: Oyuna bağlama ve Ayarlar'da Ses stili

**Files:**
- Modify: `scriptler/oyun.gd` (blok/karşı blok, `saldiri_basladi`, ayna aç/kır, hak, ölüm, oyun/bölüm başlangıcı, menü, bitiş demosu)
- Modify: `arayuz/ayarlar_ekrani.gd` (Ok sesi satırı → Ses stili satırı)
- Modify: `ceviri/metinler.csv` (`OK_SESI*` silinir; `SES_STILI` "Sound style"/"Ses stili", `SES_STILI_FIZIKSEL` "Physical"/"Fiziksel", `SES_STILI_NEON` "Neon"/"Neon"), `testler/test_ceviri.gd`
- Test: `testler/duman_durum.gd`

**Interfaces:**
- Consumes: `Ses` API (Task 3).
- Produces: `AyarlarEkrani.ses_stili_butonu(stil: String) -> Button` (`ok_sesi_butonu` yerine).

Bağlantılar (`oyun.gd`): `_blok_say()` ve bölümdeki blok → `Ses.blok()` (eski `Ses.cal("blok")` / `"halka_kazan"` çağrılarının yerine; hak kazanınca ayrıca `Ses.an_cal("hak")`); `saldiri_basladi` → `Ses.saldiri_degisti()` (yalnızca `OYUN`'da); `cifte_kalkan_ac` → `an_cal("ayna_ac")`; halka kırılınca → `an_cal("ayna_kir")`; `oyunu_bitir` / `_bolum_bitir(false)` → `an_cal("olum")` + `pad_sustur(Ses.OLUM_SONMESI)`; `_bolum_bitir(true)` → `an_cal("hak")` (bölüm sonu sesi Task 5'e kadar); `oyunu_baslat` / `bolumu_baslat` → `Ses.kosu_basladi()`; `ana_menuye_don` ve `_bitis_demosunu_baslat` → `Ses.pad_baslat()`. Demo (`_demo_ilerle`) ses çağırmaz.

- [ ] **Step 1: Duman testlerini yaz** (`duman_durum.gd`; `Ses.calindi` dinlenir):
  - `_blokta_melodi_notasi`: oyunu başlat, bir blok üret (`_blok_say()` çağır) → `nota_64` çalındı; ikinci blok → `nota_62`.
  - `_yeni_saldirida_akor_ilerler`: `uretici.saldiri_basladi.emit("KUSATMA")` → `pad_f`.
  - `_olumde_pad_soner`: `oyunu_bitir()` → `olum_<akor>` çalındı ve 1 sn sonra pad oynatıcıları durmuş.
  - `_tekrarda_melodi_ve_pad_bastan` (Review Focus 4): birkaç blok + ölüm, `bitis_ekrani.tekrar_istendi` → `pad_am`, sonraki blok `nota_64`.
  - `_menude_demo_sessiz` (Review Focus 5): menüde 3 sn demo → hiç `nota_` çalınmaz.
  - `_stil_degisince_pad_yeni_tiniya_gecer` (Review Focus 3): duraklat, Ayarlar'da `ses_stili_butonu("fiziksel")` → `Ses.stil == "fiziksel"`, `Kayit.ses_stili == "fiziksel"`, pad yeni stilden çalıyor; geri alınır.
  - Mevcut ok sesi adımları (`duman_durum.gd:330-339`) ses stiline çevrilir.
- [ ] **Step 2:** `duman_durum.gd` → KALDI.
- [ ] **Step 3:** Bağlantıları, Ayarlar satırını ve çevirileri yaz.
- [ ] **Step 4:** `duman_durum.gd` → `DUMAN DURUM GECTI`; tam koşu: `calistir.gd` → `TUMU GECTI`, `duman_oyun.gd` → `DUMAN GECTI`.
- [ ] **Step 5: Tablet.** Dışa aktar, `adb install -r`, aç. Kullanıcıya test listesi: menüde pad duyuluyor; bloklar melodi çalıyor; Kuşatma'dan Ping-Pong'a geçişte akor değişiyor; ayna aç/kır, hak, ölüm sesleri; Ayarlar'da Fiziksel/Neon; ses kapalı/düzey; Fırtına'da patlama/takılma yok; gecikme hissi yok (varsa `audio/driver/output_latency` değerine bakılır).
- [ ] **Step 6:** `PLAN.md` §18.9 güncelle; commit için kullanıcıya sor.

### Task 5 (ayrı plan): Kalan anlar

§18.7 adım 3 — kademe geçişi, yeni rekor, bölüm tamamlandı, saldırı adı, 3-2-1, buton tıklaması, Ping-Pong duyurusu, Girdap, menüden oyuna geçiş. Önce `muzikal.html`'de aynı paletten adaylar dinletilir; seçilenler için bu planın 1. ve 3. görevlerinin kalıbıyla ayrı bir plan yazılır.

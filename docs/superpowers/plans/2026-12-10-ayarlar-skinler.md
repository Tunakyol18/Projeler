# Tema sadeleştirme, Ayarlar düzeni, Skinler düzeltmeleri, Menü demosu — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Siyah-Beyaz temayı kaldırmak, Ayarlar'ı başlıklı tek listeye çevirmek, Skinler'de yanlışlıkla satın almayı imkânsız kılıp (basılı tutarak satın alma) kaydırmayı düzeltmek, menü demosunu oyun boyutuna getirmek ve Gemini döneminden kalan kırık test/belgeleri onarmak.

**Architecture:** Godot 4.7 GDScript. `Tema` autoload tek renk tablosuna iner (API aynı kalır). Dikey sürükleme mantığı saf bir `RefCounted` sınıfa (`DikeyKaydirma`) çıkarılır; Skinler ekranı ham dokunuşları kendisi işler, kartlar `Button.pressed` kullanmaz. Ayarlar Godot'nun kaydırmasıyla kalır (yalnızca `scroll_deadzone` ayarı). Dil listesi `TranslationServer`'dan gelir.

**Tech Stack:** Godot 4.7.2 (GL Compatibility), GDScript, başsız test çalıştırıcı `testler/calistir.gd`.

**Spec:** `docs/superpowers/specs/2026-12-10-ayarlar-skinler-design.md` — her görevde bununla birlikte oku.

## Global Constraints

- Godot: `G="C:/Users/tunak/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"`, çalışma dizini `C:/Users/tunak/Projeler`.
- Hızlı test: `"$G" --headless --path . --script res://testler/calistir.gd -- <dosya_adları>`; tam koşu yalnızca Task 10'da. Yeni `class_name` veya `.csv` değişikliğinden sonra önce `"$G" --headless --path . --import`.
- Duman çıktısını her zaman `grep -E "^\s+-|DUMAN|SCRIPT ERROR"` ile oku ("GECTI" basıp `SCRIPT ERROR` içerebilir).
- Sabit piksel yok: boyutlar kısa kenar (S) oranıyla. Ayar sayıları dosya başında `const`.
- Arayüz renkleri yalnızca `Tema.renk(...)` / `Tema.efekt(...)`. İstisna: `scriptler/cekirdek_cizim.gd`, `kalkan_cizim.gd`, `ok_cizim.gd` içindeki skin kimlik renkleri.
- Ekranda görünen her metin `tr()` ile `ceviri/metinler.csv`'den (sütunlar `keys,en,tr`, TR + EN).
- Görseller `_draw()` ile; PNG yok. Adlar ve yorumlar Türkçe. Dosyalar UTF-8, LF.
- **Commit yok.** Kullanıcı commit'i kendisi ister; görevler commit adımı içermez.
- `Engine.time_scale`'i oyun mantığında kullanma (dumanlar kullanıyor).

## Review Focus

1. **Tutarken kaydırma:** kilitli karta basılı tutup parmağı eşikten fazla kaydırmak satın almamalı, bakiye değişmemeli, liste kaymalı.
2. **Ardışık hızlı dokunuşlar** (kullanıcının yanlış alım senaryosu): kilitli ok kartına 2–5 kez hızlı dokunmak her seferinde ses çalmalı, asla satın almamalı.
3. **Yetersiz bakiye ile tutma:** dolum başlamamalı, bakiye ve açık skin listesi değişmemeli.
4. **Eski kayıtta `ayarlar/tema = "siyah_beyaz"`:** yükleme sorunsuz, renkler neon, sonraki kayıtta `tema` anahtarı dosyada yok.
5. **Kayıtlı dil artık yüklü değil** (ör. `"de"`): çökme yok, sistem diline düşülür, Ayarlar dil tuşları kurulabilir.

Her satırın testi ilgili görevde (1–3 → Task 8, 4 → Task 3, 5 → Task 4).

---

### Task 1: Kırık testleri yeşile döndür

**Files:**
- Modify: `testler/test_muzik.gd:55-62`
- Modify: `testler/duman_oyun.gd` (yalnızca otomatik oyuncu mantığı)

**Interfaces:**
- Consumes: `Ses.ok_nota_yolu(skin_adi: String, midi: int, kademe_: int) -> String`, `Ses.nota_adi`, `Muzik.MELODI`, `OkCizim.SIRA` (static, `autoload/ses.gd`; testte `load("res://autoload/ses.gd")` ile yükle — autoload adları test betiğinde derlenmez).
- Produces: —

- [ ] **Step 1: `test_melodi_notalari_dosyalarla_ayni`'yı yeniden yaz**

```gdscript
func test_melodi_notalari_dosyalarla_ayni() -> void:
	var m = _yeni()
	if m == null:
		return
	var ses_betigi: Script = load("res://autoload/ses.gd")
	var oklar: Array = load("res://autoload/kayit.gd").OK_SKINLERI  # ok_cizim.gd Tema'ya bağlı, testte derlenmez.
	for nota in m.MELODI:
		for k in range(1, 5):
			for ok_adi in oklar:
				var yol: String = ses_betigi.ok_nota_yolu(ok_adi, nota, k)
				dogrula(ResourceLoader.exists(yol), "ok notası dosyası olmalı: " + yol)
```

- [ ] **Step 2: Çalıştır** — `... calistir.gd -- test_muzik` → `TUMU GECTI`.

- [ ] **Step 3: Duman oyununun neden öldüğünü bul**
Bilinen: 6 koşunun ~yarısında otomatik oyuncu 36–37. sn'de 42 blokla ölüyor (durum `BITTI`, aşama `blok`); §31 ile Girdap/Ping-Pong 35. sn'de giriyor. Proje dışında geçici bir kopya betikle ölüm anındaki saldırı adını ve okların yönlerini yazdır; oyunu **değiştirme**.

- [ ] **Step 4: Otomatik oyuncuyu düzelt** — `duman_oyun.gd`'deki kalkan çevirme mantığını (ör. `oran < 0.6` eşiği, en yakın oku seçme) ölen saldırıyı karşılayacak şekilde iyileştir. Testin doğrulamaları (50 blok → ayna + halka, ilk kaçış halkayı yer, ikinci kaçış biter) aynen kalır.
  **Durma koşulu:** Ölüm, tek kalkanın dönüş süresi içinde iki farklı yönden gelen oklardan (yani insanın da bloklayamayacağı bir desenden — §12/§13.8 adillik kuralları) kaynaklanıyorsa otomatik oyuncuyu bu durumu gizleyecek şekilde ayarlama; dur ve saldırı adı, oklar arası süre ve yönlerle **bildir** (bu bir oyun dengesi hatasıdır, kullanıcı karar verir).

- [ ] **Step 5: 6 kez çalıştır** — `for i in 1 2 3 4 5 6; do "$G" --headless --path . --script res://testler/duman_oyun.gd 2>&1 | grep -E "^\s+-|DUMAN|SCRIPT ERROR"; done` → 6 kez `DUMAN GECTI`, hiç `SCRIPT ERROR` yok.

---

### Task 2: Belgeleri onar

**Files:**
- Modify: `AGENTS.md` (tamamı), `CLAUDE.md` (Kurallar), `araclar/web_yayinla.ps1:2`, `docs/PLAN.md`

- [ ] **Step 1: `AGENTS.md`'yi birleştir (üzerine yazma!)** — Şu anki kısa sürüm kullanıcının kendi yazdığı 5 "Kesin Kural"ı içeriyor (Godot 4 sözdizimi, önce planla, `.tscn` UID'leri, hata kontrolü, Superpowers); bunlar **aynen kalır**. Eski bölümleri `git show 58089ae~1:AGENTS.md` çıktısından al ve ekle: "Kullanıcı ve dil", "Çalışma şekli", "Kurallar", "Araçlar", "Bilinen tuzaklar", "Tablete yükleme". Çakışan maddelerde kullanıcının kısa sürümdeki maddesi önceliklidir. Sonra:
  - "Kurallar"daki renk maddesinin altına: `- İstisna: skin çizimlerinin (cekirdek_cizim, kalkan_cizim, ok_cizim) kendi kimlik renkleri.`
  - "Kurallar"a: `- Tek tema Neon (2026-12-10); yeni tema ekleme.`
  - "Çalışma şekli"ndeki dal maddesini sil (artık `main` üzerinde çalışılıyor) ve plan yolu örneğini `docs/superpowers/plans/…` olarak bırak.
- [ ] **Step 2: `CLAUDE.md`** — "Renkler sadece tema tanımından gelir" maddesine aynı istisnayı ve "Tek tema: Neon" notunu ekle.
- [ ] **Step 3: `web_yayinla.ps1:2`** — `# Rehber: docs/iphone-rehberi.md. Calistirma:` → `# Calistirma:`.
- [ ] **Step 4: `docs/PLAN.md`**
  - §32 çekirdek maddesi: ücretsiz olan `kristal`, `kalp` 5 mavi ok (`CekirdekCizim.FIYATLAR` ile birebir).
  - §33'ün sonuna "§33b — Ses kimlikleri (2026-12-09)": her çekirdeğin kendi arka müziği (`sesler/cekirdek/<çekirdek>/arka_1..4.ogg`, çekirdeğin ses dünyası `Ses.CEKIRDEK_STILLERI`), her okun kendi blok notaları (`sesler/oklar/<ok>/nota_<midi>_<k>.ogg`, standart ok neon notaları), Ayarlar'daki ses stili seçimi kaldırıldı, varsayılan çekirdek `kristal`, Skinler'de ok sesi ve kilitli çekirdek müziği dinletme.
  - PLAN.md'deki `docs/superpowers/plans/*.md` bağlantılarından dosyası olmayanları kaldır (yalnızca bağlantıyı; çevre cümle kalsın). Kontrol: `grep -noE "docs/[A-Za-z0-9_/.-]+\.md" docs/PLAN.md` ile çıkan her yol var olmalı.
- [ ] **Step 5: Doğrula** — yukarıdaki grep kontrolü; `git diff --stat` yalnızca bu 4 dosya.

---

### Task 3: Siyah-Beyaz temayı kaldır

**Files:**
- Modify: `autoload/tema.gd`, `autoload/kayit.gd`, `arayuz/ayarlar_ekrani.gd`, `ceviri/metinler.csv`
- Test: `testler/test_tema.gd`, `testler/test_kayit.gd`, `testler/test_bitis_ekrani.gd:117-128`, `testler/test_ceviri.gd`, `testler/duman_durum.gd` (`_ayar_degisince_uygulanir_ve_kaydedilir`, parlama senaryosu ~635-650, `_tema_degisince_kutu_yeniden_cizilir`)

**Interfaces:**
- Produces: `Tema.RENKLER: Dictionary` (eski `TEMALAR["neon"]` içeriği), `Tema.EFEKTLER: Dictionary` (eski `EFEKTLER["neon"]`: `isima 1.0, iz 0.11, kivilcim 10`), `Tema.renk(anahtar) -> Color`, `Tema.efekt(anahtar) -> float`, `Tema.parlama`, `Tema.parlama_ayarla(acik)`, `signal degisti` — **değişmez**. Kalkanlar: `SIRA`, `TEMALAR`, `aktif`, `sec()`, `sonraki()`, `Kayit.tema`, `Kayit.VARSAYILAN_TEMA`, Ayarlar `tema_butonu()`.

- [ ] **Step 1: Testleri güncelle (önce kalsın)**
  - `test_tema.gd`: `test_sonraki_tema_doner` ve siyah-beyaza özgü testleri sil; `test_her_temada_tum_anahtarlar` → `for anahtar in ANAHTARLAR: dogrula(tema.RENKLER.has(anahtar), ...)`; yeni test:
    ```gdscript
    func test_tek_tema() -> void:
    	var tema = ornek_olustur("res://autoload/tema.gd")
    	if tema == null:
    		return
    	dogrula(not "TEMALAR" in tema and not "SIRA" in tema and not tema.has_method("sonraki"), "tema seçimi kalkmış olmalı")
    	dogrula(tema.renk("arka_plan") == Color("#0f1024"), "arka plan neon #0f1024 olmalı")
    	tema.free()
    ```
  - `test_bitis_ekrani.gd:117-128`: döngüyü `tema.RENKLER.has(anahtar)` kontrolüne indir.
  - `test_kayit.gd`: `tema` satırlarını sil; Review Focus 4 için:
    ```gdscript
    func test_eski_tema_anahtari_yok_sayilir() -> void:
    	_dosyayi_sil()
    	var d := ConfigFile.new()
    	d.set_value("oyun", "rekor", 7)
    	d.set_value("ayarlar", "tema", "siyah_beyaz")
    	d.save(TEST_YOLU)
    	var k = _yeni_kayit()
    	k.yukle()
    	dogrula(k.rekor == 7 and not "tema" in k, "eski tema yok sayılmalı, rekor korunmalı")
    	k.kaydet()
    	var d2 := ConfigFile.new()
    	d2.load(TEST_YOLU)
    	dogrula(not d2.has_section_key("ayarlar", "tema"), "kayıtta tema anahtarı olmamalı")
    	k.free()
    	_dosyayi_sil()
    ```
  - `test_ceviri.gd`: `GEREKLI`'den `"TEMA"` çıkar; `TEMA`, `TEMA_NEON`, `TEMA_SIYAH_BEYAZ` anahtarlarının CSV'de **olmadığını** doğrula.
  - `duman_durum.gd`: tema butonu adımlarını sil; parlama senaryosunu yalnızca neon ile bırak; `_tema_degisince_kutu_yeniden_cizilir`'i `Tema.parlama_ayarla(false/true)` ile `degisti` sinyali üzerinden yeniden çizimi doğrulayacak şekilde değiştir (parlama da `degisti` yayar).
- [ ] **Step 2: Çalıştır** — `... -- test_tema test_kayit test_bitis_ekrani test_ceviri` → KALDI.
- [ ] **Step 3: Uygula** — `tema.gd` sadeleşir (`_ready` yalnızca `parlama`'yı Kayit'tan okur); `kayit.gd`'den `tema` okuma/yazma/alan; Ayarlar'dan tema satırı, `_tema_butonlari`, `_tema_sec`, `tema_butonu`; CSV'den `TEMA*` satırları. `grep -rn "Tema.aktif\|Tema.sec\|Tema.sonraki\|Tema.SIRA\|TEMALAR\|\.tema\b" --include=*.gd .` boş dönmeli (testler dahil).
- [ ] **Step 4: Çalıştır** — `--import`, sonra aynı dosyalar → `TUMU GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`, `SCRIPT ERROR` yok.

---

### Task 4: Dil altyapısı

**Files:**
- Modify: `autoload/kayit.gd`, `ceviri/metinler.csv`, `arayuz/ayarlar_ekrani.gd`
- Test: `testler/test_kayit.gd`, `testler/test_ceviri.gd`, `testler/duman_durum.gd:~1726`

**Interfaces:**
- Produces:
  - `Kayit.diller() -> Array[String]` — `TranslationServer.get_loaded_locales()` içindeki benzersiz dil kodları (bölge eki atılmış, `"tr_TR"` → `"tr"`), sıra: `"tr"`, `"en"`, sonra alfabetik. `Kayit.DILLER` sabiti kalkar; `dil_sec`, `aktif_dil`, `yukle` bu fonksiyonu kullanır.
  - `Kayit.dil_adi(kod: String) -> String` — `TranslationServer.get_translation_object(kod).get_message("DIL_ADI")`; nesne yoksa `kod.to_upper()`.
  - CSV: `DIL_ADI,English,Türkçe` satırı; `DIL_TR`, `DIL_EN` kalkar.
  - Ayarlar: `dil_butonu(kod: String) -> Button` korunur; tuşlar `Kayit.diller()`'den kurulur, metni `Kayit.dil_adi(kod)` (çevrilmez: her dil kendi adıyla).

- [ ] **Step 1: Testler**
  ```gdscript
  func test_diller_tablodan_gelir() -> void:
  	var k = _yeni_kayit()
  	var d: Array[String] = k.diller()
  	dogrula(d.size() >= 2 and d[0] == "tr" and d[1] == "en", "diller tr, en ile başlamalı: %s" % [d])
  	dogrula(k.dil_adi("tr") == "Türkçe" and k.dil_adi("en") == "English", "dil adları kendi dilinde olmalı")
  	k.free()

  func test_yuklu_olmayan_kayitli_dil_dusulur() -> void:  # Review Focus 5
  	_dosyayi_sil()
  	var d := ConfigFile.new()
  	d.set_value("ayarlar", "dil", "de")
  	d.save(TEST_YOLU)
  	var k = _yeni_kayit()
  	k.yukle()
  	dogrula(k.dil == "" and k.aktif_dil() in k.diller(), "yüklü olmayan dil boşa düşmeli")
  	k.free()
  	_dosyayi_sil()
  ```
  `test_ceviri.gd`: `GEREKLI`'de `DIL_TR`, `DIL_EN` → `DIL_ADI`.
- [ ] **Step 2: Çalıştır** → KALDI. **Step 3: Uygula.** **Step 4:** `--import`; `... -- test_kayit test_ceviri` → `TUMU GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI` (`dil_butonu("en")`/`("tr")` adımları çalışmalı).
- [ ] **Step 5:** Yeni dil ekleme yöntemini `AGENTS.md` "Kurallar" altındaki CSV maddesine 3 satırla yaz: CSV'ye sütun + `DIL_ADI`, `--import`, `project.godot` → `locale/translations`'a yeni `.translation` dosyası.

---

### Task 5: Dikey sürükleme yardımcısı

**Files:**
- Create: `scriptler/dikey_kaydirma.gd`
- Test: `testler/test_dikey_kaydirma.gd`

**Interfaces:**
- Produces: `class_name DikeyKaydirma extends RefCounted`
  - `const ESIK := 0.03` (S oranı; parmağın sürükleme sayılması), `const LASTIK := 0.35`, `const SURTUNME := 4.0` (1/sn, fiske hızının sönmesi), `const FISKE_ESIGI := 0.6` (S/sn).
  - `var konum: float` (piksel, 0 = en üst), `var en_cok: float` (içerik boyu − görünen boy, ≥ 0), `var surukleniyor: bool`.
  - `func basla(y: float) -> void`
  - `func hareket(y: float, kisa_kenar: float) -> bool` — eşik aşıldıysa `surukleniyor = true`; sürüklenirken `konum`'u günceller (sınır dışında `LASTIK` uygulanır); dönüş: `surukleniyor`.
  - `func birak(hiz_y: float, kisa_kenar: float) -> void` — sürüklenmişse ve `absf(hiz_y)/kisa_kenar >= FISKE_ESIGI` ise fiske hızı başlar.
  - `func ilerle(delta: float) -> void` — fiske hızını uygular ve söndürür; parmak yokken sınır dışındaysa sınıra yumuşakça döner.
  - `static func lastikli(ham: float, en_cok: float) -> float`

- [ ] **Step 1: Testler** — `test_esik_altinda_surukleme_yok` (basla(100), hareket(100 + 0.02*S) → false, konum 0), `test_esik_ustunde_kayar` (hareket 0.1*S yukarı → true, konum > 0), `test_ustte_lastik` (`lastikli(-100, 500) == -35`), `test_altta_lastik` (`lastikli(600, 500) == 535`), `test_fiske_kaydirir_ve_durur` (birak(-2*S, S) sonra 60 × ilerle(1/60) → konum arttı, `en_cok`'u geçmedi; 600 kare sonra hız ~0), `test_sinir_disi_geri_doner` (konum = -50, 120 × ilerle(1/60) → konum ≈ 0).
- [ ] **Step 2:** `--import`; `... -- test_dikey_kaydirma` → KALDI. **Step 3: Uygula.** **Step 4:** → `TUMU GECTI`.

---

### Task 6: Ayarlar — başlıklı tek liste

**Files:**
- Modify: `arayuz/ayarlar_ekrani.gd` (`_kur`, `_satir`, `_stil_uygula`), gerekirse `arayuz/ayarlar_ekrani.tscn`, `ceviri/metinler.csv`
- Test: `testler/test_ceviri.gd`, `testler/duman_durum.gd`

**Interfaces:**
- Consumes: `Kayit.diller()`, `Kayit.dil_adi()` (Task 4). (`DikeyKaydirma` burada **kullanılmaz**: kullanıcı Ayarlar kaydırmasından şikâyet etmedi; gerçek `Button`'ların üstünde özel sürükleme cihazda sorun çıkarır.)
- Produces: `func bolum_basliklari() -> Array[String]` → `["AYAR_SES", "AYAR_DIL", "AYAR_GORUNTU", "AYAR_OYUN"]` (ekrandaki sırayla, test için). Mevcut `ses_butonu`, `arka_tini_butonu`, `duzey_kaydirici`, `dil_butonu`, `parlama` / `fps` / sıfırlama erişimcileri korunur.

- [ ] **Step 1: Testler** — `test_ceviri.gd` `GEREKLI`'ye `AYAR_SES, AYAR_DIL, AYAR_GORUNTU, AYAR_OYUN`. `duman_durum.gd`'ye `_ayarlar_bolumleri_sirali()`: `ayarlari_ac()`; `bolum_basliklari()` beklenen diziye eşit; ilk satır etiketi `SES_EFEKTLERI` `AYAR_SES` başlığından sonra, `OGRETICILER` ve `REKOR` `AYAR_OYUN`'dan sonra (izgara çocuk sırası ile).
- [ ] **Step 2:** Çalıştır → KALDI.
- [ ] **Step 3: Uygula** — Sıra (spec §5.2): SES (Ses, Ses düzeyi, Arka tını) · DİL (dil tuşları; satır adı yok, tek satır) · GÖRÜNTÜ (Parlama, FPS sayacı) · OYUN (Öğreticiler, Rekor). Başlık: izgarada iki hücreyi kaplayamadığı için başlık satırı = başlık `Label` + boş `Control`; başlık `ArayuzStil.yazi(..., etiket_boy * 1.3, true)` ve `Tema.renk("vurgu")`. CSV: `AYAR_SES,Sound,Ses`, `AYAR_DIL,Language,Dil`, `AYAR_GORUNTU,Display,Görüntü`, `AYAR_OYUN,Game,Oyun`. Kaydırma Godot'nun mevcut `ScrollContainer`'ıyla kalır; yalnızca `scroll_deadzone` kısa kenarın ~%2'si (sabit) yapılır ki tuş üstünden başlayan sürükleme de kaydırsın. 540×1200'de listenin taşıp taşmadığını ölç ve raporda yaz. Satır içi tuş boyutları değişmez.
- [ ] **Step 4:** `--import`; `... -- test_ceviri` + `duman_durum.gd` → geçer.

---

### Task 7: Skinler — yerleşim, kaydırma, menüyü gizleme

**Files:**
- Modify: `arayuz/skinler_ekrani.gd`, `arayuz/ana_menu.gd`, `scriptler/oyun.gd` (`ayarlari_ac`, `ayarlari_kapat`, `skinleri_ac`, `skinleri_kapat`), `ceviri/metinler.csv`
- Test: `testler/test_cekirdek.gd`, `testler/duman_durum.gd`, `testler/test_ceviri.gd`

**Interfaces:**
- Consumes: `DikeyKaydirma` (Task 5).
- Produces:
  - `AnaMenu.dugmeleri_gizle(gizli: bool) -> void` — `sutun` görünmez ve `mouse_filter = IGNORE` olur / geri gelir. `oyun.gd` Skinler veya Ayarlar menüdeyken açılınca `true`, ikisi de kapanınca `false` çağırır.
  - Skinler sabitleri: `const DOKUNMA_HEDEFI := 0.12` (kart en kısa kenarı ≥ ekran kısa kenarı × bu), `geri_butonu` sağ alt köşede (`Yerlesim` güvenli alanına saygılı; Bölümler ekranındaki `DUGME` / `DUGME_ARASI` yerleşimini örnek al), `onizle_butonu` ve `SKIN_ONIZLE` çevirisi kalkar.
  - Kartlar ve `kaydirma` `mouse_filter = MOUSE_FILTER_IGNORE`; `skinler_ekrani._input` ham dokunuşları işler ve `kaydirma.scroll_vertical = int(_kaydirma.konum)` yapar. Kart altında kalan dokunuş, kartın `get_global_rect()` ile bulunur: `func _kart_bul(konum: Vector2) -> String` ("" = yok).

- [ ] **Step 1: Testler** — `test_cekirdek.gd`: Skinler örneğinde `onizle_butonu` özelliği yok; `DOKUNMA_HEDEFI` var. `duman_durum.gd`'ye `_skinler_yerlesimi()`: 540×1200 ve 1280×800 için `yerlesimi_uygula`; her kartın `size` kısa kenarı ≥ `min(ekran) * DOKUNMA_HEDEFI`; `geri_butonu` global dikdörtgeni ekranın sağ alt çeyreğinde; Skinler açıkken `sahne.ana_menu.sutun.visible == false`, kapanınca `true`; Ayarlar için aynısı. `test_ceviri.gd`: `SKIN_ONIZLE` CSV'de yok.
- [ ] **Step 2:** → KALDI. **Step 3: Uygula.** Mevcut `_kart_tiklandi` ve `pressed` bağlantısı bu görevde Task 8'e kadar `kisa_dokunus` adıyla geçici olarak `_input`'tan çağrılır (Task 8 yeniden yazar).
- [ ] **Step 4:** `--import`; `... -- test_cekirdek test_ceviri`, `duman_durum.gd` → geçer.

---

### Task 8: Skinler — dokunuş, önizleme, basılı tutarak satın alma

**Files:**
- Modify: `arayuz/skinler_ekrani.gd`, `ceviri/metinler.csv`
- Test: `testler/test_cekirdek.gd`, `testler/duman_durum.gd` (`_skinler_ekrani_ve_secim`, `_skinler_ses_onizleme_ve_geri_donus`)

**Interfaces:**
- Consumes: Task 7'nin `_kart_bul`, `DikeyKaydirma`.
- Produces (testler bunları çağırır; `_input` da yalnızca bunları çağırır):
  - `const SATIN_ALMA_TUTMA := 0.8` (sn), `const KAPLAMA_GERI := 0.15` (sn, iptalde geri çekilme).
  - `func dokunus_basladi(ad: String) -> void` — ok sekmesinde sesi hemen çalar (`Ses.ok_onizle`, sıradaki melodi notası); kart kilitli ve `Kayit.mavi_ok >= fiyat` ise tutma başlar (`_tutulan = ad`, `_tutma = 0.0`); kilitli ve bakiye yetmiyorsa `_yetersiz_t` titremesi başlar.
  - `func dokunus_bitti() -> void` — tutma dolmadan bırakıldıysa **kısa dokunuş**: açık skin → takılır (`Kayit.*_skin_sec`, `skin_degisti`), çekirdek sekmesi → `_demo_ad = ad; _demo_t = 0.0` ve `Ses.cekirdek_sec(ad)` (kilitliyse `_onizlenen_cekirdek = ad`); kaplama `KAPLAMA_GERI` sürede geri çekilir. Dolum bitmişse hiçbir şey yapmaz.
  - `func dokunus_iptal() -> void` — sürükleme eşiği aşıldığında `_input` çağırır: tutma iptal, kısa dokunuş yok.
  - `func tutma_ilerle(delta: float) -> void` — `_process`'ten; `_tutma += delta / SATIN_ALMA_TUTMA`; `>= 1.0` olunca `Kayit.skin_satin_al(_sekme, ad, fiyat)`, `Ses.an_cal("hak")`, parlama, `skin_degisti`, `_tutulan = ""`.
  - `func tutma_orani(ad: String) -> float` (0..1, çizim ve test için).
  - Kaldırılanlar: `_onay_bekleyen`, `AC_ONAY` metni (CSV'den de), `_demo_baslat`. `_demo_t` artık yalnızca `_demo_ad` kartında oynar.
  - Kaplama çizimi: kartın sol kenarından `tutma_orani × en` genişliğinde, `Tema.renk("mavi_ok")` alfa ~0.35 dolgu + sağ kenarında ince parlak çizgi. Kilitli kartta fiyatın altında `tr("BASILI_TUT_AL")` küçük ipucu. CSV: `BASILI_TUT_AL,Hold to buy,Basılı tut`.

- [ ] **Step 1: Testler (`test_cekirdek.gd`, ekran örneği + `Kayit` geçici dosyayla)**
  ```gdscript
  # Review Focus 2: ardışık kısa dokunuşlar asla satın almaz.
  func test_hizli_dokunuslar_satin_almaz() -> void
  	# mavi_ok = 20; ok sekmesi; "su" kilitli; 5 kez dokunus_basladi("su") + dokunus_bitti()
  	# → Kayit.mavi_ok == 20 ve not skin_acik("ok", "su")
  # Tutma tamamlanınca satın alır.
  func test_basili_tutma_satin_alir() -> void
  	# mavi_ok = 20; dokunus_basladi("su"); tutma_ilerle(0.5) → tutma_orani("su") ≈ 0.625, alınmadı;
  	# tutma_ilerle(0.35) → alındı, mavi_ok == 20 - OkCizim.fiyat("su"), Kayit.ok_skin == "su";
  	# ardından dokunus_bitti() → ek bir şey olmaz (bakiye aynı).
  # Review Focus 1: tutarken kaydırma iptal eder.
  func test_kaydirma_tutmayi_iptal_eder() -> void
  	# dokunus_basladi("su"); tutma_ilerle(0.6); dokunus_iptal(); tutma_ilerle(1.0)
  	# → alınmadı, bakiye aynı, tutma_orani("su") == 0 olmaya doğru geri çekiliyor
  # Review Focus 3: yetersiz bakiye.
  func test_yetersiz_bakiye_tutma_baslamaz() -> void
  	# mavi_ok = 1; dokunus_basladi("su"); tutma_ilerle(2.0) → alınmadı, mavi_ok == 1, tutma_orani == 0
  # Çekirdeğe kısa dokunuş önizler, tutma sırasında önizlemez.
  func test_cekirdek_kisa_dokunus_onizler() -> void
  	# cekirdek sekmesi; dokunus_basladi("nova"); _demo_t < 0 (henüz yok); dokunus_bitti() → _demo_ad == "nova" ve _demo_t == 0
  ```
  `duman_durum.gd`: `kart_butonu(ad).pressed.emit()` çiftlerini `dokunus_basladi(ad)` + gerekli `tutma_ilerle(...)` (satın alma) ya da `dokunus_basladi(ad)` + `dokunus_bitti()` (seçme/dinletme) ile değiştir; senaryoların beklentileri aynı kalır.
  `duman_durum.gd`'ye **gerçek girdi** senaryosu `_skinler_gercek_dokunus()` (`Input.parse_input_event` ile; `InputEventScreenDrag.velocity` kendiliğinden gelmez, açıkça ver):
  - (a) mavi_ok = 20, ok sekmesi, kilitli "su" kartının merkezine `ScreenTouch pressed`, sonra aynı parmakla kısa kenarın %15'i kadar yukarı `ScreenDrag`, sonra `ScreenTouch released` → bakiye 20, "su" kilitli, `kaydirma.scroll_vertical` değişti (liste taşmıyorsa önce `kaydirma`'yı taşacak bir ekran boyu ver).
  - (b) "su" kartına kısa `pressed` + `released` (sürüklemesiz) → `Ses.son_dosya()` "su" notası, bakiye 20, kilitli.
- [ ] **Step 2:** → KALDI. **Step 3: Uygula** (`_input`: önce `if not is_visible_in_tree(): return` — gizli Control'ler de `_input` alır. **Yalnızca `InputEventScreenTouch` / `InputEventScreenDrag` işle** — `project.godot`'ta `emulate_touch_from_mouse=true` olduğundan masaüstünde fare zaten dokunuşa çevrilir; fare olaylarını ayrıca bağlamak bir dokunuşu iki kez işler. `arayuz/bolumler_ekrani.gd:454` `_input` örneğini izle. İlk parmak `index` izlenir; `ScreenTouch pressed` → `_kaydirma.basla` + `dokunus_basladi(_kart_bul(pos))`; `ScreenDrag` → `_kaydirma.hareket` true dönünce ilk kez `dokunus_iptal()`; `ScreenTouch released` → sürüklenmediyse `dokunus_bitti()`, sonra `_kaydirma.birak(hiz)`.)
- [ ] **Step 4:** `--import`; `... -- test_cekirdek test_ceviri`, `duman_durum.gd` → geçer.

---

### Task 9: Menü demosu oyun boyutunda

**Files:**
- Modify: `scriptler/yerlesim.gd:10` (ve gerekirse `scriptler/oyun.gd` geçiş), `testler/test_yerlesim.gd`, `testler/duman_durum.gd:~762`

**Interfaces:**
- Produces: `Yerlesim.MENU_OLCEGI := 1.0`. Dikeyde `menu()` → `arena_olcek == 1.0`; yatayda `minf(1.0, sigan)` (sığma sınırı korunur).

- [ ] **Step 1: Test** — `test_yerlesim.gd`'ye: `Yerlesim.menu(Vector2(540, 1200))["arena_olcek"] == 1.0`; `gecis(0.0, ...)["olcek"] == 1.0` (dikey); yatay tablet: `Yerlesim.menu(Vector2(1280, 800))["arena_olcek"]` ≈ 0.893 (`sigan` = 793.6/800 × 0.9; eskiden 0.72'ye kısılıyordu — tablette de büyür). Eski `MENU_OLCEGI` = 0.72 varsayan testleri güncelle.
- [ ] **Step 2:** → KALDI. **Step 3:** Sabiti değiştir. **Step 4:** `... -- test_yerlesim` → `TUMU GECTI`; `duman_durum.gd` → geçer.

---

### Task 10: PLAN.md §34, tam doğrulama, tablete yükleme

**Files:**
- Modify: `docs/PLAN.md` (sona §34)

- [ ] **Step 1: §34 yaz** — başlık "Tema sadeleştirme, Ayarlar düzeni, Skinler düzeltmeleri, Menü demosu (2026-12-10)"; spec'e bağlantı; yapılanlar (Task 1–9, birer satır); "İlerleme" onay kutuları; **tablette ve telefonda nasıl denenir**: Ayarlar'da 4 başlık ve kaydırma; dil değiştirme; Skinler'de kaydırma (kart üstünden başlayan sürükleme satın almaz/takmaz), ok kartına art arda dokunma (yalnızca ses), kilitli karta basılı tutma (dolgu → satın alma), erken bırakma (iptal), çekirdeğe dokunma (bitiş önizlemesi), geri tuşu sağ altta, altta menü tuşu görünmüyor; menüde arka demonun oyun boyutunda olması.
- [ ] **Step 2: Tam koşu** — `"$G" --headless --path . --quit` (hata yok); `calistir.gd` → `TUMU GECTI`; `duman_oyun.gd` 3 kez → 3× `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`; hiçbirinde `SCRIPT ERROR` yok.
- [ ] **Step 3: APK + yükleme** — `"$G" --headless --path . --export-debug Android build/theshield-debug.apk`; `adb install -r build/theshield-debug.apk`; `adb shell monkey -p com.example.theshield -c android.intent.category.LAUNCHER 1` (adb: `C:/Users/tunak/AppData/Local/Android/Sdk/platform-tools/adb.exe`; `adb devices` boşsa `kill-server` + `start-server`). Tablet kilitliyse dokunma.

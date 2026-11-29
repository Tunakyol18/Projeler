# TheShield Yeniden Yazım — Uygulama Planı

> **Ajanlar için:** GEREKLİ ALT YETENEK: superpowers:subagent-driven-development (önerilen) veya
> superpowers:executing-plans. Adımlar `- [ ]` kutularıyla takip edilir.

**Hedef:** Eski tek-dosyalık, tek ekrana göre yazılmış oyunu; her cihaza uyan, kodla çizilmiş,
tek vuruşta ölümlü sonsuz moda sahip temiz bir Godot projesine dönüştürmek.

**Mimari:** Oyun mantığı (geometri, kaydırma algılama, çarpışma, zorluk, halka sayacı) düğümden
bağımsız saf `RefCounted` sınıflarda durur ve başsız testlerle doğrulanır. Düğümler (çizim, ok,
kalkan, arayüz) bu sınıfları kullanır. Renkler `Tema`, kalıcı veriler `Kayit`, sesler `Ses`
autoload'larından gelir.

**Teknoloji:** Godot 4.7.2, GDScript, GL Compatibility, Android.

**Spec:** [docs/PLAN.md](PLAN.md) — her görevden önce ilgili bölümü oku.

## Genel Kısıtlar

- Sabit piksel koordinatı yok; her şey `Arena` üzerinden merkez + kısa kenara göre (PLAN §5.4).
- Proje: `stretch/mode=canvas_items`, `stretch/aspect=expand`, taban **720×720**, yön `sensor`.
- Renkler sadece `Tema.renk(anahtar)` ile; ekrandaki her metin `tr("ANAHTAR")` ile (TR + EN).
- Görseller `_draw()` ile; PNG yok. Font: başlık/skor `ArchivoBlack`, gerisi Godot varsayılanı.
- Çarpışma mesafe + yön ile (PLAN §7); fizik `Area2D` yok.
- Ayar sayıları tek yerde: `Zorluk` ve `Arena` sabitleri.
- Değişken/fonksiyon adları ve yorumlar Türkçe.
- Commit yalnızca kullanıcı tablette adımı onaylayınca.

## Komutlar

- `GODOT` = `C:/Users/tunak/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`
- İçe aktarma (sınıf önbelleği için, dosya ekleyince bir kez): `"$GODOT" --headless --path . --import`
- Testler: `"$GODOT" --headless --path . --script res://testler/calistir.gd` → sonda `TUMU GECTI` ve çıkış kodu 0
- Sahne açılış kontrolü: `"$GODOT" --headless --path . --quit-after 120` → çıktıda `ERROR`/`SCRIPT ERROR` yok

## İnceleme Odağı

1. **Oyun ortasında ekran döndürme:** Arena yeniden hesaplanmalı, uçan oklar yeni ekranda aynı
   oranda yerinde kalmalı, oyun duraklamalı. → Görev 3 (`Ok` konumu orandan hesaplanır, test) ve Görev 5.
2. **İkinci parmak:** Kaydırma sırasında ekrana ikinci parmak değerse ilk kaydırma bozulmamalı.
   → Görev 2 testi `test_ikinci_parmak_yok_sayilir` (son gözden geçirmeden sonra her parmak
   ayrı takip edilecek şekilde değişti: `test_ikinci_parmak_ilkini_bozmaz`,
   `test_dinlenen_parmak_digerini_engellemez`).
3. **Uygulama arka plana atılınca** (ana ekran, arama) oyun duraklamalı; dönünce ok kalbe vurmuş olmamalı. → Görev 5.
4. **Bozuk/eksik kayıt dosyası:** Oyun çökmeden varsayılanlarla açılmalı. → Görev 1 testi `test_bozuk_dosya_varsayilan`.
5. **Çentikli/uzun telefonlar:** Skor ve pause butonu güvenli alanın içinde, kalp tam ortada. → Görev 5 (safe area).

---

### Görev 0: Hazırlık ve Android'e yükleme hattı

Amaç: Hiç kod yazmadan, **eski oyunu** Poco Pad'e yükleyebildiğimizi kanıtlamak. Sonraki her
görevin tablet testi bu hatta dayanır.

**Dosyalar:** `export_presets.cfg` (Godot oluşturur, .gitignore'da)

- [ ] **Adım 1:** Eski sürümü etiketle: `git tag eski-surum eda0342`; `git tag` çıktısında `eski-surum` görünür.
- [ ] **Adım 2 (kullanıcı):** Godot'yu aç → *Editor → Manage Export Templates → Download and Install* (4.7.2).
- [ ] **Adım 3 (kullanıcı):** *Editor → Editor Settings → Export → Android*:
  Java SDK Path = `C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot`,
  Android SDK Path = `C:\Users\tunak\AppData\Local\Android\Sdk`.
- [ ] **Adım 4 (kullanıcı):** *Project → Export → Add… → Android* (varsayılan ayarlar, Gradle kapalı).
- [ ] **Adım 5 (kullanıcı):** Tablette *Geliştirici seçenekleri → USB hata ayıklama* açık, USB ile bağla.
  Doğrulama: `C:\Users\tunak\AppData\Local\Android\Sdk\platform-tools\adb.exe devices` tableti `device` olarak listeler.
- [ ] **Adım 6 (kullanıcı):** Godot sağ üstteki Android (Remote Deploy) simgesine bas.
- [ ] **Tablet testi:** Eski oyun tablette açılır (yanlarda siyah bant beklenir). Hata çıkarsa çıktıyı Claude'a ver.
- [ ] **Adım 7:** PLAN.md → İlerleme'de Görev 0'ı işaretle.

---

### Görev 1: Temizlik, iskelet, test çalıştırıcı, Tema ve Kayit

**Dosyalar:**
- Sil: `main.gd`, `main.tscn`, `Ok.gd`, `Ok.tscn`, `Global.gd` (+ `.uid`), `AltınRakamlar/`, `GumusRakamlar/`, `hits/`, `oyunpngleri/`, `Fonts/` içinde `ArchivoBlack-Regular.ttf` dışındakiler
- Taşı: `SesParcaları/*.wav` → `sesler/` (`Shield.wav`→`blok.wav`, `hitHurt.wav`→`olum.wav`, `Click.wav`→`tik.wav`)
- Değiştir: `project.godot`
- Oluştur: `autoload/tema.gd`, `autoload/kayit.gd`, `sahneler/oyun.tscn`, `scriptler/oyun.gd`, `testler/calistir.gd`, `testler/test_tema.gd`, `testler/test_kayit.gd`

**Arayüzler — Üretir:**
- `testler/calistir.gd` (`extends SceneTree`): `res://testler/` altındaki her `test_*.gd` dosyasını `load().new()` ile oluşturur, `test_` ile başlayan her metodu çağırır. Testler `func dogrula(kosul: bool, mesaj: String)` yardımcısını `testler/test_temel.gd` (`class_name TestTemel extends RefCounted`) üzerinden kullanır; başarısızlıkları toplar, sonda `TUMU GECTI` veya `N BASARISIZ` yazar, `quit(0/1)`.
- `Tema` autoload: `const TEMALAR: Dictionary` (`"neon"`, `"siyah_beyaz"`), `var aktif: String = "neon"`, `func renk(anahtar: String) -> Color`, `func sonraki() -> void` (sıradaki temaya geçer, `Kayit`'a yazar), `signal degisti`. Renk anahtarları: `arka_plan, kilavuz, kalp, kalkan, ok, uyari, halka, yazi, vurgu`.
  Neon: arka_plan `#0f1024`, kalkan `#5DE0E6`, kalp `#FF4D8D`, ok `#FFFFFF`. Siyah-beyaz: arka_plan `#000000`, kalkan/ok `#FFFFFF`, kalp `#E8252B`. Diğerleri Claude seçer.
- `Kayit` autoload (`ConfigFile`): `var dosya_yolu := "user://ayarlar.cfg"`, `var rekor: int = 0`, `var tema: String = "neon"`, `func yukle() -> void`, `func kaydet() -> void`, `func rekor_dene(skor: int) -> bool` (yeni rekorsa kaydeder, `true`).

- [ ] **Adım 1:** Testleri yaz: `test_tema.gd` — `test_her_temada_tum_anahtarlar` (her tema 9 anahtarın hepsine sahip), `test_sonraki_tema_doner` (neon → siyah_beyaz → neon). `test_kayit.gd` — `test_kaydet_yukle` (rekor 42, tema "siyah_beyaz" kaydedilip yeni örnekte okunur; `dosya_yolu = "user://test_ayarlar.cfg"`), `test_rekor_dene` (rekor 10 iken 5 → false, 11 → true ve rekor 11), `test_bozuk_dosya_varsayilan` (dosyaya `"%%bozuk"` yazılır; `yukle()` sonrası rekor 0, tema "neon", hata yok).
- [ ] **Adım 2:** Çalıştırıcıyı yaz, testleri çalıştır → script yok hatasıyla BAŞARISIZ.
- [ ] **Adım 3:** Eski dosyaları sil/taşı; `project.godot`: taban 720×720, `canvas_items` + `expand`, `handheld/orientation=sensor`, `run/main_scene="res://sahneler/oyun.tscn"`, autoload `Kayit` sonra `Tema` (eski `Global` kalkar).
- [ ] **Adım 4:** `Tema`, `Kayit` yaz. `oyun.gd` `_ready`'de `RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))`.
- [ ] **Adım 5:** `--import`, testler → `TUMU GECTI`; sahne açılış kontrolü → hata yok.
- [ ] **Tablet testi:** Uygulama açılır, ekranın **tamamı** lacivert; yatay ve dikeyde siyah bant yok.
- [ ] **Adım 6:** PLAN.md İlerleme güncelle; kullanıcı onayınca commit.

---

### Görev 2: Arena, kalp, kalkan ve hızlı kaydırma

**Dosyalar:**
- Oluştur: `scriptler/yon.gd`, `scriptler/arena.gd`, `scriptler/kaydirma.gd`, `scriptler/arena_cizim.gd`, `scriptler/kalkan.gd`, `testler/test_arena.gd`, `testler/test_kaydirma.gd`
- Değiştir: `sahneler/oyun.tscn`, `scriptler/oyun.gd`

**Arayüzler — Üretir:**
- `class_name Yon`: `enum { YUKARI, SAG, ASAGI, SOL }`, `const YOK := -1`, `static func vektor(y: int) -> Vector2`, `static func aci(y: int) -> float` (radyan, `vektor(y).angle()`), `static func vektorden(v: Vector2) -> int` (baskın eksen).
- `class_name Arena extends RefCounted`: `func _init(boyut: Vector2)`, `var merkez: Vector2`, `var kisa_kenar: float`, `var dogma_yaricapi` (= 0.45·kısa), `var kalkan_yaricapi` (0.11), `var halka_yaricapi` (0.075), `var kalp_yaricapi` (0.05), `func dogma_noktasi(y: int) -> Vector2` (= merkez + vektor(y)·dogma_yaricapi). Oranlar dosyanın başında sabit.
- `class_name KaydirmaAlgilayici extends RefCounted`: `func _init(esik: float)`, `func basla(indeks: int, konum: Vector2)`, `func hareket(indeks: int, konum: Vector2) -> int` (eşik aşılınca `Yon` döner ve referansı `konum`'a taşır; yoksa `Yon.YOK`), `func bitir(indeks: int)`, `static func esik_hesapla(dpi: int, olcek: float, kisa_kenar: float) -> float` (dpi > 0 ise `dpi / 25.4 * 6.0 / olcek`, değilse `0.04 * kisa_kenar`; `olcek` = fiziksel piksel / viewport birimi).
- `Kalkan` (Node2D): `var yon: int = Yon.YUKARI`, `func cevir(y: int)` (anında döner, `queue_redraw`). Kalkan = kalkan_yaricapi'nda 90°'lik kalın yay.
- `oyun.gd`: `var arena: Arena`; `get_viewport().size_changed` → arena yeniden oluşturulur, çizimler yenilenir. Klavye: ok tuşları + WASD.

- [ ] **Adım 1:** Testleri yaz: `test_arena.gd` — `test_merkez_ve_kisa_kenar` (1280×800 → merkez (640,400), kısa 800), `test_dort_yon_esit_mesafe` (1000×1600'de dört `dogma_noktasi`'nın merkeze uzaklığı eşit = 450), `test_yatay_dikey_ayni_yaricap` (800×1280 ile 1280×800 aynı yarıçaplar). `test_kaydirma.gd` — `test_esik_altinda_yon_yok` (eşik 40, 30 px sağa → YOK), `test_esik_ustunde_aninda_yon` (45 px sağa → SAG, `bitir` çağrılmadan), `test_kaldirmadan_yon_degistirme` (sağa 45 → SAG, sonra oradan yukarı 45 → YUKARI), `test_baskin_eksen` ((30, -50) → YUKARI), `test_ikinci_parmak_yok_sayilir` (indeks 0 başlar, indeks 1 hareket → YOK, indeks 0 hareket → yön), `test_esik_dpi_yoksa_kisa_kenar` (dpi 0, kısa 720 → 28.8).
- [ ] **Adım 2:** Testleri çalıştır → BAŞARISIZ.
- [ ] **Adım 3:** `Yon`, `Arena`, `KaydirmaAlgilayici` yaz → testler GEÇER.
- [ ] **Adım 4:** `arena_cizim.gd` (kalp şekli `kalp_yaricapi` ile), `kalkan.gd`; `oyun.gd` dokunma (`InputEventScreenTouch/Drag`) ve klavyeyi algılayıcıya bağlar. `esik_hesapla` için `DisplayServer.screen_get_dpi()` ve `get_window().size.y / get_viewport_rect().size.y`.
- [ ] **Adım 5:** Testler + sahne açılış kontrolü temiz.
- [ ] **Tablet testi:** Kalp ve kalkan tam ortada. Parmağı ~6 mm kaydırınca kalkan **parmak kalkmadan** döner; parmağı kaldırmadan dört yöne çevrilebilir. Tableti döndür → kalp yine ortada, boyut aynı oranda.
- [ ] **Adım 6:** PLAN.md İlerleme; onayla commit.

---

### Görev 3: Oklar, uyarı parıltısı, çarpışma (henüz ölüm yok)

**Dosyalar:**
- Oluştur: `scriptler/carpisma.gd`, `scriptler/ok.gd`, `scriptler/ok_uretici.gd`, `testler/test_carpisma.gd`, `testler/test_ok.gd`
- Değiştir: `sahneler/oyun.tscn`, `scriptler/oyun.gd`

**Arayüzler — Üretir:**
- `class_name Carpisma`: `enum Sonuc { DEVAM, BLOK, VURUS }`, `static func kontrol(mesafe: float, ok_yonu: int, kalkan_yonu: int, arena: Arena) -> int` — `mesafe <= kalkan_yaricapi` ve yönler eşitse BLOK; değilse `mesafe <= kalp_yaricapi` ise VURUS; değilse DEVAM. (Ok kalkan ile kalp arasındayken kalkan dönerse sonraki karede BLOK — son an kurtarışı.)
- `class_name Ok extends Node2D`: `var yon: int`, `var oran: float = 1.0` (1 = doğma çemberi, 0 = merkez), `var varis_suresi: float`, `func ilerle(delta: float)` (`oran -= delta / varis_suresi`), `func mesafe(arena: Arena) -> float` (= oran·dogma_yaricapi), `func konum(arena: Arena) -> Vector2`. Konum her karede `arena`'dan hesaplanır → döndürmede doğru kalır.
- `OkUretici` (Node): `signal ok_dogdu(ok: Ok)`, `var varis_suresi := 1.6`, `var aralik := 1.1`, `func baslat()`, `func durdur()`. Rastgele yön seçer, o noktada 0.3 sn uyarı parıltısı çizer, sonra oku oluşturur.
- `oyun.gd` (geçici): `Carpisma.kontrol` → BLOK: ok silinir; VURUS: ok silinir + kalp kısa yanıp söner (ölüm Görev 4'te).

- [ ] **Adım 1:** Testleri yaz: `test_carpisma.gd` — `test_dogru_yon_blok`, `test_yanlis_yon_devam` (kalkan yarıçapında yanlış yön → DEVAM), `test_kalbe_ulasan_vurus`, `test_son_an_kurtarisi` (mesafe kalkan ile kalp arasında + yön eşit → BLOK). `test_ok.gd` — `test_varis_suresinde_merkeze` (varis 1.6, 16 × 0.1 sn ilerle → oran ≤ 0.001), `test_dondurmede_oran_korunur` (oran 0.5; 1280×800 ve 800×1280 arenalarda `mesafe` = 0.5·dogma_yaricapi).
- [ ] **Adım 2:** Çalıştır → BAŞARISIZ. **Adım 3:** `Carpisma`, `Ok` yaz → GEÇER.
- [ ] **Adım 4:** `OkUretici`, ok ve uyarı çizimi, `oyun.gd` bağlantısı. Sahne açılış kontrolü temiz.
- [ ] **Tablet testi:** Oklar dört yönden gelir, her birinden önce kısa parıltı görünür. Dört yönden gelen oklar kalbe **aynı sürede** ulaşır (dikey ve yatayda). Kalkan doğru yöndeyse ok kaybolur; değilse kalp yanıp söner.
- [ ] **Adım 5:** PLAN.md İlerleme; onayla commit.

---

### Görev 4: Skor, ölüm, Game Over, rekor ve çeviri altyapısı

**Dosyalar:**
- Oluştur: `ceviri/metinler.csv`, `arayuz/hud.tscn` + `arayuz/hud.gd`, `arayuz/bitis_ekrani.tscn` + `arayuz/bitis_ekrani.gd`, `scriptler/durum.gd`
- Değiştir: `project.godot` (çeviriler, `internationalization/locale/fallback="en"`), `scriptler/oyun.gd`

**Arayüzler — Üretir:**
- `class_name Durum`: `enum { MENU, OYUN, DURAKLADI, BITTI }`. `oyun.gd`: `var durum: int`, `var skor: int`, `func durum_degistir(yeni: int)`, `func oyunu_baslat()`, `func oyunu_bitir()`.
- `metinler.csv` sütunları `keys,en,tr`. Bu görevdeki anahtarlar: `OYUN_BITTI` (Game Over / Oyun Bitti), `SKOR` (Score / Skor), `REKOR` (Best / Rekor), `YENI_REKOR` (New best! / Yeni rekor!), `YENIDEN` (Retry / Tekrar), `ANA_MENU` (Menu / Menü).
- HUD: skor sol üstte (`ArchivoBlack`). Bitiş ekranı: skor, rekor, `rekor_dene` true ise `YENI_REKOR` vurgulu (`Tema.renk("vurgu")`), Tekrar → `oyunu_baslat()`.

- [ ] **Adım 1:** Test yaz `testler/test_ceviri.gd` — `test_tum_anahtarlarin_iki_dili_var` (CSV'yi `FileAccess` ile okur; her satırda `en` ve `tr` boş değil).
- [ ] **Adım 2:** Çalıştır → BAŞARISIZ. **Adım 3:** CSV, project.godot çeviri kaydı → GEÇER.
- [ ] **Adım 4:** Skor (BLOK başına +1), VURUS → `oyunu_bitir()` (üretici durur, oklar silinir, `Kayit.rekor_dene`), HUD ve bitiş ekranı. Şimdilik oyun açılınca doğrudan başlar.
- [ ] **Adım 5:** Testler + açılış kontrolü temiz.
- [ ] **Tablet testi:** Her blok skoru 1 artırır. Tek kaçan ok oyunu bitirir; Game Over ekranı skor ve rekoru gösterir. Rekor kırınca "Yeni rekor!" çıkar; uygulamayı kapatıp açınca rekor korunur. Tablet dili Türkçeyse yazılar Türkçe (İngilizceye alınca İngilizce).
- [ ] **Adım 6:** PLAN.md İlerleme; onayla commit.

---

### Görev 5: Ana menü, pause, geri sayım, otomatik pause ve güvenli alan

**Dosyalar:**
- Oluştur: `arayuz/ana_menu.tscn` + `.gd`, `arayuz/pause_ekrani.tscn` + `.gd`
- Değiştir: `scriptler/oyun.gd`, `arayuz/hud.gd`, `ceviri/metinler.csv`

**Arayüzler:**
- Yeni anahtarlar: `BASLA_IPUCU` (Swipe to start / Başlamak için kaydır), `DURAKLATILDI` (Paused / Duraklatıldı), `DEVAM` (Resume / Devam).
- Pause ekranı butonları: Devam, Tekrar (`YENIDEN`), Menü (`ANA_MENU`). Bitiş ekranındaki Menü butonu artık MENU durumuna döner.
- Ana menü: "TheShield" başlığı, `BASLA_IPUCU`, rekor. MENU durumunda ilk kaydırma `oyunu_baslat()`.
- Pause: oyun mantığı `durum != OYUN` iken ilerlemez (oklar, üretici, zamanlayıcılar). Devam → 3-2-1 geri sayım (her biri 0.6 sn) → OYUN. Pause butonu sadece OYUN'da görünür, sağ üstte; butona dokunuş kaydırma sayılmaz. Esc = pause.
- Otomatik pause: `NOTIFICATION_APPLICATION_FOCUS_OUT` / `NOTIFICATION_APPLICATION_PAUSED` ve `size_changed` sırasında durum OYUN ise → DURAKLADI.
- HUD ve butonlar `DisplayServer.get_display_safe_area()` ile güvenli alana göre içeri kaydırılır.

- [ ] **Adım 1:** Ekranları ve durum geçişlerini yaz; `test_ceviri` yeni anahtarlarla GEÇER; açılış kontrolü temiz.
- [ ] **Tablet testi:** Açılışta ana menü. Kaydırınca oyun başlar. Pause → her şey donar; Devam → 3-2-1 sonra devam. Oyun sırasında tableti döndür → oyun duraklar, kalp ortada, oklar yerinde. Ana ekrana çıkıp geri dön → oyun duraklamış, ölmemişsin. Pause butonuna dokunmak kalkanı çevirmez. Game Over'da pause butonu yok.
- [ ] **Adım 2:** PLAN.md İlerleme; onayla commit.

---

### Görev 6: Zorluk eğrisi ve "Daha hızlı!" bildirimi

**Dosyalar:**
- Oluştur: `scriptler/zorluk.gd`, `testler/test_zorluk.gd`
- Değiştir: `scriptler/ok_uretici.gd`, `scriptler/oyun.gd`, `ceviri/metinler.csv` (`DAHA_HIZLI`: Faster! / Daha hızlı!)

**Arayüzler — Üretir:**
- `class_name Zorluk`: sabitler `VARIS_BASLANGIC = 1.6`, `VARIS_TABAN = 0.7`, `ARALIK_BASLANGIC = 1.1`, `ARALIK_TABAN = 0.4`, `TABAN_SURESI = 180.0`, `ASGARI_BOSLUK = 0.25`, `BILDIRIM_ESIKLERI = [30.0, 75.0, 120.0, 180.0]`; `static func varis_suresi(t: float) -> float`, `static func aralik(t: float) -> float` (ikisi de `t / TABAN_SURESI` üzerinden yumuşak geçiş, örn. `smoothstep`, sonra sabit).
- `OkUretici` her doğumda `Zorluk`'tan değer alır; `t` = OYUN durumunda geçen süre (pause'da artmaz).

- [ ] **Adım 1:** Testler: `test_baslangic_degerleri` (t=0 → 1.6 ve 1.1), `test_taban_degerleri` (t=180 ve t=600 → 0.7 ve 0.4), `test_azalan` (0..300 arası 1 sn adımlarla hiçbir değer bir öncekinden büyük değil), `test_asgari_bosluk` (her t için `aralik(t) >= ASGARI_BOSLUK`).
- [ ] **Adım 2:** BAŞARISIZ → **Adım 3:** `Zorluk` yaz → GEÇER. **Adım 4:** Üreticiye bağla, eşiklerde bildirim.
- [ ] **Tablet testi:** İlk 30 sn rahat; zamanla belirgin hızlanır; eşiklerde "Daha hızlı!" görünür; ~3 dakikada çok zorlaşır ve sonra sabit kalır. Sayılar kötü hissettirirse söyle, `Zorluk` sabitlerini birlikte ayarlarız.
- [ ] **Adım 5:** PLAN.md İlerleme; onayla commit.

---

### Görev 7: Koruma halkası

**Dosyalar:**
- Oluştur: `scriptler/halka_sayaci.gd`, `testler/test_halka.gd`
- Değiştir: `scriptler/oyun.gd`, `scriptler/arena_cizim.gd`

**Arayüzler — Üretir:**
- `class_name HalkaSayaci extends RefCounted`: `const GEREKEN := 25`, `var sayac: int`, `var halka_var: bool`, `func blok_kaydet() -> bool` (halka yeni kazanıldıysa `true`; halka varken sayaç artmaz), `func halkayi_kullan() -> bool` (halka varsa tüketir, `sayac = 0`, `true`).
- VURUS anında `halkayi_kullan()` true ise ölüm yok, ok silinir, halka kırılma efekti. Halka `halka_yaricapi`'nda `Tema.renk("halka")` ile çizilir.

- [ ] **Adım 1:** Testler: `test_25_blokta_halka` (24 blok false, 25. true), `test_en_fazla_bir` (halka varken 30 blok daha → hiç true yok, `sayac` artmaz), `test_kullaninca_sifirlanir` (kullan → true, sayac 0, halka yok; tekrar kullan → false).
- [ ] **Adım 2:** BAŞARISIZ → **Adım 3:** yaz → GEÇER. **Adım 4:** oyuna bağla.
- [ ] **Tablet testi:** 25 blokta kalbin etrafında halka belirir. Bir ok kaçırınca halka kırılır, oyun sürer; ikinci kaçırış oyunu bitirir. Halka varken başka halka birikmez.
- [ ] **Adım 5:** PLAN.md İlerleme; onayla commit.

---

### Görev 8: Tema seçimi

**Dosyalar:** Değiştir: `arayuz/ana_menu.gd/.tscn`, tüm çizim scriptleri (`Tema.degisti` sinyaline bağlanıp `queue_redraw`), `ceviri/metinler.csv` (`TEMA`: Theme / Tema, `TEMA_NEON`: Neon / Neon, `TEMA_SIYAH_BEYAZ`: Black & white / Siyah-beyaz)

- [ ] **Adım 1:** Ana menüye tema butonu (`Tema.sonraki()`, buton yazısı aktif temanın adı); arka plan rengi dahil her şey anında güncellenir. `test_ceviri` GEÇER.
- [ ] **Tablet testi:** Menüde tema butonuna basınca tüm ekran Neon ↔ Siyah-beyaz değişir; uygulamayı kapatıp açınca seçim korunur.
- [ ] **Adım 2:** PLAN.md İlerleme; onayla commit.

---

### Görev 9: Sesler

**Dosyalar:** Oluştur: `autoload/ses.gd`. Değiştir: `project.godot` (autoload `Ses`), `scriptler/oyun.gd`, arayüz butonları.

**Arayüzler — Üretir:** `Ses` autoload: 4 `AudioStreamPlayer`'lık havuz; `func cal(ad: String)` — `ad` ∈ `"blok"`, `"olum"`, `"halka"`, `"tik"`; dosyalar `res://sesler/<ad>.wav`. Boştaki oynatıcıyı kullanır, hepsi doluysa en eskisini keser. `halka.wav` yoksa sessizce atlanır (Claude kısa bir ses önerir veya `blok.wav`'ı farklı perdeyle çalar).

- [ ] **Adım 1:** `Ses` yaz ve bağla (blok, ölüm, halka kırılması, buton tıklaması). Açılış kontrolü temiz.
- [ ] **Tablet testi:** Hızlı art arda bloklarda sesler birbirini kesmez; sesler ortadan (iki hoparlörden eşit) gelir; ölüm ve halka sesleri farklı.
- [ ] **Adım 2:** PLAN.md İlerleme; onayla commit. **1. aşama tamamlandı.**

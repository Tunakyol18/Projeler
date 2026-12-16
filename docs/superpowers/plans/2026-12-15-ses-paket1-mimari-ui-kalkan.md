# TheShield Ses Yenileme — Paket 1 (Mimari, UI, Kalkan, Kıl Payı & Seri) Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Godot 4.7 çok kanallı bus mimarisini (`Master ← MusicDuck ← Music`, `SFX`, `UI`), ayrı Müzik/Efekt ayarlarını, yeni UI ses ailesini, varsayılan + 5 nadir kalkan hareket sesini ve yenilenen kıl payı/seri efektlerini HTML dinleme onayıyla oyuna kazandırmak.

**Architecture:** `default_bus_layout.tres` içinde 5 bus kurulur ve `Master` üzerinde `-1.0 dB` `AudioEffectHardLimiter` güvenlik ağı bulunur. `autoload/ses.gd` tüm sesleri doğru bus'lara yönlendirir, geçici kısılmaları (`MusicDuck`) oyuncu ses düzeyinden ayırır ve tekrarlı kalkan/UI seslerinde `AudioStreamRandomizer` kullanır. Yeni sesler önce `build/ses_deneme/paket1_ui_kalkan_seri.html` ile canlı dinlenip onaylanır, ardından Python üreticileriyle `.ogg` olarak yazılır.

**Tech Stack:** Godot 4.7.2 (GDScript 2.0, `AudioServer`, `AudioEffectHardLimiter`, `AudioStreamRandomizer`), Python 3 (`numpy`, `scipy`, `soundfile`), Web Audio API (HTML önizleme).

**Spec:** `docs/superpowers/specs/2026-12-15-ses-mimarisi-ve-tasarimi-design.md`

---

## Global Constraints

- Motor: Godot 4.7.2 (`GL Compatibility`), yalnızca GDScript 2.0 statik tipleme, Türkçe değişken/fonksiyon adları ve yorumlar.
- Tüm metinler `tr()` ile `ceviri/metinler.csv`'den gelir (`keys,en,tr`, LF + UTF-8); `.csv` veya `.ogg` değişikliğinden sonra `<godot> --headless --path . --import` çalıştırılır.
- Commit/push yalnızca kullanıcı açıkça isteyince yapılır (plan adımlarında otomatik commit yok).
- Testler: `<godot> --headless --path . --script res://testler/calistir.gd` → `TUMU GECTI`; duman testleri `duman_oyun.gd` ve `duman_durum.gd` `SCRIPT ERROR` olmadan geçer.
- Bus doğrulaması: `<godot> --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd` temiz geçer.
- Tonal birlik: Doğal La minör (`A, B, C, D, E, F, G`) ve `KALKAN_MOTIFI = [64, 69, 71, 72]`.

## Review Focus

1. **Sıfır ses düzeyinde `-inf dB` / NaN koruması:** `muzik_duzeyi = 0.0` veya `efekt_duzeyi = 0.0` verildiğinde `linear_to_db(0.0)` çağrılmamalı, ilgili bus `set_bus_mute(idx, true)` ile sessize alınmalı; tekrar `> 0.0` yapılınca mute kalkmalıdır. (Task 1 testi ile sabitlenir.)
2. **Eski `ayarlar.cfg` göçü:** Eski kayıtta `muzik_duzeyi`/`efekt_duzeyi` yokken `ses_duzeyi = 0.6` ve `arka_tini = false` ise yeni yüklemede `muzik_duzeyi == 0.0` ve `efekt_duzeyi == 0.6` olmalıdır. (Task 2 testi ile sabitlenir.)
3. **Ducking oyuncu kaydırıcısını ezmemeli:** `kil_payi()` veya `seri_kirildi()` sonrası `MusicDuck` geri açıldığında `Music` bus'ının hacmi oyuncunun seçtiği `muzik_duzeyi` değerinde kalmalıdır. (Task 1 testi ile sabitlenir.)
4. **Menü demosunda kalkan sesi suskunluğu:** Ana menüdeki demo kalkan döndürdüğünde `kalkan_hareket` çalmamalı; yalnızca oyuncu aktif koşuda/bölümde yön değiştirdiğinde çalmalıdır. (Task 5 testi ile sabitlenir.)
5. **Aynı yöne tekrar kaydırma ve kalkan `max_polyphony`:** Kalkan zaten `YUKARI` bakarken `YUKARI` girdisi geldiğinde ses tekrar çalmamalı; hızlı ardışık yön değişimlerinde ses kesilmeden üst üste binebilmelidir (`max_polyphony = 4`). (Task 5 testi ile sabitlenir.)

---

## File Structure

- Modify: `default_bus_layout.tres` — 5 bus (`Master`, `MusicDuck`, `Music`, `SFX`, `UI`) + `Master` üzerinde `AudioEffectHardLimiter (-1.0 dB)`.
- Modify: `autoload/ses.gd` — Bus yönlendirmeleri, `muzik_duzeyi` / `efekt_duzeyi`, `MusicDuck` kısılma yöneticisi, `ui_cal()`, `kalkan_hareket()`, `kalkan_onizle()`, `AudioStreamRandomizer` kurulumu.
- Modify: `autoload/kayit.gd` — `muzik_duzeyi`, `efekt_duzeyi` kalıcılığı ve eski `ses_duzeyi` / `arka_tini` göçü.
- Modify: `arayuz/ayarlar_ekrani.gd` — Ayrı Müzik ve Efekt kaydırıcıları + ana Ses Açık/Kapalı düğmesi + toggle/kaydırıcı UI sesleri.
- Modify: `ceviri/metinler.csv` — `MUZIK_DUZEYI`, `EFEKT_DUZEYI` (TR + EN).
- Create: `build/ses_deneme/paket1_ui_kalkan_seri.html` — Paket 1 tarayıcı dinleme ve WAV önizleme atölyesi.
- Create: `araclar/ui_ve_kalkan_sesleri.py` — `sesler/arayuz/*.ogg` (9 UI sesi) ve `sesler/kalkan/*_1..3.ogg` (varsayılan + 5 nadir kalkan × 3 varyasyon) sentez üreticisi.
- Modify: `araclar/katman_sesleri.py` — 0 ms darbeli `kil_payi`, doğal La minör `seri_basamak_1..5`, cilalanmış `katman_1..3` ve `kirilma`.
- Modify: `arayuz/arayuz_stil.gd`, `arayuz/skinler_ekrani.gd`, `arayuz/bolumler_ekrani.gd`, `scriptler/oyun.gd` — Yeni UI ses kancaları ve kalkan hareket/önizleme bağlantıları.
- Modify: `testler/test_ses.gd`, `testler/test_kayit.gd` — Yeni bus, göç, ducking, UI ve kalkan testleri.

---

### Task 1: Godot 4.7 Bus Düzeni ve `Ses` Bus Altyapısı

**Files:**
- Modify: `default_bus_layout.tres`
- Modify: `autoload/ses.gd`
- Test: `testler/test_ses.gd`

**Interfaces:**
- Consumes: `AudioServer`, `AudioEffectHardLimiter`
- Produces in `autoload/ses.gd`:
  - `var muzik_duzeyi: float = 1.0`
  - `var efekt_duzeyi: float = 1.0`
  - `func muzik_duzeyi_ayarla(yeni: float) -> void`
  - `func efekt_duzeyi_ayarla(yeni: float) -> void`
  - `func bus_duzeyi_uygula(bus_adi: StringName, deger01: float) -> void`
  - `const BUS_MUSIC: StringName = &"Music"`
  - `const BUS_MUSIC_DUCK: StringName = &"MusicDuck"`
  - `const BUS_SFX: StringName = &"SFX"`
  - `const BUS_UI: StringName = &"UI"`

- [ ] **Step 1: `testler/test_ses.gd` içine başarısız olacak bus, sıfır-mute ve `MusicDuck` testlerini yaz**

```gdscript
func test_bus_duzeni_ve_sifir_mute() -> void:
	for ad in [&"Master", &"MusicDuck", &"Music", &"SFX", &"UI"]:
		dogrula(AudioServer.get_bus_index(ad) != -1, "Bus eksik: %s" % ad)
	var ses = _agacta_ses()
	ses.muzik_duzeyi_ayarla(0.0)
	dogrula(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "0.0 düzeyde Music mute olmalı")
	ses.muzik_duzeyi_ayarla(0.5)
	dogrula(not AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "0.5 düzeyde mute kalkmalı")
	var beklenen_db := linear_to_db(0.25)
	dogrula(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music")) - beklenen_db) < 0.1, "karesel dB dönüşümü")
	ses.free()

func test_ducking_muzik_kaydiricisini_ezmez() -> void:
	var ses = _agacta_ses()
	ses.muzik_duzeyi_ayarla(0.6)
	var onceki_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music"))
	ses.kil_payi()
	var sonraki_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music"))
	dogrula(absf(onceki_db - sonraki_db) < 0.01, "Ducking Music bus'ını değil MusicDuck bus'ını değiştirmeli")
	ses.free()
```

- [ ] **Step 2: Testi çalıştır ve kaldığını gör**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_ses`
Expected: FAIL (`MusicDuck` / `Music` / `SFX` / `UI` bus'ları eksik ve `muzik_duzeyi_ayarla` tanımsız).

- [ ] **Step 3: `default_bus_layout.tres` dosyasını 5 bus + `Master` üzerinde `AudioEffectHardLimiter (-1.0 dB)` ile güncelle**

Bus sıralaması ve send yönlendirmeleri:
- `bus/0` = `Master` (effect 0: `AudioEffectHardLimiter`, `ceiling_db = -1.0`, eski `AudioEffectCompressor` kaldırılır)
- `bus/1` = `MusicDuck` (`send = &"Master"`)
- `bus/2` = `Music` (`send = &"MusicDuck"`)
- `bus/3` = `SFX` (`send = &"Master"`)
- `bus/4` = `UI` (`send = &"Master"`)

- [ ] **Step 4: `autoload/ses.gd` içinde bus yönlendirmelerini, `muzik_duzeyi_ayarla`, `efekt_duzeyi_ayarla` ve `MusicDuck` kısılmasını uygula**

- `_notalar` havuzundaki oynatıcılar `bus = BUS_SFX`, `_pad` ve `_kaybetme` oynatıcıları `bus = BUS_MUSIC`.
- `duzey_ayarla(yeni)` geriye dönük uyumluluk için her iki düzeyi birden güncelleyebilir; `acik_ayarla(false)` `Master` bus'ını mute eder (`AudioServer.set_bus_mute(0, not acik)`).
- `_pad_kis(db, sure)` ve `_seviye_uygula()` menü/mağaza/kırılma/kıl payı kısılmalarını `BUS_MUSIC_DUCK` üzerinden yönetir (`_pad_sesi_guncelle()` yalnızca çapraz geçiş zarfını ve mevcut çekirdek kazancını uygular; `duzey` çarpımı artık bus seviyesinden gelir).
- `BUS_SFX` ve `BUS_UI` düzeyleri `efekt_duzeyi_ayarla(yeni)` ile `bus_duzeyi_uygula()` üzerinden ayarlanır.

- [ ] **Step 5: `test_ses` ve `check_audio_buses.gd` doğrulamasını çalıştır**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_ses`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd`
Expected: `test_ses` PASS ve bus check 0 hata.

---

### Task 2: Kayıt Şeması (`kayit.gd`) ve Ayarlar Ekranı (`ayarlar_ekrani.gd`, `ceviri/metinler.csv`)

**Files:**
- Modify: `autoload/kayit.gd`
- Modify: `arayuz/ayarlar_ekrani.gd`
- Modify: `ceviri/metinler.csv`
- Test: `testler/test_kayit.gd`

**Interfaces:**
- Consumes: `Ses.muzik_duzeyi_ayarla(float)`, `Ses.efekt_duzeyi_ayarla(float)`, `Ses.acik_ayarla(bool)`
- Produces in `autoload/kayit.gd`:
  - `var muzik_duzeyi: float = 1.0`
  - `var efekt_duzeyi: float = 1.0`
- Produces in `arayuz/ayarlar_ekrani.gd`:
  - `var muzik_kaydirici: HSlider`
  - `var efekt_kaydirici: HSlider`

- [ ] **Step 1: `testler/test_kayit.gd` içine eski `ayarlar.cfg` → yeni `muzik_duzeyi`/`efekt_duzeyi` göç testini yaz**

```gdscript
func test_eski_ses_ayari_gocu() -> void:
	# Eski kayıtta ses_duzeyi=0.6, arka_tini=false, muzik_duzeyi/efekt_duzeyi yok.
	# Yükleme sonrası: muzik_duzeyi == 0.0, efekt_duzeyi == 0.6 olmalı.
```

- [ ] **Step 2: Testi çalıştır ve kaldığını gör**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_kayit`
Expected: FAIL (`muzik_duzeyi` / `efekt_duzeyi` yok).

- [ ] **Step 3: `autoload/kayit.gd` içine `muzik_duzeyi`, `efekt_duzeyi` ve eski kayıt göçünü ekle; `autoload/ses.gd` `_ready()` içinde bunları oku**

- `yukle()`: `ayarlar/muzik_duzeyi` varsa onu okur; yoksa `ses_duzeyi if arka_tini else 0.0`. `ayarlar/efekt_duzeyi` varsa onu okur; yoksa `ses_duzeyi`.
- `kaydet()`: `muzik_duzeyi` ve `efekt_duzeyi` değerlerini `ayarlar` bölümüne yazar.

- [ ] **Step 4: `ceviri/metinler.csv`'ye `MUZIK_DUZEYI` ve `EFEKT_DUZEYI` satırlarını ekle, `--import` çalıştır, `ayarlar_ekrani.gd`'yi iki kaydırıcıya güncelle**

- CSV satırları (LF, UTF-8):
  - `MUZIK_DUZEYI,Music,Müzik`
  - `EFEKT_DUZEYI,Effects,Efektler`
- `ayarlar_ekrani.gd`: `AYAR_SES` altında:
  1. `SES_EFEKTLERI` (Açık / Kapalı ana düğmesi → `Ses.acik_ayarla`)
  2. `MUZIK_DUZEYI` (`muzik_kaydirici`, 0..100, step 5 → `Ses.muzik_duzeyi_ayarla`)
  3. `EFEKT_DUZEYI` (`efekt_kaydirici`, 0..100, step 5 → `Ses.efekt_duzeyi_ayarla`)
- Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`

- [ ] **Step 5: `test_kayit`, `test_ceviri` ve `test_ses` testlerini çalıştır**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_kayit test_ceviri test_ses`
Expected: PASS.

---

### Task 3: Paket 1 HTML Dinleme Atölyesi (Tarayıcıda Canlı Onay)

**Files:**
- Create: `build/ses_deneme/paket1_ui_kalkan_seri.html`

**Interfaces:**
- Consumes: `ui-sound-design` skill şablon kuralları (`AudioContext` singleton, `0.001` üstel sönüm, WAV indirme).
- Produces: Tarayıcıda tek tıkla dinlenebilen ve parametreleri kesinleştirilen Paket 1 ses tarifleri.

- [ ] **Step 1: `build/ses_deneme/paket1_ui_kalkan_seri.html` sayfasını oluştur**

3 sekme/bölüm içerir:
1. **UI Ses Ailesi (9 ses):** `tik_ana`, `tik_ikincil`, `sekme`, `toggle_ac`, `toggle_kapa`, `kaydirici`, `onay_satin_al`, `hata_kilit`, `panel_gecis`.
2. **Kalkan Hareketi (Varsayılan + 5 nadir × 3 varyasyon):** `varsayilan`, `katana`, `simsek`, `alev`, `kristal`, `patron` — ayrıca "Hızlı Kaydırma Testi" butonu (saniyede 5 yön değişimi simüle eder, kulak yorgunluğu testi için).
3. **Kıl Payı & Seri (La minör):** 0 ms darbeli yeni `kil_payi`, La minör pentatonik `seri_basamak_1..5` (`A4, C5, D5, E5, G5`), `katman_1..3` ve temiz `kirilma`.

- [ ] **Step 2: Kullanıcıyla dinleme & rafine etme turu (DURAKLAMA NOKTASI)**

Kullanıcıya HTML dosyasının yolunu ver; tarayıcıda dinleyip beğenmediği sesler varsa `ui-sound-design` Vocabulary Bridge ile anında parametreleri düzelt. Tüm Paket 1 sesleri onaylanınca Task 4'e geç.

---

### Task 4: Paket 1 Python Sentez Üreticileri ve `.ogg` Üretimi

**Files:**
- Create: `araclar/ui_ve_kalkan_sesleri.py`
- Modify: `araclar/katman_sesleri.py`

**Interfaces:**
- Produces:
  - `sesler/arayuz/{tik_ana,tik_ikincil,sekme,toggle_ac,toggle_kapa,kaydirici,onay_satin_al,hata_kilit,panel_gecis}.ogg`
  - `sesler/kalkan/{varsayilan,katana,simsek,alev,kristal,patron}_{1,2,3}.ogg` (18 dosya)
  - Güncellenen `sesler/katman/{kil_payi,seri_basamak_1..5,katman_1..3,kirilma}.ogg`

- [ ] **Step 1: `araclar/ui_ve_kalkan_sesleri.py` betiğini Task 3'te onaylanan parametrelerle yaz**

- Tüm sesler 44.1 kHz, deterministik tohumlu (`zlib.crc32`), DC-offset temizlenmiş, çıkış tepesi `-1.0 dBTP` altında ve Spec §5.5 bağıl hedeflerine uygun kalibre edilmiş.
- `--denetle` bayrağı tüm 27 dosyanın varlığını, boş olmadığını ve tepe sınırını (`<= -1.0 dBFS`) doğrular.

- [ ] **Step 2: `araclar/katman_sesleri.py` içinde `kil_payi_uret`, `seri_basamak_uret`, `katman_uret`, `kirilma_uret` fonksiyonlarını güncelle**

- `kil_payi_uret`: 0 ms anlık darbe (85→40 Hz alt vuruş + C7/A6 metalik parry) + 0.45 sn parlak uzayan kuyruk (250 ms ters zil kaldırılır).
- `seri_basamak_uret`: Doğal La minör pentatonik basamaklar `[69, 72, 74, 76, 79]` (`A4, C5, D5, E5, G5`) — kromatik `+1 yarım ton` kayma yok.

- [ ] **Step 3: Üreticileri çalıştır, `--import` yap ve eski `.ogg`'lerin bozulmadığını doğrula**

Run: `python araclar/ui_ve_kalkan_sesleri.py`
Run: `python araclar/ui_ve_kalkan_sesleri.py --denetle`
Run: `python araclar/katman_sesleri.py`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`
Expected: Tüm yeni `.ogg` ve `.ogg.import` dosyaları oluşur; `--denetle` hatasız biter.

---

### Task 5: UI Ses Ailesi ve Kalkan Hareketi Oyun Bağlantıları + Tam Doğrulama

**Files:**
- Modify: `autoload/ses.gd`
- Modify: `arayuz/arayuz_stil.gd`
- Modify: `arayuz/ayarlar_ekrani.gd`
- Modify: `arayuz/skinler_ekrani.gd`
- Modify: `arayuz/bolumler_ekrani.gd`
- Modify: `scriptler/oyun.gd`
- Test: `testler/test_ses.gd`

**Interfaces:**
- Consumes: Task 1 (`BUS_UI`, `BUS_SFX`) ve Task 4 (`.ogg` dosyaları).
- Produces in `autoload/ses.gd`:
  - `const NADIR_KALKANLAR: Array[String] = ["katana", "simsek", "alev", "kristal", "patron"]`
  - `func ui_cal(ad: String) -> void`
  - `func kalkan_hareket(skin_adi: String = "") -> void`
  - `func kalkan_onizle(skin_adi: String) -> void`
  - `static func kalkan_ses_grubu(skin_adi: String) -> String`

- [ ] **Step 1: `testler/test_ses.gd` içine `ui_cal`, `kalkan_hareket`, `kalkan_ses_grubu` ve `UI` bus'ının `MENU_NOTA_DB`'den etkilenmemesi testlerini yaz**

```gdscript
func test_kalkan_ses_grubu_ve_hareket() -> void:
	var s = _ses_betigi()
	dogrula(s.kalkan_ses_grubu("katana") == "katana", "katana nadir ses grubu olmalı")
	dogrula(s.kalkan_ses_grubu("kalp") == "varsayilan", "kalp varsayılan kalkan sesini kullanmalı")
	var ses = _agacta_ses()
	var calinanlar := _dinle(ses)
	ses.kalkan_hareket("patron")
	dogrula(calinanlar == ["kalkan_patron"], "patron kalkan hareketi sinyal yaymalı")
	ses.free()

func test_ui_cal_menu_kisikligindan_etkilenmez() -> void:
	var ses = _agacta_ses()
	ses.menu_modu(true)
	var calinanlar := _dinle(ses)
	ses.ui_cal("tik_ana")
	dogrula(calinanlar == ["tik_ana"], "ui_cal UI sesini çalmalı")
	dogrula(ses.son_ui_db() >= -0.5, "UI sesi MENU_NOTA_DB ile kısılmamalı")
	ses.free()
```

- [ ] **Step 2: Testi çalıştır ve kaldığını gör**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_ses`
Expected: FAIL (`kalkan_ses_grubu` / `ui_cal` tanımsız).

- [ ] **Step 3: `autoload/ses.gd` içinde `_ui_oynatici` (`BUS_UI`, `max_polyphony = 4`) ve `_kalkan_oynatici` (`BUS_SFX`, `max_polyphony = 4`, grup başına önbellekli `AudioStreamRandomizer`) uygula**

- `kalkan_ses_grubu(skin_adi)`: `skin_adi in NADIR_KALKANLAR` ise `skin_adi`, değilse `"varsayilan"`.
- Her kalkan grubu için 3 dosya (`res://sesler/kalkan/<grup>_1..3.ogg`) bir `AudioStreamRandomizer` içine yüklenir (`random_pitch_semitones = 0.6`, `random_volume_offset_db = 1.2`).
- `kalkan_hareket` göreceli `-16.0 dB` ile çalar; `kalkan_onizle` mağazada net duyulsun diye `-6.0 dB` ile çalar.
- `ui_cal(ad)`: `res://sesler/arayuz/<ad>.ogg` dosyasını `BUS_UI` üzerinde çalar (`MENU_NOTA_DB` uygulanmaz); `topla_*` ve `cubuk_tiki` de `BUS_UI`'ye yönlendirilir.

- [ ] **Step 4: Oyun ve arayüz kancalarını bağla**

- `arayuz/arayuz_stil.gd`: `buton(dugme, boyut, ses_turu := "tik_ikincil")` (geriye dönük uyumlu; ana butonlar `tik_ana`, diğerleri `tik_ikincil` çalar).
- `arayuz/ayarlar_ekrani.gd`: Aç/kapa seçeneklerinde `toggle_ac` / `toggle_kapa`, kaydırıcı adımında `kaydirici`, açılışta `panel_gecis`.
- `arayuz/skinler_ekrani.gd`: Sekme değişiminde `sekme`, satın almada `onay_satin_al` (eski `hak` yerine), yetersiz bakiyede `hata_kilit`, Kalkanlar sekmesinde karta dokununca `Ses.kalkan_onizle(ad)`.
- `arayuz/bolumler_ekrani.gd`: Kilitli bölüme dokununca `hata_kilit`.
- `scriptler/oyun.gd`: Yalnızca oyuncu yön değiştirdiğinde (`kalkan.yon != yeni_yon` ve oyun/bölüm aktifken, menü demosu değilken) `Ses.kalkan_hareket(kalkan.skin)` çağrılır.

- [ ] **Step 5: Tüm testleri, bus kontrolünü ve duman testlerini çalıştır; `docs/PLAN.md` ilerlemesini güncelle**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/duman_oyun.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/duman_durum.gd`
Expected: `TUMU GECTI`, `DUMAN GECTI`, `DUMAN DURUM GECTI`, 0 `SCRIPT ERROR`, 0 bus hatası.

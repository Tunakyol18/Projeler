# TheShield Ses Yenileme — Paket 2 (7 Çekirdek Müziği & AudioStreamSynchronized) Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 7 çekirdeğin (`kalp`, `kristal`, `alev`, `reaktor`, `nova`, `hilal`, `inci`) arka plan müziklerini `kalp` referans alınarak kendi ritmik nabzı, bası ve armonik karakteri olan 4 dikey katmanlı (`AudioStreamSynchronized`) enstrümantal parçalara dönüştürmek ve aynı loudness standardına (`-24 → -20 LUFS`) kalibre etmek.

**Architecture:** Her çekirdeğin 4 hız kademesi (`sesler/cekirdek/<ad>/arka_1..4.ogg`) artık bağımsız tam miksler değil, 16.000 sn (120 BPM, 8 ölçü × 4/4, doğal La minör) uzunluğunda **tamamlayıcı 4 dikey katman (stem)** olarak üretilir. `autoload/ses.gd` bu 4 katmanı tek bir `AudioStreamSynchronized` içine yükler; hız kademesi değişince oynatıcı kesilmez, yalnızca ilgili katmanların hacmi (`set_sync_stream_volume`) 0.8 sn'de yumuşak açılıp kapanır. Çekirdek değişiminde iki `AudioStreamPlayer` arasında 1.0 sn çapraz geçiş yapılır.

**Tech Stack:** Godot 4.7.2 (`AudioStreamSynchronized`, `AudioStreamOggVorbis`), Python 3 (`numpy`, `scipy`, `soundfile`), Web Audio API (HTML canlı katman atölyesi).

**Spec:** `docs/superpowers/specs/2026-12-15-ses-mimarisi-ve-tasarimi-design.md` (§5.3, §5.5, §6 Paket 2)

---

## Global Constraints

- Motor: Godot 4.7.2 (`GL Compatibility`), GDScript 2.0 statik tipleme, Türkçe adlandırma.
- Tonal birlik: Doğal La minör (`A, B, C, D, E, F, G`; `G#` yok), 120 BPM, 16.000 sn (705.600 örnek) dikişsiz döngü; orta-üst bant (500 Hz–2.5 kHz) blok notalarına açık bırakılır.
- Yeni/değişen `.ogg` sonrası `<godot> --headless --path . --import` çalıştırılır.
- Commit/push yalnızca kullanıcı açıkça isteyince yapılır.
- Testler: `check_audio_buses.gd` (0 hata), `testler/calistir.gd` (`TUMU GECTI`), `duman_oyun.gd` (`DUMAN GECTI`), `duman_durum.gd` (`DUMAN DURUM GECTI`), 0 `SCRIPT ERROR`.

## Review Focus

1. **Aynı çekirdekte kademe değişiminde oynatıcı kesilmemeli:** `hiz_kademesi(2)` → `hiz_kademesi(4)` → `hiz_kademesi(1)` geçişlerinde `_pad_etkin` indeksi değişmemeli, aynı `AudioStreamSynchronized` üzerinden `set_sync_stream_volume` güncellenmelidir. (Task 1 testi ile sabitlenir.)
2. **Çekirdek değişiminde eski katman sızıntısı olmamalı:** `kristal` Kademe 3'teyken `alev` seçilince yeni `AudioStreamSynchronized` Kademe 3 katmanlarıyla (0, 1, 2 açık; 3 kapalı `-80 dB`) başlamalı ve eski oynatıcı çapraz geçişle durmalıdır. (Task 1 testi ile sabitlenir.)
3. **Toplamsal katmanlarda dikiş/tepe kırpması olmamalı:** 4 katman aynı anda `0.0 dB`'de toplandığında birleşik sinyalin tepesi `<= -1.0 dBTP` kalmalı, dikiş sıçraması `< 0.005` olmalı ve tüm 7 çekirdek birbirinden en fazla ±1.5 dB farklı algılanan seviyede olmalıdır. (Task 3 `--denetle` ile sabitlenir.)
4. **Blok notalarıyla frekans maskelemesi olmamalı:** HTML atölyesinde canlı "Blok Notası Çal" testiyle her çekirdeğin Kademe 4'ünde bile La minör blok melodisinin net duyulduğu doğrulanmalıdır. (Task 2'de dinlenerek doğrulanır.)
5. **Eski `kalp: +9 dB` yaması kalkınca seviye tutarlılığı:** `CEKIRDEK_ARKA_DUZELTME_DB` boşaldığında tüm çekirdekler `ARKA_KAZANC_DB` üzerinden eşit dengede çalmalıdır. (Task 1 & Task 3 ile sabitlenir.)

---

## File Structure

- Modify: `autoload/ses.gd` — `AudioStreamSynchronized` tabanlı dikey katmanlı çekirdek oynatıcısı (`_pad_sync_olustur`, `_pad_katmanlari_uygula`), `CEKIRDEK_ARKA_DUZELTME_DB` temizliği.
- Create: `build/ses_deneme/paket2_cekirdek_muzikleri.html` — 7 çekirdeğin canlı Kademe 1↔4 katman aç/kapa ve üstüne blok notası çalma önizleme atölyesi.
- Modify: `araclar/cekirdek_sesleri.py` — 7 çekirdek (`kalp`, `kristal`, `alev`, `reaktor`, `nova`, `hilal`, `inci`) × 4 tamamlayıcı dikey katman üreticisi + toplamsal loudness/dikiş `--denetle` kontrolü.
- Modify: `sesler/cekirdek/<ad>/arka_1..4.ogg` (7 × 4 = 28 dosya) — Yeni dikey katman `.ogg` dosyaları.
- Modify: `testler/test_ses.gd` — `AudioStreamSynchronized` katman geçiş testleri ve dengeli kazanç testi güncellemesi.
- Modify: `docs/PLAN.md` — Paket 2 ilerleme kaydı.

---

### Task 1: `Ses` içinde `AudioStreamSynchronized` Dikey Katman Motoru

**Files:**
- Modify: `autoload/ses.gd`
- Test: `testler/test_ses.gd`

**Interfaces:**
- Consumes: `AudioStreamSynchronized`, `AudioStreamOggVorbis`, `BUS_MUSIC`
- Produces in `autoload/ses.gd`:
  - `const KATMAN_GECIS: float = 0.8`
  - `const CEKIRDEK_BPM: float = 120.0`
  - `func pad_sync_akisi() -> AudioStreamSynchronized`

- [ ] **Step 1: `testler/test_ses.gd` içine başarısız olacak `AudioStreamSynchronized` katman geçiş testini yaz**

```gdscript
func test_pad_synchronized_katman_gecisi() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("pad_sync_akisi"):
		dogrula(false, "Ses.pad_sync_akisi() yok")
		ses.free()
		return
	ses.kosu_basladi(1)
	var sync: AudioStreamSynchronized = ses.pad_sync_akisi()
	dogrula(sync != null and sync.stream_count == 4, "AudioStreamSynchronized 4 katmanlı olmalı")
	var ilk_etkin: int = ses._pad_etkin
	dogrula(sync.get_sync_stream_volume(0) > -1.0 and sync.get_sync_stream_volume(1) <= -60.0,
		"Kademe 1'de yalnızca 0. katman açık olmalı")
	ses.hiz_kademesi(3)
	dogrula(ses._pad_etkin == ilk_etkin, "Aynı çekirdekte kademe değişimi oynatıcıyı değiştirmemeli")
	dogrula(sync.get_sync_stream_volume(2) > -1.0 and sync.get_sync_stream_volume(3) <= -60.0,
		"Kademe 3'te 0..2 katmanları açık, 3 kapalı olmalı")
	ses.free()
```

- [ ] **Step 2: Testi çalıştır ve kaldığını gör**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_ses`
Expected: FAIL (`Ses.pad_sync_akisi() yok`).

- [ ] **Step 3: `autoload/ses.gd` içinde `AudioStreamSynchronized` motorunu uygula**

- `_pad_sync_olustur(cekirdek_adi: String) -> AudioStreamSynchronized`: `arka_1..4.ogg` dosyalarını yükler (`loop = true`, `bpm = 120.0`, `bar_beats = 4`), `AudioStreamSynchronized` içine `stream_count = 4` ile yerleştirir ve önbellekler.
- `pad_baslat()`:
  - Aynı çekirdekte zaten etkin bir `AudioStreamSynchronized` çalıyorsa (`_pad_cekirdek[_pad_etkin] == cekirdek` ve `pad_dosyasi != ""`): oynatıcıyı değiştirmeden `_pad_katmanlari_uygula(_pad_etkin, kademe, KATMAN_GECIS)` çağırır, `_pad_dosya = cekirdek_arka_yolu(cekirdek, kademe)` günceller ve `calindi.emit("%s_arka_%d" % [cekirdek, kademe])` yayar.
  - Farklı çekirdekse veya durmuşsa: diğer `_pad` oynatıcısına çapraz geçiş yapar, hedef kademeye göre başlangıç katman hacimlerini ayarlar (`0..kademe-1` → `0.0 dB`, diğerleri → `SESSIZ_DB`).
- `CEKIRDEK_ARKA_DUZELTME_DB = {}` yapılır (tüm çekirdekler Python'da eşit loudness'a kalibre edilecek); `test_arka_kazanc_uygulanir` içindeki eski `kalp +9 dB` kontrolü eşit kazanç kontrolüne güncellenir.

- [ ] **Step 4: `test_ses` ve `check_audio_buses.gd` doğrulamasını çalıştır**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd -- test_ses`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd`
Expected: `test_ses` PASS, bus check 0 hata.

---

### Task 2: Paket 2 HTML Dinleme Atölyesi (7 Çekirdek Canlı Katman & Blok Testi)

**Files:**
- Create: `build/ses_deneme/paket2_cekirdek_muzikleri.html`

**Interfaces:**
- Produces: 7 çekirdeğin (`kalp`, `kristal`, `alev`, `reaktor`, `nova`, `hilal`, `inci`) 120 BPM, doğal La minör, 4 dikey katmanlı canlı Web Audio önizlemesi.

- [ ] **Step 1: `build/ses_deneme/paket2_cekirdek_muzikleri.html` sayfasını oluştur**

- 7 çekirdek seçici kartı (her birinin müzikal kimliği ve akor dizisi yazar).
- Canlı **Kademe 1 / 2 / 3 / 4** düğmeleri (4 katmanı sıfır kaymayla açıp kapatır).
- **Blok Notası Çal (Boşluk Tuşu / Buton):** Çekirdek müziği çalarken üzerine sırayla TheShield'in La minör blok melodisini (`MELODI`) çalarak maskeleme/uyum kontrolü yapmayı sağlar.

- [ ] **Step 2: Kullanıcıyla dinleme & rafine etme turu (DURAKLAMA NOKTASI)**

Kullanıcıya HTML dosyasının doğrudan linkini ve yolunu ver; 7 çekirdeği dinleyip değiştirmek istediği parçaları rafine et. Onaylanınca Task 3'e geç.

---

### Task 3: 7 Çekirdek Python Dikey Katman Üreticisi (`araclar/cekirdek_sesleri.py`) ve `.ogg` Üretimi

**Files:**
- Modify: `araclar/cekirdek_sesleri.py`
- Modify: `sesler/cekirdek/{kalp,kristal,alev,reaktor,nova,hilal,inci}/arka_{1,2,3,4}.ogg`

**Interfaces:**
- Produces: 7 çekirdek × 4 tamamlayıcı dikey katman = 28 adet 16.000 sn (705.600 örnek, 44.1 kHz, 120 BPM) dikişsiz `.ogg` dosyası.

- [ ] **Step 1: `araclar/cekirdek_sesleri.py` içinde 7 çekirdeğin (artık `inci` dahil) 4 tamamlayıcı dikey katman üreticisini Task 2'de onaylanan tariflerle yaz**

- Her çekirdek için `cekirdek_katmanlari_uret(cekirdek) -> list[np.ndarray]` 4 tamamlayıcı katmanı üretir:
  - Katman 1 (`arka_1.ogg`): Temel ritmik nabız + sıcak armoni tabanı.
  - Katman 2 (`arka_2.ogg`): Bas çizgisi + hafif perküsyon dokusu.
  - Katman 3 (`arka_3.ogg`): Tamamlayıcı ritim/arpej/armonik hareket (Katman 1 ile çakışmaz).
  - Katman 4 (`arka_4.ogg`): Üst enerji + parlak ritmik vurgu.
- Toplamsal kalibrasyon: Kademe 1 RMS/loudness hedefinden başlayıp `1+2`, `1+2+3`, `1+2+3+4` toplamları kontrollü yükselir (`-24 → -20 LUFS`, True Peak `<= -1.0 dBTP`); tüm 7 çekirdek aynı algılanan seviyede dengelenir.
- `python araclar/cekirdek_sesleri.py --denetle` tüm 28 dosyanın varlığını, uzunluğunu (`16.000 sn`), dikiş sıçramasını (`< 0.005`), birleşik tepe sınırını (`<= 0.89`) ve 7 çekirdek arası seviye tutarlılığını doğrular.

- [ ] **Step 2: 28 `.ogg` dosyasını üret, `--denetle` ile kontrol et ve Godot `--import` çalıştır**

Run: `python araclar/cekirdek_sesleri.py`
Run: `python araclar/cekirdek_sesleri.py --denetle`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`
Expected: `DENETIM GECTI (28 dosya)` ve tüm `.ogg` dosyaları hatasız import edilir.

---

### Task 4: Tam Doğrulama ve `docs/PLAN.md` Güncellemesi

**Files:**
- Modify: `docs/PLAN.md`

- [ ] **Step 1: Tüm doğrulama komutlarını çalıştır**

Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/calistir.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/duman_oyun.gd`
Run: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://testler/duman_durum.gd`
Expected: `unknown bus references: 0`, `TUMU GECTI`, `DUMAN GECTI`, `DUMAN DURUM GECTI`, 0 `SCRIPT ERROR`.

- [ ] **Step 2: `docs/PLAN.md` ilerleme bölümüne Paket 2 kaydını ekle**

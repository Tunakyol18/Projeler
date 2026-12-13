# Rush E Modu Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `rush-e` dalında, `rush_e_real.mid`'deki melodiye göre ok gelen, bloklanan her okun notasını çalan, tablette oynanan özel bir oyun modu.

**Architecture:** Python aracı MIDI'den `rush_e/harita.json` (ok olayları) ve ses dosyalarını (eşlik, hayalet melodi, perde başına piyano notası) önceden üretir. Oyunda `RushEAkisi` (bölüm akışıyla aynı arayüz: `ilerle(delta, t) -> Array`) olayları şarkının duyulan saatine göre yayar; `OkUretici` onu `baslat(akis)` ile alır (bölüm modunun yolu). Bloklanan ok, taşıdığı `nota` perdesini çalar.

**Tech Stack:** Godot 4.7 (GDScript, GL Compatibility), Python 3.12 (numpy, scipy, soundfile; MIDI için yalnızca standart kütüphane), adb.

**Spec:** `docs/superpowers/specs/2026-12-13-rush-e-modu-design.md`

## Global Constraints

- Dal `rush-e`. **Commit/push yok** (CLAUDE.md: yalnızca kullanıcı isterse); "doğrula" adımları `git status` ile biter.
- `rush_e/` klasörü ve `rush_e_real.mid` `.gitignore`'a girer; klasör APK'ya girer (Android ön ayarının `exclude_filter`'ı yalnızca `build/*, testler/*, araclar/*, docs/*`).
- Sabit piksel yok; renk yalnızca `Tema`'dan; ekrandaki her metin `tr()` ile (`ceviri/metinler.csv`, Türkçe + İngilizce), merkezdeki şekle "çekirdek" denir.
- Ayar sayıları tek yerde: `scriptler/rush_e.gd` (`class_name RushE`, yalnızca `const`). Adlar/yorumlar Türkçe.
- Görsel PNG ekleme yok. Çarpışma mevcut `Carpisma` ile (yeni fizik yok).
- Yeni `class_name` eklenince önce `Godot --headless --path . --import`. Hızlı döngüde yalnızca ilgili testler: `... calistir.gd -- test_rush_e_akisi`; tam koşu (`TUMU GECTI`) ve `duman_oyun.gd`/`duman_durum.gd` yalnızca son görevde.
- Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe` (aşağıda `<godot>`).
- Kaynak: 240 PPQ, ~136,5 sn. Melodi = parça 2 (kanal 1); bas = parça 1; eşlik = parça 1, 3–7 ve kısık 11; parça 8–10 (velocity ≤ 17) ve 12 atlanır.

## Review Focus

1. Tempo haritası: aynı tick'te birden çok tempo olayı, 2159 değişim → nota zamanı kayarsa ok melodiyle ayrışır (Task 1 testi: bilinen ilk notalar 0,0 / 4,0 / 6,0 sn).
2. Aynı anda gelen çok notalı vuruşlar (parça 2'de ortalama 5,8 nota/vuruş): tek ok çıkmalı, kalanlar hayalete gitmeli (Task 2).
3. Duraklat/devam: şarkı saati donmalı, oklar şarkıyla senkron kalmalı (Task 4–5).
4. Ölüm → müzik hemen susar; Tekrar baştan başlar; yarım kalan okların notası sonradan çalmaz (Task 6).
5. Rush E'de skor/rekor/görev sayaçları ana oyunu kirletmemeli (Task 6).

---

### Task 1: MIDI okuyucu ve tempo haritası

**Files:**
- Create: `araclar/rush_e_midi.py`, `araclar/test_rush_e_midi.py`

**Interfaces:**
- Produces: `oku(yol: str) -> tuple[list[list[Nota]], float]` — her parça için `Nota(baslangic_sn: float, bitis_sn: float, perde: int, velocity: int)` listesi (`NamedTuple`), ve toplam süre (sn). Parça indeksi dosyadaki sırayla (0 = tempo parçası, notasız).

- [ ] **Step 1:** `test_rush_e_midi.py` (unittest, `rush_e_real.mid` Projeler kökünde): `test_ilk_notalar_dogru_zamanda` — parça 2'nin ilk dört notası `(0.0, 4.0, 6.0, 8.0)` sn'de (±0,01), perde 64; `test_sure` — toplam süre 136,5 ±0,2; `test_tempo_ayni_tick_cakismasi` — her parçada `baslangic_sn` sıralı artıyor (azalmıyor).
- [ ] **Step 2:** Çalıştır: `python -I -m unittest araclar.test_rush_e_midi -v` → FAIL (modül yok).
- [ ] **Step 3:** `rush_e_midi.py` yaz: SMF format 1 ayrıştırma (running status, değişken uzunluk, 0x80/0x90 vel 0 = kapanış), tempo olaylarını tüm parçalardan tick'e göre birleştirip kümülatif sn tablosu (`bisect`) kur. Kanıt kodu: `scratchpad/midi.py` benzeri; aynı tick'te son tempo geçerli.
- [ ] **Step 4:** Testler geçsin → `OK`.

### Task 2: Ok seçimi, yön ve harita.json

**Files:**
- Create: `araclar/rush_e_harita.py`, `araclar/test_rush_e_harita.py`
- Modify: `scriptler/rush_e.gd` (create) — yalnızca sabitler (Task 4 kullanır; Python aynı değerleri `rush_e_harita.py` başında tekrarlar ve test ikisini karşılaştırır)

**Interfaces:**
- Consumes: `rush_e_midi.oku`.
- Produces: `harita_uret(izler, sure) -> dict` ve CLI `python araclar/rush_e_harita.py rush_e_real.mid rush_e/harita.json`. JSON: `{"sure": float, "on_bosluk": 2.0, "bolumler": [{"ad": "TEK", "den": 0.0}, {"ad": "CIFT", "den": 60.0}, {"ad": "FINAL", "den": 90.0}], "oklar": [{"zaman": float, "nota": int, "yon": int, "bolum": int}], "hayalet_notalari": [[bas, bit, perde, vel]]}`; `zaman` şarkı saniyesi (on_bosluk dahil değil; oyun ekler).
- `RushE` sabitleri (GDScript, yeni): `ON_BOSLUK := 2.0`, `VARIS_SURESI := 1.2` (okun kalbe uçuşu, sn), `EN_KISA_ARALIK: Array[float] = [0.30, 0.25, 0.20]` (bölüm sırasıyla), `KOMSU_BOSLUK := 0.22`, `TERS_BOSLUK := 0.35`, `BOLUM_BASLARI: Array[float] = [0.0, 60.0, 90.0]`, `SIFRA_SICRAMA := 12` (yarım ton), `ESLIK_PARCALAR` yok (Python'da).

- [ ] **Step 1:** Testler (sentetik `Nota` listeleriyle): `test_vuruktaki_en_ust_nota_ok_olur` (aynı başlangıçta 64/76/52 → ok perdesi 76, diğerleri `hayalet_notalari`'nda); `test_en_kisa_aralik_uygulanir` (0,1 sn arayla 10 nota → ardışık ok zamanları arası ≥ bölümün `EN_KISA_ARALIK`'ı); `test_yon_kurali` (aynı perde → aynı yön; yukarı → `(yon+1)%4`; aşağı → `(yon+3)%4`; |fark| ≥ 12 → `(yon+2)%4`); `test_yon_degisiminde_boslugu` (komşu yön için ≥ 0,22, ters için ≥ 0,35 sn, yoksa nota ok olmaz, hayalete düşer); `test_sabitler_gd_ile_ayni` (`rush_e.gd`'den regex ile okunan değerler Python'unkine eşit); `test_gercek_dosya` (gerçek MIDI: ok sayısı 150–900 aralığında, ilk ok zamanı 0,0, tüm `yon` ∈ 0..3, zamanlar sıralı).
- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** `harita_uret` yaz: yalnızca parça 2'nin perde 21–108 notaları aday (uç süpürmeler doğrudan hayalete); aynı başlangıç (±0,02 sn) kümesinden en üst perde aday; adaylar zamana göre taranır, kurallar sırasıyla (aralık → yön boşluğu) eler; elenenler ve kümenin diğer notaları `hayalet_notalari`. Başlangıç yönü 0.
- [ ] **Step 4:** Testler geçsin; `rush_e/harita.json` üret ve `.gitignore`'a `rush_e/` ile `rush_e_real.mid` ekle; `git status` bunları göstermemeli.

### Task 3: Ses üretimi (piyano sentezi → ogg)

**Files:**
- Create: `araclar/rush_e_ses.py`, `araclar/test_rush_e_ses.py`

**Interfaces:**
- Consumes: `rush_e_midi.oku`, `harita.json`.
- Produces (hepsi `rush_e/` altına, 44,1 kHz mono Vorbis): `nota_<midi>.ogg` (ok olan her perde için, ~2,5 sn sönümlü), `eslik.ogg` (parça 1, 3–7 ve parça 11 −12 dB; tam şarkı süresi + `ON_BOSLUK` başta sessizlik DEĞİL — oyun gecikmeyi kendi ekler), `hayalet.ogg` (`hayalet_notalari`, −14 dB). `piyano_notasi(perde: int, sure_sn: float, velocity: int) -> numpy.ndarray` ortak sentezleyici.

- [ ] **Step 1:** Testler: `test_piyano_notasi_uzunlugu_ve_tepe` (çıktı uzunluğu `sure·44100` ±1, tepe değeri 0,05–1,0); `test_perde_frekansi` (FFT tepe frekansı 69 → 440 Hz ±3); `test_cikti_dosyalari` (gerçek harita ile üretildikten sonra her ok perdesi için `nota_<midi>.ogg` var, `eslik.ogg` süresi 136,5 ±0,5 sn, dosya boyutları toplamı < 15 MB).
- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** `piyano_notasi`: toplamsal 6 harmonik (hafif uyumsuzluk), perdeye göre sönüm, 5 ms atak; yoğun bölümde kırpılmayı önlemek için karışımı sabit katsayı + `tanh` yumuşatma ile sınırla. `eslik`/`hayalet`: her notayı zamanına göre toplayan tek tampon (11. ve 12. parçadaki binlerce notada notaları 2 sn'den uzun sentezleme; ses sentezini perde+velocity önbelleğiyle hızlandır).
- [ ] **Step 4:** Testler geçsin. Çalıştır: `python araclar/rush_e_ses.py` → `rush_e/` dolu. Not: üretici ilk ve son 10 sn'yi kulaktan dinleme için `rush_e/dinle.wav` olarak da yazar; kullanıcıya dinlettir ve tınıyı onaylat (kararı kullanıcı verir).

### Task 4: RushEAkisi (oyun içi akış)

**Files:**
- Create: `scriptler/rush_e.gd`'ye ek yok; `scriptler/rush_e_akisi.gd` (`class_name RushEAkisi extends RefCounted`), `testler/test_rush_e_akisi.gd`

**Interfaces:**
- Consumes: `harita.json` (Task 2), `RushE` sabitleri, `SaldiriAkisi.UYARI_SURESI`.
- Produces:
  - `RushEAkisi.new(harita: Dictionary, saat: Callable, varis_getir: Callable)` — `saat() -> float` şarkı saniyesi (duyulan konum), `varis_getir() -> float` okun kalkana uçuş süresi.
  - `ilerle(delta: float, _t: float) -> Array` — OkUretici'nin anladığı olaylar: `{"tur":"uyari","yon":int,"sure":1.0,"nota":int}` (nota zamanı − `UYARI_SURESI` − `varis_getir()` ≤ saat olunca, bir kez), `{"tur":"kart","ad":String}` (bölüm sınırında: "TEK" / "CIFT" / "FINAL"), `{"tur":"zafer"}` (şarkı süresi dolduktan sonra yoldaki son ok bitince, `bitti = true`).
  - alanlar: `aktif_ad := ""`, `mavi_ok_acik := false`, `asama` YOK (oyun `"asama" in akis` kontrolü ile bu akışı atlar — Task 6 doğrular).
  - `func baslangic_sn() -> float` — şarkıdan önceki ön boşluk (`RushE.ON_BOSLUK`).

- [ ] **Step 1:** Testler (sahte saat ile): `test_ilk_ok_zamaninda` (saat = nota zamanı − 0,3 − 1,2 − 0,001 → olay yok; +0,002 → tam bir `uyari`, `nota` doğru); `test_geç_kalan_kare_olay_kaybetmez` (saat bir kerede 5 sn atlarsa aradaki tüm uyarılar sırayla döner, `sure` küçülmez ama olay sayısı doğru); `test_bolum_karti` (60. sn'ye varınca `kart` "CIFT" bir kez); `test_zafer_sonda` (saat > sure → `zafer` bir kez, ikinci çağrıda boş); `test_saat_donarsa_olay_yok` (aynı saatle tekrar çağrı → boş).
- [ ] **Step 2:** `<godot> --headless --path . --import`; `... calistir.gd -- test_rush_e_akisi` → FAIL.
- [ ] **Step 3:** Uygula: olay kuyruğu harita sırasıyla, `_sira` imleci; uyarı eşiği `zaman − UYARI_SURESI − varis_getir()`; saat Callable her `ilerle`'de bir kez okunur.
- [ ] **Step 4:** Test geçsin → `TUMU GECTI` (yalnızca bu dosya).

### Task 5: Ses çalar ve notayı okla taşıma

**Files:**
- Create: `scriptler/rush_e_calar.gd` (`class_name RushECalar extends Node`), `testler/test_rush_e_calar.gd`
- Modify: `scriptler/ok.gd` (alan `var nota := 0`), `scriptler/ok_uretici.gd` (`_uyarilar` sözlüğüne `"nota": olay.get("nota", 0)`, `_ok_olustur`'da `ok.nota` atanır), `scriptler/oyun.gd` (iki `Ses.blok()` çağrısı, ~satır 1391/1415 ve ana oyun blok yolu: `ok.nota > 0` ise `rush_calar.nota_cal(ok.nota)`, değilse eski çağrı)

**Interfaces:**
- Produces: `RushECalar`: `yukle() -> bool` (dosyalar yoksa false), `baslat(ac_sn: float)` (şarkı `ON_BOSLUK` sonra başlar), `saat() -> float` (şarkı saniyesi; `AudioServer.get_time_since_last_mix()` ve `get_output_latency()` ile düzeltilmiş, başlamadan önce negatif), `nota_cal(perde: int)`, `duraklat(b: bool)`, `durdur()`. Hayalet ve eşlik iki oynatıcı, notalar için 16'lık havuz (en eski kesilir). Ses düzeyi/Açık-Kapalı `Ses` ayarına uyar.

- [ ] **Step 1:** Testler: `test_saat_baslamadan_negatif_sonra_artar`; `test_duraklat_saati_dondurur`; `test_nota_cal_havuzu_asilmaz` (40 art arda çağrı → patlama yok); `test_eksik_dosyada_yukle_false`.
- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula; `saat()` oynatıcıların `get_playback_position()`'ından, `ON_BOSLUK` bitene kadar kendi zamanlayıcısından (`Time.get_ticks_usec`) türer.
- [ ] **Step 4:** Test geçsin; mevcut `test_ok*`/`test_ses` dosyaları da koşsun (`-- test_ok test_ses test_ok_uretici`): ok doğuşu bozulmadı.

### Task 6: Oyun akışı, menü, çeviri

**Files:**
- Modify: `scriptler/oyun.gd`, `arayuz/ana_menu.gd` (düğme + sinyal `rush_e_istendi`), `ceviri/metinler.csv` (+ derlenmiş `.translation`: Godot'u `--import` ile yeniden çalıştır), `testler/duman_durum.gd` (yeni senaryo)

**Interfaces:**
- Consumes: `RushEAkisi`, `RushECalar`.
- Produces: `oyun.gd`: `rush_e_baslat()`; `_rush_e_modu: bool`.

- [ ] **Step 1:** `duman_durum.gd`'ye senaryolar: `_rush_e_baslar_ve_ilk_ok_gelir` (menüden başlat, 2 sn + varış sonra sahnede ok var ve `ok.nota > 0`); `_rush_e_blokta_nota_calar` (bloklayınca `RushECalar.nota_cal` çağrılır, `Ses.blok` çağrılmaz); `_rush_e_olumde_muzik_susar_tekrar_basa_alir`; `_rush_e_duraklatta_saat_donar`; `_rush_e_sayaclari_kirletmez` (Kayit rekoru ve görev sayaçları işlem öncesi/sonrası aynı). Çalıştır → FAIL.
- [ ] **Step 2:** `rush_e_baslat()`: `bolumu_baslat` (oyun.gd ~430–462) gövdesini örnek al; `BolumAkisi` yerine `RushEAkisi` kur, `bolum_adi = "RUSH_E"` ile bölüm yolunu (rekor yazmama, eşyasız koşu) kullan; `grep -n "bolum_akisi\|bolum_adi" scriptler/oyun.gd arayuz/*.gd` çıkan her yeri `_rush_e_modu` ile koru (`BolumTablolari.tablo("RUSH_E")` çağrılmamalı; `hud.bolumde_goster` yerine HUD'da seviye çubuğu gizli). `uretici.varis_suresi = RushE.VARIS_SURESI`; `uretici.baslat(rush_akis)`; `RushECalar.baslat`. Ölümde `durdur()`, `_tekrar()` Rush E ise `rush_e_baslat()`; şarkı bitince `uretici.zafer` mevcut `_zafer()` yoluna girer (başarım artışı Rush E'de atlanır).
- [ ] **Step 3:** Ana menüye "Rush E" düğmesi (`tr("RUSH_E")`; `rush_e/harita.json` yoksa düğme gizli); csv'ye `RUSH_E`, `RUSH_E_TEK`, `RUSH_E_CIFT`, `RUSH_E_FINAL` (TR+EN); kart adları `saldiri_basladi` ile gösterilir (bölüm kartı mekanizması; yoksa HUD kartı mevcut `saldiri_basladi` bağlayıcısıyla çevrilir).
- [ ] **Step 4:** Duman testleri geçsin: `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`.

### Task 7: Tablete yükleme ve kapanış

**Files:**
- Modify: `docs/PLAN.md` ("İlerleme": Rush E modu bölümü, dal `rush-e`, özel, üretim adımları)

- [ ] **Step 1:** Tam test: `<godot> --headless --path . --script res://testler/calistir.gd` → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`.
- [ ] **Step 2:** `<godot> --headless --path . --import`; `<godot> --headless --path . --export-debug Android build/theshield-debug.apk` (rush_e/ dosyalarının APK'da olduğunu doğrula: `unzip -l build/theshield-debug.apk | grep rush_e`).
- [ ] **Step 3:** `adb install -r build/theshield-debug.apk` ve başlat (CLAUDE.md komutları); `adb exec-out screencap -p` ile menüde "Rush E" ve oyun içi ilk okun ekran görüntüsünü al, kullanıcıya göster; gecikme hissini (ok varışı ile nota) kullanıcının kulağına bırak, gerekirse `RushE.VARIS_SURESI`/ses gecikmesi telafisini ayarla.
- [ ] **Step 4:** `docs/PLAN.md` güncelle; `git status` göster (commit yok). Kullanıcıya nasıl test edeceğini yaz.

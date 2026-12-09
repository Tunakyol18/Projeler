# Ok ve Çekirdek Ses Kimliği Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build 308 arrow-skin block sounds (11 skins × 7 notes × 4 speed tiers) and 24 melodic core background loops (6 cores × 4 speed tiers) in Phase 1 with an interactive browser listening gate, then integrate them into Godot (`CekirdekCizim`, `Kayit`, `Ses`, `AyarlarEkrani`, `SkinlerEkrani`, `Oyun`) and remove 60 obsolete audio files in Phase 2 after user approval.

**Architecture:** Audio synthesis is modularized into `araclar/ok_sesleri.py` (11 arrow instruments) and `araclar/cekirdek_sesleri.py` (6 layered 16-second A-minor melodic loops) sharing DSP primitives from `araclar/ses_uret.py`. Phase 1 adds new assets and `build/ses_deneme/ok_ve_cekirdek_sesleri.html` without touching any existing Godot scripts, tests, or legacy `.ogg` files; Phase 2 wires Godot's `Ses` autoload to select block notes from `ok_skin` and background music + `stil` (`fiziksel`/`neon` for moments/endings) from `cekirdek`, switches the default core to `kristal`, removes `SES_STILI` from Settings, and deletes the 60 obsolete `.ogg` files.

**Tech Stack:** Python 3.12 (`numpy`, `scipy`, `soundfile`), HTML5/WebAudio preview page, Godot 4.7 (GDScript 2.0, strict static typing).

**Spec:** [2026-12-09-ok-ve-cekirdek-ses-kimligi-design.md](file:///c:/Users/tunak/Projeler/docs/superpowers/specs/2026-12-09-ok-ve-cekirdek-ses-kimligi-design.md)

## Global Constraints

- **Godot 4.7 & GDScript 2.0 strict static typing:** Every variable, parameter, and return type must be statically typed; zero Godot 3.x syntax (`AGENTS.md`, `.agents/rules/standartlar.md`).
- **Turkish identifiers & comments:** New variable/function names and comments in Turkish (Godot API untouched); all UI strings via `tr()` (`CLAUDE.md`).
- **No unrequested commits/pushes:** Do NOT run `git commit` or `git push` unless the user explicitly asks (`CLAUDE.md`).
- **Two-phase hard gate:** Phase 1 MUST NOT modify any `.gd`, `.csv`, `.tscn`, or existing legacy `.ogg` files. Phase 2 starts ONLY after the user listens to `build/ses_deneme/ok_ve_cekirdek_sesleri.html` and approves the audio set.
- **Zero harmonic dissonance:** All 6 core loops stay strictly in A natural minor (`A, B, C, D, E, F, G`; using `Em` or open fifth `E5`, never `E` major with `G#`), 120 BPM, 32 beats = `16.000s` (`705600` samples @ `44100 Hz`), seamless 3-turn reverb wrap.
- **Godot CLI path:** `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`

## Review Focus

1. **Arrow loudness & pitch parity across 11 new skins:** Heavy DSP (`glitch`, `karadelik`, `diken`) must remain clearly pitched at `midi_hz(m)` and within a balanced loudness band (`-26` to `-10 dBFS` RMS, peak `<= 0.96`) so swapping skins never shocks volume or breaks melody perception — pinned in Task 1 (`test_ok_sesleri_denge_ve_perde`).
2. **Core loop seam continuity, exact length & tier energy growth:** Every core `.ogg` must be exactly `705600` samples (`±1` Vorbis frame tolerance), loop jump `< 0.02`, zero `G#` notes in chord definitions, and `RMS(kademe 4) > RMS(kademe 1)` — pinned in Task 2 (`test_cekirdek_dongu_ve_armoni`).
3. **Legacy `ayarlar.cfg` migration:** Old configs with `skin="kalp"`, `acik_skinler=["kalp"]`, and obsolete `ayarlar/ses_stili="fiziksel"` must load cleanly without errors, keep `"kalp"` selected & unlocked, auto-unlock `"kristal"`, while fresh installs start on `"kristal"` with `"kalp"` locked — pinned in Task 4 (`test_eski_kayit_gocu_ve_kristal_varsayilan`).
4. **Shop preview restoration on cancel/Back/tab switch (including unaffordable skins):** Tapping a locked unaffordable core (`mavi_ok == 0`) must audition its music at `-4 dB` with demo hits muted, and closing `skinler_ekrani` or switching tabs must restore `Ses.cekirdek == Kayit.skin`, menu `-22 dB` level, and demo block audio — pinned in Task 5 (`test_magaza_onizleme_modu`) and Task 6 (`_skinler_ses_onizleme_ve_geri_donus`).
5. **Same-core tier sync vs. core-change reset & invalid inputs:** Changing `hiz_kademesi` keeps the same core's synced playback position, changing `cekirdek` resets to `0.0s`, `saldiri_degisti()` advances `muzik.akor_adi()` without restarting the core loop, and unknown skin names are safely ignored — pinned in Task 5 (`test_cekirdek_ve_ok_ses_yonetimi`).

---

## File Structure

### Phase 1 (Audio Synthesis & Listening Gate — Zero Godot Changes)
- **Create:** `araclar/ok_sesleri.py` — 11 arrow-skin 4-tier synthesizers + `OZEL_OKLAR` list + loudness calibration + `ok_notasi_uret(skin, midi, kademe)`.
- **Create:** `araclar/cekirdek_sesleri.py` — 6 core 4-tier 16-second A-minor melodic loop composers + `CEKIRDEK_TANIMLARI` + `cekirdek_dongusu_uret(cekirdek, kademe)`.
- **Create:** `araclar/test_ses_kimligi.py` — Python `unittest` suite verifying DSP invariants, pitch/loudness parity, zero-dissonance chords, seamless loop boundaries, and generated `.ogg` inventory.
- **Modify:** `araclar/ses_uret.py` — Add `--sadece-oklar`, `--sadece-cekirdek`, `--yeni-uret`, `--yeni-denetle` CLI flags calling the new modules (preserving existing `uret()` and `denetle()` untouched during Phase 1).
- **Create:** `build/ses_deneme/ok_ve_cekirdek_sesleri.html` — Interactive WebAudio listening page loading all 12 arrows × 4 tiers and 6 cores × 4 tiers with live synced tier switching and combined run auditioning.
- **Create (generated):** 308 files under `sesler/oklar/<skin>/nota_<midi>_<kademe>.ogg` and 24 files under `sesler/cekirdek/<cekirdek>/arka_<kademe>.ogg`.

### Phase 2 (Godot Integration, Tests & Legacy Cleanup — After User Audio Approval)
- **Modify:** `scriptler/cekirdek_cizim.gd` — `VARSAYILAN = "kristal"`, `SIRA` starts with `"kristal"`, `FIYATLAR["kristal"] = 0`, `FIYATLAR["kalp"] = 5`.
- **Modify:** `autoload/kayit.gd` — Category-specific defaults (`VARSAYILAN_CEKIRDEK`, `VARSAYILAN_KALKAN`, `VARSAYILAN_OK`), legacy config migration, remove `ses_stili`.
- **Modify:** `autoload/ses.gd` — Add `cekirdek`, `ok_skin`, `CEKIRDEK_STILLERI`, `cekirdek_stili()`, `cekirdek_sec()`, `ok_skin_sec()`, `ok_onizle()`, `magaza_modu()`, updated `blok()`, `pad_baslat()`, `saldiri_degisti()`, `ok_nota_yolu()`, `cekirdek_arka_yolu()`.
- **Modify:** `arayuz/ayarlar_ekrani.gd` & `ceviri/metinler.csv` — Remove `SES_STILI` row and unused translation keys.
- **Modify:** `arayuz/skinler_ekrani.gd` & `scriptler/oyun.gd` — Wire `Ses.cekirdek_sec`/`ok_skin_sec`, shop preview audio (`ok_onizle`, locked/unaffordable core audition, restore on close/tab switch), suppress demo `Ses.blok()` while shop is open.
- **Modify:** `testler/test_cekirdek.gd`, `testler/test_kayit.gd`, `testler/test_ses.gd`, `testler/test_ceviri.gd`, `testler/duman_durum.gd` — Update assertions and add new tests covering all Review Focus cases.
- **Delete:** 60 obsolete `.ogg` (+ `.ogg.import`) files: `sesler/fiziksel/pad_*.ogg`, `sesler/neon/pad_*.ogg`, `sesler/fiziksel/nota_*.ogg`.
- **Modify:** `araclar/ses_uret.py` — Switch default `uret()` and `denetle()` to final inventory (without the 60 deleted legacy files).

---

# PHASE 1: Sentez ve Tarayıcı Dinleme Kapısı

### Task 1: 11 Özel Ok Sesi Sentezleyicisi (`araclar/ok_sesleri.py`)

**Files:**
- Create: `araclar/ok_sesleri.py`
- Create: `araclar/test_ses_kimligi.py`

**Interfaces:**
- Consumes from `araclar/ses_uret.py`: `SR`, `MELODI`, `YANKI_SURESI`, `ANA_KAZANC`, `midi_hz(m)`, `Zarf`, `osilator(tur, f, n, detune=0.0)`, `suzgec(tur, x, f, q)`, `degisen_alcak_geciren(x, kesim, q)`, `Karisim`, `gurultu(sure)`, `tohumla(ad)`, `kirp(x)`.
- Produces in `araclar/ok_sesleri.py`:
  - `OZEL_OKLAR: list[str] = ["su", "sonik", "glitch", "karadelik", "gunes", "diken", "alev", "kristal", "reaktor", "nova", "hilal"]`
  - `OK_KADEMELERI: list[int] = [1, 2, 3, 4]`
  - `ok_notasi_uret(skin: str, midi: int, kademe: int = 1) -> np.ndarray` (already trimmed via `kirp`, peak-limited to `<= 0.94 / ANA_KAZANC` before `ANA_KAZANC` scaling, ready to multiply by `ANA_KAZANC` and write).

- [ ] **Step 1: Write failing unit tests for arrow synthesizers in `araclar/test_ses_kimligi.py`**

```python
import unittest
import numpy as np
from araclar import ok_sesleri, ses_uret


class TestOkSesleri(unittest.TestCase):
    def test_onbir_ozel_ok_tanimli(self):
        beklenen = [
            "su", "sonik", "glitch", "karadelik", "gunes", "diken",
            "alev", "kristal", "reaktor", "nova", "hilal",
        ]
        self.assertEqual(ok_sesleri.OZEL_OKLAR, beklenen)

    def test_ok_sesleri_denge_ve_perde(self):
        # Temsili notalar (en pes 57, orta 64, en tiz 69) ve kademe 1 & 4.
        for skin in ok_sesleri.OZEL_OKLAR:
            for kademe in (1, 4):
                x = ok_sesleri.ok_notasi_uret(skin, 64, kademe) * ses_uret.ANA_KAZANC
                sure = len(x) / ses_uret.SR
                tepe = float(np.abs(x).max())
                ilk_govde = x[: int(0.35 * ses_uret.SR)]
                rms_db = 20.0 * np.log10(max(float(np.sqrt(np.mean(ilk_govde ** 2))), 1e-9))
                self.assertTrue(0.7 <= sure <= 5.0, f"{skin} k{kademe} süre={sure:.2f}")
                self.assertLessEqual(tepe, 0.96, f"{skin} k{kademe} tepe={tepe:.3f}")
                self.assertTrue(-26.0 <= rms_db <= -9.0, f"{skin} k{kademe} rms={rms_db:.1f} dB")
                # Temel perde veya oktav katı (E4=329.63 Hz; 0.5x, 1x, 2x, 4x) spektrumda belirgin olmalı.
                f0 = ses_uret.midi_hz(64)
                n_fft = int(0.25 * ses_uret.SR)
                pencere = x[:n_fft] * np.hanning(n_fft)
                spek = np.abs(np.fft.rfft(pencere))
                frek = np.fft.rfftfreq(n_fft, 1.0 / ses_uret.SR)
                hedef_enerji = sum(
                    spek[(frek >= f0 * m * 0.94) & (frek <= f0 * m * 1.06)].max(initial=0.0)
                    for m in (0.5, 1.0, 2.0)
                )
                self.assertGreater(hedef_enerji, spek.max() * 0.45, f"{skin} k{kademe} perde zayıf")

    def test_ok_kademe_4_kademe_1den_guclu(self):
        for skin in ok_sesleri.OZEL_OKLAR:
            x1 = ok_sesleri.ok_notasi_uret(skin, 60, 1)[: int(0.35 * ses_uret.SR)]
            x4 = ok_sesleri.ok_notasi_uret(skin, 60, 4)[: int(0.35 * ses_uret.SR)]
            self.assertGreater(np.sqrt(np.mean(x4 ** 2)), np.sqrt(np.mean(x1 ** 2)) * 1.03, f"{skin} k4>k1 değil")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python -m unittest araclar.test_ses_kimligi.TestOkSesleri -v`
Expected: FAIL (`ModuleNotFoundError: No module named 'araclar.ok_sesleri'`).

- [ ] **Step 3: Implement `araclar/ok_sesleri.py` with all 11 distinct 4-tier synthesizers**

Define `OZEL_OKLAR`, `OK_KADEMELERI = [1, 2, 3, 4]`, shared helpers (pitch-bent sine, bit-crusher/sample-hold, Karplus-Strong plucked string, soft-clip saturation, FM oscillator, RMS calibration + peak guard `<= 0.94 / ANA_KAZANC`), and 11 distinct synthesizers matching Spec §4.4:
1. `_su(k, midi, kademe)`: upward micro-pitch-chirp water-drop sine ("blup") + marimba/kalimba woody body + bandpass splash noise (tier 3 adds warm low body, tier 4 adds crisp droplet sparkle).
2. `_sonik(k, midi, kademe)`: pure resonant sonar ping + amplitude/phase-modulated pulsing ring + concentric harmonic shimmer.
3. `_glitch(k, midi, kademe)`: quantized/bit-crushed pulse/square chiptune wave + short micro-step arpeggio blip + digital sample-hold crackle.
4. `_karadelik(k, midi, kademe)`: octave-down sub-synth + sweeping resonant lowpass + short reverse-envelope vacuum swell into the core note.
5. `_gunes(k, midi, kademe)`: bright golden brass-pluck (detuned saw + warm 5th harmonic + swelling lowpass opening).
6. `_diken(k, midi, kademe)`: crisp Karplus-Strong / sharp metallic plucked string with fast dry decay and needle-sharp transient attack.
7. `_alev(k, midi, kademe)`: soft-clipped warm analog wave (`np.tanh`) + short highpass fire-crackle burst + warm ember decay.
8. `_kristal(k, midi, kademe)`: pure diamond/glass chime with clean harmonic ratios (`1, 2, 3, 4.02, 6.0`) + crisp glass tap + shimmering octave tail.
9. `_reaktor(k, midi, kademe)`: FM plasma strike (2:1 / 3:1 modulator index envelope) + short electric arc buzz.
10. `_nova(k, midi, kademe)`: cosmic starlight shimmer — radiant chordal octave/fifth sparkle + airy synth-bell bloom.
11. `_hilal(k, midi, kademe)`: velvety night harp / breathy flute-pluck — soft triangle/sine fundamental with gentle breath transient and serene tail.

Expose `ok_notasi_uret(skin: str, midi: int, kademe: int = 1) -> np.ndarray` which seeds deterministically via `tohumla(f"oklar/{skin}/nota_{midi}_{kademe}")`, mixes in `Karisim(1.7 + YANKI_SURESI)`, normalizes target loudness per tier (`1.0 → 1.07 → 1.14 → 1.22` scaling), trims via `kirp()`, and caps peak cleanly.

- [ ] **Step 4: Run tests to verify all 11 arrow synthesizers pass**

Run: `python -m unittest araclar.test_ses_kimligi.TestOkSesleri -v`
Expected: PASS (`OK`, 3 tests passed).

---

### Task 2: 6 Çekirdek Melodik Arka Plan Sentezleyicisi (`araclar/cekirdek_sesleri.py`)

**Files:**
- Create: `araclar/cekirdek_sesleri.py`
- Modify: `araclar/test_ses_kimligi.py`

**Interfaces:**
- Consumes from `araclar/ses_uret.py`: `SR`, `ANA_KAZANC`, `midi_hz(m)`, `Zarf`, `osilator`, `suzgec`, `degisen_alcak_geciren`, `Karisim`, `gurultu`, `tohumla`, `tikirti`.
- Produces in `araclar/cekirdek_sesleri.py`:
  - `CEKIRDEK_SIRASI: list[str] = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]`
  - `CEKIRDEK_KADEMELERI: list[int] = [1, 2, 3, 4]`
  - `CEKIRDEK_TEMPO: float = 120.0`
  - `CEKIRDEK_VURUS_SAYISI: int = 32` (`16.0s`, `705600` samples)
  - `CEKIRDEK_AKORLAR: dict[str, dict]` (strictly A natural minor: `Am`, `F`, `C`, `G`, `Dm`, `Em`, `E5` — zero `G#`!)
  - `CEKIRDEK_TANIMLARI: dict[str, dict]` (8-bar progression + rising/falling melodic motif per core)
  - `cekirdek_dongusu_uret(cekirdek: str, kademe: int = 1) -> np.ndarray`

- [ ] **Step 1: Add failing tests for core loops to `araclar/test_ses_kimligi.py`**

```python
class TestCekirdekSesleri(unittest.TestCase):
    def test_akorlar_ve_melodiler_dogal_la_minorde(self):
        from araclar import cekirdek_sesleri
        dogal_la_minor = {0, 2, 4, 5, 7, 9, 11}  # C, D, E, F, G, A, B (G#=8 yasak)
        for akor_ad, akor in cekirdek_sesleri.CEKIRDEK_AKORLAR.items():
            for m in [akor["kok"]] + list(akor["sesler"]):
                self.assertIn(m % 12, dogal_la_minor, f"{akor_ad} disonans nota: {m}")
        for ad, tanim in cekirdek_sesleri.CEKIRDEK_TANIMLARI.items():
            self.assertEqual(len(tanim["akorlar"]), 8, f"{ad} 8 ölçü olmalı")
            toplam_vurus = sum(uz for _m, uz in tanim["melodi"])
            self.assertAlmostEqual(toplam_vurus, 32.0, places=3, msg=f"{ad} toplam 32 vuruş olmalı")
            for m, _uz in tanim["melodi"]:
                if m is not None:
                    self.assertIn(m % 12, dogal_la_minor, f"{ad} melodisinde disonans nota: {m}")

    def test_cekirdek_dongu_ve_armoni(self):
        from araclar import cekirdek_sesleri
        beklenen_n = round(16.0 * ses_uret.SR)
        for cekirdek in cekirdek_sesleri.CEKIRDEK_SIRASI:
            rms_ler = []
            for kademe in (1, 4):
                x = cekirdek_sesleri.cekirdek_dongusu_uret(cekirdek, kademe) * ses_uret.ANA_KAZANC
                self.assertEqual(len(x), beklenen_n, f"{cekirdek} k{kademe} uzunluk hatalı")
                self.assertLessEqual(float(np.abs(x).max()), 0.96, f"{cekirdek} k{kademe} patlama")
                self.assertLess(abs(float(x[-1] - x[0])), 0.02, f"{cekirdek} k{kademe} dikiş sıçraması")
                rms_ler.append(float(np.sqrt(np.mean(x ** 2))))
            self.assertGreater(rms_ler[1], rms_ler[0] * 1.15, f"{cekirdek} k4>k1 enerji artışı yok")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python -m unittest araclar.test_ses_kimligi.TestCekirdekSesleri -v`
Expected: FAIL (`ModuleNotFoundError: No module named 'araclar.cekirdek_sesleri'`).

- [ ] **Step 3: Implement `araclar/cekirdek_sesleri.py`**

Implement the 6 core compositions strictly per Spec §4.3:
- `CEKIRDEK_AKORLAR`: `Am`, `F`, `C`, `G`, `Dm`, `Em`, `E5` (every MIDI pitch mod 12 in `{0, 2, 4, 5, 7, 9, 11}`).
- Each core in `CEKIRDEK_TANIMLARI` has an 8-bar progression (`akorlar`), an expressive 32-beat rising/falling melodic motif (`melodi`, allowing rests `None` so it breathes and never crowds arrow blocks), and its own timbre recipe:
  - `kristal`: `Am – F – C – G – Am – F – Dm – G`, glass pad + floating celesta/glass-bell motif; k2 soft bass pulse, k3 crystalline eighth arpeggio, k4 shimmering upper octave + crisp pulse.
  - `kalp`: `Am – F – C – G – F – C – Dm – Em`, warm analog saw pad + lub-dub heartbeat sub pulse + nostalgic rising/falling synthwave motif; k2–k4 open filter & rhythmic drive.
  - `alev`: `Am – G – F – E5 – Am – G – F – G`, warm organic pad + fiery leaping plucked/warm-lead motif; k2–k4 driving low bass & ember rhythmic pulse.
  - `reaktor`: `Am – Am – F – G – Am – C – Dm – E5`, controlled FM-saw plasma hum + disciplined cyber-synth step motif; k2–k4 industrial pulse & high-energy synth sequence.
  - `nova`: `Am – C – G – F – Am – C – G – Em`, wide cosmic shimmer pad + wide-interval soaring starlight motif; k2–k4 rolling celestial arpeggio wave.
  - `hilal`: `Am – Em – F – C – Dm – Am – G – Em`, serene nocturnal pad + gentle harp/flute wave motif; k2–k4 hypnotic soft pulse & delicate moonlight arpeggio.
- `cekirdek_dongusu_uret(cekirdek, kademe)`: renders 3 full 16.0s turns into `Karisim(48.0)` and slices `[n_tur : 2 * n_tur]` (`705600` samples) for zero-seam reverb tails; balances RMS so background music sits comfortably beneath arrow block melodies; guards peak `<= 0.94 / ANA_KAZANC`.

- [ ] **Step 4: Run tests to verify all 6 core composers pass**

Run: `python -m unittest araclar.test_ses_kimligi -v`
Expected: PASS (`OK`, all tests in `TestOkSesleri` and `TestCekirdekSesleri` pass).

---

### Task 3: Yeni Ses Üretimi, Doğrulama ve Tarayıcı Dinleme Sayfası (1. Aşama Onay Kapısı)

**Files:**
- Modify: `araclar/ses_uret.py` (add `--sadece-oklar`, `--sadece-cekirdek`, `--yeni-uret`, `--yeni-denetle` without changing existing `uret()`/`denetle()` yet)
- Create: `build/ses_deneme/ok_ve_cekirdek_sesleri.html`
- Generate: `sesler/oklar/<skin>/nota_<midi>_<kademe>.ogg` (308 files) and `sesler/cekirdek/<cekirdek>/arka_<kademe>.ogg` (24 files)

**Interfaces:**
- Consumes: `ok_sesleri.OZEL_OKLAR`, `ok_sesleri.OK_KADEMELERI`, `ok_sesleri.ok_notasi_uret`, `cekirdek_sesleri.CEKIRDEK_SIRASI`, `cekirdek_sesleri.CEKIRDEK_KADEMELERI`, `cekirdek_sesleri.cekirdek_dongusu_uret`.
- Produces:
  - `ses_uret.yeni_oklari_uret() -> int` (returns `308`)
  - `ses_uret.yeni_cekirdekleri_uret() -> int` (returns `24`)
  - `ses_uret.yeni_denetle() -> bool` (checks all 308 + 24 `.ogg` files on disk for existence, peak, duration/sample count, loop seam)
  - `build/ses_deneme/ok_ve_cekirdek_sesleri.html` (serves from project root via `python -m http.server`, fetches `../../sesler/...ogg` directly via WebAudio `decodeAudioData` for zero-latency playback & seamless synced core tier crossfades!).

- [ ] **Step 1: Add `yeni_oklari_uret()`, `yeni_cekirdekleri_uret()`, `yeni_denetle()` and CLI flags to `araclar/ses_uret.py`**

Keep existing `uret()` and `denetle()` completely intact during Phase 1. Add CLI dispatch in `__main__`:
- `--sadece-oklar`: runs `yeni_oklari_uret()`
- `--sadece-cekirdek`: runs `yeni_cekirdekleri_uret()`
- `--yeni-uret`: runs both (`308 + 24 = 332` files)
- `--yeni-denetle`: runs `yeni_denetle()` and exits `0`/`1`.

- [ ] **Step 2: Generate all 332 new `.ogg` files and verify with `--yeni-denetle`**

Run: `python araclar/ses_uret.py --yeni-uret`
Expected: `308 ok + 24 cekirdek = 332 yeni dosya`

Run: `python araclar/ses_uret.py --yeni-denetle`
Expected: `332 yeni dosya denetlendi` and `YENI DENETIM GECTI` (exit code 0).

- [ ] **Step 3: Verify existing Godot tests and legacy audio verification remain 100% untouched**

Run: `python araclar/ses_uret.py --denetle`
Expected: `DENETIM GECTI`

- [ ] **Step 4: Build interactive listening page `build/ses_deneme/ok_ve_cekirdek_sesleri.html`**

Match the dark neon aesthetic of `build/ses_deneme/bitis_ve_ok_adaylari.html` with WebAudio playback of the actual generated `.ogg` files (`../../sesler/cekirdek/<c>/arka_<k>.ogg`, `../../sesler/neon/nota_<m>[_<k>].ogg`, `../../sesler/oklar/<o>/nota_<m>_<k>.ogg`):
- **Top control bar:** Global speed tier selector (`Kademe 1` / `2` / `3` / `4`), master volume, Stop All button, and core-music volume slider (to check mix balance).
- **Section 1 — 6 Çekirdek Müziği:** 6 cards (`Ruh Kristali`, `Cam Kalp`, `Alev`, `Plazma Reaktörü`, `Süpernova`, `Gece Hilali`) with Play/Stop and live position-synced crossfade when changing Kademe `1→4`!
- **Section 2 — 12 Ok Sesi:** 12 cards (`Klasik / Neon`, `Su`, `Sonik`, `Glitch`, `Karadelik`, `Güneş`, `Diken`, `Alev`, `Kristal`, `Reaktör`, `Nova`, `Hilal`). Each card or action bar supports:
  - **Tek Nota** (plays next note in `[64, 62, 60, 67, 69]` on each click — mirrors Skinler shop UX!)
  - **16 Notalık Melodi** (plays full `MELODI` at steady 0.34s spacing)
  - **Hızlı Fırtına** (plays rapid 0.11s bursts to test muddiness)
  - **Seçili Çekirdek Üstünde Koşu** (plays active core loop + melody blocks together, ramping Kademe `1→2→3→4` live!)
- Include a clear banner if opened via `file://` explaining to launch via the local HTTP server (`http://localhost:8765/build/ses_deneme/ok_ve_cekirdek_sesleri.html`).

- [ ] **Step 5: Phase 1 HARD GATE — Hand over listening page to user for audio audition & tuning**

Start/provide the local preview URL, let the user audition all 12 arrows and 6 cores, apply any requested DSP tweaks to `ok_sesleri.py`/`cekirdek_sesleri.py` and re-run `--yeni-uret` + `--yeni-denetle`. **DO NOT START PHASE 2 UNTIL THE USER EXPLICITLY APPROVES THE SOUNDS.**

---

# PHASE 2: Godot Entegrasyonu, Testler ve Eski Dosyaların Temizliği
*(Yalnızca 1. Aşama dinleme onayından sonra uygulanır.)*

### Task 4: Çekirdek Varsayılanı (`kristal`) ve `Kayit` Göçü

**Files:**
- Modify: `scriptler/cekirdek_cizim.gd`
- Modify: `autoload/kayit.gd`
- Modify: `testler/test_cekirdek.gd`
- Modify: `testler/test_kayit.gd`

**Interfaces:**
- Produces in `scriptler/cekirdek_cizim.gd`:
  - `const VARSAYILAN: String = "kristal"`
  - `const SIRA: Array[String] = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]`
  - `const FIYATLAR: Dictionary = {"kristal": 0, "kalp": 5, "alev": 5, "reaktor": 6, "nova": 8, "hilal": 8}`
- Produces in `autoload/kayit.gd`:
  - `const VARSAYILAN_CEKIRDEK: String = "kristal"`
  - `const VARSAYILAN_KALKAN: String = "kalp"`
  - `const VARSAYILAN_OK: String = "kalp"`
  - `const SKINLER: Array[String] = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]`
  - `static func kategori_varsayilani(kategori: String) -> String`
  - Removes `ses_stili`, `VARSAYILAN_SES_STILI`, `SES_STILLERI`.

- [ ] **Step 1: Update & add failing tests in `testler/test_cekirdek.gd` and `testler/test_kayit.gd`**

In `testler/test_cekirdek.gd`:
- Update `test_skin_listesi_ve_gecerlilik`: expect `["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]` and `c.VARSAYILAN == "kristal"`.
- Update `test_kalkan_ve_ok_listeleri_ve_fiyatlari`: expect `cc.fiyat("kristal") == 0`, `cc.fiyat("kalp") == 5`, all other cores `> 0`; `kc.fiyat("kalp") == 0` and `oc.fiyat("kalp") == 0`.
- Update `test_kayit_skin_envanteri_ve_mavi_okla_satin_alma`: fresh `Kayit` starts with `skin == "kristal"`, `kalkan_skin == "kalp"`, `ok_skin == "kalp"`, `skin_acik("cekirdek", "kristal") == true`, `skin_acik("cekirdek", "kalp") == false`; buying `"kalp"` core costs 5 Mavi Ok.

In `testler/test_kayit.gd`:
- Update `test_ses_ayarlari_kaydedilir` & `test_bozuk_ses_ayarlari_varsayilana_doner`: remove `ses_stili` assertions.
- Add `test_eski_kayit_gocu_ve_kristal_varsayilan()`:
  - Writes a legacy `ConfigFile` with `ayarlar/skin = "kalp"`, `skinler/cekirdek = ["kalp"]`, `ayarlar/ses_stili = "fiziksel"`.
  - Loads it into a fresh `Kayit` instance and asserts: `skin == "kalp"`, `skin_acik("cekirdek", "kristal") == true`, `skin_acik("cekirdek", "kalp") == true`, no script errors.

- [ ] **Step 2: Run targeted Godot tests to confirm they fail**

Run: `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd -- test_cekirdek test_kayit`
Expected: FAIL on updated assertions.

- [ ] **Step 3: Implement changes in `scriptler/cekirdek_cizim.gd` and `autoload/kayit.gd`**

Update `CekirdekCizim` constants (`VARSAYILAN`, `SIRA`, `FIYATLAR`).
Update `Kayit`:
- Replace `VARSAYILAN_SKIN` with `VARSAYILAN_CEKIRDEK = "kristal"`, `VARSAYILAN_KALKAN = "kalp"`, `VARSAYILAN_OK = "kalp"`, and helper `kategori_varsayilani(kategori: String) -> String`.
- Update `_acik_liste_yukle(deger: Variant, gecerli: Array[String], varsayilan: String) -> Array[String]` so each category always includes its own default.
- Update `yukle()` and `kaydet()` to use per-category defaults and omit `ses_stili` (silently ignoring any legacy `ayarlar/ses_stili` key on load).

- [ ] **Step 4: Run targeted Godot tests to verify they pass**

Run: `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd -- test_cekirdek test_kayit`
Expected: `TUMU GECTI`.

---

### Task 5: `autoload/ses.gd` — Çekirdek ve Ok Ses Yönetimi

**Files:**
- Modify: `autoload/ses.gd`
- Modify: `testler/test_ses.gd`

**Interfaces:**
- Consumes: `CekirdekCizim.VARSAYILAN`, `CekirdekCizim.SIRA`, `OkCizim.VARSAYILAN`, `OkCizim.SIRA`, `Kayit.skin`, `Kayit.ok_skin`.
- Produces in `autoload/ses.gd`:
  - `const CEKIRDEK_STILLERI: Dictionary = {"kristal": "fiziksel", "hilal": "fiziksel", "alev": "fiziksel", "kalp": "neon", "reaktor": "neon", "nova": "neon"}`
  - `const MAGAZA_CEKIRDEK_DB: float = -4.0`
  - `const MAGAZA_OK_DB: float = -10.0`
  - `var cekirdek: String = CekirdekCizim.VARSAYILAN`
  - `var ok_skin: String = OkCizim.VARSAYILAN`
  - `var stil: String = "fiziksel"` (derived from `cekirdek`)
  - `static func cekirdek_stili(cekirdek_adi: String) -> String`
  - `static func cekirdek_arka_yolu(cekirdek_adi: String, kademe_: int) -> String` → `"res://sesler/cekirdek/%s/arka_%d.ogg"`
  - `static func ok_nota_yolu(skin_adi: String, midi: int, kademe_: int) -> String` → `"res://sesler/neon/%s.ogg"` for `"kalp"`, `"res://sesler/oklar/%s/nota_%d_%d.ogg"` for the 11 custom skins
  - `func cekirdek_sec(yeni: String) -> void`
  - `func ok_skin_sec(yeni: String) -> void`
  - `func ok_onizle(skin_adi: String, midi: int = 64, kademe_: int = 1) -> void`
  - `func magaza_modu(etkin: bool, sekme: String = "cekirdek") -> void`

- [ ] **Step 1: Update & add failing tests in `testler/test_ses.gd`**

Update existing tests (`test_blok_melodiyi_calar`, `test_saldiri_degisince_akor_ve_pad`, `test_kapaliyken_pad_sessiz_acilinca_doner`, `test_stil_secimi`, kademe tests) for the new paths (`arka_1`..`arka_4`, `kalp` → `sesler/neon/nota_*`, custom ok → `sesler/oklar/<skin>/nota_<midi>_<kademe>.ogg`) and add:
- `test_cekirdek_ve_ok_ses_yonetimi()`:
  - Checks `cekirdek_stili()` mapping for all 6 cores (`kristal/hilal/alev` → `fiziksel`; `kalp/reaktor/nova` → `neon`).
  - Checks `cekirdek_sec("ejderha")` and `ok_skin_sec("ejderha")` are ignored.
  - Checks `ok_skin_sec("su")` + `blok()` plays `res://sesler/oklar/su/nota_64_1.ogg`, and at `kademe = 3` plays `res://sesler/oklar/su/nota_62_3.ogg`.
  - Checks `ok_skin_sec("kalp")` + `blok()` plays `res://sesler/neon/nota_60_3.ogg`.
  - Checks `saldiri_degisti()` advances `muzik.akor_adi()` (so `an_cal("hak")` plays `hak_f`) without restarting the active core background loop.
  - Checks `cekirdek_sec("reaktor")` changes `stil` to `"neon"`, switches `_pad_dosya` to `res://sesler/cekirdek/reaktor/arka_1.ogg`.
- `test_ok_onizle_state_bozmaz()`:
  - With `ok_skin = "kalp"`, calling `ok_onizle("glitch", 67, 1)` emits `"ok_glitch_67_1"` (or plays `res://sesler/oklar/glitch/nota_67_1.ogg`), leaves `ses.ok_skin == "kalp"`, and plays at full non-menu volume (`son_nota_db() >= -0.1` when `duzey == 1.0` even in `menu_modu(true)`).
- `test_magaza_onizleme_modu()`:
  - In `menu_modu(true)`, `magaza_modu(true, "cekirdek")` sets `pad_seviyesi()` to `db_to_linear(MAGAZA_CEKIRDEK_DB)`; `magaza_modu(true, "ok")` sets `pad_seviyesi()` to `db_to_linear(MAGAZA_OK_DB)`; `magaza_modu(false)` restores `db_to_linear(MENU_PAD_DB)`.

- [ ] **Step 2: Run `test_ses` to confirm it fails**

Run: `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd -- test_ses`
Expected: FAIL.

- [ ] **Step 3: Implement the new `autoload/ses.gd` API and routing**

- Add `CEKIRDEK_STILLERI`, `MAGAZA_CEKIRDEK_DB`, `MAGAZA_OK_DB`, `cekirdek`, `ok_skin`, `_magaza_acik`, `_magaza_sekme`.
- In `_ready()`: load `acik`, `duzey`, `arka_tini`, `cekirdek = kayit.skin`, `ok_skin = kayit.ok_skin`, `stil = cekirdek_stili(cekirdek)`.
- Implement `cekirdek_stili()`, `cekirdek_arka_yolu()`, `ok_nota_yolu()`, `cekirdek_sec()`, `ok_skin_sec()`, `ok_onizle()`, `magaza_modu()`.
- Update `_cal_yol(yol: String, ad: String, temel_db: float)` helper used by `_cal()`, `blok()`, and `ok_onizle()`.
- Update `pad_baslat()`: loads `cekirdek_arka_yolu(cekirdek, kademe)`; detects same-core tier change (`_pad_dosya.begins_with("res://sesler/cekirdek/%s/" % cekirdek)`) to preserve `get_playback_position()`, otherwise starts at `0.0`; emits `calindi.emit("%s_arka_%d" % [cekirdek, kademe])`.
- Update `saldiri_degisti()`: calls `muzik.akor_ilerlet()` only (does NOT restart the core loop; if pad isn't playing yet and `_pad_istendi`, keeps current state).
- Update `menu_modu()` / `_hedef_pad_seviyesi()`: respects `_magaza_acik` when calculating target pad level.

- [ ] **Step 4: Run `test_ses` to verify it passes**

Run: `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd -- test_ses`
Expected: `TUMU GECTI`.

---

### Task 6: Ayarlar, Çeviri, Skinler Önizleme ve `oyun.gd` Entegrasyonu

**Files:**
- Modify: `arayuz/ayarlar_ekrani.gd`
- Modify: `ceviri/metinler.csv`
- Modify: `arayuz/skinler_ekrani.gd`
- Modify: `scriptler/oyun.gd`
- Modify: `testler/test_ceviri.gd`
- Modify: `testler/duman_durum.gd`

**Interfaces:**
- Consumes from Task 4 & Task 5: `Kayit.skin`, `Kayit.ok_skin`, `CekirdekCizim.VARSAYILAN`, `Ses.cekirdek_sec()`, `Ses.ok_skin_sec()`, `Ses.ok_onizle()`, `Ses.magaza_modu()`.
- Produces:
  - `ayarlar_ekrani.gd`: `SES_STILI` UI row and methods completely removed.
  - `skinler_ekrani.gd`: `_onizlenen_cekirdek: String`, `_ok_onizleme_indeks: int`, `const OK_ONIZLEME_NOTALARI: Array[int] = [64, 62, 60, 67, 69]`; audition works on unlocked, affordable-locked, AND unaffordable-locked arrows/cores; cleanly restores `Ses.cekirdek_sec(Kayit.skin)` and `Ses.magaza_modu(false)` on `gizle()` or tab switch.
  - `oyun.gd`: `_skinleri_uygula()` calls `Ses.cekirdek_sec(Kayit.skin)` and `Ses.ok_skin_sec(Kayit.ok_skin)`; demo loop suppresses `Ses.blok()` while `skinler_ekrani.visible` is true.

- [ ] **Step 1: Update `testler/test_ceviri.gd` and `testler/duman_durum.gd` with updated expectations & shop preview test**

- In `testler/test_ceviri.gd`: remove `"SES_STILI"`, `"SES_STILI_FIZIKSEL"`, `"SES_STILI_NEON"`.
- In `testler/duman_durum.gd`:
  - Remove the old `ses_stili_butonu` checks (lines ~577 and ~1030) and assert `not ekran.has_method("ses_stili_butonu")`.
  - Update the Skinler shop test (around line 1932) to start from `kristal` default core and buy `"kalp"` core (5 ok) instead of `"kristal"`.
  - Add `_skinler_ses_onizleme_ve_geri_donus()` testing: with `mavi_ok = 0` and `Kayit.skin = "kristal"`, opening `skinler_ekrani` boosts pad level to `MAGAZA_CEKIRDEK_DB`; tapping locked unaffordable `"nova"` sets `Ses.cekirdek == "nova"` without unlocking it; switching to `"ok"` tab restores `Ses.cekirdek == "kristal"` and sets pad level to `MAGAZA_OK_DB`; tapping locked unaffordable `"su"` triggers `Ses.son_dosya() == "res://sesler/oklar/su/nota_64_1.ogg"` while keeping `Ses.ok_skin == "kalp"`; closing `skinler_ekrani` restores `MENU_PAD_DB`.

- [ ] **Step 2: Implement updates in `arayuz/ayarlar_ekrani.gd` and `ceviri/metinler.csv`**

- Remove `_stil_butonlari`, `ses_stili_butonu()`, `SES_STILI` row creation/styling/selection, and `_ses_stili_sec()` from `ayarlar_ekrani.gd`.
- Remove `SES_STILI`, `SES_STILI_FIZIKSEL`, `SES_STILI_NEON` rows from `ceviri/metinler.csv`.

- [ ] **Step 3: Implement shop audio preview in `arayuz/skinler_ekrani.gd` and sync in `scriptler/oyun.gd`**

- In `arayuz/skinler_ekrani.gd`:
  - `goster()`: calls `Ses.magaza_modu(true, _sekme)`.
  - `gizle()`: resets `_onizlenen_cekirdek = ""`, restores `Ses.cekirdek_sec(Kayit.skin)`, calls `Ses.magaza_modu(false)`.
  - `sekme_sec(kategori)`: if leaving `"cekirdek"` while `_onizlenen_cekirdek != ""`, restores `Ses.cekirdek_sec(Kayit.skin)` and clears `_onizlenen_cekirdek`; calls `Ses.magaza_modu(true, _sekme)` if `visible`.
  - `_kart_tiklandi(ad)`:
    - If `_sekme == "ok"`: ALWAYS call `Ses.ok_onizle(ad, OK_ONIZLEME_NOTALARI[_ok_onizleme_indeks])` and advance `_ok_onizleme_indeks = (_ok_onizleme_indeks + 1) % OK_ONIZLEME_NOTALARI.size()` BEFORE checking `skin_acik` or `mavi_ok < bedel`.
    - If `_sekme == "cekirdek"` and `not Kayit.skin_acik("cekirdek", ad)`: set `_onizlenen_cekirdek = ad` and call `Ses.cekirdek_sec(ad)` BEFORE checking `mavi_ok < bedel` (so even unaffordable cores audition live; if affordable, normal 2-tap confirmation still proceeds).
    - If unlocked core selected: clear `_onizlenen_cekirdek` and let `skin_degisti` sync `Ses.cekirdek_sec(Kayit.skin)`.
- In `scriptler/oyun.gd`:
  - In `_skinleri_uygula()`: add `Ses.cekirdek_sec(Kayit.skin)` and `Ses.ok_skin_sec(Kayit.ok_skin)`.
  - In the menu demo hit branch (`durum == Durum.MENU`, around lines 1003–1010): only play `Ses.blok()` / `Ses.an_cal(ok.pingpong_ses)` when `skinler_ekrani == null or not skinler_ekrani.visible`.

- [ ] **Step 4: Run `test_ceviri`, `test_cekirdek`, `test_ses`, and `duman_durum` to verify**

Run:
`"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --import`
`"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd -- test_ceviri test_cekirdek test_kayit test_ses`
`"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/duman_durum.gd`
Expected: `TUMU GECTI` and `DUMAN DURUM GECTI`.

---

### Task 7: Eski 60 Ses Dosyasının Temizliği, Final `ses_uret.py` ve Tam Doğrulama

**Files:**
- Delete: `sesler/fiziksel/pad_*.ogg` (16 + `.import`), `sesler/neon/pad_*.ogg` (16 + `.import`), `sesler/fiziksel/nota_*.ogg` (28 + `.import`)
- Modify: `araclar/ses_uret.py` (update default `uret()` and `denetle()` to final inventory — no legacy pads or `fiziksel/nota_*`)
- Modify: `docs/PLAN.md` (append progress note per `CLAUDE.md`)

**Interfaces:**
- Produces: final `python araclar/ses_uret.py --denetle` verifying all `138` kept legacy files (`anlar`, `tekler`, `bitis_*`, `neon/nota_*`) + `308` custom arrow files + `24` core background files = `470` `.ogg` files cleanly.

- [ ] **Step 1: Remove the 60 obsolete `.ogg` and corresponding `.ogg.import` files**

Remove:
- `sesler/fiziksel/pad_*.ogg` and `sesler/fiziksel/pad_*.ogg.import`
- `sesler/neon/pad_*.ogg` and `sesler/neon/pad_*.ogg.import`
- `sesler/fiziksel/nota_*.ogg` and `sesler/fiziksel/nota_*.ogg.import`

Verify `sesler/neon/nota_*.ogg` (28 files) and all `anlar`/`tekler`/`bitis_*`/`kaybetme_dongusu` files in both `fiziksel/` and `neon/` remain intact.

- [ ] **Step 2: Update `araclar/ses_uret.py` default `uret()` and `denetle()` to the final inventory**

- `uret()` generates `neon/nota_*`, `anlar`/`tekler`/`bitis_*`/`kaybetme_dongusu` for both styles, plus `yeni_oklari_uret()` (308) and `yeni_cekirdekleri_uret()` (24) — no longer writes `pad_*`, `fiziksel/nota_*`, or the obsolete `pad_*`-dependent WAV preview helpers (`kosu`, `girdap_kosu`, `onizlemeler`).
- `denetle()` verifies all 470 `.ogg` files (and checks none of the 60 removed legacy files remain orphaned).

- [ ] **Step 3: Re-import Godot resources and run the FULL verification suite**

Run:
1. `python -m unittest araclar.test_ses_kimligi -v` → Expected: `OK`
2. `python araclar/ses_uret.py --denetle` → Expected: `470 dosya denetlendi` and `DENETIM GECTI`
3. `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --import`
4. `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --quit` → Expected: exit code 0, zero script errors
5. `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/calistir.gd` → Expected: `TUMU GECTI`
6. `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/duman_oyun.gd` → Expected: `DUMAN GECTI`
7. `"C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://testler/duman_durum.gd` → Expected: `DUMAN DURUM GECTI`

- [ ] **Step 4: Update `docs/PLAN.md` progress log and present testing instructions to the user**

Summarize all completed changes and clear manual verification steps (skinler shop audio preview, default `kristal` core, 12 arrows in-game, 4-tier core music escalation). Ask before committing/pushing.

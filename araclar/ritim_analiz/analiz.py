"""Şarkı dosyası → `analiz.json` (sürüm 3) üretir.

Kullanım:
    python analiz.py <şarkı> --yontem beat_this|allin1 [--cikti <yol>]

Vuruş/ölçü başı Beat This! veya All-In-One'dan; enerji her iki yöntemde de
librosa RMS ile; `beat_this` yönteminde bölümler öz-benzerlik + agglomerative
kümeleme ile bulunur (All-In-One kurulamadığında yedek yol).

Sürüm 2 (1b): bölümlere `kume`, şarkıya `vurgular` eklenir. Vurgular HPSS ile
ayrılan perkusif/harmonik sinyallerden onset strength + peak picking ile
bulunur ve vuruş ızgarasının ¼ alt bölümlerine oturtulur (§7.2.1).

Sürüm 3 (uzun notalar): şarkıya `uzunlar` eklenir — harmonik sinyalde süren ses
bölgeleri (vokal uzatması, synth tutması). Her bölgeye `egim` (-1/0/1) eklenir:
bölgenin ilk/son üçte birinin medyan perdesi (`librosa.pyin`, C2–C6) karşılaştırılır
(B: kıvrık tutma). Ayrıntı: `uzunlari_bul`, `perde_egimi`.
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np

import sema

KOK = Path(__file__).resolve().parents[2]
MODEL_DIZINI = KOK / "build" / "ritim" / "modeller"
BEAT_THIS_CKPT = MODEL_DIZINI / "beat_this_final0.ckpt"

ENERJI_ADIM = 0.1  # sn
ENERJI_YUZDELIK = (5.0, 95.0)  # kırpma/ölçekleme aralığı
BOLUM_SAYISI = (6, 12)  # hedef bölüm sayısı aralığı
BOLUM_SANIYE = 35.0  # kümeleme için kabaca her 35 sn'de bir bölüm
ASGARI_BOLUM_VURUS = 8  # bir bölüm en az bu kadar vuruş sürsün (~4 sn)
KAYMA_TOLERANSI = 0.02  # sn; bundan büyük başlangıç farkı düzeltilir
ASGARI_VURUS = 4  # bundan az vuruşta bölümleme denenmez

# Vurgular (sürüm 2): HPSS + onset strength + peak picking, sonra ¼ ızgaraya oturtma.
VURGU_HOP = 512                 # onset strength çerçeve adımı (örnek)
VURGU_KOMSULUK = 0.05           # sn; bir tepenin komşuluğu (peak_pick penceresi)
VURGU_OTURTMA = 0.04            # sn; ızgara noktasına bu kadar yakınsa oturtulur
VURGU_ESIK_ORANI = 0.3          # uyarlamalı eşik: onset zarfının medyanının bu katı
VURGU_YUZDELIK = 95.0           # tür içinde güç ölçekleme yüzdelik dilimi

# Uzun notalar (sürüm 3): HPSS'in harmonik sinyalinde süren ses bölgeleri.
UZUN_HOP = 512                  # çerçeve adımı (örnek)
UZUN_PENCERE = 2048             # RMS çerçeve uzunluğu (örnek)
UZUN_EN_KISA_VURUS = 2.0        # bölge en az bu kadar vuruş sürer
UZUN_ENERJI_ORANI = 0.5         # tepe harmonik enerjisinin bu oranında kalır
UZUN_YENI_VURGU_ORANI = 0.6     # bölgeyi bitiren yeni melodik vurgunun eşiği (başlangıca göre)
UZUN_OTURTMA = 0.04             # sn; `bas` ¼ ızgaraya bu kadar yakınsa oturtulur
UZUN_KOMSULUK = 0.05            # sn; melodik vurgu tepesinin komşuluğu (peak_pick)
UZUN_ESIK_ORANI = 0.3           # uyarlamalı eşik: harmonik onset zarfının medyanının katı
UZUN_GUC_YUZDELIK = 95.0        # güç 0..1 ölçekleme yüzdelik dilimi
UZUN_TABAN_ORANI = 0.15         # bölge başlatmak için en az enerji (şarkının %90'lık dilimi)
UZUN_TON_SABIR_VURUS = 1.0      # baskın ton bu kadar vuruş boyunca değişirse bölge biter
UZUN_ILK_PENCERE = 0.15         # sn; bölgenin tepe enerjisi bu pencerede aranır
UZUN_ASGARI_ARALIK = 0.15       # sn; bölge başladıktan sonra yeni vurgu için en az süre
UZUN_YENIDEN_ENERJI = 1.2       # yeni melodik vurgu sayılması için enerji artışı (bölge ortalamasına göre)
UZUN_CHROMA_FMIN = "C3"         # chroma alt sınırı: bas/davul değil melodi izlenir

# Uzun notanın perde eğimi (`egim`, sürüm 3 eki): bölgenin ilk/son üçte birinin medyan perdesi.
EGIM_FMIN = "C2"                # pyin alt sınırı
EGIM_FMAX = "C6"                # pyin üst sınırı
EGIM_EN_AZ_SESLI = 3            # her üçte birde en az bu kadar sesli kare
EGIM_ESIK = 1.0                 # yarım ses: bundan büyük fark eğim sayılır


# --------------------------------------------------------------------------- #
# Ses okuma ve zaman hizası
# --------------------------------------------------------------------------- #
def ses_oku(yol: str) -> tuple[np.ndarray, int]:
    """Modelle aynı yolu izleyerek mono ses okur.

    torchaudio 2.11 `load` için TorchCodec istiyor; Beat This! de aynı hatayı alıp
    soundfile'a düştüğü için burada doğrudan soundfile kullanıyoruz (aynı çözücü).
    """
    import soundfile as sf

    y, sr = sf.read(str(yol), dtype="float64", always_2d=True)
    return y.mean(axis=1), int(sr)


def ses_oku_librosa(yol: str) -> tuple[np.ndarray, int]:
    """Enerji ve süre için librosa ile mono ses okur (gerçek başlangıç)."""
    import librosa

    y, sr = librosa.load(str(yol), sr=None, mono=True)
    return np.asarray(y, dtype=np.float64), int(sr)


def kayma_hesapla(y_model: np.ndarray, sr: int, y_lib: np.ndarray, sr_lib: int) -> float:
    """İki kod çözücünün başlangıç kaymasını (sn) kestirir.

    Dönen değer > 0 ise model sinyali kitaplık sinyalinden bu kadar geç başlıyor;
    modelin verdiği zamanlardan bu kadar çıkarılmalıdır.
    """
    from scipy.signal import correlate

    hedef_sr = 4000
    azami = 0.5  # sn, aranan en büyük kayma
    # ilk 30 saniyeyi 4 kHz'e indir (yeterli çözünürlük, ucuz korelasyon)
    n = int(min(30.0, len(y_model) / sr, len(y_lib) / sr_lib) * hedef_sr)
    if n <= 0:
        return 0.0
    a = np.interp(
        np.linspace(0, n / hedef_sr, n),
        np.arange(min(len(y_model), int(n * sr / hedef_sr) + 1)) / sr,
        y_model[: int(n * sr / hedef_sr) + 1],
    )
    b = np.interp(
        np.linspace(0, n / hedef_sr, n),
        np.arange(min(len(y_lib), int(n * sr_lib / hedef_sr) + 1)) / sr_lib,
        y_lib[: int(n * sr_lib / hedef_sr) + 1],
    )
    a = a - a.mean()
    b = b - b.mean()
    korelasyon = correlate(a, b, mode="full", method="fft")
    gecikme = int(np.argmax(korelasyon)) - (len(b) - 1)
    kayma = gecikme / hedef_sr
    if abs(kayma) <= KAYMA_TOLERANSI or abs(kayma) > azami:
        return 0.0
    return float(kayma)


# --------------------------------------------------------------------------- #
# Vuruş ve ölçü başı
# --------------------------------------------------------------------------- #
def beat_this_ile(yol: str) -> tuple[np.ndarray, np.ndarray]:
    """Beat This! ile (vuruşlar, ölçü başları) saniye cinsinden."""
    from beat_this.inference import File2Beats

    agirlik = str(BEAT_THIS_CKPT) if BEAT_THIS_CKPT.exists() else "final0"
    okuyucu = File2Beats(checkpoint_path=agirlik, device="cpu", dbn=False)
    vuruslar, olcu_baslari = okuyucu(str(yol))
    return np.asarray(vuruslar, dtype=float), np.asarray(olcu_baslari, dtype=float)


def allin1_ile(yol: str) -> tuple[np.ndarray, np.ndarray, list[dict], dict]:
    """All-In-One ile (vuruşlar, ölçü başları, bölümler, ek bilgi)."""
    import allin1

    sonuc = allin1.analyze(str(yol), device="cpu", visualize=False, multiprocess=False)
    vuruslar = np.asarray(sonuc.beats, dtype=float)
    olcu_baslari = np.asarray(sonuc.downbeats, dtype=float)
    bolumler = [
        {"bas": float(b.start), "bit": float(b.end), "etiket": getattr(b, "label", "inst")}
        for b in sonuc.segments
    ]
    ek = {"allin1_bpm": float(getattr(sonuc, "bpm", 0.0))}
    return vuruslar, olcu_baslari, bolumler, ek


def vurusa_yasla(zamanlar: np.ndarray, vuruslar: np.ndarray) -> np.ndarray:
    """Her zamanı en yakın vuruşa çeker (olcu_baslari ⊂ vuruslar garantisi)."""
    if not len(vuruslar) or not len(zamanlar):
        return np.asarray([], dtype=float)
    vuruslar = np.asarray(vuruslar, dtype=float)
    secilen = [vuruslar[int(np.argmin(np.abs(vuruslar - t)))] for t in zamanlar]
    return np.unique(np.asarray(secilen, dtype=float))


def bpm_hesapla(vuruslar: np.ndarray) -> float:
    if len(vuruslar) < 2:
        return 0.0
    araliklar = np.diff(vuruslar)
    araliklar = araliklar[araliklar > 0]
    if not len(araliklar):
        return 0.0
    # Model vuruşları 20 ms'lik karelere oturur: medyan tek bir kare uzunluğuna kilitlenir
    # (132 BPM → 130,4). Medyanın ±%25'i içindeki aralıkların ORTALAMASI kareleri dengeler;
    # süzgeç, modelin bıraktığı boşlukları (atlanan vuruşlar) dışarıda tutar.
    medyan = float(np.median(araliklar))
    duzgun = araliklar[np.abs(araliklar - medyan) <= 0.25 * medyan]
    return float(round(60.0 / float(np.mean(duzgun)), 2))


def _ceyrek_izgara(vuruslar: np.ndarray) -> np.ndarray:
    """Ardışık iki vuruşun arasını 4'e bölen ızgara noktaları (vurgular buraya oturur)."""
    v = np.asarray(vuruslar, dtype=float)
    if not len(v):
        return np.asarray([], dtype=float)
    parcalar = [v[:-1, None] + (v[1:] - v[:-1])[:, None] * np.arange(4) / 4.0]
    return np.unique(np.concatenate([parcalar[0].ravel(), v[-1:]]))


def _izgaraya_oturt(
    zamanlar: np.ndarray, izgara: np.ndarray, oturtma: float = VURGU_OTURTMA
) -> tuple[np.ndarray, np.ndarray]:
    """Her zamanı en yakın ızgara noktasına çeker; `oturtma`dan uzak olanları atar.

    Döner: (oturan zamanlar, hangi girişlerin kaldığı maskesi).
    """
    if not len(zamanlar) or not len(izgara):
        return np.asarray([], dtype=float), np.zeros(len(zamanlar), dtype=bool)
    sag = np.clip(np.searchsorted(izgara, zamanlar), 0, len(izgara) - 1)
    sol = np.clip(sag - 1, 0, len(izgara) - 1)
    mesafe_sag = np.abs(izgara[sag] - zamanlar)
    mesafe_sol = np.abs(izgara[sol] - zamanlar)
    en_yakin = np.where(mesafe_sol < mesafe_sag, sol, sag)
    mesafe = np.minimum(mesafe_sol, mesafe_sag)
    kalsin = mesafe <= oturtma + 1e-9
    return izgara[en_yakin[kalsin]], kalsin


def vurgulari_bul(y: np.ndarray, sr: int, vuruslar: np.ndarray) -> list[dict]:
    """Perkusif ve melodik vurguları bulur, ¼ ızgaraya oturtur (`tur`, `t`, `guc`).

    Aynı noktada aynı türden birden çok tepe varsa güçlüsü kalır; `guc` her tür
    içinde 95. yüzdelikle 0..1'e ölçeklenir.
    """
    import librosa

    izgara = _ceyrek_izgara(vuruslar)
    if not len(izgara):
        return []
    harmonik, perkusif = librosa.effects.hpss(np.asarray(y, dtype=np.float32))
    sonuc: dict[tuple[float, str], float] = {}
    komsuluk = max(1, int(round(VURGU_KOMSULUK * sr / VURGU_HOP)))
    for tur, sinyal in (("perkusif", perkusif), ("melodik", harmonik)):
        zarf = librosa.onset.onset_strength(y=sinyal, sr=sr, hop_length=VURGU_HOP)
        if not len(zarf):
            continue
        esik = VURGU_ESIK_ORANI * float(np.percentile(zarf, 50))
        tepeler = librosa.util.peak_pick(
            zarf,
            pre_max=komsuluk,
            post_max=komsuluk,
            pre_avg=komsuluk,
            post_avg=komsuluk,
            delta=esik,
            wait=komsuluk,
        )
        if not len(tepeler):
            continue
        zamanlar = librosa.frames_to_time(tepeler, sr=sr, hop_length=VURGU_HOP)
        oturan, kalsin = _izgaraya_oturt(np.asarray(zamanlar, dtype=float), izgara)
        gucler = np.asarray(zarf, dtype=float)[tepeler][kalsin]
        for t, g in zip(oturan, gucler):
            anahtar = (round(float(t), 6), tur)
            sonuc[anahtar] = max(sonuc.get(anahtar, 0.0), float(g))
    if not sonuc:
        return []
    vurgular = [
        {"t": t, "guc": g, "tur": tur}
        for (t, tur), g in sonuc.items()
    ]
    # her türün gücünü kendi 95. yüzdelik dilimine göre 0..1'e ölçekle
    for tur in ("perkusif", "melodik"):
        gucler = np.asarray([v["guc"] for v in vurgular if v["tur"] == tur], dtype=float)
        if not len(gucler):
            continue
        ust = float(np.percentile(gucler, VURGU_YUZDELIK))
        for vurgu in vurgular:
            if vurgu["tur"] == tur:
                vurgu["guc"] = 0.0 if ust <= 0.0 else min(1.0, vurgu["guc"] / ust)
    vurgular.sort(key=lambda v: (v["t"], v["tur"]))
    return vurgular


def _vurus_araligi(vuruslar: np.ndarray) -> float:
    """Vuruşlar arası medyan süre (sn); yoksa 0."""
    v = np.asarray(vuruslar, dtype=float)
    if len(v) < 2:
        return 0.0
    araliklar = np.diff(v)
    araliklar = araliklar[araliklar > 0.02]
    return float(np.median(araliklar)) if len(araliklar) else 0.0


def perde_egimi(segment: np.ndarray, sr: int) -> int:
    """Ses parçasının perde eğimi: yükselen +1, alçalan -1, sabit/kararsız 0.

    `librosa.pyin` (C2–C6) ile kare başına perde; ilk üçte birin ve son üçte
    birin sesli karelerinin medyan MIDI perdesi karşılaştırılır. Fark +1 yarım
    sesten büyükse 1, -1'den küçükse -1, yoksa 0. Sesli kare azsa 0.
    """
    import librosa

    y = np.asarray(segment, dtype=np.float32)
    if len(y) < max(1024, int(0.1 * sr)):
        return 0
    f0, sesli, _ = librosa.pyin(
        y,
        fmin=float(librosa.note_to_hz(EGIM_FMIN)),
        fmax=float(librosa.note_to_hz(EGIM_FMAX)),
        sr=sr,
        frame_length=2048,
        hop_length=UZUN_HOP,
    )
    if f0 is None or len(f0) < 6:
        return 0
    n = len(f0)
    uc = max(1, n // 3)
    ilk_maske = np.asarray(sesli[:uc], dtype=bool) & np.isfinite(f0[:uc])
    son_maske = np.asarray(sesli[-uc:], dtype=bool) & np.isfinite(f0[-uc:])
    ilk = np.asarray(f0[:uc], dtype=float)[ilk_maske]
    son = np.asarray(f0[-uc:], dtype=float)[son_maske]
    if len(ilk) < EGIM_EN_AZ_SESLI or len(son) < EGIM_EN_AZ_SESLI:
        return 0
    fark = float(librosa.hz_to_midi(np.median(son)) - librosa.hz_to_midi(np.median(ilk)))
    if fark >= EGIM_ESIK:
        return 1
    if fark <= -EGIM_ESIK:
        return -1
    return 0


def _bolge_egimi(harmonik: np.ndarray, sr: int, p: int, j: int) -> int:
    """Bölgenin kare aralığındaki (`p`..`j`) perde eğimi."""
    bas_ornek = int(p) * UZUN_HOP
    bit_ornek = int(j) * UZUN_HOP
    if bit_ornek - bas_ornek < int(0.2 * sr):
        return 0
    return perde_egimi(harmonik[bas_ornek:bit_ornek], sr)


def uzunlari_bul(y: np.ndarray, sr: int, vuruslar: np.ndarray, sure: float) -> list[dict]:
    """Harmonik sinyalde süren ses bölgelerini (uzun notalar) bulur.

    Yöntem: HPSS ile ayrılan harmonik sinyalde çerçeve başına RMS ve `chroma_cqt`.
    Her melodik vurgu bir bölge başlatır; harmonik enerji tepe değerinin
    `UZUN_ENERJI_ORANI` katında kaldığı ve baskın chroma sınıfı değişmediği sürece
    bölge sürer. Enerji düşerse, baskın ton `UZUN_TON_SABIR` çerçeve boyunca
    değişirse ya da başlangıca göre güçlü yeni bir melodik vurgu gelirse biter.

    `bas` ¼ ızgaraya (40 ms içinde), `bit` en yakın vuruşa oturtulur. En az
    `UZUN_EN_KISA_VURUS` vuruş sürenler alınır. `guc`, bölgenin ortalama harmonik
    enerjisinin şarkı içi 95. yüzdelik dilimidir (0..1). Çakışan iki bölgeden
    güçlüsü kalır.
    """
    import librosa
    from scipy.ndimage import median_filter

    vuruslar = np.asarray(vuruslar, dtype=float)
    if not len(vuruslar) or len(y) < sr // 4:
        return []
    harmonik = librosa.effects.hpss(np.asarray(y, dtype=np.float32))[0]
    rms = librosa.feature.rms(y=harmonik, frame_length=UZUN_PENCERE, hop_length=UZUN_HOP)[0]
    chroma = librosa.feature.chroma_cqt(
        y=harmonik, sr=sr, hop_length=UZUN_HOP,
        fmin=float(librosa.note_to_hz(UZUN_CHROMA_FMIN)), n_octaves=4,
    )
    zarf = librosa.onset.onset_strength(y=harmonik, sr=sr, hop_length=UZUN_HOP)
    n = int(min(len(rms), chroma.shape[1], len(zarf)))
    if n < 4:
        return []
    rms = np.asarray(rms[:n], dtype=float)
    zarf = np.asarray(zarf[:n], dtype=float)
    # Tek karelik gürültü baskın tonu değiştirmesin: chroma zaman yönünde yumuşatılır.
    chroma = median_filter(np.asarray(chroma[:, :n], dtype=float), size=(1, 5), mode="nearest")
    baskin = np.argmax(chroma, axis=0)

    tepe_esigi = UZUN_TABAN_ORANI * float(rms.max())
    komsuluk = max(1, int(round(UZUN_KOMSULUK * sr / UZUN_HOP)))
    esik = UZUN_ESIK_ORANI * float(np.percentile(zarf, 50))
    tepeler = librosa.util.peak_pick(
        zarf,
        pre_max=komsuluk,
        post_max=komsuluk,
        pre_avg=komsuluk,
        post_avg=komsuluk,
        delta=esik,
        wait=komsuluk,
    )
    # Yalnız enerjisi yeterli tepeler bölge başlatır (sessizlikte bölge olmaz).
    adaylar = sorted(int(p) for p in tepeler if float(rms[int(p)]) >= tepe_esigi)
    if not adaylar:
        return []

    ilk_pencere = max(1, int(round(UZUN_ILK_PENCERE * sr / UZUN_HOP)))
    asgari_aralik = max(1, int(round(UZUN_ASGARI_ARALIK * sr / UZUN_HOP)))
    vurus_suresi = _vurus_araligi(vuruslar)
    if vurus_suresi <= 0.0:
        return []
    # Baskın tonun "değişti" sayılması için bir vuruş boyunca sürmesi gerekir: akor
    # geçişleri (real şarkılarda sürekli) tutulan sesi bölmesin.
    ton_sabir = max(3, int(round(UZUN_TON_SABIR_VURUS * vurus_suresi * sr / UZUN_HOP)))
    tepe_zarf = {int(p): float(zarf[int(p)]) for p in tepeler}

    bolgeler: list[tuple[int, int]] = []
    atlanan = -1
    for p in adaylar:
        if p <= atlanan:
            continue
        tepe = float(rms[p : p + ilk_pencere].max())
        if tepe <= 0.0:
            continue
        # Bölgenin tonu ilk pencerenin en sık baskın sınıfıdır (tek karelik gürültüye
        # takılmasın). Yeni vurgu eşiği de ilk penceredeki en güçlü zarftır.
        tonlar = np.bincount(np.asarray(baskin[p : p + ilk_pencere], dtype=int), minlength=12)
        ton = int(np.argmax(tonlar))
        zarf_esigi = UZUN_YENI_VURGU_ORANI * float(zarf[max(0, p - 2) : p + ilk_pencere].max())
        toplam = float(rms[p])
        j = p + 1
        farkli = 0
        while j < n:
            # Enerji bölgenin ortalamasına göre ölçülür: ses sönmeye başladığında biter.
            if rms[j] < UZUN_ENERJI_ORANI * (toplam / float(j - p)):
                break
            if int(baskin[j]) == ton:
                farkli = 0
            else:
                farkli += 1
                if farkli >= ton_sabir:
                    j -= farkli - 1
                    break
            # Güçlü yeni melodik vurgu: yalnız ses yeniden atağa kalktıysa bölgeyi bitirir
            # (sabit tutulan seste spektral akış sıçramaları bölgeyi bölmesin).
            if j > p + asgari_aralik and j in tepe_zarf and tepe_zarf[j] >= zarf_esigi \
                    and rms[j] >= UZUN_YENIDEN_ENERJI * (toplam / float(j - p)):
                break
            toplam += float(rms[j])
            j += 1
        bolgeler.append((p, min(j, n - 1)))
        atlanan = min(j, n - 1) - 1  # bölgenin kapsadığı çerçeveler yeniden başlamasın

    if not bolgeler:
        return []
    zamanlar = librosa.frames_to_time(np.arange(n), sr=sr, hop_length=UZUN_HOP)
    izgara = _ceyrek_izgara(vuruslar)
    if not len(izgara):
        return []

    bulunan: list[dict] = []
    for p, j in bolgeler:
        if j <= p:
            continue
        ham_bas = float(zamanlar[p])
        ham_bit = float(zamanlar[j] + 1.0 / (sr / UZUN_HOP)) if j >= n - 1 else float(zamanlar[j])
        oturan, kaldi = _izgaraya_oturt(np.asarray([ham_bas], dtype=float), izgara, UZUN_OTURTMA)
        if not bool(kaldi[0]):
            continue
        bas = float(oturan[0])
        bit_arr = vurusa_yasla(np.asarray([ham_bit], dtype=float), vuruslar)
        if not len(bit_arr):
            continue
        bit = min(float(bit_arr[0]), float(sure))
        if bit <= bas + 1e-6:
            continue
        if (bit - bas) / vurus_suresi < UZUN_EN_KISA_VURUS - 1e-6:
            continue
        ortalama = float(np.mean(rms[p : max(j, p + 1)]))
        bulunan.append({
            "bas": round(bas, 3),
            "bit": round(bit, 3),
            "guc": ortalama,
            "egim": _bolge_egimi(harmonik, sr, p, j),
        })

    if not bulunan:
        return []
    ust = float(np.percentile(np.asarray([u["guc"] for u in bulunan], dtype=float), UZUN_GUC_YUZDELIK))
    # Çakışan iki bölgeden güçlüsü kalır.
    kalan: list[dict] = []
    for uzun in sorted(bulunan, key=lambda u: u["guc"], reverse=True):
        cakisti = any(
            not (uzun["bit"] <= diger["bas"] + 1e-6 or uzun["bas"] >= diger["bit"] - 1e-6)
            for diger in kalan
        )
        if cakisti:
            continue
        uzun["guc"] = 0.0 if ust <= 0.0 else min(1.0, uzun["guc"] / ust)
        kalan.append(uzun)
    kalan.sort(key=lambda u: u["bas"])
    return [
        {"bas": u["bas"], "bit": u["bit"], "guc": round(float(u["guc"]), 4), "egim": int(u["egim"])}
        for u in kalan
    ]


# --------------------------------------------------------------------------- #
# Enerji ve bölümler
# --------------------------------------------------------------------------- #
def enerji_hesapla(y: np.ndarray, sr: int) -> dict:
    """0..1 normalize RMS eğrisi (adım = ENERJI_ADIM sn)."""
    pencere = max(1, int(round(sr * ENERJI_ADIM)))
    kare = np.square(y)
    cerceve_sayisi = len(kare) // pencere
    if cerceve_sayisi == 0:
        return {"adim": ENERJI_ADIM, "degerler": []}
    cerceveler = kare[: cerceve_sayisi * pencere].reshape(cerceve_sayisi, pencere)
    rms = np.sqrt(cerceveler.mean(axis=1))
    alt, ust = np.percentile(rms, ENERJI_YUZDELIK)
    if ust - alt < 1e-12:
        degerler = np.zeros_like(rms)
    else:
        degerler = np.clip((rms - alt) / (ust - alt), 0.0, 1.0)
    return {"adim": ENERJI_ADIM, "degerler": [round(float(d), 4) for d in degerler]}


def _bolum_enerjisi(analiz_bolum: dict, enerji: dict, sure: float) -> float:
    adim = enerji["adim"]
    degerler = enerji["degerler"]
    i = int(round(analiz_bolum["bas"] / adim))
    j = int(round(analiz_bolum["bit"] / adim))
    dilim = degerler[max(0, i) : min(len(degerler), j)]
    return float(np.mean(dilim)) if dilim else 0.0


def _cogunluk_suzgeci(etiketler: np.ndarray, pencere: int) -> np.ndarray:
    """Küme etiketlerini pencere içindeki en sık etiketle değiştirir (gürültü kırpma)."""
    yari = max(0, pencere // 2)
    sonuc = np.array(etiketler, copy=True)
    for i in range(len(etiketler)):
        dilim = etiketler[max(0, i - yari) : i + yari + 1]
        degerler, sayilar = np.unique(dilim, return_counts=True)
        sonuc[i] = degerler[int(np.argmax(sayilar))]
    return sonuc


def _kisa_gruplari_birlestir(gruplar: list[tuple[int, int]], asgari: int) -> list[tuple[int, int]]:
    """`asgari`den kısa grupları komşusuna katar."""
    sonuc = list(gruplar)
    while len(sonuc) > 1:
        kisa = next((i for i, (a, b) in enumerate(sonuc) if b - a < asgari), None)
        if kisa is None:
            break
        a, b = sonuc[kisa]
        if kisa > 0:
            sonuc[kisa - 1] = (sonuc[kisa - 1][0], b)
            del sonuc[kisa]
        else:
            sonuc[1] = (a, sonuc[1][1])
            del sonuc[0]
    return sonuc


def _en_kisa_cifti_birlestir(gruplar: list[tuple[int, int]]) -> list[tuple[int, int]]:
    """En kısa iki komşu grubu tek grupta birleştirir."""
    en_iyi = min(
        range(len(gruplar) - 1),
        key=lambda i: (gruplar[i][1] - gruplar[i][0]) + (gruplar[i + 1][1] - gruplar[i + 1][0]),
    )
    return gruplar[:en_iyi] + [(gruplar[en_iyi][0], gruplar[en_iyi + 1][1])] + gruplar[en_iyi + 2 :]


def bolumleri_bul_ozbenzerlik(
    yol: str, vuruslar: np.ndarray, olcu_baslari: np.ndarray, sure: float, enerji: dict
) -> list[dict]:
    """Vuruş senkron MFCC + agglomerative kümeleme; sınırlar ölçü başına çekilir."""
    import librosa
    from sklearn.cluster import AgglomerativeClustering

    y22, sr22 = librosa.load(str(yol), sr=22050, mono=True)
    mfcc = librosa.feature.mfcc(y=y22, sr=sr22, n_mfcc=20, hop_length=512)
    cerceve_zaman = librosa.frames_to_time(np.arange(mfcc.shape[1]), sr=sr22, hop_length=512)
    vuruslar = np.asarray(vuruslar, dtype=float)

    # her vuruş aralığındaki MFCC sütunlarının ortalaması
    senkron = np.zeros((mfcc.shape[0], len(vuruslar)))
    for i, t in enumerate(vuruslar):
        sonraki = vuruslar[i + 1] if i + 1 < len(vuruslar) else sure
        secim = (cerceve_zaman >= t) & (cerceve_zaman < sonraki)
        if secim.any():
            senkron[:, i] = mfcc[:, secim].mean(axis=1)

    k = int(np.clip(round(sure / BOLUM_SANIYE), BOLUM_SAYISI[0], BOLUM_SAYISI[1]))
    k = max(1, min(k, len(vuruslar)))
    kumeler = AgglomerativeClustering(n_clusters=k).fit_predict(senkron.T)

    # vuruş başına küme etiketi gürültülü; 9 vuruşluk çoğunluk süzgeciyle yumuşat
    kumeler = _cogunluk_suzgeci(kumeler, 9)

    # ardışık aynı küme → tek bölüm; sınırlar vuruş zamanı
    gruplar: list[tuple[int, int]] = []  # (baslangic_vurus, bitis_vurus (hariç))
    baslangic = 0
    for i in range(1, len(kumeler) + 1):
        if i == len(kumeler) or kumeler[i] != kumeler[baslangic]:
            gruplar.append((baslangic, i))
            baslangic = i

    # çok kısa grupları (ASGARI_BOLUM_VURUS altı) komşusuna kat
    gruplar = _kisa_gruplari_birlestir(gruplar, ASGARI_BOLUM_VURUS)
    # hedef üst sınırdan fazla bölüm kalırsa en kısa komşu çiftleri birleştir
    while len(gruplar) > BOLUM_SAYISI[1]:
        gruplar = _en_kisa_cifti_birlestir(gruplar)

    # sınırları en yakın ölçü başına çek; yalnızca ileri giden ve benzersiz sınırlar kalsın
    olcu_baslari = np.asarray(olcu_baslari, dtype=float)
    arama_mesafesi = 0.25  # sn; ölçü başı bundan uzaksa vuruşta kal
    sinirlar = [0.0]
    for _, bitis_vurus in gruplar[:-1]:
        t = float(vuruslar[bitis_vurus])
        if len(olcu_baslari):
            yakin = float(olcu_baslari[int(np.argmin(np.abs(olcu_baslari - t)))])
            if abs(yakin - t) <= arama_mesafesi:
                t = yakin
        if sinirlar[-1] + 1e-3 < t < sure - 1e-3:
            sinirlar.append(t)
    sinirlar.append(float(sure))

    bolumler = [
        {"bas": sinirlar[i], "bit": sinirlar[i + 1], "etiket": "verse"}
        for i in range(len(sinirlar) - 1)
    ]
    if not bolumler:
        return [{"bas": 0.0, "bit": float(sure), "etiket": "verse"}]

    # --- etiketler ---
    for bolum in bolumler:
        # Birleştirilmiş bölüm birden çok ham kümeyi kapsayabilir: çoğunluk kümesini al.
        bas_i = int(np.searchsorted(vuruslar, bolum["bas"] - 1e-6))
        bit_i = int(np.searchsorted(vuruslar, bolum["bit"] - 1e-6))
        bas_i = max(0, min(bas_i, len(vuruslar) - 1))
        dilim = kumeler[bas_i:max(bit_i, bas_i + 1)]
        degerler, sayilar = np.unique(dilim, return_counts=True)
        bolum["_kume"] = int(degerler[int(np.argmax(sayilar))])
        bolum["_enerji"] = _bolum_enerjisi(bolum, enerji, sure)

    bolumler[0]["etiket"] = "intro"
    if len(bolumler) > 1:
        bolumler[-1]["etiket"] = "outro"

    ic = [b for b in bolumler[1:-1]] or bolumler[:1]
    kume_enerji: dict[int, tuple[int, float]] = {}
    for bolum in ic:
        sayi, toplam = kume_enerji.get(bolum["_kume"], (0, 0.0))
        kume_enerji[bolum["_kume"]] = (sayi + 1, toplam + bolum["_enerji"])
    # tekrar eden (≥2) ve enerjisi yüksek küme nakarat; yoksa en yüksek enerjili bölüm
    tekrar = {k: (n, t / n) for k, (n, t) in kume_enerji.items() if n >= 2}
    if tekrar:
        nakarat_kume = max(tekrar, key=lambda k: tekrar[k][1])
    elif ic:
        nakarat_kume = max(ic, key=lambda b: b["_enerji"])["_kume"]
    else:
        nakarat_kume = None
    for bolum in ic:
        if bolum["_kume"] == nakarat_kume:
            bolum["etiket"] = "chorus"

    # kümeleri ilk görünme sırasına göre 0'dan ardışık numarala
    esleme: dict[int, int] = {}
    for bolum in bolumler:
        eski = bolum["_kume"]
        if eski not in esleme:
            esleme[eski] = len(esleme)
        bolum["kume"] = esleme[eski]

    for bolum in bolumler:
        bolum.pop("_kume", None)
        bolum.pop("_enerji", None)
    return bolumler


def allin1_bolumleri(bolumler: list[dict], sure: float) -> list[dict]:
    """All-In-One bölümlerini şemaya oturt: bitişik, tam kapsam, etiket eşlemesi."""
    temiz: list[dict] = []
    for bolum in sorted(bolumler, key=lambda b: b["bas"]):
        etiket = bolum.get("etiket") or "inst"
        if etiket not in sema.ETIKETLER:
            etiket = "inst"
        temiz.append({"bas": float(bolum["bas"]), "bit": float(bolum["bit"]), "etiket": etiket})
    if not temiz:
        return [{"bas": 0.0, "bit": float(sure), "etiket": "verse", "kume": 0}]
    temiz[0]["bas"] = 0.0
    temiz[-1]["bit"] = float(sure)
    for onceki, sonraki in zip(temiz, temiz[1:]):
        orta = (onceki["bit"] + sonraki["bas"]) / 2.0
        onceki["bit"] = orta
        sonraki["bas"] = orta
    # aynı etiket = aynı küme (ilk görünme sırasına göre 0'dan numaralanır)
    etiket_kume: dict[str, int] = {}
    for bolum in temiz:
        etiket_kume.setdefault(bolum["etiket"], len(etiket_kume))
        bolum["kume"] = etiket_kume[bolum["etiket"]]
    return temiz


# --------------------------------------------------------------------------- #
# Ana akış
# --------------------------------------------------------------------------- #
def analiz_et(sarki: str, yontem: str) -> dict:
    """Şarkıyı analiz eder, `analiz.json` sözlüğünü döndürür."""
    if yontem not in ("beat_this", "allin1"):
        raise ValueError(f"bilinmeyen yöntem: {yontem}")
    sarki = str(sarki)

    t0 = time.time()
    y_lib, sr_lib = ses_oku_librosa(sarki)
    sure = float(len(y_lib) / sr_lib)
    enerji = enerji_hesapla(y_lib, sr_lib)
    t_enerji = time.time() - t0

    t1 = time.time()
    ek: dict = {}
    if yontem == "beat_this":
        y_model, sr_model = ses_oku(sarki)
        vuruslar, olcu_baslari = beat_this_ile(sarki)
        bolum_kaynagi = "ozbenzerlik"
        import beat_this

        surum = getattr(beat_this, "__version__", "1.1.0")
        kaynak_vurus = f"beat_this {surum} (final0)"
    else:
        vuruslar, olcu_baslari, allin1_bolumler, ek = allin1_ile(sarki)
        y_model, sr_model = ses_oku(sarki)
        bolum_kaynagi = "allin1"
        import allin1

        surum = getattr(allin1, "__version__", "1.1.0")
        kaynak_vurus = f"allin1 {surum}"
    t_vurus = time.time() - t1

    # zaman hizası: modelin okuduğu ses ile kitaplık sesi arasındaki başlangıç kayması
    kayma = kayma_hesapla(y_model, sr_model, y_lib, sr_lib)
    if kayma:
        vuruslar = vuruslar - kayma
        olcu_baslari = olcu_baslari - kayma

    vuruslar = np.clip(np.asarray(vuruslar, dtype=float), 0.0, sure)
    vuruslar = np.unique(vuruslar)
    olcu_baslari = vurusa_yasla(olcu_baslari, vuruslar)

    t2 = time.time()
    if yontem == "beat_this":
        bolumler = bolumleri_bul_ozbenzerlik(sarki, vuruslar, olcu_baslari, sure, enerji)
        kaynak_bolum = f"librosa ozbenzerlik + agglomerative ({len(bolumler)} bolum)"
    else:
        bolumler = allin1_bolumleri(allin1_bolumler, sure)
        kaynak_bolum = f"allin1 {surum}"
    t_bolum = time.time() - t2

    t3 = time.time()
    vurgular = vurgulari_bul(y_lib, sr_lib, vuruslar)
    t_vurgu = time.time() - t3

    t4 = time.time()
    uzunlar = uzunlari_bul(y_lib, sr_lib, vuruslar, sure)
    t_uzun = time.time() - t4

    analiz = {
        "surum": 3,
        "sure": round(sure, 3),
        "bpm": bpm_hesapla(vuruslar) or round(float(ek.get("allin1_bpm", 0.0)), 2),
        "vuruslar": [round(float(t), 3) for t in vuruslar],
        "olcu_baslari": [round(float(t), 3) for t in olcu_baslari],
        "vurgular": [
            {"t": round(float(v["t"]), 3), "guc": round(float(v["guc"]), 4), "tur": v["tur"]}
            for v in vurgular
        ],
        "uzunlar": uzunlar,
        "bolumler": [
            {
                "bas": round(float(b["bas"]), 3),
                "bit": round(float(b["bit"]), 3),
                "etiket": b["etiket"],
                "kume": int(b["kume"]),
            }
            for b in bolumler
        ],
        "enerji": enerji,
        "kaynak": {
            "vurus": kaynak_vurus,
            "bolum": kaynak_bolum,
            "vurgu": f"librosa hpss + onset_strength + peak_pick ({len(vurgular)} vurgu)",
            "uzun": f"librosa hpss + rms + chroma_cqt ({len(uzunlar)} uzun)",
        },
    }
    # yuvarlamadan sonra alt küme/bitişiklik bozulmasın diye ölçü başlarını yeniden yasla
    analiz["olcu_baslari"] = [
        round(float(v), 3)
        for v in vurusa_yasla(np.asarray(analiz["olcu_baslari"]), np.asarray(analiz["vuruslar"]))
    ]
    analiz["bolumler"][0]["bas"] = 0.0
    analiz["bolumler"][-1]["bit"] = analiz["sure"]

    # bilgi amaçlı ölçümler
    analiz["_olcum"] = {
        "enerji_sn": round(t_enerji, 2),
        "vurus_sn": round(t_vurus, 2),
        "bolum_sn": round(t_bolum, 2),
        "vurgu_sn": round(t_vurgu, 2),
        "uzun_sn": round(t_uzun, 2),
        "kayma_sn": round(kayma, 4),
        "yontem": yontem,
        "bolum_kaynagi": bolum_kaynagi,
    }
    return analiz


def main(argv: list[str] | None = None) -> int:
    ayristirici = argparse.ArgumentParser(description="Şarkı → analiz.json (sürüm 3)")
    ayristirici.add_argument("sarki", help="şarkı dosyası (mp3/ogg/wav)")
    ayristirici.add_argument("--yontem", choices=["beat_this", "allin1"], default="beat_this")
    ayristirici.add_argument("--cikti", help="çıktı yolu (varsayılan: build/ritim/<ad>_<yöntem>_analiz.json)")
    secenek = ayristirici.parse_args(argv)

    sarki = Path(secenek.sarki)
    if not sarki.exists():
        print(f"HATA: şarkı bulunamadı: {sarki}")
        return 1
    analiz = analiz_et(str(sarki), secenek.yontem)
    olcum = analiz.pop("_olcum")

    hatalar = sema.dogrula(analiz)
    if hatalar:
        print("HATA: analiz şemaya uymuyor, yazılmadı:")
        for hata in hatalar:
            print(f"  - {hata}")
        return 1

    cikti = Path(secenek.cikti) if secenek.cikti else (
        KOK / "build" / "ritim" / f"{sarki.stem}_{secenek.yontem}_analiz.json"
    )
    cikti.parent.mkdir(parents=True, exist_ok=True)
    sema.yaz(analiz, str(cikti))

    print(f"Şarkı     : {sarki.name}")
    print(f"Yöntem    : {secenek.yontem} ({olcum['bolum_kaynagi']})")
    print(f"Süre      : {analiz['sure']:.2f} sn")
    print(f"BPM       : {analiz['bpm']:.1f}")
    print(f"Vuruş     : {len(analiz['vuruslar'])}")
    print(f"Ölçü başı : {len(analiz['olcu_baslari'])}")
    print(f"Vurgu     : {len(analiz['vurgular'])}")
    print(f"Uzun      : {len(analiz['uzunlar'])}")
    print(f"Bölüm     : {len(analiz['bolumler'])}")
    print(
        "Süreler   : enerji {enerji_sn} sn, vuruş {vurus_sn} sn, bölüm {bolum_sn} sn, "
        "vurgu {vurgu_sn} sn, uzun {uzun_sn} sn".format(**olcum)
    )
    if olcum["kayma_sn"]:
        print(f"Zaman kayması düzeltildi: {olcum['kayma_sn']:+.3f} sn")
    print("Bölümler  :")
    for bolum in analiz["bolumler"]:
        print(f"  {bolum['bas']:7.2f} - {bolum['bit']:7.2f}  {bolum['etiket']}")
    print(f"Yazıldı   : {cikti}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

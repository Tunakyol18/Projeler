"""Seri katmanları ve kalkan motifi sesleri (tatmin paketi §5.2).

Kalkan motifi (Mi–La–Si–Do = [64, 69, 71, 72]) oyunun ses imzasıdır:
katman açılışları, seri basamakları ve kıl payı bu motiften türer.

Çalıştır:
  python araclar/katman_sesleri.py            → sesler/katman/*.ogg (15 dosya)
  python araclar/katman_sesleri.py --dinle    → ayrıca build/katman_dinle.wav üretir
"""
import os
import sys

import numpy as np
import soundfile as sf

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if KOK not in sys.path:
    sys.path.insert(0, KOK)

from araclar import ses_uret as su
from araclar import topla_sesleri as ts

SR = su.SR
KLASOR = os.path.join(KOK, "sesler", "katman")
DINLE_YOLU = os.path.join(KOK, "build", "katman_dinle.wav")

KALKAN_MOTIFI = [64, 69, 71, 72]  # Mi–La–Si–Do (La minör)
LA_MINOR = [57, 59, 60, 62, 64, 65, 67, 69, 71, 72, 74, 76, 77, 79]
BAS_NOTALARI = [45, 41, 48, 43]   # Am, F, C, G


def db_linear(db: float) -> float:
    return 10.0 ** (db / 20.0)


def armoni_notasi(midi: int) -> int:
    if midi not in LA_MINOR:
        return midi + 3
    idx = LA_MINOR.index(midi)
    return LA_MINOR[min(idx + 2, len(LA_MINOR) - 1)]


def tepeye_olcekle(x: np.ndarray, hedef_db: float, sonme_sn: float = 0.012) -> np.ndarray:
    x = x - float(np.mean(x))
    m = min(len(x), int(sonme_sn * SR))
    if m > 0:
        x = x.copy()
        x[-m:] *= np.linspace(1.0, 0.0, m)
    tepe = float(np.max(np.abs(x)))
    if tepe <= 1e-9:
        return x
    return x / tepe * db_linear(hedef_db)


def bas_uret(midi: int) -> np.ndarray:
    """Kısa, yuvarlak bas (sinüs + hafif testere, alçak geçiren ~400 Hz), 0.45 sn, tepe -6 dBFS."""
    su.tohumla(f"katman/bas_{midi}")
    sure = 0.45
    n = int(round(sure * SR))
    f = su.midi_hz(midi)
    sin = su.osilator("sine", f, n)
    tes = su.osilator("sawtooth", f, n)
    # Tablet hoparlöründe gövde duyulsun diye hafif 2. harmonik.
    ust = su.osilator("sine", f * 2.0, n)
    ham = sin * 0.72 + tes * 0.34 + ust * 0.16
    suzulmus = su.suzgec("lowpass", ham, 400.0, 1.5)
    zarf = su.Zarf().set(0.0, 0.0).lin(0.005, 1.0).exp(sure, 0.002).ornekle(n)
    return tepeye_olcekle(suzulmus * zarf, -6.0)


def parilti_uret() -> np.ndarray:
    """Katman 3'te her bloğa eşlik eden iki oktav üstte kısa çan/ışıltı, 0.25 sn, tepe -14 dBFS."""
    su.tohumla("katman/parilti")
    sure = 0.25
    n = int(round(sure * SR))
    t = ts.zaman(sure)
    # A6 (93, A4'ten 2 oktav üstte) + hafif E7 (100) tınlama.
    f1 = su.midi_hz(93)
    f2 = su.midi_hz(100)
    z1 = su.Zarf().set(0.0, 0.0).lin(0.002, 1.0).exp(sure, 0.001).ornekle(n)
    z2 = su.Zarf().set(0.0, 0.0).lin(0.002, 0.45).exp(sure * 0.7, 0.001).ornekle(n)
    x = (
        np.sin(2.0 * np.pi * f1 * t) * z1
        + 0.30 * np.sin(2.0 * np.pi * (f1 * 2.0) * t) * z2
        + 0.22 * np.sin(2.0 * np.pi * f2 * t) * z2
    )
    return tepeye_olcekle(x, -14.0, sonme_sn=0.015)


def kirilma_uret() -> np.ndarray:
    """Temiz enerji boşalması: kaba testere çatlaması olmadan alçalan filtreli üçgen + yumuşak hava düşüşü. Tepe -4 dBFS."""
    su.tohumla("katman/kirilma")
    sure = 0.54
    n = int(round(sure * SR))
    t = np.arange(n) / SR
    f_egri = su.midi_hz(64) * (su.midi_hz(45) / su.midi_hz(64)) ** np.clip(t / 0.48, 0.0, 1.0)
    faz = (np.cumsum(f_egri) / SR) % 1.0
    ucgen = 4.0 * np.abs(faz - 0.5) - 1.0
    kesim = su.Zarf().set(0.0, 1800.0).exp(0.48, 220.0).ornekle(n)
    durma = su.degisen_alcak_geciren(ucgen, kesim, 1.2)
    zarf = su.Zarf().set(0.0, 0.001).lin(0.010, 1.0).exp(sure - 0.01, 0.001).ornekle(n)
    x = durma * zarf * 0.78

    # Yumuşak alçalan hava boşalması (0.24 sn).
    n_c = int(round(0.24 * SR))
    g = su.gurultu(0.24)
    hava = su.suzgec("bandpass", g, 1200.0, 1.8)
    z_hava = su.Zarf().set(0.0, 1.0).exp(0.23, 0.001).ornekle(n_c)
    x[:n_c] += hava * z_hava * 0.34
    return tepeye_olcekle(x, -4.0, sonme_sn=0.025)


def _motif_sesi(k: su.Karisim, midi: int, t: float, guc: float = 1.0, sure: float = 0.42) -> None:
    """Kalkan motifi sesi: sıcak synth gövde + berrak çan tınısı."""
    su.synth(k, midi, t, guc=guc * 0.85, sure=sure, kesim_suresi=sure * 0.55, kademe=2)
    can_s = ts.ding(midi + 12, sonme=min(sure * 0.65, 0.38), sure=sure + 0.25)
    k.ekle(can_s, t, 0.18 * guc, 1.1)


def katman_uret(seviye: int) -> np.ndarray:
    """Katman 1..3 açılış anı: kalkan motifinin 4 notası 70 ms arayla arpej."""
    su.tohumla(f"katman/katman_{seviye}")
    toplam = [0.0, 1.25, 1.50, 2.15][seviye]
    k = su.Karisim(toplam)
    aralik = 0.070
    nota_suresi = [0.0, 0.40, 0.50, 0.80][seviye]

    for i, m in enumerate(KALKAN_MOTIFI):
        t = i * aralik
        vurgu = 1.18 if i == len(KALKAN_MOTIFI) - 1 else 0.92
        _motif_sesi(k, m, t, guc=vurgu, sure=nota_suresi)
        if seviye >= 2:
            _motif_sesi(k, armoni_notasi(m), t, guc=vurgu * 0.62, sure=nota_suresi * 1.05)
        if seviye >= 3:
            # Üst oktav parıltısı.
            ust = ts.ding(m + 12, sonme=0.55, sure=1.15)
            k.ekle(ust, t, 0.24 * vurgu, 1.35)

    if seviye >= 3:
        # Dolgun La2 (45) bas kökü + beşli destek.
        n_b = int(round(1.25 * SR))
        f_b = su.midi_hz(45)
        bas = su.osilator("sine", f_b, n_b) * 0.8 + su.osilator("sawtooth", f_b, n_b) * 0.35
        bas = su.suzgec("lowpass", bas, 360.0, 1.5)
        z_b = su.Zarf().set(0.0, 0.0).lin(0.015, 1.0).lin(0.30, 0.85).exp(1.25, 0.002).ornekle(n_b)
        k.ekle(bas * z_b, 0.0, 0.42, 0.35)

    hedef_db = [0.0, -4.0, -3.5, -3.0][seviye]
    return tepeye_olcekle(su.kirp(k.bitir()), hedef_db, sonme_sn=0.02)


SERI_PENTATONIK = [69, 72, 74, 76, 79]  # A4, C5, D5, E5, G5 (doğal La minör, kromatik çatışma yok)


def seri_basamak_uret(no: int) -> np.ndarray:
    """Seri basamağı 1..5: doğal La minör pentatonik 2 notalı motif + 58 Hz tok alt darbe."""
    su.tohumla(f"katman/seri_basamak_{no}")
    hedef = SERI_PENTATONIK[max(0, min(len(SERI_PENTATONIK) - 1, no - 1))]
    onceki = hedef - 2
    k = su.Karisim(0.75)
    # 86 -> 58 Hz tok darbe (0.19 sn).
    n_bum = int(round(0.19 * SR))
    t_bum = np.arange(n_bum) / SR
    f_bum = 86.0 * (58.0 / 86.0) ** np.clip(t_bum / 0.14, 0.0, 1.0)
    bum = np.sin(2.0 * np.pi * np.cumsum(f_bum) / SR)
    z_bum = su.Zarf().set(0.0, 0.0).lin(0.003, 1.0).exp(0.18, 0.002).ornekle(n_bum)
    k.ekle(bum * z_bum, 0.0, 0.52, 0.12)

    _motif_sesi(k, onceki, 0.0, guc=0.80, sure=0.16)
    _motif_sesi(k, hedef, 0.062, guc=1.12, sure=0.32)
    return tepeye_olcekle(su.kirp(k.bitir()), -4.0, sonme_sn=0.015)


def kil_payi_uret() -> np.ndarray:
    """0 ms anlık parry darbesi (92->42 Hz tok alt vuruş + A6/C7 parlak metalik çınlama + 55 ms kıvılcım)."""
    su.tohumla("katman/kil_payi")
    toplam_sn = 0.56
    n_top = int(round(toplam_sn * SR))
    t = np.arange(n_top) / SR
    x = np.zeros(n_top)

    # 1) 0 ms tok alt darbe (92 -> 42 Hz).
    n_d = int(round(0.21 * SR))
    t_d = np.arange(n_d) / SR
    f_d = 92.0 * (42.0 / 92.0) ** np.clip(t_d / 0.14, 0.0, 1.0)
    darbe = np.sin(2.0 * np.pi * np.cumsum(f_d) / SR)
    z_d = su.Zarf().set(0.0, 0.0).lin(0.002, 1.0).exp(0.20, 0.002).ornekle(n_d)
    x[:n_d] += darbe * z_d * 0.78

    # 2) 0 ms parlak metalik parry çınlaması (A6 + C7 + 2.02*C7, slow-mo boyunca uzar).
    atak = np.minimum(t / 0.002, 1.0)
    f_a6 = su.midi_hz(93)
    f_c7 = su.midi_hz(96)
    ting = (
        0.55 * np.sin(2.0 * np.pi * f_a6 * t) * np.exp(-t / 0.18)
        + 0.62 * np.sin(2.0 * np.pi * f_c7 * t) * np.exp(-t / 0.20)
        + 0.22 * np.sin(2.0 * np.pi * (f_c7 * 2.02) * t) * np.exp(-t / 0.09)
    ) * atak
    x += ting * 0.68

    # 3) 0 ms kısa 55 ms kıvılcım atağı.
    n_k = int(round(0.06 * SR))
    g = su.suzgec("highpass", su.gurultu(0.06), 4500.0, 0.7)
    z_k = su.Zarf().set(0.0, 1.0).exp(0.055, 0.001).ornekle(n_k)
    x[:n_k] += g * z_k * 0.42

    return tepeye_olcekle(x, -3.0, sonme_sn=0.025)


def uret() -> dict[str, np.ndarray]:
    os.makedirs(KLASOR, exist_ok=True)
    dosyalar: dict[str, np.ndarray] = {}
    for m in BAS_NOTALARI:
        dosyalar[f"bas_{m}"] = bas_uret(m)
    dosyalar["parilti"] = parilti_uret()
    dosyalar["kirilma"] = kirilma_uret()
    for s in (1, 2, 3):
        dosyalar[f"katman_{s}"] = katman_uret(s)
    for no in range(1, 6):
        dosyalar[f"seri_basamak_{no}"] = seri_basamak_uret(no)
    dosyalar["kil_payi"] = kil_payi_uret()

    for ad, x in dosyalar.items():
        su.yaz(os.path.join(KLASOR, ad + ".ogg"), x, ogg=True)
    print(f"{len(dosyalar)} katman sesi yazıldı: {os.path.abspath(KLASOR)}")
    return dosyalar


def dinleme_birlestir(dosyalar: dict[str, np.ndarray]) -> list[tuple[str, float, float]]:
    """Kilit sesleri sırayla 0.55 sn sessizlikle tek WAV dosyasında birleştirir."""
    sira = ["katman_1", "katman_2", "katman_3", "seri_basamak_1", "kirilma", "kil_payi", "bas_45", "parilti"]
    ara = np.zeros(int(round(0.55 * SR)), dtype=np.float32)
    parcalar: list[np.ndarray] = []
    zamanlar: list[tuple[str, float, float]] = []
    imlec = 0.0
    for ad in sira:
        x = dosyalar[ad].astype(np.float32)
        sure = len(x) / float(SR)
        zamanlar.append((ad, imlec, sure))
        parcalar.append(x)
        parcalar.append(ara)
        imlec += sure + 0.55
    birlesik = np.concatenate(parcalar)
    os.makedirs(os.path.dirname(DINLE_YOLU), exist_ok=True)
    sf.write(DINLE_YOLU, birlesik, SR, subtype="PCM_16")
    print(f"Birleştirilmiş önizleme yazıldı: {os.path.abspath(DINLE_YOLU)}")
    for ad, bas, sure in zamanlar:
        print(f"  {bas:5.2f} sn  {ad:<16} ({sure:.2f} sn)")
    return zamanlar


if __name__ == "__main__":
    uretilen = uret()
    if "--dinle" in sys.argv:
        dinleme_birlestir(uretilen)

"""Fiyuv sesi için dinlenip seçilecek çeşitler (PLAN.md §15, Adım 3).

Kullanım:  python araclar/ses_denemeleri.py  →  build/ses_deneme/*.wav (git'e girmez)

Her dosya: önce tek ses, kısa sessizlik, sonra oyundaki gibi art arda birkaç tane (perdesi
biraz değişerek). Kullanıcı tablette dinleyip seçer; seçilen çeşit ses_uret.py'ye taşınır.
"""
from pathlib import Path

import numpy as np

from ses_uret import ORNEK_HIZI, bant_suzgeci, zarf

KLASOR = Path(__file__).resolve().parent.parent / "build" / "ses_deneme"
rng = np.random.default_rng(11)


def _n(sure):
    return int(sure * ORNEK_HIZI)


def _gurultu(n, merkez, q, kat=2):
    x = rng.standard_normal(n)
    for _ in range(kat):
        x = bant_suzgeci(x, merkez, q=q)
    return x / np.max(np.abs(x))


def _ton(hz):
    return np.sin(2 * np.pi * np.cumsum(hz) / ORNEK_HIZI)


def _alcak_gecir(x, kesim_hz):
    """Tek kutuplu alçak geçiren süzgeç (iki kat)."""
    a = 1 - np.exp(-2 * np.pi * kesim_hz / ORNEK_HIZI)
    for _ in range(2):
        y = np.zeros_like(x)
        onceki = 0.0
        for i, v in enumerate(x):
            onceki += a * (v - onceki)
            y[i] = onceki
        x = y
    return x


# --- Normal ok ---

def yumusak_ruzgar():
    """Geniş bantlı, kalın, yumuşak bir rüzgar: 'fuuv'."""
    n = _n(0.30)
    t = np.linspace(0, 1, n)
    return _gurultu(n, 1400 * (350 / 1400) ** (t ** 0.7), q=1.2) * zarf(n, 0.25, 0.4, 4.0)


def savurma():
    """Sopa savurur gibi kısa 'vşş': ortada yükselip geçen bir hava sesi."""
    n = _n(0.20)
    t = np.linspace(0, 1, n)
    merkez = 800 + 1400 * np.sin(np.pi * t) ** 2 * (1 - 0.3 * t)
    return _gurultu(n, merkez, q=2.5) * zarf(n, 0.35, 0.5, 5.0)


def kisa_su():
    """Çok kısa, nefes gibi hafif bir 'şu'."""
    n = _n(0.14)
    t = np.linspace(0, 1, n)
    return _gurultu(n, 2600 * (1600 / 2600) ** t, q=1.2) * zarf(n, 0.1, 0.18, 5.0)


def tok_fup():
    """Dart atılır gibi kısa, tok 'fup': alçalan bir ton ve biraz hava."""
    n = _n(0.13)
    t = np.linspace(0, 1, n)
    ton = _ton(380 * (140 / 380) ** t)
    hava = _gurultu(n, 900 * (400 / 900) ** t, q=1.5)
    return (ton + 0.4 * hava) * zarf(n, 0.06, 0.12, 4.0)


def yay_tingi():
    """Yaydan çıkan ok: kısa bir yay teli 'tıng'ı ve ardından küçük bir savurma."""
    n = _n(0.35)
    frekans = 180.0
    periyot = int(ORNEK_HIZI / frekans)
    tel = np.zeros(n)
    tel[:periyot] = rng.uniform(-1, 1, periyot)
    for i in range(periyot + 1, n):  # Karplus-Strong tel benzetimi
        tel[i] = 0.5 * (tel[i - periyot] + tel[i - periyot - 1]) * 0.994
    tel = _alcak_gecir(tel, 1800.0)  # Telin sert, tiz başlangıcını yumuşat.
    tel *= np.exp(-np.linspace(0, 6, n)) * np.clip(np.arange(n) / _n(0.004), 0, 1)
    tel /= np.max(np.abs(tel))
    hava = np.zeros(n)
    s = savurma()[: n - _n(0.03)]
    hava[_n(0.03): _n(0.03) + len(s)] = s
    return 0.8 * tel + 0.6 * hava


# --- Girdap ---

def donen_ruzgar():
    """Kalın, yumuşak rüzgar; yavaşça (saniyede 4 kez) kabarıp iner."""
    sure = 0.5
    n = _n(sure)
    t = np.linspace(0, 1, n)
    dalga = np.sin(2 * np.pi * 4.0 * t * sure)
    merkez = 1100 * (400 / 1100) ** t * (1 + 0.25 * dalga)
    return _gurultu(n, merkez, q=1.5) * (1 + 0.3 * dalga) * zarf(n, 0.15, 0.35, 3.0)


def tek_tur():
    """Tek, yumuşak bir dönüş: 'vuuuı-uv' — bir kez yükselip iner."""
    n = _n(0.45)
    t = np.linspace(0, 1, n)
    merkez = 500 + 900 * (0.5 - 0.5 * np.cos(2 * np.pi * t)) * (1 - 0.4 * t)
    return _gurultu(n, merkez, q=2.0) * zarf(n, 0.2, 0.5, 3.0)


def cift_gecis():
    """Dönen bir bıçak gibi iki savurma üst üste: 'vşu-vşu'."""
    a = savurma()
    b = _perde(savurma(), 0.85) * 0.8
    cikti = np.zeros(_n(0.17) + len(b))
    cikti[: len(a)] += a
    cikti[_n(0.17):] += b
    return cikti


# --- Dinleme dosyası ---

def _perde(x, oran):
    return np.interp(np.arange(0, len(x) - 1, oran), np.arange(len(x)), x)


def ornek(ses_uret, tekrar, aralik):
    """Tek ses + 0,7 sn sessizlik + oyundaki gibi art arda 'tekrar' kez (perde ±%12)."""
    tek = ses_uret()
    parcalar = [tek, np.zeros(_n(0.7))]
    toplam = np.zeros(_n(aralik) * tekrar + len(tek) * 2)
    for i in range(tekrar):
        s = _perde(ses_uret(), 1 + rng.uniform(-0.12, 0.12))
        toplam[_n(aralik) * i: _n(aralik) * i + len(s)] += s
    parcalar.append(toplam)
    x = np.concatenate(parcalar)
    return x / np.max(np.abs(x)) * 10 ** (-6 / 20)


CESITLER = [
    ("ok_1_yumusak_ruzgar", yumusak_ruzgar, 5, 0.14),
    ("ok_2_savurma", savurma, 5, 0.14),
    ("ok_3_kisa_su", kisa_su, 5, 0.14),
    ("ok_4_tok_fup", tok_fup, 5, 0.14),
    ("ok_5_yay_tingi", yay_tingi, 5, 0.14),
    ("girdap_A_donen_ruzgar", donen_ruzgar, 3, 0.3),
    ("girdap_B_tek_tur", tek_tur, 3, 0.3),
    ("girdap_C_cift_gecis", cift_gecis, 3, 0.3),
]

if __name__ == "__main__":
    import wave

    KLASOR.mkdir(parents=True, exist_ok=True)
    for ad, uret, tekrar, aralik in CESITLER:
        x = ornek(uret, tekrar, aralik)
        with wave.open(str(KLASOR / f"{ad}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(ORNEK_HIZI)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        print(f"{ad}.wav  {len(x) / ORNEK_HIZI:.2f} sn")

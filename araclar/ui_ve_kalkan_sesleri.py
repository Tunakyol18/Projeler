"""Paket 1 UI ses ailesi ve kalkan hareketi sesleri üreticisi.

Onaylanan HTML önizleme (build/ses_deneme/paket1_ui_kalkan_seri.html) parametrelerinin
deterministik Python/NumPy karşılığıdır.

Çalıştır:
  python araclar/ui_ve_kalkan_sesleri.py            -> 9 UI + 18 kalkan .ogg üretir
  python araclar/ui_ve_kalkan_sesleri.py --denetle  -> dosyaları ve tepe sınırını denetler
"""
import os
import sys
import zlib

import numpy as np
import soundfile as sf

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if KOK not in sys.path:
    sys.path.insert(0, KOK)

from araclar import ses_uret as su

SR = su.SR
ARAYUZ_KLASORU = os.path.join(KOK, "sesler", "arayuz")
KALKAN_KLASORU = ""
UI_SESLERI = [
    "tik_ana", "tik_ikincil", "sekme", "toggle_ac", "toggle_kapa",
    "kaydirici", "onay_satin_al", "hata_kilit", "panel_gecis",
]


def _db(db: float) -> float:
    return 10.0 ** (db / 20.0)


def _gurultu(sure: float, anahtar: str) -> np.ndarray:
    n = max(1, int(round(sure * SR)))
    rng = np.random.default_rng(zlib.crc32(anahtar.encode()))
    return rng.uniform(-1.0, 1.0, n)


def _ustel_zarf(n: int, bas: float, son: float) -> np.ndarray:
    bas = max(bas, 1e-4)
    son = max(son, 1e-4)
    oran = np.linspace(0.0, 1.0, n)
    return bas * (son / bas) ** oran


def _egik_dalga(tur: str, f_bas: float, f_son: float, gecis_sn: float, toplam_sn: float) -> np.ndarray:
    n = max(1, int(round(toplam_sn * SR)))
    t = np.arange(n) / SR
    oran = np.clip(t / max(gecis_sn, 1e-4), 0.0, 1.0)
    f_t = f_bas * (f_son / f_bas) ** oran
    faz = np.cumsum(f_t) / SR
    if tur == "sine":
        return np.sin(2.0 * np.pi * faz)
    if tur == "triangle":
        p = faz % 1.0
        return 4.0 * np.abs(p - 0.5) - 1.0
    return 2.0 * (faz % 1.0) - 1.0


def _degisen_bant(x: np.ndarray, merkez: np.ndarray, q: float) -> np.ndarray:
    y = np.zeros_like(x)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(len(x)):
        b, a = su._biquad("bandpass", float(merkez[i]), q)
        v = b[0] * x[i] + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1, y2, y1 = x1, x[i], y1, v
        y[i] = v
    return y


def _temizle(x: np.ndarray, hedef_tepe_db: float, sonme_sn: float = 0.006) -> np.ndarray:
    x = x.astype(np.float64)
    x = x - float(np.mean(x))
    m = min(len(x), max(4, int(round(sonme_sn * SR))))
    x[-m:] *= np.linspace(1.0, 0.0, m)
    tepe = float(np.max(np.abs(x)))
    if tepe > 1e-9:
        x = x / tepe * _db(hedef_tepe_db)
    return np.clip(x, -0.95, 0.95)


# --- 1. UI SES AİLESİ ---

def _ui_tik_ana() -> np.ndarray:
    n = int(round(0.050 * SR))
    x = np.zeros(n)
    ng = int(round(0.022 * SR))
    g = su.suzgec("bandpass", _gurultu(0.022, "ui/tik_ana"), 2400.0, 2.2)
    x[:ng] += g * _ustel_zarf(ng, 0.22, 0.001)
    no = int(round(0.046 * SR))
    o = _egik_dalga("sine", 640.0, 260.0, 0.040, 0.046)
    x[:no] += o * _ustel_zarf(no, 0.28, 0.001)
    return _temizle(x, -6.0)


def _ui_tik_ikincil() -> np.ndarray:
    n = int(round(0.034 * SR))
    x = np.zeros(n)
    ng = int(round(0.015 * SR))
    g = su.suzgec("bandpass", _gurultu(0.015, "ui/tik_ikincil"), 3100.0, 2.8)
    x[:ng] += g * _ustel_zarf(ng, 0.16, 0.001)
    no = int(round(0.030 * SR))
    o = _egik_dalga("sine", 880.0, 440.0, 0.026, 0.030)
    x[:no] += o * _ustel_zarf(no, 0.16, 0.001)
    return _temizle(x, -9.0)


def _ui_sekme() -> np.ndarray:
    n = int(round(0.080 * SR))
    x = np.zeros(n)
    ng = int(round(0.075 * SR))
    merkez = _ustel_zarf(ng, 900.0, 2400.0)
    g = _degisen_bant(_gurultu(0.075, "ui/sekme"), merkez, 2.0)
    z = su.Zarf(0.001).lin(0.012, 0.14).exp(0.074, 0.001).ornekle(ng)
    x[:ng] += g * z
    no = int(round(0.070 * SR))
    o = _egik_dalga("triangle", su.midi_hz(69), su.midi_hz(76), 0.055, 0.070)
    x[:no] += o * _ustel_zarf(no, 0.11, 0.001)
    return _temizle(x, -10.0)


def _ui_toggle(ac: bool) -> np.ndarray:
    sure = 0.115 if ac else 0.110
    f0, f1 = (su.midi_hz(76), su.midi_hz(81)) if ac else (su.midi_hz(81), su.midi_hz(76))
    o = _egik_dalga("triangle", f0, f1, 0.095, sure)
    o = su.suzgec("lowpass", o, 2800.0 if ac else 1600.0, 0.7)
    z = su.Zarf(0.001).lin(0.008, 0.22 if ac else 0.19).exp(sure - 0.002, 0.001).ornekle(len(o))
    return _temizle(o * z, -8.0 if ac else -9.5)


def _ui_kaydirici() -> np.ndarray:
    o = _egik_dalga("sine", 1320.0, 880.0, 0.015, 0.018)
    return _temizle(o * _ustel_zarf(len(o), 0.08, 0.001), -15.0, sonme_sn=0.003)


def _ui_onay_satin_al() -> np.ndarray:
    n = int(round(0.42 * SR))
    x = np.zeros(n)
    notalar = [(69, 0.0, 0.14, 0.16), (76, 0.065, 0.14, 0.16), (81, 0.130, 0.26, 0.22)]
    for midi, bas, dur, amp in notalar:
        k = int(round((dur + 0.02) * SR))
        t = np.arange(k) / SR
        o1 = np.sin(2.0 * np.pi * su.midi_hz(midi) * t)
        p = (su.midi_hz(midi + 12) * t) % 1.0
        o2 = 4.0 * np.abs(p - 0.5) - 1.0
        z = su.Zarf(0.001).lin(0.006, amp).exp(dur + 0.018, 0.001).ornekle(k)
        i0 = int(round(bas * SR))
        i1 = min(n, i0 + k)
        x[i0:i1] += (o1[: i1 - i0] + 0.25 * o2[: i1 - i0]) * z[: i1 - i0]
    return _temizle(x, -6.0, sonme_sn=0.015)


def _ui_hata_kilit() -> np.ndarray:
    n = int(round(0.22 * SR))
    x = np.zeros(n)
    for idx, f in enumerate([290.0, 215.0]):
        i0 = int(round(idx * 0.085 * SR))
        o = _egik_dalga("triangle", f, f * 0.82, 0.080, 0.095)
        o = su.suzgec("lowpass", o, 780.0, 0.7)
        z = su.Zarf(0.001).lin(0.006, 0.24).exp(0.092, 0.001).ornekle(len(o))
        i1 = min(n, i0 + len(o))
        x[i0:i1] += (o * z)[: i1 - i0]
    return _temizle(x, -7.5, sonme_sn=0.010)


def _ui_panel_gecis() -> np.ndarray:
    n = int(round(0.22 * SR))
    t = np.arange(n) / SR
    merkez = np.where(
        t < 0.14,
        420.0 * (1950.0 / 420.0) ** np.clip(t / 0.14, 0.0, 1.0),
        1950.0 * (680.0 / 1950.0) ** np.clip((t - 0.14) / 0.08, 0.0, 1.0),
    )
    g = _degisen_bant(_gurultu(0.22, "ui/panel_gecis"), merkez, 1.6)
    z = su.Zarf(0.001).lin(0.045, 0.16).exp(0.218, 0.001).ornekle(n)
    return _temizle(g * z, -11.0, sonme_sn=0.012)


# --- 2. KALKAN HAREKETİ SESLERİ (3'er mikro varyasyon) ---

def _kalkan_varsayilan(v: int) -> np.ndarray:
    n = int(round(0.042 * SR))
    merkez = _ustel_zarf(n, 1750.0 + v * 160.0, 3200.0 + v * 180.0)
    g = _degisen_bant(_gurultu(0.042, f"kalkan/varsayilan_{v}"), merkez, 1.8)
    z = su.Zarf(0.001).lin(0.006, 0.11).exp(0.040, 0.001).ornekle(n)
    x = g * z
    no = int(round(0.026 * SR))
    o = _egik_dalga("sine", 520.0 + v * 25.0, 290.0, 0.022, 0.026)
    x[:no] += o * _ustel_zarf(no, 0.055, 0.001)
    return _temizle(x, -6.0)


def _kalkan_katana(v: int) -> np.ndarray:
    n = int(round(0.052 * SR))
    merkez = _ustel_zarf(n, 3400.0 + v * 220.0, 5600.0 + v * 250.0)
    g = _degisen_bant(_gurultu(0.052, f"kalkan/katana_{v}"), merkez, 6.5)
    z = su.Zarf(0.001).lin(0.005, 0.14).exp(0.050, 0.001).ornekle(n)
    x = g * z
    no = int(round(0.046 * SR))
    o = _egik_dalga("sine", 2950.0 + v * 90.0, 4100.0, 0.036, 0.046)
    x[:no] += o * _ustel_zarf(no, 0.045, 0.001)
    return _temizle(x, -6.0)


def _kalkan_simsek(v: int) -> np.ndarray:
    n = int(round(0.035 * SR))
    g = su.suzgec("highpass", _gurultu(0.035, f"kalkan/simsek_{v}"), 4200.0 + v * 260.0, 0.7)
    z = su.Zarf(0.15).exp(0.012, 0.015).lin(0.017, 0.09).exp(0.034, 0.001).ornekle(n)
    return _temizle(g * z, -6.0)


def _kalkan_alev(v: int) -> np.ndarray:
    n = int(round(0.055 * SR))
    t = np.arange(n) / SR
    f0 = 420.0 + v * 40.0
    f1 = 1250.0 + v * 80.0
    merkez = np.where(
        t < 0.022,
        f0 * (f1 / f0) ** np.clip(t / 0.022, 0.0, 1.0),
        f1 * (500.0 / f1) ** np.clip((t - 0.022) / 0.033, 0.0, 1.0),
    )
    g = _degisen_bant(_gurultu(0.055, f"kalkan/alev_{v}"), merkez, 1.5)
    z = su.Zarf(0.001).lin(0.009, 0.18).exp(0.053, 0.001).ornekle(n)
    return _temizle(g * z, -5.5)


def _kalkan_kristal(v: int) -> np.ndarray:
    n = int(round(0.048 * SR))
    t = np.arange(n) / SR
    base = [2637.0, 3520.0, 4186.0][v % 3]
    z = su.Zarf(0.001).lin(0.004, 1.0).exp(0.046, 0.001).ornekle(n)
    x = (0.075 * np.sin(2.0 * np.pi * base * t) + 0.035 * np.sin(2.0 * np.pi * base * 1.503 * t)) * z
    return _temizle(x, -7.5)


def _kalkan_patron(v: int) -> np.ndarray:
    n = int(round(0.050 * SR))
    o = _egik_dalga("triangle", 240.0 + v * 15.0, 95.0, 0.044, 0.050)
    x = o * _ustel_zarf(n, 0.17, 0.001)
    ng = int(round(0.020 * SR))
    g = su.suzgec("bandpass", _gurultu(0.020, f"kalkan/patron_{v}"), 1400.0 + v * 120.0, 2.5)
    x[:ng] += g * _ustel_zarf(ng, 0.09, 0.001)
    return _temizle(x, -5.5)


_KALKAN_URETICILER = {
    "varsayilan": _kalkan_varsayilan,
    "katana": _kalkan_katana,
    "simsek": _kalkan_simsek,
    "alev": _kalkan_alev,
    "kristal": _kalkan_kristal,
    "patron": _kalkan_patron,
}


def uret() -> None:
    os.makedirs(ARAYUZ_KLASORU, exist_ok=True)
    ui_map = {
        "tik_ana": _ui_tik_ana(),
        "tik_ikincil": _ui_tik_ikincil(),
        "sekme": _ui_sekme(),
        "toggle_ac": _ui_toggle(True),
        "toggle_kapa": _ui_toggle(False),
        "kaydirici": _ui_kaydirici(),
        "onay_satin_al": _ui_onay_satin_al(),
        "hata_kilit": _ui_hata_kilit(),
        "panel_gecis": _ui_panel_gecis(),
    }
    for ad, x in ui_map.items():
        su.yaz(os.path.join(ARAYUZ_KLASORU, ad + ".ogg"), x, ogg=True)
    print(f"{len(ui_map)} UI sesi üretildi.")


def denetle() -> int:
    hatalar = []
    beklenen = [os.path.join(ARAYUZ_KLASORU, ad + ".ogg") for ad in UI_SESLERI]
    for yol in beklenen:
        if not os.path.exists(yol):
            hatalar.append(f"Eksik: {yol}")
            continue
        x, sr = sf.read(yol)
        if sr != SR or len(x) < 200:
            hatalar.append(f"Bozuk süre/sr: {yol}")
        tepe = float(np.max(np.abs(x)))
        if tepe > 0.96 or tepe < 0.01:
            hatalar.append(f"Tepe aralık dışı ({tepe:.3f}): {yol}")
    if hatalar:
        for h in hatalar:
            print("HATA:", h)
        return 1
    print(f"DENETIM GECTI ({len(beklenen)} dosya)")
    return 0


if __name__ == "__main__":
    if "--denetle" in sys.argv:
        sys.exit(denetle())
    uret()

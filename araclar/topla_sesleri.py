"""Görevlerden mavi ok toplama sesleri (2026-12-13).

Ayrı bir "ödül" ses ailesi: oyunun blok notalarından farklı, parlak çan/jeton tınısı.
Çalıştır: python araclar/topla_sesleri.py  →  sesler/arayuz/topla_*.ogg
(ses_uret.py'den bağımsızdır; çekirdek müziklerine dokunmaz.)
"""
import os
import numpy as np
import soundfile as sf

SR = 44100
KLASOR = os.path.join(os.path.dirname(__file__), "..", "sesler", "arayuz")
TEPE = 10 ** (-3 / 20)            # Tepe −3 dBFS.
# La minör pentatonik yükselen: A5 C6 D6 E6 G6 A6 C7 D7 (i. varış → topla_i).
VARIS_NOTALARI = [81, 84, 86, 88, 91, 93, 96, 98]
SON_AKOR = [81, 85, 88, 93]       # La majör: A5 C#6 E6 A6.
RNG = np.random.default_rng(13)


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def zaman(sure):
    return np.arange(int(SR * sure)) / SR


def yuksek_geciren(x, f):
    # Tek kutuplu basit yüksek geçiren (pırıltı gürültüsü için yeter).
    a = np.exp(-2 * np.pi * f / SR)
    y = np.zeros_like(x)
    onceki_x = onceki_y = 0.0
    for i, v in enumerate(x):
        onceki_y = a * (onceki_y + v - onceki_x)
        onceki_x = v
        y[i] = onceki_y
    return y


def ding(midi, sonme=0.28, sure=None):
    """Parlak çan: f + 2f + 3.01f, 2 ms atak, üstel sönme, başta küçük perde kayışı, üstünde pırıltı."""
    f = hz(midi)
    sure = sure or sonme * 4
    t = zaman(sure)
    kayis = f * (0.97 + 0.03 * np.minimum(t / 0.010, 1.0))
    faz = 2 * np.pi * np.cumsum(kayis) / SR
    atak = np.minimum(t / 0.002, 1.0)
    zarf = atak * np.exp(-t / sonme)
    ust_zarf = atak * np.exp(-t / (sonme * 0.45))  # Üst kısmîler daha çabuk söner: "ding" sonra yumuşar.
    x = np.sin(faz) * zarf + (0.35 * np.sin(2 * faz) + 0.15 * np.sin(3.01 * faz)) * ust_zarf
    n = int(SR * 0.025)
    piril = yuksek_geciren(RNG.uniform(-1, 1, n), 6000) * np.linspace(1, 0, n) ** 2
    x[:n] += 0.12 * piril / max(np.abs(piril).max(), 1e-9)
    return x


def yanki(x, sure=0.6, karisim=0.18):
    n = int(SR * sure)
    ir = RNG.uniform(-1, 1, n) * (1 - np.arange(n) / n) ** 3
    ir /= np.sqrt((ir ** 2).sum())
    islak = np.convolve(x, ir)[: len(x) + n]
    islak = np.pad(islak, (0, len(x) + n - len(islak)))
    kuru = np.concatenate([x, np.zeros(n)])
    return kuru + karisim * islak


def normal(x, duzey=1.0):
    x = x - x.mean()
    m = min(len(x), int(0.01 * SR))
    x[len(x) - m:] *= np.linspace(1, 0, m)
    return x / max(np.abs(x).max(), 1e-9) * TEPE * duzey


def yaz(ad, x):
    os.makedirs(KLASOR, exist_ok=True)
    sf.write(os.path.join(KLASOR, ad + ".ogg"), x.astype(np.float32), SR, format="OGG", subtype="VORBIS")


def varis(i):
    return normal(yanki(ding(VARIS_NOTALARI[i]), 0.4, 0.12), 0.8)


def son():
    sure = 1.6
    x = np.zeros(int(SR * sure))
    for j, m in enumerate(SON_AKOR):
        d = ding(m, sonme=0.9, sure=sure - j * 0.035)
        bas = int(SR * j * 0.035)
        x[bas: bas + len(d)] += d * (0.8 + 0.1 * j)
    t = zaman(sure)
    x += 0.3 * np.sin(2 * np.pi * hz(69) * t) * np.minimum(t / 0.01, 1.0) * np.exp(-t / 0.6)
    return normal(yanki(x, 0.8, 0.22), 1.0)


def patla():
    t = zaman(0.09)
    f = 300 + 600 * np.exp(-t / 0.015)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.025)
    g = RNG.uniform(-1, 1, len(t)) * np.exp(-t / 0.01)
    x += 0.25 * (g - np.convolve(g, np.ones(8) / 8, "same"))
    return normal(x, 0.7)


def firlat():
    sure = 0.26
    t = zaman(sure)
    g = RNG.uniform(-1, 1, len(t))
    # Kesimi yükselen gürültü: hareketli ortalama penceresi daralır (alçaktan tize süpürür).
    y = np.zeros_like(g)
    for i in range(len(g)):
        p = int(40 - 36 * (i / len(g)))
        y[i] = g[max(0, i - p): i + 1].mean()
    zarf = np.sin(np.pi * np.minimum(t / sure, 1.0)) ** 1.5
    return normal(y * zarf, 0.45)


if __name__ == "__main__":
    for i in range(8):
        yaz("topla_%d" % (i + 1), varis(i))
    yaz("topla_son", son())
    yaz("topla_patla", patla())
    yaz("topla_firlat", firlat())
    print("11 ses yazıldı:", os.path.abspath(KLASOR))

"""Rush E modu: MIDI'den piyano sesleri üretir (rush_e/*.ogg).

Kullanım: python araclar/rush_e_ses.py   (Projeler kökünden; önce rush_e_harita.py çalışmış olmalı)
Çıktı: nota_<midi>.ogg (ok perdeleri), eslik.ogg, hayalet.ogg, dinle.wav (mükemmel oyun önizlemesi).
"""
import json
import os
import sys

import numpy as np
import soundfile as sf

sys.path.insert(0, os.path.dirname(__file__))
import rush_e_dls
from rush_e_midi import oku

SR = 44100
KOK = os.path.join(os.path.dirname(__file__), "..")
KAOS_PARCASI = 11       # eşlikte kısık
KAOS_DB = -18.0
HAYALET_DB = -3.0
ESLIK_PARCALARI = [1, 3, 4, 5, 6, 7]
NOTA_SURESI = 0.9       # Ok notası dosyası (sn): kısa, çabuk söner; hızlı serilerde bulanıklaşmaz.
EN_UZUN = 1.2           # Eşlik/hayalet notasının en uzun sesi (sn).
HARMONIK_SAYISI = 10
_onbellek = {}
_rng = np.random.default_rng(7)


_bolgeler = None
PROGRAM = 0  # gm.dls enstrüman numarası: 0 piyano, 24 naylon gitar, 25 çelik gitar.


def _bolge_bul(perde):
    global _bolgeler
    if _bolgeler is None:
        _bolgeler = rush_e_dls.piyano_yukle(program=PROGRAM)
        for r in _bolgeler:  # Her bölge aynı düzeye getirilir.
            tepe = np.abs(r["ornek"]).max()
            r["ornek"] = r["ornek"] / (tepe if tepe > 0 else 1.0)
    for r in _bolgeler:
        if r["alt"] <= perde <= r["ust"]:
            return r
    return _bolgeler[0] if perde < _bolgeler[0]["alt"] else _bolgeler[-1]


def _sentez(ad, perde, sure_sn, velocity):
    """Sentez enstrümanları (phonk): "kovboy" = 808 cowbell (iki kare dalga, oran ~1,48, hızlı sönüm),
    "808" = sinüs bas (başta perde düşüşü, hafif distortion)."""
    n = int(round(sure_sn * SR))
    t = np.arange(n) / SR
    f0 = 440.0 * 2 ** ((perde - 69) / 12)
    if ad == "kovboy":
        x = np.zeros(n)
        for f in (f0, f0 * 1.4815):
            for h in range(1, 40, 2):  # Kare dalga: tek harmonikler, 12 kHz altı (örtüşme yok).
                if f * h < 12000:
                    x += np.sin(2 * np.pi * f * h * t) / h
        x *= 0.6 * np.exp(-t / 0.05) + 0.4 * np.exp(-t / 0.3)  # Vuruş + çınlama kuyruğu.
        x = np.tanh(x * 1.6)
    else:  # "808"
        f = f0 * (1.0 + 1.0 * np.exp(-t / 0.03))
        x = np.sin(2 * np.pi * np.cumsum(f) / SR)
        x = np.tanh(x * 2.2) * np.exp(-t / max(sure_sn * 0.6, 0.15))
    x = x * np.minimum(t / 0.001, 1.0) * np.clip((sure_sn - t) / 0.03, 0.0, 1.0)
    tepe = np.abs(x).max()
    if tepe > 0:
        x *= (0.25 + 0.5 * velocity / 127.0) / tepe
    return x


def piyano_notasi(perde, sure_sn, velocity):
    if isinstance(PROGRAM, str):
        anahtar = (PROGRAM, perde, round(sure_sn * 20), velocity // 8)
        if anahtar not in _onbellek:
            _onbellek[anahtar] = _sentez(PROGRAM, perde, sure_sn, velocity)
        return _onbellek[anahtar]
    return _sample_notasi(perde, sure_sn, velocity)


def _sample_notasi(perde, sure_sn, velocity):
    """Mono piyano notası: Windows gm.dls'in GM piyano örnekleri (bölgeye göre perde kaydırılır, kısa
    döngüyle uzatılır), perdeye bağlı sönüm, kısa atak, hızlı bırakma. Tepe ~0.25–0.75."""
    anahtar = (perde, round(sure_sn * 20), velocity // 8)
    if anahtar in _onbellek:
        return _onbellek[anahtar]
    r = _bolge_bul(perde)
    n = int(round(sure_sn * SR))
    t = np.arange(n) / SR
    oran = 2.0 ** ((perde - r["kok"]) / 12.0 - r["ince_cent"] / 1200.0)
    konum = np.arange(n) * oran * r["sr"] / SR
    ornek = r["ornek"]
    if r["dongu"] is not None:
        lb, lu = r["dongu"]
        sonra = konum >= lb + lu
        konum = np.where(sonra, lb + np.mod(konum - lb, lu), konum)
    ok = konum < len(ornek) - 1
    x = np.where(ok, np.interp(konum, np.arange(len(ornek)), ornek), 0.0)
    f0 = 440.0 * 2 ** ((perde - 69) / 12)
    tau = float(np.clip(0.45 * (261.6 / f0) ** 0.5, 0.2, 1.4))
    atak = np.minimum(t / 0.001, 1.0)
    birak = np.clip((sure_sn - t) / 0.03, 0.0, 1.0)
    x = x * np.exp(-t / tau) * atak * birak
    tepe = np.abs(x).max()
    if tepe > 0:
        x *= (0.25 + 0.5 * velocity / 127.0) / tepe
    _onbellek[anahtar] = x
    return x


def _tampon(notalar, sure, db=0.0):
    tampon = np.zeros(int((sure + EN_UZUN + 0.5) * SR))
    g = 10 ** (db / 20)
    for baslangic, bitis, perde, vel in notalar:
        if not 21 <= perde <= 108:
            continue
        s = float(np.clip(bitis - baslangic + 0.05, 0.1, EN_UZUN))
        x = piyano_notasi(perde, s, vel) * g
        i = int(baslangic * SR)
        tampon[i:i + len(x)] += x[:len(tampon) - i]
    return tampon


def _bitir(x):
    # Yoğun yerlerde ezilmesin: tepe yerine %99,5'lik dilime göre ölçekle, kalanı yumuşakça sınırla.
    ref = np.percentile(np.abs(x), 99.5)
    if ref > 0:
        x = x / ref * 0.7
    return np.tanh(x) * 0.9


def _yaz(yol, x, sure=None):
    if sure is not None:
        x = x[:int(sure * SR)]
    x = x.astype(np.float32)
    # Windows'ta libsndfile uzun diziyi tek seferde Vorbis'e yazarken yığın taşırıyor: parça parça yaz.
    with sf.SoundFile(yol, "w", samplerate=SR, channels=1, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(x), 8192):
            f.write(x[i:i + 8192])


def uret(midi_yolu, cikti):
    h = json.load(open(os.path.join(cikti, "harita.json")))
    izler, sure = oku(midi_yolu)
    os.makedirs(cikti, exist_ok=True)
    for p in sorted({o["nota"] for o in h["oklar"]}):
        _yaz(os.path.join(cikti, "nota_%d.ogg" % p), piyano_notasi(p, NOTA_SURESI, 110) * 1.2)
    eslik = np.zeros(int((sure + EN_UZUN + 0.5) * SR))
    for k in ESLIK_PARCALARI:
        eslik += _tampon([(a.baslangic_sn, a.bitis_sn, a.perde, a.velocity) for a in izler[k]], sure)
    eslik += _tampon([(a.baslangic_sn, a.bitis_sn, a.perde, a.velocity) for a in izler[KAOS_PARCASI]], sure, KAOS_DB)
    eslik = _bitir(eslik)
    hayalet = _bitir(_tampon([(a, b, p, v) for a, b, p, v in h["hayalet_notalari"]], sure, HAYALET_DB)) * 0.9
    _yaz(os.path.join(cikti, "eslik.ogg"), eslik, sure)
    _yaz(os.path.join(cikti, "hayalet.ogg"), hayalet, sure)
    oklar = _tampon([(o["zaman"], o["zaman"] + 0.5, o["nota"], 110) for o in h["oklar"]], sure) * 1.2
    karisim = eslik[:len(oklar)] * 0.7 + hayalet[:len(oklar)] * 0.7 + oklar
    sf.write(os.path.join(cikti, "dinle.wav"), np.tanh(karisim[:30 * SR]).astype(np.float32), SR)


if __name__ == "__main__":
    uret(os.path.join(KOK, "rush_e_real.mid"), os.path.join(KOK, "rush_e"))
    print("tamam")

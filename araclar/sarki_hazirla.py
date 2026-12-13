"""Bir şarkıdan karaoke tarzı Rush E haritası + sesleri üretir (Demucs + Basic Pitch çıktılarından).

Kullanım: python araclar/sarki_hazirla.py <ad> <melodi_parcasi: vocals|other> [--genlik-esigi 0.35]
Önce: sarki_wav.py → demucs → sarki_notala.py (sarkilar/notalar/<ad>_<parça>.json).
Varsayılan (nota modu, Piano Tiles gibi): oklar enstrüman örneğiyle temiz nota çalar.
  Seçenekler: --program N (gm.dls enstrümanı: 0 piyano, 24 naylon gitar, 25 çelik gitar)
  Çıktı: rush_e/<ad>/{harita.json, eslik.ogg (melodisiz şarkı), hayalet.ogg (oksuz notalar), nota_*.ogg, dinle.wav}
--karaoke: oklar şarkının gerçek melodi kaydından parça açar.
  Çıktı: rush_e/<ad>/{harita.json, eslik.ogg, melodi.ogg}
"""
import json
import os
import sys

import numpy as np
import soundfile as sf

sys.path.insert(0, os.path.dirname(__file__))
import rush_e_harita as H
import rush_e_ses as S
from rush_e_midi import Nota

KOK = os.path.join(os.path.dirname(__file__), "..")
SR = S.SR
BOLUM_ORANLARI = [0.0, 0.45, 0.72]
EN_UZUN_DILIM = 3.0  # Bir okun açtığı melodi parçasının en uzun süresi (sn).


def notalari_yukle(ad, parca, genlik_esigi):
    ham = json.load(open(os.path.join(KOK, "sarkilar", "notalar", "%s_%s.json" % (ad, parca))))
    return [Nota(b, s, p, int(np.clip(g * 127, 40, 127))) for b, s, p, g in ham if g >= genlik_esigi and s - b >= 0.06]


def stem_oku(ad, parca):
    x, sr = sf.read(os.path.join(KOK, "sarkilar", "demucs", "htdemucs", ad, parca + ".wav"))
    assert sr == SR, sr
    return x if x.ndim == 2 else np.stack([x, x], axis=1)


def _yaz_stereo(yol, x, sure):
    x = x[:int(sure * SR)].astype(np.float32)
    with sf.SoundFile(yol, "w", samplerate=SR, channels=2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(x), 8192):  # Windows'ta tek seferde yazmak yığın taşırıyor.
            f.write(x[i:i + 8192])


def uret(ad, melodi, genlik_esigi=0.35, karaoke=False, program=0):
    notalar = notalari_yukle(ad, melodi, genlik_esigi)
    stemler = {p: stem_oku(ad, p) for p in ("vocals", "other", "bass", "drums")}
    sure = len(stemler["vocals"]) / SR
    cikti = os.path.join(KOK, "rush_e", ad)
    os.makedirs(cikti, exist_ok=True)
    h = H.harita_uret([notalar], sure, [sure * o for o in BOLUM_ORANLARI], 0)
    oklar = h["oklar"]
    eslik = sum(v for k, v in stemler.items() if k != melodi)
    if karaoke:
        _karaoke_yaz(h, oklar, sure, cikti, eslik, stemler[melodi])
        sil = ("sarki.ogg", "hayalet.ogg", "dinle.wav")
    else:
        _nota_yaz(h, oklar, sure, cikti, eslik, program)
        sil = ("sarki.ogg", "melodi.ogg")
    for dosya in os.listdir(cikti):  # Diğer modun dosyaları ve Godot .import artıkları gider.
        if dosya.split(".import")[0] in sil or (karaoke and dosya.startswith("nota_")):
            os.remove(os.path.join(cikti, dosya))
    return h, sure, len(notalar)


def _karaoke_yaz(h, oklar, sure, cikti, eslik, melodi_ses):
    for i, o in enumerate(oklar):
        sonraki = oklar[i + 1]["zaman"] if i + 1 < len(oklar) else sure
        o["dilim"] = round(min(sonraki - o["zaman"], EN_UZUN_DILIM), 3)
    h["dilim"] = True
    h["giris"] = oklar[0]["zaman"] if oklar else 0.0  # İlk oktan önceki giriş kendiliğinden açık çalar.
    json.dump(h, open(os.path.join(cikti, "harita.json"), "w"), separators=(",", ":"))
    karisim = eslik + melodi_ses
    ref = np.percentile(np.abs(karisim), 99.5)  # İkisi aynı ölçekle yazılır: birlikte orijinal denge.
    olcek = 0.7 / ref if ref > 0 else 1.0
    _yaz_stereo(os.path.join(cikti, "eslik.ogg"), np.tanh(eslik * olcek) * 0.9, sure)
    _yaz_stereo(os.path.join(cikti, "melodi.ogg"), np.tanh(melodi_ses * olcek) * 0.9, sure)


def _nota_yaz(h, oklar, sure, cikti, eslik, program):
    S.PROGRAM = program
    S._onbellek.clear()
    S._bolgeler = None
    for o in oklar:
        o.pop("dilim", None)
    h.pop("dilim", None)
    h.pop("giris", None)
    json.dump(h, open(os.path.join(cikti, "harita.json"), "w"), separators=(",", ":"))
    for p in sorted({o["nota"] for o in oklar}):
        S._yaz(os.path.join(cikti, "nota_%d.ogg" % p), S.piyano_notasi(p, S.NOTA_SURESI, 110) * 1.2)
    mono = eslik.mean(axis=1)
    S._yaz(os.path.join(cikti, "eslik.ogg"), S._bitir(mono), sure)
    hayalet = S._bitir(S._tampon([tuple(x) for x in h["hayalet_notalari"]], sure, S.HAYALET_DB)) * 0.9
    S._yaz(os.path.join(cikti, "hayalet.ogg"), hayalet, sure)
    nok = S._tampon([(o["zaman"], o["zaman"] + 0.5, o["nota"], 110) for o in oklar], sure) * 1.2
    n = min(len(nok), len(hayalet), len(mono))
    karisim = S._bitir(mono)[:n] * 0.7 + hayalet[:n] * 0.7 + nok[:n]
    sf.write(os.path.join(cikti, "dinle.wav"), np.tanh(karisim[:30 * SR]).astype(np.float32), SR)


if __name__ == "__main__":
    ad, melodi = sys.argv[1], sys.argv[2]
    esik = float(sys.argv[sys.argv.index("--genlik-esigi") + 1]) if "--genlik-esigi" in sys.argv else 0.35
    prog = int(sys.argv[sys.argv.index("--program") + 1]) if "--program" in sys.argv else 0
    h, sure, nn = uret(ad, melodi, esik, "--karaoke" in sys.argv, prog)
    z = [o["zaman"] for o in h["oklar"]]
    print("%s: sure %.1f sn, temiz nota %d -> ok %d (%.1f ok/sn), perde %d..%d" % (
        ad, sure, nn, len(z), len(z) / sure, min(o["nota"] for o in h["oklar"]), max(o["nota"] for o in h["oklar"])))

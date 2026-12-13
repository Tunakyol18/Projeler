"""Herhangi bir MIDI'den Rush E modu şarkısı üretir (nota modu: oklar enstrüman örneğiyle nota çalar).

Kullanım: python araclar/midi_hazirla.py <midi> <ad> [--melodi N] [--program P] [--eslik 2,3]
  --melodi N  : oklara çevrilecek MIDI parçası (varsayılan: en yüksek notalı parça)
  --program P : gm.dls enstrümanı (0 piyano, 24 naylon gitar, 12 marimba, 11 vibrafon, 10 müzik kutusu...)
  --eslik ..  : eşlikte çalacak parçalar (varsayılan: melodi dışındakiler)
  --program kovboy|808 : sentez enstrümanları (phonk cowbell, 808 bas); --eslik-program ile eşlik enstrümanı
  --ayir PERDE : melodi parçasını ikiye böl: PERDE ve üstü lead (oklar), altı bas (eşlik)
  --aralik K : ok aralıklarını K katına çıkar (zorluk düşer; 1 = Rush E, 2 = kolay, 3 = çok kolay)
  --yukselt N : lead notalarını N yarım ses yukarı al (ses ve ok perdesi)
  --dongu SN --tekrar N : kısa döngü MIDI'yi SN saniyelik döngüyle N kez tekrarla
Çıktı: rush_e/<ad>/{harita.json, eslik.ogg, hayalet.ogg, nota_*.ogg, dinle.wav}
"""
import json
import os
import sys

import numpy as np
import soundfile as sf

sys.path.insert(0, os.path.dirname(__file__))
import rush_e_harita as H
import rush_e_ses as S
from rush_e_midi import Nota, oku

KOK = os.path.join(os.path.dirname(__file__), "..")
BOLUM_ORANLARI = [0.0, 0.45, 0.72]


def _arg(ad, varsayilan=None):
    return sys.argv[sys.argv.index(ad) + 1] if ad in sys.argv else varsayilan


def uret(midi, ad, melodi=None, program=0, eslik_parcalari=None, eslik_program=None, ayir=None, dongu=None, tekrar=1, aralik=1.0, yukselt=0):
    izler, sure = oku(midi)
    H.EN_KISA_ARALIK = [g * aralik for g in (0.15, 0.13, 0.12)]
    H.KOMSU_BOSLUK, H.TERS_BOSLUK = 0.12 * aralik, 0.18 * aralik
    if ayir is not None:  # Tek parçayı lead (üst) + bas (alt) diye böl.
        kaynak = izler[melodi if melodi is not None else max((i for i, t in enumerate(izler) if t), key=lambda i: len(izler[i]))]
        izler = [[n for n in kaynak if n.perde >= ayir], [n for n in kaynak if n.perde < ayir]]
        melodi, eslik_parcalari = 0, [1]
    if yukselt and melodi is not None:
        izler[melodi] = [Nota(n.baslangic_sn, n.bitis_sn, n.perde + yukselt, n.velocity) for n in izler[melodi]]
    if dongu:
        izler = [[Nota(n.baslangic_sn + k * dongu, n.bitis_sn + k * dongu, n.perde, n.velocity) for k in range(tekrar) for n in t] for t in izler]
        sure = dongu * (tekrar - 1) + sure
    dolu = [i for i, t in enumerate(izler) if t]
    if melodi is None:  # En yüksek ortalama perdeli parça sağ el / ana melodidir.
        melodi = max(dolu, key=lambda i: np.mean([n.perde for n in izler[i]]))
    h = H.harita_uret(izler, sure, [sure * o for o in BOLUM_ORANLARI], melodi)
    cikti = os.path.join(KOK, "rush_e", ad)
    os.makedirs(cikti, exist_ok=True)
    S.PROGRAM, S._bolgeler = program, None
    S._onbellek.clear()
    json.dump(h, open(os.path.join(cikti, "harita.json"), "w"), separators=(",", ":"))
    for p in sorted({o["nota"] for o in h["oklar"]}):
        S._yaz(os.path.join(cikti, "nota_%d.ogg" % p), S.piyano_notasi(p, S.NOTA_SURESI, 110) * 1.2)
    eslik_parcalari = eslik_parcalari if eslik_parcalari is not None else [i for i in dolu if i != melodi]
    eslik = np.zeros(int((sure + S.EN_UZUN + 0.5) * S.SR))
    if eslik_program is not None:
        S.PROGRAM = eslik_program  # Eşlik başka bir enstrümanla (ör. 808 bas) çalınır.
    for k in eslik_parcalari:
        eslik += S._tampon([(a.baslangic_sn, a.bitis_sn, a.perde, a.velocity) for a in izler[k]], sure)
    S.PROGRAM = program
    eslik = S._bitir(eslik)
    hayalet = S._bitir(S._tampon([tuple(x) for x in h["hayalet_notalari"]], sure, S.HAYALET_DB)) * 0.9
    S._yaz(os.path.join(cikti, "eslik.ogg"), eslik, sure)
    S._yaz(os.path.join(cikti, "hayalet.ogg"), hayalet, sure)
    oklar = S._tampon([(o["zaman"], o["zaman"] + 0.5, o["nota"], 110) for o in h["oklar"]], sure) * 1.2
    n = min(len(oklar), len(eslik), len(hayalet))
    karisim = eslik[:n] * 0.7 + hayalet[:n] * 0.7 + oklar[:n]
    sf.write(os.path.join(cikti, "dinle.wav"), np.tanh(karisim[:30 * S.SR]).astype(np.float32), S.SR)
    return h, sure, melodi


if __name__ == "__main__":
    midi, ad = sys.argv[1], sys.argv[2]
    m = _arg("--melodi")
    e = _arg("--eslik")
    def _prog(a):
        return None if a is None else (int(a) if a.isdigit() and a != "808" else a)
    ay = _arg("--ayir")
    h, sure, melodi = uret(midi, ad, int(m) if m is not None else None, _prog(_arg("--program", "0")),
                           [int(x) for x in e.split(",")] if e else None, _prog(_arg("--eslik-program")),
                           int(ay) if ay else None, float(_arg("--dongu", 0)) or None, int(_arg("--tekrar", 1)),
                           float(_arg("--aralik", 1.0)), int(_arg("--yukselt", 0)))
    z = [o["zaman"] for o in h["oklar"]]
    print("%s: melodi parçası %d, sure %.1f sn, ok %d (%.1f ok/sn)" % (ad, melodi, sure, len(z), len(z) / sure))

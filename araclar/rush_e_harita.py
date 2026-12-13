"""Rush E modu: MIDI melodisinden ok haritası (rush_e/harita.json).

Kullanım: python araclar/rush_e_harita.py rush_e_real.mid rush_e/harita.json
Sabitler scriptler/rush_e.gd ile aynıdır (test_rush_e_harita.py karşılaştırır).
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from rush_e_midi import oku

ON_BOSLUK = 2.0
KOMSU_BOSLUK = 0.12
TERS_BOSLUK = 0.18
SIFRA_SICRAMA = 12
EN_KISA_ARALIK = [0.15, 0.13, 0.12]
BOLUM_BASLARI = [0.0, 60.0, 90.0]
BOLUM_ADLARI = ["TEK", "CIFT", "FINAL"]
MELODI_PARCASI = 2
KUME_PENCERESI = 0.02  # Bu kadar yakın başlayan notalar tek vuruştur.
PERDE_ALT, PERDE_UST = 21, 108


def _bolum(zaman, baslar):
    b = 0
    for i, bas in enumerate(baslar):
        if zaman >= bas:
            b = i
    return b


def _yon(onceki_yon, onceki_perde, perde):
    if onceki_yon is None:
        return 0
    if abs(perde - onceki_perde) >= SIFRA_SICRAMA:
        return (onceki_yon + 2) % 4
    if perde > onceki_perde:
        return (onceki_yon + 1) % 4
    if perde < onceki_perde:
        return (onceki_yon + 3) % 4
    return onceki_yon


def harita_uret(izler, sure, bolum_baslari=None, melodi_parcasi=MELODI_PARCASI):
    baslar = bolum_baslari or BOLUM_BASLARI
    melodi = sorted(izler[melodi_parcasi])
    adaylar = []   # vuruş başına en üst nota
    hayalet = []
    i = 0
    while i < len(melodi):
        j = i
        while j + 1 < len(melodi) and melodi[j + 1].baslangic_sn - melodi[i].baslangic_sn <= KUME_PENCERESI:
            j += 1
        kume = melodi[i:j + 1]
        gecerli = [x for x in kume if PERDE_ALT <= x.perde <= PERDE_UST]
        ust = max(gecerli, key=lambda x: x.perde) if gecerli else None
        for x in kume:
            if x is ust:
                adaylar.append(x)
            else:
                hayalet.append(x)
        i = j + 1
    oklar = []
    son = None  # (zaman, perde, yon)
    for x in adaylar:
        b = _bolum(x.baslangic_sn, baslar)
        if son is not None:
            if x.baslangic_sn - son[0] < EN_KISA_ARALIK[b] - 1e-9:
                hayalet.append(x)
                continue
            yon = _yon(son[2], son[1], x.perde)
            fark = (yon - son[2]) % 4
            gerek = 0.0 if fark == 0 else (TERS_BOSLUK if fark == 2 else KOMSU_BOSLUK)
            if x.baslangic_sn - son[0] < gerek - 1e-9:
                hayalet.append(x)
                continue
        else:
            yon = 0
        oklar.append({"zaman": round(x.baslangic_sn, 4), "nota": x.perde, "yon": yon, "bolum": b})
        son = (x.baslangic_sn, x.perde, yon)
    return {
        "sure": round(sure, 3),
        "on_bosluk": ON_BOSLUK,
        "bolumler": [{"ad": a, "den": d} for a, d in zip(BOLUM_ADLARI, baslar)],
        "oklar": oklar,
        "hayalet_notalari": [[round(x.baslangic_sn, 4), round(x.bitis_sn, 4), x.perde, x.velocity]
                             for x in sorted(hayalet)],
    }


if __name__ == "__main__":
    izler, sure = oku(sys.argv[1])
    h = harita_uret(izler, sure)
    os.makedirs(os.path.dirname(os.path.abspath(sys.argv[2])), exist_ok=True)
    json.dump(h, open(sys.argv[2], "w"), separators=(",", ":"))
    print("ok:", len(h["oklar"]), "hayalet:", len(h["hayalet_notalari"]), "sure:", h["sure"])

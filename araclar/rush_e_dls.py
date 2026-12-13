"""Rush E modu: Windows gm.dls (GM piyano) örneklerini okur: bölgeler (tuş aralığı, kök nota) + PCM verisi."""
import struct
import numpy as np

YOL = r"C:\Windows\System32\drivers\gm.dls"


def _parcalar(d, o, e):
    while o + 8 <= e:
        cid = d[o:o + 4]
        sz = struct.unpack("<I", d[o + 4:o + 8])[0]
        yield cid, o + 8, sz
        o += 8 + sz + (sz & 1)


def _liste_altlari(d, st, sz):
    return list(_parcalar(d, st + 4, st + sz))


def piyano_yukle(program=0, banka=0, yol=YOL):
    """-> [{"alt","ust","kok","ince_cent","atten_db","dongu":(bas,uzunluk)|None,"sr","ornek": float32[]}]"""
    d = open(yol, "rb").read()
    lins = wvpl = ptbl = None
    for cid, st, sz in _parcalar(d, 12, len(d)):
        if cid == b"LIST":
            tip = d[st:st + 4]
            if tip == b"lins":
                lins = (st, sz)
            elif tip == b"wvpl":
                wvpl = (st, sz)
        elif cid == b"ptbl":
            n = struct.unpack("<I", d[st + 4:st + 8])[0]
            ptbl = struct.unpack("<%dI" % n, d[st + 8:st + 8 + 4 * n])
    ins = None
    for cid, st, sz in _liste_altlari(d, *lins):
        if cid != b"LIST":
            continue
        alt = _liste_altlari(d, st, sz)
        insh = [x for x in alt if x[0] == b"insh"][0]
        bolge_sayisi, bnk, prg = struct.unpack("<III", d[insh[1]:insh[1] + 12])
        if prg == program and (bnk & 0x7F7F) == banka:
            ins = alt
            break
    bolgeler = []
    for cid, st, sz in ins:
        if not (cid == b"LIST" and d[st:st + 4] == b"lrgn"):
            continue
        for rc, rs, rz in _liste_altlari(d, st, sz):
            if rc != b"LIST":
                continue
            r = {"atten": 0, "kok": 60, "ince": 0, "dongu": None}
            for c, s, z in _liste_altlari(d, rs, rz):
                if c == b"rgnh":
                    a, u = struct.unpack("<HH", d[s:s + 4])
                    r["alt"], r["ust"] = a, u
                elif c == b"wlnk":
                    r["tablo"] = struct.unpack("<IIII", d[s:s + 16])[3] if False else struct.unpack("<HHII", d[s:s + 12])[3]
                elif c == b"wsmp":
                    cb, kok, ince, atten, opts, nloop = struct.unpack("<IHhiII", d[s:s + 20])
                    r["kok"], r["ince"], r["atten"] = kok, ince, atten
                    if nloop:
                        _, _, lb, lu = struct.unpack("<IIII", d[s + cb:s + cb + 16])
                        r["dongu"] = (lb, lu)
            bolgeler.append(r)
    sonuc = []
    for r in bolgeler:
        off = wvpl[0] + 4 + ptbl[r["tablo"]]
        dalga = off  # LIST 'wave' başlığı bu ofsette
        sz = struct.unpack("<I", d[dalga + 4:dalga + 8])[0]
        fmt = veri = None
        for c, s, z in _liste_altlari(d, dalga + 8, sz):
            if c == b"fmt ":
                fmt = struct.unpack("<HHIIHH", d[s:s + 16])
            elif c == b"data":
                veri = d[s:s + z]
            elif c == b"wsmp" and r["dongu"] is None:
                cb, kok, ince, atten, opts, nloop = struct.unpack("<IHhiII", d[s:s + 20])
                if nloop:
                    _, _, lb, lu = struct.unpack("<IIII", d[s + cb:s + cb + 16])
                    r["dongu"] = (lb, lu)
        ftag, kanal, sr, _, _, bit = fmt
        assert ftag == 1 and kanal == 1, fmt
        if bit == 16:
            x = np.frombuffer(veri, dtype="<i2").astype(np.float32) / 32768.0
        else:
            x = (np.frombuffer(veri, dtype=np.uint8).astype(np.float32) - 128.0) / 128.0
        sonuc.append({"alt": r["alt"], "ust": r["ust"], "kok": r["kok"], "ince_cent": r["ince"],
                      "atten_db": r["atten"] / 65536.0, "dongu": r["dongu"], "sr": sr, "ornek": x})
    return sonuc


if __name__ == "__main__":
    for r in piyano_yukle():
        print(r["alt"], r["ust"], "kok", r["kok"], "ince", r["ince_cent"], "atten", round(r["atten_db"], 1),
              "sr", r["sr"], "n", len(r["ornek"]), "dongu", r["dongu"])

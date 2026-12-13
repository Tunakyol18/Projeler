"""Rush E modu: standart kütüphaneyle MIDI (SMF format 1) okuyucu + tempo haritası."""
import bisect
import struct
from typing import NamedTuple


class Nota(NamedTuple):
    baslangic_sn: float
    bitis_sn: float
    perde: int
    velocity: int


def _vl(b, i):
    v = 0
    while True:
        c = b[i]
        i += 1
        v = (v << 7) | (c & 127)
        if not c & 128:
            return v, i


def oku(yol):
    """-> (parça başına Nota listesi, toplam süre sn)."""
    d = open(yol, "rb").read()
    ppq = struct.unpack(">H", d[12:14])[0]
    pos = 14
    parcalar = []
    while pos < len(d):
        n = struct.unpack(">I", d[pos + 4:pos + 8])[0]
        parcalar.append(d[pos + 8:pos + 8 + n])
        pos += 8 + n
    tempolar = {}  # tick -> µs/çeyrek (aynı tick'te sonuncu geçerli)
    ham = []       # parça başına (bas_tick, bit_tick, perde, vel)
    son_tick = 0
    for t in parcalar:
        i = tick = 0
        rs = 0
        acik = {}
        liste = []
        while i < len(t):
            dt, i = _vl(t, i)
            tick += dt
            s = t[i]
            if s == 0xFF:
                ty = t[i + 1]
                ln, j = _vl(t, i + 2)
                if ty == 0x51:
                    tempolar[tick] = int.from_bytes(t[j:j + ln], "big")
                i = j + ln
            elif s in (0xF0, 0xF7):
                ln, j = _vl(t, i + 1)
                i = j + ln
            else:
                if s & 128:
                    rs = s
                    i += 1
                c = rs & 0xF0
                a = t[i]
                if c in (0xC0, 0xD0):
                    i += 1
                else:
                    b = t[i + 1]
                    i += 2
                    if c == 0x90 and b > 0:
                        acik.setdefault(a, []).append((tick, b))
                    elif c in (0x80, 0x90) and acik.get(a):
                        st, v = acik[a].pop(0)
                        liste.append((st, tick, a, v))
        for a, l in acik.items():  # kapanmayanlar
            for st, v in l:
                liste.append((st, tick, a, v))
        son_tick = max(son_tick, tick)
        ham.append(liste)
    tk = [0]
    tp = [500000]
    for k in sorted(tempolar):
        if k == 0:
            tp[0] = tempolar[k]
        else:
            tk.append(k)
            tp.append(tempolar[k])
    sn = [0.0]
    for i in range(1, len(tk)):
        sn.append(sn[-1] + (tk[i] - tk[i - 1]) * tp[i - 1] / ppq / 1e6)

    def saniye(tick):
        i = bisect.bisect_right(tk, tick) - 1
        return sn[i] + (tick - tk[i]) * tp[i] / ppq / 1e6

    izler = [[Nota(saniye(a), saniye(b), p, v) for a, b, p, v in sorted(l)] for l in ham]
    sure = max((n.bitis_sn for iz in izler for n in iz), default=0.0)
    return izler, sure

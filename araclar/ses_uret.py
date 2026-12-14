# Müzikal kalkan sesleri (PLAN.md §18): kullanıcının onayladığı deneme sayfasının
# (build/ses_deneme/muzikal.html) WebAudio ses grafiğinin birebir karşılığı. Her ses bir kez
# çizilir ve sesler/<stil>/ altına Vorbis .ogg olarak yazılır; oyun yalnızca çalar.
#
#   python araclar/ses_uret.py            → 54 dosya + build/ses_deneme/kosu_<stil>.wav
#   python araclar/ses_uret.py --denetle  → dosyaları denetler
#
# Sayfadaki ana kanal kazancı (0,8) dosyalara işlenir; sıkıştırıcı işlenmez: oyunda Master
# kanalındaki sıkıştırıcı, karşılaştırma sayfasında aynı WebAudio sıkıştırıcısı uygulanır.
import os
import zlib
import sys

import numpy as np
import soundfile as sf
from scipy.signal import fftconvolve, lfilter

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CIKIS = os.path.join(KOK, "sesler")
DENEME = os.path.join(KOK, "build", "ses_deneme")
SR = 44100
STILLER = ["fiziksel", "neon"]

# --- Sayfadaki müzik verisi (aynen) ---
AKORLAR = {  # La minör i – VI – III – VII
    "am": {"asagi": 57, "sol": 60, "sag": 64, "yukari": 69},
    "f": {"asagi": 53, "sol": 57, "sag": 60, "yukari": 65},
    "c": {"asagi": 55, "sol": 60, "sag": 64, "yukari": 67},
    "g": {"asagi": 55, "sol": 59, "sag": 62, "yukari": 67},
}
AKOR_SIRASI = ["am", "f", "c", "g"]
MELODI = [m - 12 for m in [76, 74, 72, 71, 69, 72, 76, 81, 79, 76, 72, 74, 76, 72, 71, 69]]
# MELODI + MELODI_B + armoni_notasi() için tüm La minör notaları (tatmin paketi §5.2).
LA_MINOR_NOTALAR = [57, 59, 60, 62, 64, 65, 67, 69, 71, 72, 74, 76, 77, 79]
ANLAR = ["ayna_ac", "ayna_kir", "hak", "olum", "girdap",
         "kart", "kademe", "rekor", "ping", "pong", "sayim", "sayim_son"]
TEKLER = ["tik", "bolum_sonu", "gecis"]  # Akordan bağımsız anlar (PLAN.md §18.7 adım 3).

YANKI_SURESI = 2.6
YANKI_DUZEYI = 0.32
PAD_SURESI = 8.0      # Döngü uzunluğu (sn).
PAD_DIKIS = 1.0       # Döngü sonunun başa çapraz geçişi (sn).
PAD_ON_SURE = 4.0     # Yankı oturana kadar atılan baş kısım (sn).
KIRPMA_DB = -60.0
ANA_KAZANC = 0.8   # Sayfadaki ana kanal kazancı.
GIRDAP_SURESI = 0.9   # Girdap rüzgârı (sn): okun uzaktaki yarım turu kadar.

# --- Hıza göre sertleşen pad (PLAN.md §21; build/ses_deneme/hiz_tinisi.html) ---
TEMPO = 120
VURUS = 60 / TEMPO        # 8 sn'lik döngü = 16 vuruş: atış ve arpej dikişte kaymaz.
PAD_KADEMELERI = [2, 3, 4]  # 1. kademe bugünkü pad_<akor>.
NABIZ = [None, (0, 0), (1, 0.55), (2, 0.7), (2, 0.85)]  # Neon: vuruş başına atış, derinlik.
NABIZ_VURGU = 1.15        # 4. kademede vuruş başındaki atış.
PARLAK_NEON = [None, (1100, 1, 9, 1.0), (1900, 2.5, 11, 1.1), (3200, 4.5, 14, 1.2), (5500, 7, 18, 1.3)]
# Fiziksel katmanlar: 2 bas, 3 sekizlik arpej (oktav aşağı, kısık), 4 oktav sıçrayan arpej; 4'te tıkırtı.
BAS_DUZEYI = 0.16
ARPEJ_GUCU = 0.2
ARPEJ_SURESI = 0.22

# --- Bitiş ekranı "Yağmurda Düşüş" 3/4 hüzünlü vals (1B; kullanıcı seçimi, 2026-12-15) ---
ANT_TEMPO = 112
ANT_VURUS = 60.0 / ANT_TEMPO
ANT_VURUS_SAYISI = 24
ANT_DONGU = ANT_VURUS_SAYISI * ANT_VURUS  # 8 ölçü × 3 vuruş ≈ 12,857 sn (tam 567.000 örnek).
ANT_ARKA = "yumusak"  # Özel bitiş müzikleri (bitis_dongusu) için arka katman.
ANT_ARKALAR = ["ayni", "yumusak", "nabiz"]
ANT_YUMUSAK_DUZEY = 0.5
ANT_NABIZ_DUZEY = 0.6
ANT_AKOR_SIRASI = ["Am", "Em", "F", "E", "Am", "Dm", "F", "E"]
ANT_AKORLAR = {
    "Am": {"kok": 45, "uclu": [57, 60, 64]},
    "G":  {"kok": 43, "uclu": [55, 59, 62]},
    "F":  {"kok": 41, "uclu": [53, 57, 60]},
    "E":  {"kok": 40, "uclu": [56, 59, 64]},
    "C":  {"kok": 48, "uclu": [55, 60, 64]},
    "Dm": {"kok": 50, "uclu": [53, 57, 62]},
    "Em": {"kok": 40, "uclu": [55, 59, 64]},
}
# (başlangıç_vuruşu, midi, uzunluk_vuruşu) — 3/4 ölçüde toplam 24 vuruş.
ANT_MELODI = [
    (0.0, 76, 1.5), (1.5, 74, 0.5), (2.0, 72, 1.0),
    (3.0, 71, 1.5), (4.5, 67, 0.5), (5.0, 71, 1.0),
    (6.0, 72, 1.5), (7.5, 71, 0.5), (8.0, 69, 1.0),
    (9.0, 68, 2.0), (11.0, 71, 1.0),
    (12.0, 76, 1.0), (13.0, 79, 0.5), (13.5, 81, 1.5),
    (15.0, 77, 1.0), (16.0, 76, 0.5), (16.5, 74, 1.5),
    (18.0, 72, 1.0), (19.0, 71, 0.5), (19.5, 69, 1.5),
    (21.0, 71, 2.0), (23.0, 68, 1.0),
]

# --- Dinamik bitiş müzikleri (build/ses_deneme/bitis_ve_ok_adaylari.html; kullanıcı seçimi, 2026-12-08) ---
NOTA_KADEMELERI = [2, 3, 4]  # 1. kademe bugünkü nota_<midi>.
BITIS_TANIMLARI = {
    "bitis_rekor": {  # R1 · Taç (yeni rekor kırıldığında, eski_rekor > 0)
        "tempo": 132.0, "vurus_sayisi": 32, "bas": "atis", "arpej": True,
        "akorlar": ["C", "G", "Am", "F", "C", "G", "F", "G"],
        "melodi": [
            (72, 1.5), (76, 0.5), (79, 1), (84, 1), (83, 1.5), (79, 0.5), (74, 1), (79, 1),
            (81, 1.5), (79, 0.5), (76, 1), (72, 1), (74, 1.5), (76, 0.5), (77, 1), (79, 1),
            (84, 1.5), (84, 0.5), (83, 1), (81, 1), (79, 1.5), (76, 0.5), (74, 1), (79, 1),
            (81, 1), (79, 1), (77, 1), (76, 1),     (74, 2), (79, 1), (83, 1),
        ],
    },
    "bitis_yakin": {  # Y3 · Kıl Payı (rekora %80+ veya <=10 blok kala)
        "tempo": 138.0, "vurus_sayisi": 32, "bas": "atis", "arpej": True,
        "akorlar": ["Am", "C", "G", "F", "Am", "C", "Dm", "E"],
        "melodi": [
            (76, 0.5), (72, 0.5), (76, 0.5), (79, 0.5), (81, 2), (79, 0.5), (76, 0.5), (79, 0.5), (81, 0.5), (84, 2),
            (83, 1), (79, 1), (74, 1), (79, 1),                  (77, 1.5), (76, 0.5), (72, 2),
            (76, 0.5), (79, 0.5), (81, 0.5), (83, 0.5), (84, 2), (83, 1), (81, 1), (79, 1), (76, 1),
            (77, 0.5), (76, 0.5), (74, 1), (77, 1), (81, 1),     (79, 1), (76, 1), (74, 1), (71, 1),
        ],
    },
    "bitis_erken": {  # E2 · Ufak Takılma (skor < 15)
        "tempo": 116.0, "vurus_sayisi": 16, "bas": "hafif", "arpej": False,
        "akorlar": ["Am", "Dm", "E", "Am"],
        "melodi": [
            (76, 0.5), (72, 0.5), (69, 1), (72, 0.5), (76, 0.5), (72, 1),
            (74, 0.5), (77, 0.5), (81, 1), (77, 1), (74, 1),
            (76, 0.5), (74, 0.5), (71, 1), (68, 1), (71, 1),
            (69, 1.5), (72, 0.5), (69, 2),
        ],
    },
}


def midi_hz(m):
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


# --- WebAudio karşılıkları ---
class Zarf:
    """AudioParam olay listesi: setValueAtTime, linearRamp, exponentialRamp (spec'teki gibi)."""

    def __init__(self, baslangic=0.0):
        self.olaylar = [("set", 0.0, baslangic)]

    def set(self, t, v):
        self.olaylar.append(("set", t, v)); return self

    def lin(self, t, v):
        self.olaylar.append(("lin", t, v)); return self

    def exp(self, t, v):
        self.olaylar.append(("exp", t, v)); return self

    def ornekle(self, n):
        t = np.arange(n) / SR
        y = np.empty(n)
        y[:] = self.olaylar[0][2]
        onceki_t, onceki_v = 0.0, self.olaylar[0][2]
        for tur, et, ev in self.olaylar[1:]:
            if tur == "set":
                y[t >= et] = ev
            else:
                aralik = (t >= onceki_t) & (t < et)
                oran = (t[aralik] - onceki_t) / max(et - onceki_t, 1e-12)
                if tur == "lin":
                    y[aralik] = onceki_v + (ev - onceki_v) * oran
                else:
                    y[aralik] = onceki_v * (ev / onceki_v) ** oran
                y[t >= et] = ev
            onceki_t, onceki_v = et, ev
        return y


_TABLOLAR = {}


def osilator(tur, f, n, detune=0.0):
    """Bant sınırlı dalga (WebAudio'daki gibi tepesi 1'e normalize), sıfır fazdan."""
    f = f * 2.0 ** (detune / 1200.0)
    if tur == "sine":
        return np.sin(2 * np.pi * f * np.arange(n) / SR)
    harmonik = max(1, int((SR / 2) / f))
    anahtar = (tur, harmonik)
    if anahtar not in _TABLOLAR:
        x = np.arange(4096) / 4096 * 2 * np.pi
        d = np.zeros(4096)
        for k in range(1, harmonik + 1):
            if tur == "sawtooth":
                d += ((-1) ** (k + 1)) * np.sin(k * x) / k
            elif tur == "square" and k % 2:
                d += np.sin(k * x) / k
            elif tur == "triangle" and k % 2:
                d += ((-1) ** ((k - 1) // 2)) * np.sin(k * x) / (k * k)
        _TABLOLAR[anahtar] = d / np.abs(d).max()
    tablo = _TABLOLAR[anahtar]
    faz = (f * np.arange(n) / SR) % 1.0 * 4096
    i = faz.astype(int)
    kesir = faz - i
    return tablo[i] * (1 - kesir) + tablo[(i + 1) % 4096] * kesir


def _biquad(tur, f, q):
    w0 = 2 * np.pi * f / SR
    c, s = np.cos(w0), np.sin(w0)
    if tur == "bandpass":       # Q doğrusal, tepe kazancı 0 dB
        alfa = s / (2 * q)
        b = [alfa, 0.0, -alfa]
    else:                       # alçak/yüksek geçiren: Q desibel cinsinden (WebAudio)
        alfa = s / (2 * 10 ** (q / 20))
        b = [(1 - c) / 2, 1 - c, (1 - c) / 2] if tur == "lowpass" else [(1 + c) / 2, -(1 + c), (1 + c) / 2]
    a = [1 + alfa, -2 * c, 1 - alfa]
    return np.array(b) / a[0], np.array(a) / a[0]


def suzgec(tur, x, f, q):
    b, a = _biquad(tur, f, q)
    return lfilter(b, a, x)


def degisen_alcak_geciren(x, kesim, q):
    """Kesim frekansı örnek örnek değişen alçak geçiren (a-rate AudioParam)."""
    y = np.zeros_like(x)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(len(x)):
        b, a = _biquad("lowpass", kesim[i], q)
        v = b[0] * x[i] + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1, y2, y1 = x1, x[i], y1, v
        y[i] = v
    return y


def _yanki_tepkisi():
    rng = np.random.default_rng(7)
    n = int(SR * YANKI_SURESI)
    ir = (rng.random(n) * 2 - 1) * (1 - np.arange(n) / n) ** 3.2
    # ConvolverNode.normalize: 1/RMS × −58 dB kalibrasyon (Chromium reverb.cc).
    rms = np.sqrt((ir ** 2).mean())
    return ir / rms * 10 ** (-58 / 20)


YANKI = _yanki_tepkisi()
_GURULTU = np.random.default_rng(11)


def tohumla(ad):
    """Her dosyanın gürültüsü kendi adından: yeni ses eklemek eskilerin gürültüsünü değiştirmez."""
    global _GURULTU
    _GURULTU = np.random.default_rng(zlib.crc32(ad.encode()))


class Karisim:
    """Kuru kanal + yankı gönderimi; sonunda tek mono sinyal."""

    def __init__(self, sure):
        self.n = int(sure * SR)
        self.kuru = np.zeros(self.n)
        self.gonderim = np.zeros(self.n)

    def ekle(self, sinyal, t, duzey, yanki_payi=1.0):
        bas = int(round(t * SR))
        son = min(self.n, bas + len(sinyal))
        if son <= bas:
            return
        parca = sinyal[: son - bas] * duzey
        self.kuru[bas:son] += parca
        self.gonderim[bas:son] += parca * yanki_payi

    def bitir(self):
        islak = fftconvolve(self.gonderim, YANKI)[: self.n]
        return self.kuru + YANKI_DUZEYI * islak


def gurultu(sure):
    return _GURULTU.random(int(sure * SR)) * 2 - 1


# --- Tınılar (sayfadaki can() / synth(); kademe 2–4 blok kuvvetlenmesi) ---
def can(k, midi, t, guc=1.0, kademe=1):
    f = midi_hz(midi + 12)
    guc_carpan = [0.0, 1.0, 1.07, 1.13, 1.20][kademe]
    ust_carpan = [0.0, 1.0, 1.25, 1.55, 1.85][kademe]
    for idx, (oran, gen, sure) in enumerate([(1, 1, 1.6), (2.0, 0.45, 0.9), (2.76, 0.3, 0.6), (5.4, 0.16, 0.3), (8.93, 0.08, 0.15)]):
        n = int((sure + 0.05) * SR)
        son_gen = gen * ust_carpan if idx >= 2 else gen
        z = Zarf().set(0, 0).lin(0.003, son_gen).exp(sure, 0.0001).ornekle(n)
        k.ekle(osilator("sine", f * oran, n) * z, t, 0.22 * guc * guc_carpan)
    tik_f = [0, 3200, 3700, 4400, 5400][kademe]
    tik_g = [0.0, 0.50, 0.64, 0.80, 0.98][kademe]
    n = int(0.03 * SR)
    tik = suzgec("bandpass", gurultu(0.03), tik_f, 2) * Zarf().set(0, tik_g).exp(0.03, 0.001).ornekle(n)
    k.ekle(tik, t, 0.22 * guc * guc_carpan)
    if kademe >= 3:
        n = int(0.42 * SR)
        d = 0.34 if kademe == 4 else 0.24
        z = Zarf().set(0, 0).lin(0.004, d).exp(0.38, 0.0001).ornekle(n)
        k.ekle(osilator("triangle", midi_hz(midi), n) * z, t, 0.22 * guc * guc_carpan)
    if kademe >= 4:
        n = int(0.28 * SR)
        z = Zarf().set(0, 0).lin(0.002, 0.24).exp(0.24, 0.0001).ornekle(n)
        k.ekle(osilator("sine", midi_hz(midi + 24), n) * z, t, 0.22 * guc * guc_carpan)


def synth(k, midi, t, guc=1.0, sure=0.55, kesim_suresi=0.28, kademe=1):
    f = midi_hz(midi)
    guc_carpan = [0.0, 1.0, 1.07, 1.13, 1.20][kademe]
    kesim_bas = [0, 7000, 9200, 11800, 14500][kademe]
    kesim_son = [0, 700, 1100, 1650, 2300][kademe]
    q_val = [0.0, 6.0, 6.4, 7.0, 7.6][kademe]
    n = int((sure + 0.05) * SR)
    kaynak = sum(osilator(tur, f, n, sapma) for sapma, tur in [(-7, "sawtooth"), (7, "sawtooth"), (0, "square")])
    kesim = Zarf().set(0, kesim_bas).exp(kesim_suresi, kesim_son).ornekle(n)
    suzulmus = degisen_alcak_geciren(kaynak, kesim, q_val)
    z = Zarf().set(0, 0).lin(0.004, 1).exp(sure, 0.0001).ornekle(n)
    duzey = 0.13 * guc * guc_carpan
    k.ekle(suzulmus * z, t, duzey, 1.3)
    if kademe >= 2:
        n2 = int(0.025 * SR)
        d2 = [0.0, 0.0, 0.12, 0.18, 0.26][kademe]
        cit = suzgec("highpass", gurultu(0.025), 5500, 1) * Zarf().set(0, d2).exp(0.022, 0.001).ornekle(n2)
        k.ekle(cit, t, duzey, 1.3)
    if kademe >= 3:
        n3 = int(0.30 * SR)
        d3 = 0.85 if kademe == 4 else 0.55
        sub = osilator("triangle", midi_hz(midi - 12), n3) * Zarf().set(0, 0).lin(0.005, d3).exp(0.26, 0.0001).ornekle(n3)
        k.ekle(sub, t, duzey, 1.3)
    if kademe >= 4:
        n4 = int(0.26 * SR)
        hi = suzgec("lowpass", osilator("sawtooth", midi_hz(midi + 12), n4), 9000, 1)
        hi *= Zarf().set(0, 0).lin(0.003, 0.32).exp(0.22, 0.0001).ornekle(n4)
        k.ekle(hi, t, duzey, 1.3)


def nota(k, stil, midi, t, guc=1.0, kademe=1):
    if stil == "fiziksel":
        can(k, midi, t, guc, kademe)
    else:
        synth(k, midi, t, guc, kademe=kademe)


def _pad_katmanlari(k, stil, akor, kesim, q, sapma, zarf=None):
    a = AKORLAR[akor]
    for m in [a["asagi"] - 12, a["sol"], a["sag"]]:
        tur = "sawtooth" if stil == "neon" else "triangle"
        ses = sum(osilator(tur, midi_hz(m), k.n, s) for s in [-sapma, sapma])
        ses = suzgec("lowpass", ses, kesim, q)
        k.ekle(ses if zarf is None else ses * zarf, 0, 0.05, 1.5)


def pad(stil, akor, sure):
    """Akor için sabit düzeyde pad (açılma/sönme oyunda); sure sn, yankısıyla."""
    k = Karisim(sure)
    _pad_katmanlari(k, stil, akor, 1100 if stil == "neon" else 750, 1, 9)
    return k.bitir()


def nabiz_zarfi(n, kademe):
    """Neon örtünün atışı (sayfadaki nabız düğümü): her atışta tepeye çıkar, alt düzeye söner."""
    atis, derinlik = NABIZ[kademe]
    if atis == 0:
        return np.ones(n)
    uzun = VURUS / atis
    t = np.arange(n) / SR
    no = np.floor(t / uzun + 1e-9).astype(int)
    yerel = t - no * uzun
    alt = 1 - derinlik
    tepe = np.where((kademe == 4) & (no % atis == 0), NABIZ_VURGU, 1.0)
    yukselis = alt + (tepe - alt) * np.clip(yerel / 0.012, 0, 1)
    son = max(alt, 0.02)
    oran = np.clip((yerel - 0.012) / (uzun * 0.85 - 0.012), 0, 1)
    return np.where(yerel < 0.012, yukselis, tepe * (son / tepe) ** oran)


def tikirti(k, t, vurgu):
    n = int(0.05 * SR)
    x = suzgec("highpass", gurultu(0.05), 7000, 1)
    # 2 ms yumuşak giriş: döngü başındaki tıkırtı dikişte çıt yapmasın (duyulmaz).
    x *= Zarf().set(0, 0).lin(0.002, 0.09 if vurgu else 0.045).exp(0.04, 0.001).ornekle(n)
    k.ekle(x, t, 1.0, 0.2)


def pad_kademeli(stil, akor, kademe, sure):
    """PLAN.md §21: neon atar ve açılır (Karışım); fiziksel katman ekler (Kalabalık)."""
    if kademe <= 1:
        return pad(stil, akor, sure)
    k = Karisim(sure)
    a = AKORLAR[akor]
    if stil == "neon":
        kesim, q, sapma, duzey = PARLAK_NEON[kademe]
        _pad_katmanlari(k, stil, akor, kesim, q, sapma, nabiz_zarfi(k.n, kademe) * duzey)
    else:
        _pad_katmanlari(k, stil, akor, 750, 1, 9)
        bas = suzgec("lowpass", osilator("triangle", midi_hz(a["asagi"] - 24), k.n), 220, 1)
        k.ekle(bas, 0, BAS_DUZEYI, 0.3)
        if kademe >= 3:
            sira = [a["asagi"], a["sol"], a["sag"], a["yukari"]]
            for j in range(int(sure / (VURUS / 2))):
                m = sira[j % 4] + (12 if kademe == 4 and (j // 4) % 2 else 0) - 12
                synth(k, m, j * VURUS / 2, ARPEJ_GUCU, ARPEJ_SURESI, ARPEJ_SURESI * 0.5)
    if kademe == 4:
        for j in range(int(sure / (VURUS / 4))):
            tikirti(k, j * VURUS / 4, j % 4 == 0)
    return k.bitir()


def pad_dongusu(stil, akor, kademe=1):
    tam = pad_kademeli(stil, akor, kademe, PAD_ON_SURE + PAD_SURESI + PAD_DIKIS)
    govde = tam[int(PAD_ON_SURE * SR):]
    n, d = int(PAD_SURESI * SR), int(PAD_DIKIS * SR)
    dongu = govde[:n].copy()
    # Son PAD_DIKIS sn'yi, döngünün devamı (govde[n:]) ile başa doğru çapraz geçir: dikişsiz.
    egri = np.linspace(0, 1, d)
    dongu[:d] = govde[n:n + d] * (1 - egri) + dongu[:d] * egri
    return dongu


def an(stil, ad, akor):
    k = Karisim(3.0)
    a = AKORLAR[akor]
    akor_notalari = [a["asagi"], a["sol"], a["sag"], a["yukari"]]
    t = 0.0
    if ad == "ayna_ac":
        for i, m in enumerate(akor_notalari + [akor_notalari[0] + 12, akor_notalari[1] + 12]):
            nota(k, stil, m + 12, t + i * 0.045, 0.8)
    elif ad == "ayna_kir":
        for i, m in enumerate(akor_notalari):
            nota(k, stil, m + 11 - i, t + i * 0.03, 0.9)
        n = int(0.5 * SR)
        cam = suzgec("highpass", gurultu(0.5), 4500, 1) * Zarf().set(0, 0.35).exp(0.45, 0.001).ornekle(n)
        k.ekle(cam, t, 0.6)
    elif ad == "hak":
        for i, m in enumerate([akor_notalari[0] + 12, akor_notalari[2] + 12, akor_notalari[0] + 24]):
            nota(k, stil, m, t + i * 0.09, 0.7)
    elif ad == "girdap":
        # Girdap oku doğarken (uzakta yarım tur döner): yükselen, dönerek titreyen rüzgâr ve
        # üstünde akorun notalarıyla hafif bir kıvrım. Kullanıcı isteği (2026-12-07).
        n = int(GIRDAP_SURESI * SR)
        donus = 1 + 0.3 * np.sin(2 * np.pi * np.cumsum(Zarf().set(0, 3).lin(GIRDAP_SURESI, 10).ornekle(n)) / SR)
        kesim = Zarf().set(0, 500).exp(GIRDAP_SURESI * 0.85, 2600).ornekle(n) * donus
        ruzgar = degisen_alcak_geciren(suzgec("highpass", gurultu(GIRDAP_SURESI), 250, 0), kesim, 9)
        zarf = Zarf().set(0, 0).lin(GIRDAP_SURESI * 0.55, 0.5).exp(GIRDAP_SURESI, 0.001).ornekle(n)
        k.ekle(ruzgar * zarf * donus, t, 0.22, 1.2)
        for i, m in enumerate([akor_notalari[0], akor_notalari[1], akor_notalari[2], akor_notalari[0] + 12]):
            nota(k, stil, m + 12, t + 0.12 + i * 0.1, 0.3)
    elif ad == "kart":
        # Saldırı adı kartı: yeni akorun alçak kökü ve beşlisi kabarır, kart oturunca vuruş.
        kabarma(k, stil, [a["asagi"] - 12, a["asagi"] - 5], t, 0.35, 1.3, 0.09)
        nota(k, stil, a["asagi"], t + 0.33, 0.75)
    elif ad == "kademe":
        # Hız kademesi: iki oktav yukarı hızlı koşu + yükselen hışırtı.
        kosu_notalari = akor_notalari + [m + 12 for m in akor_notalari[:3]]
        for i, m in enumerate(kosu_notalari):
            nota(k, stil, m + 12, t + i * 0.035, 0.5)
        suzulen_hisirti(k, t, 0.45, 800, 6000, 0.12)
    elif ad == "rekor":
        # Yeni rekor: yukarı arpej, ardından akor vuruşu ve tiz parıltı.
        arpej = [akor_notalari[0], akor_notalari[1], akor_notalari[2], akor_notalari[0] + 12,
                 akor_notalari[1] + 12, akor_notalari[2] + 12, akor_notalari[0] + 24]
        for i, m in enumerate(arpej):
            nota(k, stil, m, t + i * 0.07, 0.6)
        for m in [akor_notalari[0] + 12, akor_notalari[1] + 12, akor_notalari[2] + 12]:
            nota(k, stil, m, t + 0.55, 0.45)
        for i in range(6):
            nota(k, stil, akor_notalari[0] + 24 + (7 if i % 2 else 0), t + 0.62 + i * 0.06, 0.18)
    elif ad == "ping":
        nota(k, stil, a["sag"] + 12, t, 0.5)
    elif ad == "pong":
        nota(k, stil, a["asagi"] + 12, t, 0.5)
    elif ad == "sayim":
        nota(k, stil, a["sol"] + 12, t, 0.45)
    elif ad == "sayim_son":
        nota(k, stil, a["asagi"] + 24, t, 0.65)
        nota(k, stil, a["sag"] + 12, t, 0.4)
    elif ad == "olum":
        for i, m in enumerate(akor_notalari):
            nota(k, stil, m - 1 + (0.5 if i % 2 else -0.5), t + i * 0.02, 0.9)
        n = int(1.5 * SR)
        frekans = Zarf().set(0, 90).exp(1.2, 32).ornekle(n)
        gum = np.sin(2 * np.pi * np.cumsum(frekans) / SR) * Zarf().set(0, 0.9).exp(1.4, 0.001).ornekle(n)
        k.ekle(gum, t, 0.7, 0.4)
        n = int(0.7 * SR)
        frekans = Zarf().set(0, 7800).exp(0.6, 180).ornekle(n)
        tv = np.sin(2 * np.pi * np.cumsum(frekans) / SR) * Zarf().set(0, 0.05).exp(0.6, 0.0005).ornekle(n)
        k.ekle(tv, t + 0.35, 1.0, 0.3)
    return k.bitir()


def kabarma(k, stil, notalar, t, acilis, sure, duzey):
    """Yavaşça kabaran sonra sönen sürekli ses (kart, geçiş): pad tınısında."""
    n = int(sure * SR)
    zarf = Zarf().set(0, 0).lin(acilis, 1).exp(sure, 0.001).ornekle(n)
    for m in notalar:
        tur = "sawtooth" if stil == "neon" else "triangle"
        ses = sum(osilator(tur, midi_hz(m), n, sapma) for sapma in [-6, 6])
        ses = suzgec("lowpass", ses, 1400 if stil == "neon" else 900, 1)
        k.ekle(ses * zarf, t, duzey, 1.2)


def suzulen_hisirti(k, t, sure, f1, f2, duzey):
    """Kesimi f1'den f2'ye yükselen gürültü (hız / geçiş hissi)."""
    n = int(sure * SR)
    kesim = Zarf().set(0, f1).exp(sure, f2).ornekle(n)
    ses = degisen_alcak_geciren(suzgec("highpass", gurultu(sure), 300, 0), kesim, 3)
    zarf = Zarf().set(0, 0).lin(sure * 0.7, 1).exp(sure, 0.01).ornekle(n)
    k.ekle(ses * zarf, t, duzey, 1.0)


def tek(stil, ad):
    """Akordan bağımsız anlar."""
    k = Karisim(3.0)
    if ad == "tik":
        if stil == "fiziksel":
            n = int(0.03 * SR)
            tik = suzgec("bandpass", gurultu(0.03), 3200, 2) * Zarf().set(0, 0.5).exp(0.03, 0.001).ornekle(n)
            k.ekle(tik, 0, 0.35, 0.3)
            n = int(0.06 * SR)
            k.ekle(osilator("sine", 2093, n) * Zarf().set(0, 0.4).exp(0.06, 0.001).ornekle(n), 0, 0.12, 0.3)
        else:
            n = int(0.05 * SR)
            blip = suzgec("lowpass", osilator("square", 1047, n), 3000, 1)
            k.ekle(blip * Zarf().set(0, 0.5).exp(0.05, 0.001).ornekle(n), 0, 0.12, 0.3)
    elif ad == "bolum_sonu":
        # Sol majör'den La minör'e çözülen kapanış (bölüm tamamlandı).
        for i, m in enumerate([67, 71, 74]):
            nota(k, stil, m - 12, i * 0.06, 0.55)
        for i, m in enumerate([57, 60, 64, 69]):
            nota(k, stil, m, 0.4 + i * 0.07, 0.65)
        for m in [57, 64, 69]:
            nota(k, stil, m + 12, 0.75, 0.4)
        kabarma(k, stil, [45, 52], 0.4, 0.2, 2.2, 0.08)
    elif ad == "gecis":
        # Menüden oyuna (0,6 sn): yükselen hışırtı ve La minör kabarması, sonunda kök nota.
        suzulen_hisirti(k, 0, 0.6, 400, 5000, 0.14)
        kabarma(k, stil, [45, 52, 57], 0, 0.55, 1.6, 0.07)
        nota(k, stil, 57, 0.58, 0.7)
    return k.bitir()


def tek_nota(stil, midi, kademe=1):
    k = Karisim(1.7 + YANKI_SURESI)
    nota(k, stil, midi, 0.0, 1.0, kademe)
    return k.bitir()


def _ant_pad(k, stil, akor, t, sure, arka="ayni"):
    if arka == "nabiz":
        n = int(0.19 * SR)
        zarf = Zarf().set(0, 0).lin(0.01, 1).exp(0.18, 0.001).ornekle(n)
        tur = "sawtooth" if stil == "neon" else "triangle"
        kesim = 1100 if stil == "neon" else 750
        for v in range(4):
            b = t + v * ANT_VURUS
            for i, m in enumerate(akor["uclu"]):
                midi = m - 12 if i == 0 else m
                ses = sum(osilator(tur, midi_hz(midi), n, sapma) for sapma in [-9, 9])
                ses = suzgec("lowpass", ses, kesim, 1)
                k.ekle(ses * zarf, b, 0.05 * ANT_NABIZ_DUZEY, yanki_payi=1.5)
        return
    n = int((sure + 0.6) * SR)
    zarf = Zarf().set(0, 0).lin(0.35, 1).set(sure - 0.1, 1).lin(sure + 0.5, 0).ornekle(n)
    if arka == "yumusak":
        tur = "triangle"
        sapmalar = [0]
        kesim = 600 if stil == "neon" else 450
        duzey = 0.05 * ANT_YUMUSAK_DUZEY
    else:
        tur = "sawtooth" if stil == "neon" else "triangle"
        sapmalar = [-9, 9]
        kesim = 1100 if stil == "neon" else 750
        duzey = 0.05
    for i, m in enumerate(akor["uclu"]):
        midi = m - 12 if i == 0 else m
        ses = sum(osilator(tur, midi_hz(midi), n, sapma) for sapma in sapmalar)
        ses = suzgec("lowpass", ses, kesim, 1)
        k.ekle(ses * zarf, t, duzey, yanki_payi=1.5)


def _sicak_piyano(k, midi, t, sure, guc=0.22, parlaklik=1.0):
    """Sıcak elektrik piyano (Rhodes-vari üçgen + 2./3. harmonik + yumuşayan filtre)."""
    f = midi_hz(midi)
    toplam = sure + 0.20
    n = int(toplam * SR)
    o1 = osilator("triangle", f, n)
    o2 = osilator("sine", f * 2.0, n) * Zarf().set(0, 0.24 * parlaklik).exp(0.32, 0.015).ornekle(n)
    o3 = osilator("sine", f * 3.0, n) * Zarf().set(0, 0.07 * parlaklik).exp(0.12, 0.001).ornekle(n)
    ham = o1 + o2 + o3
    # Vektörel 2-bant çapraz geçiş: atak parlak, gövde sıcak.
    parlak = suzgec("lowpass", ham, 2200.0 * parlaklik, 0.8)
    koyu = suzgec("lowpass", ham, 720.0 * parlaklik, 0.8)
    gecis = Zarf().set(0, 1.0).exp(min(0.55, sure), 0.05).ornekle(n)
    suzulmus = parlak * gecis + koyu * (1.0 - gecis)
    orta = min(0.26, sure * 0.45)
    zarf = Zarf().set(0, 0.0).lin(0.011, guc).exp(orta, guc * 0.42).exp(sure + 0.16, 0.0001).ornekle(n)
    k.ekle(suzulmus * zarf, t, 1.0, yanki_payi=1.45)


def _eslik_piyano(k, midi, t, sure, guc=0.10):
    """Sol el vals kırık akoru için yuvarlak, yumuşak tuşlu piyano."""
    f = midi_hz(midi)
    toplam = sure + 0.14
    n = int(toplam * SR)
    ham = osilator("triangle", f, n) + 0.12 * osilator("sine", f * 2.0, n)
    parlak = suzgec("lowpass", ham, 1250.0, 0.7)
    koyu = suzgec("lowpass", ham, 480.0, 0.7)
    gecis = Zarf().set(0, 1.0).exp(sure, 0.05).ornekle(n)
    suzulmus = parlak * gecis + koyu * (1.0 - gecis)
    zarf = Zarf().set(0, 0.0).lin(0.014, guc).exp(sure + 0.10, 0.0001).ornekle(n)
    k.ekle(suzulmus * zarf, t, 1.0, yanki_payi=1.15)


def _yayli_pad(k, stil, akor, t, sure):
    """Sıcak çello/yaylı alt pad: neon hafif daha açık, fiziksel daha koyu/organik."""
    n = int((sure + 0.45) * SR)
    acilis = min(0.45, sure * 0.25)
    zarf = Zarf().set(0, 0.0).lin(acilis, 1.0).set(sure - 0.12, 1.0).lin(sure + 0.35, 0.0).ornekle(n)
    kesim = 600.0 if stil == "neon" else 480.0
    duzey = 0.036 if stil == "neon" else 0.038
    for m in akor["uclu"]:
        ses = sum(osilator("sawtooth", midi_hz(m), n, sapma) for sapma in [-6, 6])
        ses = suzgec("lowpass", ses, kesim, 0.7)
        k.ekle(ses * zarf, t, duzey, yanki_payi=1.6)


def _vals_bas(k, akor, t, sure):
    """3/4 ölçü başındaki sıcak derin bas."""
    uzun = sure * 0.8
    n = int((uzun + 0.06) * SR)
    ses = suzgec("lowpass", osilator("triangle", midi_hz(akor["kok"]), n), 195.0, 1.0)
    zarf = Zarf().set(0, 0.0).lin(0.02, 0.22).exp(uzun, 0.001).ornekle(n)
    k.ekle(ses * zarf, t, 1.0, yanki_payi=0.35)


def ant_dongusu(stil, arka=ANT_ARKA):
    """Bitiş ekranı 'Yağmurda Düşüş' 3/4 vals: 3 tur üretilir, ortadaki tur alınır (dikişsiz)."""
    n_tur = round(ANT_DONGU * SR)
    k = Karisim(3 * ANT_DONGU)
    olcu_suresi = 3 * ANT_VURUS
    parlaklik = 1.08 if stil == "neon" else 0.96
    for tur in range(3):
        t_tur = tur * ANT_DONGU
        for no, akor_adi in enumerate(ANT_AKOR_SIRASI):
            t_olcu = t_tur + no * olcu_suresi
            akor = ANT_AKORLAR[akor_adi]
            _yayli_pad(k, stil, akor, t_olcu, olcu_suresi)
            _vals_bas(k, akor, t_olcu, olcu_suresi)
            # 3/4 zarif vals kırık akoru (6 sekizlik adım: 1-2-3 salınımı).
            u = akor["uclu"]
            vals_notalari = [u[0], u[1], u[2], u[1], u[2], u[1]]
            for ic, m in enumerate(vals_notalari):
                guc = 0.105 if ic == 0 else (0.095 if ic in (2, 4) else 0.068)
                _eslik_piyano(k, m, t_olcu + ic * (ANT_VURUS * 0.5), ANT_VURUS * 0.78, guc)
        for bas, m, uz in ANT_MELODI:
            t_nota = t_tur + bas * ANT_VURUS
            _sicak_piyano(k, m, t_nota, uz * ANT_VURUS * 1.15, 0.22, parlaklik)
    parca = k.bitir()[n_tur : 2 * n_tur]
    tepe = np.abs(parca).max()
    if tepe * ANA_KAZANC > 0.94:
        parca = parca * (0.94 / (tepe * ANA_KAZANC))
    return parca


def _bitis_bas(k, akor, t, vurus, bicim):
    vuruslar = [0, 1, 2, 3] if bicim == "atis" else ([0, 2] if bicim == "hafif" else [0])
    uzun = vurus * (0.7 if bicim == "atis" else (1.1 if bicim == "hafif" else 3.8))
    n = int((uzun + 0.05) * SR)
    for v in vuruslar:
        b = t + v * vurus
        tepe = (0.16 if v % 2 else 0.22) if bicim == "atis" else 0.15
        ses = suzgec("lowpass", osilator("triangle", midi_hz(akor["kok"]), n), 260, 1)
        zarf = Zarf().set(0, 0).lin(0.02, tepe).exp(uzun, 0.001).ornekle(n)
        k.ekle(ses * zarf, b, 1.0, yanki_payi=0.3)


def _bitis_arpej(k, stil, akor, t, vurus):
    sira = [akor["uclu"][0], akor["uclu"][1], akor["uclu"][2], akor["uclu"][0] + 12]
    for j in range(8):
        bt = t + j * (vurus / 2.0)
        m = sira[j % 4]
        if stil == "neon":
            synth(k, m, bt, 0.22, 0.22, 0.11)
        else:
            can(k, m - 12, bt, 0.18)


def bitis_dongusu(stil, ad):
    """Duruma özel bitiş döngüleri (Taç, Kıl Payı, Ufak Takılma): 3 turdan ortadaki tur (dikişsiz)."""
    tanim = BITIS_TANIMLARI[ad]
    vurus = 60.0 / tanim["tempo"]
    dongu_suresi = tanim["vurus_sayisi"] * vurus
    n_tur = round(dongu_suresi * SR)
    k = Karisim(3 * dongu_suresi)
    olcu_suresi = 4 * vurus
    for tur in range(3):
        t_tur = tur * dongu_suresi
        for no, akor_adi in enumerate(tanim["akorlar"]):
            t_olcu = t_tur + no * olcu_suresi
            akor = ANT_AKORLAR[akor_adi]
            _ant_pad(k, stil, akor, t_olcu, olcu_suresi, ANT_ARKA)
            _bitis_bas(k, akor, t_olcu, vurus, tanim["bas"])
            if tanim["arpej"]:
                _bitis_arpej(k, stil, akor, t_olcu, vurus)
        v_sayac = 0.0
        for m, uz in tanim["melodi"]:
            t_nota = t_tur + v_sayac * vurus
            if stil == "neon":
                s = min(max(uz * vurus * 0.95, 0.35), 1.8)
                synth(k, m, t_nota, 1.1, s, s * 0.5)
            else:
                can(k, m - 12, t_nota, 1.1)
            v_sayac += uz
    parca = k.bitir()[n_tur : 2 * n_tur]
    tepe = np.abs(parca).max()
    if tepe * ANA_KAZANC > 0.94:
        parca = parca * (0.94 / (tepe * ANA_KAZANC))
    return parca


def kirp(x):
    esik = 10 ** (KIRPMA_DB / 20) * max(np.abs(x).max(), 1e-9)
    ust = np.nonzero(np.abs(x) > esik)[0]
    son = ust[-1] + 1 if len(ust) else len(x)
    x = x[:son].copy()
    m = min(len(x), int(0.01 * SR))
    x[len(x) - m:] *= np.linspace(1, 0, m)
    return x


def yaz(yol, x, ogg=True):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    veri = x.astype(np.float32)
    if ogg:
        if len(veri) <= 400000:
            sf.write(yol, veri, SR, format="OGG", subtype="VORBIS")
        else:
            # Çok uzun OGG/Vorbis dosyalarında tek sf.write Windows libsndfile'da çökebiliyor.
            with sf.SoundFile(yol, "w", SR, 1, format="OGG", subtype="VORBIS") as f:
                for i in range(0, len(veri), 65536):
                    f.write(veri[i : i + 65536])
    else:
        sf.write(yol, veri, SR, subtype="PCM_16")


# --- "Bir koşu" karşılaştırması (sayfadaki desenCal, eşleme 1, pad açık) ---
def _desenler():
    def adimlar(sira, sayi, ara):
        return [(i * ara, sira[i % len(sira)]) for i in range(sayi)]

    firtina, t = [], 0.0
    for yon, sayi in [("sag", 3), ("sol", 4), ("yukari", 2), ("asagi", 3), ("sag", 4)]:
        for _ in range(sayi):
            firtina.append((t, yon)); t += 0.11
        t += 0.55
    girdap, t, ara = [], 0.0, 0.42
    for i in range(14):
        girdap.append((t, ["yukari", "sag", "asagi", "sol"][i % 4])); t += ara; ara = max(0.16, ara * 0.9)
    return [adimlar(["yukari", "sag", "asagi", "sol"], 12, 0.32), adimlar(["yukari", "asagi"], 10, 0.42), firtina, girdap]


def kosu(stil, dosyalar):
    desenler = _desenler()
    toplam = 0.15 + sum(0.6 + d[-1][0] + 1.1 for d in desenler) + 6.0
    n = int(toplam * SR)
    cikti = np.zeros(n)

    def koy(x, t, kazanc=1.0):
        bas = int(round(t * SR)); son = min(n, bas + len(x))
        if son > bas:
            cikti[bas:son] += x[: son - bas] * kazanc

    t0, melodi_no, pad_bas = 0.15, 0, []
    for no, desen in enumerate(desenler):
        pad_bas.append((t0, AKOR_SIRASI[no]))
        for t, _yon in desen:
            koy(dosyalar[f"nota_{MELODI[melodi_no % 16]}"], t0 + 0.6 + t)
            melodi_no += 1
        t0 += 0.6 + desen[-1][0] + 1.1
    pad_bas.append((t0 + 1.5, None))  # sonunda 2 sn'de söner
    zaman = np.arange(n) / SR
    for i, (bas, akor) in enumerate(pad_bas[:-1]):
        bitis = pad_bas[i + 1][0]
        sonme = 2.0 if i + 1 == len(pad_bas) - 1 else 1.2
        dongu = dosyalar[f"pad_{akor}"]
        tekrar = np.tile(dongu, int(np.ceil((bitis + sonme - bas) * SR / len(dongu))) + 1)
        zarf = np.clip((zaman - bas) / 1.5, 0, 1) * np.clip(1 - (zaman - bitis) / sonme, 0, 1)
        zarf[zaman < bas] = 0
        parca = tekrar[: n - int(bas * SR)]
        cikti[int(bas * SR):int(bas * SR) + len(parca)] += parca * zarf[int(bas * SR):int(bas * SR) + len(parca)]
    return cikti


# --- Girdap dinleme koşusu: 6 sarmal ok doğar (girdap), 1,6 sn sonra bloklanır (melodi) ---
def girdap_kosusu(dosyalar):
    sure = 0.3 + 6 * 1.05 + 1.6 + 3.5
    n = int(sure * SR)
    cikti = np.zeros(n)

    def koy(x, t):
        bas = int(round(t * SR)); son = min(n, bas + len(x))
        cikti[bas:son] += x[: son - bas]

    dongu = dosyalar["pad_am"]
    tekrar = np.tile(dongu, int(np.ceil(n / len(dongu))) + 1)[:n]
    zaman = np.arange(n) / SR
    cikti += tekrar * np.clip(zaman / 1.5, 0, 1) * np.clip((sure - zaman) / 2.0, 0, 1)
    for i in range(6):
        t = 0.3 + i * 1.05
        koy(dosyalar["girdap_am"], t)
        koy(dosyalar[f"nota_{MELODI[i]}"], t + 1.6)
    return cikti


# --- Kalan anların önizlemeleri: her biri oyundaki bağlamıyla (pad üstünde, sırasıyla) ---
MENU_KAZANC = 10 ** (-8 / 20)  # Oyundaki MENU_PAD_DB


def onizlemeler(d):
    def karisim(sure, padler, olaylar):
        """padler: [(akor, bas, bit, kazanc)], olaylar: [(dosya, t, kazanc)]"""
        n = int(sure * SR)
        y = np.zeros(n)
        zaman = np.arange(n) / SR
        for akor, bas, bit, kazanc in padler:
            dongu = np.tile(d[f"pad_{akor}"], int(np.ceil(n / len(d[f"pad_{akor}"]))) + 1)[:n]
            zarf = np.clip((zaman - bas) / 1.2, 0, 1) * np.clip(1 - (zaman - bit) / 1.2, 0, 1)
            zarf[zaman < bas] = 0
            y += dongu * zarf * kazanc
        for ad, t, kazanc in olaylar:
            x = d[ad]; b = int(t * SR); s_ = min(n, b + len(x))
            y[b:s_] += x[: s_ - b] * kazanc
        return y

    def melodi(bas, sayi, ara, ilk=0):
        return [(f"nota_{MELODI[(ilk + i) % 16]}", bas + i * ara, 1.0) for i in range(sayi)]

    o = {}
    o["kart"] = karisim(7.0, [("am", 0, 2.6, 1), ("f", 2.6, 6.0, 1)],
                        melodi(0.6, 4, 0.45) + [("kart_f", 2.6, 1)] + melodi(4.0, 4, 0.45, 4))
    o["kademe"] = karisim(6.5, [("c", 0, 5.0, 1)],
                          melodi(0.5, 4, 0.5) + [("kademe_c", 2.6, 1)] + melodi(3.3, 6, 0.3, 4))
    o["rekor"] = karisim(5.5, [("am", 0, 4.0, MENU_KAZANC)], [("rekor_am", 0.8, 1)])
    o["bolum_sonu"] = karisim(6.0, [("g", 0, 2.2, 1)], melodi(0.4, 4, 0.4, 8) + [("bolum_sonu", 2.2, 1)])
    o["sayim"] = karisim(5.5, [("f", 0, 4.2, 1)],
                         [("sayim_f", 0.6, 1), ("sayim_f", 1.2, 1), ("sayim_f", 1.8, 1), ("sayim_son_f", 2.4, 1)]
                         + melodi(3.2, 3, 0.45, 5))
    pp = [("ping_g", 0.6, 1), ("pong_g", 1.0, 1), ("ping_g", 1.4, 1), ("pong_g", 1.8, 1)]
    o["pingpong"] = karisim(6.0, [("g", 0, 4.6, 1)], pp + melodi(2.4 + 0.9, 5, 0.42, 9))
    o["tik"] = karisim(3.0, [("am", 0, 1.6, MENU_KAZANC)], [("tik", 0.5, 1), ("tik", 1.1, 1), ("tik", 1.5, 1)])
    o["gecis"] = karisim(5.5, [("am", 0, 0.6, MENU_KAZANC), ("am", 0.6, 4.2, 1)],
                         [("tik", 0.2, 1), ("gecis", 0.4, 1)] + melodi(2.0, 4, 0.45))
    return o


# --- Ana akış ---
def uret():
    sayi = 0
    for stil in STILLER:
        dosyalar = {}
        if stil == "neon":  # Standart ok (kalp) Neon notalarını kullanır.
            for m in LA_MINOR_NOTALAR:
                tohumla(f"{stil}/nota_{m}")
                dosyalar[f"nota_{m}"] = kirp(tek_nota(stil, m))
                for kademe in NOTA_KADEMELERI:
                    tohumla(f"{stil}/nota_{m}_{kademe}")
                    x_k = kirp(tek_nota(stil, m, kademe))
                    tepe_k = np.abs(x_k).max()
                    if tepe_k * ANA_KAZANC > 0.94:
                        x_k = x_k * (0.94 / (tepe_k * ANA_KAZANC))
                    dosyalar[f"nota_{m}_{kademe}"] = x_k
        for akor in AKOR_SIRASI:
            for ad in ANLAR:
                tohumla(f"{stil}/{ad}_{akor}")
                dosyalar[f"{ad}_{akor}"] = kirp(an(stil, ad, akor))
        for ad in TEKLER:
            tohumla(f"{stil}/{ad}")
            dosyalar[ad] = kirp(tek(stil, ad))
        tohumla(f"{stil}/kaybetme_dongusu")
        dosyalar["kaybetme_dongusu"] = ant_dongusu(stil)
        for ad in BITIS_TANIMLARI:
            tohumla(f"{stil}/{ad}")
            dosyalar[ad] = bitis_dongusu(stil, ad)
        dosyalar = {ad: x * ANA_KAZANC for ad, x in dosyalar.items()}
        for ad, x in dosyalar.items():
            yaz(os.path.join(CIKIS, stil, ad + ".ogg"), x)
            sayi += 1
    sayi += yeni_oklari_uret()
    sayi += yeni_cekirdekleri_uret()
    print(f"Toplam {sayi} dosya")


def denetle():
    hatalar, sayi = [], 0
    for stil in STILLER:
        beklenen = []
        if stil == "neon":
            beklenen += [f"nota_{m}" for m in LA_MINOR_NOTALAR]
            beklenen += [f"nota_{m}_{k}" for m in LA_MINOR_NOTALAR for k in NOTA_KADEMELERI]
        beklenen += [f"{ad}_{a}" for ad in ANLAR for a in AKOR_SIRASI]
        beklenen += TEKLER + ["kaybetme_dongusu"] + list(BITIS_TANIMLARI.keys())
        for ad in beklenen:
            yol = os.path.join(CIKIS, stil, ad + ".ogg")
            if not os.path.exists(yol):
                hatalar.append("yok: " + yol); continue
            sayi += 1
            x, sr = sf.read(yol)
            sure = len(x) / sr
            if np.abs(x).max() > 0.99:
                hatalar.append(f"patlama: {stil}/{ad} tepe {np.abs(x).max():.3f}")
            if ad.startswith("nota_") and not 1.5 <= sure <= 5.0:
                hatalar.append(f"nota süresi: {stil}/{ad} {sure:.2f} sn")
            if ad == "kaybetme_dongusu":
                if abs(len(x) - round(ANT_DONGU * SR)) > 1:
                    hatalar.append(f"kaybetme uzunluğu: {stil}/{ad} {len(x)} örnek")
                if abs(x[-1] - x[0]) >= 0.02:
                    hatalar.append(f"kaybetme dikişi: {stil}/{ad} sıçrama {abs(x[-1] - x[0]):.4f}")
            if ad in BITIS_TANIMLARI:
                tanim = BITIS_TANIMLARI[ad]
                beklenen_n = round(tanim["vurus_sayisi"] * (60.0 / tanim["tempo"]) * SR)
                if abs(len(x) - beklenen_n) > 1:
                    hatalar.append(f"{ad} uzunluğu: {stil}/{ad} {len(x)} örnek (beklenen {beklenen_n})")
                if abs(x[-1] - x[0]) >= 0.02:
                    hatalar.append(f"{ad} dikişi: {stil}/{ad} sıçrama {abs(x[-1] - x[0]):.4f}")
    if KOK not in sys.path:
        sys.path.insert(0, KOK)
    from araclar import cekirdek_sesleri, ok_sesleri
    for skin in ok_sesleri.OZEL_OKLAR:
        for m in ok_sesleri.OK_NOTALARI:
            for kademe in ok_sesleri.OK_KADEMELERI:
                yol = os.path.join(CIKIS, "oklar", skin, f"nota_{m}_{kademe}.ogg")
                if not os.path.exists(yol):
                    hatalar.append("yok: " + yol); continue
                sayi += 1
                x, sr = sf.read(yol)
                if np.abs(x).max() > 0.99:
                    hatalar.append(f"patlama: oklar/{skin}/nota_{m}_{kademe} tepe {np.abs(x).max():.3f}")
    beklenen_n = round(cekirdek_sesleri.CEKIRDEK_DONGU * SR)
    for cekirdek in cekirdek_sesleri.CEKIRDEK_SIRASI:
        for kademe in cekirdek_sesleri.CEKIRDEK_KADEMELERI:
            yol = os.path.join(CIKIS, "cekirdek", cekirdek, f"arka_{kademe}.ogg")
            if not os.path.exists(yol):
                hatalar.append("yok: " + yol); continue
            sayi += 1
            x, _sr = sf.read(yol)
            if np.abs(x).max() > 0.99:
                hatalar.append(f"patlama: cekirdek/{cekirdek}/arka_{kademe} tepe {np.abs(x).max():.3f}")
            if abs(len(x) - beklenen_n) > 1:
                hatalar.append(f"uzunluk: cekirdek/{cekirdek}/arka_{kademe} {len(x)} (beklenen {beklenen_n})")
            if abs(x[-1] - x[0]) >= 0.02:
                hatalar.append(f"dikiş: cekirdek/{cekirdek}/arka_{kademe} sıçrama {abs(x[-1] - x[0]):.4f}")
    print(f"{sayi} dosya denetlendi")
    for h in hatalar:
        print("  - " + h)
    print("DENETIM GECTI" if not hatalar else "DENETIM KALDI")
    return not hatalar


def yeni_oklari_uret():
    if KOK not in sys.path:
        sys.path.insert(0, KOK)
    from araclar import ok_sesleri

    sayi = 0
    for skin in ok_sesleri.OZEL_OKLAR:
        for m in ok_sesleri.OK_NOTALARI:
            for kademe in ok_sesleri.OK_KADEMELERI:
                x = ok_sesleri.ok_notasi_uret(skin, m, kademe) * ANA_KAZANC
                yaz(os.path.join(CIKIS, "oklar", skin, f"nota_{m}_{kademe}.ogg"), x)
                sayi += 1
    print(f"{sayi} ok dosyası üretildi")
    return sayi


def yeni_cekirdekleri_uret():
    if KOK not in sys.path:
        sys.path.insert(0, KOK)
    from araclar import cekirdek_sesleri

    sayi = 0
    for cekirdek in cekirdek_sesleri.CEKIRDEK_SIRASI:
        for kademe in cekirdek_sesleri.CEKIRDEK_KADEMELERI:
            x = cekirdek_sesleri.cekirdek_dongusu_uret(cekirdek, kademe) * ANA_KAZANC
            yaz(os.path.join(CIKIS, "cekirdek", cekirdek, f"arka_{kademe}.ogg"), x)
            sayi += 1
    print(f"{sayi} çekirdek dosyası üretildi")
    return sayi


def yeni_denetle():
    if KOK not in sys.path:
        sys.path.insert(0, KOK)
    from araclar import cekirdek_sesleri, ok_sesleri

    hatalar, sayi = [], 0
    for skin in ok_sesleri.OZEL_OKLAR:
        for m in ok_sesleri.OK_NOTALARI:
            for kademe in ok_sesleri.OK_KADEMELERI:
                yol = os.path.join(CIKIS, "oklar", skin, f"nota_{m}_{kademe}.ogg")
                if not os.path.exists(yol):
                    hatalar.append("yok: " + yol)
                    continue
                sayi += 1
                x, sr = sf.read(yol)
                sure = len(x) / sr
                if np.abs(x).max() > 0.99:
                    hatalar.append(f"patlama: oklar/{skin}/nota_{m}_{kademe} tepe {np.abs(x).max():.3f}")
                if not 0.7 <= sure <= 5.0:
                    hatalar.append(f"süre: oklar/{skin}/nota_{m}_{kademe} {sure:.2f} sn")
    beklenen_n = round(cekirdek_sesleri.CEKIRDEK_DONGU * SR)
    for cekirdek in cekirdek_sesleri.CEKIRDEK_SIRASI:
        for kademe in cekirdek_sesleri.CEKIRDEK_KADEMELERI:
            yol = os.path.join(CIKIS, "cekirdek", cekirdek, f"arka_{kademe}.ogg")
            if not os.path.exists(yol):
                hatalar.append("yok: " + yol)
                continue
            sayi += 1
            x, sr = sf.read(yol)
            if np.abs(x).max() > 0.99:
                hatalar.append(f"patlama: cekirdek/{cekirdek}/arka_{kademe} tepe {np.abs(x).max():.3f}")
            if abs(len(x) - beklenen_n) > 1:
                hatalar.append(f"uzunluk: cekirdek/{cekirdek}/arka_{kademe} {len(x)} (beklenen {beklenen_n})")
            if abs(x[-1] - x[0]) >= 0.02:
                hatalar.append(f"dikiş: cekirdek/{cekirdek}/arka_{kademe} sıçrama {abs(x[-1] - x[0]):.4f}")
    print(f"{sayi} yeni dosya denetlendi")
    for h in hatalar:
        print("  - " + h)
    print("YENI DENETIM GECTI" if not hatalar else "YENI DENETIM KALDI")
    return not hatalar


def eksik_ok_notalarini_uret():
    """Yalnızca henüz diskte olmayan LA_MINOR nota dosyalarını üretir (eski .ogg'lere dokunmaz)."""
    if KOK not in sys.path:
        sys.path.insert(0, KOK)
    from araclar import ok_sesleri

    sayi = 0
    for m in LA_MINOR_NOTALAR:
        yol1 = os.path.join(CIKIS, "neon", f"nota_{m}.ogg")
        if not os.path.exists(yol1):
            tohumla(f"neon/nota_{m}")
            x = kirp(tek_nota("neon", m)) * ANA_KAZANC
            yaz(yol1, x)
            sayi += 1
        for kademe in NOTA_KADEMELERI:
            yolk = os.path.join(CIKIS, "neon", f"nota_{m}_{kademe}.ogg")
            if not os.path.exists(yolk):
                tohumla(f"neon/nota_{m}_{kademe}")
                x_k = kirp(tek_nota("neon", m, kademe))
                tepe_k = np.abs(x_k).max()
                if tepe_k * ANA_KAZANC > 0.94:
                    x_k = x_k * (0.94 / (tepe_k * ANA_KAZANC))
                yaz(yolk, x_k * ANA_KAZANC)
                sayi += 1
    for skin in ok_sesleri.OZEL_OKLAR:
        for m in ok_sesleri.OK_NOTALARI:
            for kademe in ok_sesleri.OK_KADEMELERI:
                yol = os.path.join(CIKIS, "oklar", skin, f"nota_{m}_{kademe}.ogg")
                if not os.path.exists(yol):
                    x = ok_sesleri.ok_notasi_uret(skin, m, kademe) * ANA_KAZANC
                    yaz(yol, x)
                    sayi += 1
    print(f"{sayi} eksik ok nota dosyası üretildi")
    return sayi


def sadece_kaybetme_uret():
    """Yalnızca kaybetme_dongusu.ogg (fiziksel + neon) dosyalarını yeniden üretir."""
    for stil in STILLER:
        tohumla(f"{stil}/kaybetme_dongusu")
        x = ant_dongusu(stil) * ANA_KAZANC
        yaz(os.path.join(CIKIS, stil, "kaybetme_dongusu.ogg"), x)
    print(f"{len(STILLER)} kaybetme_dongusu dosyası üretildi")


if __name__ == "__main__":
    if "--denetle" in sys.argv:
        sys.exit(0 if denetle() else 1)
    if "--sadece-kaybetme" in sys.argv:
        sadece_kaybetme_uret()
        sys.exit(0)
    if "--eksik-notalar" in sys.argv:
        eksik_ok_notalarini_uret()
        sys.exit(0)
    if "--yeni-denetle" in sys.argv:
        sys.exit(0 if yeni_denetle() else 1)
    if "--sadece-oklar" in sys.argv:
        yeni_oklari_uret()
        sys.exit(0)
    if "--sadece-cekirdek" in sys.argv:
        yeni_cekirdekleri_uret()
        sys.exit(0)
    if "--yeni-uret" in sys.argv:
        o = yeni_oklari_uret()
        c = yeni_cekirdekleri_uret()
        print(f"{o} ok + {c} cekirdek = {o + c} yeni dosya")
        sys.exit(0)
    uret()

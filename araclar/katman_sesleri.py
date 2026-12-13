"""Seri katmanları ve kalkan motifi sesleri (tatmin paketi §5.2).

Kalkan motifi (Mi–La–Si–Do = [64, 69, 71, 72]) oyunun ses imzasıdır:
katman açılışları, seri basamakları ve kıl payı bu motiften türer.

Çalıştır:
  python araclar/katman_sesleri.py            → sesler/katman/*.ogg (15 dosya)
  python araclar/katman_sesleri.py --dinle    → ayrıca build/katman_dinle.wav üretir
"""
import os
import sys

import numpy as np
import soundfile as sf

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if KOK not in sys.path:
    sys.path.insert(0, KOK)

from araclar import ses_uret as su
from araclar import topla_sesleri as ts

SR = su.SR
KLASOR = os.path.join(KOK, "sesler", "katman")
DINLE_YOLU = os.path.join(KOK, "build", "katman_dinle.wav")

KALKAN_MOTIFI = [64, 69, 71, 72]  # Mi–La–Si–Do (La minör)
LA_MINOR = [57, 59, 60, 62, 64, 65, 67, 69, 71, 72, 74, 76, 77, 79]
BAS_NOTALARI = [45, 41, 48, 43]   # Am, F, C, G


def db_linear(db: float) -> float:
    return 10.0 ** (db / 20.0)


def armoni_notasi(midi: int) -> int:
    if midi not in LA_MINOR:
        return midi + 3
    idx = LA_MINOR.index(midi)
    return LA_MINOR[min(idx + 2, len(LA_MINOR) - 1)]


def tepeye_olcekle(x: np.ndarray, hedef_db: float, sonme_sn: float = 0.012) -> np.ndarray:
    x = x - float(np.mean(x))
    m = min(len(x), int(sonme_sn * SR))
    if m > 0:
        x = x.copy()
        x[-m:] *= np.linspace(1.0, 0.0, m)
    tepe = float(np.max(np.abs(x)))
    if tepe <= 1e-9:
        return x
    return x / tepe * db_linear(hedef_db)


def bas_uret(midi: int) -> np.ndarray:
    """Kısa, yuvarlak bas (sinüs + hafif testere, alçak geçiren ~400 Hz), 0.45 sn, tepe -6 dBFS."""
    su.tohumla(f"katman/bas_{midi}")
    sure = 0.45
    n = int(round(sure * SR))
    f = su.midi_hz(midi)
    sin = su.osilator("sine", f, n)
    tes = su.osilator("sawtooth", f, n)
    # Tablet hoparlöründe gövde duyulsun diye hafif 2. harmonik.
    ust = su.osilator("sine", f * 2.0, n)
    ham = sin * 0.72 + tes * 0.34 + ust * 0.16
    suzulmus = su.suzgec("lowpass", ham, 400.0, 1.5)
    zarf = su.Zarf().set(0.0, 0.0).lin(0.005, 1.0).exp(sure, 0.002).ornekle(n)
    return tepeye_olcekle(suzulmus * zarf, -6.0)


def parilti_uret() -> np.ndarray:
    """Katman 3'te her bloğa eşlik eden iki oktav üstte kısa çan/ışıltı, 0.25 sn, tepe -14 dBFS."""
    su.tohumla("katman/parilti")
    sure = 0.25
    n = int(round(sure * SR))
    t = ts.zaman(sure)
    # A6 (93, A4'ten 2 oktav üstte) + hafif E7 (100) tınlama.
    f1 = su.midi_hz(93)
    f2 = su.midi_hz(100)
    z1 = su.Zarf().set(0.0, 0.0).lin(0.002, 1.0).exp(sure, 0.001).ornekle(n)
    z2 = su.Zarf().set(0.0, 0.0).lin(0.002, 0.45).exp(sure * 0.7, 0.001).ornekle(n)
    x = (
        np.sin(2.0 * np.pi * f1 * t) * z1
        + 0.30 * np.sin(2.0 * np.pi * (f1 * 2.0) * t) * z2
        + 0.22 * np.sin(2.0 * np.pi * f2 * t) * z2
    )
    return tepeye_olcekle(x, -14.0, sonme_sn=0.015)


def kirilma_uret() -> np.ndarray:
    """Kaset durması: 220 Hz'den 30 Hz'e 0.7 sn'de üstel düşen testere + 0.25 sn sönen gürültü çatlaması. Tepe -4 dBFS."""
    su.tohumla("katman/kirilma")
    sure = 0.72
    n = int(round(sure * SR))
    t = np.arange(n) / SR
    # 220 Hz -> 30 Hz üstel düşüş (0.7 sn boyunca).
    f_egri = 220.0 * (30.0 / 220.0) ** np.clip(t / 0.70, 0.0, 1.0)
    faz = np.cumsum(f_egri) / SR
    # Testere dalga (faz mod 1 -> [-1, 1]) + alt ağırlık için sinüs.
    tes = 2.0 * (faz % 1.0) - 1.0
    alt = np.sin(2.0 * np.pi * faz)
    kesim = su.Zarf().set(0.0, 2600.0).exp(0.70, 160.0).ornekle(n)
    durma = su.degisen_alcak_geciren(tes * 0.75 + alt * 0.35, kesim, 2.0)
    zarf = su.Zarf().set(0.0, 0.0).lin(0.006, 1.0).lin(0.50, 0.85).exp(sure, 0.004).ornekle(n)
    x = durma * zarf

    # 0.25 sn sönen gürültü çatlaması (kırılma çıtırtısı).
    n_c = int(round(0.25 * SR))
    g = su.gurultu(0.25)
    cat = su.suzgec("bandpass", g, 2800.0, 1.4) + 0.55 * su.suzgec("highpass", g, 5200.0, 0.5)
    # Kısa darbeli çatlama dokusu.
    z_cat = su.Zarf().set(0.0, 0.0).lin(0.002, 1.0).exp(0.25, 0.002).ornekle(n_c)
    x[:n_c] += cat * z_cat * 0.65
    return tepeye_olcekle(x, -4.0, sonme_sn=0.025)


def _motif_sesi(k: su.Karisim, midi: int, t: float, guc: float = 1.0, sure: float = 0.42) -> None:
    """Kalkan motifi sesi: sıcak synth gövde + berrak çan tınısı."""
    su.synth(k, midi, t, guc=guc * 0.85, sure=sure, kesim_suresi=sure * 0.55, kademe=2)
    can_s = ts.ding(midi + 12, sonme=min(sure * 0.65, 0.38), sure=sure + 0.25)
    k.ekle(can_s, t, 0.18 * guc, 1.1)


def katman_uret(seviye: int) -> np.ndarray:
    """Katman 1..3 açılış anı: kalkan motifinin 4 notası 70 ms arayla arpej."""
    su.tohumla(f"katman/katman_{seviye}")
    toplam = [0.0, 1.25, 1.50, 2.15][seviye]
    k = su.Karisim(toplam)
    aralik = 0.070
    nota_suresi = [0.0, 0.40, 0.50, 0.80][seviye]

    for i, m in enumerate(KALKAN_MOTIFI):
        t = i * aralik
        vurgu = 1.18 if i == len(KALKAN_MOTIFI) - 1 else 0.92
        _motif_sesi(k, m, t, guc=vurgu, sure=nota_suresi)
        if seviye >= 2:
            _motif_sesi(k, armoni_notasi(m), t, guc=vurgu * 0.62, sure=nota_suresi * 1.05)
        if seviye >= 3:
            # Üst oktav parıltısı.
            ust = ts.ding(m + 12, sonme=0.55, sure=1.15)
            k.ekle(ust, t, 0.24 * vurgu, 1.35)

    if seviye >= 3:
        # Dolgun La2 (45) bas kökü + beşli destek.
        n_b = int(round(1.25 * SR))
        f_b = su.midi_hz(45)
        bas = su.osilator("sine", f_b, n_b) * 0.8 + su.osilator("sawtooth", f_b, n_b) * 0.35
        bas = su.suzgec("lowpass", bas, 360.0, 1.5)
        z_b = su.Zarf().set(0.0, 0.0).lin(0.015, 1.0).lin(0.30, 0.85).exp(1.25, 0.002).ornekle(n_b)
        k.ekle(bas * z_b, 0.0, 0.42, 0.35)

    hedef_db = [0.0, -4.0, -3.5, -3.0][seviye]
    return tepeye_olcekle(su.kirp(k.bitir()), hedef_db, sonme_sn=0.02)


def seri_basamak_uret(no: int) -> np.ndarray:
    """Seri basamağı 1..5: kalkan motifinin son 2 notası (Si→Do) + 60 Hz bum; her basamakta +1 yarım ton."""
    su.tohumla(f"katman/seri_basamak_{no}")
    yarim_ton = no - 1
    k = su.Karisim(0.95)
    # 60 Hz "bum" (0.20 sn): hafif üstten inişle tablette net darbe.
    n_bum = int(round(0.20 * SR))
    t_bum = np.arange(n_bum) / SR
    f_bum = 60.0 + 26.0 * np.exp(-t_bum / 0.015)
    bum = np.sin(2.0 * np.pi * np.cumsum(f_bum) / SR)
    z_bum = su.Zarf().set(0.0, 0.0).lin(0.003, 1.0).exp(0.20, 0.002).ornekle(n_bum)
    k.ekle(bum * z_bum, 0.0, 0.55, 0.15)

    # Kalkan motifinin son iki notası: Si (71) -> Do (72), + yarim_ton.
    _motif_sesi(k, 71 + yarim_ton, 0.0, guc=0.88, sure=0.22)
    _motif_sesi(k, 72 + yarim_ton, 0.068, guc=1.15, sure=0.38)
    return tepeye_olcekle(su.kirp(k.bitir()), -4.0, sonme_sn=0.015)


def kil_payi_uret() -> np.ndarray:
    """Ters zil kabarması (0.25 sn) + parlak metalik 'ting' (Do + 2 oktav) + alçak darbe. Toplam ~0.6 sn."""
    su.tohumla("katman/kil_payi")
    kabarma_sn = 0.25
    toplam_sn = 0.62
    n_top = int(round(toplam_sn * SR))
    x = np.zeros(n_top)

    # 1) 0.25 sn ters zil kabarması (yükselen gürültü + bant/yüksek geçiren süpürme).
    n_kab = int(round(kabarma_sn * SR))
    g = su.gurultu(kabarma_sn)
    kesim = su.Zarf().set(0.0, 1400.0).exp(kabarma_sn, 9200.0).ornekle(n_kab)
    zil = su.degisen_alcak_geciren(su.suzgec("highpass", g, 1200.0, 0.5), kesim, 3.0)
    # Üstel kabarma zarfı, tam darbe anında keskin doruk.
    z_kab = su.Zarf().set(0.0, 0.015).exp(kabarma_sn - 0.004, 1.0).lin(kabarma_sn, 0.0).ornekle(n_kab)
    x[:n_kab] += zil * z_kab * 0.52

    # 2) Parlak metalik "ting": Kalkan motifinin Do'su (72) iki oktav üstte (96 = C7), hafif inharmonik kısmîler.
    bas = n_kab
    n_ting = n_top - bas
    t_ting = np.arange(n_ting) / SR
    f_do = su.midi_hz(KALKAN_MOTIFI[-1] + 24)  # MIDI 96 (~2093 Hz)
    atak = np.minimum(t_ting / 0.0015, 1.0)
    ting = (
        1.00 * np.sin(2.0 * np.pi * f_do * t_ting) * np.exp(-t_ting / 0.16)
        + 0.45 * np.sin(2.0 * np.pi * (f_do * 2.04) * t_ting) * np.exp(-t_ting / 0.11)
        + 0.26 * np.sin(2.0 * np.pi * (f_do * 3.17) * t_ting) * np.exp(-t_ting / 0.075)
        + 0.14 * np.sin(2.0 * np.pi * (f_do * 4.41) * t_ting) * np.exp(-t_ting / 0.045)
    ) * atak
    # Kalkan sıcaklığı için bir oktav altta ince destek.
    ting += 0.30 * np.sin(2.0 * np.pi * (f_do * 0.5) * t_ting) * atak * np.exp(-t_ting / 0.18)
    x[bas:] += ting * 0.72

    # 3) Alçak darbe (darbe anında tokluk).
    n_darbe = min(n_ting, int(round(0.18 * SR)))
    t_d = np.arange(n_darbe) / SR
    f_d = 98.0 * (42.0 / 98.0) ** np.clip(t_d / 0.12, 0.0, 1.0)
    darbe = np.sin(2.0 * np.pi * np.cumsum(f_d) / SR)
    z_d = su.Zarf().set(0.0, 0.0).lin(0.002, 1.0).exp(0.18, 0.002).ornekle(n_darbe)
    x[bas : bas + n_darbe] += darbe * z_d * 0.78

    return tepeye_olcekle(x, -3.0, sonme_sn=0.025)


def uret() -> dict[str, np.ndarray]:
    os.makedirs(KLASOR, exist_ok=True)
    dosyalar: dict[str, np.ndarray] = {}
    for m in BAS_NOTALARI:
        dosyalar[f"bas_{m}"] = bas_uret(m)
    dosyalar["parilti"] = parilti_uret()
    dosyalar["kirilma"] = kirilma_uret()
    for s in (1, 2, 3):
        dosyalar[f"katman_{s}"] = katman_uret(s)
    for no in range(1, 6):
        dosyalar[f"seri_basamak_{no}"] = seri_basamak_uret(no)
    dosyalar["kil_payi"] = kil_payi_uret()

    for ad, x in dosyalar.items():
        su.yaz(os.path.join(KLASOR, ad + ".ogg"), x, ogg=True)
    print(f"{len(dosyalar)} katman sesi yazıldı: {os.path.abspath(KLASOR)}")
    return dosyalar


def dinleme_birlestir(dosyalar: dict[str, np.ndarray]) -> list[tuple[str, float, float]]:
    """Kilit sesleri sırayla 0.55 sn sessizlikle tek WAV dosyasında birleştirir."""
    sira = ["katman_1", "katman_2", "katman_3", "seri_basamak_1", "kirilma", "kil_payi", "bas_45", "parilti"]
    ara = np.zeros(int(round(0.55 * SR)), dtype=np.float32)
    parcalar: list[np.ndarray] = []
    zamanlar: list[tuple[str, float, float]] = []
    imlec = 0.0
    for ad in sira:
        x = dosyalar[ad].astype(np.float32)
        sure = len(x) / float(SR)
        zamanlar.append((ad, imlec, sure))
        parcalar.append(x)
        parcalar.append(ara)
        imlec += sure + 0.55
    birlesik = np.concatenate(parcalar)
    os.makedirs(os.path.dirname(DINLE_YOLU), exist_ok=True)
    sf.write(DINLE_YOLU, birlesik, SR, subtype="PCM_16")
    print(f"Birleştirilmiş önizleme yazıldı: {os.path.abspath(DINLE_YOLU)}")
    for ad, bas, sure in zamanlar:
        print(f"  {bas:5.2f} sn  {ad:<16} ({sure:.2f} sn)")
    return zamanlar


if __name__ == "__main__":
    uretilen = uret()
    if "--dinle" in sys.argv:
        dinleme_birlestir(uretilen)

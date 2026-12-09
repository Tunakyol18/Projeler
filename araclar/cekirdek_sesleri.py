# 6 çekirdeğe özgü, birbirinden tamamen farklı ses dünyalarına sahip 4 hız kademeli tınılar.
# Hiçbirinde ayrı melodi notası yoktur; tamamı 16,000 sn (705.600 örnek) dikişsiz, doğal La minör
# (A, B, C, D, E, F, G — G# yok) armonisinde ekolayzır/formant dalgalarıyla yükselip alçalır:
#   - kristal : Şarkı söyleyen buz/cam kadeh mağarası (tiz saf cam harmonikleri + buz nefesi)
#   - kalp    : Canlı organik kalp atışı (derin lub-dub) + kadife analog sıcaklık
#   - alev    : Gürleyen şömine/volkan ateşi uğultusu + çıtırdayan köz + sıcak alçak drone
#   - reaktor : Bilim-kurgu plazma türbini (devri yükselip alçalan FM motor uğultusu + rezonans)
#   - nova    : Devasa uzay korosu ('Oooooh ↔ Aaaaah' formant ekolayzır süpürmesi)
#   - hilal   : Gece dağ rüzgârı ıslığı + koyu, dingin, boşluklu gece derinliği
import numpy as np

from araclar import ses_uret as su

SR = su.SR
CEKIRDEK_SIRASI = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]
CEKIRDEK_KADEMELERI = [1, 2, 3, 4]
CEKIRDEK_TEMPO = 120.0
CEKIRDEK_VURUS = 60.0 / CEKIRDEK_TEMPO  # 0.5 sn
CEKIRDEK_VURUS_SAYISI = 32              # 8 ölçü × 4 vuruş
CEKIRDEK_DONGU = CEKIRDEK_VURUS_SAYISI * CEKIRDEK_VURUS  # 16.000 sn

# Tamamı doğal La minör dizisinde (C=0, D=2, E=4, F=5, G=7, A=9, B=11); G# kesinlikle yok.
CEKIRDEK_AKORLAR = {
    "Am": {"kok": 45, "sesler": [57, 60, 64]},
    "F":  {"kok": 41, "sesler": [53, 57, 60]},
    "C":  {"kok": 48, "sesler": [55, 60, 64]},
    "G":  {"kok": 43, "sesler": [55, 59, 62]},
    "Dm": {"kok": 50, "sesler": [53, 57, 62]},
    "Em": {"kok": 40, "sesler": [55, 59, 64]},
    "E5": {"kok": 40, "sesler": [52, 59, 64]},
}

CEKIRDEK_TANIMLARI = {
    "kristal": {"akorlar": ["Am", "F", "C", "G", "Am", "F", "Dm", "G"], "bantlar": (900.0, 2200.0, 4800.0)},
    "kalp":    {"akorlar": ["Am", "F", "C", "G", "F", "C", "Dm", "Em"], "bantlar": (380.0, 1050.0, 2400.0)},
    "alev":    {"akorlar": ["Am", "G", "F", "E5", "Am", "G", "F", "G"], "bantlar": (300.0, 950.0, 2600.0)},
    "reaktor": {"akorlar": ["Am", "Am", "F", "G", "Am", "C", "Dm", "E5"], "bantlar": (320.0, 1300.0, 3800.0)},
    "nova":    {"akorlar": ["Am", "C", "G", "F", "Am", "C", "G", "Em"], "bantlar": (420.0, 1400.0, 3600.0)},
    "hilal":   {"akorlar": ["Am", "Em", "F", "C", "Dm", "Am", "G", "Em"], "bantlar": (260.0, 720.0, 1600.0)},
}

_HEDEF_RMS = [0.0, 0.088, 0.114, 0.142, 0.172]


def _egri(t, f1, f2, kademe):
    """16 sn'de tam periyodik (0..1) yükselen-alçalan ekolayzır dalgası."""
    a = 0.5 - 0.5 * np.cos(2.0 * np.pi * f1 * t / CEKIRDEK_DONGU)
    b = 0.5 - 0.5 * np.cos(2.0 * np.pi * f2 * t / CEKIRDEK_DONGU)
    e = 0.70 * a + 0.30 * b
    taban = [0.0, 0.04, 0.08, 0.14, 0.20][kademe]
    tavan = [0.0, 0.80, 0.90, 0.96, 1.00][kademe]
    return taban + (tavan - taban) * e


def _uc_bant(sinyal, egri, bantlar, q=1.0):
    f0, f1, f2 = bantlar
    b0 = su.suzgec("lowpass", sinyal, f0, max(q * 0.6, 0.5))
    b1 = su.suzgec("lowpass", sinyal, f1, q)
    b2 = su.suzgec("lowpass", sinyal, f2, q * 1.15)
    w0 = np.clip(1.0 - 2.0 * egri, 0.0, 1.0)
    w2 = np.clip(2.0 * egri - 1.0, 0.0, 1.0)
    w1 = 1.0 - w0 - w2
    return b0 * w0 + b1 * w1 + b2 * w2


def _dongu_gurultu(n_tur):
    """Dikişsiz döngüye hazır beyaz gürültü."""
    g = su.gurultu(CEKIRDEK_DONGU + 0.6)[: n_tur + int(0.4 * SR)]
    m = int(0.4 * SR)
    x = g[:n_tur].copy()
    eg = np.linspace(0.0, 1.0, m)
    x[:m] = x[:m] * eg + g[n_tur : n_tur + m] * (1.0 - eg)
    return x


def _kristal_uret(n_tur, kademe):
    """Şarkı söyleyen buz/cam kadeh mağarası: saf tiz sinüs harmonikleri + cam titreşimi."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["kristal"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.8) * SR)
            z = su.Zarf().set(0, 0).lin(0.75, 1.0).set(olcu, 1.0).lin(olcu + 0.8, 0.0).ornekle(n)
            # Saf cam kadeh üst oktavları (sawtooth yok, tamamen berrak şeffaf sinüs + +2.2 Hz cam vuruşu).
            for m in [ak["sesler"][0] + 12, ak["sesler"][1] + 12, ak["sesler"][2] + 12]:
                f = su.midi_hz(m)
                cam = (su.osilator("sine", f, n) + su.osilator("sine", f + 2.2, n)) * 0.5
                k.ekle(cam * z, tur * CEKIRDEK_DONGU + no * olcu, 0.060, yanki_payi=1.7)
            if kademe >= 2:
                # Alt cam tabanı (yumuşak temel kök).
                f_alt = su.midi_hz(ak["sesler"][0])
                k.ekle(su.osilator("sine", f_alt, n) * z, tur * CEKIRDEK_DONGU + no * olcu, 0.055 * kademe * 0.5, yanki_payi=1.3)
            if kademe >= 3:
                # Buz ışıltısı üst oktav parıltısı.
                f_par = su.midi_hz(ak["sesler"][2] + 24)
                k.ekle(su.osilator("sine", f_par, n) * z, tur * CEKIRDEK_DONGU + no * olcu, 0.025 * (kademe - 1), yanki_payi=1.8)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 1, 2, kademe)
    parca_tam = _uc_bant(tam, eg_tam, CEKIRDEK_TANIMLARI["kristal"]["bantlar"], q=0.8)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    # Buz mağarası ince tiz hava parıltısı (ekolayzırla açılıp kapanan).
    t = np.arange(n_tur) / SR
    eg = eg_tam[n_tur : 2 * n_tur]
    buz = su.suzgec("bandpass", _dongu_gurultu(n_tur), 4400.0 + 500.0 * kademe, 4.5)
    parca += buz * (0.022 + 0.010 * kademe) * eg
    # Kademe 3-4'te yumuşak cam titreşimi nefesi.
    if kademe >= 2:
        nab = 1.0 - (0.14 * (kademe - 1)) * (0.5 - 0.5 * np.cos(2.0 * np.pi * t / CEKIRDEK_VURUS))
        parca *= nab
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)]


def _kalp_uret(n_tur, kademe):
    """Canlı organik kalp atışı (derin lub-dub) + kadife sıcak analog pad."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["kalp"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.7) * SR)
            z = su.Zarf().set(0, 0).lin(0.65, 1.0).set(olcu, 1.0).lin(olcu + 0.7, 0.0).ornekle(n)
            for m in [ak["sesler"][0] - 12, ak["sesler"][1], ak["sesler"][2]]:
                s = su.osilator("sawtooth", su.midi_hz(m), n, -10.0) + su.osilator("sawtooth", su.midi_hz(m), n, 10.0)
                k.ekle(s * z, tur * CEKIRDEK_DONGU + no * olcu, 0.048, yanki_payi=1.4)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 1, 2, kademe)
    parca_tam = _uc_bant(tam, eg_tam, CEKIRDEK_TANIMLARI["kalp"]["bantlar"], q=1.5)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    t = np.arange(n_tur) / SR

    # Gerçek organik kalp atışı (lub-dub): her 1.0 sn'de (kademe 3-4'te daha güçlü) sıcak alt darbe!
    kalp_per = 1.0 if kademe <= 2 else 0.5
    evre = np.mod(t, kalp_per) / kalp_per
    lub = np.exp(-((evre - 0.12) / 0.045) ** 2)
    dub = 0.70 * np.exp(-((evre - 0.30) / 0.055) ** 2)
    atis = lub + dub
    # Sıcak 55 Hz alt sinüs göğüs atışı + pad'in hafifçe kalple nefes alması.
    kalp_sub = np.sin(2.0 * np.pi * 55.0 * t) * atis * (0.09 + 0.04 * kademe)
    parca = parca * (1.0 - 0.20 * kademe * 0.25 + 0.22 * atis * (0.4 + 0.15 * kademe)) + kalp_sub
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)]


def _alev_uret(n_tur, kademe):
    """Gürleyen şömine/volkan ateşi uğultusu + çıtırdayan köz + sıcak alçak beşli drone."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["alev"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.65) * SR)
            z = su.Zarf().set(0, 0).lin(0.60, 1.0).set(olcu, 1.0).lin(olcu + 0.65, 0.0).ornekle(n)
            # Sıcak kavruk alçak beşli gövde (A2 + E3 bölgesi).
            for m in [ak["kok"], ak["sesler"][0], ak["sesler"][2] - 12]:
                s = np.tanh((su.osilator("triangle", su.midi_hz(m), n, -8.0) + su.osilator("sawtooth", su.midi_hz(m), n, 8.0)) * 1.1)
                k.ekle(s * z, tur * CEKIRDEK_DONGU + no * olcu, 0.055, yanki_payi=1.1)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 2, 4, kademe)
    parca_tam = _uc_bant(tam, eg_tam, CEKIRDEK_TANIMLARI["alev"]["bantlar"], q=1.2)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    t = np.arange(n_tur) / SR
    eg = eg_tam[n_tur : 2 * n_tur]

    # 1) Gürleyen şömine/alev uğultusu (düşük 140-480 Hz rüzgârı ekolayzırla harlanıp sönüyor!).
    gurultu_bas = _dongu_gurultu(n_tur)
    harlama = su.suzgec("bandpass", gurultu_bas, 240.0 + 90.0 * kademe, 1.2) * (0.28 + 0.14 * kademe) * (0.35 + 0.65 * eg)
    alev_ust = su.suzgec("bandpass", _dongu_gurultu(n_tur), 1150.0 + 250.0 * kademe, 1.6) * (0.09 + 0.04 * kademe) * eg
    # 2) Doğal köz çıtırtıları (rastgele ama tohumlu mikro ateş kıvılcımları, nota değil!).
    cit = np.zeros(n_tur)
    rng = np.random.default_rng(700 + kademe)
    adet = 26 + 14 * kademe
    for _ in range(adet):
        pos = int(rng.integers(int(0.1 * SR), n_tur - int(0.1 * SR)))
        u = int(0.008 * SR)
        pat = su.suzgec("highpass", rng.uniform(-1, 1, u), 3800.0, 1.0) * np.linspace(1.0, 0.0, u) ** 2
        cit[pos : pos + u] += pat * float(rng.uniform(0.04, 0.11))
    parca = parca * 0.72 + harlama + alev_ust + cit
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)] * 0.72


def _reaktor_uret(n_tur, kademe):
    """Bilim-kurgu plazma türbini: devri yükselip alçalan FM motor uğultusu + rezonanslı filtre."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["reaktor"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.5) * SR)
            tt = np.arange(n) / SR
            z = su.Zarf().set(0, 0).lin(0.45, 1.0).set(olcu, 1.0).lin(olcu + 0.5, 0.0).ornekle(n)
            # FM plazma motor uğultusu (kök + beşli metalik bobin titreşimi).
            f_kok = su.midi_hz(ak["kok"])
            f_ust = su.midi_hz(ak["sesler"][2] - 12)
            ind = 1.1 + 0.55 * kademe
            fm1 = np.sin(2.0 * np.pi * f_kok * tt + ind * np.sin(2.0 * np.pi * f_kok * 2.0 * tt))
            fm2 = np.sin(2.0 * np.pi * f_ust * tt + (ind * 0.7) * np.sin(2.0 * np.pi * f_ust * 2.0 * tt))
            k.ekle((fm1 * 0.65 + fm2 * 0.45) * z, tur * CEKIRDEK_DONGU + no * olcu, 0.075, yanki_payi=0.9)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 2, 4, kademe)
    # Yüksek rezonanslı (Q=4.2) fütüristik filtre süpürmesi!
    parca_tam = _uc_bant(tam, eg_tam, CEKIRDEK_TANIMLARI["reaktor"]["bantlar"], q=4.2)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    t = np.arange(n_tur) / SR
    eg = eg_tam[n_tur : 2 * n_tur]

    # Elektrik türbin vızıltısı (110 Hz / 220 Hz bobin uğultusu + kademe 2-4'te keskin türbin nabzı).
    bobin = (su.osilator("square", 110.0, n_tur) * 0.14 + su.osilator("sawtooth", 220.0, n_tur) * 0.10)
    bobin = su.suzgec("bandpass", bobin, 550.0 + 350.0 * kademe, 3.0) * (0.20 + 0.10 * kademe) * (0.3 + 0.7 * eg)
    parca = parca + bobin
    if kademe >= 2:
        atis = 2 if kademe <= 3 else 4
        uzun = CEKIRDEK_VURUS / (atis * 0.5)
        nab = 1.0 - (0.32 + 0.10 * kademe) * (0.5 - 0.5 * np.cos(2.0 * np.pi * t / uzun))
        parca *= nab
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)]


def _nova_uret(n_tur, kademe):
    """Devasa uzay korosu: 'Oooooh ↔ Aaaaah' formant ekolayzırıyla nefes alan kozmik nebüla."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["nova"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.9) * SR)
            z = su.Zarf().set(0, 0).lin(0.85, 1.0).set(olcu, 1.0).lin(olcu + 0.9, 0.0).ornekle(n)
            # Geniş 3-sesli koro detune (zengin ses telleri gibi harmonikli kaynak).
            for m in [ak["sesler"][0] - 12, ak["sesler"][1], ak["sesler"][2], ak["sesler"][2] + 12]:
                f = su.midi_hz(m)
                s = (su.osilator("sawtooth", f, n, -15.0) + su.osilator("sawtooth", f, n, 0.0) + su.osilator("sawtooth", f, n, 15.0)) / 3.0
                k.ekle(s * z, tur * CEKIRDEK_DONGU + no * olcu, 0.055, yanki_payi=1.75)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 1, 2, kademe)
    # Gerçek koro ünlü formantları: 'Oooooh' (380 + 820 Hz) ↔ 'Aaaaah' (720 + 1350 Hz) + 'İiii' parıltı (2400 Hz)!
    oo = su.suzgec("bandpass", tam, 380.0, 3.2) * 0.85 + su.suzgec("bandpass", tam, 820.0, 3.5) * 0.45
    aa = su.suzgec("bandpass", tam, 720.0, 3.0) * 0.90 + su.suzgec("bandpass", tam, 1380.0, 3.5) * 0.55
    parilti = su.suzgec("bandpass", tam, 2450.0, 3.2) * (0.25 + 0.12 * kademe)
    alt = su.suzgec("lowpass", tam, 260.0, 0.7) * (0.35 + 0.08 * kademe)
    parca_tam = alt + oo * (1.0 - eg_tam) + aa * eg_tam + parilti * (eg_tam ** 2)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    if kademe >= 3:
        t = np.arange(n_tur) / SR
        parca *= 1.0 - 0.16 * (kademe - 2) * (0.5 - 0.5 * np.cos(2.0 * np.pi * t / CEKIRDEK_VURUS))
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)]


def _hilal_uret(n_tur, kademe):
    """Gece dağ rüzgârı ıslığı + koyu, dingin, boşluklu gece derinliği."""
    k = su.Karisim(3.0 * CEKIRDEK_DONGU)
    olcu = 4.0 * CEKIRDEK_VURUS
    akorlar = CEKIRDEK_TANIMLARI["hilal"]["akorlar"]
    for tur in range(3):
        for no, ad in enumerate(akorlar):
            ak = CEKIRDEK_AKORLAR[ad]
            n = int((olcu + 0.95) * SR)
            z = su.Zarf().set(0, 0).lin(0.90, 1.0).set(olcu, 1.0).lin(olcu + 0.95, 0.0).ornekle(n)
            # Çok koyu, boşluklu, huzurlu alt sinüs-üçgen (yalnızca kök ve beşli).
            for m in [ak["kok"], ak["sesler"][0], ak["sesler"][2]]:
                s = su.osilator("sine", su.midi_hz(m), n) * 0.75 + su.osilator("triangle", su.midi_hz(m), n) * 0.25
                k.ekle(s * z, tur * CEKIRDEK_DONGU + no * olcu, 0.055, yanki_payi=1.6)
    tam = k.bitir()
    t_tam = np.arange(len(tam)) / SR
    eg_tam = _egri(t_tam, 1, 2, kademe)
    parca_tam = _uc_bant(tam, eg_tam, CEKIRDEK_TANIMLARI["hilal"]["bantlar"], q=0.6)
    parca = parca_tam[n_tur : 2 * n_tur].copy()
    eg = eg_tam[n_tur : 2 * n_tur]

    # Gece dağ rüzgârı: iki dar-bantlı esinti (alçak uğultu ↔ yüksek ay ışığı ıslığı) ekolayzırla yer değiştirir!
    g = _dongu_gurultu(n_tur)
    r_alcak = su.suzgec("bandpass", g, 420.0, 5.5)
    r_yuksek = su.suzgec("bandpass", g, 980.0 + 140.0 * kademe, 7.5)
    ruzgar = (r_alcak * (1.0 - eg) + r_yuksek * eg) * (0.28 + 0.08 * kademe)
    parca = parca * 0.75 + ruzgar
    return parca, parca_tam[2 * n_tur : 2 * n_tur + int(0.02 * SR)] * 0.75


_URETICILER = {
    "kristal": _kristal_uret,
    "kalp": _kalp_uret,
    "alev": _alev_uret,
    "reaktor": _reaktor_uret,
    "nova": _nova_uret,
    "hilal": _hilal_uret,
}


def cekirdek_dongusu_uret(cekirdek, kademe=1):
    """Verilen çekirdek ve hız kademesi (1..4) için 16 sn'lik dikişsiz, benzersiz atmosferik tını."""
    if cekirdek not in _URETICILER:
        raise ValueError(f"Bilinmeyen çekirdek: {cekirdek}")
    kademe = max(1, min(4, int(kademe)))
    su.tohumla(f"cekirdek/{cekirdek}/arka_{kademe}")
    n_tur = round(CEKIRDEK_DONGU * SR)

    parca, devam = _URETICILER[cekirdek](n_tur, kademe)

    # 20 ms dikiş yumuşatması.
    d = min(len(devam), int(0.02 * SR))
    eg_d = np.linspace(0.0, 1.0, d)
    parca[:d] = parca[:d] * eg_d + devam[:d] * (1.0 - eg_d)

    # 4. kademede ince yüksek ritmik tıkırtı (oyunun 4. kademe enerji imzası, notasız).
    if kademe == 4:
        k_tik = su.Karisim(2.0 * CEKIRDEK_DONGU + 0.5)
        for tur_t in range(2):
            for j in range(CEKIRDEK_VURUS_SAYISI * 4):
                su.tikirti(k_tik, tur_t * CEKIRDEK_DONGU + j * (CEKIRDEK_VURUS * 0.25), j % 4 == 0)
        parca = parca + k_tik.bitir()[n_tur : 2 * n_tur] * 0.52

    # Kademeye göre dengeli RMS.
    rms = float(np.sqrt(np.mean(parca ** 2)))
    if rms > 1e-6:
        parca = parca * (_HEDEF_RMS[kademe] / rms)
    tepe = float(np.abs(parca).max())
    if tepe * su.ANA_KAZANC > 0.90:
        parca = parca * (0.90 / (tepe * su.ANA_KAZANC))
    # 0.36 ms sınır hizalama (duyulmaz, dikiş sıçraması < 0.005 garantisi).
    k_kenar = 16
    ort = 0.5 * (parca[0] + parca[-1])
    w = np.linspace(1.0, 0.0, k_kenar)
    parca[:k_kenar] += (ort - parca[0]) * w
    parca[-k_kenar:] += (ort - parca[-1]) * w[::-1]
    return parca

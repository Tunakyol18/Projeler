# 11 özel ok skinine özgü 4 hız kademeli blok sesi sentezleyicileri.
# Standart "kalp" oku mevcut sesler/neon/nota_<midi>[_<kademe>].ogg dosyalarını korur;
# bu modül diğer 11 ok için La minör (57..79) notalarını bambaşka enstrüman/hislerle üretir.
import numpy as np

from araclar import ses_uret as su

SR = su.SR
OZEL_OKLAR = [
    "su", "sonik", "glitch", "karadelik", "gunes", "diken",
    "alev", "kristal", "reaktor", "nova", "hilal",
]
OK_KADEMELERI = [1, 2, 3, 4]
# MELODI + MELODI_B + armoni_notasi() için tüm La minör notaları (57..79).
OK_NOTALARI = [57, 59, 60, 62, 64, 65, 67, 69, 71, 72, 74, 76, 77, 79]

# Kademe 1..4 hedef algılanan gövde RMS'i (ANA_KAZANC uygulanmadan önceki ölçek).
# Mevcut Neon synth notalarıyla uyumlu ses yüksekliği ve kademe büyüdükçe net güçlenme sağlar.
_HEDEF_RMS = [0.0, 0.175, 0.192, 0.212, 0.236]


def _egik_sinus(f_bas, f_son, gecis_sn, toplam_sn):
    """Başlangıçta f_bas'tan f_son'a hızla kayıp f_son'da oturan sinüs dalgası."""
    n = int(toplam_sn * SR)
    t = np.arange(n) / SR
    gecis = np.clip(t / max(gecis_sn, 1e-4), 0.0, 1.0)
    f_t = f_bas * (f_son / f_bas) ** gecis
    return np.sin(2.0 * np.pi * np.cumsum(f_t) / SR)


def _fm_dalga(f_tasiyici, f_mod, indeks_zarf, n):
    t = np.arange(n) / SR
    mod = indeks_zarf * np.sin(2.0 * np.pi * f_mod * t)
    return np.sin(2.0 * np.pi * f_tasiyici * t + mod)


def _bit_ez(x, bit, ornek_tut=1):
    """Chiptune/glitch için bit derinliği ve örnekleme düşürme."""
    y = x.copy()
    if ornek_tut > 1:
        y = np.repeat(y[::ornek_tut], ornek_tut)[: len(x)]
    adim = max(2 ** (bit - 1), 2)
    return np.round(y * adim) / adim


def _karplus_tel(f, sure, sonum=0.992, sertlik=0.35):
    """Metalik/gergin çekilmiş tel sentezi (Karplus-Strong)."""
    n = int(sure * SR)
    gecikme = max(2, int(round(SR / f)))
    # Tohumlu gürültü hafif alçak-geçirenle yumuşatılır: keskin tel atağı korunur, Vorbis taşması olmaz.
    uyarim = su.gurultu(gecikme / SR)
    if len(uyarim) < gecikme:
        uyarim = np.pad(uyarim, (0, gecikme - len(uyarim)))
    buf = su.suzgec("lowpass", uyarim[:gecikme] - uyarim[:gecikme].mean(), 6500.0, 0.0).astype(np.float64)
    y = np.zeros(n, dtype=np.float64)
    y[:gecikme] = buf
    a = 0.5 + sertlik * 0.35
    b = 1.0 - a
    for i in range(gecikme, n):
        y[i] = sonum * (a * y[i - gecikme] + b * y[i - gecikme + 1])
    # 2 ms yumuşak giriş: ani tek-örnek sıçramasını ve Vorbis taşmasını engeller.
    r = min(len(y), int(0.002 * SR))
    y[:r] *= np.linspace(0.0, 1.0, r)
    tepe = np.abs(y).max()
    return y / max(tepe, 1e-9)


def _su(k, midi, kademe):
    """Akışkan su damlası + marimba/kalimba gövdesi + ince su sıçraması."""
    f = su.midi_hz(midi)
    # Kısa yukarı perde kayması ("blup" su damlası karakteri).
    n_damla = int(0.42 * SR)
    damla = _egik_sinus(f * 0.76, f, 0.020, 0.42) * su.Zarf().set(0, 0).lin(0.004, 1.0).exp(0.38, 0.0005).ornekle(n_damla)
    k.ekle(damla, 0.0, 0.46, 1.15)
    # Üst oktav damlacık parıltısı.
    n_ust = int(0.24 * SR)
    ust_g = [0.0, 0.24, 0.32, 0.40, 0.48][kademe]
    ust = _egik_sinus(f * 1.55, f * 2.0, 0.026, 0.24) * su.Zarf().set(0, 0).lin(0.003, ust_g).exp(0.21, 0.0005).ornekle(n_ust)
    k.ekle(ust, 0.0, 0.38, 1.25)
    # Yuvarlak marimba/kalimba ahşap-sıvı gövde.
    n_gov = int(0.55 * SR)
    gov = (su.osilator("sine", f, n_gov) + 0.25 * su.osilator("sine", f * 3.98, n_gov) * np.exp(-np.arange(n_gov) / (0.06 * SR)))
    gov *= su.Zarf().set(0, 0).lin(0.003, 1.0).exp(0.50, 0.0005).ornekle(n_gov)
    k.ekle(gov, 0.0, 0.28, 1.0)
    # İnce su sıçraması filtresi.
    n_sic = int(0.055 * SR)
    sic_f = [0, 2600, 3100, 3800, 4600][kademe]
    sic_g = [0.0, 0.16, 0.22, 0.28, 0.36][kademe]
    sic = su.suzgec("bandpass", su.gurultu(0.055), sic_f, 3.5) * su.Zarf().set(0, 0).lin(0.004, sic_g).exp(0.050, 0.001).ornekle(n_sic)
    k.ekle(sic, 0.0, 0.42, 1.1)
    if kademe >= 3:
        n3 = int(0.32 * SR)
        alt = su.osilator("triangle", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.005, 0.30).exp(0.28, 0.0005).ornekle(n3)
        k.ekle(alt, 0.0, 0.30, 0.8)
    if kademe >= 4:
        n4 = int(0.18 * SR)
        damla2 = _egik_sinus(f * 1.7, f * 2.0, 0.015, 0.18) * su.Zarf().set(0, 0).lin(0.002, 0.42).exp(0.16, 0.0005).ornekle(n4)
        k.ekle(damla2, 0.028, 0.34, 1.35)


def _sonik(k, midi, kademe):
    """Gerçek denizaltı sonarı + süpersonik Doppler dalgası + net sonar yankısı ('ZWIING-PING... ping')."""
    f = su.midi_hz(midi)
    # 1) Hızlı süpersonik Doppler süpürmesi (4*f -> 2*f, 42 ms'de darbe anına iner).
    n_sw = int(0.11 * SR)
    sw = _egik_sinus(f * 4.0, f * 2.0, 0.042, 0.11) * su.Zarf().set(0, 0).lin(0.003, 0.72).exp(0.10, 0.001).ornekle(n_sw)
    k.ekle(sw, 0.0, 0.34, 1.35)
    # 2) Kristal netliğinde denizaltı sonar 'PING' (f*2 + f, titreşen halka modülasyonuyla).
    n = int(0.82 * SR)
    t = np.arange(n) / SR
    nab = 1.0 + (0.18 + 0.05 * kademe) * np.sin(2.0 * np.pi * (12.0 + 3.0 * kademe) * t)
    p_ana = (su.osilator("sine", f * 2.0, n) * 0.65 + su.osilator("sine", f, n) * 0.55) * nab
    p_ana *= su.Zarf().set(0, 0).lin(0.002, 1.0).exp(0.75, 0.0004).ornekle(n)
    k.ekle(p_ana, 0.0, 0.58, 1.45)
    # 3) Sonar duvarından dönen belirgin ikinci 'ping' yankısı (+95 ms).
    n_y = int(0.46 * SR)
    yanki_g = [0.0, 0.32, 0.38, 0.44, 0.50][kademe]
    yanki = (su.osilator("sine", f * 2.0, n_y) * 0.75 + su.osilator("sine", f, n_y) * 0.35)
    yanki *= su.Zarf().set(0, 0).lin(0.004, yanki_g).exp(0.42, 0.0005).ornekle(n_y)
    k.ekle(yanki, 0.095, 0.42, 1.55)
    if kademe >= 3:
        n3 = int(0.38 * SR)
        sub = su.osilator("sine", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.005, 0.38).exp(0.34, 0.0005).ornekle(n3)
        k.ekle(sub, 0.0, 0.34, 0.9)
    if kademe >= 4:
        n4 = int(0.32 * SR)
        y2 = su.osilator("sine", f * 2.0, n4) * su.Zarf().set(0, 0).lin(0.003, 0.28).exp(0.28, 0.0005).ornekle(n4)
        k.ekle(y2, 0.190, 0.32, 1.6)


def _glitch(k, midi, kademe):
    """8-bit chiptune / bit-crushed kare darbe + dijital çıtırtı."""
    f = su.midi_hz(midi)
    n = int(0.46 * SR)
    bit = [0, 6, 5, 5, 4][kademe]
    tut = [0, 3, 4, 5, 6][kademe]
    # Kısa 18 ms chiptune mikro sıçrama (beşli/oktav → temel nota).
    n_bas = int(0.018 * SR)
    gov = np.concatenate([
        su.osilator("square", f * 1.5, n_bas),
        su.osilator("square", f, n - n_bas) * 0.75 + su.osilator("sawtooth", f, n - n_bas, 9.0) * 0.25,
    ])
    ezik = _bit_ez(gov, bit, tut)
    kesim = [0, 5200, 6800, 8800, 11500][kademe]
    ezik = su.suzgec("lowpass", ezik, kesim, 0.0)
    z = su.Zarf().set(0, 0).lin(0.002, 1.0).exp(0.40, 0.0005).ornekle(n)
    k.ekle(ezik * z, 0.0, 0.36, 0.85)
    # Kısa dijital veri çıtırtısı (yumuşak 2 ms girişle aşırı tepe yapmadan keskin doku).
    n_cit = int(0.022 * SR)
    cit = _bit_ez(su.suzgec("highpass", su.gurultu(0.022), 3800, 1.0), 4, 4)
    cit *= su.Zarf().set(0, 0).lin(0.002, 0.14 + 0.03 * kademe).exp(0.020, 0.001).ornekle(n_cit)
    k.ekle(cit, 0.0, 0.28, 0.6)
    if kademe >= 3:
        n3 = int(0.28 * SR)
        sub = _bit_ez(su.osilator("square", f * 0.5, n3), 5, 3) * su.Zarf().set(0, 0).lin(0.004, 0.36).exp(0.24, 0.0005).ornekle(n3)
        k.ekle(su.suzgec("lowpass", sub, 1600, 1.0), 0.0, 0.28, 0.7)
    if kademe >= 4:
        n4 = int(0.18 * SR)
        blip = _bit_ez(su.osilator("square", f * 2.0, n4), 4, 4) * su.Zarf().set(0, 0).lin(0.003, 0.28).exp(0.16, 0.0005).ornekle(n4)
        k.ekle(blip, 0.026, 0.22, 0.9)


def _karadelik(k, midi, kademe):
    """Tekillik vakum emişi (ters-çekiş 'vuuup!') + derin kütleçekimi 'BWOOOM' darbesi."""
    f = su.midi_hz(midi)
    # 1) İlk 48 ms: hızla içeri emilen ters-zarf (reverse-swell) vakum rüzgârı!
    n_em = int(0.055 * SR)
    em_k = su.Zarf().set(0, 260.0).exp(0.048, 2800.0 + 400.0 * kademe).ornekle(n_em)
    em = su.degisen_alcak_geciren(su.suzgec("highpass", su.gurultu(0.055), 160.0, 0.0), em_k, 4.5)
    em *= su.Zarf().set(0, 0.01).exp(0.046, 1.0).lin(0.054, 0.0).ornekle(n_em)
    k.ekle(em, 0.0, 0.42 + 0.05 * kademe, 1.2)
    # 2) Vakumla birlikte aşağı bükülen derin kütleçekimi 'BWOOOM' (f/2 + f).
    n = int(0.78 * SR)
    bukul = _egik_sinus(f * 1.12, f, 0.055, 0.78)
    sub = _egik_sinus(f * 0.56, f * 0.5, 0.055, 0.78)
    t = np.arange(n) / SR
    # Uzay boşluğu titreşimi (hafif ring-mod ürpertisi).
    bosluk = su.osilator("sine", f, n) * (0.75 + 0.25 * np.sin(2.0 * np.pi * (f * 0.503) * t))
    z = su.Zarf().set(0, 0).lin(0.018, 1.0).exp(0.72, 0.0004).ornekle(n)
    gov = np.tanh((sub * 0.85 + bukul * 0.65 + bosluk * 0.45) * (1.4 + 0.2 * kademe))
    gov = su.suzgec("lowpass", gov, 1100.0 + 380.0 * kademe, 2.2)
    k.ekle(gov * z, 0.032, 0.68, 1.45)
    if kademe >= 3:
        n3 = int(0.45 * SR)
        derin = su.osilator("sine", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.020, 0.55).exp(0.40, 0.0004).ornekle(n3)
        k.ekle(derin, 0.032, 0.40, 1.0)
    if kademe >= 4:
        n4 = int(0.36 * SR)
        ufuk = np.tanh(su.osilator("sawtooth", f * 1.5, n4) * 2.0)
        ufuk = su.suzgec("lowpass", ufuk, 2100.0, 2.5) * su.Zarf().set(0, 0).lin(0.015, 0.28).exp(0.32, 0.0005).ornekle(n4)
        k.ekle(ufuk, 0.036, 0.30, 1.4)


def _gunes(k, midi, kademe):
    """Görkemli altın koro / güneş orgu ('AAAH!' formant parlaması) + güneş patlaması ışıltısı."""
    f = su.midi_hz(midi)
    n = int(0.76 * SR)
    # Zengin koro/org kaynağı: temel + sıcak beşli + parlak oktav.
    kaynak = (
        (su.osilator("sawtooth", f, n, -11.0) + su.osilator("sawtooth", f, n, 11.0)) * 0.36
        + su.osilator("sawtooth", f * 1.5, n, 4.0) * 0.22
        + su.osilator("triangle", f * 2.0, n, -5.0) * 0.24
    )
    # İki sıcak insan korosu / altın pirinç formantı ('AAAH' hissi: 720 Hz + 1750 Hz).
    f1 = su.suzgec("bandpass", kaynak, 720.0 + 60.0 * kademe, 2.6)
    f2 = su.suzgec("bandpass", kaynak, 1750.0 + 180.0 * kademe, 3.0)
    taban = su.suzgec("lowpass", kaynak, 1200.0 + 300.0 * kademe, 1.0)
    koro = f1 * 0.95 + f2 * (0.55 + 0.12 * kademe) + taban * 0.45
    z = su.Zarf().set(0, 0).lin(0.014, 1.0).exp(0.68, 0.0005).ornekle(n)
    k.ekle(koro * z, 0.0, 0.72, 1.5)
    # Güneş parlaması üst ışın fısıltısı.
    n_is = int(0.14 * SR)
    isin = su.suzgec("bandpass", su.gurultu(0.14), 3800.0 + 500.0 * kademe, 2.5)
    isin *= su.Zarf().set(0, 0).lin(0.012, 0.22 + 0.05 * kademe).exp(0.13, 0.001).ornekle(n_is)
    k.ekle(isin, 0.0, 0.30, 1.4)
    if kademe >= 3:
        n3 = int(0.42 * SR)
        alt_org = su.suzgec("lowpass", su.osilator("sawtooth", f * 0.5, n3), 850.0, 1.2)
        alt_org *= su.Zarf().set(0, 0).lin(0.015, 0.42).exp(0.36, 0.0005).ornekle(n3)
        k.ekle(alt_org, 0.0, 0.38, 1.1)
    if kademe >= 4:
        n4 = int(0.38 * SR)
        tac = su.osilator("sine", f * 2.0, n4) * 0.6 + su.osilator("sine", f * 3.0, n4) * 0.35
        tac *= su.Zarf().set(0, 0).lin(0.010, 0.36).exp(0.34, 0.0004).ornekle(n4)
        k.ekle(tac, 0.012, 0.34, 1.55)


def _diken(k, midi, kademe):
    """Keskin, gergin metalik tel çekişi (Karplus-Strong + sivri atak)."""
    f = su.midi_hz(midi)
    sure = 0.46
    n = int(sure * SR)
    tel = _karplus_tel(f, sure, sonum=0.988 + 0.002 * kademe, sertlik=0.35 + 0.1 * kademe)
    # Tam akort kilitli keskin klavsen/tel harmonik gövdesi.
    gov = (su.osilator("sawtooth", f, n) * 0.55 + su.osilator("triangle", f * 2.0, n) * 0.30)
    gov = su.suzgec("highpass", su.suzgec("lowpass", gov, 4200 + 1400 * kademe, 1.0), 180, 0.0)
    z = su.Zarf().set(0, 0).lin(0.003, 1.0).exp(0.44, 0.0005).ornekle(n)
    k.ekle((tel * 0.48 + gov * 0.52) * z, 0.0, 0.56, 0.85)
    # İğne gibi keskin metalik pena tıklaması.
    n_tik = int(0.016 * SR)
    tik = su.suzgec("bandpass", su.gurultu(0.016), 4400 + 600 * kademe, 2.5)
    tik *= su.Zarf().set(0, 0).lin(0.002, 0.20 + 0.04 * kademe).exp(0.014, 0.001).ornekle(n_tik)
    k.ekle(tik, 0.0, 0.30, 0.5)
    if kademe >= 3:
        tel2 = _karplus_tel(f * 2.0 ** (7.0 / 1200.0), sure, sonum=0.990, sertlik=0.45)
        k.ekle(tel2 * z, 0.0, 0.24, 0.8)
    if kademe >= 4:
        n4 = int(0.22 * SR)
        celik = su.osilator("sine", f * 2.0, n4) * su.Zarf().set(0, 0).lin(0.002, 0.36).exp(0.18, 0.0005).ornekle(n4)
        k.ekle(celik, 0.0, 0.34, 0.9)


def _degisen_bant(x, merkez, q):
    """Merkez frekansı örnek örnek değişen bant geçiren (whoosh süpürmesi)."""
    y = np.zeros_like(x)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(len(x)):
        b, a = su._biquad("bandpass", merkez[i], q)
        v = b[0] * x[i] + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1, y2, y1 = x1, x[i], y1, v
        y[i] = v
    return y


def _alev(k, midi, kademe):
    """Ejderha alev üflemesi, "Kükreyen" (kullanıcı seçti, 2026-12-12; seçenekler: Alev topu sesi
    seçenekleri sayfası). Yumuşak, yavaş dalgalanan bir alev whoosh'u + alçak gürleme + yuvarlak
    gümp; nota bilerek geri planda (kullanıcı: "tın tın notaları azalt")."""
    f = su.midi_hz(midi)
    rng = np.random.default_rng(midi * 10 + kademe)
    sure = 0.80
    n = int(sure * SR)

    # 1) Alev whoosh'u: merkezi 190 Hz'den yükselip sönen bant geçiren, tizleri kısık.
    merkez = su.Zarf().set(0, 190.0).exp(0.09, 1050.0 + 150.0 * kademe).exp(sure, 180.0).ornekle(n)
    w = _degisen_bant(su.gurultu(sure), merkez, 0.85)
    w = su.suzgec("lowpass", w, 2400.0, 0.0)
    w = w / max(float(np.std(w)), 1e-9) * 0.33
    # 2) Gürleme: alçak geçirilmiş gürültü katmanı.
    g = su.suzgec("lowpass", su.gurultu(sure), 420.0, 3.0)
    w = w + g / max(float(np.std(g)), 1e-9) * 0.33 * 0.8
    # Yavaş dalgalanma (9 Hz titreme): alev kükremesi.
    titre = su.suzgec("lowpass", rng.standard_normal(n), 9.0, 0.0)
    w *= 0.45 + 0.55 * (0.5 + 0.5 * np.tanh(titre / max(float(np.std(titre)), 1e-9)))
    z = su.Zarf().set(0, 0).lin(0.05, 1.0).lin(sure * 0.35, 0.8).exp(sure, 0.001).ornekle(n)
    k.ekle(w * z, 0.0, 0.85, 1.2)

    # 3) Yuvarlak gümp: 75 Hz'den 38 Hz'e inen, doyurulmamış sinüs.
    n_g = int(0.30 * SR)
    gump = _egik_sinus(75.0, 38.0, 0.21, 0.30) * su.Zarf().set(0, 0).lin(0.012, 1.0).exp(0.27, 0.001).ornekle(n_g)
    k.ekle(gump, 0.0, 0.32, 0.4)

    # 4) Geri planda sıcak nota: iki testere, filtresi açılıp kapanır, altta sinüs.
    n_n = int(0.40 * SR)
    tes = (su.osilator("sawtooth", f, n_n) + su.osilator("sawtooth", f, n_n, detune=9.0)) / 2.0
    kesim = su.Zarf().set(0, 400.0).lin(0.01, f * 3.0).exp(0.36, f * 1.4).ornekle(n_n)
    nota = np.tanh((su.degisen_alcak_geciren(tes, kesim, 2.0) * 0.8 + su.osilator("sine", f, n_n)) * 1.2)
    k.ekle(nota * su.Zarf().set(0, 0).lin(0.006, 1.0).exp(0.36, 0.0005).ornekle(n_n), 0.0, 0.08, 1.2)


def _kristal(k, midi, kademe):
    """Gerçek kristal şarap kadehi + buz/elmas avize kırılım parıltısı (çoklu mikro cam tıkırtısı)."""
    f = su.midi_hz(midi + 12)
    # 1) Şarkı söyleyen kristal kadeh rezonansı (+3.5 Hz cam titreşimi).
    n_kad = int(1.15 * SR)
    kadeh = (su.osilator("sine", f, n_kad) + su.osilator("sine", f + 3.5, n_kad)) * 0.52
    kadeh += su.osilator("sine", f * 2.0, n_kad) * (0.28 + 0.05 * kademe) * np.exp(-np.arange(n_kad) / (0.35 * SR))
    kadeh *= su.Zarf().set(0, 0).lin(0.002, 1.0).exp(1.05, 0.0003).ornekle(n_kad)
    k.ekle(kadeh, 0.0, 0.44, 1.45)

    # 2) Elmas/buz parçalarının şıngırtısı: 3 mikro gecikmeli yüksek cam parıltısı (0, 24, 52 ms).
    singirtilar = [(0.0, 2.0, 0.36), (0.024, 3.0, 0.24 + 0.04 * kademe), (0.052, 4.0, 0.16 + 0.04 * kademe)]
    for t_s, oran, gen in singirtilar:
        n_s = int(0.26 * SR)
        s = su.osilator("sine", f * oran, n_s) * su.Zarf().set(0, 0).lin(0.0015, gen).exp(0.22, 0.0003).ornekle(n_s)
        k.ekle(s, t_s, 0.34, 1.55)
        n_c = int(0.014 * SR)
        cam = su.suzgec("bandpass", su.gurultu(0.014), 5600 + 800 * oran, 6.0)
        cam *= su.Zarf().set(0, 0).lin(0.001, 0.32).exp(0.012, 0.001).ornekle(n_c)
        k.ekle(cam, t_s, 0.30, 1.2)

    if kademe >= 3:
        n3 = int(0.48 * SR)
        gov = su.osilator("sine", su.midi_hz(midi), n3) * su.Zarf().set(0, 0).lin(0.003, 0.36).exp(0.42, 0.0003).ornekle(n3)
        k.ekle(gov, 0.0, 0.28, 1.1)
    if kademe >= 4:
        n4 = int(0.32 * SR)
        elmas = su.osilator("sine", f * 2.0, n4) * su.Zarf().set(0, 0).lin(0.002, 0.32).exp(0.28, 0.0003).ornekle(n4)
        k.ekle(elmas, 0.078, 0.28, 1.6)


def _reaktor(k, midi, kademe):
    """Plazma FM enerji bobini darbesi + kısa elektrik arkı."""
    f = su.midi_hz(midi)
    n = int(0.55 * SR)
    ind_bas = [0.0, 2.4, 3.2, 4.2, 5.4][kademe]
    ind = su.Zarf().set(0, ind_bas).exp(0.16, 0.15).ornekle(n)
    fm = _fm_dalga(f, f * 2.0, ind, n)
    if kademe >= 3:
        ind3 = su.Zarf().set(0, 1.4 + 0.6 * (kademe - 2)).exp(0.11, 0.05).ornekle(n)
        fm = fm * 0.72 + _fm_dalga(f, f * 3.0, ind3, n) * 0.28
    z = su.Zarf().set(0, 0).lin(0.002, 1.0).exp(0.48, 0.0005).ornekle(n)
    k.ekle(fm * z, 0.0, 0.48, 1.15)
    # Kısa yüksek voltaj ark vızıltısı.
    n_ark = int(0.042 * SR)
    t_ark = np.arange(n_ark) / SR
    ark = su.suzgec("bandpass", su.gurultu(0.042), 4200 + 600 * kademe, 3.0) * (0.6 + 0.4 * np.sin(2.0 * np.pi * 140.0 * t_ark))
    ark *= su.Zarf().set(0, 0.30 + 0.08 * kademe).exp(0.038, 0.001).ornekle(n_ark)
    k.ekle(ark, 0.0, 0.34, 1.0)
    if kademe >= 3:
        n3 = int(0.26 * SR)
        bobin = su.osilator("triangle", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.003, 0.44).exp(0.22, 0.0005).ornekle(n3)
        k.ekle(bobin, 0.0, 0.36, 0.8)
    if kademe >= 4:
        n4 = int(0.22 * SR)
        ind4 = su.Zarf().set(0, 2.2).exp(0.12, 0.1).ornekle(n4)
        ust = _fm_dalga(f * 2.0, f * 4.0, ind4, n4) * su.Zarf().set(0, 0).lin(0.002, 0.32).exp(0.18, 0.0005).ornekle(n4)
        k.ekle(ust, 0.0, 0.28, 1.25)


def _nova(k, midi, kademe):
    """Kozmik yıldız parıltısı: ışıklı synth-çan + kademeli üst shimmer."""
    f = su.midi_hz(midi)
    n = int(0.75 * SR)
    ana = (su.osilator("triangle", f, n, -5.0) + su.osilator("triangle", f, n, 5.0)) * 0.45 + su.osilator("sine", f, n) * 0.40
    ana = su.suzgec("lowpass", ana, 3800 + 1200 * kademe, 1.5)
    z = su.Zarf().set(0, 0).lin(0.004, 1.0).exp(0.68, 0.0005).ornekle(n)
    k.ekle(ana * z, 0.0, 0.46, 1.4)
    # Yıldız ışıltısı kademeli üst oktav/beşli pingleri.
    n_p = int(0.45 * SR)
    p1 = su.osilator("sine", f * 2.0, n_p) * su.Zarf().set(0, 0).lin(0.003, 0.48 + 0.08 * kademe).exp(0.40, 0.0003).ornekle(n_p)
    k.ekle(p1, 0.0, 0.34, 1.5)
    p2 = su.osilator("sine", f * 3.0, n_p) * su.Zarf().set(0, 0).lin(0.004, 0.22 + 0.06 * kademe).exp(0.32, 0.0003).ornekle(n_p)
    k.ekle(p2, 0.018, 0.26, 1.55)
    if kademe >= 3:
        n3 = int(0.42 * SR)
        sub = su.osilator("sine", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.008, 0.36).exp(0.38, 0.0005).ornekle(n3)
        k.ekle(sub, 0.0, 0.32, 1.1)
    if kademe >= 4:
        n4 = int(0.34 * SR)
        p3 = su.osilator("sine", f * 4.0, n4) * su.Zarf().set(0, 0).lin(0.003, 0.26).exp(0.28, 0.0003).ornekle(n4)
        k.ekle(p3, 0.036, 0.26, 1.6)


def _hilal(k, midi, kademe):
    """Kadifemsi gece arpı / ay ışığı flüt-çekişi: yuvarlak, huzurlu, zarif."""
    f = su.midi_hz(midi)
    n = int(0.85 * SR)
    arp = su.osilator("triangle", f, n) * 0.60 + su.osilator("sine", f, n) * 0.55 + su.osilator("sine", f * 2.0, n) * (0.14 + 0.04 * kademe)
    arp = su.suzgec("lowpass", arp, 1800 + 650 * kademe, 0.8)
    z = su.Zarf().set(0, 0).lin(0.006, 1.0).exp(0.78, 0.0004).ornekle(n)
    k.ekle(arp * z, 0.0, 0.54, 1.35)
    # Yumuşak nefesli flüt/tel başlangıcı.
    n_nef = int(0.036 * SR)
    nef = su.suzgec("bandpass", su.gurultu(0.036), 1650 + 250 * kademe, 3.0)
    nef *= su.Zarf().set(0, 0).lin(0.008, 0.18 + 0.04 * kademe).exp(0.032, 0.001).ornekle(n_nef)
    k.ekle(nef, 0.0, 0.30, 1.2)
    if kademe >= 2:
        n2 = int(0.55 * SR)
        ust = su.osilator("sine", f * 2.0, n2) * su.Zarf().set(0, 0).lin(0.008, 0.20 + 0.06 * kademe).exp(0.48, 0.0004).ornekle(n2)
        k.ekle(ust, 0.010, 0.28, 1.4)
    if kademe >= 3:
        n3 = int(0.48 * SR)
        alt = su.osilator("sine", f * 0.5, n3) * su.Zarf().set(0, 0).lin(0.010, 0.34).exp(0.42, 0.0004).ornekle(n3)
        k.ekle(alt, 0.0, 0.34, 1.1)
    if kademe >= 4:
        n4 = int(0.38 * SR)
        ay = su.osilator("sine", f * 3.0, n4) * su.Zarf().set(0, 0).lin(0.006, 0.16).exp(0.32, 0.0004).ornekle(n4)
        k.ekle(ay, 0.022, 0.24, 1.5)


_SENTEZLEYICILER = {
    "su": _su,
    "sonik": _sonik,
    "glitch": _glitch,
    "karadelik": _karadelik,
    "gunes": _gunes,
    "diken": _diken,
    "alev": _alev,
    "kristal": _kristal,
    "reaktor": _reaktor,
    "nova": _nova,
    "hilal": _hilal,
}


def ok_notasi_uret(skin, midi, kademe=1):
    """Verilen özel ok skini, MIDI notası ve hız kademesi (1..4) için kırpılmış, dengeli sinyal döndürür."""
    if skin not in _SENTEZLEYICILER:
        raise ValueError(f"Bilinmeyen ok skini: {skin}")
    kademe = max(1, min(4, int(kademe)))
    su.tohumla(f"oklar/{skin}/nota_{midi}_{kademe}")
    k = su.Karisim(1.7 + su.YANKI_SURESI)
    _SENTEZLEYICILER[skin](k, midi, kademe)
    x = su.kirp(k.bitir())
    # Algılanan ses yüksekliğini 12 ok arasında eşitle (ilk 350 ms gövde RMS'i).
    govde = x[: min(len(x), int(0.35 * SR))]
    rms = float(np.sqrt(np.mean(govde ** 2)))
    if rms > 1e-6:
        x = x * (_HEDEF_RMS[kademe] / rms)
    # Yumuşak mastering sınırlayıcı + 15 kHz üstü aşırı tepe temizliği (Vorbis MDCT taşmasını önler).
    x = su.suzgec("lowpass", x, 15000.0, 0.0)
    esik = 0.62 / su.ANA_KAZANC
    tavan = 0.78 / su.ANA_KAZANC
    aralik = tavan - esik
    mutlak = np.abs(x)
    asan = mutlak > esik
    if np.any(asan):
        x[asan] = np.sign(x[asan]) * (esik + aralik * np.tanh((mutlak[asan] - esik) / aralik))
    return x

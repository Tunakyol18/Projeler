"""Yetenek sesleri (spec 2026-12-18-yetenekler §6.8): kalkan düğmesi, yükler, Zaman Baloncuğu ultisi.

Akorlu sesler (müzikle uyumlu) ses_uret.py'deki anlar gibi her stil ve akor için ayrı dosyadır:
  sesler/<stil>/<ad>_<akor>.ogg   (kalkan_hak, yuk_1..yuk_4, ulti_hazir) -> Ses.an_cal
Ritimden bağımsız olanlar tek dosyadır:
  sesler/yetenek/<ad>.ogg         (kalkan_tak, ulti_ac, kopya, ulti_bitis)

Seviye: her dosyanın en yüksek 100 ms'lik RMS'i aynı stil/akordaki "hak" sesine (tekler 8 hak
dosyasının ortalamasına) DUZEY_FARKI_DB kadar farkla uydurulur. Sonra ses_olc.py'nin ölçtüğü bütün dosya
RMS'i hak'ınkinin ±RMS_PAYI_DB içine çekilir (spec: ±2 dB); tepe TEPE_SINIRI'nı aşmaz.

Çalıştır:
  python araclar/yetenek_sesleri.py   -> 52 dosya üretir ve seviye tablosunu basar
"""
import os
import sys

import numpy as np
import soundfile as sf

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if KOK not in sys.path:
    sys.path.insert(0, KOK)

from araclar import ses_uret as su

SR = su.SR
YETENEK_KLASORU = os.path.join(KOK, "sesler", "yetenek")
AKORLU = ["kalkan_hak", "yuk_1", "yuk_2", "yuk_3", "yuk_4", "ulti_hazir"]
TEKLER = ["kalkan_tak", "ulti_ac", "kopya", "ulti_bitis"]
# Hak sesine göre seviye farkı (dB, spec: ±2). 4. yük tok ve parlak; kopya hafif.
DUZEY_FARKI_DB = {"yuk_4": 1.5, "ulti_hazir": 1.0, "kopya": -1.5}
PENCERE = 0.1          # Yükseklik ölçüsü: en yüksek bu uzunluktaki pencerenin RMS'i (sn).
RMS_PAYI_DB = 1.7      # Bütün dosya RMS'i hak'tan en fazla bu kadar sapar (ses_olc.py ölçüsü).
TEPE_SINIRI = 0.94
ULTI_AC_SURESI = 0.5
KOPYA_SURESI = 0.15
YUK_NOTA_KAYMASI = ["asagi", "sol", "sag"]  # yuk_1..3: akorun notaları sırayla (bir oktav yukarıda).


def _db(x):
    return 20.0 * np.log10(max(x, 1e-12))


def pencere_rms_db(x):
    """En yüksek PENCERE'lik dilimin RMS'i (dBFS): kısa ve uzun kuyruklu sesler adil karşılaştırılır."""
    n = max(1, int(PENCERE * SR))
    if len(x) <= n:
        return _db(float(np.sqrt(np.mean(x * x))))
    kare = np.concatenate([[0.0], np.cumsum(x * x)])
    ort = (kare[n:] - kare[:-n]) / n
    return _db(float(np.sqrt(ort.max())))


def _kayan_sin(f_bas, f_son, sure, harmonik=1):
    """Perdesi üstel kayan bant sınırlı dalga (harmonik>1: 1/k ağırlıklı testere benzeri)."""
    n = int(sure * SR)
    f = su.Zarf(f_bas).exp(sure, f_son).ornekle(n)
    faz = np.cumsum(f) / SR
    x = np.zeros(n)
    for k in range(1, harmonik + 1):
        x += np.sin(2 * np.pi * k * faz) / k
    return x / max(np.abs(x).max(), 1e-9)


def _gum(k, t, f_bas, f_son, sure, duzey):
    """Kısa alçak "tok" vuruş (perdesi düşen sinüs)."""
    n = int(sure * SR)
    z = su.Zarf(0).lin(0.004, 1).exp(sure, 0.001).ornekle(n)
    k.ekle(_kayan_sin(f_bas, f_son, sure) * z, t, duzey, 0.3)


def _parilti(k, t, notalar, ara, duzey):
    """Tiz sinüs çınlamaları (sürekli azalan)."""
    for i, m in enumerate(notalar):
        n = int(0.3 * SR)
        z = su.Zarf(0).lin(0.003, 1).exp(0.28, 0.0005).ornekle(n)
        k.ekle(su.osilator("sine", su.midi_hz(m), n) * z, t + i * ara, duzey * (1 - 0.12 * i), 1.2)


# --- Akorlu sesler ---
def akorlu(stil, ad, akor):
    k = su.Karisim(3.0)
    a = su.AKORLAR[akor]
    if ad == "kalkan_hak":
        # Düğme hazır: akorun beşlisinden köke iki notalık kısa "hazır" çağrısı (hak'tan ayrı, daha kısa).
        su.nota(k, stil, a["asagi"] + 12, 0.0, 0.35)
        su.nota(k, stil, a["sag"] + 12, 0.0, 0.7)
        su.nota(k, stil, a["asagi"] + 24, 0.08, 0.75)
    elif ad in ("yuk_1", "yuk_2", "yuk_3"):
        # Yük: perdesi yükle birlikte çıkan tek nota + kalkana oturan küçük tok vuruş.
        no = int(ad[-1]) - 1
        su.nota(k, stil, a[YUK_NOTA_KAYMASI[no]] + 12, 0.0, 0.75)
        _gum(k, 0.0, 200 + no * 30, 95, 0.09, 0.28)
    elif ad == "yuk_4":
        # 4. yük (Kurtarıcı hazır): tok ve parlak; akorun tamamı birden, derin vuruş ve tiz parıltı.
        for m, guc in [(a["asagi"] + 12, 0.55), (a["sag"] + 12, 0.55), (a["asagi"] + 24, 0.85)]:
            su.nota(k, stil, m, 0.0, guc)
        _gum(k, 0.0, 130, 48, 0.28, 0.55)
        _parilti(k, 0.05, [a["asagi"] + 36, a["sag"] + 36, a["asagi"] + 48], 0.05, 0.05)
    elif ad == "ulti_hazir":
        # Ulti çubuğu doldu: alçak kabarma üstünde yukarı koşan arpej ve sonunda tiz titreşim.
        su.kabarma(k, stil, [a["asagi"] - 12, a["asagi"] - 5], 0.0, 0.25, 1.1, 0.07)
        su.suzulen_hisirti(k, 0.0, 0.35, 800, 6000, 0.08)
        arpej = [a["asagi"] + 12, a["sol"] + 12, a["sag"] + 12, a["asagi"] + 24, a["sag"] + 24]
        for i, m in enumerate(arpej):
            su.nota(k, stil, m, 0.05 + i * 0.05, 0.6)
        for i in range(4):
            su.nota(k, stil, a["asagi"] + 24 + (7 if i % 2 else 0), 0.35 + i * 0.05, 0.18)
    return su.kirp(k.bitir()) * su.ANA_KAZANC


# --- Tek dosyalar ---
def tek(ad):
    k = su.Karisim(2.5)
    if ad == "kalkan_tak":
        # Kalkan takılır: metalik "çın" (uyumsuz kısmi sesler) + tık + alçak oturma vuruşu.
        n = int(0.22 * SR)
        z = su.Zarf(0).lin(0.002, 1).exp(0.2, 0.0005).ornekle(n)
        metal = sum(su.osilator("sine", f, n) * g for f, g in [(1180, 1.0), (1817, 0.55), (2950, 0.3), (4420, 0.15)])
        k.ekle(metal * z, 0.0, 0.16, 0.9)
        n = int(0.02 * SR)
        tik = su.suzgec("bandpass", su.gurultu(0.02), 3200, 2) * su.Zarf(0.6).exp(0.02, 0.001).ornekle(n)
        k.ekle(tik, 0.0, 0.5, 0.3)
        _gum(k, 0.0, 170, 70, 0.14, 0.45)
    elif ad == "ulti_ac":
        # Zaman bükülür: aşağı kayan perde (iki ses, beşli aralıkla) + alçak uğultu + inen hışırtı.
        s = ULTI_AC_SURESI
        n = int(s * SR)
        zarf = su.Zarf(0).lin(0.03, 1).lin(s * 0.6, 0.8).exp(s, 0.001).ornekle(n)
        kayan = _kayan_sin(880, 110, s, 6) + 0.6 * _kayan_sin(587, 73, s, 6)
        kayan = su.suzgec("lowpass", kayan, 2500, 1)
        k.ekle(kayan * zarf, 0.0, 0.2, 1.4)
        t = np.arange(n) / SR
        titreme = 1 + 0.35 * np.sin(2 * np.pi * 7 * t)
        ugultu = (np.sin(2 * np.pi * 55 * t) + 0.5 * np.sin(2 * np.pi * 110 * t)) * titreme
        k.ekle(ugultu * su.Zarf(0).lin(0.12, 1).exp(s, 0.001).ornekle(n), 0.0, 0.32, 0.6)
        kesim = su.Zarf(4500).exp(s, 300).ornekle(n)
        hisirti = su.degisen_alcak_geciren(su.gurultu(s), kesim, 3)
        k.ekle(hisirti * su.Zarf(0).lin(0.05, 1).exp(s, 0.001).ornekle(n), 0.0, 0.1, 1.0)
    elif ad == "kopya":
        # Kopya kalkan fırlar: hafif, yukarı kayan "vınn" ve ince hışırtı.
        s = KOPYA_SURESI
        n = int(s * SR)
        zarf = su.Zarf(0).lin(0.01, 1).exp(s, 0.001).ornekle(n)
        vin = _kayan_sin(520, 1500, s * 0.85, 3)
        vin = np.pad(vin, (0, n - len(vin)), mode="edge") if len(vin) < n else vin[:n]
        k.ekle(vin * zarf, 0.0, 0.18, 0.8)
        hisirti = su.suzgec("bandpass", su.gurultu(s), 2600, 1.2) * zarf
        k.ekle(hisirti, 0.0, 0.12, 0.8)
    elif ad == "ulti_bitis":
        # Baloncuk patlar: yumuşak "pop" ve ardından La minör tiz parıltı.
        _gum(k, 0.0, 330, 90, 0.12, 0.6)
        n = int(0.04 * SR)
        puf = su.suzgec("lowpass", su.gurultu(0.04), 1600, 0) * su.Zarf(0.8).exp(0.04, 0.001).ornekle(n)
        k.ekle(puf, 0.0, 0.35, 0.6)
        _parilti(k, 0.04, [88, 93, 96, 100, 105], 0.045, 0.09)
    return su.kirp(k.bitir()) * su.ANA_KAZANC


def rms_db(x):
    """ses_olc.py ile aynı: bütün dosyanın RMS'i (dBFS)."""
    return _db(float(np.sqrt(np.mean(x * x))))


def seviyele(x, hedef_db, hak_rms_db):
    x = x * 10 ** ((hedef_db - pencere_rms_db(x)) / 20)
    fark = rms_db(x) - hak_rms_db
    if abs(fark) > RMS_PAYI_DB:
        x = x * 10 ** ((np.sign(fark) * RMS_PAYI_DB - fark) / 20)
    tepe = float(np.abs(x).max())
    if tepe > TEPE_SINIRI:
        x = x * (TEPE_SINIRI / tepe)
    return x


def hak_seviyesi(stil, akor):
    """(en yüksek pencere RMS'i, bütün dosya RMS'i) dB."""
    x, _ = sf.read(os.path.join(su.CIKIS, stil, f"hak_{akor}.ogg"), dtype="float64")
    return pencere_rms_db(x), rms_db(x)


def uret():
    satirlar = []
    hak_hepsi = []
    for stil in su.STILLER:
        for akor in su.AKOR_SIRASI:
            pencere, rms = hak_seviyesi(stil, akor)
            hak_hepsi.append((pencere, rms))
            for ad in AKORLU:
                su.tohumla(f"{stil}/{ad}_{akor}")
                x = seviyele(akorlu(stil, ad, akor), pencere + DUZEY_FARKI_DB.get(ad, 0.0), rms)
                yol = os.path.join(su.CIKIS, stil, f"{ad}_{akor}.ogg")
                su.yaz(yol, x)
                satirlar.append((f"{stil}/{ad}_{akor}", pencere, rms, yol))
    ort_pencere = float(np.mean([h[0] for h in hak_hepsi]))
    ort_rms = float(np.mean([h[1] for h in hak_hepsi]))
    for ad in TEKLER:
        su.tohumla(f"yetenek/{ad}")
        x = seviyele(tek(ad), ort_pencere + DUZEY_FARKI_DB.get(ad, 0.0), ort_rms)
        yol = os.path.join(YETENEK_KLASORU, f"{ad}.ogg")
        su.yaz(yol, x)
        satirlar.append((f"yetenek/{ad}", ort_pencere, ort_rms, yol))
    print(f"{'Dosya':<26} {'RMS':>7} {'hakRMS':>7} {'fark':>6} | {'pencere':>7} {'hakPen':>7} {'fark':>6} | "
          f"{'tepe':>6} {'sure':>5}")
    for ad, pencere, rms, yol in satirlar:
        x, _ = sf.read(yol, dtype="float64")
        r, p = rms_db(x), pencere_rms_db(x)
        print(f"{ad:<26} {r:>7.2f} {rms:>7.2f} {r - rms:>6.2f} | {p:>7.2f} {pencere:>7.2f} {p - pencere:>6.2f} | "
              f"{_db(float(np.abs(x).max())):>6.2f} {len(x) / SR:>5.2f}")
    print(f"{len(satirlar)} dosya üretildi")


if __name__ == "__main__":
    uret()

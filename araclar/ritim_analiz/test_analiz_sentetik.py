"""`analiz.py` sentetik doğruluk testi (yavaş; gerçek model çalıştırır).

120 BPM, 4/4, 30 sn sentetik davul üretir: ölçü başında güçlü kick, 2 ve 4'te snare,
sekizlikte hi-hat; her ölçüde bas notası değişir (ölçü başını duymak için).
Beat This! vuruşları ±20 ms içinde bulmalı, ölçü başları kabaca her 4 vuruşta bir olmalı.
"""

import numpy as np
import pytest
import soundfile as sf

import analiz
import sema

SR = 44100
BPM = 120.0
VURUS = 60.0 / BPM  # 0,5 sn
OLCU = 4 * VURUS  # 2,0 sn
ILK_VURUS = 0.25
SURE = 30.0


def _ekle(y, baslangic, sinyal):
    """sinyali y içine baslangic sn'de karıştır (taşmayı kırp)."""
    i = int(round(baslangic * SR))
    j = min(len(y), i + len(sinyal))
    if i >= len(y) or j <= i:
        return
    y[i:j] += sinyal[: j - i]


def _kick(siddet=1.0):
    t = np.arange(int(0.18 * SR)) / SR
    return siddet * np.sin(2 * np.pi * 60 * t) * np.exp(-t / 0.05)


def _snare():
    t = np.arange(int(0.12 * SR)) / SR
    gurultu = np.random.default_rng(1).normal(0, 1, len(t))
    return 0.45 * (gurultu * np.exp(-t / 0.04) + 0.3 * np.sin(2 * np.pi * 200 * t) * np.exp(-t / 0.03))


def _hat(siddet):
    t = np.arange(int(0.05 * SR)) / SR
    gurultu = np.random.default_rng(2).normal(0, 1, len(t))
    return siddet * gurultu * np.exp(-t / 0.012)


def sentetik_uret(yol: str) -> None:
    y = np.zeros(int(SURE * SR))
    olcu_sayisi = int((SURE - ILK_VURUS) / OLCU) + 1
    for olcu_i in range(olcu_sayisi):
        olcu_basi = ILK_VURUS + olcu_i * OLCU
        if olcu_basi >= SURE:
            break
        # 1. vuruş güçlü kick, 3. vuruş hafif kick
        _ekle(y, olcu_basi, _kick(0.95))
        _ekle(y, olcu_basi + 2 * VURUS, _kick(0.55))
        # 2 ve 4. vuruşta snare
        _ekle(y, olcu_basi + VURUS, _snare())
        _ekle(y, olcu_basi + 3 * VURUS, _snare())
        # sekizliklerde hi-hat (vuruşlarda biraz daha güçlü)
        for sekizlik in range(8):
            zaman = olcu_basi + sekizlik * VURUS / 2
            if zaman >= SURE:
                break
            _ekle(y, zaman, _hat(0.16 if sekizlik % 2 == 0 else 0.09))
        # her ölçüde değişen bas notası (armonik ipucu)
        frekans = [110.0, 138.6, 164.8, 123.5, 146.8][olcu_i % 5]
        t = np.arange(int(OLCU * SR)) / SR
        bas = 0.12 * np.sin(2 * np.pi * frekans * t) * np.minimum(1.0, t / 0.05)
        _ekle(y, olcu_basi, bas)
    sf.write(yol, np.clip(y, -1, 1), SR, subtype="PCM_16")


def _isabet_orani(beklenen, bulunan, tolerans=0.02) -> float:
    """Beklenen her an için ±tolerans içinde bir bulunan var mı (oran)."""
    if not len(beklenen):
        return 1.0
    bulunan = np.sort(np.asarray(bulunan, dtype=float))
    if not len(bulunan):
        return 0.0
    i = np.searchsorted(bulunan, beklenen)
    mesafe = np.full(len(beklenen), np.inf)
    for k, idx in enumerate(i):
        if idx < len(bulunan):
            mesafe[k] = abs(bulunan[idx] - beklenen[k])
        if idx > 0:
            mesafe[k] = min(mesafe[k], abs(bulunan[idx - 1] - beklenen[k]))
    return float(np.mean(mesafe <= tolerans))


@pytest.mark.yavas
def test_sentetik_120_bpm(tmp_path):
    yol = str(tmp_path / "sentetik_120.wav")
    sentetik_uret(yol)

    sonuc = analiz.analiz_et(yol, "beat_this")

    assert 119.0 <= sonuc["bpm"] <= 121.0, sonuc["bpm"]
    assert sema.dogrula(sonuc) == [], sema.dogrula(sonuc)

    beklenen_vurus = [ILK_VURUS + k * VURUS for k in range(int((SURE - ILK_VURUS) / VURUS) + 1)]
    beklenen_olcu = [ILK_VURUS + k * OLCU for k in range(int((SURE - ILK_VURUS) / OLCU) + 1)]

    vurus_isabet = _isabet_orani(beklenen_vurus, sonuc["vuruslar"])
    olcu_isabet = _isabet_orani(beklenen_olcu, sonuc["olcu_baslari"])
    # bulunan ölçü başları da gerçekten ölçü başı olmalı (fazla üretim yok)
    olcu_kesinlik = _isabet_orani(sonuc["olcu_baslari"], beklenen_olcu)

    assert vurus_isabet >= 0.95, f"vuruş isabeti {vurus_isabet:.3f}"
    assert olcu_isabet >= 0.90, f"ölçü başı isabeti {olcu_isabet:.3f}"
    assert olcu_kesinlik >= 0.90, f"ölçü başı kesinliği {olcu_kesinlik:.3f}"


def _ceyrek_izgara(vuruslar) -> np.ndarray:
    """Ardışık vuruşların ¼ alt bölümleri (vurguların oturması gereken ızgara)."""
    v = np.asarray(vuruslar, dtype=float)
    noktalar = []
    for a, b in zip(v[:-1], v[1:]):
        noktalar.extend(a + (b - a) * np.arange(4) / 4.0)
    if len(v):
        noktalar.append(float(v[-1]))
    return np.asarray(noktalar, dtype=float)


@pytest.mark.yavas
def test_sentetik_vurgular(tmp_path):
    """Vurgular gerçek davul vuruşlarına oturmalı ve hepsi ¼ ızgarada olmalı."""
    yol = str(tmp_path / "sentetik_vurgu.wav")
    sentetik_uret(yol)

    sonuc = analiz.analiz_et(yol, "beat_this")

    assert sonuc["surum"] == 3
    assert sema.dogrula(sonuc) == [], sema.dogrula(sonuc)

    vurgular = sonuc["vurgular"]
    assert vurgular, "sentetik davulda vurgu bulunmalı"
    assert [v["t"] for v in vurgular] == sorted(v["t"] for v in vurgular), "vurgular artan olmalı"

    beklenen = [ILK_VURUS + k * VURUS for k in range(int((SURE - ILK_VURUS) / VURUS) + 1)]
    perkusif = [v["t"] for v in vurgular if v["tur"] == "perkusif"]
    isabet = _isabet_orani(beklenen, perkusif)
    assert isabet >= 0.90, f"perkusif vurguların %90'ı davulda olmalı (isabet {isabet:.3f})"

    izgara = _ceyrek_izgara(sonuc["vuruslar"])
    zamanlar = np.asarray([v["t"] for v in vurgular], dtype=float)
    en_yakin = np.min(np.abs(izgara[:, None] - zamanlar[None, :]), axis=0)
    assert float(en_yakin.max()) <= 0.0015, f"ızgara dışı vurgu var (en uzak {en_yakin.max():.4f} sn)"


# --- Sürüm 3: uzun notanın perde eğimi (`egim`) ---

EGIM_SR = 22050      # pyin için yeterli, testi hızlı tutar.
EGIM_SURE = 2.0      # glissando süresi (sn)


def _egim_sinyali(f0_bas: float, f0_son: float) -> np.ndarray:
    """Doğrusal perde rampalı sinüs (glissando); sabit ton için f0_bas == f0_son."""
    t = np.arange(int(EGIM_SURE * EGIM_SR)) / EGIM_SR
    frekans = np.linspace(f0_bas, f0_son, len(t)) if f0_son != f0_bas else np.full(len(t), f0_bas)
    faz = 2 * np.pi * np.cumsum(frekans) / EGIM_SR
    return 0.3 * np.sin(faz)


def test_egim_yukselen_glissando():
    """220 → 330 Hz (yaklaşık +7 yarım ses): egim 1."""
    assert analiz.perde_egimi(_egim_sinyali(220.0, 330.0), EGIM_SR) == 1


def test_egim_alan_glissando():
    """330 → 220 Hz: egim -1."""
    assert analiz.perde_egimi(_egim_sinyali(330.0, 220.0), EGIM_SR) == -1


def test_egim_sabit_ton():
    """Sabit 261,6 Hz: egim 0."""
    assert analiz.perde_egimi(_egim_sinyali(261.63, 261.63), EGIM_SR) == 0


def test_egim_bolge_cerceveleri():
    """`_bolge_egimi`, kare aralığını örneğe çevirip aynı sonucu vermeli."""
    sinyal = _egim_sinyali(220.0, 330.0)
    kare = len(sinyal) // analiz.UZUN_HOP
    assert analiz._bolge_egimi(sinyal, EGIM_SR, 0, kare) == 1


# --- Sürüm 3: uzun notalar ---

UZUN_BAS = 10.0      # sabit tonun başlangıcı (sn)
UZUN_SURESI = 2.0    # tam 4 vuruş (120 BPM): tek "uzun ses"
UZUN_FREKANS = 220.0  # A3


def uzun_sentetik_uret(yol: str) -> None:
    """Kısa davul notaları + arada 2 sn süren tek sabit ton (uzun nota).

    Davul ve bas notaları kısa tutulur (ölçü boyu süren bas yok): tek süren ses
    10,0–12,0 sn arasındaki tondur. Kısa notalardan uzun nota çıkmamalı.
    """
    y = np.zeros(int(SURE * SR))
    olcu_sayisi = int((SURE - ILK_VURUS) / OLCU) + 1
    for olcu_i in range(olcu_sayisi):
        olcu_basi = ILK_VURUS + olcu_i * OLCU
        if olcu_basi >= SURE:
            break
        _ekle(y, olcu_basi, _kick(0.95))
        _ekle(y, olcu_basi + 2 * VURUS, _kick(0.55))
        _ekle(y, olcu_basi + VURUS, _snare())
        _ekle(y, olcu_basi + 3 * VURUS, _snare())
        for sekizlik in range(8):
            zaman = olcu_basi + sekizlik * VURUS / 2
            if zaman >= SURE:
                break
            _ekle(y, zaman, _hat(0.16 if sekizlik % 2 == 0 else 0.09))
        # Kısa bas notası (0,18 sn): harmonik ama süreksiz.
        frekans = [110.0, 138.6, 164.8, 123.5, 146.8][olcu_i % 5]
        t = np.arange(int(0.18 * SR)) / SR
        bas = 0.12 * np.sin(2 * np.pi * frekans * t) * np.exp(-t / 0.08)
        _ekle(y, olcu_basi, bas)
    # Tek uzun ses: sabit genlikli, 5 ms giriş/çıkış rampalı ton.
    t = np.arange(int(UZUN_SURESI * SR)) / SR
    ton = 0.22 * np.sin(2 * np.pi * UZUN_FREKANS * t)
    ton *= np.minimum(1.0, np.minimum(t / 0.005, (UZUN_SURESI - t) / 0.005))
    _ekle(y, UZUN_BAS, ton)
    sf.write(yol, np.clip(y, -1, 1), SR, subtype="PCM_16")


@pytest.mark.yavas
def test_sentetik_uzun_nota(tmp_path):
    """Tek 2 sn'lik sabit ton tam bir uzun nota olmalı; kısa notalardan uzun çıkmamalı."""
    yol = str(tmp_path / "sentetik_uzun.wav")
    uzun_sentetik_uret(yol)

    sonuc = analiz.analiz_et(yol, "beat_this")

    assert sonuc["surum"] == 3
    assert sema.dogrula(sonuc) == [], sema.dogrula(sonuc)

    uzunlar = sonuc["uzunlar"]
    assert len(uzunlar) == 1, f"tam bir uzun nota beklenir, {len(uzunlar)} bulundu: {uzunlar}"
    uzun = uzunlar[0]
    assert abs(uzun["bas"] - UZUN_BAS) <= VURUS, f"bas {uzun['bas']} ~ {UZUN_BAS} olmalı"
    assert abs(uzun["bit"] - (UZUN_BAS + UZUN_SURESI)) <= VURUS, \
        f"bit {uzun['bit']} ~ {UZUN_BAS + UZUN_SURESI} olmalı"
    assert 0.0 <= uzun["guc"] <= 1.0, uzun["guc"]

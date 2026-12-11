"""analiz.json şeması testleri (sürüm 1)."""

import json

import pytest

from sema import ETIKETLER, dogrula, yaz


def gecerli_ornek() -> dict:
    """Şema kurallarına uyan küçük bir örnek (10 sn, 120 BPM, 4/4)."""
    return {
        "surum": 1,
        "sure": 10.0,
        "bpm": 120.0,
        "vuruslar": [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 9.5],
        "olcu_baslari": [0.5, 2.5],
        "bolumler": [
            {"bas": 0.5, "bit": 4.0, "etiket": "intro"},
            {"bas": 4.0, "bit": 10.0, "etiket": "verse"},
        ],
        "enerji": {"adim": 0.1, "degerler": [0.5] * 100},
        "kaynak": {"vurus": "test 1", "bolum": "test 1"},
    }


def gecerli_v2_ornek() -> dict:
    """Sürüm 2: bölümlerde `kume`, şarkıda `vurgular` (10 sn, 120 BPM, 4/4)."""
    analiz = gecerli_ornek()
    analiz["surum"] = 2
    analiz["bolumler"] = [
        {"bas": 0.5, "bit": 4.0, "etiket": "intro", "kume": 0},
        {"bas": 4.0, "bit": 10.0, "etiket": "verse", "kume": 1},
    ]
    analiz["vurgular"] = [
        {"t": 0.5, "guc": 0.9, "tur": "perkusif"},
        {"t": 1.0, "guc": 0.4, "tur": "melodik"},
        {"t": 2.5, "guc": 0.7, "tur": "perkusif"},
    ]
    return analiz


def gecerli_v3_ornek() -> dict:
    """Sürüm 3: v2 + şarkıda `uzunlar` (10 sn, 120 BPM, 4/4)."""
    analiz = gecerli_v2_ornek()
    analiz["surum"] = 3
    analiz["uzunlar"] = [
        {"bas": 1.0, "bit": 3.0, "guc": 0.8, "egim": 1},
        {"bas": 5.0, "bit": 7.5, "guc": 0.4, "egim": 0},
    ]
    return analiz


def test_gecerli_ornek_gecer():
    assert dogrula(gecerli_ornek()) == []


def test_v2_gecerli():
    assert dogrula(gecerli_v2_ornek()) == []


def test_v2_bilinmeyen_vurgu_turu_hata():
    analiz = gecerli_v2_ornek()
    analiz["vurgular"][1]["tur"] = "vokal"
    hatalar = dogrula(analiz)
    assert any("vurgular" in h and "tur" in h for h in hatalar), hatalar


def test_v2_kume_eksik_hata():
    analiz = gecerli_v2_ornek()
    del analiz["bolumler"][0]["kume"]
    hatalar = dogrula(analiz)
    assert any("kume" in h for h in hatalar), hatalar


def test_v3_gecerli():
    assert dogrula(gecerli_v3_ornek()) == []


def test_v3_uzun_bit_bastan_once_hata():
    analiz = gecerli_v3_ornek()
    analiz["uzunlar"][0]["bit"] = 0.5  # bas 1.0'dan küçük
    hatalar = dogrula(analiz)
    assert any("uzunlar" in h for h in hatalar), hatalar


def test_v3_uzunlar_eksik_hata():
    analiz = gecerli_v3_ornek()
    del analiz["uzunlar"]
    hatalar = dogrula(analiz)
    assert any("uzunlar" in h for h in hatalar), hatalar


def test_v3_egim_2_hata():
    analiz = gecerli_v3_ornek()
    analiz["uzunlar"][0]["egim"] = 2
    hatalar = dogrula(analiz)
    assert any("egim" in h for h in hatalar), hatalar


def test_v3_egim_yoksa_gecerli():
    """`egim` isteğe bağlı: eski sürüm 3 dosyaları da geçerli (okuyucu 0 sayar)."""
    analiz = gecerli_v3_ornek()
    del analiz["uzunlar"][0]["egim"]
    assert dogrula(analiz) == []


def test_olcu_basi_vurus_degilse_hata():
    analiz = gecerli_ornek()
    analiz["olcu_baslari"] = [0.5, 2.55]  # 2.55 bir vuruş değil
    hatalar = dogrula(analiz)
    assert any("olcu_baslari" in h for h in hatalar), hatalar


def test_bolum_boslugu_hata():
    analiz = gecerli_ornek()
    analiz["bolumler"][1]["bas"] = 4.2  # önceki bölüm 4.0'da bitiyor
    hatalar = dogrula(analiz)
    assert any("bolumler" in h for h in hatalar), hatalar


def test_bilinmeyen_etiket_hata():
    analiz = gecerli_ornek()
    analiz["bolumler"][0]["etiket"] = "nakarat"
    hatalar = dogrula(analiz)
    assert any("etiket" in h for h in hatalar), hatalar


def test_enerji_araligi_hata():
    analiz = gecerli_ornek()
    analiz["enerji"]["degerler"][0] = 1.2
    hatalar = dogrula(analiz)
    assert any("enerji" in h for h in hatalar), hatalar


def test_yaz_utf8_ve_girinti(tmp_path):
    analiz = gecerli_ornek()
    analiz["bolumler"][0]["etiket"] = "intro"
    yol = tmp_path / "analiz.json"
    yaz(analiz, str(yol))
    metin = yol.read_text(encoding="utf-8")
    assert '"surum": 1' in metin
    assert "\n  " in metin  # 2 boşluk girinti
    assert json.loads(metin)["bolumler"][1]["etiket"] == "verse"


def test_etiket_kumesi_spec_ile_ayni():
    assert ETIKETLER == {
        "intro", "verse", "chorus", "bridge", "inst", "solo", "break", "outro", "start", "end",
    }


def test_bpm_kare_basamagina_kilitlenmez():
    """Model vuruşları 20 ms'lik karelere oturur; 132 BPM medyanla 130,4'e düşüyordu."""
    import numpy as np
    from analiz import bpm_hesapla
    gercek = np.arange(200) * (60.0 / 132.0) + 0.5
    kareli = np.round(gercek / 0.02) * 0.02
    kareli = np.delete(kareli, [50, 51, 120])  # model boşlukları ortalamayı bozmamalı
    assert abs(bpm_hesapla(kareli) - 132.0) <= 0.2

"""Şarkı + `analiz.json` → tıklı dinleme kaydı ve bölüm listesi.

Kullanım:
    python tik_kaydi.py <şarkı> <analiz.json>

Çıktı (analiz.json'un yanına, `build/ritim/`):
    <ad>_<yöntem>_tik.wav        şarkının kendi örnek hızında, stereo, 16 bit
    <ad>_<yöntem>_bolumler.txt   her satır: mm:ss.s  etiket

Tıklar: ölçü başı 1500 Hz/30 ms (güçlü), diğer vuruşlar 1000 Hz/20 ms (yarım genlik),
bölüm değişiminde 600→1200 Hz yükselen 150 ms "vınnn"; şarkı −3 dB kısılır.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

KOK = Path(__file__).resolve().parents[2]
SARKI_KISMA_DB = -3.0  # şarkı seviyesi
OLCU_DAKIKA = 0.0  # kullanılmıyor; okunabilirlik için tutuldu

OLCU_TIK = {"frekans": 1500.0, "sure": 0.030, "oran": 0.55}  # şarkı tepe değerine oran
VURUS_TIK = {"frekans": 1000.0, "sure": 0.020, "oran": 0.275}  # ölçü başının yarısı
BOLUM_SES = {"frekans_bas": 600.0, "frekans_son": 1200.0, "sure": 0.150, "oran": 0.45}


def _tık(frekans: float, sure: float, oran: float, sr: int, tepe: float) -> np.ndarray:
    """Kısa, yumuşak başlangıçlı sintilasyon tıkı."""
    t = np.arange(int(sure * sr)) / sr
    zarf = np.exp(-t / (sure / 4.0)) * np.minimum(1.0, t / 0.0015)
    return (oran * tepe) * np.sin(2 * np.pi * frekans * t) * zarf


def _vinnn(sr: int, tepe: float) -> np.ndarray:
    """600 → 1200 Hz yükselen 150 ms 'vınnn'."""
    sure = BOLUM_SES["sure"]
    t = np.arange(int(sure * sr)) / sr
    f0, f1 = BOLUM_SES["frekans_bas"], BOLUM_SES["frekans_son"]
    faz = 2 * np.pi * (f0 * t + (f1 - f0) / (2 * sure) * t**2)
    zarf = np.hanning(len(t))
    return (BOLUM_SES["oran"] * tepe) * np.sin(faz) * zarf


def _ekle(kanal: np.ndarray, baslangic: float, sinyal: np.ndarray, sr: int) -> None:
    i = int(round(baslangic * sr))
    if i < 0 or i >= len(kanal):
        return
    j = min(len(kanal), i + len(sinyal))
    kanal[i:j] += sinyal[: j - i]


def _mmss(sn: float) -> str:
    dakika = int(sn // 60)
    saniye = sn - dakika * 60
    return f"{dakika:02d}:{saniye:04.1f}"


def _cikti_adlari(sarki: Path, analiz_yolu: Path) -> tuple[Path, Path]:
    """`<ad>_<yöntem>_analiz.json` → `<ad>_<yöntem>_tik.wav` / `_bolumler.txt`."""
    kok = re.sub(r"_analiz$", "", analiz_yolu.stem)
    if kok == analiz_yolu.stem:
        kok = f"{sarki.stem}_tik"
    return analiz_yolu.with_name(f"{kok}_tik.wav"), analiz_yolu.with_name(f"{kok}_bolumler.txt")


def tikli_kayit(sarki: str, analiz_yolu: str) -> tuple[str, str]:
    sarki_yolu = Path(sarki)
    analiz_yolu = Path(analiz_yolu)
    with open(analiz_yolu, "r", encoding="utf-8") as dosya:
        analiz = json.load(dosya)

    y, sr = sf.read(str(sarki_yolu), dtype="float64", always_2d=True)
    if y.shape[1] == 1:
        y = np.repeat(y, 2, axis=1)
    y = y * (10.0 ** (SARKI_KISMA_DB / 20.0))

    tepe = float(np.max(np.abs(y))) if y.size else 0.0
    if tepe <= 0:
        tepe = 0.5

    olcu = _tık(OLCU_TIK["frekans"], OLCU_TIK["sure"], OLCU_TIK["oran"], sr, tepe)
    vurus = _tık(VURUS_TIK["frekans"], VURUS_TIK["sure"], VURUS_TIK["oran"], sr, tepe)
    vinnn = _vinnn(sr, tepe)

    olcu_kumesi = {round(float(t), 3) for t in analiz.get("olcu_baslari", [])}
    for t in analiz.get("vuruslar", []):
        t = float(t)
        ses = olcu if round(t, 3) in olcu_kumesi else vurus
        for kanal in range(2):
            _ekle(y[:, kanal], t, ses, sr)
    for bolum in analiz.get("bolumler", []):
        for kanal in range(2):
            _ekle(y[:, kanal], float(bolum["bas"]), vinnn, sr)

    y = np.clip(y, -1.0, 1.0)
    tik_yolu, bolum_yolu = _cikti_adlari(sarki_yolu, analiz_yolu)
    sf.write(str(tik_yolu), y, sr, subtype="PCM_16")

    with open(bolum_yolu, "w", encoding="utf-8", newline="\n") as dosya:
        for bolum in analiz.get("bolumler", []):
            dosya.write(f"{_mmss(float(bolum['bas']))}  {bolum['etiket']}\n")

    return str(tik_yolu), str(bolum_yolu)


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) != 2:
        print("Kullanım: python tik_kaydi.py <şarkı> <analiz.json>")
        return 2
    sarki, analiz_yolu = argv
    if not Path(sarki).exists():
        print(f"HATA: şarkı bulunamadı: {sarki}")
        return 1
    if not Path(analiz_yolu).exists():
        print(f"HATA: analiz bulunamadı: {analiz_yolu}")
        return 1
    tik, bolumler = tikli_kayit(sarki, analiz_yolu)
    print(f"Tıklı kayıt : {tik}")
    print(f"Bölüm listesi: {bolumler}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

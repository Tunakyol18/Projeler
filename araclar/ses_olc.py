"""Verilen ses dosyalarının (.ogg/.wav) RMS ve tepe dBFS değerlerini ölçer."""

import glob
import math
import sys
from pathlib import Path

import numpy as np
import soundfile as sf


def db_hesapla(deger: float) -> float:
    if deger <= 1e-12:
        return -120.0
    return 20.0 * math.log10(deger)


def dosya_olc(yol: Path) -> tuple[float, float, float]:
    veri, sr = sf.read(str(yol), dtype="float64")
    if veri.size == 0:
        return -120.0, -120.0, 0.0
    rms = float(np.sqrt(np.mean(veri * veri)))
    tepe = float(np.max(np.abs(veri)))
    sure = len(veri) / float(sr)
    return db_hesapla(rms), db_hesapla(tepe), sure


def yollari_ac(arglar: list[str]) -> list[Path]:
    sonuc: list[Path] = []
    for arg in arglar:
        if any(c in arg for c in "*?[]"):
            for eslesen in sorted(glob.glob(arg)):
                sonuc.append(Path(eslesen))
        else:
            sonuc.append(Path(arg))
    return sonuc


def main() -> int:
    if len(sys.argv) < 2:
        print("Kullanım: python araclar/ses_olc.py <dosya_veya_desen> [...]")
        return 1
    yollar = yollari_ac(sys.argv[1:])
    if not yollar:
        print("Eşleşen dosya bulunamadı.")
        return 1
    print(f"{'Dosya':<42} {'RMS (dBFS)':>12} {'Tepe (dBFS)':>12} {'Süre (sn)':>10}")
    print("-" * 80)
    for yol in yollar:
        rms_db, tepe_db, sure = dosya_olc(yol)
        print(f"{str(yol):<42} {rms_db:>12.2f} {tepe_db:>12.2f} {sure:>10.2f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

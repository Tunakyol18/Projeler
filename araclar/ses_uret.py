"""TheShield ses efektlerini kodla üretir (PLAN.md §15). İnternetten indirme yok.

Kullanım:  cd araclar && python ses_uret.py
           →  sesler/fiyuv_ruzgar.wav, sesler/fiyuv_savurma.wav, sesler/fiyuv_girdap.wav

  fiyuv_ruzgar  : ok fırlarken kalın, yumuşak bir rüzgar ("fuuv").
  fiyuv_savurma : sopa savurur gibi kısa "vşş"; oyun her okta bu ikisinden birini çalar.
  fiyuv_girdap  : Girdap okları için yavaşça kabarıp inen kalın rüzgar.
Sayıları değiştirip yeniden çalıştırmak yeter; Godot dosyaları açılışta yeniden içe aktarır.
"""
import math
import wave
from pathlib import Path

import numpy as np

ORNEK_HIZI = 44100
KLASOR = Path(__file__).resolve().parent.parent / "sesler"
rng = np.random.default_rng(7)


def bant_suzgeci(sinyal, merkez_hz, q=2.5):
    """Merkez frekansı her örnekte değişebilen durum-değişkenli bant geçiren süzgeç.
    Tek kat yumuşak kalır (tizler sızar); sesler iki kat uygular."""
    cikti = np.zeros_like(sinyal)
    alcak = bant = 0.0
    for i, x in enumerate(sinyal):
        f = 2.0 * math.sin(math.pi * min(merkez_hz[i], ORNEK_HIZI / 6) / ORNEK_HIZI)
        yuksek = x - alcak - bant / q
        bant += f * yuksek
        alcak += f * bant
        cikti[i] = bant
    return cikti


def zarf(n, atak, tepe, sonme=4.5):
    """Yumuşak başlayan (tık yok), tepe noktasından sonra sönen ses düzeyi."""
    t = np.linspace(0.0, 1.0, n)
    yukselis = np.clip(t / atak, 0.0, 1.0) ** 2
    sonme = np.where(t < tepe, 1.0, np.exp(-sonme * (t - tepe) / (1.0 - tepe)))
    son_kirpma = np.clip((1.0 - t) / 0.04, 0.0, 1.0)  # Sonda sıfıra in: tık olmasın.
    return yukselis * sonme * son_kirpma


def kaydet(ad, sinyal, tepe_db=-3.0):
    sinyal = sinyal / np.max(np.abs(sinyal)) * 10 ** (tepe_db / 20.0)
    veri = (sinyal * 32767).astype("<i2")
    with wave.open(str(KLASOR / f"{ad}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(ORNEK_HIZI)
        w.writeframes(veri.tobytes())
    print(f"{ad}.wav  {len(sinyal) / ORNEK_HIZI:.2f} sn")


if __name__ == "__main__":
    # Kullanıcının seçimi (2026-12-06, tablette dinlenerek): ok için yumuşak rüzgar ve savurma
    # (oyun her okta birini rastgele çalar), Girdap için dönen rüzgar. Çeşitler ve diğer
    # adaylar ses_denemeleri.py'de.
    from ses_denemeleri import donen_ruzgar, savurma, yumusak_ruzgar

    kaydet("fiyuv_ruzgar", yumusak_ruzgar())
    kaydet("fiyuv_savurma", savurma())
    kaydet("fiyuv_girdap", donen_ruzgar())

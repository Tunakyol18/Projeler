"""Bir ses dosyasını (wav) Basic Pitch ile notaya çevirir; not olaylarını JSON'a yazar.
Kullanım: python araclar/sarki_notala.py giris.wav cikis.json
JSON: [[baslangic_sn, bitis_sn, perde, genlik(0-1)], ...]  (zamana göre sıralı)
"""
import json
import sys
import warnings

warnings.filterwarnings("ignore")


def notala(wav_yolu, onset_esigi=0.5, frame_esigi=0.3, en_kisa_ms=60.0):
    from basic_pitch.inference import predict
    _, _, olaylar = predict(wav_yolu, onset_threshold=onset_esigi, frame_threshold=frame_esigi,
                            minimum_note_length=en_kisa_ms, minimum_frequency=60.0, maximum_frequency=2100.0,
                            melodia_trick=True)
    return sorted([[round(float(b), 4), round(float(s), 4), int(p), round(float(g), 3)]
                   for b, s, p, g, _ in olaylar])


if __name__ == "__main__":
    n = notala(sys.argv[1])
    json.dump(n, open(sys.argv[2], "w"), separators=(",", ":"))
    print(len(n), "nota")

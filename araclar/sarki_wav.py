"""Şarkıyı (mp3/aac/...) PyAV ile 44,1 kHz stereo wav'a çevirir: python araclar/sarki_wav.py giris cikis.wav"""
import sys
import av
import numpy as np
import soundfile as sf


def wava(giris, cikis, sr=44100):
    kap = av.open(giris)
    akim = kap.streams.audio[0]
    res = av.AudioResampler(format="fltp", layout="stereo", rate=sr)
    parcalar = []
    for kare in kap.decode(akim):
        for y in res.resample(kare):
            parcalar.append(y.to_ndarray())
    for y in res.resample(None) or []:
        parcalar.append(y.to_ndarray())
    x = np.concatenate(parcalar, axis=1).T
    sf.write(cikis, x, sr)
    return len(x) / sr


if __name__ == "__main__":
    print("sure %.1f sn" % wava(sys.argv[1], sys.argv[2]))

import json, os, sys, unittest
import numpy as np
import soundfile as sf
sys.path.insert(0, os.path.dirname(__file__))
import rush_e_ses as S

KOK = os.path.join(os.path.dirname(__file__), "..")
SR = 44100


class SesTest(unittest.TestCase):
    def test_piyano_notasi_uzunlugu_ve_tepe(self):
        x = S.piyano_notasi(60, 1.0, 100)
        self.assertLessEqual(abs(len(x) - SR), 1)
        self.assertTrue(0.05 < np.abs(x).max() <= 1.0)

    def test_perde_frekansi(self):
        x = S.piyano_notasi(69, 1.0, 100)[:SR // 2]
        f = np.fft.rfftfreq(len(x), 1 / SR)[np.argmax(np.abs(np.fft.rfft(x * np.hanning(len(x)))))]
        self.assertAlmostEqual(f, 440.0, delta=3)

    def test_nota_kisa_soner(self):
        x = S.piyano_notasi(64, S.NOTA_SURESI, 110)
        bas = np.sqrt(np.mean(x[:SR // 10] ** 2))
        son = np.sqrt(np.mean(x[-SR // 10:] ** 2))
        self.assertLess(son, bas * 0.1)

    def test_cikti_dosyalari(self):
        d = os.path.join(KOK, "rush_e")
        if not os.path.exists(os.path.join(d, "eslik.ogg")):
            self.skipTest("önce python araclar/rush_e_ses.py")
        h = json.load(open(os.path.join(d, "harita.json")))
        for p in {o["nota"] for o in h["oklar"]}:
            self.assertTrue(os.path.exists(os.path.join(d, "nota_%d.ogg" % p)), p)
        bilgi = sf.info(os.path.join(d, "eslik.ogg"))
        self.assertAlmostEqual(bilgi.duration, h["sure"], delta=0.5)
        toplam = sum(os.path.getsize(os.path.join(d, f)) for f in os.listdir(d))
        self.assertLess(toplam, 15 * 1024 * 1024)


if __name__ == "__main__":
    unittest.main()

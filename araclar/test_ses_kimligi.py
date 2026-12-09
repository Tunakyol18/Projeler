import unittest

import numpy as np

from araclar import ok_sesleri, ses_uret


class TestOkSesleri(unittest.TestCase):
    def test_onbir_ozel_ok_tanimli(self):
        beklenen = [
            "su", "sonik", "glitch", "karadelik", "gunes", "diken",
            "alev", "kristal", "reaktor", "nova", "hilal",
        ]
        self.assertEqual(ok_sesleri.OZEL_OKLAR, beklenen)

    def test_ok_sesleri_denge_ve_perde(self):
        # Temsili notalar (E4=64) ve kademe 1 & 4: süre, tepe, RMS dengesi ve temel perde netliği.
        for skin in ok_sesleri.OZEL_OKLAR:
            for kademe in (1, 4):
                x = ok_sesleri.ok_notasi_uret(skin, 64, kademe) * ses_uret.ANA_KAZANC
                sure = len(x) / ses_uret.SR
                tepe = float(np.abs(x).max())
                ilk_govde = x[: int(0.35 * ses_uret.SR)]
                rms_db = 20.0 * np.log10(max(float(np.sqrt(np.mean(ilk_govde ** 2))), 1e-9))
                self.assertTrue(0.7 <= sure <= 5.0, f"{skin} k{kademe} süre={sure:.2f}")
                self.assertLessEqual(tepe, 0.96, f"{skin} k{kademe} tepe={tepe:.3f}")
                self.assertTrue(-26.0 <= rms_db <= -9.0, f"{skin} k{kademe} rms={rms_db:.1f} dB")
                # Temel perde veya oktav katı (E4=329.63 Hz; 0.5x, 1x, 2x) spektrumda belirgin olmalı.
                f0 = ses_uret.midi_hz(64)
                n_fft = int(0.25 * ses_uret.SR)
                pencere = x[:n_fft] * np.hanning(n_fft)
                spek = np.abs(np.fft.rfft(pencere))
                frek = np.fft.rfftfreq(n_fft, 1.0 / ses_uret.SR)
                hedef_enerji = sum(
                    spek[(frek >= f0 * m * 0.94) & (frek <= f0 * m * 1.06)].max(initial=0.0)
                    for m in (0.5, 1.0, 2.0)
                )
                self.assertGreater(hedef_enerji, spek.max() * 0.45, f"{skin} k{kademe} perde zayıf")

    def test_ok_kademe_4_kademe_1den_guclu(self):
        for skin in ok_sesleri.OZEL_OKLAR:
            x1 = ok_sesleri.ok_notasi_uret(skin, 60, 1)[: int(0.35 * ses_uret.SR)]
            x4 = ok_sesleri.ok_notasi_uret(skin, 60, 4)[: int(0.35 * ses_uret.SR)]
            self.assertGreater(
                float(np.sqrt(np.mean(x4 ** 2))),
                float(np.sqrt(np.mean(x1 ** 2))) * 1.03,
                f"{skin} k4>k1 değil",
            )


class TestCekirdekSesleri(unittest.TestCase):
    def test_akorlar_ve_melodiler_dogal_la_minorde(self):
        from araclar import cekirdek_sesleri
        dogal_la_minor = {0, 2, 4, 5, 7, 9, 11}  # C, D, E, F, G, A, B (G#=8 yasak)
        for akor_ad, akor in cekirdek_sesleri.CEKIRDEK_AKORLAR.items():
            for m in [akor["kok"]] + list(akor["sesler"]):
                self.assertIn(m % 12, dogal_la_minor, f"{akor_ad} disonans nota: {m}")
        for ad, tanim in cekirdek_sesleri.CEKIRDEK_TANIMLARI.items():
            self.assertEqual(len(tanim["akorlar"]), 8, f"{ad} 8 ölçü olmalı")
            for akor_ad in tanim["akorlar"]:
                self.assertIn(akor_ad, cekirdek_sesleri.CEKIRDEK_AKORLAR, f"{ad} bilinmeyen akor: {akor_ad}")
            b0, b1, b2 = tanim["bantlar"]
            self.assertTrue(b0 < b1 < b2, f"{ad} ekolayzır bantları artan olmalı")

    def test_cekirdek_dongu_ve_armoni(self):
        from araclar import cekirdek_sesleri
        beklenen_n = round(16.0 * ses_uret.SR)
        for cekirdek in cekirdek_sesleri.CEKIRDEK_SIRASI:
            rms_ler = []
            for kademe in (1, 4):
                x = cekirdek_sesleri.cekirdek_dongusu_uret(cekirdek, kademe) * ses_uret.ANA_KAZANC
                self.assertEqual(len(x), beklenen_n, f"{cekirdek} k{kademe} uzunluk hatalı")
                self.assertLessEqual(float(np.abs(x).max()), 0.96, f"{cekirdek} k{kademe} patlama")
                self.assertLess(abs(float(x[-1] - x[0])), 0.02, f"{cekirdek} k{kademe} dikiş sıçraması")
                rms_ler.append(float(np.sqrt(np.mean(x ** 2))))
            self.assertGreater(rms_ler[1], rms_ler[0] * 1.15, f"{cekirdek} k4>k1 enerji artışı yok")


if __name__ == "__main__":
    unittest.main()

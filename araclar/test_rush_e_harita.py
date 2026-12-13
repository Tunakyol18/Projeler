import os, re, sys, unittest
sys.path.insert(0, os.path.dirname(__file__))
import rush_e_harita as H
from rush_e_midi import Nota, oku

KOK = os.path.join(os.path.dirname(__file__), "..")


def n(t, p, v=100):
    return Nota(t, t + 0.1, p, v)


def izler_melodi(*notalar):
    return [[], [], list(notalar)]


class HaritaTest(unittest.TestCase):
    def test_vuruktaki_en_ust_nota_ok_olur(self):
        h = H.harita_uret(izler_melodi(n(1.0, 64), n(1.0, 76), n(1.0, 52)), 5.0)
        self.assertEqual([o["nota"] for o in h["oklar"]], [76])
        self.assertEqual(sorted(x[2] for x in h["hayalet_notalari"]), [52, 64])

    def test_en_kisa_aralik_uygulanir(self):
        h = H.harita_uret(izler_melodi(*[n(i * 0.1, 64) for i in range(10)]), 2.0)
        z = [o["zaman"] for o in h["oklar"]]
        for a, b in zip(z, z[1:]):
            self.assertGreaterEqual(b - a, 0.15 - 1e-9)

    def test_yon_kurali(self):
        h = H.harita_uret(izler_melodi(n(1, 64), n(2, 64), n(3, 66), n(4, 62), n(5, 80)), 6.0)
        self.assertEqual([o["yon"] for o in h["oklar"]], [0, 0, 1, 0, 2])

    def test_yon_degisiminde_bosluk(self):
        # ters yön 0,18 sn ister
        h = H.harita_uret(izler_melodi(n(1.0, 64), n(1.16, 80)), 3.0)
        self.assertEqual(len(h["oklar"]), 1)  # 16 yarım ton sıçrama = ters yön, 0,16 < 0,18
        h = H.harita_uret(izler_melodi(n(1.0, 64), n(1.20, 80)), 3.0)
        self.assertEqual(len(h["oklar"]), 2)

    def test_sabitler_gd_ile_ayni(self):
        gd = open(os.path.join(KOK, "scriptler", "rush_e.gd"), encoding="utf8").read()
        def al(ad):
            return float(re.search(ad + r"\s*(?::=|=)\s*([\d.]+)", gd).group(1))
        self.assertEqual(al("ON_BOSLUK"), H.ON_BOSLUK)
        self.assertEqual(al("KOMSU_BOSLUK"), H.KOMSU_BOSLUK)
        self.assertEqual(al("TERS_BOSLUK"), H.TERS_BOSLUK)
        self.assertEqual(al("SIFRA_SICRAMA"), H.SIFRA_SICRAMA)
        liste = re.search(r"EN_KISA_ARALIK[^=]*=\s*\[([^\]]*)\]", gd).group(1)
        self.assertEqual([float(x) for x in liste.split(",")], H.EN_KISA_ARALIK)
        liste = re.search(r"BOLUM_BASLARI[^=]*=\s*\[([^\]]*)\]", gd).group(1)
        self.assertEqual([float(x) for x in liste.split(",")], H.BOLUM_BASLARI)

    def test_gercek_dosya(self):
        izler, sure = oku(os.path.join(KOK, "rush_e_real.mid"))
        h = H.harita_uret(izler, sure)
        o = h["oklar"]
        self.assertTrue(150 <= len(o) <= 2500, len(o))
        self.assertEqual(o[0]["zaman"], 0.0)
        self.assertTrue(all(0 <= x["yon"] <= 3 for x in o))
        z = [x["zaman"] for x in o]
        self.assertEqual(z, sorted(z))


if __name__ == "__main__":
    unittest.main()

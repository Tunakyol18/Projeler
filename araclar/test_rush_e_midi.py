import os, sys, unittest
sys.path.insert(0, os.path.dirname(__file__))
import rush_e_midi

MIDI = os.path.join(os.path.dirname(__file__), "..", "rush_e_real.mid")


class MidiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.izler, cls.sure = rush_e_midi.oku(MIDI)

    def test_ilk_notalar_dogru_zamanda(self):
        nl = sorted(self.izler[2])[:4]
        for n, beklenen in zip(nl, (0.0, 4.0, 6.0, 8.0)):
            self.assertAlmostEqual(n.baslangic_sn, beklenen, delta=0.01)
            self.assertEqual(n.perde, 64)

    def test_sure(self):
        self.assertAlmostEqual(self.sure, 139.2, delta=0.5)

    def test_siralilik(self):
        for iz in self.izler:
            for n in iz:
                self.assertGreaterEqual(n.bitis_sn, n.baslangic_sn)


if __name__ == "__main__":
    unittest.main()

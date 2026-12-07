extends TestTemel

# Bölümler ekranı (PLAN.md §20): saldırı dizisinin kartları ve odak sınırları.

const YOL := "res://arayuz/bolumler_ekrani.gd"


func test_kart_adlari() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	var beklenen: Array = Saldirilar.SIRA.duplicate()
	beklenen.append_array(["YAKINDA", "YAKINDA", "YAKINDA"])
	dogrula(b.kart_adlari() == beklenen, "kartlar sıra + 3 'Pek yakında' olmalı, %s" % [b.kart_adlari()])


func test_odak_sinirla() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	dogrula(b.odak_sinirla(-1, 10) == 0, "ilk kartın solu yok")
	dogrula(b.odak_sinirla(10, 10) == 9, "son kartın sağı yok")
	dogrula(b.odak_sinirla(4, 10) == 4, "aradaki odak aynen")


func test_lastikli_kayma() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("lastikli_kayma"):
		dogrula(false, "lastikli_kayma() yok")
		return
	dogrula(is_equal_approx(b.lastikli_kayma(2.4, 10), 2.4), "aralıktaki kayma aynen kalmalı")
	dogrula(is_equal_approx(b.lastikli_kayma(-1.0, 10), -0.35), "sol uçta taşan kısım 0,35 ile esnemeli")
	dogrula(is_equal_approx(b.lastikli_kayma(10.0, 10), 9.35), "sağ uçta taşan kısım 0,35 ile esnemeli")


func test_yavas_birakma_en_yakina() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("birakma_hedefi"):
		dogrula(false, "birakma_hedefi() yok")
		return
	dogrula(b.birakma_hedefi(1.4, 0.5, 10) == 1, "1,4 yavaş bırakış → 1")
	dogrula(b.birakma_hedefi(1.6, -0.5, 10) == 2, "1,6 yavaş bırakış → 2")
	dogrula(b.birakma_hedefi(0.0, 0.0, 10) == 0, "0,0 durarak bırakış → 0")


func test_fiske_kart_atlatir() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("birakma_hedefi"):
		dogrula(false, "birakma_hedefi() yok")
		return
	dogrula(b.birakma_hedefi(1.0, -1.3, 10) == 2, "sola fiske (-1,3) 1 kart atlatmalı → 2")
	dogrula(b.birakma_hedefi(1.0, -3.7, 10) == 4, "sola fiske (-3,7) 3 kart atlatmalı → 4")
	dogrula(b.birakma_hedefi(1.0, -20.0, 10) == 5, "sert fiske en çok 4 kart atlatmalı → 5")
	dogrula(b.birakma_hedefi(1.3, -1.3, 10) == 2, "yarı yoldan sola fiske: önce 1'e taban, +1 → 2")
	dogrula(b.birakma_hedefi(3.0, 2.5, 10) == 1, "sağa fiske (2,5) 2 kart geri gitmeli → 1")
	dogrula(b.birakma_hedefi(8.5, -9.0, 10) == 9, "uçta fiske son karta kırpılmalı → 9")

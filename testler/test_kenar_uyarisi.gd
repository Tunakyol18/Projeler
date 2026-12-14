extends TestTemel

# Görev 7: Boss'un son aşamasında ekran kenarlarında titreyen uyarı çerçevesi.

const BETIK := "res://arayuz/kenar_uyarisi.gd"


func test_cerceve_kalinligi() -> void:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var s = load(BETIK)
	dogrula(is_equal_approx(s.cerceve_kalinligi(1000.0, 1.0), 20.0),
		"tam güçte kalınlık kısa kenarın 0,02'si olmalı")
	dogrula(is_equal_approx(s.cerceve_kalinligi(1000.0, 0.0), 0.0),
		"güç 0 iken kalınlık 0 olmalı")
	dogrula(is_equal_approx(s.cerceve_kalinligi(1000.0, 0.5), 10.0),
		"yarım güçte kalınlık 10 olmalı")

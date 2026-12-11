extends TestTemel

const BETIK := "res://scriptler/zorluk.gd"


func _zorluk() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_baslangic_degerleri() -> void:
	var z = _zorluk()
	if z == null:
		return
	dogrula(is_equal_approx(z.varis_suresi(0.0), 1.6), "t=0'da varış 1.6 olmalı, %s geldi" % z.varis_suresi(0.0))
	dogrula(is_equal_approx(z.aralik(0.0), 1.1), "t=0'da aralık 1.1 olmalı, %s geldi" % z.aralik(0.0))


func test_taban_degerleri() -> void:
	var z = _zorluk()
	if z == null:
		return
	for t in [180.0, 600.0]:
		dogrula(is_equal_approx(z.varis_suresi(t), 0.7), "t=%s'de varış 0.7 olmalı, %s geldi" % [t, z.varis_suresi(t)])
		dogrula(is_equal_approx(z.aralik(t), 0.4), "t=%s'de aralık 0.4 olmalı, %s geldi" % [t, z.aralik(t)])


func test_azalan() -> void:
	var z = _zorluk()
	if z == null:
		return
	var onceki_varis: float = z.varis_suresi(0.0)
	var onceki_aralik: float = z.aralik(0.0)
	for saniye in range(1, 301):
		var varis: float = z.varis_suresi(saniye)
		var aralik: float = z.aralik(saniye)
		dogrula(varis <= onceki_varis, "varış %d. saniyede arttı" % saniye)
		dogrula(aralik <= onceki_aralik, "aralık %d. saniyede arttı" % saniye)
		onceki_varis = varis
		onceki_aralik = aralik


func test_basta_rahat() -> void:
	var z = _zorluk()
	if z == null:
		return
	dogrula(z.varis_suresi(30.0) > 1.45, "ilk 30 saniye rahat olmalı (varış > 1.45), %s geldi" % z.varis_suresi(30.0))


func test_asgari_bosluk() -> void:
	var z = _zorluk()
	if z == null:
		return
	for saniye in range(0, 601, 5):
		dogrula(z.aralik(saniye) >= z.ASGARI_BOSLUK, "%d. saniyede aralık asgari boşluğun altında" % saniye)


# Bölümlerin aşırı hızı yalnızca asiri > 0 iken tavanı aşar; ana oyun (asiri 0) değişmez.
func test_asiri_hiz() -> void:
	var eski := Zorluk.asiri
	Zorluk.asiri = 0.0
	var taban := Zorluk.varis_suresi(160.0)
	var taban_aralik := Zorluk.aralik(160.0)
	Zorluk.asiri = 1.0
	dogrula(Zorluk.varis_suresi(160.0) < taban, "aşırı hızda varış tabandan kısa olmalı")
	dogrula(is_equal_approx(Zorluk.varis_suresi(160.0), Zorluk.VARIS_ASIRI), "tam aşırıda varış VARIS_ASIRI olmalı")
	dogrula(Zorluk.aralik(160.0) < taban_aralik, "aşırı hızda aralık tabandan kısa olmalı")
	dogrula(Zorluk.aralik(160.0) >= Zorluk.ASGARI_BOSLUK, "aralık asgari boşluğun altına inmemeli")
	dogrula(is_equal_approx(Zorluk.varis_suresi(0.0), Zorluk.VARIS_BASLANGIC) == false, "aşırı hız başta da yavaşlığı keser")
	Zorluk.asiri = eski

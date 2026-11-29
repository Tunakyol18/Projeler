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


func test_bildirim_esigi_gecildi() -> void:
	var z = _zorluk()
	if z == null:
		return
	dogrula(z.esik_gecildi_mi(29.9, 30.1) == true, "30 sn eşiği geçilince true olmalı")
	dogrula(z.esik_gecildi_mi(30.1, 30.3) == false, "eşik yokken false olmalı")
	dogrula(z.esik_gecildi_mi(179.0, 181.0) == true, "180 sn eşiği geçilince true olmalı")

extends TestTemel

const BETIK := "res://autoload/ses.gd"


func _ses_betigi() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_tum_sesler_var() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	for ad in ["blok", "olum", "halka", "tik"]:
		dogrula(s.SESLER.has(ad), "'%s' sesi tanımlı olmalı" % ad)
	for ad in s.SESLER:
		var yol: String = s.SESLER[ad]["dosya"]
		dogrula(ResourceLoader.exists(yol), "'%s' için dosya yok: %s" % [ad, yol])


func test_bos_oynatici_secilir() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, false, true, false], 0) == 1, "ilk boştaki (1) seçilmeli")
	dogrula(s.oynatici_sec([false, false, false, false], 2) == 0, "hepsi boşsa 0 seçilmeli")


func test_hepsi_doluysa_en_eskisi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, true, true, true], 2) == 2, "hepsi doluysa en eski (2) kesilmeli")

extends TestTemel

const SALDIRI := "res://scriptler/saldiri.gd"
const SALDIRILAR := "res://scriptler/saldirilar.gd"


func _betik(yol: String) -> Script:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol)


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	return rng


func _tanim(ad: String) -> Dictionary:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return {}
	for tanim in liste.LISTE:
		if tanim["ad"] == ad:
			return tanim
	dogrula(false, "Saldırı tanımı yok: " + ad)
	return {}


func _yonler(ad: String, a: int, saat_yonu: bool) -> Array:
	var s = _betik(SALDIRI)
	var tanim := _tanim(ad)
	if s == null or tanim.is_empty():
		return []
	return s.ac(tanim, a, saat_yonu, _rng()).map(func(adim): return adim["yon"])


func test_kiskac_saat_yonu() -> void:
	var beklenen := [Yon.SAG, Yon.SAG, Yon.SAG, Yon.ASAGI, Yon.YUKARI, Yon.ASAGI, Yon.YUKARI, Yon.ASAGI, Yon.YUKARI]
	var gelen := _yonler("KISKAC", Yon.SAG, true)
	dogrula(gelen == beklenen, "Kıskaç (sağ, saat yönü) %s olmalı, %s geldi" % [beklenen, gelen])


func test_kiskac_saat_yonu_tersi() -> void:
	var beklenen := [Yon.SAG, Yon.SAG, Yon.SAG, Yon.YUKARI, Yon.ASAGI, Yon.YUKARI, Yon.ASAGI, Yon.YUKARI, Yon.ASAGI]
	var gelen := _yonler("KISKAC", Yon.SAG, false)
	dogrula(gelen == beklenen, "Kıskaç (sağ, ters) %s olmalı, %s geldi" % [beklenen, gelen])


func test_girdap_doner_ve_tersine_doner() -> void:
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL, Yon.YUKARI, Yon.SAG, Yon.YUKARI, Yon.SOL, Yon.ASAGI, Yon.SAG]
	var gelen := _yonler("GIRDAP", Yon.YUKARI, true)
	dogrula(gelen == beklenen, "Girdap (üst, saat yönü) %s olmalı, %s geldi" % [beklenen, gelen])


func test_yagmur_tek_taraf() -> void:
	var gelen := _yonler("YAGMUR", Yon.SOL, true)
	dogrula(gelen == [Yon.SOL, Yon.SOL, Yon.SOL, Yon.SOL, Yon.SOL, Yon.SOL], "Yağmur soldan 6 ok olmalı, %s geldi" % [gelen])


func test_rastgele_adim_gecerli_yon() -> void:
	var gelen := _yonler("FIRTINA", Yon.YUKARI, true)
	dogrula(gelen.size() == 6, "Fırtına 6 adım olmalı, %d geldi" % gelen.size())
	for yon in gelen:
		dogrula(yon in Yon.HEPSI, "geçersiz yön: %s" % yon)


func test_bekleme_sinirlari() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	dogrula(is_equal_approx(s.bekleme(0.4, 0.4, Yon.SAG, Yon.SOL), 0.25), "yön değişirken en az 0.25 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.4, 0.4, Yon.SAG, Yon.SAG), 0.16), "aynı yönde 0.4×0.4 = 0.16 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.1, 0.4, Yon.SAG, Yon.SAG), 0.12), "aynı yönde en az 0.12 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.7, 1.1, Yon.SAG, Yon.SOL), 0.77), "0.7×1.1 = 0.77 olmalı")


func test_havuz_kademeleri() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var adlar := func(t: float) -> Array:
		var sonuc := []
		for tanim in s.havuz(t):
			sonuc.append(tanim["ad"])
		sonuc.sort()
		return sonuc
	dogrula(adlar.call(0.0) == ["KISKAC", "YAGMUR"], "0. sn havuzu Kıskaç+Yağmur olmalı, %s geldi" % [adlar.call(0.0)])
	dogrula(adlar.call(45.0).size() == 4, "45. sn havuzu 4 saldırı olmalı")
	dogrula(adlar.call(90.0).size() == 6, "90. sn havuzu 6 saldırı olmalı")
	dogrula(adlar.call(150.0).size() == 7, "150. sn havuzu 7 saldırı olmalı")


func test_art_arda_ayni_saldiri_yok() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var rng := _rng()
	var onceki := ""
	for i in 200:
		var secilen: Dictionary = s.sec(200.0, onceki, rng)
		dogrula(secilen["ad"] != onceki, "%d. seçimde aynı saldırı art arda geldi: %s" % [i, onceki])
		onceki = secilen["ad"]


func test_gec_oyunda_adil() -> void:
	var s = _betik(SALDIRI)
	var liste = _betik(SALDIRILAR)
	if s == null or liste == null:
		return
	var aralik := Zorluk.aralik(600.0)
	for tanim in liste.LISTE:
		for a in Yon.HEPSI:
			for saat_yonu in [true, false]:
				var adimlar: Array = s.ac(tanim, a, saat_yonu, _rng())
				for i in adimlar.size() - 1:
					var once: Dictionary = adimlar[i]
					var sonra: Dictionary = adimlar[i + 1]
					var bekleme: float = s.bekleme(once["carpan"], aralik, once["yon"], sonra["yon"])
					var sinir := 0.12 if once["yon"] == sonra["yon"] else 0.25
					dogrula(bekleme >= sinir - 0.0001, "%s adım %d: %.3f < %.2f" % [tanim["ad"], i, bekleme, sinir])

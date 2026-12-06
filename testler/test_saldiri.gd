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


func _yol_betigi() -> Script:
	return load("res://scriptler/ok_yolu.gd") if ResourceLoader.exists("res://scriptler/ok_yolu.gd") else null


func test_yagmur_acili() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("YAGMUR")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	var adimlar: Array = s.ac(tanim, Yon.SOL, true, _rng())
	dogrula(adimlar.size() == 9, "Yağmur 9 ok olmalı, %d geldi" % adimlar.size())
	var sapmalar := {}
	for adim in adimlar:
		dogrula(adim["yon"] == Yon.SOL, "Yağmur okları hep soldan vurmalı")
		dogrula(adim.get("yol", -1) == y.ACILI, "Yağmur okları açılı yoldan gelmeli")
		dogrula(absf(adim.get("sapma", 99.0)) <= y.ACILI_AZAMI + 0.0001, "Yağmur sapması ±30° içinde olmalı, %s" % adim.get("sapma"))
		sapmalar[snappedf(adim.get("sapma", 0.0), 0.001)] = true
	dogrula(sapmalar.size() >= 2, "Yağmur okları farklı açılardan gelmeli")


func test_girdap_sarmal() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("GIRDAP")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	var saat: Array = s.ac(tanim, Yon.YUKARI, true, _rng())
	var yonler := saat.map(func(adim): return adim["yon"])
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL, Yon.YUKARI, Yon.SAG]
	dogrula(yonler == beklenen, "Girdap (üst, saat yönü) %s olmalı, %s geldi" % [beklenen, yonler])
	for adim in saat:
		dogrula(adim.get("yol", -1) == y.SARMAL, "Girdap okları sarmal olmalı")
		dogrula(is_equal_approx(adim.get("sure", -1.0), 1.5), "Girdap okları 1,5 kat yavaş olmalı, %s geldi" % adim.get("sure"))
		dogrula(is_equal_approx(adim.get("sapma", 0.0), -PI), "saat yönünde sapma -PI olmalı")
	for adim in s.ac(tanim, Yon.YUKARI, false, _rng()):
		dogrula(is_equal_approx(adim.get("sapma", 0.0), PI), "saat yönü tersinde sapma PI olmalı")


func test_cifte_girdap_sarmal_yavas() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("CIFTE_GIRDAP")
	if s == null or tanim.is_empty() or y == null:
		return
	var adimlar: Array = s.ac(tanim, Yon.SAG, true, _rng())
	var yonler := adimlar.map(func(adim): return adim["yon"])
	dogrula(yonler == [Yon.SAG, Yon.SOL, Yon.SAG, Yon.SOL, Yon.SAG, Yon.SOL, Yon.SAG, Yon.SOL], "Çifte Girdap karşılıklı iki taraftan sırayla gelmeli, %s geldi" % [yonler])
	for adim in adimlar:
		dogrula(adim.get("yol", -1) == y.SARMAL, "Çifte Girdap okları sarmal olmalı")
		dogrula(is_equal_approx(adim.get("sure", -1.0), 1.5), "Çifte Girdap okları 1,5 kat yavaş olmalı")


func test_duz_varsayilan() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("KUSATMA")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	for adim in s.ac(tanim, Yon.YUKARI, true, _rng()):
		dogrula(adim.get("yol", -1) == y.DUZ and adim.get("sapma", 99.0) == 0.0, "yol yazılmamış saldırıda oklar düz olmalı")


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
	dogrula(adlar.call(60.0).size() == 5, "60. sn havuzu 5 saldırı olmalı (Kuşatma dahil)")
	dogrula(adlar.call(90.0).size() == 7, "90. sn havuzu 7 saldırı olmalı")
	dogrula(adlar.call(150.0).size() == 8, "150. sn havuzu 8 saldırı olmalı")


func test_agirliklar_tanimli() -> void:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return
	for tanim in liste.LISTE:
		dogrula(tanim.has("agirlik"), "%s saldırısının ağırlığı yok" % tanim["ad"])
		dogrula(tanim.get("agirlik", 0.0) > 0.0, "%s saldırısının ağırlığı pozitif olmalı" % tanim["ad"])


# Ağırlık yarısı olan saldırı (Kuşatma 0,5) eşitlerinden belirgin şekilde seyrek gelmeli.
func test_secim_agirliga_uyar() -> void:
	var s = _betik(SALDIRI)
	var liste = _betik(SALDIRILAR)
	if s == null or liste == null:
		return
	var agirlik := {}
	for tanim in liste.LISTE:
		agirlik[tanim["ad"]] = tanim.get("agirlik", 1.0)
	var rng := _rng()
	var sayim := {}
	var onceki := ""
	for i in 8000:
		var secilen: Dictionary = s.sec(200.0, onceki, rng)
		onceki = secilen["ad"]
		sayim[onceki] = sayim.get(onceki, 0) + 1
	var oran := float(sayim.get("KUSATMA", 0)) / float(sayim.get("KISKAC", 1))
	var beklenen: float = agirlik["KUSATMA"] / agirlik["KISKAC"]
	dogrula(absf(oran - beklenen) < 0.15,
		"Kuşatma/Kıskaç oranı ~%.2f olmalı, %.2f geldi" % [beklenen, oran])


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


func test_sure_varsayilan_1() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KISKAC")
	if s == null or tanim.is_empty():
		return
	for adim in s.ac(tanim, Yon.SAG, true, _rng()):
		dogrula(adim.get("sure", -1.0) == 1.0, "süre çarpanı yazılmamış adımda 1.0 olmalı, %s geldi" % adim.get("sure"))


func test_kusatma_yavas() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KUSATMA")
	if s == null or tanim.is_empty():
		return
	var adimlar: Array = s.ac(tanim, Yon.YUKARI, true, _rng())
	dogrula(adimlar.size() == 8, "Kuşatma 8 adım olmalı, %d geldi" % adimlar.size())
	for adim in adimlar:
		dogrula(adim.get("sure", -1.0) == 2.0, "Kuşatma okları 2 kat yavaş olmalı")


func test_gereken_gecikme() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var tek := [{ "an": 5.0, "yon": Yon.SAG }]
	dogrula(is_equal_approx(s.gereken_gecikme(5.1, Yon.SOL, tek), 0.15), "farklı yönde 5.25'e itilmeli (0.15)")
	dogrula(is_equal_approx(s.gereken_gecikme(5.05, Yon.SAG, tek), 0.07), "aynı yönde 5.12'ye itilmeli (0.07)")
	dogrula(is_equal_approx(s.gereken_gecikme(6.0, Yon.SOL, tek), 0.0), "uzak varışta erteleme olmamalı")
	var zincir := [{ "an": 5.0, "yon": Yon.SAG }, { "an": 5.25, "yon": Yon.ASAGI }]
	dogrula(is_equal_approx(s.gereken_gecikme(5.1, Yon.SOL, zincir), 0.4), "iki okun da arkasına (5.5) itilmeli (0.4)")

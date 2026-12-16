extends TestTemel


func _simule_et(level_no: int, deltalar: Array[float], toplam_sure: float) -> Dictionary:
	var akis := LevelAkisi.new(level_no)
	var ayna := CifteKalkan.new()
	akis.ayna_bagla(ayna)
	var eski_asiri: float = Zorluk.asiri
	Zorluk.asiri = akis.asiri()
	var uyarilar: Array[Dictionary] = []
	var kartlar: Array[String] = []
	var akis_ici_uyari: int = 0
	var gecen: float = 0.0
	var idx: int = 0
	while gecen < toplam_sure - 0.000001:
		var dt: float = deltalar[idx % deltalar.size()]
		idx += 1
		if gecen + dt > toplam_sure:
			dt = toplam_sure - gecen
		gecen += dt
		var olaylar: Array = akis.ilerle(dt, gecen)
		for olay: Dictionary in olaylar:
			match String(olay.get("tur", "")):
				"uyari":
					uyarilar.append({
						"yon": int(olay["yon"]),
						"yol": int(olay.get("yol", OkYolu.DUZ)),
						"sapma": snappedf(float(olay.get("sapma", 0.0)), 0.0001),
						"sure": snappedf(float(olay.get("sure", 1.0)), 0.0001),
						"mavi": bool(olay.get("mavi", false)),
					})
					if not akis.guvenlik_aginda_mi():
						akis_ici_uyari += 1
				"kart":
					kartlar.append(String(olay["ad"]))
				"hak":
					ayna.hak_ver()
					ayna.ac()
	Zorluk.asiri = eski_asiri
	return {
		"uyarilar": uyarilar,
		"kartlar": kartlar,
		"akis_ici_uyari": akis_ici_uyari,
	}


func test_determinizm_farkli_delta() -> void:
	for i in LevelTablolari.sayi():
		var s60: Dictionary = _simule_et(i, [1.0 / 60.0], 120.0)
		var s30: Dictionary = _simule_et(i, [1.0 / 30.0], 120.0)
		var u60: Array = s60["uyarilar"]
		var u30: Array = s30["uyarilar"]
		dogrula(u60.size() > 0, "Level %d: hiç uyarı üretilmedi" % (i + 1))
		dogrula(u60.size() == u30.size(), "Level %d: 1/60 (%d) ve 1/30 (%d) uyarı sayısı farklı" % [i + 1, u60.size(), u30.size()])
		var en_az: int = mini(u60.size(), u30.size())
		for k in en_az:
			if u60[k] != u30[k]:
				dogrula(false, "Level %d uyarı %d farklı: %s vs %s" % [i + 1, k, u60[k], u30[k]])
				break


func test_determinizm_degisken_delta() -> void:
	var s60: Dictionary = _simule_et(0, [1.0 / 60.0], 60.0)
	var degisken: Dictionary = _simule_et(0, [0.011, 0.023, 0.016, 0.031, 0.008], 60.0)
	var u60: Array = s60["uyarilar"]
	var ud: Array = degisken["uyarilar"]
	var en_az: int = mini(u60.size(), ud.size())
	dogrula(en_az > 10, "Level 1: yeterli uyarı yok (%d)" % en_az)
	dogrula(absi(u60.size() - ud.size()) <= 1, "Değişken delta uyarı sayısı çok farklı: %d vs %d" % [u60.size(), ud.size()])
	for k in en_az:
		if u60[k] != ud[k]:
			dogrula(false, "Değişken delta uyarı %d farklı: %s vs %s" % [k, u60[k], ud[k]])
			break


func test_rastgele_saldiri_secilmez() -> void:
	for i in LevelTablolari.sayi():
		var beklenen: Array[String] = []
		for adim: Dictionary in LevelTablolari.level(i)["akis"]:
			if adim.has("saldiri"):
				beklenen.append(String(adim["saldiri"]))
		var sonuc: Dictionary = _simule_et(i, [1.0 / 60.0], 180.0)
		dogrula(sonuc["kartlar"] == beklenen, "Level %d kart sırası uyuşmuyor: %s != %s" % [i + 1, sonuc["kartlar"], beklenen])


func test_hedef_ulasilabilir() -> void:
	for i in LevelTablolari.sayi():
		var hedef: int = int(LevelTablolari.level(i)["hedef"])
		var sonuc: Dictionary = _simule_et(i, [1.0 / 60.0], 180.0)
		var uretilen: int = int(sonuc["akis_ici_uyari"])
		dogrula(uretilen >= hedef, "Level %d: akış içinde %d ok üretildi, hedef %d" % [i + 1, uretilen, hedef])


func test_mavi_ok_kapali() -> void:
	for i in LevelTablolari.sayi():
		var sonuc: Dictionary = _simule_et(i, [1.0 / 60.0], 60.0)
		for u: Dictionary in sonuc["uyarilar"]:
			if bool(u["mavi"]):
				dogrula(false, "Level %d: mavi ok üretilmemeli" % (i + 1))
				break

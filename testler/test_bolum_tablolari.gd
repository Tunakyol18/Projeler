extends TestTemel

# Görev 2: Bölüm tabloları. PINGPONG'un 7 seviyesi + 3 aşamalı boss'u ve tablosu olmayan
# saldırılar için eski bölümü taklit eden varsayılan tablo.

const BETIK := "res://scriptler/bolum_tablolari.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_pingpong_8_seviye_ve_boss() -> void:
	var b = _betik()
	if b == null:
		return
	dogrula(b.seviye_sayisi("PINGPONG") == 7, "PINGPONG 7 seviye olmalı")
	dogrula(b.boss_var("PINGPONG"), "PINGPONG'un boss'u olmalı")
	var tablo: Dictionary = b.tablo("PINGPONG")
	var boss: Dictionary = tablo["boss"]
	dogrula(boss["asamalar"].size() == 3, "boss 3 aşama olmalı, %d" % boss["asamalar"].size())
	var dalga := 0
	for asama in boss["asamalar"]:
		dalga += asama["dalgalar"].size()
	dogrula(dalga == 4, "boss toplam 4 dalga olmalı (yarıya indi), %d" % dalga)


func test_tum_tablolar_gecerli() -> void:
	var b = _betik()
	if b == null:
		return
	for ad in Saldirilar.SIRA:
		var tablo: Dictionary = b.tablo(ad)
		dogrula(tablo.has("seviyeler") and not tablo["seviyeler"].is_empty(), "%s seviye listesi boş olmamalı" % ad)
		var onceki := -1.0
		for satir in tablo["seviyeler"]:
			for anahtar in ["hiz", "saldiri_sayisi", "serbest", "saldiri"]:
				dogrula(satir.has(anahtar), "%s satırında %s yok" % [ad, anahtar])
			dogrula(float(satir["hiz"]) >= onceki, "%s hızı seviyeden seviyeye azalmamalı" % ad)
			onceki = float(satir["hiz"])
			var tanim: Dictionary = b.saldiri_tanimi(ad, satir["saldiri"])
			if tanim.has("adet"):
				dogrula(tanim.has("adimlar") and int(tanim["adet"][1]) <= tanim["adimlar"].size(),
					"%s adet üst sınırı adım sayısını aşmamalı" % ad)
		var beklenen: int = b.seviye_sayisi(ad) + (1 if b.boss_var(ad) else 0)
		dogrula(tablo["devam_bedelleri"].size() == beklenen,
			"%s devam bedeli sayısı %d olmalı, %d" % [ad, beklenen, tablo["devam_bedelleri"].size()])


func test_varsayilan_tablo_eski_bolum_gibi() -> void:
	var b = _betik()
	if b == null:
		return
	# Tablosu olmayan (ileride eklenecek) saldırılar için.
	var girdap: Dictionary = b.varsayilan_tablo("GIRDAP")
	dogrula(girdap["seviyeler"].size() == 4, "varsayılan tablo 4 seviye olmalı")
	dogrula(girdap["seviyeler"].map(func(s): return s["hiz"]) == [0.0, 40.0, 100.0, 160.0],
		"varsayılan hızlar [0, 40, 100, 160] olmalı")
	dogrula(girdap["boss"].is_empty(), "varsayılan tabloda boss olmamalı")
	dogrula(b.varsayilan_tablo("KUSATMA")["seviyeler"][0]["hak"] == true, "Kuşatma'da seviye hakkı olmalı")


func test_her_saldiri_8_seviye_boss() -> void:
	var b = _betik()
	if b == null:
		return
	for ad in Saldirilar.SIRA:
		dogrula(b.seviye_sayisi(ad) == 7, "%s 7 seviye olmalı, %d" % [ad, b.seviye_sayisi(ad)])
		dogrula(b.boss_var(ad), "%s'in boss'u olmalı" % ad)
		dogrula(b.tablo(ad)["boss"]["asamalar"].size() == 3, "%s boss'u 3 aşama olmalı" % ad)
	dogrula(b.tablo("KUSATMA")["seviyeler"][0]["hak"] == true, "Kuşatma'da seviye hakkı olmalı")
	# Kuşatma'nın hıza bağlı halleri tablonun adımlarını ezmemeli.
	var son: Dictionary = b.tablo("KUSATMA")["seviyeler"][6]["saldiri"]
	var tanim: Dictionary = Saldiri.hal(b.saldiri_tanimi("KUSATMA", son), 160.0)
	dogrula(tanim["adimlar"].size() == son["adimlar"].size(), "Kuşatma halleri tablo adımlarını ezmemeli")


# 3. seviyeden sonra belirgin, 5'ten sonra "illallah" (kullanıcı, 2026-12-11).
func test_zorluk_egrisi() -> void:
	var b = _betik()
	if b == null:
		return
	var s: Array = b.tablo("PINGPONG")["seviyeler"]
	dogrula(s[2]["hiz"] < s[3]["hiz"] and s[3]["hiz"] - s[2]["hiz"] >= 40.0, "3→4 hız sıçraması belirgin olmalı")
	dogrula(s[4]["hiz"] >= 160.0, "5. seviye ana oyunun tavanında olmalı")
	dogrula(s[5]["asiri"] > 0.0 and s[6]["asiri"] > s[5]["asiri"], "6–7 tavanı aşmalı")


func test_devam_bedelleri() -> void:
	var b = _betik()
	if b == null:
		return
	dogrula(b.devam_bedeli("PINGPONG", 0) == 1, "1. seviye bedeli 1 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 3) == 2, "4. seviye bedeli 2 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 6) == 3, "7. seviye bedeli 3 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 7) == 4, "boss bedeli 4 olmalı")


func test_bumerang_elle_yazilmis_8_seviye_ve_boss() -> void:
	var b = _betik()
	if b == null:
		return
	dogrula(Saldirilar.SIRA[-1] == "BUMERANG", "BUMERANG SIRA'da en sonda olmalı")
	dogrula(b.seviye_sayisi("BUMERANG") == 7, "BUMERANG 7 seviye olmalı, %d" % b.seviye_sayisi("BUMERANG"))
	dogrula(b.boss_var("BUMERANG"), "BUMERANG'ın boss'u olmalı (varsayilan_tablo'ya düşmemeli)")
	var tablo: Dictionary = b.tablo("BUMERANG")
	var boss_asamalar: Array = tablo["boss"]["asamalar"]
	dogrula(boss_asamalar.size() == 3, "BUMERANG boss 3 aşama olmalı")
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 7:
		var satir: Dictionary = tablo["seviyeler"][i]
		var tanim: Dictionary = b.saldiri_tanimi("BUMERANG", satir["saldiri"])
		var adimlar: Array = Saldiri.ac(tanim, 0, true, rng)
		dogrula(adimlar.size() >= 4, "BUMERANG seviye %d en az 1 figür (4 adım) üretmeli" % (i + 1))
	for a_idx in boss_asamalar.size():
		for dalga in boss_asamalar[a_idx]["dalgalar"]:
			var tanim: Dictionary = b.saldiri_tanimi("BUMERANG", dalga)
			var adimlar: Array = Saldiri.ac(tanim, 0, true, rng)
			dogrula(adimlar.size() >= 12, "BUMERANG boss aşama %d dalgası en az 3 figür olmalı" % (a_idx + 1))


func test_pingpong_ve_girdap_mantik_korunur() -> void:
	var b = _betik()
	if b == null:
		return
	var pp: Dictionary = b.tablo("PINGPONG")
	var pp_tum: Array = []
	for s_item in pp["seviyeler"]:
		pp_tum.append(s_item["saldiri"])
	for asama in pp["boss"]["asamalar"]:
		pp_tum.append_array(asama["dalgalar"])
	for d: Dictionary in pp_tum:
		dogrula(not bool(d.get("duyuru_serbest", false)), "PINGPONG'da duyuru_serbest=true olmamalı")
		dogrula(float(d.get("duyuru_araligi", 0.4)) >= 0.26 - 0.0001,
			"PINGPONG duyuru aralığı >= 0.26 olmalı, %.3f geldi" % float(d.get("duyuru_araligi", 0.4)))

	var gr: Dictionary = b.tablo("GIRDAP")
	var gr_tum: Array = []
	for s_item in gr["seviyeler"]:
		gr_tum.append(s_item["saldiri"])
	for asama in gr["boss"]["asamalar"]:
		gr_tum.append_array(asama["dalgalar"])
	for d: Dictionary in gr_tum:
		var adimlar: Array = d.get("adimlar", [])
		for i in adimlar.size():
			dogrula(float(adimlar[i][1]) >= 0.45 - 0.0001,
				"GIRDAP ara çarpanı >= 0.45 olmalı, %.3f geldi" % float(adimlar[i][1]))
			if i > 0:
				var fark: int = posmod(int(adimlar[i][0]) - int(adimlar[i - 1][0]), 4)
				dogrula(fark == 1 or fark == 3,
					"GIRDAP zikzak atlama yapmamalı (komşu kenar sarmalı): %d -> %d" % [int(adimlar[i - 1][0]), int(adimlar[i][0])])

	var yg: Dictionary = b.tablo("YAGMUR")
	var yg_tum: Array = []
	for i in yg["seviyeler"].size():
		yg_tum.append({ "d": yg["seviyeler"][i]["saldiri"], "tek": i < 6 })
	for asama in yg["boss"]["asamalar"]:
		for dalga in asama["dalgalar"]:
			yg_tum.append({ "d": dalga, "tek": false })
	for oge: Dictionary in yg_tum:
		var yonler := {}
		for adim in oge["d"].get("adimlar", []):
			var y: int = int(adim[0])
			yonler[y] = true
			dogrula(y == 0 or (not oge["tek"] and y == 2),
				"YAGMUR yalnızca tek taraf (0) veya en zor/boss'ta karşı taraf (0, 2) olmalı, %d geldi" % y)
		dogrula(yonler.size() <= (1 if oge["tek"] else 2), "YAGMUR yön sayısı sınırı aşıldı: %s" % [yonler.keys()])

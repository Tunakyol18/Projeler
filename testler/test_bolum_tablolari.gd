extends TestTemel

# Görev 2: Bölüm tabloları. PINGPONG'un 8 seviyesi + 3 aşamalı boss'u ve tablosu olmayan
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
	dogrula(b.seviye_sayisi("PINGPONG") == 8, "PINGPONG 8 seviye olmalı")
	dogrula(b.boss_var("PINGPONG"), "PINGPONG'un boss'u olmalı")
	var tablo: Dictionary = b.tablo("PINGPONG")
	var boss: Dictionary = tablo["boss"]
	dogrula(boss["asamalar"].size() == 3, "boss 3 aşama olmalı, %d" % boss["asamalar"].size())
	var dalga := 0
	for asama in boss["asamalar"]:
		dalga += asama["dalgalar"].size()
	dogrula(dalga == 9, "boss toplam 9 dalga olmalı, %d" % dalga)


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
		dogrula(b.seviye_sayisi(ad) == 8, "%s 8 seviye olmalı, %d" % [ad, b.seviye_sayisi(ad)])
		dogrula(b.boss_var(ad), "%s'in boss'u olmalı" % ad)
		dogrula(b.tablo(ad)["boss"]["asamalar"].size() == 3, "%s boss'u 3 aşama olmalı" % ad)
	dogrula(b.tablo("KUSATMA")["seviyeler"][0]["hak"] == true, "Kuşatma'da seviye hakkı olmalı")
	# Kuşatma'nın hıza bağlı halleri tablonun adımlarını ezmemeli.
	var son: Dictionary = b.tablo("KUSATMA")["seviyeler"][7]["saldiri"]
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
	dogrula(s[5]["asiri"] > 0.0 and s[7]["asiri"] >= 0.99, "6–8 tavanı aşmalı")


func test_devam_bedelleri() -> void:
	var b = _betik()
	if b == null:
		return
	dogrula(b.devam_bedeli("PINGPONG", 0) == 1, "1. seviye bedeli 1 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 3) == 2, "4. seviye bedeli 2 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 7) == 3, "8. seviye bedeli 3 olmalı")
	dogrula(b.devam_bedeli("PINGPONG", 8) == 4, "boss bedeli 4 olmalı")

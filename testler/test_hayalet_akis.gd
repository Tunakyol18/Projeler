extends TestTemel

# HayaletAkis birim testleri (PLAN.md §25): saldırının yalnızca kendi oklarını verir, serbest ok yok.

const BETIK := "res://scriptler/hayalet_akis.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK)


func _acik_ayna() -> CifteKalkan:
	var a := CifteKalkan.new()
	a.hak_ver()
	a.ac()
	return a


func _kos(ad: String, ayna: CifteKalkan = null, tohum := 7) -> Dictionary:
	var b := _betik()
	if b == null:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	var tanim := Saldirilar.bul(ad)
	var t_zorluk: float = tanim["giris"]
	var akis = b.new(rng, tanim, t_zorluk, ayna)
	var dt := 1.0 / 60.0
	var gecen := 0.0
	var sonuc := {
		"uyari": 0, "duyuru": 0, "kart": 0, "isirik": 0,
		"bitti_an": 99.0, "ilk_uyari": -1.0, "ilk_duyuru": -1.0,
		"yonler": [], "akis": akis,
	}
	while gecen < 30.0:
		if ayna != null:
			ayna.ilerle(dt)
		var olaylar: Array = akis.ilerle(dt, t_zorluk)
		gecen += dt
		for ol in olaylar:
			match ol["tur"]:
				"uyari":
					sonuc["uyari"] += 1
					sonuc["yonler"].append(ol["yon"])
					if sonuc["ilk_uyari"] < 0.0:
						sonuc["ilk_uyari"] = gecen
					if ol.get("isirik", false):
						sonuc["isirik"] += 1
				"duyuru":
					sonuc["duyuru"] += 1
					if sonuc["ilk_duyuru"] < 0.0:
						sonuc["ilk_duyuru"] = gecen
				"kart":
					sonuc["kart"] += 1
		if akis.bitti():
			sonuc["bitti_an"] = gecen
			break
	return sonuc


func test_her_saldiri_biter() -> void:
	if _betik() == null:
		return
	for ad in Saldirilar.SIRA:
		var ayna: CifteKalkan = _acik_ayna() if ad == "KISKAC" else null
		var s := _kos(ad, ayna)
		dogrula(s["bitti_an"] < 30.0, "%s 30 sn'den önce bitmeli, %.2f" % [ad, s["bitti_an"]])
		dogrula(s["uyari"] > 0, "%s en az bir uyarı üretmeli" % ad)
		dogrula(s["kart"] == 0, "%s kart olayı sızdırmamalı, %d" % [ad, s["kart"]])


func test_bitince_serbest_ok_yok() -> void:
	var s := _kos("YAGMUR")
	if s.is_empty():
		return
	var akis = s["akis"]
	var dt := 1.0 / 60.0
	var ek_olay := 0
	for i in 300:
		ek_olay += akis.ilerle(dt, 0.0).size()
	dogrula(ek_olay == 0, "bitince 5 sn boyunca hiç olay gelmemeli, %d geldi" % ek_olay)
	dogrula(akis.bitti(), "sonrasında bitti() true kalmalı")


func test_kiskac_aynayla_isirir() -> void:
	var s := _kos("KISKAC", _acik_ayna())
	if s.is_empty():
		return
	dogrula(s["isirik"] > 0, "açık aynayla Kıskaç ısırık üretmeli")
	dogrula(s["isirik"] % 2 == 0, "ısırık okları çift sayıda olmalı, %d" % s["isirik"])


func test_kiskac_aynasiz_isirmaz() -> void:
	var s := _kos("KISKAC", null)
	if s.is_empty():
		return
	dogrula(s["isirik"] == 0, "ayna olmadan Kıskaç ısırık üretmemeli, %d" % s["isirik"])
	dogrula(s["bitti_an"] < 3.0, "aynasız Kıskaç < 3 sn'de bitmeli, %.2f" % s["bitti_an"])


func test_pingpong_duyurur() -> void:
	var s := _kos("PINGPONG")
	if s.is_empty():
		return
	dogrula(s["duyuru"] > 0, "Ping-Pong duyuru ışığı üretmeli")
	dogrula(s["ilk_duyuru"] >= 0.0 and s["ilk_duyuru"] < s["ilk_uyari"],
		"duyurular uyarılardan önce gelmeli (%.2f vs %.2f)" % [s["ilk_duyuru"], s["ilk_uyari"]])


func test_kart_beklemesi_atlanir() -> void:
	var y := _kos("YAGMUR")
	if y.is_empty():
		return
	dogrula(y["ilk_uyari"] >= 0.0 and y["ilk_uyari"] <= 0.35,
		"Yağmur'da ilk uyarı ≤ 0,35 sn içinde gelmeli, %.3f" % y["ilk_uyari"])
	var k := _kos("KISKAC", _acik_ayna())
	dogrula(k["ilk_uyari"] >= 1.0,
		"Kıskaç'ta ilk ısırık 1,0 sn'den önce gelmemeli, %.3f" % k["ilk_uyari"])


func test_ayni_tohum_ayni_desen() -> void:
	var a := _kos("YAGMUR", null, 42)
	if a.is_empty():
		return
	var b := _kos("YAGMUR", null, 42)
	dogrula(a["yonler"] == b["yonler"] and not a["yonler"].is_empty(), "aynı tohum aynı yön dizisini üretmeli")

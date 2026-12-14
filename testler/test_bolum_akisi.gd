extends TestTemel

# Görev 3: Yeni bölüm akışı. Bölüm = sıralı seviyeler (her seviyede serbest bölüm + saldırılar)
# ve varsa boss. Olaylar: seviye, hak, boss_asama, boss_darbe, zafer + iç akışın uyari/kart/duyuru.

const BETIK := "res://scriptler/bolum_akisi.gd"
const ADIM := 0.05
const AZAMI_SURE := 900.0

var _pingpong_onbellek: Array = []
var _girdap_onbellek: Array = []
var _kusatma_onbellek: Array = []


func _bolum(ad: String, baslangic := 0) -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return load(BETIK).new(rng, ad, baslangic)


# Bölümü tamamlanana kadar koşar; her olaya "an" (saat) ve "hiz" (o anki hız saniyesi) ekler.
func _calistir(ad: String, baslangic := 0) -> Array:
	var bolum = _bolum(ad, baslangic)
	if bolum == null:
		return []
	var olaylar := []
	var saat := 0.0
	while saat < AZAMI_SURE and not bolum.tamamlandi:
		var hiz: float = bolum.hiz_saniyesi()
		for olay in bolum.ilerle(ADIM, 999.0):
			olay["an"] = saat
			olay["hiz"] = hiz
			olaylar.append(olay)
		saat += ADIM
	dogrula(bolum.tamamlandi, "%s bölümü %d sn içinde tamamlanmalı" % [ad, int(AZAMI_SURE)])
	return olaylar


func _pingpong() -> Array:
	if _pingpong_onbellek.is_empty():
		_pingpong_onbellek = _calistir("PINGPONG")
	return _pingpong_onbellek


func _girdap() -> Array:
	if _girdap_onbellek.is_empty():
		_girdap_onbellek = _calistir("GIRDAP")
	return _girdap_onbellek


func _kusatma() -> Array:
	if _kusatma_onbellek.is_empty():
		_kusatma_onbellek = _calistir("KUSATMA")
	return _kusatma_onbellek


func _varis(olay: Dictionary) -> float:
	return olay["an"] + SaldiriAkisi.UYARI_SURESI \
		+ Zorluk.varis_suresi(olay["hiz"]) * olay.get("sure", 1.0) * Arena.KALP_YOL_ORANI


func test_ilk_olay_seviye() -> void:
	var bolum = _bolum("PINGPONG", 3)
	if bolum == null:
		return
	var olaylar: Array = bolum.ilerle(0.0, 0.0)
	dogrula(olaylar.size() == 1, "ilk çağrıda yalnızca seviye olayı gelmeli, %d olay geldi" % olaylar.size())
	if not olaylar.is_empty():
		var o: Dictionary = olaylar[0]
		dogrula(o["tur"] == "seviye" and o["seviye"] == 3 and o["boss"] == false and o["hak"] == false,
			"ilk olay {seviye 3, boss değil, hak yok} olmalı, %s geldi" % o)
	var beklenen: float = BolumTablolari.tablo("PINGPONG")["seviyeler"][3]["hiz"]
	dogrula(is_equal_approx(bolum.hiz_saniyesi(), beklenen), "4. seviyenin hızı tablodaki gibi olmalı")


func test_pingpong_seviye_sirasi() -> void:
	var olaylar := _pingpong()
	var seviyeler := []
	var kartlar := {}
	var aktif := -1
	var son_boss := false
	for o in olaylar:
		match o["tur"]:
			"seviye":
				seviyeler.append(o["seviye"])
				aktif = o["seviye"]
				kartlar[aktif] = 0
				son_boss = o["boss"]
			"kart":
				if kartlar.has(aktif):
					kartlar[aktif] += 1
	dogrula(seviyeler == [0, 1, 2, 3, 4, 5, 6, 7, 8],
		"seviyeler 0..8 sırasıyla gelmeli, %s geldi" % [seviyeler])
	dogrula(son_boss, "son seviye boss olmalı")
	var satirlar: Array = BolumTablolari.tablo("PINGPONG")["seviyeler"]
	for i in 8:
		var n: int = satirlar[i]["saldiri_sayisi"]
		dogrula(kartlar.get(i, -1) == n, "seviye %d'de %d saldırı kartı olmalı, %d" % [i, n, kartlar.get(i, -1)])
	dogrula(not olaylar.is_empty() and olaylar[-1]["tur"] == "zafer", "son olay zafer olmalı")


func test_seviyede_normal_ok_gelir() -> void:
	var bolum = _bolum("PINGPONG")
	if bolum == null:
		return
	var olaylar := []
	var saat := 0.0
	while saat < 30.0:
		for o in bolum.ilerle(ADIM, 999.0):
			o["an"] = saat
			o["hiz"] = bolum.hiz_saniyesi()
			olaylar.append(o)
		saat += ADIM
		if olaylar.any(func(o): return o["tur"] == "kart"):
			break
	dogrula(olaylar.any(func(o): return o["tur"] == "kart"), "ilk kart 30 sn içinde gelmeli")
	dogrula(olaylar.filter(func(o): return o["tur"] == "uyari").size() >= 1,
		"ilk karttan önce en az 1 normal ok gelmeli")


func test_saldiri_hep_ayni() -> void:
	var kart := 0
	for o in _pingpong():
		if o["tur"] == "kart":
			kart += 1
			dogrula(o["ad"] == "PINGPONG", "bölümde yalnızca PINGPONG gelmeli, %s geldi" % o["ad"])
	dogrula(kart > 0, "bölümde en az bir saldırı kartı olmalı")


func test_boss_olaylari() -> void:
	var olaylar := _pingpong()
	var bas := -1
	for i in olaylar.size():
		if olaylar[i]["tur"] == "seviye" and olaylar[i]["boss"]:
			bas = i
			break
	dogrula(bas >= 0, "boss seviye olayı gelmeli")
	if bas < 0:
		return
	var asamalar := []
	var darbeler := []
	var kart_geldi := false
	var son_darbe := -1
	for i in range(bas, olaylar.size()):
		var o: Dictionary = olaylar[i]
		match o["tur"]:
			"boss_asama":
				asamalar.append(o["asama"])
			"kart":
				kart_geldi = true
			"boss_darbe":
				darbeler.append(o)
				son_darbe = i
				kart_geldi = false
			"uyari":
				dogrula(kart_geldi, "boss'ta ok karttan sonra gelmeli (%.2f)" % o["an"])
	dogrula(asamalar == [0, 1, 2], "boss aşamaları 0,1,2 sırasıyla gelmeli, %s" % [asamalar])
	dogrula(darbeler.size() == 9, "boss'ta 9 dalga darbesi olmalı, %d" % darbeler.size())
	for i in darbeler.size():
		dogrula(darbeler[i]["dalga"] == i + 1 and darbeler[i]["toplam"] == 9,
			"%d. darbe {dalga %d, toplam 9} olmalı: %s" % [i, i + 1, darbeler[i]])
	dogrula(son_darbe >= 0 and son_darbe + 1 < olaylar.size() and olaylar[son_darbe + 1]["tur"] == "zafer",
		"son boss darbesinden hemen sonra zafer gelmeli")


func test_zafer_son_ok_varinca() -> void:
	var son_varis := -1.0
	var zafer_an := -1.0
	for o in _pingpong():
		if o["tur"] == "uyari":
			son_varis = maxf(son_varis, _varis(o))
		elif o["tur"] == "zafer":
			zafer_an = o["an"]
	dogrula(zafer_an >= 0.0, "zafer olayı gelmeli")
	# Zafer bekleme aşamasında, kare başında üretilir; bir kare tolerans.
	dogrula(zafer_an + ADIM >= son_varis - 0.0001,
		"zafer (%.4f) son okun varışından (%.4f) önce olmamalı" % [zafer_an, son_varis])


# Kullanıcı (2026-12-11): her saldırı 8 seviye + boss; hepsi baştan sona oynanıp zaferle bitmeli.
func test_tum_saldirilar_8_seviye_boss_zafer() -> void:
	for ad in Saldirilar.SIRA:
		var olaylar: Array = _girdap() if ad == "GIRDAP" else (_kusatma() if ad == "KUSATMA" else _calistir(ad))
		var seviyeler := []
		var kart := 0
		for o in olaylar:
			if o["tur"] == "seviye":
				seviyeler.append(o["seviye"])
			elif o["tur"] == "kart":
				kart += 1
		dogrula(seviyeler == [0, 1, 2, 3, 4, 5, 6, 7, 8], "%s seviyeleri 0..8 olmalı, %s" % [ad, seviyeler])
		dogrula(kart > 0, "%s bölümünde saldırı kartı gelmeli" % ad)
		dogrula(not olaylar.is_empty() and olaylar[-1]["tur"] == "zafer", "%s son olay zafer olmalı" % ad)


# 5. seviyeden sonra ana oyunun tavanı aşılır; aşırı hız seviyeden seviyeye azalmaz.
func test_asiri_hiz_son_seviyelerde() -> void:
	for ad in Saldirilar.SIRA:
		var onceki := 0.0
		for i in 8:
			var bolum = _bolum(ad, i)
			if bolum == null:
				return
			var a: float = bolum.asiri()
			dogrula(a >= onceki, "%s seviye %d aşırı hızı azalmamalı" % [ad, i + 1])
			if i <= 4:
				dogrula(a == 0.0, "%s seviye %d tavanı aşmamalı" % [ad, i + 1])
			onceki = a
		dogrula(onceki >= 0.99, "%s 8. seviye tam aşırı hızda olmalı" % ad)


func test_kusatma_seviye_hak() -> void:
	var boss_hak := 0
	for o in _kusatma():
		if o["tur"] == "seviye" and not o["boss"]:
			dogrula(o["hak"] == true, "Kuşatma seviyelerinde hak true olmalı")
		elif o["tur"] == "hak":
			boss_hak += 1
	dogrula(boss_hak >= 9, "Kuşatma boss'unda her dalga öncesi hak gelmeli, %d" % boss_hak)


func test_kiskac_her_kart_oncesi_hak() -> void:
	var son := ""
	var kart := 0
	for o in _calistir("KISKAC"):
		if o["tur"] == "kart":
			kart += 1
			dogrula(son == "hak", "Kıskaç kartından hemen önce hak gelmeli, önce %s geldi" % son)
		son = o["tur"]
	dogrula(kart > 0, "Kıskaç bölümünde kart gelmeli")


func test_baslangic_boss() -> void:
	var bolum = _bolum("PINGPONG", 8)
	if bolum == null:
		return
	var olaylar: Array = bolum.ilerle(0.0, 0.0)
	dogrula(olaylar.size() == 2, "boss başlangıcında seviye + boss_asama gelmeli, %d olay" % olaylar.size())
	if olaylar.size() >= 2:
		dogrula(olaylar[0]["tur"] == "seviye" and olaylar[0]["seviye"] == 8 and olaylar[0]["boss"] == true,
			"ilk olay {seviye 8, boss} olmalı: %s" % olaylar[0])
		dogrula(olaylar[1]["tur"] == "boss_asama" and olaylar[1]["asama"] == 0,
			"ikinci olay boss_asama 0 olmalı: %s" % olaylar[1])

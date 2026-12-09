extends TestTemel

const BETIK := "res://scriptler/bolum_akisi.gd"
const ADIM := 0.05
const AZAMI_SURE := 300.0


func _tanim(ad: String) -> Dictionary:
	for tanim in load("res://scriptler/saldirilar.gd").LISTE:
		if tanim["ad"] == ad:
			return tanim
	return {}


func _bolum(ad: String, baslangic: int) -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return load(BETIK).new(rng, _tanim(ad), baslangic)


# Bölümü tamamlanana kadar koşar; her olaya "an" (saat) ve "hiz" (o anki kademe saniyesi) ekler.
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


func _varis(olay: Dictionary) -> float:
	return olay["an"] + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(olay["hiz"]) * olay.get("sure", 1.0) * Arena.KALP_YOL_ORANI


func test_ilk_olay_kademe() -> void:
	var bolum = _bolum("GIRDAP", 2)
	if bolum == null:
		return
	var olaylar: Array = bolum.ilerle(0.0, 0.0)
	dogrula(olaylar.size() == 1, "ilk çağrıda yalnızca kademe olayı gelmeli, %d olay geldi" % olaylar.size())
	if olaylar.size() > 0:
		dogrula(olaylar[0]["tur"] == "kademe" and olaylar[0]["kademe"] == 2 and olaylar[0]["hak"] == false,
			"ilk olay {kademe 2, hak yok} olmalı, %s geldi" % olaylar[0])
	dogrula(is_equal_approx(bolum.hiz_saniyesi(), 100.0), "3. kademenin hızı 100. saniyeninki olmalı")


func test_olay_sirasi() -> void:
	var olaylar := _calistir("YAGMUR")
	var kademeler := []
	var kart := -1
	for olay in olaylar:
		match olay["tur"]:
			"kademe":
				if kart >= 0:
					dogrula(kart == 2, "her kademede 2 isim kartı olmalı, %d geldi" % kart)
				kademeler.append(olay["kademe"])
				kart = 0
			"kart":
				kart += 1
			"tamamlandi":
				dogrula(kart == 2, "son kademede 2 isim kartı olmalı, %d geldi" % kart)
			"uyari":
				pass
			_:
				dogrula(false, "beklenmeyen olay: %s" % olay["tur"])
	dogrula(kademeler == [0, 1, 2, 3], "kademeler 0,1,2,3 sırasıyla gelmeli, %s geldi" % [kademeler])
	dogrula(not olaylar.is_empty() and olaylar[-1]["tur"] == "tamamlandi", "son olay tamamlandi olmalı")


func test_serbest_ok_yok() -> void:
	var olaylar := _calistir("YAGMUR")
	var sayilar := {}
	var kademe := -1
	for olay in olaylar:
		if olay["tur"] == "kademe":
			kademe = olay["kademe"]
			sayilar[kademe] = 0
		elif olay["tur"] == "uyari":
			sayilar[kademe] += 1
	for k in 4:
		dogrula(sayilar.get(k, -1) == 18, "kademe %d'de 2 x 9 = 18 ok olmalı, %d geldi" % [k, sayilar.get(k, -1)])


func test_son_ok_varmadan_gecmez() -> void:
	var olaylar := _calistir("KUSATMA")
	var en_gec := -1.0
	for olay in olaylar:
		match olay["tur"]:
			"uyari":
				en_gec = maxf(en_gec, _varis(olay))
			"kademe", "tamamlandi":
				if en_gec >= 0.0:
					dogrula(olay["an"] >= en_gec + BolumAkisi.TEKRAR_ARASI - 0.06,
						"%s olayı (%.2f) son ok varmadan (%.2f) geldi" % [olay["tur"], olay["an"], en_gec])


func test_hiz_kademe_boyunca_sabit() -> void:
	var olaylar := _calistir("YAGMUR")
	var kademe := -1
	for olay in olaylar:
		if olay["tur"] == "kademe":
			kademe = olay["kademe"]
		elif olay["tur"] == "uyari":
			dogrula(is_equal_approx(olay["hiz"], BolumAkisi.KADEMELER[kademe]),
				"kademe %d'deki ok %.0f. saniyenin hızında olmalı, %.0f" % [kademe, BolumAkisi.KADEMELER[kademe], olay["hiz"]])


func test_hak_cifte_saldirilarda() -> void:
	for ad in ["KUSATMA", "GIRDAP"]:
		var beklenen: bool = ad != "GIRDAP"
		for olay in _calistir(ad):
			if olay["tur"] == "kademe":
				dogrula(olay["hak"] == beklenen, "%s kademesinde hak %s olmalı" % [ad, beklenen])


# Kuşatma bölümü kademe saniyesine göre hal seçer: 1–2. hızda ilk hal, 3. hızda ikinci, 4. hızda
# üçüncü (ok sayıları 7 / 10 / 12, her kademede 2 tekrar).
func test_kusatma_kademeye_gore_hal() -> void:
	var sayilar := {}
	var kademe := -1
	for olay in _calistir("KUSATMA"):
		if olay["tur"] == "kademe":
			kademe = olay["kademe"]
			sayilar[kademe] = 0
		elif olay["tur"] == "uyari":
			sayilar[kademe] += 1
	dogrula(sayilar.values() == [14, 14, 20, 24], "kademe başına ok sayısı [14, 14, 20, 24] olmalı, %s geldi" % [sayilar.values()])


# Kıskaç bölümünde her tekrarın isim kartından hemen önce bir ayna kalkanı hakkı verilir.
func test_kiskacta_her_tekrarda_hak() -> void:
	var kart := 0
	var hak := 0
	var son_tur := ""
	for olay in _calistir("KISKAC"):
		if olay["tur"] == "kart":
			kart += 1
			dogrula(son_tur == "hak", "Kıskaç kartından hemen önce hak verilmeli, önce %s geldi" % son_tur)
		elif olay["tur"] == "hak":
			hak += 1
		son_tur = olay["tur"]
	dogrula(kart == 8 and hak == 8, "4 kademe x 2 tekrar = 8 kart ve 8 hak olmalı (%d kart, %d hak)" % [kart, hak])


func test_bolumler_adil() -> void:
	for tanim in load("res://scriptler/saldirilar.gd").LISTE:
		var varislar := []
		for olay in _calistir(tanim["ad"]):
			if olay["tur"] == "uyari":
				varislar.append({ "an": _varis(olay), "yon": olay["yon"] })
		varislar.sort_custom(func(a, b): return a["an"] < b["an"])
		var ihlal := 0
		for i in varislar.size() - 1:
			var sinir := 0.12 if varislar[i]["yon"] == varislar[i + 1]["yon"] else 0.25
			if varislar[i + 1]["an"] - varislar[i]["an"] < sinir - 0.001:
				ihlal += 1
		dogrula(ihlal == 0, "%s bölümünde %d adillik ihlali" % [tanim["ad"], ihlal])


func test_tamamlaninca_sessiz() -> void:
	var bolum = _bolum("FIRTINA", 3)
	if bolum == null:
		return
	var saat := 0.0
	while saat < AZAMI_SURE and not bolum.tamamlandi:
		bolum.ilerle(ADIM, 0.0)
		saat += ADIM
	dogrula(bolum.tamamlandi, "son kademeden başlayan bölüm tamamlanmalı")
	for i in 20:
		dogrula(bolum.ilerle(0.1, 0.0).is_empty(), "tamamlandıktan sonra olay gelmemeli")


# Kullanıcı (2026-12-07): kilitli kademeye bölümde geçilmez; bölüm açık olan son kademede biter.
func test_son_acik_kademede_biter() -> void:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var bolum = load(BETIK).new(rng, _tanim("YAGMUR"), 1, 2)
	var kademeler := []
	var saat := 0.0
	while saat < AZAMI_SURE and not bolum.tamamlandi:
		for olay in bolum.ilerle(ADIM, 0.0):
			if olay["tur"] == "kademe":
				kademeler.append(olay["kademe"])
		saat += ADIM
	dogrula(bolum.tamamlandi, "açık son kademe geçilince bölüm tamamlanmalı")
	dogrula(kademeler == [1, 2], "yalnızca 1 ve 2. kademeler (0 tabanlı) oynamalı, %s geldi" % [kademeler])
	dogrula(not bolum.tum_kademeler(), "4. kademe kilitliyken tüm kademeler bitmiş sayılmamalı")
	var tam = load(BETIK).new(rng, _tanim("YAGMUR"), 3)
	dogrula(tam.tum_kademeler(), "son kademe sınırı verilmezse bölüm 4. kademeye kadar sürer")

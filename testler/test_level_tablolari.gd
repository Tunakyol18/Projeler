extends TestTemel


func test_leveller_bos_degil() -> void:
	dogrula(LevelTablolari.sayi() >= 3, "En az 3 level tanımlı olmalı, bulunan: %d" % LevelTablolari.sayi())


func test_level_alanlari_gecerli() -> void:
	for i in LevelTablolari.sayi():
		var lv: Dictionary = LevelTablolari.level(i)
		dogrula(lv.has("tohum") and typeof(lv["tohum"]) == TYPE_INT, "Level %d: geçerli tohum yok" % (i + 1))
		dogrula(lv.has("hiz") and float(lv["hiz"]) >= 0.0, "Level %d: geçerli hiz yok" % (i + 1))
		var asiri: float = float(lv.get("asiri", 0.0))
		dogrula(asiri >= 0.0 and asiri <= 1.0, "Level %d: asiri 0..1 dışında: %s" % [i + 1, asiri])
		dogrula(lv.has("hedef") and int(lv["hedef"]) > 0, "Level %d: geçerli hedef yok" % (i + 1))
		dogrula(lv.has("odul") and int(lv["odul"]) > 0, "Level %d: geçerli odul yok" % (i + 1))
		dogrula(LevelTablolari.odul(i) == int(lv["odul"]), "Level %d: odul() eşleşmiyor" % (i + 1))
		var akis: Variant = lv.get("akis", null)
		dogrula(akis is Array and not (akis as Array).is_empty(), "Level %d: akis boş" % (i + 1))


func test_saldiri_adlari_bulunur() -> void:
	for i in LevelTablolari.sayi():
		var lv: Dictionary = LevelTablolari.level(i)
		var akis: Array = lv.get("akis", [])
		for j in akis.size():
			var adim: Dictionary = akis[j]
			var serbest_mi: bool = adim.has("serbest")
			var saldiri_mi: bool = adim.has("saldiri")
			dogrula(serbest_mi != saldiri_mi, "Level %d adım %d: tam olarak serbest veya saldiri olmalı" % [i + 1, j])
			if serbest_mi:
				dogrula(float(adim["serbest"]) > 0.0, "Level %d adım %d: serbest süresi > 0 olmalı" % [i + 1, j])
			elif saldiri_mi:
				var ad: String = String(adim["saldiri"])
				dogrula(not Saldirilar.bul(ad).is_empty(), "Level %d adım %d: bilinmeyen saldırı: %s" % [i + 1, j, ad])
				dogrula(adim.has("t") and float(adim["t"]) >= 0.0, "Level %d adım %d: geçerli t yok" % [i + 1, j])

extends TestTemel

const ANAHTARLAR := ["arka_plan", "kilavuz", "kalp", "kalkan", "ok", "siradaki_ok", "uyari", "halka", "yazi", "vurgu"]


func test_her_temada_tum_anahtarlar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.TEMALAR:
		for anahtar in ANAHTARLAR:
			dogrula(tema.TEMALAR[ad].has(anahtar), "%s temasında '%s' yok" % [ad, anahtar])
	tema.free()


func test_sonraki_tema_doner() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.aktif == "neon", "varsayılan tema neon olmalı, %s geldi" % tema.aktif)
	tema.sonraki()
	dogrula(tema.aktif == "siyah_beyaz", "neon'dan sonra siyah_beyaz gelmeli, %s geldi" % tema.aktif)
	tema.sonraki()
	dogrula(tema.aktif == "neon", "siyah_beyaz'dan sonra neon'a dönmeli, %s geldi" % tema.aktif)
	tema.free()


func test_renk_aktif_temadan_gelir() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.renk("arka_plan") == Color("#0f1024"), "neon arka planı #0f1024 olmalı")
	tema.sonraki()
	dogrula(tema.renk("arka_plan") == Color("#000000"), "siyah_beyaz arka planı #000000 olmalı")
	tema.free()


const EFEKTLER := ["isima", "iz", "kivilcim"]


func test_her_temada_tum_efektler() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula("EFEKTLER" in tema, "Tema.EFEKTLER yok")
	if "EFEKTLER" in tema:
		for ad in tema.TEMALAR:
			dogrula(tema.EFEKTLER.has(ad), "%s temasının efekt ayarı yok" % ad)
			for anahtar in EFEKTLER:
				dogrula(tema.EFEKTLER.get(ad, {}).has(anahtar), "%s temasında '%s' efekti yok" % [ad, anahtar])
	tema.free()


# Neon parlak (ışıma, uzun iz, bol kıvılcım); siyah-beyaz sade ve keskin.
func test_neon_parlak_siyah_beyaz_sade() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	if not tema.has_method("efekt"):
		dogrula(false, "Tema.efekt() yok")
		tema.free()
		return
	var neon := [tema.efekt("isima"), tema.efekt("iz"), tema.efekt("kivilcim")]
	tema.sonraki()
	dogrula(tema.efekt("isima") == 0.0, "siyah-beyazda ışıma olmamalı")
	dogrula(neon[0] > 0.0, "neonda ışıma olmalı")
	dogrula(tema.efekt("iz") >= 0.08, "siyah-beyazda da okların arkasında görünür bir iz olmalı")
	dogrula(neon[2] > tema.efekt("kivilcim"), "neonda daha çok kıvılcım olmalı")
	tema.free()


func test_tema_secilir() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	if not tema.has_method("sec"):
		dogrula(false, "Tema.sec() yok")
		tema.free()
		return
	var sinyal := [0]
	tema.degisti.connect(func(): sinyal[0] += 1)
	tema.sec("siyah_beyaz")
	dogrula(tema.aktif == "siyah_beyaz" and sinyal[0] == 1, "seçilen tema etkin olmalı ve haber vermeli")
	tema.sec("siyah_beyaz")
	dogrula(sinyal[0] == 1, "aynı tema yeniden seçilince haber vermemeli")
	tema.sec("yok_boyle_tema")
	dogrula(tema.aktif == "siyah_beyaz", "bilinmeyen tema yok sayılmalı")
	tema.free()

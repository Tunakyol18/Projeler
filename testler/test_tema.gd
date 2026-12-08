extends TestTemel

const ANAHTARLAR := ["arka_plan", "kilavuz", "kalp", "kalkan", "ok", "siradaki_ok", "siradaki_ok_1", "siradaki_ok_2", "siradaki_ok_3", "siradaki_ok_4", "uyari", "halka", "yazi", "vurgu", "rekor"]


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


# Neon parlak (daha güçlü ışıma, uzun iz, bol kıvılcım); siyah-beyazda beyaz parlama daha yumuşak.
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
	dogrula(tema.efekt("isima") > 0.0 and tema.efekt("isima") < neon[0], "siyah-beyazda ışıma neondan biraz yumuşak olmalı")
	dogrula(neon[0] > 0.0, "neonda ışıma olmalı")
	dogrula(tema.efekt("iz") >= 0.08, "siyah-beyazda da okların arkasında görünür bir iz olmalı")
	dogrula(neon[2] > tema.efekt("kivilcim"), "neonda daha çok kıvılcım olmalı")
	tema.free()


func test_siyah_beyazda_parlama_var() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.EFEKTLER["siyah_beyaz"]["isima"] > 0.0, "siyah-beyaz temada parlama olmalı (0'dan büyük)")
	tema.free()


func test_parlama_kapaliyken_isima_sifir() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	if not tema.has_method("parlama_ayarla"):
		dogrula(false, "Tema.parlama_ayarla() yok")
		tema.free()
		return
	var dongu := Engine.get_main_loop()
	var kayit = dongu.root.get_node_or_null("Kayit") if dongu is SceneTree else null
	var eski_yol := ""
	var eski_parlama := true
	var test_yolu := "user://test_tema_parlama.cfg"
	if kayit != null:
		eski_yol = kayit.dosya_yolu
		eski_parlama = kayit.get("parlama") if kayit.get("parlama") != null else true
		kayit.dosya_yolu = test_yolu
	var sinyal := [0]
	tema.degisti.connect(func(): sinyal[0] += 1)
	for ad in tema.SIRA:
		tema.sec(ad)
		var beklenen_isima: float = tema.EFEKTLER[ad]["isima"]
		var beklenen_iz: float = tema.efekt("iz")
		var beklenen_kivilcim: float = tema.efekt("kivilcim")
		var onceki_sinyal: int = sinyal[0]
		tema.parlama_ayarla(false)
		dogrula(tema.efekt("isima") == 0.0, "%s: parlama kapalıyken ışıma 0 olmalı" % ad)
		dogrula(is_equal_approx(tema.efekt("iz"), beklenen_iz), "%s: parlama kapalıyken iz değişmemeli" % ad)
		dogrula(is_equal_approx(tema.efekt("kivilcim"), beklenen_kivilcim), "%s: parlama kapalıyken kıvılcım değişmemeli" % ad)
		dogrula(sinyal[0] > onceki_sinyal, "%s: parlama_ayarla degisti yaymalı" % ad)
		if kayit != null:
			dogrula(kayit.get("parlama") == false, "%s: Kayit.parlama false olmalı" % ad)
		tema.parlama_ayarla(true)
		dogrula(is_equal_approx(tema.efekt("isima"), beklenen_isima), "%s: parlama açılınca ışıma geri gelmeli" % ad)
		if kayit != null:
			dogrula(kayit.get("parlama") == true, "%s: Kayit.parlama true olmalı" % ad)
	if kayit != null:
		kayit.dosya_yolu = eski_yol
		kayit.set("parlama", eski_parlama)
	if FileAccess.file_exists(test_yolu):
		DirAccess.remove_absolute(test_yolu)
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


func test_kademe_ok_renkleri_farkli() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.SIRA:
		tema.sec(ad)
		var renkler: Array[Color] = []
		for k in [1, 2, 3, 4]:
			var c: Color = tema.renk("siradaki_ok_%d" % k)
			dogrula(not renkler.has(c), "%s temasında %d. kademe rengi benzersiz olmalı" % [ad, k])
			renkler.append(c)
	tema.free()


func test_mavi_ok_renkleri_iki_temada_var() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.SIRA:
		for anahtar: String in ["mavi_ok", "mavi_ok_parilti", "mavi_ok_cekirdek"]:
			dogrula(tema.TEMALAR[ad].has(anahtar), "%s temasında '%s' yok" % [ad, anahtar])
	tema.free()

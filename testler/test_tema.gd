extends TestTemel

const ANAHTARLAR := ["arka_plan", "kilavuz", "kalp", "kalkan", "ok", "siradaki_ok", "siradaki_ok_1", "siradaki_ok_2", "siradaki_ok_3", "siradaki_ok_4", "uyari", "halka", "yazi", "vurgu", "rekor", "seri_1", "seri_2", "seri_3", "seri_4", "seri_5", "seri_6", "seri_7", "seri_8"]


func test_tum_anahtarlar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for anahtar in ANAHTARLAR:
		dogrula(tema.RENKLER.has(anahtar), "temada '%s' yok" % anahtar)
	tema.free()


const TEST_YOLU := "user://test_tema_secim.cfg"


# Kayit autoload'unu test dosyasına yönlendirir; eski yolu döndürür.
func _kayit_yonlendir() -> Array:
	var dongu := Engine.get_main_loop()
	var kayit = dongu.root.get_node_or_null("Kayit") if dongu is SceneTree else null
	if kayit == null:
		return [null, "", "neon"]
	var eski := [kayit, kayit.dosya_yolu, kayit.tema]
	kayit.dosya_yolu = TEST_YOLU
	return eski


func _kayit_geri(eski: Array) -> void:
	if eski[0] != null:
		eski[0].dosya_yolu = eski[1]
		eski[0].tema = eski[2]
	if FileAccess.file_exists(TEST_YOLU):
		DirAccess.remove_absolute(TEST_YOLU)


func test_tum_temalarda_tum_anahtarlar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.SIRA == ["neon", "synthwave", "zumrut", "kehribar"], "tema sırası beklenen gibi olmalı")
	for ad in tema.SIRA:
		dogrula(tema.TEMALAR.has(ad), "TEMALAR'da '%s' yok" % ad)
		for anahtar in tema.TEMALAR["neon"]:
			dogrula(tema.TEMALAR[ad].has(anahtar), "'%s' temasında '%s' yok" % [ad, anahtar])
	for anahtar in ["dugme", "oyna", "oyna_koyu", "oyna_yazi", "izgara", "arka_plan_ic"]:
		dogrula(tema.TEMALAR["neon"].has(anahtar), "neon'da yeni anahtar '%s' yok" % anahtar)
	tema.free()


func test_sec_degisti_yayar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	var eski := _kayit_yonlendir()
	var sinyal := [0]
	tema.degisti.connect(func(): sinyal[0] += 1)
	tema.sec("zumrut")
	dogrula(tema.secili == "zumrut", "secili zumrut olmalı")
	dogrula(tema.renk("kalkan") == Color("#3dffb0"), "zumrut kalkan #3dffb0 olmalı")
	dogrula(tema.renk_temadan("synthwave", "kalkan") == Color("#c86bff"), "renk_temadan başka temayı okumalı")
	dogrula(sinyal[0] == 1, "degisti 1 kez yayılmalı, %d" % sinyal[0])
	if eski[0] != null:
		dogrula(eski[0].tema == "zumrut", "Kayit.tema zumrut olmalı")
	_kayit_geri(eski)
	tema.free()


func test_bilinmeyen_tema_yok_sayilir() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	var eski := _kayit_yonlendir()
	var sinyal := [0]
	tema.degisti.connect(func(): sinyal[0] += 1)
	tema.sec("yok")
	dogrula(tema.secili == "neon", "bilinmeyen tema secili'yi değiştirmemeli")
	dogrula(tema.renk("arka_plan") == Color("#0f1024"), "arka plan neon #0f1024 kalmalı")
	dogrula(sinyal[0] == 0, "bilinmeyen temada sinyal yayılmamalı")
	_kayit_geri(eski)
	tema.free()


func test_okunabilirlik() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.SIRA:
		var fark: float = tema.renk_temadan(ad, "yazi").get_luminance() - tema.renk_temadan(ad, "arka_plan").get_luminance()
		dogrula(fark >= 0.5, "'%s': yazı/arka plan parlaklık farkı %.2f < 0.5" % [ad, fark])
		var oyna_fark: float = absf(tema.renk_temadan(ad, "oyna_yazi").get_luminance() - tema.renk_temadan(ad, "oyna").get_luminance())
		dogrula(oyna_fark >= 0.4, "'%s': oyna yazısı/dolgu farkı %.2f < 0.4" % [ad, oyna_fark])
	tema.free()


const EFEKTLER := ["isima", "iz", "kivilcim"]


func test_tum_efektler() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula("EFEKTLER" in tema, "Tema.EFEKTLER yok")
	if "EFEKTLER" in tema:
		for anahtar in EFEKTLER:
			dogrula(tema.EFEKTLER.has(anahtar), "'%s' efekti yok" % anahtar)
		dogrula(tema.efekt("isima") == 1.0 and is_equal_approx(tema.efekt("iz"), 0.11) and tema.efekt("kivilcim") == 10.0, "neon efekt değerleri: ışıma 1.0, iz 0.11, kıvılcım 10")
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
	var beklenen_isima: float = tema.EFEKTLER["isima"]
	var beklenen_iz: float = tema.efekt("iz")
	var beklenen_kivilcim: float = tema.efekt("kivilcim")
	var onceki_sinyal: int = sinyal[0]
	tema.parlama_ayarla(false)
	dogrula(tema.efekt("isima") == 0.0, "parlama kapalıyken ışıma 0 olmalı")
	dogrula(is_equal_approx(tema.efekt("iz"), beklenen_iz), "parlama kapalıyken iz değişmemeli")
	dogrula(is_equal_approx(tema.efekt("kivilcim"), beklenen_kivilcim), "parlama kapalıyken kıvılcım değişmemeli")
	dogrula(sinyal[0] > onceki_sinyal, "parlama_ayarla degisti yaymalı")
	if kayit != null:
		dogrula(kayit.get("parlama") == false, "Kayit.parlama false olmalı")
	tema.parlama_ayarla(true)
	dogrula(is_equal_approx(tema.efekt("isima"), beklenen_isima), "parlama açılınca ışıma geri gelmeli")
	if kayit != null:
		dogrula(kayit.get("parlama") == true, "Kayit.parlama true olmalı")
		kayit.dosya_yolu = eski_yol
		kayit.set("parlama", eski_parlama)
	if FileAccess.file_exists(test_yolu):
		DirAccess.remove_absolute(test_yolu)
	tema.free()


func test_kademe_ok_renkleri_farkli() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	var renkler: Array[Color] = []
	for k in [1, 2, 3, 4]:
		var c: Color = tema.renk("siradaki_ok_%d" % k)
		dogrula(not renkler.has(c), "%d. kademe rengi benzersiz olmalı" % k)
		renkler.append(c)
	tema.free()


func test_mavi_ok_renkleri_var() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for anahtar: String in ["mavi_ok", "mavi_ok_parilti", "mavi_ok_cekirdek"]:
		dogrula(tema.RENKLER.has(anahtar), "temada '%s' yok" % anahtar)
	tema.free()


func test_seri_sekiz_renk_benzersiz() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	var renkler: Array[Color] = []
	for i in range(1, 9):
		var anahtar := "seri_%d" % i
		dogrula(tema.RENKLER.has(anahtar), "temada '%s' yok" % anahtar)
		if tema.RENKLER.has(anahtar):
			var c: Color = tema.renk(anahtar)
			dogrula(not renkler.has(c), "%s rengi benzersiz olmalı" % anahtar)
			renkler.append(c)
	tema.free()

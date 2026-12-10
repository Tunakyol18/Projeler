extends TestTemel

const ANAHTARLAR := ["arka_plan", "kilavuz", "kalp", "kalkan", "ok", "siradaki_ok", "siradaki_ok_1", "siradaki_ok_2", "siradaki_ok_3", "siradaki_ok_4", "uyari", "halka", "yazi", "vurgu", "rekor"]


func test_tum_anahtarlar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for anahtar in ANAHTARLAR:
		dogrula(tema.RENKLER.has(anahtar), "temada '%s' yok" % anahtar)
	tema.free()


func test_tek_tema() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(not "TEMALAR" in tema and not "SIRA" in tema and not tema.has_method("sonraki"), "tema seçimi kalkmış olmalı")
	dogrula(tema.renk("arka_plan") == Color("#0f1024"), "arka plan neon #0f1024 olmalı")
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

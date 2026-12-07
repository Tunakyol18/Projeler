extends TestTemel

# Ogretici durum makinesi testleri (PLAN.md §25–26 — tanıtım → hayalet gösterim → "Sıra sende!" → oyun).

const BETIK := "res://scriptler/ogretici.gd"


func _yeni() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK).new()


func test_basla_tanitimla_baslar() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	dogrula(o.basla("YAGMUR"), "boştayken basla true dönmeli")
	dogrula(o.asama == o.Asama.TANITIM, "basla TANITIM aşamasına geçmeli, %d" % o.asama)


func test_tanitim_suresi_dolunca_gosterim() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	o.basla("YAGMUR")
	dogrula(o.ilerle(2.4, false) == "" and o.asama == o.Asama.TANITIM, "2,4 sn'de hâlâ TANITIM olmalı")
	dogrula(o.ilerle(0.1, false) == "" and o.asama == o.Asama.GOSTERIM, "2,5 sn'de GOSTERIM olmalı, %d" % o.asama)


func test_tanitimdan_gecerken_gosterim_bitti_yok_sayilir() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	o.basla("YAGMUR")
	dogrula(o.ilerle(2.5, true) == "", "TANITIM'den geçerken biten ad dönmemeli")
	dogrula(o.asama == o.Asama.GOSTERIM, "TANITIM bitince gosterim_bitti=true olsa da GOSTERIM olmalı, %d" % o.asama)


func test_tanitimda_girdi_kapali() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	o.basla("YAGMUR")
	dogrula(not o.girdi_acik(), "TANITIM'de girdi kapalı olmalı")
	dogrula(is_equal_approx(o.hiz_carpani(), 0.0), "TANITIM'de hız çarpanı 0 olmalı")


func test_baslayinca_oyun_durur() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0) and o.girdi_acik(), "başta çarpan 1 ve girdi açık")
	dogrula(o.basla("YAGMUR"), "boştayken basla true dönmeli")
	dogrula(o.aktif() and is_equal_approx(o.hiz_carpani(), 0.0), "tanıtımda hız çarpanı 0 olmalı, %.2f" % o.hiz_carpani())
	dogrula(not o.girdi_acik(), "tanıtımda girdi kapalı olmalı")
	o.ilerle(o.TANITIM_SURESI, false)
	dogrula(o.asama == o.Asama.GOSTERIM and is_equal_approx(o.hiz_carpani(), 0.0) and not o.girdi_acik(),
		"gösterimde de oyun durgun ve girdi kapalı olmalı")


func test_gosterim_bitince_sira_sende() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	o.basla("YAGMUR")
	o.ilerle(o.TANITIM_SURESI, false)
	dogrula(o.ilerle(0.1, false) == "" and o.asama == o.Asama.GOSTERIM, "gösterim bitmeden GOSTERIM kalmalı")
	dogrula(o.ilerle(0.1, true) == "", "SIRA_SENDE'ye geçerken henüz biten ad dönmemeli")
	dogrula(o.asama == o.Asama.SIRA_SENDE, "gösterim bitince SIRA_SENDE olmalı, %d" % o.asama)
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "SIRA_SENDE'de girdi açık ama oyun durgun olmalı")
	dogrula(o.ilerle(0.5, false) == "", "0,5 sn'de SIRA_SENDE hâlâ sürmeli")
	dogrula(o.ilerle(0.5, false) == "YAGMUR", "SIRA_SENDE bitince öğretilen ad dönmeli")
	dogrula(not o.aktif() and is_equal_approx(o.hiz_carpani(), 1.0) and o.girdi_acik(), "bitince normal oyuna dönmeli")


func test_guvenlik_siniri() -> void:
	var o := _yeni()
	if o == null or not o.Asama.has("TANITIM"):
		dogrula(false, "Ogretici.Asama.TANITIM yok")
		return
	o.basla("YAGMUR")
	o.ilerle(o.TANITIM_SURESI, false)
	# AZAMI_GOSTERIM yalnızca GOSTERIM süresini sayar (13,9 sn'de hâlâ GOSTERIM).
	for i in 139:
		o.ilerle(0.1, false)
	dogrula(o.asama == o.Asama.GOSTERIM, "13,9 sn'de hâlâ GOSTERIM olmalı, %d" % o.asama)
	o.ilerle(0.1, false)
	dogrula(o.asama == o.Asama.SIRA_SENDE, "14 sn sonra güvenlik sınırı SIRA_SENDE'ye geçirmeli, %d" % o.asama)


func test_aktifken_ikinci_basla_reddedilir() -> void:
	var o := _yeni()
	if o == null:
		return
	dogrula(o.basla("YAGMUR"), "ilk basla true")
	dogrula(not o.basla("GIRDAP"), "aktifken ikinci basla false olmalı")
	dogrula(o.ad == "YAGMUR", "aktif saldırı adı değişmemeli")


func test_iptal_sifirlar() -> void:
	var o := _yeni()
	if o == null or not o.has_method("girdi_acik"):
		dogrula(false, "Ogretici.girdi_acik() yok")
		return
	o.basla("YAGMUR")
	o.iptal()
	dogrula(not o.aktif() and o.ad == "" and is_equal_approx(o.hiz_carpani(), 1.0) and o.girdi_acik(),
		"iptal her şeyi sıfırlamalı")
	dogrula(o.ilerle(1.0, true) == "", "iptalden sonra ilerle hep boş dönmeli")

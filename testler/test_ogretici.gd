extends TestTemel

# Ogretici yavaş çekim durum makinesi testleri (PLAN.md §23).

const BETIK := "res://scriptler/ogretici.gd"


func _yeni() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK).new()


func test_baslayinca_yavaslar() -> void:
	var o := _yeni()
	if o == null:
		return
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0), "başta hız çarpanı 1 olmalı")
	dogrula(o.basla("YAGMUR"), "boştayken basla true dönmeli")
	dogrula(o.aktif(), "başlayınca aktif olmalı")
	dogrula(o.ilerle(0.15, false) == "", "inerken bitiş adı dönmemeli")
	var orta := (1.0 + 1.0 / 3.0) * 0.5
	dogrula(absf(o.hiz_carpani() - orta) < 0.02, "0,15 sn'de çarpan %.3f civarı olmalı, %.3f geldi" % [orta, o.hiz_carpani()])
	dogrula(o.ilerle(0.2, false) == "", "yavaşa geçerken bitiş adı dönmemeli")
	dogrula(absf(o.hiz_carpani() - 1.0 / 3.0) < 0.01, "iniş bitince çarpan 1/3 olmalı, %.3f geldi" % o.hiz_carpani())


func test_tek_seferde_bir() -> void:
	var o := _yeni()
	if o == null:
		return
	dogrula(o.basla("YAGMUR"), "ilk basla true")
	dogrula(not o.basla("GIRDAP"), "aktifken ikinci basla false olmalı")
	dogrula(o.ad == "YAGMUR", "aktif saldırı adı değişmemeli, %s" % o.ad)


func test_saldiri_bitince_doner_ve_bildirir() -> void:
	var o := _yeni()
	if o == null:
		return
	o.basla("YAGMUR")
	o.ilerle(0.35, false)
	dogrula(o.ilerle(0.1, true) == "", "saldırı biter bitmez dönüşe geçmeli, hemen ad dönmemeli")
	dogrula(o.asama == o.Asama.DONUYOR, "saldırı bitince DONUYOR olmalı, %d" % o.asama)
	var donen := ""
	for i in 5:
		var r: String = o.ilerle(0.1, true)
		if r != "":
			donen = r
	dogrula(donen == "YAGMUR", "dönüş bitince öğretilen ad dönmeli, '%s' geldi" % donen)
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0), "dönüş bitince çarpan 1 olmalı, %.3f" % o.hiz_carpani())
	dogrula(o.asama == o.Asama.YOK and not o.aktif(), "dönüş bitince YOK olmalı")


func test_iptal() -> void:
	var o := _yeni()
	if o == null:
		return
	o.basla("YAGMUR")
	o.ilerle(0.35, false)
	o.iptal()
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0), "iptalde çarpan 1 olmalı")
	dogrula(not o.aktif() and o.ad == "", "iptalde aktif false ve ad boş olmalı")
	dogrula(o.ilerle(1.0, true) == "", "iptalden sonra ilerle hep boş dönmeli")


func test_azami_surede_normale_doner() -> void:
	var o := _yeni()
	if o == null:
		return
	if not "AZAMI_SURE" in o:
		dogrula(false, "Ogretici.AZAMI_SURE sabiti yok")
		return
	dogrula(is_equal_approx(o.AZAMI_SURE, 15.0), "AZAMI_SURE 15 sn olmalı, %.1f" % o.AZAMI_SURE)
	o.basla("YAGMUR")
	var gecen := 0.0
	var donen := ""
	while gecen < o.AZAMI_SURE + o.DONUS + 0.5:
		var r: String = o.ilerle(0.1, false)
		gecen += 0.1
		if r != "":
			donen = r
			break
	dogrula(donen == "YAGMUR", "azami sürede saldiri_bitti false olsa bile öğretici bitmeli, '%s'" % donen)
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0) and not o.aktif(), "azami süre sonunda çarpan 1 ve pasif olmalı")


# Gerçek akışla: saldırı biter, serbest oklar akmaya devam eder, öğretici güvenlik sınırına kalmadan biter.
func test_saldiri_bitince_serbest_oklar_aksada_biter() -> void:
	var o := _yeni()
	if o == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var akis := SaldiriAkisi.new(rng)
	if not akis.has_method("saldiri_kalan_varis"):
		dogrula(false, "SaldiriAkisi.saldiri_kalan_varis() yok")
		return
	akis.saldiri_kur(Saldirilar.bul("YAGMUR"), 120.0)
	o.basla("YAGMUR")
	var gercek := 0.0
	var oyun_t := 120.0
	var donen := ""
	var serbest_ok := 0
	var serbestte_yolda := false
	var dt := 0.05
	while gercek < o.AZAMI_SURE - 0.5:
		var od: float = dt * o.hiz_carpani()
		var olaylar: Array = akis.ilerle(od, oyun_t)
		oyun_t += od
		if akis.asama == SaldiriAkisi.Asama.SERBEST:
			for ol in olaylar:
				if ol["tur"] == "uyari":
					serbest_ok += 1
		var saldiri_bitti: bool = akis.asama == SaldiriAkisi.Asama.SERBEST and akis.saldiri_kalan_varis() <= 0.0
		if saldiri_bitti and akis.kalan_varis() > 0.0:
			serbestte_yolda = true
		var r: String = o.ilerle(dt, saldiri_bitti)
		gercek += dt
		if r != "":
			donen = r
			break
	dogrula(donen == "YAGMUR", "Yağmur bitince serbest oklar aksa bile güvenlik sınırından önce bitmeli (%.2f sn, serbest_ok=%d)" % [gercek, serbest_ok])
	dogrula(serbest_ok >= 1 and serbestte_yolda, "serbest oklar yoldayken bitmiş olmalı (serbest_ok=%d)" % serbest_ok)
	dogrula(is_equal_approx(o.hiz_carpani(), 1.0) and not o.aktif(), "bitince çarpan 1 ve pasif olmalı")

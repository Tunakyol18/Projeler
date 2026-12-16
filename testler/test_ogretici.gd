extends TestTemel

# Ogretici adım makinesi testleri (tasarım §7): TEMEL üç sayfalıdır (kart → deneme → kart →
# gösterim), diğer öğreticiler kart → gösterim. Kartlar süreyle kapanmaz; "Geç" ilerletir.

const BETIK := "res://scriptler/ogretici.gd"


func _yeni() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK).new()


func _asamalar_tam(o: Object) -> bool:
	var tam: bool = o != null and o.Asama.has("YOK") and o.Asama.has("TANITIM") and o.Asama.has("DENEME") \
		and o.Asama.has("GOSTERIM") and o.Asama.has("SIRA_SENDE")
	dogrula(tam, "Ogretici.Asama YOK/TANITIM/DENEME/GOSTERIM/SIRA_SENDE içermeli")
	return tam


func test_asamalar_var() -> void:
	var o := _yeni()
	_asamalar_tam(o)


func test_tanitim_sureyle_bitmez() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.basla("YAGMUR"), "boştayken basla true dönmeli")
	dogrula(o.asama == o.Asama.TANITIM and o.sayfa == 0, "YAGMUR TANITIM ve sayfa 0 ile başlamalı (%d/%d)" % [o.asama, o.sayfa])
	dogrula(o.ilerle(10.0, false) == "" and o.asama == o.Asama.TANITIM, "TANITIM süreyle bitmemeli, %d" % o.asama)


func test_gec_asgari_kart_surer() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	o.ilerle(0.3, false)
	dogrula(not o.gec(), "0,3 sn'de Geç etkisiz olmalı")
	dogrula(o.asama == o.Asama.TANITIM, "etkisiz Geç aşamayı değiştirmemeli, %d" % o.asama)
	o.ilerle(0.3, false)
	dogrula(o.gec(), "0,6 sn'de Geç geçmeli")
	dogrula(o.asama == o.Asama.GOSTERIM, "Geç GOSTERIM'e geçirmeli, %d" % o.asama)


func test_gosterimden_sira_sende() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(o.gec(), "gösterimde Geç hemen geçmeli")
	dogrula(o.asama == o.Asama.SIRA_SENDE, "Geç SIRA_SENDE'ye geçirmeli, %d" % o.asama)
	dogrula(not o.gec(), "SIRA_SENDE'de Geç bir şey yapmamalı")
	dogrula(o.ilerle(o.SIRA_SENDE_SURESI, false) == "YAGMUR", "SIRA_SENDE bitince öğretilen ad dönmeli")
	dogrula(o.asama == o.Asama.YOK and not o.aktif(), "bitince YOK olmalı")


func test_gosterim_bitis_yollari() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(o.ilerle(0.1, true) == "" and o.asama == o.Asama.SIRA_SENDE, "gosterim_bitti SIRA_SENDE'ye geçirmeli")
	var o2 := _yeni()
	o2.basla("GIRDAP")
	o2.ilerle(o2.ASGARI_KART, false)
	o2.gec()
	var kare := 0
	while o2.asama == o2.Asama.GOSTERIM and kare < 200:
		o2.ilerle(0.1, false)
		kare += 1
	dogrula(o2.asama == o2.Asama.SIRA_SENDE and kare >= 140, "AZAMI_GOSTERIM sonrası SIRA_SENDE olmalı (%d kare)" % kare)


# TEMEL'i deneme adımına kadar getirir.
func _denemeye(o: Object) -> void:
	o.basla("TEMEL")
	o.ilerle(o.ASGARI_KART, false)
	o.gec()


# Dört istenen yönü sırayla kaydırır ve bitiş beklemesini geçirir.
func _denemeyi_bitir(o: Object) -> void:
	for i in range(4):
		o.deneme_yon(o.istenen_yon())
	o.ilerle(o.DENEME_BITIS, false)


func test_temel_adim_sirasi() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.basla("TEMEL"), "TEMEL başlamalı")
	dogrula(o.asama == o.Asama.TANITIM and o.sayfa == 1, "TEMEL sayfa 1 ile başlamalı (%d)" % o.sayfa)
	o.ilerle(o.ASGARI_KART, false)
	dogrula(o.gec() and o.asama == o.Asama.DENEME and o.sayfa == 2, "1. sayfadan DENEME'ye geçmeli (%d/%d)" % [o.asama, o.sayfa])
	_denemeyi_bitir(o)
	dogrula(o.asama == o.Asama.PRATIK and o.sayfa == 4, "denemeden PRATIK'e geçmeli (%d/%d)" % [o.asama, o.sayfa])
	o.pratik_tamam()
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(o.asama == o.Asama.TANITIM and o.sayfa == 3, "pratikten 3. sayfaya geçmeli (%d/%d)" % [o.asama, o.sayfa])
	o.ilerle(o.ASGARI_KART, false)
	dogrula(o.gec() and o.asama == o.Asama.GOSTERIM, "3. sayfadan GOSTERIM'e geçmeli (%d)" % o.asama)
	dogrula(o.gec() and o.asama == o.Asama.SIRA_SENDE, "gösterimden SIRA_SENDE'ye geçmeli (%d)" % o.asama)
	dogrula(o.ilerle(o.SIRA_SENDE_SURESI, false) == "TEMEL", "TEMEL bitince adı dönmeli")
	dogrula(o.asama == o.Asama.YOK, "TEMEL bitince YOK olmalı")


# Zorunlu adımlar (PLAN.md §56): Geç ile atlanmaz, süreyle de bitmez.
func test_zorunlu_adimlar_gecilmez() -> void:
	var o := _yeni()
	_denemeye(o)
	o.ilerle(30.0, false)
	dogrula(not o.gec_etkin() and not o.gec() and o.asama == o.Asama.DENEME, "DENEME Geç/süreyle geçilmemeli")
	_denemeyi_bitir(o)
	o.ilerle(30.0, false)
	dogrula(not o.gec() and o.asama == o.Asama.PRATIK, "PRATIK Geç/süreyle geçilmemeli")
	o.pratik_kacti()
	o.ilerle(1.0, false)
	dogrula(o.asama == o.Asama.PRATIK and o.kacan == 1, "kaçan ok adımı bitirmemeli, sayılmalı")
	var k := _yeni()
	k.basla("KISKAC")
	k.ilerle(k.ASGARI_KART, false)
	k.gec()
	dogrula(k.gec() and k.asama == k.Asama.CIFT, "Kıskaç gösteriminden sonra CIFT gelmeli (%d)" % k.asama)
	k.ilerle(30.0, false)
	dogrula(not k.gec() and k.asama == k.Asama.CIFT and k.girdi_acik(), "CIFT geçilmemeli, girdi açık olmalı")
	k.cift_tamam()
	k.ilerle(k.CIFT_BITIS, false)
	dogrula(k.asama == k.Asama.SIRA_SENDE, "ayna açılınca Sıra sende gelmeli (%d)" % k.asama)


func test_deneme_istenen_sirayla() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	_denemeye(o)
	var ilk: int = o.istenen_yon()
	dogrula(ilk in Yon.HEPSI, "istenen yön geçerli olmalı")
	var yanlis: int = Yon.HEPSI[(Yon.HEPSI.find(ilk) + 1) % 4]
	dogrula(o.deneme_yon(yanlis) == o.Deneme.YANLIS and o.deneme_sayisi() == 0, "yanlış yön sayılmamalı")
	dogrula(o.deneme_yon(ilk) == o.Deneme.DOGRU and o.deneme_sayisi() == 1, "istenen yön sayılmalı")
	dogrula(o.istenen_yon() != ilk, "sıradaki istenen yön değişmeli")
	var gorulen := {ilk: true}
	for i in range(3):
		gorulen[o.istenen_yon()] = true
		o.deneme_yon(o.istenen_yon())
	dogrula(gorulen.size() == 4 and o.istenen_yon() == Yon.YOK, "dört farklı yön istenmeli")
	o.ilerle(o.DENEME_BITIS - 0.01, false)
	dogrula(o.asama == o.Asama.DENEME, "bitiş beklemesinde hâlâ DENEME")
	o.ilerle(0.02, false)
	dogrula(o.asama == o.Asama.PRATIK, "sonra PRATIK (%d)" % o.asama)


func test_girdi_ve_hiz() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 1.0), "boştayken girdi açık, hız 1")
	o.basla("TEMEL")
	dogrula(not o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "TANITIM'de girdi kapalı, hız 0")
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "DENEME'de girdi açık, oyun durgun")
	_denemeyi_bitir(o)
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "PRATIK'te girdi açık, oyun durgun")
	o.pratik_tamam()
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(not o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "TANITIM (3. sayfa) girdi kapalı, hız 0")
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(not o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "GOSTERIM'de girdi kapalı, hız 0")
	o.gec()
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "SIRA_SENDE'de girdi açık, oyun durgun")


func test_ikinci_basla_ve_iptal() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.basla("YAGMUR"), "ilk basla true")
	dogrula(not o.basla("GIRDAP"), "aktifken ikinci basla false olmalı")
	dogrula(o.ad == "YAGMUR", "aktif ad değişmemeli")
	o.iptal()
	dogrula(not o.aktif() and o.ad == "" and o.sayfa == 0 and o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 1.0),
		"iptal her şeyi sıfırlamalı")
	dogrula(o.ilerle(1.0, true) == "", "iptalden sonra ilerle boş dönmeli")


# Art arda öğreticiler (halka + saldırı): sırada başka öğretici varsa "Sıra sende!" atlanır ve
# gösterim bitince öğretici kendiliğinden biter; biten ad bir kez okunur.
func test_sira_sendesiz_zincir_halkasi() -> void:
	var o := _yeni()
	if not _asamalar_tam(o) or not o.has_method("biten_al"):
		dogrula(false, "Ogretici.biten_al() olmalı")
		return
	dogrula(o.basla("HALKA", false), "sıra sendesiz basla true dönmeli")
	o.ilerle(Ogretici.ASGARI_KART, false)
	dogrula(o.gec() and o.asama == o.Asama.GOSTERIM, "kart Geç ile gösterime geçmeli")
	o.ilerle(0.1, true)
	dogrula(o.asama == o.Asama.YOK, "sıra sendesiz öğretici gösterim bitince bitmeli, %d" % o.asama)
	dogrula(o.biten_al() == "HALKA" and o.biten_al() == "", "biten ad bir kez 'HALKA' okunmalı")


func test_gosterim_gec_ile_biten_okunur() -> void:
	var o := _yeni()
	if not _asamalar_tam(o) or not o.has_method("biten_al"):
		dogrula(false, "Ogretici.biten_al() olmalı")
		return
	o.basla("HALKA", false)
	o.ilerle(Ogretici.ASGARI_KART, false)
	o.gec()
	dogrula(o.gec() and o.asama == o.Asama.YOK, "gösterim Geç ile atlanınca sıra sendesiz öğretici bitmeli")
	dogrula(o.biten_al() == "HALKA", "Geç ile biten öğreticinin adı okunmalı")
	o.basla("YAGMUR")
	o.ilerle(Ogretici.ASGARI_KART, false)
	o.gec()
	o.ilerle(0.1, true)
	dogrula(o.asama == o.Asama.SIRA_SENDE and o.biten_al() == "", "son öğretici Sıra sende'ye geçmeli, henüz bitmemeli")
	o.ilerle(Ogretici.SIRA_SENDE_SURESI, false)
	dogrula(o.biten_al() == "YAGMUR", "Sıra sende bitince biten ad okunmalı")
	o.basla("AYNI")
	o.iptal()
	dogrula(o.biten_al() == "", "iptal edilen öğretici biten sayılmamalı")


func test_adim_bilgisi_temel() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.adim_no() == 0 and o.adim_sayisi() == 0 and o.deneme_sayisi() == 0,
		"boştayken adım bilgisi 0 olmalı")
	o.basla("TEMEL")
	dogrula(o.adim_no() == 1 and o.adim_sayisi() == 5, "TEMEL 1/5 ile başlamalı (%d/%d)" % [o.adim_no(), o.adim_sayisi()])
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(o.adim_no() == 2, "DENEME 2/5 olmalı (%d)" % o.adim_no())
	o.deneme_yon(o.istenen_yon())
	o.deneme_yon(o.istenen_yon())
	dogrula(o.deneme_sayisi() == 2, "iki doğru yön sonrası deneme_sayisi 2 olmalı, %d" % o.deneme_sayisi())
	_denemeyi_bitir(o)
	dogrula(o.adim_no() == 3, "PRATIK 3/5 olmalı (%d)" % o.adim_no())
	o.pratik_tamam()
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(o.adim_no() == 4, "3. sayfa 4/5 olmalı (%d)" % o.adim_no())
	o.ilerle(o.ASGARI_KART, false)
	o.gec()
	dogrula(o.adim_no() == 5, "GOSTERIM 5/5 olmalı (%d)" % o.adim_no())
	o.gec()
	dogrula(o.asama == o.Asama.SIRA_SENDE and o.adim_no() == 0 and o.adim_sayisi() == 5,
		"SIRA_SENDE sayılmamalı (%d/%d)" % [o.adim_no(), o.adim_sayisi()])


func test_adim_bilgisi_saldiri_ve_digerleri() -> void:
	for ad: String in ["YAGMUR", "HALKA", "MAVI_OK"]:
		var o := _yeni()
		if not _asamalar_tam(o):
			return
		o.basla(ad, ad != "HALKA")
		dogrula(o.adim_no() == 1 and o.adim_sayisi() == 2,
			"%s 1/2 ile başlamalı (%d/%d)" % [ad, o.adim_no(), o.adim_sayisi()])
		o.ilerle(o.ASGARI_KART, false)
		o.gec()
		dogrula(o.adim_no() == 2 and o.adim_sayisi() == 2,
			"%s gösterimde 2/2 olmalı (%d/%d)" % [ad, o.adim_no(), o.adim_sayisi()])

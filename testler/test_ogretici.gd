extends TestTemel

# Ogretici adım makinesi testleri (PLAN.md §56–57): TEMEL iki adımdır (CEVIR → PRATIK);
# saldırı öğreticileri OKUMA → GOSTERIM → DENEME; yetenek öğreticileri OKUMA → ISARET (YUK: OKUMA). SIRA_SENDE yoktur;
# TEMEL'de Geç yoktur, saldırılarda Geç tüm öğreticiyi atlar.

const BETIK := "res://scriptler/ogretici.gd"


func _yeni() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK).new()


func _asamalar_tam(o: Object) -> bool:
	var tam: bool = o != null and o.Asama.has("YOK") and o.Asama.has("OKUMA") and o.Asama.has("CEVIR") \
		and o.Asama.has("GOSTERIM") and o.Asama.has("DENEME") and o.Asama.has("PRATIK") \
		and not o.Asama.has("SIRA_SENDE") and not o.Asama.has("CIFT")
	dogrula(tam, "Ogretici.Asama YOK/OKUMA/CEVIR/GOSTERIM/DENEME/PRATIK içermeli, SIRA_SENDE/CIFT olmamalı")
	return tam


func test_asamalar_var() -> void:
	var o := _yeni()
	_asamalar_tam(o)


# TEMEL'in ilk adımı CEVIR: ilk istenen yön kalkanın mevcut yönünden farklı olmalı; sayım algılanan
# kaydırmaya bağlı (kalkan zaten o yöne bakarken de kaydırma sayılır), istenmeyen yön sessizce yok sayılır.
func test_cevir_algilanan_yon_ve_ilk_yon() -> void:
	var o := _yeni()
	if o == null:
		return
	if not o.Asama.has("CEVIR"):
		dogrula(false, "Ogretici.Asama CEVIR içermeli")
		return
	dogrula(o.basla("TEMEL", true, Yon.SAG), "TEMEL başlamalı")
	o.ilerle(o.OKUMA_SURESI, false)
	dogrula(o.asama == o.Asama.CEVIR, "TEMEL CEVIR ile başlamalı (%d)" % o.asama)
	dogrula(o.istenen_yon() != Yon.SAG,
		"ilk istenen yön kalkanın mevcut yönü (SAG) olmamalı, %d" % o.istenen_yon())
	var ilk: int = o.istenen_yon()
	var yanlis: int = Yon.HEPSI[(Yon.HEPSI.find(ilk) + 1) % 4]
	dogrula(o.deneme_yon(yanlis) == o.Deneme.YOK_SAYILDI and o.deneme_sayisi() == 0,
		"istenmeyen yön sessizce yok sayılmalı")
	while o.istenen_yon() != Yon.SAG and o.istenen_yon() != Yon.YOK:
		dogrula(o.deneme_yon(o.istenen_yon()) == o.Deneme.DOGRU, "istenen yön sayılmalı")
	dogrula(o.istenen_yon() == Yon.SAG, "dört yön içinde SAG da istenmeli")
	dogrula(o.deneme_yon(Yon.SAG) == o.Deneme.DOGRU and o.deneme_sayisi() == 4,
		"kalkan zaten SAG'a bakarken SAG'a kaydırma da sayılmalı")


func test_saldiri_okuma_gosterim_deneme() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(is_equal_approx(o.SALDIRI_OKUMA_SURESI, 2.2), "SALDIRI_OKUMA_SURESI 2,2 sn olmalı")
	dogrula(o.basla("YAGMUR"), "boştayken basla true dönmeli")
	dogrula(o.asama == o.Asama.OKUMA, "YAGMUR OKUMA ile başlamalı (%d)" % o.asama)
	o.ilerle(o.SALDIRI_OKUMA_SURESI - 0.1, false)
	dogrula(o.asama == o.Asama.OKUMA, "okuma süresi dolmadan OKUMA'da kalmalı (%d)" % o.asama)
	o.ilerle(0.15, false)
	dogrula(o.asama == o.Asama.GOSTERIM, "okuma süresi dolunca GOSTERIM'e geçmeli (%d)" % o.asama)
	dogrula(o.ilerle(0.1, true) == "" and o.asama == o.Asama.DENEME,
		"gosterim_bitti DENEME'ye geçirmeli (%d)" % o.asama)
	dogrula(o.ilerle(30.0, false) == "" and o.asama == o.Asama.DENEME,
		"DENEME süreyle bitmemeli, başarmadan ilerlenmez (%d)" % o.asama)
	dogrula(o.ilerle(0.1, true) == "YAGMUR", "DENEME bitince öğretilen ad dönmeli")
	dogrula(o.asama == o.Asama.YOK and not o.aktif(), "DENEME bitince doğrudan YOK olmalı (SIRA_SENDE yok)")
	dogrula(o.biten_al() == "YAGMUR" and o.biten_al() == "", "biten ad bir kez okunmalı")


func test_saldiri_gec_tum_ogreticiyi_atlar() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	o.ilerle(0.3, false)
	dogrula(not o.gec() and not o.gec_etkin(), "0,3 sn'de OKUMA'da Geç etkisiz olmalı")
	dogrula(o.asama == o.Asama.OKUMA, "etkisiz Geç aşamayı değiştirmemeli (%d)" % o.asama)
	o.ilerle(0.3, false)
	dogrula(o.gec_etkin() and o.gec(), "0,6 sn'de OKUMA'da Geç çalışmalı")
	dogrula(o.asama == o.Asama.YOK and not o.aktif(), "OKUMA'da Geç tüm öğreticiyi atlamalı (%d)" % o.asama)
	dogrula(o.biten_al() == "YAGMUR", "Geç ile biten ad okunmalı")
	o.basla("GIRDAP")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(o.asama == o.Asama.GOSTERIM and o.gec_etkin() and o.gec(), "GOSTERIM'de Geç hemen çalışmalı")
	dogrula(o.asama == o.Asama.YOK and o.biten_al() == "GIRDAP", "GOSTERIM'de Geç tüm öğreticiyi atlamalı")
	o.basla("KISKAC")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	o.ilerle(0.1, true)
	dogrula(o.asama == o.Asama.DENEME and o.gec_etkin() and o.gec(), "DENEME'de Geç hemen çalışmalı")
	dogrula(o.asama == o.Asama.YOK and o.biten_al() == "KISKAC", "DENEME'de Geç tüm öğreticiyi atlamalı")


func test_gosterim_bitis_yollari() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(o.ilerle(0.1, true) == "" and o.asama == o.Asama.DENEME, "gosterim_bitti DENEME'ye geçirmeli")
	var o2 := _yeni()
	o2.basla("GIRDAP")
	o2.ilerle(o2.SALDIRI_OKUMA_SURESI, false)
	var kare := 0
	while o2.asama == o2.Asama.GOSTERIM and kare < 200:
		o2.ilerle(0.1, false)
		kare += 1
	dogrula(o2.asama == o2.Asama.DENEME and kare >= 140, "AZAMI_GOSTERIM sonrası DENEME olmalı (%d kare)" % kare)


# TEMEL'i CEVIR adımına, okuma süresi dolmuş ve girdi açık hâlde getirir.
func _denemeye(o: Object) -> void:
	o.basla("TEMEL")
	o.ilerle(o.OKUMA_SURESI, false)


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
	dogrula(o.asama == o.Asama.CEVIR, "TEMEL CEVIR ile başlamalı (%d)" % o.asama)
	dogrula(not o.gec() and not o.gec_etkin(), "TEMEL CEVIR'de Geç olmamalı")
	dogrula(not o.girdi_acik(), "okuma süresi dolmadan girdi kapalı olmalı")
	o.ilerle(o.OKUMA_SURESI, false)
	dogrula(o.girdi_acik(), "okuma süresi dolunca girdi açılmalı")
	_denemeyi_bitir(o)
	dogrula(o.asama == o.Asama.PRATIK, "dört yön sonra PRATIK'e geçmeli (%d)" % o.asama)
	dogrula(not o.gec() and not o.gec_etkin(), "PRATIK'te Geç olmamalı")
	o.pratik_tamam()
	o.pratik_tamam()
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(o.asama == o.Asama.PRATIK, "iki blok ya da süre PRATIK'i bitirmemeli (%d)" % o.asama)
	o.pratik_tamam()
	dogrula(o.asama == o.Asama.PRATIK, "üçüncü blokta hemen bitmemeli, bekleme olmalı (%d)" % o.asama)
	o.ilerle(o.DENEME_BITIS - 0.01, false)
	dogrula(o.asama == o.Asama.PRATIK, "bitiş beklemesinde hâlâ PRATIK olmalı (%d)" % o.asama)
	o.ilerle(0.02, false)
	dogrula(o.asama == o.Asama.YOK and not o.aktif(), "TEMEL bitince YOK olmalı (%d)" % o.asama)
	dogrula(o.biten_al() == "TEMEL", "TEMEL bitince adı bir kez okunmalı")


# Zorunlu adımlar (PLAN.md §56–57): Geç ile atlanmaz, süreyle de bitmez.
func test_zorunlu_adimlar_gecilmez() -> void:
	var o := _yeni()
	_denemeye(o)
	o.ilerle(30.0, false)
	dogrula(not o.gec_etkin() and not o.gec() and o.asama == o.Asama.CEVIR, "CEVIR Geç/süreyle geçilmemeli")
	_denemeyi_bitir(o)
	o.ilerle(30.0, false)
	dogrula(not o.gec() and o.asama == o.Asama.PRATIK, "PRATIK Geç/süreyle geçilmemeli")
	o.pratik_kacti()
	o.ilerle(1.0, false)
	dogrula(o.asama == o.Asama.PRATIK and o.kacan == 1, "kaçan ok adımı bitirmemeli, sayılmalı")
	var k := _yeni()
	k.basla("KISKAC")
	k.ilerle(k.SALDIRI_OKUMA_SURESI, false)
	dogrula(k.asama == k.Asama.GOSTERIM, "Kıskaç okumadan sonra GOSTERIM olmalı (%d)" % k.asama)
	k.ilerle(0.1, true)
	dogrula(k.asama == k.Asama.DENEME and k.girdi_acik(), "Kıskaç gösteriminden sonra DENEME gelmeli (%d)" % k.asama)
	k.ilerle(30.0, false)
	dogrula(k.asama == k.Asama.DENEME, "Kıskaç DENEME süreyle bitmemeli (%d)" % k.asama)
	k.ilerle(0.1, true)
	dogrula(k.asama == k.Asama.YOK and k.biten_al() == "KISKAC", "Kıskaç DENEME bitince doğrudan bitmeli")


func test_deneme_istenen_sirayla() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	_denemeye(o)
	var ilk: int = o.istenen_yon()
	dogrula(ilk in Yon.HEPSI, "istenen yön geçerli olmalı")
	var yanlis: int = Yon.HEPSI[(Yon.HEPSI.find(ilk) + 1) % 4]
	dogrula(o.deneme_yon(yanlis) == o.Deneme.YOK_SAYILDI and o.deneme_sayisi() == 0,
		"yanlış yön sessizce yok sayılmalı")
	dogrula(o.deneme_yon(ilk) == o.Deneme.DOGRU and o.deneme_sayisi() == 1, "istenen yön sayılmalı")
	dogrula(o.istenen_yon() != ilk, "sıradaki istenen yön değişmeli")
	var gorulen := {ilk: true}
	for i in range(3):
		gorulen[o.istenen_yon()] = true
		o.deneme_yon(o.istenen_yon())
	dogrula(gorulen.size() == 4 and o.istenen_yon() == Yon.YOK, "dört farklı yön istenmeli")
	o.ilerle(o.DENEME_BITIS - 0.01, false)
	dogrula(o.asama == o.Asama.CEVIR, "bitiş beklemesinde hâlâ CEVIR olmalı (%d)" % o.asama)
	o.ilerle(0.02, false)
	dogrula(o.asama == o.Asama.PRATIK, "sonra PRATIK olmalı (%d)" % o.asama)


func test_girdi_ve_hiz() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 1.0), "boştayken girdi açık, hız 1")
	o.basla("TEMEL")
	dogrula(not o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "CEVIR okumasında girdi kapalı, hız 0")
	o.ilerle(o.OKUMA_SURESI, false)
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "CEVIR'de okuma bitince girdi açık, oyun durgun")
	_denemeyi_bitir(o)
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 0.0), "PRATIK'te girdi açık, oyun durgun")
	o.pratik_tamam()
	o.pratik_tamam()
	o.pratik_tamam()
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 1.0), "TEMEL bitince girdi açık, hız 1")
	var a := _yeni()
	a.basla("YAGMUR")
	dogrula(not a.girdi_acik() and is_equal_approx(a.hiz_carpani(), 0.0), "OKUMA'da girdi kapalı, hız 0")
	a.ilerle(a.SALDIRI_OKUMA_SURESI, false)
	dogrula(not a.girdi_acik() and is_equal_approx(a.hiz_carpani(), 0.0), "GOSTERIM'de girdi kapalı, hız 0")
	a.ilerle(0.1, true)
	dogrula(a.girdi_acik() and is_equal_approx(a.hiz_carpani(), 0.0), "DENEME'de girdi açık, oyun durgun")
	a.ilerle(0.1, true)
	dogrula(a.girdi_acik() and is_equal_approx(a.hiz_carpani(), 1.0), "DENEME bitince girdi açık, hız 1")


func test_ikinci_basla_ve_iptal() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.basla("YAGMUR"), "ilk basla true")
	dogrula(not o.basla("GIRDAP"), "aktifken ikinci basla false olmalı")
	dogrula(o.ad == "YAGMUR", "aktif ad değişmemeli")
	o.iptal()
	dogrula(not o.aktif() and o.ad == "" and o.istenen_yon() == Yon.YOK and o.girdi_acik() and is_equal_approx(o.hiz_carpani(), 1.0),
		"iptal her şeyi sıfırlamalı")
	dogrula(o.ilerle(1.0, true) == "", "iptalden sonra ilerle boş dönmeli")


# Yetenek öğreticisi (spec 2026-12-18 §6.6): KALKAN_DUGME OKUMA → ISARET; ISARET süreyle bitmez,
# isaret_tamam() ile biter.
func test_kalkan_dugme_adimlari() -> void:
	var o := _yeni()
	if not _asamalar_tam(o) or not o.Asama.has("ISARET"):
		dogrula(false, "Ogretici.Asama ISARET içermeli")
		return
	dogrula(o.basla("KALKAN_DUGME"), "KALKAN_DUGME başlamalı")
	dogrula(o.asama == o.Asama.OKUMA and o.adim_sayisi() == 2, "KALKAN_DUGME OKUMA ile, 2 adım (%d, %d)" % [o.asama, o.adim_sayisi()])
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(o.asama == o.Asama.ISARET, "okuma süresi dolunca ISARET olmalı (%d)" % o.asama)
	dogrula(o.ilerle(60.0, true) == "" and o.asama == o.Asama.ISARET, "ISARET süreyle ya da gösterimle bitmemeli")
	o.isaret_tamam()
	dogrula(not o.aktif() and o.biten_al() == "KALKAN_DUGME", "isaret_tamam öğreticiyi bitirmeli, biten KALKAN_DUGME")
	dogrula(not o.gecildi, "isaret_tamam ile biten öğretici geçilmiş sayılmamalı")
	o.basla("ULTI")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(o.asama == o.Asama.ISARET, "ULTI de OKUMA sonrası ISARET olmalı (%d)" % o.asama)


func test_yuk_tek_adim() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.basla("YUK"), "YUK başlamalı")
	dogrula(o.asama == o.Asama.OKUMA and o.adim_sayisi() == 1, "YUK yalnız OKUMA olmalı (%d, %d)" % [o.asama, o.adim_sayisi()])
	dogrula(o.ilerle(o.SALDIRI_OKUMA_SURESI, false) == "YUK" and not o.aktif(), "YUK okuma süresi dolunca bitmeli")
	dogrula(o.biten_al() == "YUK", "biten ad YUK okunmalı")


# ISARET'te kaydırma girdisi kapalı; yalnız istenen düğme açık. Öğretici yokken iki düğme de açık.
func test_isarette_girdi() -> void:
	var o := _yeni()
	if not _asamalar_tam(o) or not o.has_method("dugme_girdisi_acik"):
		dogrula(false, "Ogretici.dugme_girdisi_acik() olmalı")
		return
	dogrula(o.dugme_girdisi_acik("kalkan") and o.dugme_girdisi_acik("ulti"), "öğretici yokken iki düğme de açık olmalı")
	o.basla("KALKAN_DUGME")
	dogrula(not o.dugme_girdisi_acik("kalkan"), "OKUMA'da kalkan düğmesi kapalı olmalı")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(not o.girdi_acik(), "ISARET'te kaydırma girdisi kapalı olmalı")
	dogrula(o.dugme_girdisi_acik("kalkan"), "ISARET'te kalkan düğmesi açık olmalı")
	dogrula(not o.dugme_girdisi_acik("ulti"), "KALKAN_DUGME ISARET'inde ulti düğmesi kapalı olmalı")
	dogrula(is_equal_approx(o.hiz_carpani(), 0.0), "ISARET'te oyun durgun olmalı")
	var a := _yeni()
	a.basla("YAGMUR")
	a.ilerle(a.SALDIRI_OKUMA_SURESI, false)
	a.ilerle(0.1, true)
	dogrula(a.asama == a.Asama.DENEME and not a.dugme_girdisi_acik("kalkan") and not a.dugme_girdisi_acik("ulti"),
		"saldırı öğreticisinde düğmeler kapalı olmalı")


func test_gec_isaretler() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("KALKAN_DUGME")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	dogrula(o.gec_etkin() and o.gec(), "ISARET'te Geç çalışmalı")
	dogrula(o.gecildi and not o.aktif() and o.biten_al() == "KALKAN_DUGME", "Geç gecildi'yi true yapmalı, öğretici bitmeli")
	o.basla("YAGMUR")
	dogrula(not o.gecildi, "basla gecildi'yi sıfırlamalı")
	o.ilerle(o.ASGARI_KART, false)
	dogrula(o.gec() and o.gecildi, "saldırı öğreticisinde de Geç gecildi'yi true yapmalı")


func test_saldiri_iptal_serbeste_doner() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var akis := SaldiriAkisi.new(rng)
	var ayna := CifteKalkan.new()
	akis.ayna_bagla(ayna)
	akis.saldiri_kur(Saldirilar.bul("KISKAC"), 15.0)
	dogrula(akis.asama == SaldiriAkisi.Asama.KART and akis.aktif_ad == "KISKAC" and ayna.hak_var,
		"Kıskaç kurulunca KART ve ayna hakkı olmalı")
	akis.saldiri_iptal(15.0)
	dogrula(akis.asama == SaldiriAkisi.Asama.SERBEST, "saldiri_iptal sonrası SERBEST olmalı (%d)" % akis.asama)
	dogrula(akis.aktif_ad == "", "saldiri_iptal aktif_ad'ı temizlemeli")
	dogrula(not ayna.hak_var, "saldiri_iptal kullanılmamış Kıskaç ayna hakkını silmeli")


func test_adim_bilgisi_temel() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	dogrula(o.adim_no() == 0 and o.adim_sayisi() == 0 and o.deneme_sayisi() == 0,
		"boştayken adım bilgisi 0 olmalı")
	_denemeye(o)
	dogrula(o.adim_no() == 1 and o.adim_sayisi() == 2, "TEMEL 1/2 ile başlamalı (%d/%d)" % [o.adim_no(), o.adim_sayisi()])
	o.deneme_yon(o.istenen_yon())
	o.deneme_yon(o.istenen_yon())
	dogrula(o.deneme_sayisi() == 2, "iki doğru yön sonrası deneme_sayisi 2 olmalı, %d" % o.deneme_sayisi())
	_denemeyi_bitir(o)
	dogrula(o.adim_no() == 2 and o.adim_sayisi() == 2, "PRATIK 2/2 olmalı (%d/%d)" % [o.adim_no(), o.adim_sayisi()])
	dogrula(o.pratik_sayisi() == 0, "PRATIK başında blok sayısı 0 olmalı")
	o.pratik_tamam()
	dogrula(o.pratik_sayisi() == 1, "ilk blokta pratik sayısı 1 olmalı, %d" % o.pratik_sayisi())
	o.pratik_tamam()
	o.pratik_tamam()
	dogrula(o.pratik_sayisi() == 3, "üç blokta pratik sayısı 3 olmalı, %d" % o.pratik_sayisi())
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(not o.aktif() and o.adim_no() == 0 and o.adim_sayisi() == 0, "TEMEL bitince adım bilgisi sıfırlanmalı")


func test_adim_bilgisi_saldiri_ve_digerleri() -> void:
	for ad: String in ["YAGMUR", "KISKAC", "MAVI_OK"]:
		var o := _yeni()
		if not _asamalar_tam(o):
			return
		o.basla(ad)
		dogrula(o.adim_no() == 1 and o.adim_sayisi() == 3,
			"%s 1/3 ile başlamalı (%d/%d)" % [ad, o.adim_no(), o.adim_sayisi()])
		o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
		dogrula(o.adim_no() == 2 and o.adim_sayisi() == 3,
			"%s gösterimde 2/3 olmalı (%d/%d)" % [ad, o.adim_no(), o.adim_sayisi()])
		o.ilerle(0.1, true)
		dogrula(o.adim_no() == 3 and o.adim_sayisi() == 3,
			"%s denemede 3/3 olmalı (%d/%d)" % [ad, o.adim_no(), o.adim_sayisi()])


func test_ilerleme_orani_ve_kart_sabitleri() -> void:
	var o := _yeni()
	if not _asamalar_tam(o):
		return
	o.basla("YAGMUR")
	dogrula(is_equal_approx(o.ilerleme(), 0.0), "OKUMA başında ilerleme 0 olmalı")
	o.ilerle(o.SALDIRI_OKUMA_SURESI * 0.5, false)
	dogrula(is_equal_approx(o.ilerleme(), 1.0 / 6.0), "OKUMA yarısında ilerleme 1/6 olmalı, %.3f" % o.ilerleme())
	o.ilerle(o.SALDIRI_OKUMA_SURESI * 0.5 + 0.01, false)
	dogrula(is_equal_approx(o.ilerleme(0.5), 0.5), "GOSTERIM yarısında ilerleme 0,5 olmalı, %.3f" % o.ilerleme(0.5))
	o.ilerle(0.1, true)
	dogrula(is_equal_approx(o.ilerleme(0.5), 5.0 / 6.0), "DENEME yarısında ilerleme 5/6 olmalı, %.3f" % o.ilerleme(0.5))
	var hud_betik: Script = load("res://arayuz/hud.gd")
	dogrula(is_equal_approx(hud_betik.TANITIM_AZAMI_EN, 0.62), "TANITIM_AZAMI_EN 0,62 olmalı")
	dogrula(is_equal_approx(hud_betik.TANITIM_BASLIK_YAZI, 0.046), "TANITIM_BASLIK_YAZI 0,046 olmalı")
	dogrula(is_equal_approx(hud_betik.KART_ZEMIN_PAYI, 0.02), "KART_ZEMIN_PAYI 0,02 olmalı")

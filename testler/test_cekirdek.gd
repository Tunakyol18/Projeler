extends TestTemel

# Çekirdek, Kalkan ve Ok skinleri, Mavi Ok fiyatlandırması, kalıcı envanter ve 3 sekmeli Skinler ekranı.

const CEKIRDEK_YOL := "res://scriptler/cekirdek_cizim.gd"
const KALKAN_CIZIM_YOL := "res://scriptler/kalkan_cizim.gd"
const OK_CIZIM_YOL := "res://scriptler/ok_cizim.gd"
const SKINLER_EKRANI_YOL := "res://arayuz/skinler_ekrani.gd"
const TEST_KAYIT_YOLU := "user://test_skin_ayarlar.cfg"


func _sil_kayit() -> void:
	if FileAccess.file_exists(TEST_KAYIT_YOLU):
		DirAccess.remove_absolute(TEST_KAYIT_YOLU)


func test_skin_listesi_ve_gecerlilik() -> void:
	if not ResourceLoader.exists(CEKIRDEK_YOL):
		dogrula(false, "Script bulunamadı: " + CEKIRDEK_YOL)
		return
	var c: Script = load(CEKIRDEK_YOL)
	var beklenen: Array[String] = ["kristal", "inci", "kalp", "alev", "reaktor", "prizma", "nova", "hilal", "gozcu", "karadelik", "ruh"]
	dogrula(c.VARSAYILAN == "kristal", "CekirdekCizim.VARSAYILAN 'kristal' olmalı: %s" % c.VARSAYILAN)
	dogrula(c.SIRA == beklenen, "CekirdekCizim.SIRA 11 skini içermeli: %s" % [c.SIRA])
	for ad: String in beklenen:
		dogrula(c.gecerli_mi(ad), "%s geçerli skin olmalı" % ad)
		dogrula(c.ceviri_anahtari(ad) == "SKIN_" + ad.to_upper(), "%s çeviri anahtarı hatalı" % ad)
	dogrula(not c.gecerli_mi("ejderha"), "bilinmeyen skin geçersiz olmalı")


func test_kalkan_ve_ok_listeleri_ve_fiyatlari() -> void:
	if not ResourceLoader.exists(KALKAN_CIZIM_YOL) or not ResourceLoader.exists(OK_CIZIM_YOL):
		dogrula(false, "KalkanCizim veya OkCizim bulunamadı")
		return
	var kc: Script = load(KALKAN_CIZIM_YOL)
	var oc: Script = load(OK_CIZIM_YOL)
	var cc: Script = load(CEKIRDEK_YOL)
	dogrula(kc.SIRA.size() == 13 and kc.SIRA[0] == "kalp" and kc.SIRA[11] == "patron" and kc.SIRA[12] == "katana",
		"13 kalkan skini olmalı (son ikisi görev ödülü 'patron', 'katana') ve ilki 'kalp': %s" % [kc.SIRA])
	dogrula(oc.SIRA.size() == 14 and oc.SIRA[0] == "kalp", "14 ok skini olmalı ve ilki 'kalp': %s" % [oc.SIRA])
	for nem: String in ["su", "sonik", "glitch", "karadelik", "gunes", "diken"]:
		dogrula(oc.gecerli_mi(nem), "zıt ok '%s' tanımlı olmalı" % nem)
		dogrula(oc.fiyat(nem) > 0, "zıt ok '%s' mavi ok fiyatına sahip olmalı" % nem)
	dogrula(cc.fiyat("kristal") == 0 and kc.fiyat("kalp") == 0 and oc.fiyat("kalp") == 0,
		"başlangıç skinleri (çekirdek kristal, kalkan/ok kalp) 0 fiyatlı (ücretsiz) olmalı")
	dogrula(cc.fiyat("kalp") == 15, "kalp çekirdeği 15 mavi ok olmalı, %d" % cc.fiyat("kalp"))
	for ad: String in cc.SIRA:
		if ad != "kristal":
			dogrula(cc.fiyat(ad) > 0, "çekirdek '%s' ücretli olmalı" % ad)
	for ad: String in kc.SIRA:
		if ad != "kalp" and not kc.gorev_skini_mi(ad):  # Görev ödülü deriler satılmaz (PLAN.md §41).
			dogrula(kc.fiyat(ad) > 0, "kalkan '%s' ücretli olmalı" % ad)
	dogrula(kc.gorev_skini_mi("patron") and kc.fiyat("patron") < 0, "patron kalkanı satılmamalı (görev ödülü)")
	for ad: String in oc.SIRA:
		if ad != "kalp":
			dogrula(oc.fiyat(ad) > 0, "ok '%s' ücretli olmalı" % ad)


# Başlangıç rafı (PLAN.md §44): 5'lik yeni skinler ucuz fiyat merdiveninin başında.
func test_baslangic_rafi_fiyatlari_ve_yeni_skinler() -> void:
	var cc: Script = load(CEKIRDEK_YOL)
	var kc: Script = load(KALKAN_CIZIM_YOL)
	var oc: Script = load(OK_CIZIM_YOL)
	dogrula(cc.gecerli_mi("inci") and cc.SIRA[1] == "inci", "inci varsayılanın hemen ardında olmalı: %s" % [cc.SIRA])
	dogrula(kc.gecerli_mi("tel") and kc.SIRA[1] == "tel", "tel varsayılanın hemen ardında olmalı: %s" % [kc.SIRA])
	dogrula(oc.gecerli_mi("igne") and oc.SIRA[1] == "igne", "iğne varsayılanın hemen ardında olmalı: %s" % [oc.SIRA])
	dogrula(cc.fiyat("inci") == 5, "inci 5 mavi ok olmalı, %d" % cc.fiyat("inci"))
	dogrula(kc.fiyat("tel") == 5, "tel 5 mavi ok olmalı, %d" % kc.fiyat("tel"))
	dogrula(oc.fiyat("igne") == 5, "iğne 5 mavi ok olmalı, %d" % oc.fiyat("igne"))
	dogrula(oc.fiyat("alev") == 10 and oc.fiyat("kristal") == 12,
		"ok alev 10, kristal 12 olmalı: %d, %d" % [oc.fiyat("alev"), oc.fiyat("kristal")])
	dogrula(kc.fiyat("alev") == 12, "kalkan alev 12 olmalı, %d" % kc.fiyat("alev"))
	dogrula(cc.fiyat("kalp") == 15, "çekirdek kalp 15 olmalı, %d" % cc.fiyat("kalp"))
	dogrula(CekirdekCizim.ceviri_anahtari("inci") == "SKIN_INCI"
		and KalkanCizim.ceviri_anahtari("tel") == "KALKAN_TEL"
		and OkCizim.ceviri_anahtari("igne") == "OK_IGNE", "yeni skin çeviri anahtarları kalıba uymalı")
	dogrula(tr("SKIN_INCI") != "SKIN_INCI" and tr("KALKAN_TEL") != "KALKAN_TEL" and tr("OK_IGNE") != "OK_IGNE",
		"yeni skin adlarının çevirisi olmalı")
	dogrula(cc.fiyat("prizma") == 50 and cc.fiyat("gozcu") == 70 and cc.fiyat("karadelik") == 85,
		"prizma 50, gozcu 70, karadelik 85 olmalı: %d, %d, %d" % [cc.fiyat("prizma"), cc.fiyat("gozcu"), cc.fiyat("karadelik")])
	dogrula(tr("SKIN_PRIZMA") != "SKIN_PRIZMA" and tr("SKIN_GOZCU") != "SKIN_GOZCU" and tr("SKIN_KARADELIK") != "SKIN_KARADELIK",
		"prizma, gozcu ve karadelik çevirileri olmalı")
	dogrula(kc.fiyat("sarmasik") == 35 and kc.fiyat("simsek") == 55 and kc.fiyat("kanat") == 65,
		"sarmasik 35, simsek 55, kanat 65 olmalı: %d, %d, %d" % [kc.fiyat("sarmasik"), kc.fiyat("simsek"), kc.fiyat("kanat")])
	dogrula(tr("KALKAN_SARMASIK") != "KALKAN_SARMASIK" and tr("KALKAN_SIMSEK") != "KALKAN_SIMSEK" and tr("KALKAN_KANAT") != "KALKAN_KANAT",
		"sarmasik, simsek ve kanat kalkan çevirileri olmalı")
	dogrula(cc.fiyat("ruh") == 150 and kc.fiyat("ruh") == 120 and oc.fiyat("mizrak") == 100,
		"ruh çekirdeği 150, ruh kalkanı 120, mızrak oku 100 olmalı: %d, %d, %d" % [cc.fiyat("ruh"), kc.fiyat("ruh"), oc.fiyat("mizrak")])
	dogrula(tr("SKIN_RUH") != "SKIN_RUH" and tr("KALKAN_RUH") != "KALKAN_RUH" and tr("OK_MIZRAK") != "OK_MIZRAK",
		"ruh çekirdeği, ruh kalkanı ve mızrak oku çevirileri olmalı")


# Eski kayıtta yeni skinler kilitli; satın alınınca açılıp takılır.
func test_yeni_skinler_eski_kayitta_kilitli() -> void:
	_sil_kayit()
	var k = ornek_olustur("res://autoload/kayit.gd")
	if k == null:
		return
	k.dosya_yolu = TEST_KAYIT_YOLU
	dogrula(not k.skin_acik("cekirdek", "inci"), "inci eski kayıtta kilitli olmalı")
	dogrula(not k.skin_acik("kalkan", "tel"), "tel eski kayıtta kilitli olmalı")
	dogrula(not k.skin_acik("ok", "igne"), "iğne eski kayıtta kilitli olmalı")
	k.mavi_ok = 15
	dogrula(k.skin_satin_al("cekirdek", "inci", 5), "inci 5 okla alınabilmeli")
	dogrula(k.skin_satin_al("kalkan", "tel", 5), "tel 5 okla alınabilmeli")
	dogrula(k.skin_satin_al("ok", "igne", 5), "iğne 5 okla alınabilmeli")
	dogrula(k.mavi_ok == 0, "üç alım 15 ok harcamalı, %d" % k.mavi_ok)
	dogrula(k.skin == "inci" and k.kalkan_skin == "tel" and k.ok_skin == "igne",
		"yeni skinler alınınca takılmalı: %s, %s, %s" % [k.skin, k.kalkan_skin, k.ok_skin])
	k.free()
	_sil_kayit()


func test_yumusak_kalp_simetrik_ve_ucgenlenebilir() -> void:
	if not ResourceLoader.exists(CEKIRDEK_YOL):
		dogrula(false, "Script bulunamadı: " + CEKIRDEK_YOL)
		return
	var c: Script = load(CEKIRDEK_YOL)
	var merkez := Vector2(200.0, 200.0)
	var r: float = 40.0
	var pts: PackedVector2Array = c.kalp_noktalari(merkez, r)
	dogrula(pts.size() >= 48, "yumuşak kalp en az 48 noktadan oluşmalı, %d" % pts.size())
	dogrula(not Geometry2D.triangulate_polygon(pts).is_empty(), "yumuşak kalp üçgenlenebilmeli")
	var yarimlar: Array = Kaybetme.kalbi_yar(pts, merkez, r)
	dogrula(yarimlar.size() == 2, "kalbi_yar iki yarım döndürmeli")
	dogrula(not Geometry2D.triangulate_polygon(yarimlar[0]).is_empty(), "yumuşak kalp sol yarım üçgenlenebilmeli")
	dogrula(not Geometry2D.triangulate_polygon(yarimlar[1]).is_empty(), "yumuşak kalp sağ yarım üçgenlenebilmeli")


# Üçgenlenemeyen çokgen her karede hata basar ve çizilmez (webde Skinler takılıyordu).
func test_hilal_ve_yildiz_cokgenleri_ucgenlenebilir() -> void:
	if not ResourceLoader.exists(CEKIRDEK_YOL):
		dogrula(false, "Script bulunamadı: " + CEKIRDEK_YOL)
		return
	var c: Script = load(CEKIRDEK_YOL)
	for r: float in [8.0, 30.0, 90.0]:
		for k in 40:
			var aci: float = -0.35 + sin(float(k) * 0.3) * 0.08
			dogrula(not Geometry2D.triangulate_polygon(c._hilal_cokgeni(Vector2(50, 50), r, aci)).is_empty(),
				"hilal üçgenlenebilmeli (r=%s, açı=%s)" % [r, aci])
			dogrula(not Geometry2D.triangulate_polygon(c._yildiz_cokgeni(Vector2(50, 50), r * 1.18, r * 0.28, aci)).is_empty(),
				"nova yıldızı üçgenlenebilmeli (r=%s)" % r)


func test_nabiz_kademeye_gore_hizlanir() -> void:
	if not ResourceLoader.exists(CEKIRDEK_YOL):
		dogrula(false, "Script bulunamadı: " + CEKIRDEK_YOL)
		return
	var c: Script = load(CEKIRDEK_YOL)
	dogrula(c.nabiz_hizi(1) < c.nabiz_hizi(2) and c.nabiz_hizi(2) < c.nabiz_hizi(3) and c.nabiz_hizi(3) < c.nabiz_hizi(4),
		"nabız hızı kademeyle artmalı")
	for k in [1, 2, 3, 4]:
		for i in 20:
			var n: float = c.nabiz(float(i) * 0.08, k)
			dogrula(n >= 0.0 and n <= 1.75, "nabız 0..1.75 aralığında olmalı, %.3f" % n)


func test_kayit_skin_envanteri_ve_mavi_okla_satin_alma() -> void:
	_sil_kayit()
	var k = ornek_olustur("res://autoload/kayit.gd")
	if k == null:
		return
	k.dosya_yolu = TEST_KAYIT_YOLU
	if not k.has_method("skin_satin_al") or not ("kalkan_skin" in k) or not ("ok_skin" in k):
		dogrula(false, "Kayit.skin_satin_al / kalkan_skin / ok_skin eksik")
		k.free()
		return
	# Başlangıçta çekirdek 'kristal', kalkan ve ok 'kalp' açık ve seçili.
	dogrula(k.skin == "kristal" and k.kalkan_skin == "kalp" and k.ok_skin == "kalp",
		"başlangıçta çekirdek 'kristal', kalkan/ok 'kalp' olmalı (%s, %s, %s)" % [k.skin, k.kalkan_skin, k.ok_skin])
	dogrula(k.skin_acik("cekirdek", "kristal") and k.skin_acik("kalkan", "kalp") and k.skin_acik("ok", "kalp"),
		"başlangıç skinleri açık olmalı")
	dogrula(not k.skin_acik("cekirdek", "kalp") and not k.skin_acik("kalkan", "alev") and not k.skin_acik("ok", "su"),
		"ücretli skinler başlangıçta kilitli olmalı")

	# Kilitli skin doğrudan seçilemez.
	k.skin_sec("kalp")
	k.kalkan_skin_sec("alev")
	k.ok_skin_sec("su")
	dogrula(k.skin == "kristal" and k.kalkan_skin == "kalp" and k.ok_skin == "kalp",
		"kilitli skinler satın alınmadan seçilememeli")

	# Yetersiz mavi okla satın alma başarısız olmalı, bakiye düşmemeli.
	k.mavi_ok = 3
	dogrula(not k.skin_satin_al("cekirdek", "kalp", 5), "3 okla 5 okluk kalp çekirdeği alınamamalı")
	dogrula(k.mavi_ok == 3 and not k.skin_acik("cekirdek", "kalp"), "başarısız alım bakiye harcamamalı")

	# Yeterli mavi okla satın alma: düşer, açılır, otomatik takılır ve kaydedilir.
	k.mavi_ok = 14
	dogrula(k.skin_satin_al("cekirdek", "kalp", 5), "5 okla kalp çekirdeği alınabilmeli")
	dogrula(k.mavi_ok == 9 and k.skin_acik("cekirdek", "kalp") and k.skin == "kalp",
		"alım sonrası bakiye=9, kalp açık ve seçili olmalı")
	dogrula(k.skin_satin_al("kalkan", "alev", 4), "4 okla alev kalkanı alınabilmeli")
	dogrula(k.skin_satin_al("ok", "su", 4), "4 okla su oku alınabilmeli")
	dogrula(k.mavi_ok == 1 and k.kalkan_skin == "alev" and k.ok_skin == "su",
		"3 alım sonrası bakiye=1 ve kalkan/ok takılı olmalı")
	k.free()

	# Diskten geri yüklemede envanter ve seçimler korunmalı.
	var yeni = ornek_olustur("res://autoload/kayit.gd")
	yeni.dosya_yolu = TEST_KAYIT_YOLU
	yeni.yukle()
	dogrula(yeni.mavi_ok == 1, "kalan mavi ok 1 okunmalı, %d" % yeni.mavi_ok)
	dogrula(yeni.skin == "kalp" and yeni.kalkan_skin == "alev" and yeni.ok_skin == "su",
		"seçili skinler diskten okunmalı (%s, %s, %s)" % [yeni.skin, yeni.kalkan_skin, yeni.ok_skin])
	dogrula(yeni.skin_acik("cekirdek", "kalp") and yeni.skin_acik("cekirdek", "kristal") and yeni.skin_acik("kalkan", "alev") and yeni.skin_acik("ok", "su"),
		"açılan skinler kalıcı olmalı")
	yeni.free()

	# Kilitli bir skin dosyaya elle yazılmışsa yüklemede kategori varsayılanına düşmeli.
	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "skin", "nova")
	dosya.set_value("ayarlar", "kalkan_skin", "hilal")
	dosya.set_value("ayarlar", "ok_skin", "karadelik")
	dosya.save(TEST_KAYIT_YOLU)
	var bozuk = ornek_olustur("res://autoload/kayit.gd")
	bozuk.dosya_yolu = TEST_KAYIT_YOLU
	bozuk.yukle()
	dogrula(bozuk.skin == "kristal" and bozuk.kalkan_skin == "kalp" and bozuk.ok_skin == "kalp",
		"açılmamış skin kaydı güvenli biçimde varsayılana dönmeli (%s, %s, %s)" % [bozuk.skin, bozuk.kalkan_skin, bozuk.ok_skin])
	bozuk.free()
	_sil_kayit()


func test_skinler_ekrani_uc_sekme_ve_basili_tutarak_satin_alma() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL) or not Kayit.has_method("skin_satin_al"):
		dogrula(false, "SkinlerEkrani veya Kayit.skin_satin_al eksik")
		return
	var d := _skin_durumu_kaydet()
	_skin_durumu_sifirla(80)

	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	if not ekran.has_method("sekme_sec"):
		dogrula(false, "SkinlerEkrani.sekme_sec() yok")
		ekran.free()
		return

	var degisti := [""]
	var geri := [false]
	ekran.skin_degisti.connect(func(ad: String): degisti[0] = ad)
	ekran.geri_istendi.connect(func(): geri[0] = true)

	# 1. Çekirdek: kısa dokunuş harcamaz; basılı tutma 'alev'i (35 ok) alıp takar.
	ekran.dokunus_basladi("alev")
	ekran.dokunus_bitti()
	dogrula(Kayit.mavi_ok == 80 and Kayit.skin == "kristal",
		"kısa dokunuş mavi ok harcamamalı (mavi=%d, skin=%s)" % [Kayit.mavi_ok, Kayit.skin])
	ekran.dokunus_basladi("alev")
	_tut(ekran, ekran.SATIN_ALMA_TUTMA + 0.02)
	dogrula(Kayit.mavi_ok == 45 and Kayit.skin == "alev" and degisti[0] == "alev",
		"tutma alev çekirdeğini (35 ok) açıp takmalı (mavi=%d, skin=%s)" % [Kayit.mavi_ok, Kayit.skin])

	# 2. Ok sekmesi: 12 ok kartı; 'su' (30 ok) tutarak alınır.
	ekran.sekme_sec("ok")
	dogrula(ekran.kart_butonu("su") != null and ekran.kart_butonu("karadelik") != null and ekran.kart_butonu("kalp") != null,
		"Ok sekmesinde 12 ok kartı (klasik + 6 zıt + 5 tematik) olmalı")
	ekran.dokunus_basladi("su")
	_tut(ekran, ekran.SATIN_ALMA_TUTMA + 0.02)
	dogrula(Kayit.mavi_ok == 15 and Kayit.ok_skin == "su",
		"su oku (30 ok) açılıp takılmalı (mavi=%d, ok_skin=%s)" % [Kayit.mavi_ok, Kayit.ok_skin])

	# 3. Kalkan sekmesi: kalan 15 okla 'hilal' (50 ok) alınamaz ('alev' 12'ye ucuzladı; PLAN.md §44).
	ekran.sekme_sec("kalkan")
	ekran.dokunus_basladi("hilal")
	_tut(ekran, 2.0)
	ekran.dokunus_bitti()
	dogrula(Kayit.mavi_ok == 15 and Kayit.kalkan_skin == "kalp",
		"yetersiz mavi okla kalkan satın alınamamalı")

	ekran.geri_butonu.pressed.emit()
	dogrula(geri[0], "geri butonuna basınca geri_istendi yayılmalı")

	_skin_durumu_geri_yukle(d)
	ekran.free()


func _skin_durumu_kaydet() -> Dictionary:
	return {"skin": Kayit.skin, "kalkan": Kayit.kalkan_skin, "ok": Kayit.ok_skin, "mavi": Kayit.mavi_ok,
		"ac": Kayit.acik_skinler.duplicate(), "ak": Kayit.acik_kalkanlar.duplicate(), "ao": Kayit.acik_oklar.duplicate()}


func _skin_durumu_sifirla(mavi: int) -> void:
	Kayit.skin = "kristal"
	Kayit.kalkan_skin = "kalp"
	Kayit.ok_skin = "kalp"
	Kayit.acik_skinler = ["kristal"]
	Kayit.acik_kalkanlar = ["kalp"]
	Kayit.acik_oklar = ["kalp"]
	Kayit.mavi_ok = mavi


func _skin_durumu_geri_yukle(d: Dictionary) -> void:
	Kayit.skin = d["skin"]
	Kayit.kalkan_skin = d["kalkan"]
	Kayit.ok_skin = d["ok"]
	Kayit.mavi_ok = d["mavi"]
	Kayit.acik_skinler = d["ac"]
	Kayit.acik_kalkanlar = d["ak"]
	Kayit.acik_oklar = d["ao"]
	Kayit.kaydet()


# Kare süresi sınırının altında küçük adımlarla ilerletir (gerçek _process gibi).
func _tut(ekran: Control, sure: float) -> void:
	var kalan: float = sure
	while kalan > 0.0:
		var adim: float = minf(kalan, 0.04)
		ekran.tutma_ilerle(adim)
		kalan -= adim


func _ok_ekrani(mavi: int) -> Control:
	_skin_durumu_sifirla(mavi)
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("ok")
	return ekran


# Ardışık kısa dokunuşlar asla satın almaz.
func test_hizli_dokunuslar_satin_almaz() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(100)
	for i in 5:
		ekran.dokunus_basladi("su")
		ekran.dokunus_bitti()
	dogrula(Kayit.mavi_ok == 100 and not Kayit.skin_acik("ok", "su"),
		"5 kısa dokunuş satın almamalı (mavi=%d)" % Kayit.mavi_ok)
	ekran.free()
	_skin_durumu_geri_yukle(d)


func test_basili_tutma_satin_alir() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(100)
	ekran.dokunus_basladi("su")
	_tut(ekran, 0.5)
	dogrula(absf(ekran.tutma_orani("su") - 0.625) < 0.001 and not Kayit.skin_acik("ok", "su"),
		"0.5 sn sonra oran 0.625 ve alınmamış olmalı (%f)" % ekran.tutma_orani("su"))
	_tut(ekran, 0.35)
	dogrula(Kayit.skin_acik("ok", "su") and Kayit.mavi_ok == 100 - OkCizim.fiyat("su") and Kayit.ok_skin == "su",
		"tutma dolunca alınıp takılmalı (mavi=%d, ok=%s)" % [Kayit.mavi_ok, Kayit.ok_skin])
	var bakiye: int = Kayit.mavi_ok
	ekran.dokunus_bitti()
	dogrula(Kayit.mavi_ok == bakiye, "satın almadan sonra bırakmak ek bir şey yapmamalı")
	ekran.free()
	_skin_durumu_geri_yukle(d)


func test_kaydirma_tutmayi_iptal_eder() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(100)
	ekran.dokunus_basladi("su")
	_tut(ekran, 0.6)
	ekran.dokunus_iptal()
	_tut(ekran, 1.0)
	dogrula(not Kayit.skin_acik("ok", "su") and Kayit.mavi_ok == 100, "iptal edilen tutma satın almamalı")
	dogrula(ekran.tutma_orani("su") < 0.001, "iptalden sonra kaplama geri çekilmeli (%f)" % ekran.tutma_orani("su"))
	ekran.free()
	_skin_durumu_geri_yukle(d)


func test_yetersiz_bakiye_tutma_baslamaz() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(1)
	ekran.dokunus_basladi("su")
	_tut(ekran, 2.0)
	dogrula(not Kayit.skin_acik("ok", "su") and Kayit.mavi_ok == 1 and ekran.tutma_orani("su") == 0.0,
		"yetersiz bakiyede tutma başlamamalı (mavi=%d, oran=%f)" % [Kayit.mavi_ok, ekran.tutma_orani("su")])
	ekran.free()
	_skin_durumu_geri_yukle(d)


func test_cekirdek_kisa_dokunus_onizler() -> void:
	var d := _skin_durumu_kaydet()
	_skin_durumu_sifirla(0)
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("cekirdek")
	ekran.dokunus_basladi("nova")
	dogrula(ekran._demo_t < 0.0, "tutma sırasında demo başlamamalı")
	ekran.dokunus_bitti()
	dogrula(ekran._demo_ad == "nova" and ekran._demo_t == 0.0, "kısa dokunuş demoyu başlatmalı")
	ekran.free()
	_skin_durumu_geri_yukle(d)


func test_skinler_onizle_butonu_yok_dokunma_hedefi_var() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	var ozellikler: Array[String] = []
	for o in ekran.get_property_list():
		ozellikler.append(String(o["name"]))
	dogrula(not ("onizle_butonu" in ozellikler), "Skinler'de onizle_butonu kalmamalı")
	dogrula("DOKUNMA_HEDEFI" in ekran.get_script().get_script_constant_map(), "DOKUNMA_HEDEFI sabiti olmalı")
	ekran.free()


func test_su_oku_acik_mavi_gelir_siradaki_olunca_kademe_rengine_doner() -> void:
	var ok := Ok.new()
	ok.skin = "su"
	ok.siradaki_mi = false
	dogrula(ok.renk_anahtari() == "su_ok", "Su Oku sıradaki değilken 'su_ok' (açık mavi) olmalı, '%s'" % ok.renk_anahtari())
	ok.siradaki_mi = true
	ok.hiz_kademesi = 1
	dogrula(ok.renk_anahtari() == "siradaki_ok_1", "Su Oku sıradaki olunca kademe rengine dönmeli, '%s'" % ok.renk_anahtari())
	ok.hiz_kademesi = 3
	dogrula(ok.renk_anahtari() == "siradaki_ok_3", "3. kademede siradaki_ok_3 olmalı, '%s'" % ok.renk_anahtari())
	ok.free()


# Tek karelik takılma (delta 2 sn) kısa dokunuşu satın almaya çevirmemeli.
func test_tek_kare_takilmasi_satin_almaz() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(100)
	ekran.dokunus_basladi("su")
	ekran.tutma_ilerle(2.0)
	dogrula(not Kayit.skin_acik("ok", "su") and Kayit.mavi_ok == 100,
		"tek büyük delta satın almamalı (mavi=%d)" % Kayit.mavi_ok)
	ekran.free()
	_skin_durumu_geri_yukle(d)


# Uygulama duraklayınca/odak kaybolunca bırakma gelmese de tutma biter.
func test_odak_kaybi_tutmayi_iptal_eder() -> void:
	var d := _skin_durumu_kaydet()
	for bildirim in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_PAUSED]:
		var ekran := _ok_ekrani(100)
		ekran.dokunus_basladi("su")
		_tut(ekran, 0.3)
		ekran._notification(bildirim)
		_tut(ekran, 2.0)
		dogrula(not Kayit.skin_acik("ok", "su") and Kayit.mavi_ok == 100,
			"bildirim %d sonrası tutma satın almamalı" % bildirim)
		dogrula(ekran._parmak == -1 and not ekran._surukledi, "bildirim parmak durumunu sıfırlamalı")
		ekran.free()
	_skin_durumu_geri_yukle(d)


# Yetersiz bakiye uyarısı yalnız kısa dokunuşta (basışta değil) başlar.
func test_yetersiz_uyari_sadece_kisa_dokunusta() -> void:
	var d := _skin_durumu_kaydet()
	var ekran := _ok_ekrani(1)
	ekran.dokunus_basladi("su")
	dogrula(ekran._yetersiz_t == 0.0, "basışta uyarı başlamamalı")
	ekran.dokunus_iptal()
	dogrula(ekran._yetersiz_t == 0.0, "sürüklemede uyarı başlamamalı")
	ekran.dokunus_basladi("su")
	ekran.dokunus_bitti()
	dogrula(ekran._yetersiz_t > 0.0, "kısa dokunuşta uyarı başlamalı")
	ekran.free()
	_skin_durumu_geri_yukle(d)


# Tema sekmesi: tek kısa dokunuş temayı seçer, mavi ok harcamaz.
func test_tema_sekmesi_tek_dokunus() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var d := _skin_durumu_kaydet()
	var onceki_tema: String = Tema.secili
	_skin_durumu_sifirla(7)
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("tema")
	for ad: String in Tema.SIRA:
		dogrula(ekran.kart_butonu(ad) != null, "'%s' tema kartı bulunmalı" % ad)
	ekran.dokunus_basladi("zumrut")
	ekran.dokunus_bitti()
	dogrula(Tema.secili == "zumrut", "kısa dokunuş temayı seçmeli (%s)" % Tema.secili)
	dogrula(Kayit.tema == "zumrut", "tema Kayit.tema'ya yazılmalı (%s)" % Kayit.tema)
	dogrula(Kayit.mavi_ok == 7, "tema seçimi mavi ok harcamamalı (%d)" % Kayit.mavi_ok)
	ekran.free()
	Tema.sec(onceki_tema)
	_skin_durumu_geri_yukle(d)


# Temalar ücretsiz: basılı tutma (süre aşılsa bile) asla satın almaz, bırakınca seçer.
func test_tema_basili_tutma_satin_almaz() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var d := _skin_durumu_kaydet()
	var onceki_tema: String = Tema.secili
	_skin_durumu_sifirla(7)
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("tema")
	ekran.dokunus_basladi("synthwave")
	_tut(ekran, ekran.SATIN_ALMA_TUTMA + 0.2)
	ekran.dokunus_bitti()
	dogrula(Kayit.mavi_ok == 7, "temada basılı tutma mavi ok harcamamalı (%d)" % Kayit.mavi_ok)
	dogrula(Tema.secili == "synthwave", "uzun tutma bırakılınca tema seçilmeli (%s)" % Tema.secili)
	dogrula(ekran.tutma_orani("synthwave") == 0.0, "temada satın alma kaplaması dolmamalı (%f)" % ekran.tutma_orani("synthwave"))
	dogrula(ekran._yetersiz_t == 0.0, "temalarda yetersiz bakiye uyarısı çıkmamalı")
	ekran.free()
	Tema.sec(onceki_tema)
	_skin_durumu_geri_yukle(d)


# Tema sekmesi SEKMELER'de ve sekme butonlarında yer alır; seçili kart işaretlenir.
func test_tema_sekmesi_yazi_ve_secili_kart() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var d := _skin_durumu_kaydet()
	var onceki_tema: String = Tema.secili
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("tema")
	ekran.dokunus_basladi("kehribar")
	ekran.dokunus_bitti()
	dogrula(Tema.secili == "kehribar", "kehribar seçilmeliydi (%s)" % Tema.secili)
	dogrula(ekran.SEKMELER.has("tema"), "SEKMELER 'tema' sekmesini içermeli: %s" % [ekran.SEKMELER])
	dogrula(ekran._sekme_butonlari.has("tema"), "tema sekme butonu oluşmalı")
	ekran.free()
	Tema.sec(onceki_tema)
	_skin_durumu_geri_yukle(d)


# Tema dışarıdan değişince mağaza kendini yeniden biçimlendirir ve hata vermez.
func test_tema_degisince_magaza_yenilenir() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var d := _skin_durumu_kaydet()
	var onceki_tema: String = Tema.secili
	var ekran: Control = load(SKINLER_EKRANI_YOL).new()
	ekran._ready()
	ekran.yerlesimi_uygula(Vector2(720.0, 1600.0))
	ekran.sekme_sec("tema")
	Tema.sec("zumrut")
	dogrula(ekran.baslik != null, "mağaza başlığı bulunmalı")
	dogrula(ekran.baslik.text == TranslationServer.translate("MAGAZA"),
		"tema değişince başlık çeviriden gelmeli, '%s'" % ekran.baslik.text)
	dogrula(ekran.kart_butonu("zumrut") != null, "yenilemeden sonra tema kartları yerinde olmalı")
	ekran.free()
	Tema.sec(onceki_tema)
	_skin_durumu_geri_yukle(d)


# Tema kartı önizlemesi ana menünün minyatürüdür: bütün parçalar kartın içinde, adın üstünde ve
# birbirine değmeden durmalı (saha hatası: önizleme ad yazısının üstüne biniyordu).
func test_tema_onizlemesi_adin_ustunde_kalir() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL):
		dogrula(false, "SkinlerEkrani yok")
		return
	var betik = load(SKINLER_EKRANI_YOL)
	if betik == null or not betik.has_method("tema_onizleme_yerlesimi"):
		dogrula(false, "tema önizleme yerleşimi yardımcısı yok")
		return
	for boy: Vector2 in [Vector2(291.0, 262.0), Vector2(180.0, 120.0), Vector2(320.0, 220.0), Vector2(150.0, 210.0)]:
		var kisa: float = minf(boy.x, boy.y)
		var ad_boy: int = maxi(int(clampf(kisa * 0.11, 12.0, 22.0)), 11)
		var ad_ust: float = boy.y - maxf(kisa * 0.09, 10.0) - ArayuzStil.BASLIK_FONTU.get_ascent(ad_boy)
		var yer: Dictionary = betik.tema_onizleme_yerlesimi(boy, kisa, ad_ust)
		var kart := Rect2(Vector2.ZERO, boy)
		var ad_siniri: float = ad_ust - kisa * betik.TEMA_AD_ARALIGI_ORANI
		var parcalar := {
			"yay": yer["yay_kutu"],
			"kalp": yer["kalp_kutu"],
			"oyna": yer["oyna"],
			"ikinci0": yer["ikinci"][0],
			"ikinci1": yer["ikinci"][1],
		}
		for ad: String in parcalar:
			var kutu: Rect2 = parcalar[ad]
			dogrula(kart.encloses(kutu.grow(0.5)), "%s: '%s' kartın içinde olmalı, %s" % [boy, ad, kutu])
			dogrula(kutu.end.y <= ad_siniri + 0.5,
				"%s: '%s' adın üstünde kalmalı (alt %.1f, sınır %.1f)" % [boy, ad, kutu.end.y, ad_siniri])
		var adlar: Array = parcalar.keys()
		for i in adlar.size():
			for j in range(i + 1, adlar.size()):
				var a: Rect2 = parcalar[adlar[i]]
				var b: Rect2 = parcalar[adlar[j]]
				dogrula(not a.intersects(b), "%s: '%s' ile '%s' çakışmamalı" % [boy, adlar[i], adlar[j]])
		# İki ikincil kapsül yan yana, aynı boyda.
		var i0: Rect2 = yer["ikinci"][0]
		var i1: Rect2 = yer["ikinci"][1]
		dogrula(is_equal_approx(i0.position.y, i1.position.y) and i0.size.is_equal_approx(i1.size),
			"%s: ikincil kapsüller aynı satırda olmalı" % boy)
		# Grup, adın üstünde kalan alanda ortalanmış olmalı.
		var yay_kutu: Rect2 = yer["yay_kutu"]
		var alan: Rect2 = yer["alan"]
		var grup_merkez: float = (yay_kutu.position.y + i0.end.y) * 0.5
		dogrula(absf(grup_merkez - alan.get_center().y) <= 1.0,
			"%s: önizleme grubu alanda ortalanmalı" % boy)


# Sekme yazı boyu: dört sekme (TR ve EN) her ekran boyutunda tek satıra sığmalı, hedefi aşmamalı.
func test_sekme_yazi_boyu_dort_sekme_sigar() -> void:
	var betik = load(SKINLER_EKRANI_YOL)
	if betik == null or not betik.has_method("sekme_yazi_boyu"):
		dogrula(false, "sekme yazı boyu yardımcısı yok")
		return
	var diller := {
		"tr": ["Çekirdek", "Kalkan", "Ok", "Temalar"],
		"en": ["Core", "Shield", "Arrow", "Themes"],
	}
	for dil: String in diller:
		var adlar: Array = diller[dil]
		for boyut: Vector2 in [Vector2(540.0, 1200.0), Vector2(720.0, 1080.0), Vector2(720.0, 1600.0), Vector2(1280.0, 800.0)]:
			var yatay: bool = boyut.x >= boyut.y
			var kisa: float = minf(boyut.x, boyut.y)
			var pencere: Rect2 = Yerlesim.pencere(boyut, 1.24 if yatay else 0.94, 0.94 if yatay else 1.38)
			var alan: float = pencere.size.x * (1.0 - 2.0 * betik.PENCERE_YATAY_PAY)
			var aralik: float = float(maxi(int(kisa * 0.02), 8))
			var boy: int = betik.sekme_yazi_boyu(adlar, alan, aralik, kisa)
			var toplam: float = aralik * float(adlar.size() - 1)
			for ad: String in adlar:
				toplam += betik.sekme_en(ad, boy)
			dogrula(toplam <= alan + 0.5, "%s/%s: dört sekme sığmalı (%.1f > %.1f)" % [dil, boyut, toplam, alan])
			dogrula(boy >= betik.SEKME_YAZI_ASGARI and boy <= 30,
				"%s/%s: yazı boyu aralıkta olmalı (%d)" % [dil, boyut, boy])



# Donma hatası (2026-12-18): eski while döngüsü PI katına çok yakın açıda ilerlemeyip oyunu kilitliyordu.
# Dilimler sonlu sayıda, sırayla, aralığı tam kaplamalı.
func test_elips_dilimleri_pi_sinirinda_kilitlenmez() -> void:
	var c = load("res://scriptler/cekirdek_cizim.gd")
	for bas in [31.415926535897928, 31.41592653589793, 0.0, -2.0, 1000.0 * PI, 12345.678]:
		var son: float = bas + PI * 1.35
		var dilimler: Array = c._elips_dilimleri(bas, son)
		dogrula(dilimler.size() >= 1 and dilimler.size() <= 3, "%s için 1–3 dilim olmalı, %d" % [bas, dilimler.size()])
		var onceki: float = bas
		for d in dilimler:
			dogrula(is_equal_approx(d[0], onceki) and d[1] > d[0], "dilimler bitişik ve ileri olmalı: %s" % [d])
			onceki = d[1]
		dogrula(is_equal_approx(onceki, son), "dilimler aralığı tam kaplamalı")

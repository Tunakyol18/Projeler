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
	var beklenen: Array[String] = ["kristal", "kalp", "alev", "reaktor", "nova", "hilal"]
	dogrula(c.VARSAYILAN == "kristal", "CekirdekCizim.VARSAYILAN 'kristal' olmalı: %s" % c.VARSAYILAN)
	dogrula(c.SIRA == beklenen, "CekirdekCizim.SIRA 6 skini içermeli: %s" % [c.SIRA])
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
	dogrula(kc.SIRA.size() == 6 and kc.SIRA[0] == "kalp", "6 kalkan skini olmalı ve ilki 'kalp': %s" % [kc.SIRA])
	dogrula(oc.SIRA.size() == 12 and oc.SIRA[0] == "kalp", "12 ok skini olmalı ve ilki 'kalp': %s" % [oc.SIRA])
	for nem: String in ["su", "sonik", "glitch", "karadelik", "gunes", "diken"]:
		dogrula(oc.gecerli_mi(nem), "zıt ok '%s' tanımlı olmalı" % nem)
		dogrula(oc.fiyat(nem) > 0, "zıt ok '%s' mavi ok fiyatına sahip olmalı" % nem)
	dogrula(cc.fiyat("kristal") == 0 and kc.fiyat("kalp") == 0 and oc.fiyat("kalp") == 0,
		"başlangıç skinleri (çekirdek kristal, kalkan/ok kalp) 0 fiyatlı (ücretsiz) olmalı")
	dogrula(cc.fiyat("kalp") == 5, "kalp çekirdeği 5 mavi ok olmalı, %d" % cc.fiyat("kalp"))
	for ad: String in cc.SIRA:
		if ad != "kristal":
			dogrula(cc.fiyat(ad) > 0, "çekirdek '%s' ücretli olmalı" % ad)
	for ad: String in kc.SIRA:
		if ad != "kalp":
			dogrula(kc.fiyat(ad) > 0, "kalkan '%s' ücretli olmalı" % ad)
	for ad: String in oc.SIRA:
		if ad != "kalp":
			dogrula(oc.fiyat(ad) > 0, "ok '%s' ücretli olmalı" % ad)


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


func test_skinler_ekrani_uc_sekme_ve_iki_dokunus_satin_alma() -> void:
	if not ResourceLoader.exists(SKINLER_EKRANI_YOL) or not Kayit.has_method("skin_satin_al"):
		dogrula(false, "SkinlerEkrani veya Kayit.skin_satin_al eksik")
		return
	var eski_skin: String = Kayit.skin
	var eski_kalkan: String = Kayit.kalkan_skin
	var eski_ok: String = Kayit.ok_skin
	var eski_mavi: int = Kayit.mavi_ok
	var eski_acik_c: Array[String] = Kayit.acik_skinler.duplicate()
	var eski_acik_k: Array[String] = Kayit.acik_kalkanlar.duplicate()
	var eski_acik_o: Array[String] = Kayit.acik_oklar.duplicate()

	Kayit.skin = "kristal"
	Kayit.kalkan_skin = "kalp"
	Kayit.ok_skin = "kalp"
	Kayit.acik_skinler = ["kristal"]
	Kayit.acik_kalkanlar = ["kalp"]
	Kayit.acik_oklar = ["kalp"]
	Kayit.mavi_ok = 10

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

	# 1. Çekirdek sekmesi: kilitli 'alev'e 1. dokunuş onay ister (harcamaz), 2. dokunuş satın alıp takar.
	ekran.kart_butonu("alev").pressed.emit()
	dogrula(Kayit.mavi_ok == 10 and Kayit.skin == "kristal",
		"1. dokunuş sadece onay açmalı, mavi ok harcamamalı (mavi=%d, skin=%s)" % [Kayit.mavi_ok, Kayit.skin])
	ekran.kart_butonu("alev").pressed.emit()
	dogrula(Kayit.mavi_ok == 5 and Kayit.skin == "alev" and degisti[0] == "alev",
		"2. dokunuş alev çekirdeğini (5 ok) açıp takmalı (mavi=%d, skin=%s)" % [Kayit.mavi_ok, Kayit.skin])

	# 2. Ok sekmesi: 12 ok kartı görünür, 'su' oku (4 ok) 2 dokunuşla satın alınıp takılır.
	ekran.sekme_sec("ok")
	dogrula(ekran.kart_butonu("su") != null and ekran.kart_butonu("karadelik") != null and ekran.kart_butonu("kalp") != null,
		"Ok sekmesinde 12 ok kartı (klasik + 6 zıt + 5 tematik) olmalı")
	ekran.kart_butonu("su").pressed.emit()
	ekran.kart_butonu("su").pressed.emit()
	dogrula(Kayit.mavi_ok == 1 and Kayit.ok_skin == "su",
		"su oku (4 ok) açılıp takılmalı (mavi=%d, ok_skin=%s)" % [Kayit.mavi_ok, Kayit.ok_skin])

	# 3. Kalkan sekmesi: kalan 1 okla 'alev' (4 ok) alınamaz.
	ekran.sekme_sec("kalkan")
	ekran.kart_butonu("alev").pressed.emit()
	ekran.kart_butonu("alev").pressed.emit()
	dogrula(Kayit.mavi_ok == 1 and Kayit.kalkan_skin == "kalp",
		"yetersiz mavi okla kalkan satın alınamamalı")

	ekran.geri_butonu.pressed.emit()
	dogrula(geri[0], "geri butonuna basınca geri_istendi yayılmalı")

	Kayit.skin = eski_skin
	Kayit.kalkan_skin = eski_kalkan
	Kayit.ok_skin = eski_ok
	Kayit.mavi_ok = eski_mavi
	Kayit.acik_skinler = eski_acik_c
	Kayit.acik_kalkanlar = eski_acik_k
	Kayit.acik_oklar = eski_acik_o
	Kayit.kaydet()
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

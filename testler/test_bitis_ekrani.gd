extends TestTemel

# BitisEkrani: Seçenek C görsel kimlik, geriye dönük uyumlu goster(), "BAM!" rekor ezme,
# sağ alt köşede ağlayan eski rekor (butonlarla çakışmaz), ücretsiz devam sinyali ve bölüm stili.

const SAHNE := "res://arayuz/bitis_ekrani.tscn"


func _kur() -> Control:
	var paket: PackedScene = load(SAHNE)
	var e: Control = paket.instantiate()
	e.ust_kutu = e.get_node("UstKutu")
	e.baslik = e.get_node("UstKutu/Baslik")
	e.skor_basligi = e.get_node("UstKutu/SkorBasligi")
	e.skor_satiri = e.get_node("UstKutu/SkorSatiri")
	e.skor_degeri = e.get_node("UstKutu/SkorSatiri/SkorDegeri")
	e.rekor = e.get_node("UstKutu/SkorSatiri/Rekor")
	e.yeni_rekor = e.get_node("UstKutu/YeniRekor")
	if e.has_node("UstKutu/Soz"):
		e.soz = e.get_node("UstKutu/Soz")
	e.butonlar = e.get_node("Butonlar")
	e.tekrar_butonu = e.get_node("Butonlar/Tekrar")
	e.menu_butonu = e.get_node("Butonlar/Menu")
	e._ready()
	return e


func test_geriye_donuk_3_parametreli_cagri() -> void:
	var e := _kur()
	e.goster(12, 30, false)
	dogrula(e.visible, "goster() ekranı görünür yapmalı")
	dogrula(e.skor_degeri.text == "12", "skor metni '12' olmalı, '%s'" % e.skor_degeri.text)
	dogrula(e.rekor.visible, "normal bitişte rekor satırı görünür kalmalı")
	dogrula(e.tekrar_butonu.text == TranslationServer.translate("YENIDEN"),
		"normal bitişte ana buton YENIDEN olmalı")
	e.free()


func test_yeni_rekorda_bam_ve_sabit_rekor_gizli() -> void:
	var e := _kur()
	if not e.has_method("bam_aktif_mi"):
		dogrula(false, "BitisEkrani.bam_aktif_mi() yok")
		e.free()
		return
	e.goster(140, 140, true, {
		"tur": "rekor",
		"eski_rekor": 100,
		"soz_metni": "Yeni Zirve! Bir Efsanesin",
	})
	dogrula(not e.rekor.visible, "yeni rekor kırıldığında sabit eski rekor satırı gizli olmalı")
	dogrula(e.bam_aktif_mi(), "eski_rekor > 0 iken yeni rekorda BAM animasyonu etkin olmalı")
	dogrula(e.baslik.text == TranslationServer.translate("YENI_REKOR"),
		"rekor türünde başlık YENI_REKOR olmalı")
	dogrula(e.soz.visible and e.soz.text == "Yeni Zirve! Bir Efsanesin",
		"söz metni görünmeli")
	e.free()


func test_ucretsiz_devam_butonu_ve_sinyali() -> void:
	var e := _kur()
	if not e.has_signal("devam_et_istendi"):
		dogrula(false, "BitisEkrani.devam_et_istendi sinyali yok")
		e.free()
		return
	var devam_geldi := [false]
	var tekrar_geldi := [false]
	e.devam_et_istendi.connect(func(): devam_geldi[0] = true)
	e.tekrar_istendi.connect(func(): tekrar_geldi[0] = true)
	e.goster(95, 100, false, {
		"tur": "yakin",
		"eski_rekor": 100,
		"soz_metni": "Burdan Bırakamazsın, İzin Vermiyorum",
		"ucretsiz_devam": true,
	})
	dogrula(e.tekrar_butonu.text == TranslationServer.translate("DEVAM"),
		"ücretsiz devamda ana buton DEVAM metnini göstermeli")
	dogrula(e.baslik.text == TranslationServer.translate("KIL_PAYI"),
		"yakin türünde başlık KIL_PAYI olmalı")
	e.tekrar_butonu.pressed.emit()
	dogrula(devam_geldi[0] and not tekrar_geldi[0],
		"ücretsiz devamda ana buton devam_et_istendi yaymalı, tekrar_istendi değil")
	# Normal moda dönünce yeniden tekrar_istendi yaymalı.
	devam_geldi[0] = false
	e.goster(40, 100, false, { "tur": "normal", "eski_rekor": 100 })
	e.tekrar_butonu.pressed.emit()
	dogrula(tekrar_geldi[0] and not devam_geldi[0],
		"normal bitişte ana buton tekrar_istendi yaymalı")
	e.free()


func test_aglayan_rekor_alani_butonlarla_cakismaz() -> void:
	var betik: Script = load("res://arayuz/bitis_ekrani.gd")
	if not betik.has_method("aglayan_alan"):
		dogrula(false, "BitisEkrani.aglayan_alan() yok")
		return
	var ekranlar: Array[Vector2] = [
		Vector2(1080, 2400),
		Vector2(1280, 800),
		Vector2(1024, 768),
		Vector2(1080, 1500),
	]
	for ekran: Vector2 in ekranlar:
		var b: Dictionary = Yerlesim.bitis(ekran)
		var butonlar_r: Rect2 = b["butonlar"]
		var alan: Rect2 = betik.aglayan_alan(ekran, butonlar_r, 24.0, 60.0)
		var ekran_r := Rect2(Vector2.ZERO, ekran)
		dogrula(alan.size.x > 40.0 and alan.size.y > 30.0,
			"%s ekranında ağlayan alan geçerli boyutta olmalı: %s" % [ekran, alan])
		dogrula(ekran_r.encloses(alan),
			"%s ekranında ağlayan alan ekran içinde olmalı: %s" % [ekran, alan])
		dogrula(not alan.intersects(butonlar_r),
			"%s ekranında ağlayan alan butonlarla çakışmamalı: %s vs %s" % [ekran, alan, butonlar_r])
		dogrula(alan.end.x <= ekran.x - 24.0 + 0.5 and alan.end.y <= ekran.y - 60.0 + 0.5,
			"%s ekranında güvenli alana saygı göstermeli: %s" % [ekran, alan])


func test_durum_renk_anahtarlari_temada_var() -> void:
	var betik: Script = load("res://arayuz/bitis_ekrani.gd")
	if not betik.has_method("durum_renk_anahtari"):
		dogrula(false, "BitisEkrani.durum_renk_anahtari() yok")
		return
	var tema: Node = load("res://autoload/tema.gd").new()
	for tur: String in ["rekor", "yakin", "erken", "normal", "tamam"]:
		var anahtar: String = betik.durum_renk_anahtari(tur)
		dogrula(tema.RENKLER.has(anahtar),
			"temada %s rengi (%s için) tanımlı olmalı" % [anahtar, tur])
	tema.free()


func test_bolum_modunda_ozel_olaylar_kapali() -> void:
	var e := _kur()
	if not e.has_method("bam_aktif_mi"):
		dogrula(false, "BitisEkrani.bam_aktif_mi() yok")
		e.free()
		return
	e.goster(150, 150, true, { "tur": "rekor", "eski_rekor": 100, "aglayan_rekor": true, "ucretsiz_devam": true })
	e.bolum_goster("Yağmur", 2, 8, false, 1, 3)
	dogrula(not e.bam_aktif_mi(), "bölüm modunda BAM kapalı olmalı")
	dogrula(not e.soz.visible, "bölüm modunda söz etiketi gizli olmalı")
	dogrula(not e.yeni_rekor.visible, "bölüm kaybedilince ZAFER yazısı görünmemeli")
	e.free()


func test_geriye_donuk_yeni_rekor_kendini_ezmez() -> void:
	var e := _kur()
	e.goster(150, 150, true)
	dogrula(not e.bam_aktif_mi(), "eski_rekor verilmeden 3 parametreli yeni rekor kendini ezmemeli")
	e.free()


func test_ust_kutu_kompakt_ekranda_kalbe_tasmaz() -> void:
	var e := _kur()
	# Kareye yakın dikey ekran: uzun söz + rekor satırı üst kutuyu kalbe taşırmamalı.
	var kompakt := Vector2(760, 800)
	var ust_kompakt: Rect2 = Yerlesim.bitis(kompakt)["ust"]
	e.goster(95, 100, false, {
		"tur": "yakin",
		"eski_rekor": 100,
		"soz_metni": "2000+! Oyunu kırdın, sana diyecek sözüm kalmadı.",
	})
	e.yerlesimi_uygula(kompakt)
	var min_y: float = e.ust_kutu.get_combined_minimum_size().y
	dogrula(min_y <= ust_kompakt.size.y + 4.0,
		"760x800 ekranda UstKutu (%.1f) üst alana (%.1f) sığmalı" % [min_y, ust_kompakt.size.y])
	# Yatay ekranda bölüm tamamlandı + kilit notu da üst alana sığmalı.
	var yatay := Vector2(1280, 800)
	var ust_yatay: Rect2 = Yerlesim.bitis(yatay)["ust"]
	e.bolum_goster("Aldatmaca", 2, 8, true, 0, 0)
	e.yerlesimi_uygula(yatay)
	var bolum_y: float = e.ust_kutu.get_combined_minimum_size().y
	dogrula(bolum_y <= ust_yatay.size.y + 4.0,
		"1280x800 bölüm ekranında UstKutu (%.1f) üst alana (%.1f) sığmalı" % [bolum_y, ust_yatay.size.y])
	e.free()


func test_neon_yazi_sert_kontursuz_ve_temiz() -> void:
	var e := _kur()
	e.goster(50, 100, false, { "tur": "normal", "soz_metni": "İyi direndin." })
	for etiket: Label in [e.baslik, e.skor_degeri, e.rekor, e.soz]:
		dogrula(etiket.label_settings != null, "etikette LabelSettings olmalı")
		dogrula(etiket.label_settings.outline_size == 0 and etiket.label_settings.shadow_size == 0,
			"sert kontur/gölge olmamalı (yumuşak aynı-renkli parıltı _draw'da çizilir)")
	e.free()


func test_ilk_olumde_soz_ust_kutuyu_patlatmaz() -> void:
	var e := _kur()
	# Soğuk başlangıç: soz.size henüz Vector2.ZERO iken ilk ölüm ekranı açılır.
	var ekran := Vector2(1080, 2400)
	var b: Dictionary = Yerlesim.bitis(ekran)
	var ust: Rect2 = b["ust"]
	e._ekran = ekran
	e.goster(12, 12, false, { "tur": "erken", "eski_rekor": 0, "soz_metni": "Isınma turu sayılmaz." })
	dogrula(e.ust_kutu.size.y <= ust.size.y + 1.0,
		"ilk ölümde UstKutu yüksekliği (%.1f) üst alanı (%.1f) aşmamalı" % [e.ust_kutu.size.y, ust.size.y])
	dogrula(e.baslik.label_settings.font_size >= int(float(b["yazi"]["baslik"]) * 0.9),
		"ilk ölümde başlık fontu aşırı küçülmemeli: %d" % e.baslik.label_settings.font_size)
	e.free()


func test_mavi_devam_butonu_sinyali_ve_oncelik() -> void:
	var e := _kur()
	if not e.has_signal("mavi_devam_istendi") or not ("mavi_devam_butonu" in e):
		dogrula(false, "BitisEkrani.mavi_devam_istendi veya mavi_devam_butonu yok")
		e.free()
		return
	var mavi_geldi := [false]
	var tekrar_geldi := [false]
	e.mavi_devam_istendi.connect(func(): mavi_geldi[0] = true)
	e.tekrar_istendi.connect(func(): tekrar_geldi[0] = true)
	e.goster(90, 100, false, {
		"tur": "normal",
		"eski_rekor": 100,
		"mavi_devam_maliyet": 2,
		"mavi_ok_stok": 3,
	})
	dogrula(e.mavi_devam_butonu.visible, "yeterli mavi okta mavi devam butonu görünmeli")
	e.mavi_devam_butonu.pressed.emit()
	dogrula(mavi_geldi[0] and not tekrar_geldi[0], "mavi devam butonu mavi_devam_istendi yaymalı")
	# Ücretsiz devam önceliklidir: ikisi birden gelirse mavi buton gizli kalır.
	e.goster(95, 100, false, {
		"tur": "yakin",
		"eski_rekor": 100,
		"ucretsiz_devam": true,
		"mavi_devam_maliyet": 1,
		"mavi_ok_stok": 3,
	})
	dogrula(not e.mavi_devam_butonu.visible, "ücretsiz devam varken mavi devam butonu gizli olmalı")
	# Bölümde kaybedişte mavi devam, zaferde gizli olmalı.
	e.bolum_goster("Yağmur", 1, 8, false, 2, 3)
	dogrula(e.mavi_devam_butonu.visible, "bölümde yeterli mavi okta devam butonu görünmeli")
	e.bolum_goster("Yağmur", 7, 8, true, 0, 3)
	dogrula(not e.mavi_devam_butonu.visible, "bölüm zaferinde mavi devam butonu gizli olmalı")
	# Yetersiz stok / maliyet 0 iken gizli olmalı.
	e.goster(40, 100, false, { "tur": "normal", "eski_rekor": 100, "mavi_devam_maliyet": 0, "mavi_ok_stok": 0 })
	dogrula(not e.mavi_devam_butonu.visible, "maliyet 0 iken mavi devam butonu gizli olmalı")
	e.free()


func test_mavi_devam_butonu_tepki_ve_dar_olcek() -> void:
	var e := _kur()
	e.goster(90, 100, false, {
		"tur": "normal",
		"eski_rekor": 100,
		"mavi_devam_maliyet": 16,
		"mavi_ok_stok": 20,
	})
	e.yerlesimi_uygula(Vector2(960.0, 540.0))
	dogrula(e.mavi_devam_butonu.has_meta("tepki_bagli") and e.mavi_devam_butonu.has_meta("tik_bagli"),
		"mavi devam butonunda tıklama tepkisi ve sesi bağlı olmalı")
	dogrula(e.has_method("mavi_buton_olcek"), "BitisEkrani.mavi_buton_olcek() tanımlı olmalı")
	if e.has_method("mavi_buton_olcek"):
		var olcek: float = e.mavi_buton_olcek(300.0, 200.0)
		dogrula(olcek < 0.7 and olcek > 0.3, "taşan metin buton içine sığacak şekilde küçültülmeli: %.3f" % olcek)
	e.free()


# Mavi devam tuşu diğer tuşlarla aynı kapsül biçiminde olmalı (köşe, kenar kalınlığı, opak dolgu).
func test_mavi_devam_butonu_kapsul_stilinde() -> void:
	var e := _kur()
	if not ("mavi_devam_butonu" in e) or e.mavi_devam_butonu == null:
		dogrula(false, "BitisEkrani.mavi_devam_butonu yok")
		e.free()
		return
	e.goster(90, 100, false, {
		"tur": "normal",
		"eski_rekor": 100,
		"mavi_devam_maliyet": 2,
		"mavi_ok_stok": 3,
	})
	dogrula(e.mavi_devam_butonu.visible, "mavi devam butonu görünür olmalı")
	var normal: StyleBox = e.mavi_devam_butonu.get_theme_stylebox("normal")
	dogrula(normal is StyleBoxFlat, "mavi devam tuşunun 'normal' kutusu StyleBoxFlat olmalı")
	if normal is StyleBoxFlat:
		var kutu := normal as StyleBoxFlat
		dogrula(kutu.corner_radius_top_left == ArayuzStil.KAPSUL_KOSE,
			"köşe yarıçapı ArayuzStil.KAPSUL_KOSE olmalı, %d" % kutu.corner_radius_top_left)
		var tekrar: StyleBoxFlat = e.tekrar_butonu.get_theme_stylebox("normal") as StyleBoxFlat
		dogrula(kutu.border_width_left == tekrar.border_width_left,
			"kenar kalınlığı 'Yeniden' tuşuyla aynı olmalı: %d vs %d" % [kutu.border_width_left, tekrar.border_width_left])
		dogrula(is_equal_approx(kutu.bg_color.a, 1.0), "dolgu opak olmalı, alfa %s" % kutu.bg_color.a)
	e.free()


# Bölüm kaybedişi: "Baştan başla", ulaşılan seviye 4/8, mavi devam bedeli görünür.
func test_bolum_kaybediste_bastan_basla_ve_skor() -> void:
	var e := _kur()
	e.bolum_goster("Ping-Pong", 3, 8, false, 2, 3)
	dogrula(e.tekrar_butonu.text == TranslationServer.translate("BASTAN_BASLA"),
		"bölüm kaybedişinde ana buton BASTAN_BASLA olmalı, '%s'" % e.tekrar_butonu.text)
	dogrula(e.skor_basligi.text == TranslationServer.translate("ULASILAN_SEVIYE"),
		"bölümde skor başlığı ULASILAN_SEVIYE olmalı")
	dogrula(e.skor_degeri.text == "4/8", "seviye 3 / 8 '4/8' yazmalı, '%s'" % e.skor_degeri.text)
	dogrula(e.menu_butonu.text == TranslationServer.translate("BOLUMLER"),
		"bölümde menü butonu BOLUMLER olmalı")
	dogrula(e.mavi_devam_butonu.visible, "bölüm kaybedişinde mavi devam görünmeli")
	e.free()


func test_bolum_boss_skoru() -> void:
	var e := _kur()
	e.bolum_goster("Ping-Pong", 8, 8, false, 4, 10)
	dogrula(e.skor_degeri.text == TranslationServer.translate("BOSS"),
		"boss'ta skor değeri BOSS olmalı, '%s'" % e.skor_degeri.text)
	dogrula(e.mavi_devam_butonu.visible, "boss'ta mavi devam görünmeli")
	e.free()


func test_bolum_zafer_yeni_rekor_ve_mavi_gizli() -> void:
	var e := _kur()
	e.bolum_goster("Ping-Pong", 8, 8, true, 0, 10)
	dogrula(e.yeni_rekor.visible and e.yeni_rekor.text == TranslationServer.translate("ZAFER"),
		"zaferde ZAFER yazısı görünmeli")
	dogrula(not e.mavi_devam_butonu.visible, "zaferde mavi devam gizli olmalı")
	dogrula(e.tekrar_butonu.text == TranslationServer.translate("YENIDEN"),
		"zaferde ana buton YENIDEN olmalı")
	e.free()


# --- Görevler (PLAN.md §41) ---

# Skorun altında bitmeye en yakın görev: ad, ilerleme çubuğu, kalan ve ödül.
func test_siradaki_gorev_satiri() -> void:
	var e := _kur()
	Kayit.gorev_sayaclari = {"skor_tek": 412}
	e.goster(412, 500, false, {"siradaki_gorev": "GOREV_SKOR_2"})
	dogrula(e.siradaki_kutu.visible, "sıradaki görev satırı görünmeli")
	dogrula(e.siradaki_etiket.text.contains(tr("GOREV_SKOR_2")),
		"satır görev adını yazmalı, '%s'" % e.siradaki_etiket.text)
	dogrula(e.siradaki_kalan.text == tr("KALAN") % 88, "88 kaldı yazmalı, '%s'" % e.siradaki_kalan.text)
	dogrula(e.siradaki_rozet.metin() == "+4" and e.siradaki_rozet.ikonlu(),
		"ödül +4 ve mavi ok ikonlu olmalı, '%s'" % e.siradaki_rozet.metin())
	dogrula(e.siradaki_aciklama.text == tr(Gorevler.ceviri_aciklama("GOREV_SKOR_2")), "kart açıklamayı yazmalı")
	dogrula(e.siradaki_cubuk.kademe_sayisi == 4 and e.siradaki_cubuk.biten == 1,
		"çubuk 4 kademeli, 2. kademede olmalı (%d, %d)" % [e.siradaki_cubuk.kademe_sayisi, e.siradaki_cubuk.biten])
	dogrula(absf(e.siradaki_cubuk.oran - 0.824) < 0.001, "çubuk 412/500 dolu olmalı, %.3f" % e.siradaki_cubuk.oran)
	e.goster(412, 500, false, {})
	dogrula(not e.siradaki_kutu.visible, "görev yoksa satır gizli olmalı")
	e.free()
	Kayit.gorev_sayaclari.clear()


# Bölüm zaferinde açılan başarımlar; iki başarım iki satır.
func test_basarim_acildi_satiri() -> void:
	var e := _kur()
	var tek: Array[String] = ["BASARIM_PINGPONG"]
	e.bolum_goster("Ping-Pong", 8, 8, true, 0, 0, tek)
	dogrula(e.basarim_etiket.visible, "başarım satırı görünmeli")
	dogrula(e.basarim_etiket.text.contains(tr("BASARIM_PINGPONG")),
		"başarım adı yazılmalı, '%s'" % e.basarim_etiket.text)
	dogrula(e.basarim_etiket.text.contains(tr("BASARIM_ACILDI")), "BAŞARIM_ACILDI ile başlamalı")
	var iki: Array[String] = ["BASARIM_PINGPONG", "BASARIM_PATRON"]
	e.bolum_goster("Ping-Pong", 8, 8, true, 0, 0, iki)
	dogrula(e.basarim_etiket.text.count("\n") == 1, "iki başarım iki satır olmalı: '%s'" % e.basarim_etiket.text)
	var bos: Array[String] = []
	e.bolum_goster("Ping-Pong", 8, 8, false, 0, 0, bos)
	dogrula(not e.basarim_etiket.visible, "başarım yoksa satır gizli olmalı")
	e.free()

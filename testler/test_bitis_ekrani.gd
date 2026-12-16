extends TestTemel

# BitisEkrani: Seçenek C görsel kimlik, geriye dönük uyumlu goster(), "BAM!" rekor ezme,
# sağ alt köşede ağlayan eski rekor (butonlarla çakışmaz), ücretsiz devam sinyali ve bölüm stili.

const SAHNE := "res://arayuz/bitis_ekrani.tscn"


func _kur() -> Control:
	var paket: PackedScene = load(SAHNE)
	var e: Control = paket.instantiate()
	# Ağaca eklenir: `_ready` (@onready bağları) ve etiket ölçümleri ağaç içinde doğru çalışır.
	# Kare işlemez (testler eşzamanlı), bu yüzden yerleşim `yerlesimi_uygula` ile elle yapılır.
	var dongu := Engine.get_main_loop()
	if dongu is SceneTree:
		dongu.root.add_child(e)
	e._ready()  # Ağaçta ilk kare işlemediği için hazırlık elle yapılır.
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
	# Söz bilerek ince koyu kenarlı (şeridin ışığı üstünde keskin okunsun, 2026-12-13).
	dogrula(e.soz.label_settings.outline_size > 0 and e.soz.label_settings.shadow_size == 0,
		"söz koyu ince kenarlı, gölgesiz olmalı")
	for etiket: Label in [e.baslik, e.skor_degeri, e.rekor]:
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

# Bölüm zaferinde açılan başarımlar artık sol üstteki "Görev Tamam" kuyruğunda gösterilir (2026-12-12).
func test_basarim_kuyrukla_gosterilir() -> void:
	var e := _kur()
	if not ("gorev_kuyrugu" in e) or e.gorev_kuyrugu == null:
		dogrula(false, "BitisEkrani.gorev_kuyrugu yok")
		e.free()
		return
	var tek: Array[String] = ["BASARIM_PINGPONG"]
	e.bolum_goster("Ping-Pong", 8, 8, true, 0, 0, tek)
	dogrula(e.gorev_kuyrugu.aktif(), "bölüm zaferinde kuyruk etkin olmalı")
	e.gorev_kuyrugu._process(e.gorev_kuyrugu.BASLAMA_GECIKMESI + 0.7)
	dogrula(e.gorev_kuyrugu.gorunen_kutu_sayisi() == 1,
		"başarım kutusu görünmeli, %d" % e.gorev_kuyrugu.gorunen_kutu_sayisi())
	dogrula(e.gorev_kuyrugu.baslik_metni(0) == tr("BASARIM_TAMAM"),
		"başarımda 'Başarım Açıldı' yazmalı, '%s'" % e.gorev_kuyrugu.baslik_metni(0))
	dogrula(e.gorev_kuyrugu.id_metni(0) == tr(Gorevler.ceviri_ad("BASARIM_PINGPONG")),
		"başarımın adı yazılmalı, '%s'" % e.gorev_kuyrugu.id_metni(0))
	var bos: Array[String] = []
	e.gizle()
	e.bolum_goster("Ping-Pong", 8, 8, false, 0, 0, bos)
	dogrula(not e.gorev_kuyrugu.aktif(), "başarım yoksa kuyruk başlamamalı")
	e.free()


# --- Ödül çubuğu (PLAN.md §44) ---

# Ana oyunda çubuk görünür ve animasyonu başlar; bölüm ekranında ve veri yokken gizlidir.
func test_odul_cubugu_ana_oyunda_gorunur_bolumde_gizli() -> void:
	var e := _kur()
	if not ("odul_cubugu" in e) or e.odul_cubugu == null:
		dogrula(false, "BitisEkrani.odul_cubugu yok")
		e.free()
		return
	var h := Odul.hesapla(0, 0, 30)
	e.goster(30, 50, false, { "tur": "normal", "eski_rekor": 50, "cubuk": h, "bakiye_once": 4 })
	dogrula(e.odul_cubugu.visible, "çubuk verisi varsa ana oyunda görünmeli")
	dogrula(not e.odul_cubugu.bitti, "çubuk animasyonu başlamalı")
	e.goster(30, 50, false, { "tur": "normal", "eski_rekor": 50 })
	dogrula(not e.odul_cubugu.visible, "çubuk verisi yoksa gizli olmalı")
	e.goster(30, 50, false, { "tur": "normal", "eski_rekor": 50, "cubuk": h, "bakiye_once": 4 })
	e.bolum_goster("Yağmur", 2, 8, false, 1, 3)
	dogrula(not e.odul_cubugu.visible, "bölüm modunda çubuk gizli olmalı")
	e.free()


# Düğme dışında bir yere dokunmak animasyonu atlar (düğmeler hep basılabilir kalır).
func test_bos_yere_dokunmak_cubugu_atlar() -> void:
	var e := _kur()
	if not ("odul_cubugu" in e) or e.odul_cubugu == null:
		dogrula(false, "BitisEkrani.odul_cubugu yok")
		e.free()
		return
	e.yerlesimi_uygula(Vector2(1280, 800))
	e.goster(30, 50, false, { "tur": "normal", "eski_rekor": 50, "cubuk": Odul.hesapla(0, 0, 30), "bakiye_once": 0 })
	e.yerlesimi_uygula(Vector2(1280, 800))
	var olay := InputEventScreenTouch.new()
	olay.pressed = true
	olay.position = Vector2(4.0, 4.0)
	e._input(olay)
	dogrula(e.odul_cubugu.bitti, "boş yere dokunmak animasyonu atlamalı")
	dogrula(e.tekrar_butonu.disabled == false, "dokunma Tekrar düğmesini kilitlememeli")
	e.free()


# --- Yerleşim (2026-12-12): sıradaki görev kartı kalktı, hiçbir öğe üst üste binmez ---

# Yatay (1600×1000) ve dikey (1000×1600): başlık, skor, rekor, söz, çubuk, stok, düğmeler ve ağlayan
# çekirdek alanı ikişer ikişer kesişmez; üst öğeler üst alanda, sayaç düğmelerin üstünde kalır.
func test_bitis_yerlesimi_cakismaz() -> void:
	for ekran: Vector2 in [Vector2(1600, 1000), Vector2(1000, 1600), Vector2(2136, 3200), Vector2(1080, 2400)]:
		# Her ekran için temiz bir örnek: asgari boyut önbelleği kareler arasında tazelenir.
		var e := _kur()
		e.goster(120, 500, false, {
			"tur": "normal",
			"eski_rekor": 500,
			"aglayan_rekor": true,
			"soz_metni": "Bu kadar zor olmamalı.",
			"cubuk": Odul.hesapla(0, 0, 30),
			"bakiye_once": 4,
			"mavi_ok_stok": 9,
		})
		e.yerlesimi_uygula(ekran)
		var b: Dictionary = Yerlesim.bitis(ekran)
		var ust: Rect2 = b["ust"]
		var s: float = Yerlesim.ui_taban(ekran)
		for ad: String in ["baslik", "skor", "rekor", "soz"]:
			var r: Rect2 = _alan(e, ad, s)
			dogrula(r.size.x > 0.0 and r.size.y > 0.0, "%s: %s ölçüsü olmalı: %s" % [ekran, ad, r])
			dogrula(ust.grow(1.0).encloses(r), "%s: %s üst alanda kalmalı: %s (üst %s)" % [ekran, ad, r, ust])
		var stok: Rect2 = _alan(e, "stok", s)
		dogrula(stok.end.y <= e._butonlar_alani.position.y + 0.5,
			"%s: stok sayacı düğmelerin üstünde olmalı: %s vs %s" % [ekran, stok, e._butonlar_alani])
		var adlar: Array[String] = ["baslik", "skor", "rekor", "soz", "cubuk", "stok", "dugme", "aglayan"]
		for i in adlar.size():
			for j in range(i + 1, adlar.size()):
				var a: Rect2 = _alan(e, adlar[i], s)
				var c: Rect2 = _alan(e, adlar[j], s)
				dogrula(not a.intersects(c), "%s: %s ile %s kesişmemeli: %s vs %s" % [ekran, adlar[i], adlar[j], a, c])
		e.free()


# Yerleşim testi için adlandırılmış alanlar (yerel dikdörtgenler).
func _alan(e: Control, ad: String, s: float) -> Rect2:
	match ad:
		"baslik":
			return e.baslik.get_global_rect()
		"skor":
			return e.skor_degeri.get_global_rect()
		"rekor":
			return e.rekor.get_global_rect()
		"soz":
			return e.soz.get_global_rect()
		"cubuk":
			return e.odul_cubugu.get_global_rect()
		"stok":
			return e._stok_alani(s)
		"dugme":
			return e.butonlar.get_global_rect()
		"aglayan":
			return e._aglayan_alani
	return Rect2()


# Ölüm ekranında görev kuyruğu yok (2026-12-13: biten görevler oyun içinde bildirilir); görev bitse de
# bitmese de ekran aynı yerleşimde.
func test_olumde_gorev_kuyrugu_yok() -> void:
	var e := _kur()
	var bitenler: Array[String] = ["GOREV_SKOR_1", "GOREV_ADIM_1"]
	e.goster(120, 500, false, {
		"tur": "normal", "eski_rekor": 500, "soz_metni": "İyi direndin.",
		"cubuk": Odul.hesapla(0, 0, 30), "bakiye_once": 4, "biten_gorevler": bitenler,
	})
	e.yerlesimi_uygula(Vector2(1000, 1600))
	dogrula(not e.gorev_kuyrugu.aktif(), "ölüm ekranında görev kuyruğu başlamamalı")
	var baslik_kuyruklu: Rect2 = e.baslik.get_global_rect()
	e.goster(120, 500, false, {
		"tur": "normal", "eski_rekor": 500, "soz_metni": "İyi direndin.",
		"cubuk": Odul.hesapla(0, 0, 30), "bakiye_once": 4,
	})
	e.yerlesimi_uygula(Vector2(1000, 1600))
	dogrula(e.baslik.get_global_rect().is_equal_approx(baslik_kuyruklu),
		"görev bitince başlık yer değiştirmemeli: %s / %s" % [baslik_kuyruklu, e.baslik.get_global_rect()])
	e.free()


# Yeni düzen (2026-12-13): skor ortada, rekor altında küçük; mavi ok kapsülü en üstte ortada;
# ödül çubuğu düğmelerin hemen üstünde.
func test_yeni_olum_duzeni() -> void:
	for ekran: Vector2 in [Vector2(1000, 1600), Vector2(1280, 720)]:
		var e := _kur()
		e.goster(60, 120, false, {
			"tur": "normal", "eski_rekor": 120, "soz_metni": "İyi direndin.",
			"cubuk": Odul.hesapla(0, 0, 30), "bakiye_once": 4, "mavi_devam_maliyet": 1, "mavi_ok_stok": 50,
		})
		e.yerlesimi_uygula(ekran)
		var s: float = Yerlesim.ui_taban(ekran)
		var skor: Rect2 = e.skor_degeri.get_global_rect()
		var rekor: Rect2 = e.rekor.get_global_rect()
		dogrula(absf(skor.get_center().x - ekran.x * 0.5) < 2.0, "%s: skor ortada olmalı, %s" % [ekran, skor])
		dogrula(rekor.position.y > skor.get_center().y, "%s: rekor skorun altında olmalı" % ekran)
		dogrula(rekor.size.y < skor.size.y, "%s: rekor skordan küçük olmalı" % ekran)
		var stok: Rect2 = e._stok_alani(s)
		dogrula(absf(stok.get_center().x - ekran.x * 0.5) < 2.0, "%s: mavi ok kapsülü ortada olmalı" % ekran)
		dogrula(stok.end.y <= e.baslik.get_global_rect().position.y + 0.5, "%s: kapsül başlığın üstünde olmalı" % ekran)
		var cubuk: Rect2 = e.odul_cubugu.get_global_rect()
		var dugme: Rect2 = e.butonlar.get_global_rect()
		dogrula(cubuk.end.y <= dugme.position.y + 0.5 and cubuk.end.y > dugme.position.y - s * 0.1,
			"%s: çubuk düğmelerin hemen üstünde olmalı: %s / %s" % [ekran, cubuk, dugme])
		e.free()


# Rekor: "Rekor" kelimesi kalktı; skorun sağında kupa ikonu + sayı, yeni rekorda gizli.
func test_rekor_kupasi_ve_sayi() -> void:
	var e := _kur()
	if not ("rekor_ikon" in e) or e.rekor_ikon == null:
		dogrula(false, "BitisEkrani.rekor_ikon yok")
		e.free()
		return
	e.goster(120, 500, false, { "tur": "normal", "eski_rekor": 500 })
	dogrula(e.rekor.visible and e.rekor_ikon.visible, "normal bitişte rekor ikonu ve sayısı görünmeli")
	dogrula(e.rekor.text == "500", "rekor etiketi yalnız sayıyı yazmalı, '%s'" % e.rekor.text)
	dogrula(not e.rekor.text.contains(tr("REKOR")), "rekor etiketinde 'Rekor' kelimesi olmamalı")
	var skor_boy: int = e.skor_degeri.label_settings.font_size
	dogrula(e.rekor.label_settings.font_size >= int(float(skor_boy) * 0.28)
			and e.rekor.label_settings.font_size <= int(float(skor_boy) * 0.45),
		"rekor yazısı skorun ~üçte biri olmalı: %d vs %d" % [e.rekor.label_settings.font_size, skor_boy])
	e.goster(600, 500, true, { "tur": "rekor", "eski_rekor": 500 })
	dogrula(not e.rekor.visible and not e.rekor_ikon.visible, "yeni rekorda rekor öğesi gizlenmeli")
	e.free()


# Söz: vurgu renginde, en fazla iki satır.
func test_soz_vurgu_renginde_ve_iki_satir() -> void:
	var e := _kur()
	e.goster(50, 100, false, { "tur": "normal", "soz_metni": "İyi direndin." })
	dogrula(e.soz.visible, "söz görünmeli")
	dogrula(e.soz.label_settings != null and e.soz.label_settings.font_color == Tema.renk("vurgu"),
		"söz vurgu renginde olmalı")
	dogrula(e.soz.max_lines_visible == 2, "söz en fazla 2 satır olmalı, %d" % e.soz.max_lines_visible)
	e.free()


# İlk oyunda (eski rekor 0) puan alınca başlık "Yeni rekor!" olur (2026-12-13).
func test_ilk_oyunda_rekor_basligi() -> void:
	var e := _kur()
	e.goster(39, 39, true, {"tur": "normal", "eski_rekor": 0})
	dogrula(e.baslik.text == tr("YENI_REKOR"), "ilk oyunda başlık yeni rekor olmalı, '%s'" % e.baslik.text)
	e.goster(0, 0, false, {"tur": "erken", "eski_rekor": 0})
	dogrula(e.baslik.text == tr("OYUN_BITTI"), "0 puanda başlık Oyun Bitti olmalı, '%s'" % e.baslik.text)
	e.free()


# Dikey tablette yer dar olsa da başlık en çok %80'e küçülür (2026-12-13).
func test_dikey_tablette_baslik_buyuk_kalir() -> void:
	var ekran := Vector2(2136, 3200)
	var e := _kur()
	var biten: Array[String] = ["GOREV_ADIM_1"]
	e.goster(39, 120, false, {"tur": "normal", "eski_rekor": 120, "soz_metni": "Bu kadar zor olmamalı.",
		"cubuk": Odul.hesapla(0, 0, 30), "biten_gorevler": biten})
	e.yerlesimi_uygula(ekran)
	var temel: int = int(Yerlesim.bitis(ekran)["yazi"]["baslik"])
	var boy: int = e.baslik.label_settings.font_size
	dogrula(boy >= int(temel * 0.8) - 1, "başlık en az temelin %%80'i olmalı: %d / %d" % [boy, temel])
	e.free()


# Mavi Devam halkası: süre dolunca tuş söner ve basılamaz; yeni ekranda yeniden dolu başlar.
func test_mavi_devam_halkasi_soner() -> void:
	var e := _kur()
	e.goster(90, 100, false, { "tur": "normal", "eski_rekor": 100, "mavi_devam_maliyet": 1, "mavi_ok_stok": 3 })
	dogrula(is_equal_approx(e.mavi_kalan_oran(), 1.0), "halka dolu başlamalı")
	e._process(e.MAVI_DEVAM_SURESI * 0.5)
	dogrula(e.mavi_kalan_oran() > 0.4 and e.mavi_kalan_oran() < 0.6, "yarı sürede halka yarım olmalı, %.2f" % e.mavi_kalan_oran())
	dogrula(not e.mavi_devam_butonu.disabled, "süre bitmeden tuş basılabilir olmalı")
	e._process(e.MAVI_DEVAM_SURESI)
	dogrula(e.mavi_kalan_oran() == 0.0 and e.mavi_devam_butonu.disabled, "süre bitince tuş sönmeli")
	e.goster(90, 100, false, { "tur": "normal", "eski_rekor": 100, "mavi_devam_maliyet": 1, "mavi_ok_stok": 3 })
	dogrula(not e.mavi_devam_butonu.disabled and is_equal_approx(e.mavi_kalan_oran(), 1.0), "yeni ekranda halka yeniden dolmalı")
	e.free()


func test_mavi_halka_rengi_ve_kapsul_yolu() -> void:
	var betik: Script = load("res://arayuz/bitis_ekrani.gd")
	dogrula(betik.mavi_halka_rengi(1.0).is_equal_approx(Tema.renk("siradaki_ok_1")), "dolu halka yeşil olmalı")
	dogrula(betik.mavi_halka_rengi(0.0).is_equal_approx(Tema.renk("siradaki_ok_4")), "biten halka kırmızı olmalı")
	# 200×60 kapsül: yol üst ortadan başlar ve çevre sonunda yine üst ortaya döner.
	var w := 200.0
	var h := 60.0
	var cevre: float = (w - h) * 2.0 + TAU * h * 0.5
	dogrula(betik._kapsul_noktasi(0.0, 0.0, w, h, h * 0.5, w - h).is_equal_approx(Vector2(100, 0)), "başlangıç üst orta olmalı")
	dogrula(betik._kapsul_noktasi(cevre, 0.0, w, h, h * 0.5, w - h).distance_to(Vector2(100, 0)) < 0.5, "tam tur üst ortada bitmeli")
	var alt: Vector2 = betik._kapsul_noktasi(cevre * 0.5, 0.0, w, h, h * 0.5, w - h)
	dogrula(alt.distance_to(Vector2(100, 60)) < 0.5, "yarım tur alt ortada olmalı: %s" % alt)


# 2026-12-13 / 2026-12-14: telefonda söz yazısı ekrana sığmalı (en çok SOZ_SATIR_SINIRI satır).
# Ekranlar oyunun mantıksal boyutu (720 taban, expand): dikey/yatay telefon ve kısa telefon.
func test_soz_telefonda_ekrana_sigar() -> void:
	var e := _kur()
	var metin := "2000+! Oyunu kırdın, sana diyecek sözüm kalmadı."
	for ekran: Vector2 in [Vector2(720, 1559), Vector2(1559, 720), Vector2(720, 1280)]:
		e.goster(40, 100, false, { "tur": "normal", "eski_rekor": 100, "soz_metni": metin })
		e.yerlesimi_uygula(ekran)
		var boy: int = e.soz.label_settings.font_size
		var font: Font = e.soz.label_settings.font
		var en: float = e.soz.size.x
		var etkin_en: float = maxf(en - float(e.soz.label_settings.outline_size) * 2.0, 1.0)
		var en_genis := 0.0
		for kelime in metin.split(" ", false):
			en_genis = maxf(en_genis, font.get_string_size(kelime, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x)
		dogrula(en_genis <= etkin_en + 0.5, "%s: en uzun kelime (%.0f) satıra (%.0f) sığmalı" % [ekran, en_genis, etkin_en])
		var p := TextParagraph.new()
		p.alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.width = etkin_en
		p.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
		p.add_string(metin, font, boy)
		dogrula(p.get_line_count() <= e.SOZ_SATIR_SINIRI,
			"%s: söz %d satır oldu, en fazla %d satıra (%.0f) sığmalı" % [ekran, p.get_line_count(), e.SOZ_SATIR_SINIRI, en])
	e.free()


# 2026-12-14: ölüm sözü gerçek kelime kaydırma ölçümüyle telefon (360 px dahil) ve tablette
# en fazla SOZ_SATIR_SINIRI (2) satıra sığmalı, taşmamalı.
func test_soz_gercek_olcumle_iki_satira_sigar() -> void:
	var e := _kur()
	dogrula(is_equal_approx(e.SOZ_BUYUTME, 1.3),
		"SOZ_BUYUTME 1.3 olmalı, %.2f" % e.SOZ_BUYUTME)
	var sozler: Array[String] = [
		"2000+! Oyunu kırdın, sana diyecek sözüm kalmadı.",
		"2000+! You broke the game, I'm speechless.",
		"For a Second I Thought You'd Never Get Hit!",
		"You can't stop here, I won't allow it",
		"Burdan Bırakamazsın, İzin Vermiyorum",
		"BİLİYORDUM, YAPABİLECEĞİNİ BİLİYORDUM!",
		"500! Your reflexes passed human limits.",
		"Her yenilgi refleksini keskinleştirir.",
	]
	var ekranlar: Array[Vector2] = [
		Vector2(360, 800),
		Vector2(720, 1559),
		Vector2(720, 1280),
		Vector2(1559, 720),
		Vector2(1280, 800),
		Vector2(800, 1280),
	]
	for ekran: Vector2 in ekranlar:
		for metin: String in sozler:
			e.goster(40, 100, false, { "tur": "normal", "eski_rekor": 100, "soz_metni": metin })
			e.yerlesimi_uygula(ekran)
			var boy: int = e.soz.label_settings.font_size
			var font: Font = e.soz.label_settings.font
			var en: float = e.soz.size.x
			var kenar: float = float(e.soz.label_settings.outline_size)
			var etkin_en: float = maxf(en - kenar * 2.0, 1.0)
			var p := TextParagraph.new()
			p.alignment = HORIZONTAL_ALIGNMENT_CENTER
			p.width = etkin_en
			p.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
			p.add_string(metin, font, boy)
			var satir: int = p.get_line_count()
			dogrula(satir <= e.SOZ_SATIR_SINIRI,
				"%s | '%s' (boy=%d, en=%.0f): %d satır oldu, en fazla %d olmalı" % [
					ekran, metin, boy, en, satir, e.SOZ_SATIR_SINIRI])
			for kelime in metin.split(" ", false):
				var k_en: float = font.get_string_size(kelime, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
				dogrula(k_en <= etkin_en + 0.5,
					"%s | '%s' kelimesi (%.1f) etkin ene (%.1f) sığmalı" % [ekran, kelime, k_en, etkin_en])
	e.free()

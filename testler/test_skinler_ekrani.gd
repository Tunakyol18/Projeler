extends TestTemel

# Mağaza ekranı (PLAN.md §43): beşinci "Eşyalar" sekmesi, eşya kartları ve basılı tutarak alma.

const YOL := "res://arayuz/skinler_ekrani.gd"


func _ekran() -> Object:
	var e = ornek_olustur(YOL)
	if e == null:
		return null
	e._ready()
	return e


func _stogu_kur(mavi: int, stok: Dictionary) -> void:
	Kayit.mavi_ok = mavi
	Kayit.esya_stok = stok.duplicate()


func _stogu_geri_al(eski_mavi: int, eski_stok: Dictionary) -> void:
	Kayit.mavi_ok = eski_mavi
	Kayit.esya_stok = eski_stok
	Kayit.kaydet()  # Test dosyası da geri alınsın: sonraki koşular kirlenmesin.


func _tut(ekran: Object, ad: String) -> void:
	ekran.dokunus_basladi(ad)
	var kalan: float = ekran.SATIN_ALMA_TUTMA + 0.05
	while kalan > 0.0:
		var adim: float = minf(kalan, ekran.AZAMI_KARE_SURESI)
		ekran.tutma_ilerle(adim)
		kalan -= adim


func test_bes_sekme_ve_esya_sekmesi() -> void:
	var e = load(YOL)
	var beklenen: Array[String] = ["cekirdek", "kalkan", "ok", "tema", "esya"]
	dogrula(e.SEKMELER == beklenen, "SEKMELER beş sekme olmalı ve sonuncusu 'esya' olmalı: %s" % [e.SEKMELER])
	var ekran = _ekran()
	if ekran == null:
		return
	ekran.yerlesimi_uygula(Vector2(1280, 800))  # Sekme yazıları ve ölçüler yerleşimle uygulanır.
	dogrula(ekran._sekme_butonlari.size() == 5, "5 sekme düğmesi olmalı, %d" % ekran._sekme_butonlari.size())
	dogrula(ekran._sekme_butonlari.has("esya"), "Eşyalar sekmesinin düğmesi olmalı")
	dogrula(ekran._sekme_butonlari["esya"].text == tr("ESYALAR_SEKME"),
		"sekme yazısı ESYALAR_SEKME çevirisi olmalı, '%s'" % ekran._sekme_butonlari["esya"].text)
	ekran.free()


func test_esya_sekmesi_kartlari() -> void:
	var ekran = _ekran()
	if ekran == null:
		return
	ekran.sekme_sec("esya")
	dogrula(ekran._sekme == "esya", "sekme 'esya' olmalı, %s" % ekran._sekme)
	var idler: Array = ekran._kartlar.keys()
	var beklenen: Array = ["MAVI_SANS", "SAVURMA"]
	dogrula(idler == beklenen, "2 kart Esyalar.LISTE sırasıyla olmalı: %s" % [idler])
	for ad: String in beklenen:
		dogrula(ekran.kart_butonu(ad) != null, "%s kartı olmalı" % ad)
	ekran.free()


func test_esya_basili_tutma_alir() -> void:
	var eski_mavi: int = Kayit.mavi_ok
	var eski_stok: Dictionary = Kayit.esya_stok.duplicate()
	_stogu_kur(10, {})
	var ekran = _ekran()
	if ekran == null:
		_stogu_geri_al(eski_mavi, eski_stok)
		return
	ekran.sekme_sec("esya")
	# Kısa dokunuş (bas-bırak) satın almaz.
	ekran.dokunus_basladi("MAVI_SANS")
	ekran.dokunus_bitti()
	dogrula(Kayit.esya_sayisi("MAVI_SANS") == 0, "kısa dokunuş eşya almamalı, stok %d" % Kayit.esya_sayisi("MAVI_SANS"))
	dogrula(Kayit.mavi_ok == 10, "kısa dokunuş bakiye harcamamalı, %d" % Kayit.mavi_ok)
	# Basılı tutma dolunca 1 adet alınır.
	_tut(ekran, "MAVI_SANS")
	dogrula(Kayit.esya_sayisi("MAVI_SANS") == 1, "tutma sonrası stok 1 olmalı, %d" % Kayit.esya_sayisi("MAVI_SANS"))
	dogrula(Kayit.mavi_ok == 5, "5 mavi ok harcanıp 5 kalmalı, %d" % Kayit.mavi_ok)
	# Tekrar tutmak bir adet daha alır (biriktirilebilir).
	_tut(ekran, "MAVI_SANS")
	dogrula(Kayit.esya_sayisi("MAVI_SANS") == 2, "ikinci tutma stoğu 2 yapmalı, %d" % Kayit.esya_sayisi("MAVI_SANS"))
	dogrula(Kayit.mavi_ok == 0, "toplam 10 harcanıp 0 kalmalı, %d" % Kayit.mavi_ok)
	ekran.free()
	_stogu_geri_al(eski_mavi, eski_stok)


func test_esya_azami_stokta_tutma_baslamaz() -> void:
	var eski_mavi: int = Kayit.mavi_ok
	var eski_stok: Dictionary = Kayit.esya_stok.duplicate()
	_stogu_kur(100, {"MAVI_SANS": 9})
	var ekran = _ekran()
	if ekran == null:
		_stogu_geri_al(eski_mavi, eski_stok)
		return
	ekran.sekme_sec("esya")
	_tut(ekran, "MAVI_SANS")
	dogrula(Kayit.esya_sayisi("MAVI_SANS") == 9, "dolu stokta alım olmamalı, %d" % Kayit.esya_sayisi("MAVI_SANS"))
	dogrula(Kayit.mavi_ok == 100, "dolu stokta bakiye değişmemeli, %d" % Kayit.mavi_ok)
	dogrula(ekran.tutma_orani("MAVI_SANS") == 0.0, "dolu stokta dolum çubuğu başlamamalı")
	ekran.free()
	_stogu_geri_al(eski_mavi, eski_stok)


# Beş sekme, üç ekran boyutunda en küçük yazıya inmeden tek satıra sığmalı.
func test_bes_sekme_sigar() -> void:
	var e = load(YOL)
	var anahtarlar := ["SEKME_CEKIRDEK", "SEKME_KALKAN", "SEKME_OK", "SEKME_TEMA", "ESYALAR_SEKME"]
	var eski_yerel: String = TranslationServer.get_locale()
	for dil: String in ["tr", "en"]:
		TranslationServer.set_locale(dil)
		var adlar := []
		for anahtar: String in anahtarlar:
			adlar.append(tr(anahtar))
		for ekran: Vector2 in [Vector2(800, 1280), Vector2(720, 1600), Vector2(1280, 800)]:
			var yatay: bool = ekran.x >= ekran.y
			var temel: Rect2 = Yerlesim.pencere(ekran, 1.24 if yatay else 0.94, 0.94 if yatay else 1.38)
			var aralik: int = maxi(int(minf(temel.size.x, temel.size.y) * 0.02), 8)
			var sekme_alan: float = temel.size.x * (1.0 - 2.0 * e.PENCERE_YATAY_PAY)
			var boy: int = e.sekme_yazi_boyu(adlar, sekme_alan, float(aralik), Yerlesim.ui_taban(ekran))
			dogrula(boy >= e.SEKME_YAZI_ASGARI,
				"%s/%s: sekme yazı boyu en küçüğe inmemeli, %d < %d" % [dil, ekran, boy, e.SEKME_YAZI_ASGARI])
			var toplam: float = float(aralik) * float(adlar.size() - 1)
			for ad: String in adlar:
				toplam += e.sekme_en(ad, boy)
			dogrula(toplam <= sekme_alan + 0.5,
				"%s/%s: beş sekme tek satıra sığmalı (%.1f > %.1f, yazı %d)" % [dil, ekran, toplam, sekme_alan, boy])
	TranslationServer.set_locale(eski_yerel)


# --- Satın alma gösterisi ve mağaza noktası (PLAN.md §44) ---

# Skin alınınca gösteri başlar; mağaza ekranı gizlenince gösteri de kapanır.
func test_satin_alma_gosterisi_baslar_ve_gizlenince_kapanir() -> void:
	var eski_mavi: int = Kayit.mavi_ok
	var eski_oklar: Array = Kayit.acik_oklar.duplicate()
	var eski_ok: String = Kayit.ok_skin
	Kayit.mavi_ok = 20
	Kayit.acik_oklar.assign(["kalp"])
	Kayit.ok_skin = "kalp"
	var ekran = _ekran()
	if ekran == null:
		Kayit.mavi_ok = eski_mavi
		Kayit.acik_oklar.assign(eski_oklar)
		Kayit.ok_skin = eski_ok
		return
	dogrula(ekran.satin_alma != null, "mağazada satın alma gösterisi düğümü olmalı")
	if ekran.satin_alma == null:
		ekran.free()
		return
	ekran.sekme_sec("ok")
	_tut(ekran, "igne")
	dogrula(Kayit.skin_acik("ok", "igne"), "iğne satın alınmış olmalı")
	dogrula(ekran.satin_alma.visible, "alım sonrası gösteri görünmeli")
	ekran.gizle()
	dogrula(not ekran.satin_alma.visible, "mağaza gizlenince gösteri kapanmalı")
	ekran.free()
	Kayit.mavi_ok = eski_mavi
	Kayit.acik_oklar.assign(eski_oklar)
	Kayit.ok_skin = eski_ok
	Kayit.kaydet()


# Gösteri 2,2 sn sonra kendiliğinden kapanır; 0,4 sn sonra dokunuş erken kapatır.
func test_gosteri_suresi_ve_erken_dokunus() -> void:
	var g: Control = ornek_olustur("res://arayuz/satin_alma_gosterisi.gd")
	if g == null:
		return
	var kapandi := [0]
	g.kapandi.connect(func(): kapandi[0] += 1)
	g.goster("ok", "igne")
	dogrula(g.visible, "goster() görünür yapmalı")
	for i in 20:
		g._process(0.15)
	dogrula(not g.visible, "2,2 sn sonra kendiliğinden kapanmalı")
	dogrula(kapandi[0] == 1, "bir kez kapandi yaymalı, %d" % kapandi[0])
	g.goster("cekirdek", "inci")
	g._process(0.5)
	var dokunus := InputEventScreenTouch.new()
	dokunus.pressed = true
	g._input(dokunus)
	dogrula(not g.visible, "0,4 sn sonra dokunuş erken kapatmalı")
	dogrula(kapandi[0] == 2, "erken kapanış ta kapandi yaymalı, %d" % kapandi[0])
	g.free()


# Ana menüde Mağaza noktası: alınabilir skin + görülmemiş bakiye varsa yanar; görülünce söner.
func test_ana_menu_magaza_noktasi() -> void:
	var m: Control = ornek_olustur("res://arayuz/ana_menu.gd")
	if m == null:
		return
	m.gorev_noktasi = Control.new()
	m.magaza_noktasi = Control.new()
	var eski_mavi: int = Kayit.mavi_ok
	var eski_gorulen: int = Kayit.magaza_gorulen_bakiye
	var eski_sayaclar: Dictionary = Kayit.gorev_sayaclari.duplicate()
	var eski_top: Array = Kayit.toplanan_gorevler.duplicate()
	Kayit.gorev_sayaclari = {}
	Kayit.toplanan_gorevler.clear()
	Kayit.mavi_ok = 5
	Kayit.magaza_gorulen_bakiye = 0
	m.nokta_guncelle()
	dogrula(m.magaza_noktasi.visible, "alınabilir skin varken mağaza noktası yanmalı")
	Kayit.magaza_goruldu()
	m.nokta_guncelle()
	dogrula(not m.magaza_noktasi.visible, "mağaza görülünce nokta sönmeli")
	Kayit.mavi_ok = 6
	m.nokta_guncelle()
	dogrula(m.magaza_noktasi.visible, "bakiye artınca nokta yeniden yanmalı")
	Kayit.gorev_sayaclari = {"blok_toplam": 10}
	m.nokta_guncelle()
	dogrula(m.gorev_noktasi.visible, "toplanacak ödül varsa görevler noktası da yanmalı")
	m.free()
	Kayit.mavi_ok = eski_mavi
	Kayit.magaza_gorulen_bakiye = eski_gorulen
	Kayit.gorev_sayaclari = eski_sayaclar
	Kayit.toplanan_gorevler.assign(eski_top)

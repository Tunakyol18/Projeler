extends TestTemel

# Mağaza ekranı: dört sekme (çekirdek, kalkan, ok, tema), satın alma gösterisi ve mağaza noktası.

const YOL := "res://arayuz/skinler_ekrani.gd"


func _ekran() -> Object:
	var e = ornek_olustur(YOL)
	if e == null:
		return null
	e._ready()
	return e


func _tut(ekran: Object, ad: String) -> void:
	ekran.dokunus_basladi(ad)
	var kalan: float = ekran.SATIN_ALMA_TUTMA + 0.05
	while kalan > 0.0:
		var adim: float = minf(kalan, ekran.AZAMI_KARE_SURESI)
		ekran.tutma_ilerle(adim)
		kalan -= adim


func test_dort_sekme() -> void:
	var e = load(YOL)
	var beklenen: Array[String] = ["cekirdek", "kalkan", "ok", "tema"]
	dogrula(e.SEKMELER == beklenen, "SEKMELER dört sekme olmalı: %s" % [e.SEKMELER])
	var ekran = _ekran()
	if ekran == null:
		return
	ekran.yerlesimi_uygula(Vector2(1280, 800))  # Sekme yazıları ve ölçüler yerleşimle uygulanır.
	dogrula(ekran._sekme_butonlari.size() == 4, "4 sekme düğmesi olmalı, %d" % ekran._sekme_butonlari.size())
	ekran.free()


# Dört sekme, üç ekran boyutunda en küçük yazıya inmeden tek satıra sığmalı.
func test_dort_sekme_sigar() -> void:
	var e = load(YOL)
	var anahtarlar := ["SEKME_CEKIRDEK", "SEKME_KALKAN", "SEKME_OK", "SEKME_TEMA"]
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
				"%s/%s: dört sekme tek satıra sığmalı (%.1f > %.1f, yazı %d)" % [dil, ekran, toplam, sekme_alan, boy])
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

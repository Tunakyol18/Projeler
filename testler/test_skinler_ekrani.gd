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
	var beklenen: Array = ["HIZLI", "MAVI_SANS", "SAVURMA"]
	dogrula(idler == beklenen, "3 kart Esyalar.LISTE sırasıyla olmalı: %s" % [idler])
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
	ekran.dokunus_basladi("HIZLI")
	ekran.dokunus_bitti()
	dogrula(Kayit.esya_sayisi("HIZLI") == 0, "kısa dokunuş eşya almamalı, stok %d" % Kayit.esya_sayisi("HIZLI"))
	dogrula(Kayit.mavi_ok == 10, "kısa dokunuş bakiye harcamamalı, %d" % Kayit.mavi_ok)
	# Basılı tutma dolunca 1 adet alınır.
	_tut(ekran, "HIZLI")
	dogrula(Kayit.esya_sayisi("HIZLI") == 1, "tutma sonrası stok 1 olmalı, %d" % Kayit.esya_sayisi("HIZLI"))
	dogrula(Kayit.mavi_ok == 7, "3 mavi ok harcanıp 7 kalmalı, %d" % Kayit.mavi_ok)
	# Tekrar tutmak bir adet daha alır (biriktirilebilir).
	_tut(ekran, "HIZLI")
	dogrula(Kayit.esya_sayisi("HIZLI") == 2, "ikinci tutma stoğu 2 yapmalı, %d" % Kayit.esya_sayisi("HIZLI"))
	dogrula(Kayit.mavi_ok == 4, "toplam 6 harcanıp 4 kalmalı, %d" % Kayit.mavi_ok)
	ekran.free()
	_stogu_geri_al(eski_mavi, eski_stok)


func test_esya_azami_stokta_tutma_baslamaz() -> void:
	var eski_mavi: int = Kayit.mavi_ok
	var eski_stok: Dictionary = Kayit.esya_stok.duplicate()
	_stogu_kur(100, {"HIZLI": 9})
	var ekran = _ekran()
	if ekran == null:
		_stogu_geri_al(eski_mavi, eski_stok)
		return
	ekran.sekme_sec("esya")
	_tut(ekran, "HIZLI")
	dogrula(Kayit.esya_sayisi("HIZLI") == 9, "dolu stokta alım olmamalı, %d" % Kayit.esya_sayisi("HIZLI"))
	dogrula(Kayit.mavi_ok == 100, "dolu stokta bakiye değişmemeli, %d" % Kayit.mavi_ok)
	dogrula(ekran.tutma_orani("HIZLI") == 0.0, "dolu stokta dolum çubuğu başlamamalı")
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

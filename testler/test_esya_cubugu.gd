extends TestTemel

# Oyun başı eşya düğmeleri (PLAN.md §43, UI KURALI 2 ve 7): üç ekranda yerleşim, boyutlar ve
# dokunuşun oyuna sızmaması.

const YOL := "res://arayuz/esya_cubugu.gd"


func _idler_iki() -> Array[String]:
	var idler: Array[String] = ["MAVI_SANS", "SAVURMA"]
	return idler


func _cubuk() -> Object:
	return ornek_olustur(YOL)


func _dokunus(konum: Vector2, basili: bool) -> InputEventScreenTouch:
	var olay := InputEventScreenTouch.new()
	olay.index = 0
	olay.position = konum
	olay.pressed = basili
	return olay


func test_yerlesim_uc_ekran() -> void:
	var cubuk = _cubuk()
	if cubuk == null:
		return
	for ekran: Vector2 in [Vector2(800, 1280), Vector2(1280, 800), Vector2(720, 1600)]:
		cubuk.goster(_idler_iki(), ekran, Rect2(Vector2.ZERO, ekran))
		var s: float = minf(ekran.x, ekran.y)
		var taban: float = Yerlesim.ui_taban(ekran)
		var alan := Rect2(Vector2.ZERO, ekran)
		var h: Dictionary = Yerlesim.hud(ekran)
		var kutu: Rect2 = h["kutu"]
		var duraklat: Rect2 = h["duraklat"]
		var yaricap: float = Arena.DOGMA_ORANI * s
		var daire := Rect2(ekran * 0.5 - Vector2.ONE * yaricap, Vector2.ONE * yaricap * 2.0)
		dogrula(cubuk.yazi_boyu() >= 0.028 * taban - 0.5,
			"%s: yazı boyu en az 0.028·taban olmalı, %d" % [ekran, cubuk.yazi_boyu()])
		for id: String in ["MAVI_SANS", "SAVURMA"]:
			var d: Button = cubuk.dugme(id)
			dogrula(d != null, "%s: %s düğmesi yok" % [ekran, id])
			if d == null:
				continue
			var k := d.get_global_rect()
			dogrula(alan.encloses(k), "%s: %s düğmesi ekran içinde olmalı: %s" % [ekran, id, k])
			dogrula(not k.intersects(daire), "%s: %s arena çemberinin dış karesine girmemeli: %s" % [ekran, id, k])
			dogrula(not k.intersects(kutu), "%s: %s skor kutusuyla kesişmemeli: %s" % [ekran, id, k])
			dogrula(not k.intersects(duraklat), "%s: %s duraklat düğmesiyle kesişmemeli: %s" % [ekran, id, k])
			dogrula(k.size.y >= 0.11 * taban - 0.5,
				"%s: %s boyu en az 0.11·taban olmalı: %s" % [ekran, id, k.size])
			dogrula(k.size.x >= 0.30 * taban - 0.5,
				"%s: %s eni en az 0.30·taban olmalı: %s" % [ekran, id, k.size])
			var metin: String = cubuk.ad_metni(id)
			dogrula(not metin.is_empty() and metin != Esyalar.ceviri_kisa(id),
				"%s: %s adı çevrilmiş olmalı, '%s'" % [ekran, id, metin])
			var olcu: Vector2 = ArayuzStil.BASLIK_FONTU.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, cubuk.yazi_boyu())
			dogrula(olcu.x <= cubuk.ad_alani(id) + 0.5,
				"%s: %s adı kırpılmamalı (%.1f > %.1f)" % [ekran, id, olcu.x, cubuk.ad_alani(id)])
		dogrula(not cubuk.dugme("MAVI_SANS").get_global_rect().intersects(cubuk.dugme("SAVURMA").get_global_rect()),
			"%s: düğmeler çakışmamalı" % ekran)
	# Yatayda çemberin sağında (alt alta), dikeyde altında (yan yana) olmalı.
	cubuk.goster(_idler_iki(), Vector2(1280, 800), Rect2(Vector2.ZERO, Vector2(1280, 800)))
	dogrula(cubuk.dugme("MAVI_SANS").position.y < cubuk.dugme("SAVURMA").position.y,
		"yatayda düğmeler alt alta olmalı")
	cubuk.goster(_idler_iki(), Vector2(800, 1280), Rect2(Vector2.ZERO, Vector2(800, 1280)))
	dogrula(cubuk.dugme("MAVI_SANS").position.x < cubuk.dugme("SAVURMA").position.x,
		"dikeyde düğmeler yan yana olmalı")
	cubuk.free()


# Dokunuş mantığı: yalnızca düğme içinde başlayıp aynı düğmede biten bas-bırak seçer; düğme dışı,
# sürükleme ve başka düğmede bırakma seçmez. (Olayın oyuna sızmadığı duman testinde gerçek
# girdiyle doğrulanır: testler ilk kareden önce koştuğu için ham girdi hattı burada kurulamaz.)
func test_dokunus_secimi() -> void:
	var cubuk = _cubuk()
	if cubuk == null:
		return
	cubuk.goster(_idler_iki(), Vector2(1280, 800), Rect2(Vector2.ZERO, Vector2(1280, 800)))
	var secilenler: Array[String] = []
	cubuk.esya_secildi.connect(func(id: String): secilenler.append(id))
	var hizli: Button = cubuk.dugme("MAVI_SANS")
	var mavi: Button = cubuk.dugme("SAVURMA")
	var merkez: Vector2 = hizli.position + hizli.size * 0.5
	cubuk._input(_dokunus(merkez, true))
	cubuk._input(_dokunus(merkez, false))
	dogrula(secilenler == ["MAVI_SANS"], "düğmede bas-bırak bir kez 'MAVI_SANS' seçmeli, %s" % [secilenler])
	# Düğme dışında bırakma seçmez.
	secilenler.clear()
	cubuk._input(_dokunus(merkez, true))
	cubuk._input(_dokunus(Vector2(4.0, 760.0), false))
	dogrula(secilenler.is_empty(), "düğme dışında bırakınca seçim olmamalı, %s" % [secilenler])
	# Düğme dışında başlayan dokunuş seçmez.
	cubuk._input(_dokunus(Vector2(4.0, 760.0), true))
	cubuk._input(_dokunus(Vector2(4.0, 760.0), false))
	dogrula(secilenler.is_empty(), "düğme dışında başlayan dokunuş seçim yapmamalı, %s" % [secilenler])
	# Sürükleme (parmak kaydırma) seçmez.
	secilenler.clear()
	cubuk._input(_dokunus(merkez, true))
	var surukle := InputEventScreenDrag.new()
	surukle.index = 0
	surukle.position = merkez + Vector2(0.0, 160.0)
	surukle.velocity = Vector2.ZERO
	cubuk._input(surukle)
	cubuk._input(_dokunus(merkez + Vector2(0.0, 160.0), false))
	dogrula(secilenler.is_empty(), "düğmeden başlayan sürükleme seçim yapmamalı, %s" % [secilenler])
	# Başka düğmede bırakma seçmez.
	secilenler.clear()
	cubuk._input(_dokunus(hizli.position + hizli.size * 0.5, true))
	cubuk._input(_dokunus(mavi.position + mavi.size * 0.5, false))
	dogrula(secilenler.is_empty(), "başka düğmede bırakınca seçim olmamalı, %s" % [secilenler])
	cubuk.free()


func test_gizle_ve_kalan_orani() -> void:
	var cubuk = _cubuk()
	if cubuk == null:
		return
	var tek: Array[String] = ["MAVI_SANS"]
	cubuk.goster(tek, Vector2(800, 1280), Rect2(Vector2.ZERO, Vector2(800, 1280)))
	dogrula(cubuk.visible, "goster sonrası çubuk görünmeli")
	cubuk.kalan_orani(0.5)
	dogrula(is_equal_approx(cubuk.kalan_orani_degeri(), 0.5), "kalan oran 0,5 olmalı")
	cubuk.kalan_orani(3.0)
	dogrula(is_equal_approx(cubuk.kalan_orani_degeri(), 1.0), "kalan oran 0–1'e kırpılmalı")
	cubuk.gizle()
	dogrula(not cubuk.visible, "gizle sonrası çubuk gizlenmeli")
	cubuk.free()

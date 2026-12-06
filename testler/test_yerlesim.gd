extends TestTemel

# Yerlesim (PLAN.md §17.4): C düzeni (yatayda sağ sütun, dikeyde alt panel) ve geçiş eğrisi.

const YOL := "res://scriptler/yerlesim.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL)


func test_yatay_yerlesim() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	var m: Dictionary = y.menu(ekran)
	var sutun: Rect2 = m["sutun"]
	var merkez: Vector2 = m["arena_merkez"]
	var olcek: float = m["arena_olcek"]
	dogrula(Rect2(Vector2.ZERO, ekran).encloses(sutun), "yatay sütun ekranın içinde olmalı: %s" % sutun)
	dogrula(is_equal_approx(sutun.end.x, ekran.x) and sutun.position.x > 0.0, "yatay sütun sağ kenarda olmalı")
	dogrula(not sutun.has_point(merkez), "arena merkezi sütunun dışında olmalı")
	dogrula(merkez.x < sutun.position.x, "arena merkezi sütunun solunda olmalı")
	var kisa := minf(ekran.x, ekran.y)
	dogrula(olcek > 0.0 and olcek <= y.MENU_OLCEGI + 0.001, "ölçek MENU_OLCEGI'ni aşmamalı")
	dogrula(olcek * kisa <= sutun.position.x and olcek * kisa <= ekran.y, "arena kalan alana sığmalı")


func test_dikey_yerlesim() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(800, 1280)
	var m: Dictionary = y.menu(ekran)
	var panel: Rect2 = m["sutun"]
	var merkez: Vector2 = m["arena_merkez"]
	var olcek: float = m["arena_olcek"]
	dogrula(Rect2(Vector2.ZERO, ekran).encloses(panel), "dikey panel ekranın içinde olmalı: %s" % panel)
	dogrula(is_equal_approx(panel.end.y, ekran.y) and panel.position.y > 0.0, "dikey panel alt kenarda olmalı")
	dogrula(not panel.has_point(merkez), "arena merkezi panelin dışında olmalı")
	dogrula(merkez.y < panel.position.y, "arena merkezi panelin üstünde olmalı")
	var kisa := minf(ekran.x, ekran.y)
	dogrula(olcek * kisa <= ekran.x and olcek * kisa <= panel.position.y, "arena üst alana sığmalı")


# Çok dar, çok geniş ve kareye yakın ekranlarda arena ile sütun/panel üst üste binmemeli.
func test_uc_ekran_oranlarinda_cakisma_yok() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(500, 1200), Vector2(800, 760), Vector2(760, 800), Vector2(2400, 800)]:
		var m: Dictionary = y.menu(ekran)
		var sutun: Rect2 = m["sutun"]
		var merkez: Vector2 = m["arena_merkez"]
		var yaricap: float = m["arena_olcek"] * minf(ekran.x, ekran.y) * 0.5
		var arena_kutusu := Rect2(merkez - Vector2.ONE * yaricap, Vector2.ONE * yaricap * 2.0)
		dogrula(not sutun.intersects(arena_kutusu), "%s ekranda arena ile sütun çakışmamalı" % ekran)
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(arena_kutusu), "%s ekranda arena ekran içinde kalmalı" % ekran)


func test_gecis_uclari_ve_yonu() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	var m: Dictionary = y.menu(ekran)
	var g0: Dictionary = y.gecis(0.0, ekran)
	var g5: Dictionary = y.gecis(0.5, ekran)
	var g1: Dictionary = y.gecis(1.0, ekran)
	dogrula(is_equal_approx(g0["olcek"], m["arena_olcek"]), "p=0 ölçek menü ölçeği olmalı")
	dogrula(g0["merkez"].is_equal_approx(m["arena_merkez"]), "p=0 merkez menü merkezi olmalı")
	dogrula(is_equal_approx(g0["sutun_alfa"], 1.0), "p=0 sütun tam görünür olmalı")
	dogrula(is_equal_approx(g1["olcek"], 1.0), "p=1 ölçek 1 olmalı")
	dogrula(g1["merkez"].is_equal_approx(ekran / 2.0), "p=1 merkez ekran ortası olmalı")
	dogrula(is_equal_approx(g1["sutun_alfa"], 0.0), "p=1 sütun alfası 0 olmalı")
	dogrula(g0["olcek"] < g5["olcek"] and g5["olcek"] < g1["olcek"], "ölçek p ile artmalı")
	dogrula(g0["sutun_alfa"] > g5["sutun_alfa"] and g5["sutun_alfa"] > g1["sutun_alfa"], "sütun alfası p ile azalmalı")
	# Kübik yavaşlayan eğri: p=0.5'te yolun 1 - 0.5^3 = 0.875'i alınmış olmalı.
	dogrula(is_equal_approx(g5["sutun_alfa"], 0.125), "kübik eğride p=0.5 alfa 0.125 olmalı, %s" % g5["sutun_alfa"])
	dogrula(g1["sutun_kayma"].x > 0.0, "yatayda sütun sağa kaymalı")
	var gd1: Dictionary = y.gecis(1.0, Vector2(800, 1280))
	dogrula(gd1["sutun_kayma"].y > 0.0, "dikeyde panel aşağı kaymalı")


func test_dunya_donusumu() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	dogrula(y.dunya_donusumu(ekran, ekran / 2.0, 1.0) == Transform2D.IDENTITY, "tam ekran dönüşümü birim olmalı")
	var m: Dictionary = y.menu(ekran)
	var t: Transform2D = y.dunya_donusumu(ekran, m["arena_merkez"], m["arena_olcek"])
	dogrula((t * (ekran / 2.0)).is_equal_approx(m["arena_merkez"]), "ekran ortası arena merkezine taşınmalı")
	dogrula(is_equal_approx(t.get_scale().x, m["arena_olcek"]), "dönüşüm ölçeği arena ölçeği olmalı")


func test_genis_sutun_normalden_genis_ve_ekranda() -> void:
	var y = _betik()
	if y == null:
		return
	var yatay := Vector2(1280, 800)
	var normal: Dictionary = y.menu(yatay)
	var genis: Dictionary = y.menu(yatay, true)
	var s_normal: Rect2 = normal["sutun"]
	var s_genis: Rect2 = genis["sutun"]
	dogrula(s_genis.size.x > s_normal.size.x, "yatayda geniş sütun normalden geniş olmalı")
	dogrula(Rect2(Vector2.ZERO, yatay).encloses(s_genis), "yatay geniş sütun ekranın içinde olmalı")
	dogrula(not s_genis.has_point(genis["arena_merkez"]), "geniş sütunda da arena merkezi dışarıda olmalı")
	var dikey := Vector2(800, 1280)
	var d_normal: Dictionary = y.menu(dikey)
	var d_genis: Dictionary = y.menu(dikey, true)
	dogrula(d_genis["sutun"].size.y > d_normal["sutun"].size.y, "dikeyde geniş panel normalden yüksek olmalı")
	dogrula(Rect2(Vector2.ZERO, dikey).encloses(d_genis["sutun"]), "dikey geniş panel ekranın içinde olmalı")
	dogrula(not d_genis["sutun"].has_point(d_genis["arena_merkez"]), "dikey geniş panelde arena merkezi dışarıda olmalı")

class_name OkCizim

# 12 ok görünümü: 1 klasik başlangıç ("kalp") + 6 zıt/Nemesis ok (su, sonik, glitch, karadelik, gunes, diken)
# + 5 tematik ok (alev, kristal, reaktor, nova, hilal). Tüm stiller renk bilgisini (kademe 1..4 / beyaz) %100 korur.
# Çizim yerel koordinattadır: ok ucu (0, 0), gövde -X yönüne (kuyruk = -uzunluk) uzanır.

const VARSAYILAN: String = "kalp"
const ZIT_OKLAR: Array[String] = ["su", "sonik", "glitch", "karadelik", "gunes", "diken"]
const SIRA: Array[String] = [
	"kalp",
	"su", "sonik", "glitch", "karadelik", "gunes", "diken",
	"alev", "kristal", "reaktor", "nova", "hilal",
]
const FIYATLAR: Dictionary = {
	"kalp": 0,
	"su": 4, "sonik": 4, "glitch": 5, "karadelik": 5, "gunes": 5, "diken": 4,
	"alev": 3, "kristal": 3, "reaktor": 4, "nova": 4, "hilal": 4,
}
const ISIMA_KATMANI: float = 2.6


static func gecerli_mi(ad: String) -> bool:
	return SIRA.has(ad)


static func zit_mi(ad: String) -> bool:
	return ZIT_OKLAR.has(ad)


static func fiyat(ad: String) -> int:
	return int(FIYATLAR.get(ad, 0))


static func ceviri_anahtari(ad: String) -> String:
	return "OK_" + ad.to_upper()


static func ciz(tuval: CanvasItem, stil: String, uzunluk: float, kalinlik: float, uc: float,
		renk: Color, isima: float, zaman: float) -> void:
	if uzunluk <= 1.0:
		return
	var kuyruk := Vector2(-uzunluk, 0.0)
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * isima
		Isima.cizgi(tuval, kuyruk, Vector2.ZERO, hale, kalinlik * ISIMA_KATMANI * 2.2)
		hale.a = 0.40 * isima
		Isima.parilti(tuval, Vector2(-uc * 0.7, 0.0), uc * 2.4, hale)

	match stil:
		"su":
			_su_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"sonik":
			_sonik_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"glitch":
			_glitch_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"karadelik":
			_karadelik_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"gunes":
			_gunes_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"diken":
			_diken_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"alev":
			_alev_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"kristal":
			_kristal_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"reaktor":
			_reaktor_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"nova":
			_nova_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"hilal":
			_hilal_ciz(tuval, uzunluk, kalinlik, uc, renk)
		_:
			_klasik_ciz(tuval, uzunluk, kalinlik, uc, renk)


static func _klasik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk, 0.0), Vector2(-uc, 0.0), renk, kalinlik, true)
	var bas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.4, -uc * 0.8), Vector2(-uc * 1.4, uc * 0.8),
	])
	tuval.draw_colored_polygon(bas, renk)
	tuval.draw_line(Vector2(-uzunluk * 0.85, 0.0), Vector2(-uc * 0.4, 0.0),
		Color(1.0, 1.0, 1.0, 0.65), maxf(kalinlik * 0.34, 1.0), true)


# --- 6 Zıt (Nemesis) Ok ---

static func _su_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# Akışkan su damlası silüeti (önde dolgun kavis, arkaya süzülen kuyruk).
	var pts := PackedVector2Array()
	var n: int = 12
	var p0 := Vector2.ZERO
	var p1 := Vector2(-uc * 0.25, -uc * 0.72)
	var p2 := Vector2(-uc * 1.15, -uc * 0.76)
	var p3 := Vector2(-uzunluk * 0.98, 0.0)
	for i in n + 1:
		var t: float = float(i) / float(n)
		pts.append(_bezier(p0, p1, p2, p3, t))
	for i in range(n - 1, 0, -1):
		var t: float = float(i) / float(n)
		var b := _bezier(p0, p1, p2, p3, t)
		pts.append(Vector2(b.x, -b.y))
	tuval.draw_colored_polygon(pts, renk)
	# Parlak sıvı ışık yansıması + arkada süzülen su damlacıkları.
	tuval.draw_line(Vector2(-uc * 0.28, -uc * 0.26), Vector2(-uc * 1.15, -uc * 0.16),
		Color(1.0, 1.0, 1.0, 0.85), maxf(kalinlik * 0.34, 1.2), true)
	tuval.draw_circle(Vector2(-uc * 0.18, -uc * 0.10), maxf(kalinlik * 0.22, 1.1), Color.WHITE)
	for k in 3:
		var ph: float = fposmod(zaman * 2.4 + float(k) * 0.33, 1.0)
		var dx: float = -uc * 1.1 - ph * uzunluk * 0.9
		var dy: float = (1.0 if k % 2 == 0 else -1.0) * (kalinlik * 0.85 + sin(ph * PI) * kalinlik * 0.55)
		var dc := renk
		dc.a = (1.0 - ph) * 0.85
		tuval.draw_circle(Vector2(dx, dy), maxf(kalinlik * 0.34 * (1.0 - ph * 0.4), 1.2), dc)


static func _sonik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# 3 iç içe titreşen ses dalgası yayı + ortada frekans çizgisi.
	for k in 3:
		var ox: float = -float(k) * uc * 0.58
		var rr: float = uc * (0.54 + float(k) * 0.30)
		var nab: float = 1.0 + 0.08 * sin(zaman * 22.0 - float(k) * 1.4)
		var c: Color = Color.WHITE if k == 0 else renk
		tuval.draw_arc(Vector2(ox - rr * 0.45, 0.0), rr * nab, -0.78, 0.78, 12, c,
			maxf(kalinlik * (0.78 - float(k) * 0.14), 1.5), true)
	var omurga := PackedVector2Array()
	for i in 9:
		var u: float = float(i) / 8.0
		var x: float = -uc * 0.28 - u * uzunluk * 0.82
		var y: float = (1.0 if i % 2 == 0 else -1.0) * kalinlik * 0.48 * sin(u * PI) * sin(zaman * 28.0)
		omurga.append(Vector2(x, y))
	tuval.draw_polyline(omurga, renk, maxf(kalinlik * 0.55, 1.5), true)


static func _glitch_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	var tit: float = 1.0 if sin(zaman * 34.0) > 0.3 else -1.0
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.62, -uc * 0.76), Vector2(-uc * 0.62, -kalinlik * 0.48),
		Vector2(-uzunluk * 0.88, -kalinlik * 0.48), Vector2(-uzunluk * 0.88, kalinlik * 0.48),
		Vector2(-uc * 0.62, kalinlik * 0.48), Vector2(-uc * 0.62, uc * 0.76),
	])
	# Beyaz kaymış glitch yankısı.
	var yanki := PackedVector2Array()
	yanki.resize(govde.size())
	var kay := Vector2(tit * kalinlik * 0.35, -tit * kalinlik * 0.28)
	for i in govde.size():
		yanki[i] = govde[i] + kay
	tuval.draw_colored_polygon(yanki, Color(1.0, 1.0, 1.0, 0.42))
	tuval.draw_colored_polygon(govde, renk)
	# Arkada kırık piksel blokları.
	for k in 3:
		var bx: float = -uzunluk * 0.92 - float(k) * uzunluk * 0.22
		var by: float = (1.0 if k % 2 == 0 else -1.0) * kalinlik * 0.48 * tit
		var pc := renk
		pc.a = 0.8 - float(k) * 0.2
		tuval.draw_rect(Rect2(Vector2(bx - kalinlik * 0.5, by - kalinlik * 0.35), Vector2(kalinlik, kalinlik * 0.7)), pc)


static func _karadelik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# Dışı parlak kademe renginde, içi simsiyah boşluk çekirdekli mızrak.
	var dis := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.92, -uc * 0.78), Vector2(-uzunluk, 0.0), Vector2(-uc * 0.92, uc * 0.78),
	])
	tuval.draw_colored_polygon(dis, renk)
	var ic := PackedVector2Array([
		Vector2(-uc * 0.26, 0.0), Vector2(-uc * 0.88, -uc * 0.46), Vector2(-uzunluk * 0.78, 0.0), Vector2(-uc * 0.88, uc * 0.46),
	])
	tuval.draw_colored_polygon(ic, Color("#050510"))
	var kapali := ic.duplicate()
	kapali.append(ic[0])
	tuval.draw_polyline(kapali, Color(1.0, 1.0, 1.0, 0.80), maxf(kalinlik * 0.20, 1.0), true)
	# Etrafında dönen eğik olay ufku halkası.
	var m := Vector2(-uc * 0.78, 0.0)
	var halka := PackedVector2Array()
	var ang: float = zaman * 3.5
	for i in 17:
		var a: float = TAU * float(i) / 16.0
		halka.append(m + Vector2(cos(a) * uc * 0.65, sin(a) * uc * 0.24).rotated(ang))
	tuval.draw_polyline(halka, renk, maxf(kalinlik * 0.26, 1.2), true)


static func _gunes_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.72, -uc * 0.42), Vector2(-uc * 0.55, -uc * 0.94),
		Vector2(-uc * 1.02, -uc * 0.45), Vector2(-uzunluk, -kalinlik * 0.30), Vector2(-uzunluk, kalinlik * 0.30),
		Vector2(-uc * 1.02, uc * 0.45), Vector2(-uc * 0.55, uc * 0.94), Vector2(-uc * 0.72, uc * 0.42),
	])
	tuval.draw_colored_polygon(govde, renk)
	tuval.draw_line(Vector2(-uc * 0.15, 0.0), Vector2(-uzunluk * 0.88, 0.0), Color.WHITE, maxf(kalinlik * 0.45, 1.3), true)
	tuval.draw_circle(Vector2(-uc * 0.72, 0.0), maxf(uc * 0.22, 1.5), Color.WHITE)


static func _diken_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.35, -uc * 0.84), Vector2(-uc * 0.95, -kalinlik * 0.36),
		Vector2(-uzunluk * 0.52, -kalinlik * 0.36), Vector2(-uzunluk * 0.64, -uc * 0.54),
		Vector2(-uzunluk * 0.68, -kalinlik * 0.30), Vector2(-uzunluk, -kalinlik * 0.26),
		Vector2(-uzunluk * 0.88, 0.0), Vector2(-uzunluk, kalinlik * 0.26),
		Vector2(-uzunluk * 0.68, kalinlik * 0.30), Vector2(-uzunluk * 0.64, uc * 0.54),
		Vector2(-uzunluk * 0.52, kalinlik * 0.36), Vector2(-uc * 0.95, kalinlik * 0.36),
		Vector2(-uc * 1.35, uc * 0.84),
	])
	tuval.draw_colored_polygon(govde, renk)
	tuval.draw_line(Vector2(-uc * 0.12, 0.0), Vector2(-uzunluk * 0.85, 0.0),
		Color(1.0, 1.0, 1.0, 0.72), maxf(kalinlik * 0.24, 1.0), true)


# --- 5 Tematik Ok ---

static func _alev_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.12, -uc * 0.88), Vector2(-uc * 0.78, -uc * 0.26),
		Vector2(-uzunluk, -kalinlik * 0.38), Vector2(-uzunluk * 0.86, 0.0), Vector2(-uzunluk, kalinlik * 0.38),
		Vector2(-uc * 0.78, uc * 0.26), Vector2(-uc * 1.12, uc * 0.88),
	])
	tuval.draw_colored_polygon(govde, renk)
	var ic := PackedVector2Array([
		Vector2(-uc * 0.16, 0.0), Vector2(-uc * 0.85, -uc * 0.28), Vector2(-uzunluk * 0.65, 0.0), Vector2(-uc * 0.85, uc * 0.28),
	])
	tuval.draw_colored_polygon(ic, Color(1.0, 1.0, 1.0, 0.82))


static func _kristal_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var elmas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.96, -uc * 0.64), Vector2(-uzunluk * 0.96, 0.0), Vector2(-uc * 0.96, uc * 0.64),
	])
	tuval.draw_colored_polygon(elmas, renk)
	var ust_faset := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.96, -uc * 0.64), Vector2(-uzunluk * 0.86, 0.0),
	])
	tuval.draw_colored_polygon(ust_faset, Color(1.0, 1.0, 1.0, 0.35))
	tuval.draw_line(Vector2.ZERO, Vector2(-uzunluk * 0.90, 0.0), Color(1.0, 1.0, 1.0, 0.85), maxf(kalinlik * 0.22, 1.0), true)


static func _reaktor_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk * 0.95, 0.0), Vector2(-kalinlik * 0.5, 0.0), renk, kalinlik * 1.45, true)
	tuval.draw_circle(Vector2(-kalinlik * 0.5, 0.0), kalinlik * 0.72, renk)
	tuval.draw_line(Vector2(-uc * 0.55, -uc * 0.56), Vector2(-uzunluk * 0.72, -uc * 0.56), renk, maxf(kalinlik * 0.36, 1.2), true)
	tuval.draw_line(Vector2(-uc * 0.55, uc * 0.56), Vector2(-uzunluk * 0.72, uc * 0.56), renk, maxf(kalinlik * 0.36, 1.2), true)
	tuval.draw_line(Vector2(-uzunluk * 0.78, 0.0), Vector2(-kalinlik * 0.4, 0.0), Color.WHITE, maxf(kalinlik * 0.56, 1.4), true)


static func _nova_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	var kuyruk := PackedVector2Array([
		Vector2(-uc * 0.3, -kalinlik * 0.45), Vector2(-uzunluk * 1.04, 0.0), Vector2(-uc * 0.3, kalinlik * 0.45),
	])
	tuval.draw_colored_polygon(kuyruk, renk)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.48, 0.0), uc * 0.88, renk)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.48, 0.0), uc * 0.46, Color(1.0, 1.0, 1.0, 0.95))
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uzunluk * 0.92, sin(zaman * 12.0) * kalinlik * 0.7), uc * 0.26, Color(1.0, 1.0, 1.0, 0.78))


static func _hilal_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk, 0.0), Vector2(-uc * 0.4, 0.0), renk, kalinlik * 0.88, true)
	var bas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.90, -uc * 0.88), Vector2(-uc * 1.45, -uc * 0.95),
		Vector2(-uc * 0.95, 0.0), Vector2(-uc * 1.45, uc * 0.95), Vector2(-uc * 0.90, uc * 0.88),
	])
	tuval.draw_colored_polygon(bas, renk)
	var tuy_k: float = maxf(kalinlik * 0.52, 1.3)
	tuval.draw_line(Vector2(-uzunluk * 0.82, 0.0), Vector2(-uzunluk * 1.14, -uc * 0.58), renk, tuy_k, true)
	tuval.draw_line(Vector2(-uzunluk * 0.82, 0.0), Vector2(-uzunluk * 1.14, uc * 0.58), renk, tuy_k, true)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.45, 0.0), uc * 0.34, Color(1.0, 1.0, 1.0, 0.90))


static func _bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3

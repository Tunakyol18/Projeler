class_name Logo
extends Control

# TheShield logosu (Neon Arma Kalkan):
# Cam dokulu altıgen enerji kalkanı, tam merkezde yumuşak uçlu parlak cam kalp ve tepe yıldızı.
# Yanında Archivo Black ile "THE" (yazi) + "SHIELD" (kalkan). Renkler yalnızca Tema'dan.

const KALP_NOKTA_SAYISI := 44
const KALKAN_KALINLIK_ORANI := 0.043


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)


# İşaretin saf geometrisi (k = kenar uzunluğu, [0, k] × [0, k] kutusu içinde).
# Hem _draw() hem SVG uygulama ikonu üreticisi bu tek kaynaktan çizer.
static func isaret(k: float) -> Dictionary:
	var merkez := Vector2(0.5 * k, 0.5 * k)
	var kalinlik := k * KALKAN_KALINLIK_ORANI
	var kalkan := _kalkan_noktalari(k)
	var cam_yansima := _cam_yansima_noktalari(k)
	var kalp := _kalp_noktalari(Vector2(0.5 * k, 0.505 * k), 0.18 * k)
	var tepe_yildiz_merkez := Vector2(0.5 * k, 0.125 * k)
	var tepe_yildiz := _yildiz_noktalari(tepe_yildiz_merkez, 0.056 * k)
	return {
		"merkez": merkez,
		"kalinlik": kalinlik,
		"kalkan": kalkan,
		"cam_yansima": cam_yansima,
		"kalp": kalp,
		"tepe_yildiz": tepe_yildiz,
		"tepe_yildiz_merkez": tepe_yildiz_merkez,
		"kalp_parlama": [Vector2(0.435 * k, 0.445 * k), 0.036 * k, 0.020 * k],
		"kalp_nokta": [Vector2(0.460 * k, 0.418 * k), 0.012 * k],
	}


static func _kalkan_noktalari(k: float) -> PackedVector2Array:
	var s := k / 256.0
	var p_tepe := Vector2(128.0, 32.0) * s
	var p_sag_ust := Vector2(208.0, 64.0) * s
	var p_sag_orta := Vector2(198.0, 144.0) * s
	var p_alt := Vector2(128.0, 226.0) * s
	var p_sol_orta := Vector2(58.0, 144.0) * s
	var p_sol_ust := Vector2(48.0, 64.0) * s
	var noktalar := PackedVector2Array([p_tepe, p_sag_ust, p_sag_orta])
	var adim := 12
	for i in range(1, adim + 1):
		var t := float(i) / float(adim)
		noktalar.append(_bezier(p_sag_orta, Vector2(192.0, 184.0) * s, Vector2(166.0, 210.0) * s, p_alt, t))
	for i in range(1, adim + 1):
		var t := float(i) / float(adim)
		noktalar.append(_bezier(p_alt, Vector2(90.0, 210.0) * s, Vector2(64.0, 184.0) * s, p_sol_orta, t))
	noktalar.append(p_sol_ust)
	return noktalar


static func _cam_yansima_noktalari(k: float) -> PackedVector2Array:
	var s := k / 256.0
	var p_ust := Vector2(128.0, 46.0) * s
	var p_alt := Vector2(128.0, 210.0) * s
	var p_sol_orta := Vector2(68.0, 140.0) * s
	var p_sol_ust := Vector2(60.0, 72.0) * s
	var noktalar := PackedVector2Array([p_sol_ust, p_ust, p_alt])
	var adim := 10
	for i in range(1, adim + 1):
		var t := float(i) / float(adim)
		noktalar.append(_bezier(p_alt, Vector2(96.0, 196.0) * s, Vector2(74.0, 174.0) * s, p_sol_orta, t))
	return noktalar


static func _kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	var s := yaricap / 50.0
	var p_alt := Vector2(0.0, 40.0)
	var p_tepe := Vector2(0.0, -17.0)
	var noktalar := PackedVector2Array()
	var adim := 11
	for i in adim:
		var t := float(i) / float(adim)
		noktalar.append(merkez + _bezier(p_alt, Vector2(-50.0, 18.0), Vector2(-54.0, -34.0), Vector2(-23.0, -38.0), t) * s)
	for i in adim:
		var t := float(i) / float(adim)
		noktalar.append(merkez + _bezier(Vector2(-23.0, -38.0), Vector2(-7.0, -40.0), Vector2(0.0, -22.0), p_tepe, t) * s)
	for i in adim:
		var t := float(i) / float(adim)
		noktalar.append(merkez + _bezier(p_tepe, Vector2(0.0, -22.0), Vector2(7.0, -40.0), Vector2(23.0, -38.0), t) * s)
	for i in adim:
		var t := float(i) / float(adim)
		noktalar.append(merkez + _bezier(Vector2(23.0, -38.0), Vector2(54.0, -34.0), Vector2(50.0, 18.0), p_alt, t) * s)
	return noktalar


static func _yildiz_noktalari(merkez: Vector2, r: float) -> PackedVector2Array:
	var ic := r * 0.28
	return PackedVector2Array([
		merkez + Vector2(0.0, -r), merkez + Vector2(ic, -ic),
		merkez + Vector2(r, 0.0), merkez + Vector2(ic, ic),
		merkez + Vector2(0.0, r), merkez + Vector2(-ic, ic),
		merkez + Vector2(-r, 0.0), merkez + Vector2(-ic, -ic),
	])


static func _bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var font := ArayuzStil.BASLIK_FONTU
	var k := size.y
	var yazi_boy := maxi(int(k * 0.38), 12)
	var w_the := font.get_string_size("THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
	var w_shield := font.get_string_size("SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
	var ara := k * 0.05
	var kelime_arasi := k * 0.06
	var toplam := k + ara + w_the + kelime_arasi + w_shield
	if toplam > size.x:
		var oran := size.x / toplam
		k *= oran
		yazi_boy = maxi(int(k * 0.38), 12)
		w_the = font.get_string_size("THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
		w_shield = font.get_string_size("SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
		ara = k * 0.05
		kelime_arasi = k * 0.06
		toplam = k + ara + w_the + kelime_arasi + w_shield

	var x0 := (size.x - toplam) * 0.5
	var y0 := (size.y - k) * 0.5
	_isareti_ciz(Vector2(x0, y0), k)

	var yazi_x := x0 + k + ara
	var y_taban := (size.y + font.get_ascent(yazi_boy) - font.get_descent(yazi_boy)) * 0.5
	draw_string(font, Vector2(yazi_x, y_taban), "THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("yazi"))
	draw_string(font, Vector2(yazi_x + w_the + kelime_arasi, y_taban), "SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("kalkan"))


func _isareti_ciz(kayma: Vector2, k: float) -> void:
	var s := isaret(k)
	var isima := Tema.efekt("isima")
	var kalkan_rengi := Tema.renk("kalkan")
	var kalinlik: float = float(s["kalinlik"])

	var kalkan := _kaydir(s["kalkan"], kayma)
	var kalkan_kapali := kalkan.duplicate()
	kalkan_kapali.append(kalkan[0])

	var cam_dolgu := Color(kalkan_rengi.r, kalkan_rengi.g, kalkan_rengi.b, 0.10)
	draw_colored_polygon(kalkan, cam_dolgu)
	draw_colored_polygon(_kaydir(s["cam_yansima"], kayma), Color(1.0, 1.0, 1.0, 0.07))

	if isima > 0.0:
		var hale := kalkan_rengi
		hale.a = 0.34 * isima
		for i in kalkan_kapali.size() - 1:
			Isima.cizgi(self, kalkan_kapali[i], kalkan_kapali[i + 1], hale, kalinlik * 2.4)
	draw_polyline(kalkan_kapali, kalkan_rengi, kalinlik, true)

	var kalp_rengi := Tema.renk("kalp")
	var merkez: Vector2 = Vector2(s["merkez"]) + kayma
	if isima > 0.0:
		var kh := kalp_rengi
		kh.a = 0.42 * isima
		Isima.parilti(self, merkez, 0.28 * k, kh)
	var kalp := _kaydir(s["kalp"], kayma)
	draw_colored_polygon(kalp, kalp_rengi)
	var kalp_kapali := kalp.duplicate()
	kalp_kapali.append(kalp[0])
	draw_polyline(kalp_kapali, Color(1.0, 1.0, 1.0, 0.45), maxf(kalinlik * 0.22, 1.2), true)

	var nokta: Array = s["kalp_nokta"]
	draw_circle(Vector2(nokta[0]) + kayma, float(nokta[1]), Color(1.0, 1.0, 1.0, 0.85))
	draw_colored_polygon(_kaydir(s["tepe_yildiz"], kayma), Tema.renk("ok"))


static func _kaydir(noktalar: PackedVector2Array, kayma: Vector2) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(noktalar.size())
	for i in noktalar.size():
		sonuc[i] = noktalar[i] + kayma
	return sonuc

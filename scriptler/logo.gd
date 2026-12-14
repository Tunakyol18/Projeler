class_name Logo
extends Control

# TheShield logosu (A2 — Arena Izgarası & Sekme):
# Fasetli Ruh Kristali, uçlara doğru incelen oyun kalkanı yayı, iki keskin sekme çizgisi ve
# çarpışma anında kırılan ok. Yanında başlık fontuyla "THE" (yazi) + "SHIELD" (kalkan).
# Renkler yalnızca Tema'dan; geometri hem _draw() hem res://araclar/ikon_uret.gd için tek kaynak.

const YAY_ADIM := 44
const YAY_BAS_DERECE := -74.0
const YAY_BIT_DERECE := 74.0
const YAY_IC_BAS_DERECE := -56.0
const YAY_IC_BIT_DERECE := 56.0
const OK_KIRILMA_DERECE := -20.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)


# İşaretin saf geometrisi (k = kenar uzunluğu, [0, k] × [0, k] kutusu içinde).
# Hem _draw() hem SVG uygulama ikonu üreticisi bu tek kaynaktan çizer.
static func isaret(k: float) -> Dictionary:
	var s: float = k / 432.0
	var merkez := Vector2(148.0, 216.0) * s
	var rx: float = 38.0 * s
	var ry: float = 52.0 * s

	var ust := merkez + Vector2(0.0, -ry)
	var sag := merkez + Vector2(rx, 0.0)
	var alt := merkez + Vector2(0.0, ry)
	var sol := merkez + Vector2(-rx, 0.0)
	var i_ust := merkez + Vector2(0.0, -ry * 0.48)
	var i_sag := merkez + Vector2(rx * 0.44, 0.0)
	var i_alt := merkez + Vector2(0.0, ry * 0.48)
	var i_sol := merkez + Vector2(-rx * 0.44, 0.0)

	var ok_yerel := PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(50.0, -28.0), Vector2(38.0, -9.0),
		Vector2(62.0, -9.0), Vector2(54.0, 9.0), Vector2(38.0, 9.0), Vector2(50.0, 28.0),
	])
	var ok_bas := _donusumle(ok_yerel, Vector2(266.0, 213.0) * s, deg_to_rad(OK_KIRILMA_DERECE), s)

	return {
		"merkez": merkez,
		"izgara_adim": 54.0 * s,
		"sekme_kalinlik": 4.5 * s,
		"kristal": PackedVector2Array([ust, sag, alt, sol]),
		"kristal_parlak": PackedVector2Array([ust, i_sag, i_ust, sol]),
		"kristal_koyu": PackedVector2Array([sag, alt, i_alt, i_sag]),
		"kristal_orta": PackedVector2Array([sol, i_sol, i_alt, alt]),
		"kristal_ic": PackedVector2Array([i_ust, i_sag, i_alt, i_sol]),
		"kalkan": _incelen_yay(merkez, 94.0 * s, YAY_BAS_DERECE, YAY_BIT_DERECE, 34.0 * s, 0.08),
		"kalkan_ic": _incelen_yay(merkez, 94.0 * s, YAY_IC_BAS_DERECE, YAY_IC_BIT_DERECE, 7.0 * s, 0.05),
		"sekme_ust": PackedVector2Array([Vector2(258.0, 184.0) * s, Vector2(274.0, 164.0) * s]),
		"sekme_alt": PackedVector2Array([Vector2(258.0, 248.0) * s, Vector2(274.0, 268.0) * s]),
		"ok_govde": PackedVector2Array([
			Vector2(334.0, 207.0) * s, Vector2(386.0, 207.0) * s,
			Vector2(386.0, 225.0) * s, Vector2(326.0, 225.0) * s,
		]),
		"ok_bas": ok_bas,
	}


static func _incelen_yay(merkez: Vector2, r: float, bas_deg: float, bit_deg: float,
		max_kalinlik: float, min_oran: float) -> PackedVector2Array:
	var b1: float = deg_to_rad(bas_deg)
	var b2: float = deg_to_rad(bit_deg)
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in YAY_ADIM + 1:
		var u: float = float(i) / float(YAY_ADIM)
		var a: float = lerpf(b1, b2, u)
		var sin_u: float = sin(u * PI)
		var yarim_k: float = max_kalinlik * (min_oran + (1.0 - min_oran) * pow(sin_u, 0.72)) * 0.5
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * (r + yarim_k))
		ic.append(merkez + yon * (r - yarim_k))
	ic.reverse()
	dis.append_array(ic)
	return dis


static func _donusumle(noktalar: PackedVector2Array, merkez: Vector2, aci: float, olcek: float) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(noktalar.size())
	for i in noktalar.size():
		sonuc[i] = merkez + (noktalar[i] * olcek).rotated(aci)
	return sonuc


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var k: float = size.y
	var yazi_boy: int = maxi(int(k * 0.38), 12)
	var w_the: float = font.get_string_size("THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
	var w_shield: float = font.get_string_size("SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
	var ara: float = k * 0.05
	var kelime_arasi: float = k * 0.06
	var toplam: float = k + ara + w_the + kelime_arasi + w_shield
	if toplam > size.x:
		var oran: float = size.x / toplam
		k *= oran
		yazi_boy = maxi(int(k * 0.38), 12)
		w_the = font.get_string_size("THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
		w_shield = font.get_string_size("SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
		ara = k * 0.05
		kelime_arasi = k * 0.06
		toplam = k + ara + w_the + kelime_arasi + w_shield

	var x0: float = (size.x - toplam) * 0.5
	var y0: float = (size.y - k) * 0.5
	_isareti_ciz(Vector2(x0, y0), k)

	var yazi_x: float = x0 + k + ara
	var y_taban: float = (size.y + font.get_ascent(yazi_boy) - font.get_descent(yazi_boy)) * 0.5
	draw_string(font, Vector2(yazi_x, y_taban), "THE", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("yazi"))
	draw_string(font, Vector2(yazi_x + w_the + kelime_arasi, y_taban), "SHIELD", HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("kalkan"))


func _isareti_ciz(kayma: Vector2, k: float) -> void:
	var s: Dictionary = isaret(k)
	var kristal_ana: Color = Tema.renk("mavi_ok")
	var kristal_acik: Color = Tema.renk("mavi_ok_cekirdek")
	var kristal_koyu: Color = kristal_ana.darkened(0.45)
	var kalkan_rengi: Color = Tema.renk("kalkan")
	var ok_rengi: Color = Tema.renk("siradaki_ok")
	var beyaz: Color = Tema.renk("ok")

	# Fasetli Ruh Kristali
	draw_colored_polygon(_kaydir(s["kristal"], kayma), kristal_ana)
	draw_colored_polygon(_kaydir(s["kristal_parlak"], kayma), Color(kristal_acik.r, kristal_acik.g, kristal_acik.b, 0.55))
	draw_colored_polygon(_kaydir(s["kristal_koyu"], kayma), Color(kristal_koyu.r, kristal_koyu.g, kristal_koyu.b, 0.65))
	draw_colored_polygon(_kaydir(s["kristal_orta"], kayma), Color(kristal_koyu.r, kristal_koyu.g, kristal_koyu.b, 0.35))
	draw_colored_polygon(_kaydir(s["kristal_ic"], kayma), Color(kristal_acik.r, kristal_acik.g, kristal_acik.b, 0.72))

	# İncelen oyun kalkanı yayı + keskin iç ışık şeridi
	draw_colored_polygon(_kaydir(s["kalkan"], kayma), kalkan_rengi)
	draw_colored_polygon(_kaydir(s["kalkan_ic"], kayma), Color(beyaz.r, beyaz.g, beyaz.b, 0.72))

	# İki keskin geometrik sekme çizgisi
	var sekme_k: float = maxf(float(s["sekme_kalinlik"]), 1.2)
	var su: PackedVector2Array = _kaydir(s["sekme_ust"], kayma)
	var sa: PackedVector2Array = _kaydir(s["sekme_alt"], kayma)
	draw_line(su[0], su[1], beyaz, sekme_k, true)
	draw_line(sa[0], sa[1], beyaz, sekme_k, true)

	# Kırılan ok
	draw_colored_polygon(_kaydir(s["ok_govde"], kayma), ok_rengi)
	draw_colored_polygon(_kaydir(s["ok_bas"], kayma), ok_rengi)


static func _kaydir(noktalar: PackedVector2Array, kayma: Vector2) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(noktalar.size())
	for i in noktalar.size():
		sonuc[i] = noktalar[i] + kayma
	return sonuc

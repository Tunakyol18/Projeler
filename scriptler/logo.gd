class_name Logo
extends Control

# TheShield logosu (PLAN.md §17.3–17.4, İşaret A):
# Çaprazdan gelen ok kalkan yayına çarpıp ikiye kırılır, kıvılcımlar saçılır; altında kalp.
# Yanında Archivo Black ile "THE" (yazi) + "SHIELD" (kalkan). Renkler yalnızca Tema'dan.

const KALP_NOKTA_SAYISI := 40
const YAY_NOKTA_SAYISI := 32
const CARPISMA_ACISI := -PI / 4.0      # Sağ-üst çapraz (−45°).
const YAY_YARIM_ACISI := deg_to_rad(50.0)
const OK_KALINLIK_ORANI := 0.036
const KIVILCIM_KALINLIK_ORANI := 0.022


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)


# İşaretin saf geometrisi (k = kenar uzunluğu, [0, k] × [0, k] kutusu içinde).
# Hem _draw() hem SVG uygulama ikonu üreticisi bu tek kaynaktan çizer.
static func isaret(k: float) -> Dictionary:
	var merkez := Vector2(0.38 * k, 0.62 * k)
	var yaricap := 0.245 * k
	var kalinlik := 0.062 * k
	var bas_aci := CARPISMA_ACISI - YAY_YARIM_ACISI
	var son_aci := CARPISMA_ACISI + YAY_YARIM_ACISI

	var kalp := _kalp_noktalari(merkez, 0.135 * k)

	var geri := Vector2.from_angle(CARPISMA_ACISI)
	var dik := Vector2(-geri.y, geri.x)
	var dis_yaricap := yaricap + kalinlik * 0.5
	var p_uc := merkez + geri * (dis_yaricap + 0.018 * k)

	var uc_boy := 0.082 * k
	var uc_en := 0.052 * k
	var uc := PackedVector2Array([
		p_uc,
		p_uc + geri * uc_boy + dik * uc_en,
		p_uc + geri * uc_boy - dik * uc_en,
	])

	# Gövde ikiye kırılıp ters açılara savrulur; aralarında belirgin kırık boşluk vardır.
	var p1_a := p_uc + geri * (uc_boy * 0.92) + dik * (0.012 * k)
	var p1_b := p1_a + Vector2.from_angle(CARPISMA_ACISI + 0.24) * (0.108 * k)
	var p2_a := p1_b + geri * (0.046 * k) - dik * (0.034 * k)
	var p2_b := p2_a + Vector2.from_angle(CARPISMA_ACISI - 0.28) * (0.105 * k)
	var ok_parcalari := [
		[p1_a, p1_b],
		[p2_a, p2_b],
	]

	# Çarpışma noktasından iki yana fırlayan 4 kıvılcım.
	var kivilcimlar := [
		[p_uc + dik * (0.045 * k) + geri * (0.015 * k), p_uc + dik * (0.125 * k) + geri * (0.038 * k)],
		[p_uc + dik * (0.060 * k) + geri * (0.055 * k), p_uc + dik * (0.120 * k) + geri * (0.112 * k)],
		[p_uc - dik * (0.045 * k) + geri * (0.015 * k), p_uc - dik * (0.125 * k) + geri * (0.038 * k)],
		[p_uc - dik * (0.060 * k) + geri * (0.055 * k), p_uc - dik * (0.120 * k) + geri * (0.112 * k)],
	]

	return {
		"kalp": kalp,
		"yay": [merkez, yaricap, bas_aci, son_aci, kalinlik],
		"ok_parcalari": ok_parcalari,
		"uc": uc,
		"kivilcimlar": kivilcimlar,
	}


static func _kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	var olcek := yaricap / 17.0
	for i in KALP_NOKTA_SAYISI:
		var t := TAU * i / KALP_NOKTA_SAYISI
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		noktalar.append(merkez + Vector2(x, -y - 2.5) * olcek)
	return noktalar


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
	var yay: Array = s["yay"]
	var merkez: Vector2 = yay[0] + kayma
	var yaricap: float = yay[1]
	var bas_aci: float = yay[2]
	var son_aci: float = yay[3]
	var kalinlik: float = yay[4]

	var kalp_noktalari := PackedVector2Array()
	for p: Vector2 in s["kalp"]:
		kalp_noktalari.append(p + kayma)
	draw_colored_polygon(kalp_noktalari, Tema.renk("kalp"))

	var kalkan_rengi := Tema.renk("kalkan")
	if isima > 0.0:
		var hale := kalkan_rengi
		hale.a = 0.4 * isima
		Isima.yay(self, merkez, yaricap, bas_aci - 0.1, son_aci + 0.1, YAY_NOKTA_SAYISI, hale, kalinlik * 2.6)
	draw_arc(merkez, yaricap, bas_aci, son_aci, YAY_NOKTA_SAYISI, kalkan_rengi, kalinlik, true)

	var ok_rengi := Tema.renk("ok")
	var ok_kalinlik := k * OK_KALINLIK_ORANI
	for parca in s["ok_parcalari"]:
		var a: Vector2 = parca[0] + kayma
		var b: Vector2 = parca[1] + kayma
		draw_line(a, b, ok_rengi, ok_kalinlik, true)
	var uc_noktalari := PackedVector2Array()
	for p: Vector2 in s["uc"]:
		uc_noktalari.append(p + kayma)
	draw_colored_polygon(uc_noktalari, ok_rengi)

	var kivilcim_rengi := Tema.renk("siradaki_ok")
	var kiv_kalinlik := k * KIVILCIM_KALINLIK_ORANI
	for kiv in s["kivilcimlar"]:
		var a: Vector2 = kiv[0] + kayma
		var b: Vector2 = kiv[1] + kayma
		if isima > 0.0:
			var kh := kivilcim_rengi
			kh.a = 0.55 * isima
			Isima.cizgi(self, a, b, kh, kiv_kalinlik * 2.8)
		draw_line(a, b, kivilcim_rengi, kiv_kalinlik, true)

class_name KenarUyarisi
extends Control

# Boss'un son aşamasında ekran kenarlarında titreyen uyarı çerçevesi (tasarım §7).
# Kalınlık kısa kenarın %2'si × güç; renk temadan ("uyari"), ışıma açıksa yumuşak şerit.

const KALINLIK_ORANI := 0.02
const TITREME_HIZI := 18.0
const TABAN_ALFA := 0.45
const TITREME_ALFA := 0.35

var guc := 0.0:
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, guc):
			guc = k
			visible = guc > 0.0
			queue_redraw()

var _zaman := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


static func cerceve_kalinligi(kisa_kenar: float, guc_: float) -> float:
	return kisa_kenar * KALINLIK_ORANI * clampf(guc_, 0.0, 1.0)


func _process(delta: float) -> void:
	if guc <= 0.0:
		return
	_zaman += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0 or guc <= 0.0:
		return
	var s := minf(size.x, size.y)
	var kalinlik := cerceve_kalinligi(s, guc)
	if kalinlik <= 0.0:
		return
	var alfa := clampf(guc * (TABAN_ALFA + TITREME_ALFA * sin(_zaman * TITREME_HIZI)), 0.0, 1.0)
	var renk := Tema.renk("uyari")
	renk.a = alfa
	var isima := Tema.efekt("isima")
	if isima > 0.0:
		var hale := renk
		hale.a = alfa * 0.55 * isima
		var d := kalinlik * 2.5
		Isima.cizgi(self, Vector2(0.0, d * 0.5), Vector2(size.x, d * 0.5), hale, d)
		Isima.cizgi(self, Vector2(0.0, size.y - d * 0.5), Vector2(size.x, size.y - d * 0.5), hale, d)
		Isima.cizgi(self, Vector2(d * 0.5, 0.0), Vector2(d * 0.5, size.y), hale, d)
		Isima.cizgi(self, Vector2(size.x - d * 0.5, 0.0), Vector2(size.x - d * 0.5, size.y), hale, d)
	draw_rect(Rect2(0.0, 0.0, size.x, kalinlik), renk)
	draw_rect(Rect2(0.0, size.y - kalinlik, size.x, kalinlik), renk)
	draw_rect(Rect2(0.0, kalinlik, kalinlik, size.y - kalinlik * 2.0), renk)
	draw_rect(Rect2(size.x - kalinlik, kalinlik, kalinlik, size.y - kalinlik * 2.0), renk)

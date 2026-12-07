class_name KilitSimgesi
extends Control

# Kodla çizilen küçük asma kilit (PLAN.md §20): kilitli kademe butonlarının köşesinde; çizimi
# SaldiriGorseli de kullanır. Renk Tema "yazi".

const GOVDE := Rect2(-0.36, -0.05, 0.72, 0.55)   # Boya göre, merkeze göre.
const HALKA_YARICAP := 0.22
const HALKA_MERKEZ_Y := -0.05
const KALINLIK := 0.1
const ALFA := 0.85


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var renk := Tema.renk("yazi")
	renk.a *= ALFA
	ciz(self, size / 2.0, minf(size.x, size.y), renk)


# merkez çevresinde boy büyüklüğünde kilit.
static func ciz(ci: CanvasItem, merkez: Vector2, boy: float, renk: Color) -> void:
	var govde := Rect2(merkez + GOVDE.position * boy, GOVDE.size * boy)
	ci.draw_arc(merkez + Vector2(0.0, HALKA_MERKEZ_Y * boy), HALKA_YARICAP * boy, PI, TAU, 16, renk, KALINLIK * boy, true)
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = renk
	kutu.set_corner_radius_all(int(0.08 * boy))
	kutu.anti_aliasing = true
	ci.draw_style_box(kutu, govde)

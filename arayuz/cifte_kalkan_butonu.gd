extends Button

# Sağ alttaki çifte kalkan butonu: kalbin iki yanında karşılıklı iki yay, kodla çizilir.
# Hak varken tam parlak ve basılabilir; hak yokken soluk ve devre dışı.

const SOLUK := 0.25
const YAY_ACISI := PI / 2.0

var hazir := false:
	set(deger):
		hazir = deger
		disabled = not deger
		queue_redraw()


func _ready() -> void:
	text = ""
	disabled = true
	for durum in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(durum, StyleBoxEmpty.new())


func _draw() -> void:
	var renk := Tema.renk("kalkan")
	renk.a = 1.0 if hazir else SOLUK
	var merkez := size / 2.0
	var yaricap := minf(size.x, size.y) * 0.32
	var kalinlik := minf(size.x, size.y) * 0.09
	for aci in [0.0, PI]:
		draw_arc(merkez, yaricap, aci - YAY_ACISI / 2.0, aci + YAY_ACISI / 2.0, 16, renk, kalinlik, true)
	var nokta := Tema.renk("kalp")
	nokta.a = renk.a
	draw_circle(merkez, yaricap * 0.3, nokta, true, -1.0, true)

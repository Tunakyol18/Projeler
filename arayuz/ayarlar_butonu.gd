extends Button

# Ana menünün sağ üstündeki ayarlar butonu: dişli çark, kodla çizilir (PLAN.md §16).

const DIS_SAYISI := 8
const NOKTA_SAYISI := 96


func _ready() -> void:
	text = ""
	for durum in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(durum, StyleBoxEmpty.new())


func _draw() -> void:
	var renk := Tema.renk("yazi")
	renk.a = 0.85 if not button_pressed and not is_hovered() else 1.0
	var merkez := size / 2.0
	var dis := minf(size.x, size.y) * 0.36
	var ic := dis * 0.76
	var noktalar := PackedVector2Array()
	for i in NOKTA_SAYISI:
		var aci := TAU * i / NOKTA_SAYISI
		var dis_mi := fposmod(aci * DIS_SAYISI / TAU, 1.0) < 0.5  # Her dişin yarısı çıkıntı.
		noktalar.append(merkez + Vector2.from_angle(aci) * (dis if dis_mi else ic))
	draw_colored_polygon(noktalar, renk)
	draw_circle(merkez, dis * 0.36, Tema.renk("arka_plan"), true, -1.0, true)

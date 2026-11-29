extends Button

# Sağ üstteki duraklat butonu: iki dikey çubuk, kodla çizilir.


func _ready() -> void:
	text = ""
	pressed.connect(func(): Ses.cal("tik"))
	for durum in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(durum, StyleBoxEmpty.new())


func _draw() -> void:
	var renk := Tema.renk("yazi")
	renk.a = 0.85 if not button_pressed and not is_hovered() else 1.0
	var genislik := size.x * 0.16
	var yukseklik := size.y * 0.5
	var ust := (size.y - yukseklik) / 2.0
	draw_rect(Rect2(size.x * 0.3, ust, genislik, yukseklik), renk)
	draw_rect(Rect2(size.x * 0.7 - genislik, ust, genislik, yukseklik), renk)

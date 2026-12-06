class_name ArayuzStil

# Arayüz öğelerine ortak, sade görünüm verir. Renkler Tema'dan gelir.

const BASLIK_FONTU := preload("res://Fonts/ArchivoBlack-Regular.ttf")


static func yazi(etiket: Label, boyut: int, kalin := false, renk_anahtari := "yazi") -> void:
	etiket.add_theme_font_size_override("font_size", boyut)
	etiket.add_theme_color_override("font_color", Tema.renk(renk_anahtari))
	if kalin:
		etiket.add_theme_font_override("font", BASLIK_FONTU)


static func buton(dugme: Button, boyut: int) -> void:
	var yazi_rengi := Tema.renk("yazi")
	var vurgu := Tema.renk("kalkan")
	dugme.add_theme_font_size_override("font_size", boyut)
	dugme.add_theme_font_override("font", BASLIK_FONTU)
	for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		dugme.add_theme_color_override(durum, yazi_rengi)
	dugme.add_theme_stylebox_override("normal", _kutu(vurgu, 0.0))
	dugme.add_theme_stylebox_override("hover", _kutu(vurgu, 0.12))
	dugme.add_theme_stylebox_override("pressed", _kutu(vurgu, 0.25))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(vurgu, 0.25))  # Seçili seçenek (dokunmatikte hover takılı kalır).
	dugme.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# Tıklama sesi bir kez bağlanır (stil her gösterimde yeniden uygulanabilir).
	if not dugme.has_meta("tik_bagli"):
		dugme.set_meta("tik_bagli", true)
		dugme.pressed.connect(func(): Ses.cal("tik"))


# Seçenek butonu (ayarlar): seçiliyken vurgu rengiyle dolu, yazı arka plan renginde.
static func secenek(dugme: Button, boyut: int) -> void:
	buton(dugme, boyut)
	var vurgu := Tema.renk("kalkan")
	var koyu := Tema.renk("arka_plan")
	dugme.add_theme_stylebox_override("pressed", _kutu(vurgu, 1.0))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(vurgu, 1.0))
	dugme.add_theme_color_override("font_pressed_color", koyu)
	dugme.add_theme_color_override("font_hover_pressed_color", koyu)


static func _kutu(kenar_rengi: Color, dolgu_opakligi: float) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(kenar_rengi, dolgu_opakligi)
	kutu.border_color = kenar_rengi
	kutu.set_border_width_all(3)
	kutu.set_corner_radius_all(18)
	kutu.content_margin_left = 32
	kutu.content_margin_right = 32
	kutu.content_margin_top = 12
	kutu.content_margin_bottom = 12
	return kutu

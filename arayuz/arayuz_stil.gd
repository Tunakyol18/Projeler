class_name ArayuzStil

# Arayüz öğelerine ortak, sade görünüm verir. Renkler Tema'dan gelir.

const BASLIK_FONTU := preload("res://Fonts/ArchivoBlack-Regular.ttf")
const TEPKI_SURESI := 0.16
const TEPKI_OLCEK := 1.05
const TEPKI_PARLAMA := 1.22
const SUTUN_CIZGI := 2
const KAYMA_SURESI := 0.22
const PENCERE_KOSE := 0.035  # Pencere köşe yarıçapı / pencerenin kısa kenarı.
const PENCERE_KARARTMA := 0.6  # Ayarlar penceresinin arkasındaki karartma.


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
	# Tıklama sesi ve dokunma tepkisi bir kez bağlanır (stil her gösterimde yeniden uygulanabilir).
	if not dugme.has_meta("tik_bagli"):
		dugme.set_meta("tik_bagli", true)
		dugme.pressed.connect(func(): Ses.cal("tik"))
	tepki(dugme)


# Basınca kısa parlama + %5 büyüme tepkisi (PLAN.md §17.4).
static func tepki(buton: Button) -> void:
	if buton.has_meta("tepki_bagli"):
		return
	buton.set_meta("tepki_bagli", true)
	buton.button_down.connect(func(): _tepki_oynat(buton))


static func _tepki_oynat(buton: Button) -> void:
	if not is_instance_valid(buton) or not buton.is_inside_tree():
		return
	buton.pivot_offset = buton.size * 0.5
	if buton.has_meta("tepki_tween"):
		var eski: Variant = buton.get_meta("tepki_tween")
		if eski is Tween and eski.is_valid():
			eski.kill()
	buton.scale = Vector2.ONE * TEPKI_OLCEK
	buton.modulate = Color(TEPKI_PARLAMA, TEPKI_PARLAMA, TEPKI_PARLAMA, 1.0)
	var tw := buton.create_tween().set_parallel()
	tw.tween_property(buton, "scale", Vector2.ONE, TEPKI_SURESI).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(buton, "modulate", Color.WHITE, TEPKI_SURESI).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	buton.set_meta("tepki_tween", tw)


# Tüm C düzeni ekranlarının ortak sütun/panel görünümü (renkler Tema'dan, kenar boşlukları orantılı).
static func sutun_stili(panel: PanelContainer, yatay: bool, boyut: Vector2, opaklik := 0.90,
		yatay_pay := 0.08, dikey_pay := 0.045) -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(Tema.renk("arka_plan"), opaklik)
	kutu.border_color = Tema.renk("kilavuz")
	kutu.border_width_left = SUTUN_CIZGI if yatay else 0
	kutu.border_width_top = 0 if yatay else SUTUN_CIZGI
	kutu.content_margin_left = boyut.x * yatay_pay
	kutu.content_margin_right = boyut.x * yatay_pay
	kutu.content_margin_top = boyut.y * dikey_pay
	kutu.content_margin_bottom = boyut.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)


# Ortada açılan pencere (PLAN.md §17.9): dört kenarı çizgili, köşeleri yuvarlak, opak.
static func pencere_stili(panel: PanelContainer, boyut: Vector2, yatay_pay := 0.06, dikey_pay := 0.05) -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("arka_plan")
	kutu.border_color = Tema.renk("kilavuz")
	kutu.set_border_width_all(SUTUN_CIZGI)
	kutu.set_corner_radius_all(int(minf(boyut.x, boyut.y) * PENCERE_KOSE))
	kutu.content_margin_left = boyut.x * yatay_pay
	kutu.content_margin_right = boyut.x * yatay_pay
	kutu.content_margin_top = boyut.y * dikey_pay
	kutu.content_margin_bottom = boyut.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)


# Tam ekran sayfa: opak, çizgisiz; içerik kısa kenara göre sınırlı enle ortalanır.
static func sayfa_stili(panel: PanelContainer, ekran: Vector2, en_orani: float, dikey_pay := 0.05) -> float:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("arka_plan")
	var icerik_en := minf(ekran.x * 0.92, minf(ekran.x, ekran.y) * en_orani)
	kutu.content_margin_left = (ekran.x - icerik_en) / 2.0
	kutu.content_margin_right = (ekran.x - icerik_en) / 2.0
	kutu.content_margin_top = ekran.y * dikey_pay
	kutu.content_margin_bottom = ekran.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)
	return icerik_en


# Sütun/panel açılırken dış kenardan içeri yumuşakça kayar ve belirir.
static func sutun_kaydir(panel: Control, temel: Vector2, yatay: bool) -> void:
	if not panel.is_inside_tree():
		panel.position = temel
		panel.modulate.a = 1.0
		return
	if panel.has_meta("kayma_tween"):
		var eski: Variant = panel.get_meta("kayma_tween")
		if eski is Tween and eski.is_valid():
			eski.kill()
	var bas := temel + (Vector2(panel.size.x * 0.22, 0.0) if yatay else Vector2(0.0, panel.size.y * 0.22))
	panel.position = bas
	panel.modulate.a = 0.0
	var tw := panel.create_tween().set_parallel()
	tw.tween_property(panel, "position", temel, KAYMA_SURESI).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, KAYMA_SURESI).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	panel.set_meta("kayma_tween", tw)


# Vurgulu dolu buton (ana menüde Oyna): normalde de vurgu rengiyle dolu, yazı koyu.
static func vurgulu_buton(dugme: Button, boyut: int) -> void:
	buton(dugme, boyut)
	var vurgu := Tema.renk("kalkan")
	var koyu := Tema.renk("arka_plan")
	for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		dugme.add_theme_color_override(durum, koyu)
	dugme.add_theme_stylebox_override("normal", _kutu(vurgu, 1.0))
	dugme.add_theme_stylebox_override("hover", _kutu(vurgu, 0.88))
	dugme.add_theme_stylebox_override("pressed", _kutu(vurgu, 0.75))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(vurgu, 0.75))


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

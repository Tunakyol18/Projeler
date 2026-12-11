class_name IzgaraArkaPlan
extends Control

# Menü ve oyunun arkasındaki hafif ızgara + merkezden kenara radyal ışıma (renkler temadan).
# Parlama kapalıysa ışıma yerine düz arka plan rengi çizilir.

const IZGARA_ARALIK := 0.03   # Çizgi aralığı / kısa kenar.
const CIZGI_KALINLIK := 1.0
const ISIMA_YARICAP := 0.75   # Işıma yarıçapı / ekranın uzun kenarı.

var nabiz := 0.0:  # 0–1; bölüm boss'unda ızgara nabız gibi atar (tasarım §7).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, nabiz):
			nabiz = k
			queue_redraw()

var _isima_dokusu: GradientTexture2D
var _zaman := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)
	resized.connect(queue_redraw)
	set_process(true)


func _process(delta: float) -> void:
	if nabiz <= 0.0:
		return
	_zaman += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var alan := Rect2(Vector2.ZERO, size)
	if alan.size.x <= 0.0 or alan.size.y <= 0.0:
		return
	var zemin := Tema.renk("arka_plan")
	draw_rect(alan, zemin)
	if Tema.parlama:
		if _isima_dokusu == null:
			_isima_dokusu = GradientTexture2D.new()
			_isima_dokusu.fill = GradientTexture2D.FILL_RADIAL
			_isima_dokusu.fill_from = Vector2(0.5, 0.5)
			_isima_dokusu.fill_to = Vector2(0.5 + ISIMA_YARICAP, 0.5)
			_isima_dokusu.width = 128
			_isima_dokusu.height = 128
		var gradyan := Gradient.new()
		gradyan.set_color(0, Tema.renk("arka_plan_ic"))
		gradyan.set_color(1, zemin)
		_isima_dokusu.gradient = gradyan
		draw_texture_rect(_isima_dokusu, alan, false)
	var aralik := maxf(minf(size.x, size.y) * IZGARA_ARALIK, 4.0)
	var cizgi := Tema.renk("izgara")
	if nabiz > 0.0:
		var carpan := 1.0 + 0.8 * nabiz * (0.5 + 0.5 * sin(_zaman * 6.0))
		cizgi.a = clampf(cizgi.a * carpan, 0.0, 1.0)
	var x := 0.0
	while x <= size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), cizgi, CIZGI_KALINLIK)
		x += aralik
	var y := 0.0
	while y <= size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), cizgi, CIZGI_KALINLIK)
		y += aralik

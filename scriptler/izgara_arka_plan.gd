class_name IzgaraArkaPlan
extends Control

# Menü ve oyunun arkasındaki hafif ızgara + merkezden kenara radyal ışıma (renkler temadan).
# Oyun sırasında seri katmanına göre büyüyen halkalar, blok dalgaları ve çöküş efekti çizer.
# Parlama kapalıysa ışıma çizilmez, halkalar ve dalgalar yarı saydamlıkta kalır.

const IZGARA_ARALIK := 0.03        # Çizgi aralığı / kısa kenar.
const CIZGI_KALINLIK := 1.0
const ISIMA_YARICAP := 0.75        # Işıma yarıçapı / ekranın uzun kenarı.
const IZGARA_KATMAN_ARTISI := 0.15 # Katman başına ızgara saydamlık artışı.

const HALKA_ILK_YARICAP := 0.42    # İlk halkanın yarıçapı / kısa kenar.
const HALKA_ARALIK := 0.11         # Halkalar arası / kısa kenar.
const HALKA_KALINLIK := 0.004      # Kısa kenar oranı.
const HALKA_SALINIM := 0.012       # Nabız genliği / kısa kenar.
const HALKA_ALFA := 0.22           # Temel saydamlık.
const HALKA_GECIS := 0.6           # Katman değişince yeni halkanın belirme / çöküş süresi (sn).
const DALGA_HIZI := 1.1            # Blok dalgasının genişleme hızı (kısa kenar / sn).
const DALGA_OMUR := 0.7
const DALGA_ALFA := 0.35
const COKUS_SURESI := 0.5
const EN_COK_DALGA := 6
const EN_YUKSEK_KATMAN := 3

var nabiz := 0.0:  # 0–1; bölüm boss'unda ızgara nabız gibi atar (tasarım §7).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, nabiz):
			nabiz = k
			queue_redraw()

var canli := false:  # Oyun açıkken true: halkalar ve dalgalar her kare çizilir; menüde kapalı.
	set(deger):
		if deger != canli:
			canli = deger
			queue_redraw()

var katman := 0:  # 0..3; görünen halka sayısı katman + 1.
	set(deger):
		var k := clampi(deger, 0, EN_YUKSEK_KATMAN)
		if k != katman:
			katman = k
			queue_redraw()

var _isima_dokusu: GradientTexture2D
var _zaman := 0.0
var _merkez := Vector2.ZERO
var _merkez_ayarli := false
var _kalkan_yaricapi := 0.0
var _halka_gorunur: Array[float] = [1.0, 0.0, 0.0, 0.0]
var _dalgalar: Array[Dictionary] = []  # { yas, guc }
var _cokus_aktif := false
var _cokus_t := 0.0
var _cokus_gorunur: Array[float] = [0.0, 0.0, 0.0, 0.0]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)
	resized.connect(queue_redraw)
	set_process(true)


func ayarla(merkez: Vector2, kalkan_yaricapi: float = 0.0) -> void:
	_merkez = merkez
	_merkez_ayarli = true
	if kalkan_yaricapi > 0.0:
		_kalkan_yaricapi = kalkan_yaricapi
	queue_redraw()


func dalga_baslat(guc: float = 1.0) -> void:
	if _dalgalar.size() >= EN_COK_DALGA:
		_dalgalar.pop_front()
	_dalgalar.append({"yas": 0.0, "guc": guc})
	queue_redraw()


func cokus_baslat() -> void:
	_cokus_aktif = true
	_cokus_t = 0.0
	_cokus_gorunur = _halka_gorunur.duplicate()
	queue_redraw()


func sifirla() -> void:
	katman = 0
	_cokus_aktif = false
	_cokus_t = 0.0
	_dalgalar.clear()
	_halka_gorunur = [1.0, 0.0, 0.0, 0.0]
	queue_redraw()


func _process(delta: float) -> void:
	var aktif: bool = nabiz > 0.0 or canli or _cokus_aktif or not _dalgalar.is_empty()
	if not aktif:
		return
	_zaman += delta
	if _cokus_aktif:
		_cokus_t += delta
		if _cokus_t >= COKUS_SURESI:
			_cokus_aktif = false
			_cokus_t = 0.0
			katman = 0
			_halka_gorunur = [0.0, 0.0, 0.0, 0.0]
	else:
		var adim := delta / HALKA_GECIS
		for i in _halka_gorunur.size():
			var hedef := 1.0 if i <= katman else 0.0
			_halka_gorunur[i] = move_toward(_halka_gorunur[i], hedef, adim)
	for i in range(_dalgalar.size() - 1, -1, -1):
		var d: Dictionary = _dalgalar[i]
		d["yas"] = float(d["yas"]) + delta
		if float(d["yas"]) >= DALGA_OMUR:
			_dalgalar.remove_at(i)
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
	var kisa := minf(size.x, size.y)
	var aralik := maxf(kisa * IZGARA_ARALIK, 4.0)
	var cizgi := Tema.renk("izgara")
	if canli and katman > 0:
		cizgi.a = clampf(cizgi.a * (1.0 + IZGARA_KATMAN_ARTISI * float(katman)), 0.0, 1.0)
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
	if not canli and not _cokus_aktif and _dalgalar.is_empty():
		return
	var merkez := _merkez if _merkez_ayarli else size / 2.0
	var parlama_carpani := 1.0 if Tema.parlama else 0.5
	var kalinlik := maxf(kisa * HALKA_KALINLIK, 1.0)
	if _cokus_aktif:
		var oran := clampf(_cokus_t / COKUS_SURESI, 0.0, 1.0)
		var kalan := 1.0 - oran
		var parlama_kalan := maxf(1.0 - oran * 2.0, 0.0)
		if parlama_kalan > 0.0:
			var uyari := Tema.renk("uyari")
			uyari.a = 0.22 * parlama_kalan * parlama_carpani
			draw_rect(alan, uyari)
		for i in _cokus_gorunur.size():
			var gor := _cokus_gorunur[i]
			if gor <= 0.001:
				continue
			var r := (HALKA_ILK_YARICAP + float(i) * HALKA_ARALIK) * kisa * kalan
			if r <= 1.0:
				continue
			var renk := Tema.renk("seri_%d" % (i + 1))
			renk.a = clampf(HALKA_ALFA * gor * kalan * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, renk, kalinlik, true)
	elif canli:
		for i in _halka_gorunur.size():
			var gor := _halka_gorunur[i]
			if gor <= 0.001:
				continue
			var r := (HALKA_ILK_YARICAP + float(i) * HALKA_ARALIK) * kisa \
				+ sin(_zaman * 3.0 + float(i)) * HALKA_SALINIM * kisa * float(katman)
			if r <= 1.0:
				continue
			var renk := Tema.renk("seri_%d" % (i + 1))
			var alfa := HALKA_ALFA * (0.75 + 0.25 * sin(_zaman * float(2 + katman) + float(i)))
			renk.a = clampf(alfa * gor * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, renk, kalinlik, true)
	if not _dalgalar.is_empty():
		var kalkan_r := _kalkan_yaricapi if _kalkan_yaricapi > 0.0 else kisa * Arena.KALKAN_ORANI
		var dalga_renk := Tema.renk("seri_%d" % (katman + 1))
		for d: Dictionary in _dalgalar:
			var yas := float(d["yas"])
			var guc := float(d["guc"])
			var kalan := clampf(1.0 - yas / DALGA_OMUR, 0.0, 1.0)
			if kalan <= 0.0:
				continue
			var r := kalkan_r + yas * DALGA_HIZI * kisa
			var c := dalga_renk
			c.a = clampf(DALGA_ALFA * guc * kalan * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, c, kalinlik * 1.5, true)

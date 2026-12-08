class_name SaldiriDuyurusu
extends Control

# Saldırı adı duyurusu:
#   Dikeyde (üst boşluk yeterliyse): skor kutusu ile arena arasındaki üst bandın ortasında
#   büyük eğik ışımalı başlık + iki yanında dışa açılıp sönen ince neon çizgiler.
#   Yatayda (ya da dar üst boşlukta): sol dışarıdan skor kutusunun sol hizasına kayar,
#   durur, yine sola çıkar.

const GELIS := 0.28
const DURUS := 1.4
const GIDIS := 0.35
const YATAY_YAZI := 0.046          # Yatayda yazı boyu (kısa kenar oranı).
const DIKEY_YAZI := 0.072          # Dikeyde üst boşlukta yazı boyu (kısa kenar oranı).
const HARF_ARALIGI := 0.14         # Harf aralığı (yazı boyu oranı).
const EGIM := 0.22                 # Eğik yazı yatma oranı.
const GIRIS_OLCEK := 1.16          # Dikeyde belirme anı başlangıç ölçeği.
const CIZGI_KALINLIK := 0.0045     # Yan çizgi kalınlığı (kısa kenar oranı).
const CIZGI_ARALIK := 0.032        # Başlık kenarı ile yan çizgi başlangıcı arası (kısa kenar oranı).
const CIZGI_ISIMA_KATI := 4.2      # Işıma halesi kalınlık katı.
const CIZGI_ALFA := 0.85
const PARILTI_ALFA := 0.28

var etiket: Label = Label.new()
var ustte_mod: bool = false

var _tween: Tween
var _ekran: Vector2 = Vector2(1280, 800)
var _s: float = 800.0
var _kutu_sol: float = 0.0
var _yatay_y: float = 0.0
var _yazi_boyu: int = 0
var _cizgi_orani: float = 0.0:
	set(deger):
		_cizgi_orani = deger
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	etiket.name = "SaldiriAdi"
	etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiket.visible = false
	add_child(etiket)


func yerlesimi_uygula(ekran: Vector2, h: Dictionary) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	var yeni_ustte: bool = bool(h.get("ad_ustte", false))
	if visible and (yeni_ustte != ustte_mod or not yeni_ustte):
		gizle()
	_ekran = ekran
	_s = minf(ekran.x, ekran.y)
	ustte_mod = yeni_ustte
	var kutu: Rect2 = h["kutu"]
	_kutu_sol = kutu.position.x
	var boy: int = maxi(roundi((DIKEY_YAZI if ustte_mod else YATAY_YAZI) * _s), 1)
	if boy != _yazi_boyu:
		_yazi_boyu = boy
		stil_uygula()
	if ustte_mod:
		var alan: Rect2 = h["ad_alani"]
		position = alan.position
		size = alan.size
		_etiketi_ortala()
	else:
		position = Vector2.ZERO
		size = ekran
		_yatay_y = float(h["ad_y"]) - float(boy)
		etiket.position.y = _yatay_y
		etiket.size = Vector2.ZERO
	queue_redraw()


func stil_uygula() -> void:
	var b: int = maxi(_yazi_boyu, 1)
	ArayuzStil.yazi(etiket, b, true)
	var yazi_tipi := FontVariation.new()
	yazi_tipi.base_font = ArayuzStil.BASLIK_FONTU
	yazi_tipi.spacing_glyph = roundi(b * HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, EGIM), Vector2(0.0, 1.0), Vector2.ZERO)
	etiket.add_theme_font_override("font", yazi_tipi)
	queue_redraw()


func goster(metin: String) -> void:
	if _tween:
		_tween.kill()
	etiket.text = metin
	etiket.visible = true
	visible = true
	modulate.a = 1.0
	etiket.scale = Vector2.ONE
	if ustte_mod:
		_etiketi_ortala()
		_cizgi_orani = 1.0
		if not is_inside_tree():
			return
		modulate.a = 0.0
		_cizgi_orani = 0.0
		etiket.scale = Vector2.ONE * GIRIS_OLCEK
		_tween = create_tween()
		var giris: Tween = _tween.set_parallel(true)
		giris.tween_property(self, "modulate:a", 1.0, GELIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		giris.tween_property(self, "_cizgi_orani", 1.0, GELIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		giris.tween_property(etiket, "scale", Vector2.ONE, GELIS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.chain().tween_interval(DURUS)
		var cikis: Tween = _tween.chain().set_parallel(true)
		cikis.tween_property(self, "modulate:a", 0.0, GIDIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		cikis.tween_property(self, "_cizgi_orani", 0.0, GIDIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.chain().tween_callback(gizle)
	else:
		_cizgi_orani = 0.0
		etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		etiket.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		etiket.size = etiket.get_minimum_size()
		etiket.position = Vector2(-etiket.size.x, _yatay_y)
		if not is_inside_tree():
			return
		_tween = create_tween()
		_tween.tween_property(etiket, "position:x", _kutu_sol, GELIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_interval(DURUS)
		_tween.tween_property(etiket, "position:x", -etiket.size.x, GIDIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_callback(gizle)


func gizle() -> void:
	if _tween:
		_tween.kill()
	visible = false
	etiket.visible = false
	modulate.a = 1.0
	etiket.scale = Vector2.ONE
	_cizgi_orani = 0.0


func _etiketi_ortala() -> void:
	etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var min_boyut: Vector2 = etiket.get_minimum_size()
	etiket.size = Vector2(minf(min_boyut.x, size.x), maxf(min_boyut.y, float(maxi(_yazi_boyu, 1)) * 1.2))
	etiket.position = (size - etiket.size) * 0.5
	etiket.pivot_offset = etiket.size * 0.5


func _draw() -> void:
	if not ustte_mod or _cizgi_orani <= 0.01 or size.x <= 0.0 or size.y <= 0.0:
		return
	var cy: float = size.y * 0.5
	var renk: Color = Tema.renk("kalkan")
	var isima: float = Tema.efekt("isima")
	var metin_eni: float = maxf(etiket.size.x, etiket.get_minimum_size().x)
	if isima > 0.0:
		var hale := renk
		hale.a = PARILTI_ALFA * isima * _cizgi_orani
		Isima.parilti(self, Vector2(size.x * 0.5, cy), maxf(metin_eni * 0.48, _s * 0.14), hale)
	var bosluk: float = CIZGI_ARALIK * _s
	var sol_ic: float = (size.x - metin_eni) * 0.5 - bosluk
	var sag_ic: float = (size.x + metin_eni) * 0.5 + bosluk
	var kalinlik: float = maxf(CIZGI_KALINLIK * _s, 1.5)
	if sol_ic > 4.0:
		var sol_dis: float = lerpf(sol_ic, 0.0, _cizgi_orani)
		_yan_cizgi_ciz(Vector2(sol_ic, cy), Vector2(sol_dis, cy), renk, kalinlik, isima)
	if sag_ic < size.x - 4.0:
		var sag_dis: float = lerpf(sag_ic, size.x, _cizgi_orani)
		_yan_cizgi_ciz(Vector2(sag_ic, cy), Vector2(sag_dis, cy), renk, kalinlik, isima)


# İçten dışa incelip solan neon vurgu çizgisi.
func _yan_cizgi_ciz(ic: Vector2, dis: Vector2, renk: Color, kalinlik: float, isima: float) -> void:
	var c_ic := renk
	c_ic.a = CIZGI_ALFA * _cizgi_orani
	var c_dis := renk
	c_dis.a = 0.0
	if isima > 0.0:
		var h_ic := renk
		h_ic.a = 0.45 * isima * _cizgi_orani
		var h_dis := renk
		h_dis.a = 0.0
		Isima.serit(self, PackedVector2Array([ic, dis]), PackedColorArray([h_ic, h_dis]), kalinlik * CIZGI_ISIMA_KATI)
	draw_polyline_colors(PackedVector2Array([ic, dis]), PackedColorArray([c_ic, c_dis]), kalinlik, true)

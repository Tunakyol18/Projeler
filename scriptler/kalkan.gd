extends Node2D

# Kalbin önündeki 90 derecelik kalın yay. Yön değişince anında döner.
# Çifte kalkan açıkken tam karşısında ikinci bir yay çizilir; kalan süreyle solup incelir.

const YAY_GENISLIGI := PI / 2.0
const KALINLIK_ORANI := 0.022
const NOKTA_SAYISI := 32

var arena: Arena
var yon: int = Yon.YUKARI
var karsi_oran := 0.0  # 0 = karşı kalkan yok, 1 = tam


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


func cevir(y: int) -> void:
	if y == Yon.YOK or y == yon:
		return
	yon = y
	queue_redraw()


func sifirla() -> void:
	yon = Yon.YUKARI
	karsi_oran = 0.0
	queue_redraw()


func karsi_goster(oran: float) -> void:
	if is_equal_approx(oran, karsi_oran):
		return
	karsi_oran = oran
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var aci := Yon.aci(yon)
	var kalinlik := arena.kisa_kenar * KALINLIK_ORANI
	_yay_ciz(aci, Tema.renk("kalkan"), kalinlik)
	if karsi_oran > 0.0:
		var renk := Tema.renk("kalkan")
		renk.a = 0.35 + 0.65 * karsi_oran
		_yay_ciz(aci + PI, renk, kalinlik * (0.5 + 0.5 * karsi_oran))


func _yay_ciz(aci: float, renk: Color, kalinlik: float) -> void:
	draw_arc(
		arena.merkez,
		arena.kalkan_yaricapi,
		aci - YAY_GENISLIGI / 2.0,
		aci + YAY_GENISLIGI / 2.0,
		NOKTA_SAYISI,
		renk,
		kalinlik,
		true
	)

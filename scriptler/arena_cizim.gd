extends Node2D

# Kalbi ve koruma halkasını çizer. Boyutlar Arena'dan, renkler Tema'dan gelir.

const KALP_NOKTA_SAYISI := 48
const HALKA_KALINLIK_ORANI := 0.009
const HALKA_NOKTA_SAYISI := 64

var arena: Arena
var halka_var := false
var kalp_gorunur := true:  # Kaybetme canlandırması kalbi devralırken gizlenir.
	set(deger):
		if deger != kalp_gorunur:
			kalp_gorunur = deger
			queue_redraw()
var _halka_belirme := 1.0   # 0→1: halka yeni kazanılınca büyüyerek belirir
var _kirilma := 1.0         # 0→1: halka kırılınca genişleyip kaybolur (1 = efekt yok)
var _halka_tween: Tween


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


func halka_kazanildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = true
	_halka_belirme = 0.0
	_halka_tween = create_tween()
	_halka_tween.tween_method(_belirme_ayarla, 0.0, 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func halka_kirildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	_kirilma = 0.0
	_halka_tween = create_tween()
	_halka_tween.tween_method(_kirilma_ayarla, 0.0, 1.0, 0.4)


func halka_sifirla() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	_halka_belirme = 1.0
	_kirilma = 1.0
	queue_redraw()


func _belirme_ayarla(deger: float) -> void:
	_halka_belirme = deger
	queue_redraw()


func _kirilma_ayarla(deger: float) -> void:
	_kirilma = deger
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	if kalp_gorunur:
		draw_colored_polygon(kalp_noktalari(arena.merkez, arena.kalp_yaricapi), Tema.renk("kalp"))
	var kalinlik := arena.kisa_kenar * HALKA_KALINLIK_ORANI
	var renk := Tema.renk("halka")
	if halka_var:
		draw_arc(arena.merkez, arena.halka_yaricapi * _halka_belirme, 0.0, TAU, HALKA_NOKTA_SAYISI, renk, kalinlik, true)
	elif _kirilma < 1.0:
		renk.a = 1.0 - _kirilma
		draw_arc(arena.merkez, arena.halka_yaricapi * (1.0 + 0.8 * _kirilma), 0.0, TAU, HALKA_NOKTA_SAYISI, renk, kalinlik, true)


# Klasik parametrik kalp eğrisi; en geniş yeri ~17 birim olduğundan yarıçapa ölçeklenir.
static func kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	var olcek := yaricap / 17.0
	for i in KALP_NOKTA_SAYISI:
		var t := TAU * i / KALP_NOKTA_SAYISI
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		noktalar.append(merkez + Vector2(x, -y - 2.5) * olcek)
	return noktalar

extends Node2D

# Kalbin önündeki 90 derecelik kalın yay. Yön değişince anında döner.

const YAY_GENISLIGI := PI / 2.0
const KALINLIK_ORANI := 0.022
const NOKTA_SAYISI := 32

var arena: Arena
var yon: int = Yon.YUKARI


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
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var aci := Yon.aci(yon)
	draw_arc(
		arena.merkez,
		arena.kalkan_yaricapi,
		aci - YAY_GENISLIGI / 2.0,
		aci + YAY_GENISLIGI / 2.0,
		NOKTA_SAYISI,
		Tema.renk("kalkan"),
		arena.kisa_kenar * KALINLIK_ORANI,
		true
	)

extends Node2D

# Kalbi (ve ileride koruma halkasını) çizer. Boyutlar Arena'dan, renkler Tema'dan gelir.

const KALP_NOKTA_SAYISI := 48

var arena: Arena


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# Kalbe ok değdiğinde kısa bir yanıp sönme (ölüm Görev 4'te gelecek).
func yanip_son() -> void:
	var tween := create_tween()
	modulate.a = 0.2
	tween.tween_property(self, "modulate:a", 1.0, 0.3)


func _draw() -> void:
	if arena == null:
		return
	draw_colored_polygon(_kalp_noktalari(arena.merkez, arena.kalp_yaricapi), Tema.renk("kalp"))


# Klasik parametrik kalp eğrisi; en geniş yeri ~17 birim olduğundan yarıçapa ölçeklenir.
func _kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	var olcek := yaricap / 17.0
	for i in KALP_NOKTA_SAYISI:
		var t := TAU * i / KALP_NOKTA_SAYISI
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		noktalar.append(merkez + Vector2(x, -y - 2.5) * olcek)
	return noktalar

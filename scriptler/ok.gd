class_name Ok
extends Node2D

# Bir ok, geldiği yönde doğma çemberinden merkeze doğru ilerler.
# Konum ekran koordinatı olarak değil "oran" olarak tutulur (1 = çember, 0 = merkez);
# böylece ekran dönse bile ok yeni arenada aynı oranda yerinde kalır.

const UZUNLUK_ORANI := 0.07
const KALINLIK_ORANI := 0.008
const UC_ORANI := 0.022

var yon: int = Yon.YUKARI  # Vuruş yönü: çarpışma ve adillik buna bakar.
var yol: int = OkYolu.DUZ
var sapma := 0.0           # Yolun açı farkı (radyan), bkz. OkYolu.
var oran: float = 1.0
var varis_suresi: float = 1.6
var siradaki_mi := false:  # Kalbe ilk varacak ok sarı çizilir.
	set(deger):
		if deger != siradaki_mi:
			siradaki_mi = deger
			queue_redraw()
var _kisa_kenar := 0.0


func ilerle(delta: float) -> void:
	oran = maxf(oran - delta / varis_suresi, 0.0)


# Kalbe (vuruş yarıçapına) varmasına kalan süre (saniye).
func kalan_sure() -> float:
	return maxf(oran - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi


# Kalbe en kısa sürede varacak ok (yakın ama yavaş bir ok, uzak ama hızlı bir oktan sonra varabilir).
static func siradaki(oklar: Array) -> Ok:
	var en_yakin: Ok = null
	for ok: Ok in oklar:
		if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
			en_yakin = ok
	return en_yakin


func mesafe(arena: Arena) -> float:
	return oran * arena.dogma_yaricapi


# Ekrandaki açısı: vuruş yönü + yolun o andaki kayması.
func aci() -> float:
	return Yon.aci(yon) + OkYolu.kayma(yol, sapma, oran)


func konum(arena: Arena) -> Vector2:
	return arena.merkez + Vector2.from_angle(aci()) * mesafe(arena)


# Ekrandaki yerini ve boyutunu arenaya göre günceller. Ucu (0,0) noktasıdır ve merkeze bakar.
func guncelle(arena: Arena) -> void:
	position = konum(arena)
	rotation = aci() + PI
	if not is_equal_approx(_kisa_kenar, arena.kisa_kenar):
		_kisa_kenar = arena.kisa_kenar
		queue_redraw()


func _draw() -> void:
	var renk := Tema.renk("siradaki_ok" if siradaki_mi else "ok")
	var uc := _kisa_kenar * UC_ORANI
	draw_line(Vector2(-_kisa_kenar * UZUNLUK_ORANI, 0), Vector2(-uc, 0), renk, _kisa_kenar * KALINLIK_ORANI, true)
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(-uc * 1.4, -uc * 0.8), Vector2(-uc * 1.4, uc * 0.8)]), renk)

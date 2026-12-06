class_name Arena
extends RefCounted

# Oyun alanının geometrisi. Her şey ekran merkezine ve kısa kenara göre hesaplanır;
# böylece her cihazda ve her yönde oranlar aynı kalır.

const DOGMA_ORANI := 0.45
const KALKAN_ORANI := 0.11
const HALKA_ORANI := 0.075
const KALP_ORANI := 0.05
const KALP_VARIS_ORANI := KALP_ORANI / DOGMA_ORANI  # Okun kalbe değdiği oran (~0.111)
const KALP_YOL_ORANI := 1.0 - KALP_VARIS_ORANI      # Doğma çemberinden kalbe gidilen yol oranı (~0.889)
const KALKAN_VARIS_ORANI := KALKAN_ORANI / DOGMA_ORANI  # Okun kalkana değdiği oran (~0.244)

var merkez: Vector2
var kisa_kenar: float
var dogma_yaricapi: float
var kalkan_yaricapi: float
var halka_yaricapi: float
var kalp_yaricapi: float


func _init(boyut: Vector2) -> void:
	merkez = boyut / 2.0
	kisa_kenar = minf(boyut.x, boyut.y)
	dogma_yaricapi = kisa_kenar * DOGMA_ORANI
	kalkan_yaricapi = kisa_kenar * KALKAN_ORANI
	halka_yaricapi = kisa_kenar * HALKA_ORANI
	kalp_yaricapi = kisa_kenar * KALP_ORANI


# kayma: okun yolundan gelen açı farkı (açılı/sarmal oklar yönün dışında doğar).
func dogma_noktasi(y: int, kayma := 0.0) -> Vector2:
	return merkez + Vector2.from_angle(Yon.aci(y) + kayma) * dogma_yaricapi

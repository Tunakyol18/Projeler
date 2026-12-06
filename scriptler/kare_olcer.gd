class_name KareOlcer
extends RefCounted

# Kare hızı ölçer (PLAN.md §17.4): son PENCERE saniyedeki kare sürelerinden ortalama FPS ve
# en kötü kare süresi. Kare süreleri bir kuyrukta tutulur; toplam PENCERE'yi aşınca en eski
# kareler baştan düşer.

const PENCERE := 1.0
const PAY := 1e-6  # Kayan nokta toplamı tam PENCERE'ye denk gelince fazladan kare düşmesin.

var _kareler: Array[float] = []
var _toplam := 0.0


func ekle(delta: float) -> void:
	if delta <= 0.0:
		return
	_kareler.append(delta)
	_toplam += delta
	while _kareler.size() > 1 and _toplam > PENCERE + PAY:
		_toplam -= _kareler.pop_front()


func ortalama_fps() -> float:
	if _toplam <= 0.0:
		return 0.0
	return _kareler.size() / _toplam


func en_kotu_kare_ms() -> float:
	if _kareler.is_empty():
		return 0.0
	return _kareler.max() * 1000.0

class_name HalkaAkis
extends RefCounted

# Tam kalkan (halka) hayalet gösterimi için tek ok akışı (PLAN.md §26): halka belirdikten
# OK_ANI sn sonra verilen yönden tek düz ok doğurur, başka olay vermez.

const OK_ANI := 0.6

var _yon: int
var _saat := 0.0
var _verildi := false


func _init(yon: int = Yon.SOL) -> void:
	_yon = yon


func ilerle(delta: float, _t: float) -> Array:
	if _verildi:
		return []
	_saat += delta
	if _saat >= OK_ANI - 1e-6:
		_verildi = true
		return [{
			"tur": "uyari", "yon": _yon, "sure": 1.0,
			"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false, "aldatmaca": false,
		}]
	return []


func bitti() -> bool:
	return _verildi

class_name MaviOkAkis
extends RefCounted

# Nadir Mavi Ok hayalet öğreticisi için tek ok akışı: kısa beklemeden sonra verilen yönden
# tek bir yavaş mavi ok doğurur, başka olay vermez.

const OK_ANI: float = 0.4

var _yon: int
var _saat: float = 0.0
var _verildi: bool = false


func _init(yon: int = Yon.SAG) -> void:
	_yon = yon


func ilerle(delta: float, _t: float) -> Array:
	if _verildi:
		return []
	_saat += delta
	if _saat >= OK_ANI - 1e-6:
		_verildi = true
		return [{
			"tur": "uyari", "yon": _yon, "sure": SaldiriAkisi.MAVI_SURE_CARPANI,
			"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false, "aldatmaca": false, "mavi": true,
		}]
	return []


func bitti() -> bool:
	return _verildi

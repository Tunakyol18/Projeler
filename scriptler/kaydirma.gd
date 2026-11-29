class_name KaydirmaAlgilayici
extends RefCounted

# Hızlı kaydırma: parmak eşik kadar hareket ettiği anda yön üretir (parmak kalkmayı beklemez).
# Yön üretince referans nokta parmağın o anki yerine taşınır; böylece parmak kalkmadan
# yön değiştirilebilir. Yalnızca ilk dokunan parmak dinlenir.

const ESIK_MM := 6.0
const YEDEK_ESIK_ORANI := 0.04

var esik: float
var _aktif_indeks := -1
var _referans := Vector2.ZERO


func _init(esik_: float) -> void:
	esik = esik_


func basla(indeks: int, konum: Vector2) -> void:
	if _aktif_indeks != -1:
		return
	_aktif_indeks = indeks
	_referans = konum


func hareket(indeks: int, konum: Vector2) -> int:
	if indeks != _aktif_indeks:
		return Yon.YOK
	var fark := konum - _referans
	if fark.length() < esik:
		return Yon.YOK
	_referans = konum
	return Yon.vektorden(fark)


func bitir(indeks: int) -> void:
	if indeks == _aktif_indeks:
		_aktif_indeks = -1


# dpi: ekranın fiziksel piksel yoğunluğu (bilinmiyorsa 0)
# olcek: bir viewport biriminin kaç fiziksel piksel olduğu
static func esik_hesapla(dpi: int, olcek: float, kisa_kenar: float) -> float:
	if dpi > 0 and olcek > 0.0:
		return dpi / 25.4 * ESIK_MM / olcek
	return YEDEK_ESIK_ORANI * kisa_kenar

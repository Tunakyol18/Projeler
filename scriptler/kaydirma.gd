class_name KaydirmaAlgilayici
extends RefCounted

# Hızlı kaydırma: parmak eşik kadar hareket ettiği anda yön üretir (parmak kalkmayı beklemez).
# Yön üretince o parmağın referans noktası parmağın o anki yerine taşınır; böylece parmak
# kalkmadan yön değiştirilebilir. Her parmak ayrı takip edilir: ekranda duran bir parmak
# (ör. tableti tutan başparmak) diğer parmağın kaydırmasını engellemez ve bozmaz.

const ESIK_MM := 6.0
const YEDEK_ESIK_ORANI := 0.04

var esik: float
var _referanslar := {}  # { parmak indeksi: Vector2 }


func _init(esik_: float) -> void:
	esik = esik_


func basla(indeks: int, konum: Vector2) -> void:
	_referanslar[indeks] = konum


func hareket(indeks: int, konum: Vector2) -> int:
	if not _referanslar.has(indeks):
		return Yon.YOK
	var fark: Vector2 = konum - _referanslar[indeks]
	if fark.length() < esik:
		return Yon.YOK
	_referanslar[indeks] = konum
	return Yon.vektorden(fark)


func bitir(indeks: int) -> void:
	_referanslar.erase(indeks)


# dpi: ekranın fiziksel piksel yoğunluğu (bilinmiyorsa 0)
# olcek: bir viewport biriminin kaç fiziksel piksel olduğu
static func esik_hesapla(dpi: int, olcek: float, kisa_kenar: float) -> float:
	if dpi > 0 and olcek > 0.0:
		return dpi / 25.4 * ESIK_MM / olcek
	return YEDEK_ESIK_ORANI * kisa_kenar

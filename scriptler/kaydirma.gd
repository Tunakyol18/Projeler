class_name KaydirmaAlgilayici
extends RefCounted

# Hızlı kaydırma: parmak eşik kadar hareket ettiği anda yön üretir (parmak kalkmayı beklemez).
# Yön üretince o parmağın referans noktası parmağın o anki yerine taşınır; böylece parmak
# kalkmadan yön değiştirilebilir. Her parmak ayrı takip edilir: ekranda duran bir parmak
# (ör. tableti tutan başparmak) diğer parmağın kaydırmasını engellemez ve bozmaz.
# Kaydırma olmayan iki hızlı dokunuş "çift dokunuş"tur (ayna kalkanını açar).

const ESIK_MM := 6.0
const YEDEK_ESIK_ORANI := 0.04
const CIFT_DOKUNUS_SURESI := 0.3   # İki dokunuşun bitişleri arası en fazla (sn).
const CIFT_DOKUNUS_MESAFE_KATI := 4.0  # İki dokunuş arası en fazla eşiğin bu katı kadar uzak.

var esik: float
var _referanslar := {}  # { parmak indeksi: Vector2 }
var _yon_verdi := {}     # { parmak indeksi: true } — yön üreten parmak dokunuş sayılmaz.
var _son_dokunus_zamani := -INF
var _son_dokunus_konumu := Vector2.ZERO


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
	_yon_verdi[indeks] = true
	return Yon.vektorden(fark)


# Parmak kalktı. Konum ve zaman (sn) verilirse çift dokunuşa bakar: parmak yön üretmediyse bu bir
# dokunuştur; bir önceki dokunuştan kısa süre sonra ve yakın yerdeyse çift dokunuş (true).
func bitir(indeks: int, konum := Vector2.INF, zaman := -1.0) -> bool:
	var dokunus: bool = _referanslar.has(indeks) and not _yon_verdi.has(indeks)
	_referanslar.erase(indeks)
	_yon_verdi.erase(indeks)
	if zaman < 0.0:
		return false
	if not dokunus:
		_son_dokunus_zamani = -INF
		return false
	if zaman - _son_dokunus_zamani <= CIFT_DOKUNUS_SURESI \
			and konum.distance_to(_son_dokunus_konumu) <= esik * CIFT_DOKUNUS_MESAFE_KATI:
		_son_dokunus_zamani = -INF
		return true
	_son_dokunus_zamani = zaman
	_son_dokunus_konumu = konum
	return false


# dpi: ekranın fiziksel piksel yoğunluğu (bilinmiyorsa 0)
# olcek: bir viewport biriminin kaç fiziksel piksel olduğu
static func esik_hesapla(dpi: int, olcek: float, kisa_kenar: float) -> float:
	if dpi > 0 and olcek > 0.0:
		return dpi / 25.4 * ESIK_MM / olcek
	return YEDEK_ESIK_ORANI * kisa_kenar

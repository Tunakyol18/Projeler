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
var _basma_zamani := {}  # { parmak indeksi: sn } — yerinde basılı tutmayı yakalamak için.
var _uyarildi := {}      # { parmak indeksi: true } — basılı tutma uyarısı o parmak için verildi.
var son_tek_dokunus := false  # Son bitir() çift olmayan bir dokunuşu mu bitirdi (öğretici uyarısı).
var son_yon_ilk := false  # Son hareket() yönü o parmağın bu dokunuştaki ilk yönü mü (ulti kopyası yalnız onunla gider).
# Yalnız yön döndüren bir hareket() çağrısının hemen ardından geçerlidir; YOK dönen çağrılar eski değeri bırakır.


func _init(esik_: float) -> void:
	esik = esik_


func basla(indeks: int, konum: Vector2, zaman := -1.0) -> void:
	_referanslar[indeks] = konum
	if zaman >= 0.0:
		_basma_zamani[indeks] = zaman


# Yön üretmeden süre kadar basılı tutulan bir parmak varsa bir kez true döner (öğretici: "basılı
# tutmak işe yaramaz"). Her parmak için en fazla bir kez.
func durgun_basili(zaman: float, sure: float) -> bool:
	for indeks in _basma_zamani.keys():
		if _yon_verdi.has(indeks) or _uyarildi.has(indeks):
			continue
		if zaman - float(_basma_zamani[indeks]) >= sure:
			_uyarildi[indeks] = true
			return true
	return false


func hareket(indeks: int, konum: Vector2) -> int:
	if not _referanslar.has(indeks):
		return Yon.YOK
	var fark: Vector2 = konum - _referanslar[indeks]
	if fark.length() < esik:
		return Yon.YOK
	_referanslar[indeks] = konum
	son_yon_ilk = not _yon_verdi.has(indeks)
	_yon_verdi[indeks] = true
	return Yon.vektorden(fark)


# Parmak kalktı. Konum ve zaman (sn) verilirse çift dokunuşa bakar: parmak yön üretmediyse bu bir
# dokunuştur; bir önceki dokunuştan kısa süre sonra ve yakın yerdeyse çift dokunuş (true).
# cift_say false ise (dokunuş bir yetenek düğmesinde başladı) dokunuş yine tek dokunuş sayılır ama çift
# dokunuş sayacına girmez: bekleyen ilk dokunuşu siler, kendisi de ilk dokunuş olmaz (ayna açılmaz).
func bitir(indeks: int, konum := Vector2.INF, zaman := -1.0, cift_say := true) -> bool:
	var dokunus: bool = _referanslar.has(indeks) and not _yon_verdi.has(indeks)
	var uzun: bool = _uyarildi.has(indeks)
	_referanslar.erase(indeks)
	_yon_verdi.erase(indeks)
	_basma_zamani.erase(indeks)
	_uyarildi.erase(indeks)
	son_tek_dokunus = false
	if zaman < 0.0:
		return false
	if not dokunus or uzun:
		_son_dokunus_zamani = -INF
		return false
	if not cift_say:
		_son_dokunus_zamani = -INF
		son_tek_dokunus = true
		return false
	if zaman - _son_dokunus_zamani <= CIFT_DOKUNUS_SURESI \
			and konum.distance_to(_son_dokunus_konumu) <= esik * CIFT_DOKUNUS_MESAFE_KATI:
		_son_dokunus_zamani = -INF
		return true
	_son_dokunus_zamani = zaman
	_son_dokunus_konumu = konum
	son_tek_dokunus = true
	return false


# dpi: ekranın fiziksel piksel yoğunluğu (bilinmiyorsa 0)
# olcek: bir viewport biriminin kaç fiziksel piksel olduğu
static func esik_hesapla(dpi: int, olcek: float, kisa_kenar: float) -> float:
	if dpi > 0 and olcek > 0.0:
		return dpi / 25.4 * ESIK_MM / olcek
	return YEDEK_ESIK_ORANI * kisa_kenar

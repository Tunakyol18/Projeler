class_name Ogretici
extends RefCounted

# İlk kez görülen saldırı sırasında oyunun yavaş çekim durum makinesi (PLAN.md §23).
# Engine.time_scale'e dokunmaz; yalnızca oyun deltasını küçültecek çarpanı üretir.

const YAVAS := 1.0 / 3.0
const INIS := 0.3         # Gerçek saniye: 1 → YAVAS.
const DONUS := 0.5        # Gerçek saniye: YAVAS → 1.
const AZAMI_SURE := 15.0  # Güvenlik sınırı: bu gerçek süreden sonra mutlaka normale döner.

enum Asama { YOK, INIYOR, YAVAS, DONUYOR }

var asama: int = Asama.YOK
var ad := ""
var _sure := 0.0
var _toplam_sure := 0.0
var _carpan := 1.0


func basla(ad_: String) -> bool:
	if asama != Asama.YOK:
		return false
	ad = ad_
	asama = Asama.INIYOR
	_sure = 0.0
	_toplam_sure = 0.0
	_carpan = 1.0
	return true


func ilerle(gercek_delta: float, saldiri_bitti: bool) -> String:
	match asama:
		Asama.INIYOR:
			_sure += gercek_delta
			_toplam_sure += gercek_delta
			var p := clampf(_sure / INIS, 0.0, 1.0)
			_carpan = lerpf(1.0, YAVAS, p)
			if _toplam_sure >= AZAMI_SURE - 1e-6:
				asama = Asama.DONUYOR
				_sure = 0.0
			elif _sure >= INIS - 1e-6:
				asama = Asama.YAVAS
				_sure = 0.0
				_carpan = YAVAS
		Asama.YAVAS:
			_toplam_sure += gercek_delta
			_carpan = YAVAS
			if saldiri_bitti or _toplam_sure >= AZAMI_SURE - 1e-6:
				asama = Asama.DONUYOR
				_sure = 0.0
		Asama.DONUYOR:
			_sure += gercek_delta
			var p := clampf(_sure / DONUS, 0.0, 1.0)
			_carpan = lerpf(YAVAS, 1.0, p)
			if _sure >= DONUS - 1e-6:
				var biten := ad
				iptal()
				return biten
	return ""


func hiz_carpani() -> float:
	return _carpan


func iptal() -> void:
	asama = Asama.YOK
	ad = ""
	_sure = 0.0
	_toplam_sure = 0.0
	_carpan = 1.0


func aktif() -> bool:
	return asama != Asama.YOK

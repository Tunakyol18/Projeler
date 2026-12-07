class_name Ogretici
extends RefCounted

# İlk kez görülen saldırıda / tam kalkanda tanıtım → hayalet gösterim → "Sıra sende!" → oyun
# durum makinesi (PLAN.md §25–26). Tanıtım, gösterim ve "Sıra sende!" boyunca gerçek oyun durur
# (hız çarpanı 0); girdi yalnızca "Sıra sende!"de açılır.

const TANITIM_SURESI := 2.5
const SIRA_SENDE_SURESI := 0.9
const AZAMI_GOSTERIM := 14.0  # Güvenlik sınırı: gösterim bu süreden uzun sürmez (gerçek sn).

enum Asama { YOK, TANITIM, GOSTERIM, SIRA_SENDE }

var asama: int = Asama.YOK
var ad := ""
var _sure := 0.0


func basla(ad_: String) -> bool:
	if asama != Asama.YOK:
		return false
	ad = ad_
	asama = Asama.TANITIM
	_sure = 0.0
	return true


func ilerle(gercek_delta: float, gosterim_bitti: bool) -> String:
	match asama:
		Asama.TANITIM:
			_sure += gercek_delta
			if _sure >= TANITIM_SURESI - 1e-6:
				asama = Asama.GOSTERIM
				_sure = 0.0
		Asama.GOSTERIM:
			_sure += gercek_delta
			if gosterim_bitti or _sure >= AZAMI_GOSTERIM - 1e-6:
				asama = Asama.SIRA_SENDE
				_sure = 0.0
		Asama.SIRA_SENDE:
			_sure += gercek_delta
			if _sure >= SIRA_SENDE_SURESI - 1e-6:
				var biten := ad
				iptal()
				return biten
	return ""


func hiz_carpani() -> float:
	return 0.0 if aktif() else 1.0


func girdi_acik() -> bool:
	return asama != Asama.TANITIM and asama != Asama.GOSTERIM


func aktif() -> bool:
	return asama != Asama.YOK


func iptal() -> void:
	asama = Asama.YOK
	ad = ""
	_sure = 0.0

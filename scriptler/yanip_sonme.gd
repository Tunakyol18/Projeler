class_name YanipSonme
extends RefCounted

# Kıskaç uyarısının eşzamanlı yanıp sönme eğrisi (PLAN.md §25):
# ünlem, kalp ve sol alttaki ayna simgesi bu parlaklığı okur.

const YANMA := 0.3
const ARA := 0.15
const SAYI := 2

var _t := -1.0


static func toplam_sure() -> float:
	return SAYI * YANMA + (SAYI - 1) * ARA


static func parlaklik_an(t: float) -> float:
	if t < 0.0:
		return 0.0
	for k in SAYI:
		var bas := k * (YANMA + ARA)
		if t >= bas and t <= bas + YANMA:
			return sin(PI * (t - bas) / YANMA)
	return 0.0


func baslat() -> void:
	_t = 0.0


func sifirla() -> void:
	_t = -1.0


func ilerle(delta: float) -> void:
	if _t < 0.0:
		return
	_t += delta
	if _t >= toplam_sure():
		_t = -1.0


func parlaklik() -> float:
	return parlaklik_an(_t)


func aktif() -> bool:
	return _t >= 0.0

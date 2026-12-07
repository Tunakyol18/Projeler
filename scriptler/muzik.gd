class_name Muzik
extends RefCounted

# Müzikal kalkan (PLAN.md §18): her blok sıralı melodinin bir sonraki notasını çalar (sonda başa
# döner); alttaki pad'in akoru her yeni saldırıda bir sonrakine geçer (La minör i–VI–III–VII).
# Notalar ve akor adları araclar/ses_uret.py'nin ürettiği dosya adlarıyla aynıdır.

const MELODI: Array[int] = [64, 62, 60, 59, 57, 60, 64, 69, 67, 64, 60, 62, 64, 60, 59, 57]
const AKORLAR: Array[String] = ["am", "f", "c", "g"]
const KAYBETME_TEMPO := 126.0  # Bitiş ekranı Ant melodisi (PLAN.md §22, §25; ses_uret.py ANT_TEMPO).
const KAYBETME_VURUS := 32     # 8 ölçü × 4 vuruş.

var akor := 0
var _nota := 0


func blok_notasi() -> int:
	var nota := MELODI[_nota]
	_nota = (_nota + 1) % MELODI.size()
	return nota


func akor_ilerlet() -> void:
	akor = (akor + 1) % AKORLAR.size()


func akor_adi() -> String:
	return AKORLAR[akor]


func sifirla() -> void:
	akor = 0
	_nota = 0

class_name Muzik
extends RefCounted

# Müzikal kalkan (PLAN.md §18): her blok sıralı melodinin bir sonraki notasını çalar (sonda başa
# döner); alttaki pad'in akoru her yeni saldırıda bir sonrakine geçer (La minör i–VI–III–VII).
# Notalar ve akor adları araclar/ses_uret.py'nin ürettiği dosya adlarıyla aynıdır.

const MELODI: Array[int] = [64, 62, 60, 59, 57, 60, 64, 69, 67, 64, 60, 62, 64, 60, 59, 57]
const AKORLAR: Array[String] = ["am", "f", "c", "g"]
const KAYBETME_TEMPO := 126.0  # Bitiş ekranı Ant melodisi (PLAN.md §22, §25; ses_uret.py ANT_TEMPO).
const KAYBETME_VURUS := 32     # 8 ölçü × 4 vuruş.
const BITIS_TEMPOLARI := {
	"normal": 126.0,
	"rekor": 132.0,
	"yakin": 138.0,
	"erken": 116.0,
}
const BITIS_VURUSLARI := {
	"normal": 32,
	"rekor": 32,
	"yakin": 32,
	"erken": 16,
}
const YAKIN_EN_AZ_REKOR := 20
const YAKIN_ORAN := 0.8
const YAKIN_FARK := 10
const ERKEN_ESIK := 15

var akor := 0
var _nota := 0


static func bitis_turu(skor: int, eski_rekor: int, yeni_rekor: bool) -> String:
	if yeni_rekor and eski_rekor > 0:
		return "rekor"
	if eski_rekor >= YAKIN_EN_AZ_REKOR and (skor >= int(ceil(float(eski_rekor) * YAKIN_ORAN)) or eski_rekor - skor <= YAKIN_FARK):
		return "yakin"
	if skor < ERKEN_ESIK:
		return "erken"
	return "normal"


static func bitis_temposu(tur: String) -> float:
	return float(BITIS_TEMPOLARI.get(tur, KAYBETME_TEMPO))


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

class_name Kurtarici
extends RefCounted

# Kurtarıcı (güçlenmiş tam kalkan) patlaması (PLAN.md §58):
# Halka 4 çeyreğe ayrılır, her çeyrek kendi yönünde (üst/sağ/alt/sol) KURTARICI_SURE içinde
# ekran kenarını geçer ve kendi çeyreğindeki (±45°) normal okları temizler. 2026-12-19: oyuncu 4 yükte
# düğmeyle patlatır; parçalar fırlar, biraz ötede süzülür, sonra hızlanıp çıkar.

const KURTARICI_SURE := 0.9    # Kullanıcı: eskinin (0,35) ~2 katı, en fazla 1 sn.
const FIRLAMA_BITIS := 0.25    # Bu orana kadar hızla fırlar (ease-out)...
const SUZULME_BITIS := 0.6     # ...buraya kadar neredeyse durur...
const FIRLAMA_KAT := 1.6       # ...fırlama sonunda yarıçap = başlangıç × bu,
const SUZULME_KAT := 1.75      # süzülme sonunda × bu; sonra hızlanarak (ease-in) ekran dışına.

var aktif := false
var gecen := 0.0
var yaricap := 0.0
var _bas_yaricap := 0.0
var _son_yaricap := 0.0


func baslat(bas_yaricap: float, ekran_boyutu: Vector2) -> void:
	aktif = true
	gecen = 0.0
	_bas_yaricap = bas_yaricap
	var hedef: float = ekran_boyutu.length() * 0.5
	_son_yaricap = hedef if hedef > bas_yaricap else bas_yaricap * 6.0
	yaricap = bas_yaricap


func ilerle(delta: float) -> float:
	if not aktif:
		return 0.0
	gecen += delta
	yaricap = yaricap_orani(clampf(gecen / KURTARICI_SURE, 0.0, 1.0), _bas_yaricap, _son_yaricap)
	if gecen >= KURTARICI_SURE:
		aktif = false
	return yaricap


# t (0..1) anındaki yarıçap: fırla → süzül → hızlanıp çık (azalmaz).
static func yaricap_orani(t: float, bas: float, son: float) -> float:
	var ara: float = bas * FIRLAMA_KAT
	var dur: float = minf(bas * SUZULME_KAT, son)
	ara = minf(ara, dur)
	if t <= FIRLAMA_BITIS:
		var u: float = t / FIRLAMA_BITIS
		return lerpf(bas, ara, 1.0 - pow(1.0 - u, 3.0))
	if t <= SUZULME_BITIS:
		return lerpf(ara, dur, (t - FIRLAMA_BITIS) / (SUZULME_BITIS - FIRLAMA_BITIS))
	var v: float = (t - SUZULME_BITIS) / (1.0 - SUZULME_BITIS)
	return lerpf(dur, son, v * v * v)


func bitti() -> bool:
	return not aktif


func oran() -> float:
	return clampf(gecen / KURTARICI_SURE, 0.0, 1.0)


func sifirla() -> void:
	aktif = false
	gecen = 0.0
	yaricap = 0.0


# Okun merkeze göre düştüğü çeyrek yönünü (±45°) döner.
static func ceyrek_yonu(ok_konum: Vector2, merkez: Vector2) -> int:
	var v: Vector2 = ok_konum - merkez
	if absf(v.x) >= absf(v.y):
		return Yon.SAG if v.x >= 0.0 else Yon.SOL
	return Yon.ASAGI if v.y >= 0.0 else Yon.YUKARI


# Çarpışma mesafe + yön ile (PLAN.md §7): mavi oklar temizlenmez; ok kendi çeyreğindeki
# parçanın o anki yarıçapından küçük mesafedeyse temizlenir.
static func temizlenir_mi(ok_konum: Vector2, merkez: Vector2, yaricap_: float, mavi: bool = false) -> bool:
	if mavi or yaricap_ <= 0.0:
		return false
	var _ceyrek: int = ceyrek_yonu(ok_konum, merkez)
	return ok_konum.distance_to(merkez) < yaricap_

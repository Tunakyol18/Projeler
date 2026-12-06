class_name CifteKalkan
extends RefCounted

# Ayna kalkanı (eski adı çifte kalkan) hakkı (PLAN.md §13.5): her GEREKEN_BLOK blokta bir hak kazanılır (en fazla 1;
# hak varken sayaç durur). Oyuncu hakkı açarsa kalkanın karşısında ikinci bir kalkan belirir;
# SURE dolunca ya da karşı taraf AZAMI_BLOK ok blokladığında kapanır. Açılmayan hak, eski
# koruma halkası gibi kalbe değen bir oku yutar.

const GEREKEN_BLOK := 40
const SURE := 8.0         # Kullanıcı (2026-12-06): ok toleransı uzatıldı (5 → 8 sn, 3 → 6 ok).
const AZAMI_BLOK := 6

var sayac := 0
var hak_var := false
var acik := false
var kalan_sure := 0.0
var kalan_blok := 0


# Hak bu blokla yeni kazanıldıysa true.
func blok_kaydet() -> bool:
	if hak_var:
		return false
	sayac += 1
	if sayac >= GEREKEN_BLOK:
		hak_var = true
		return true
	return false


# Hak varsa ve kalkan kapalıysa açar (hak harcanır); açıldıysa true.
func ac() -> bool:
	if not hak_var or acik:
		return false
	hak_var = false
	sayac = 0
	acik = true
	kalan_sure = SURE
	kalan_blok = AZAMI_BLOK
	return true


# Açıksa süreyi düşürür; bu çağrıda kapandıysa true.
func ilerle(delta: float) -> bool:
	if not acik:
		return false
	kalan_sure -= delta
	if kalan_sure <= 0.0:
		_kapat()
		return true
	return false


# Karşı kalkanın bir blokunu sayar; blok hakkı bitip kapandıysa true.
func karsi_blok() -> bool:
	if not acik:
		return false
	kalan_blok -= 1
	if kalan_blok <= 0:
		_kapat()
		return true
	return false


# Hak varsa kalbe değen oku yutar (hak gider, sayaç sıfırlanır); yuttuysa true.
func hakki_kullan() -> bool:
	if not hak_var:
		return false
	hak_var = false
	sayac = 0
	return true


func _kapat() -> void:
	acik = false
	kalan_sure = 0.0
	kalan_blok = 0

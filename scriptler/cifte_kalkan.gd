class_name CifteKalkan
extends RefCounted

# Ayna kalkanı (eski adı çifte kalkan) ve koruma halkası (PLAN.md §13.5): her GEREKEN_BLOK blokta
# ayna hakkı da halka da dolar (ikisi de en fazla 1; ikisi doluyken sayaç durur). Oyuncu hakkı
# açarsa kalkanın karşısında ikinci bir kalkan belirir; SURE dolunca ya da karşı taraf AZAMI_BLOK
# ok blokladığında kapanır. Halka ayrıdır (kullanıcı, 2026-12-07): ayna açılınca kalır ve kalbe
# değen bir oku yutar; kırılınca ayna hakkı gitmez.

const GEREKEN_BLOK := 40
const SURE := 8.0         # Kullanıcı (2026-12-06): ok toleransı uzatıldı (5 → 8 sn, 3 → 6 ok).
const AZAMI_BLOK := 6

var sayac := 0
var hak_var := false    # Ayna hakkı (çift dokunuş / Boşluk).
var halka_var := false  # Yedek can (kalbin etrafındaki halka).
var acik := false
var kalan_sure := 0.0
var kalan_blok := 0


# Hak bu blokla yeni kazanıldıysa (ayna hakkı ve halka doldu) true.
func blok_kaydet() -> bool:
	if hak_var and halka_var:
		return false
	sayac += 1
	if sayac >= GEREKEN_BLOK:
		hak_ver()
		return true
	return false


# Ayna hakkını ve halkayı doldurur (40 blok ya da bölümün verdiği hak).
func hak_ver() -> void:
	hak_var = true
	halka_var = true
	sayac = 0


# Hak varsa ve kalkan kapalıysa açar (ayna hakkı harcanır, halka kalır); açıldıysa true.
func ac() -> bool:
	if not hak_var or acik:
		return false
	hak_var = false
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


# Halka varsa kalbe değen oku yutar (halka gider, ayna hakkı kalır); yuttuysa true.
func hakki_kullan() -> bool:
	if not halka_var:
		return false
	halka_var = false
	return true


func _kapat() -> void:
	acik = false
	kalan_sure = 0.0
	kalan_blok = 0

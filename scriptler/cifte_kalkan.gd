class_name CifteKalkan
extends RefCounted

# Ayna kalkanı (eski adı çifte kalkan) ve tam kalkan (koruma halkası) (PLAN.md §26): sayaçlar
# ayrıdır — ayna hakkı her AYNA_BLOK (30) blokta bir, tam kalkan hız kademesi 1–2'de 50, 3–4'te
# 25 blokta bir dolar (ikisi de en fazla 1; her biri doluyken kendi sayacı durur, açık ayna yeni
# hakka sayar). Oyuncu hakkı açarsa kalkanın karşısında ikinci bir kalkan belirir; SURE dolunca
# ya da karşı taraf AZAMI_BLOK ok blokladığında kapanır. Tam kalkan ayrıdır: ayna açılınca kalır
# ve kalbe değen bir oku yutar; kırılınca ayna hakkı gitmez.

const AYNA_BLOK := 30
const HALKA_BLOK_YAVAS := 50
const HALKA_BLOK_HIZLI := 25
const HALKA_HIZLI_KADEME := 3
const KAZANC_AYNA := 1
const KAZANC_HALKA := 2
const SURE := 8.0         # Kullanıcı (2026-12-06): ok toleransı uzatıldı (5 → 8 sn, 3 → 6 ok).
const AZAMI_BLOK := 6

var ayna_sayac := 0
var halka_sayac := 0
var hak_var := false    # Ayna hakkı (çift dokunuş / Boşluk).
var halka_var := false  # Yedek can (kalbin etrafındaki tam kalkan).
var acik := false
var kalan_sure := 0.0
var kalan_blok := 0


static func halka_gereken(kademe: int) -> int:
	return HALKA_BLOK_HIZLI if kademe >= HALKA_HIZLI_KADEME else HALKA_BLOK_YAVAS


# Bu blokla kazanılanların bit maskesini döner (0 = yok, KAZANC_AYNA | KAZANC_HALKA).
func blok_kaydet(kademe: int) -> int:
	var kazanc := 0
	if not hak_var:
		ayna_sayac += 1
		if ayna_sayac >= AYNA_BLOK:
			hak_var = true
			ayna_sayac = 0
			kazanc |= KAZANC_AYNA
	if not halka_var:
		halka_sayac += 1
		if halka_sayac >= halka_gereken(kademe):
			halka_var = true
			halka_sayac = 0
			kazanc |= KAZANC_HALKA
	return kazanc


# Ayna hakkını ve tam kalkanı doldurur (bölümün verdiği hak).
func hak_ver() -> void:
	hak_var = true
	halka_var = true
	ayna_sayac = 0
	halka_sayac = 0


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


func kapat() -> void:
	_kapat()


func _kapat() -> void:
	acik = false
	kalan_sure = 0.0
	kalan_blok = 0

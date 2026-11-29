class_name HalkaSayaci
extends RefCounted

# Koruma halkası: her GEREKEN blokta bir halka kazanılır; halka kalbe değen bir oku yutar.
# En fazla bir halka birikir; halka varken sayaç durur, kullanılınca sıfırdan başlar.

const GEREKEN := 25

var sayac := 0
var halka_var := false


# Halka bu blokla yeni kazanıldıysa true.
func blok_kaydet() -> bool:
	if halka_var:
		return false
	sayac += 1
	if sayac >= GEREKEN:
		halka_var = true
		return true
	return false


# Halka varsa tüketir ve true döner.
func halkayi_kullan() -> bool:
	if not halka_var:
		return false
	halka_var = false
	sayac = 0
	return true

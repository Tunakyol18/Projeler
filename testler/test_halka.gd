extends TestTemel

const BETIK := "res://scriptler/halka_sayaci.gd"


func _sayac() -> Object:
	return ornek_olustur(BETIK)


func test_25_blokta_halka() -> void:
	var h = _sayac()
	if h == null:
		return
	for i in 24:
		dogrula(h.blok_kaydet() == false, "%d. blokta halka gelmemeli" % (i + 1))
	dogrula(h.halka_var == false, "24 blokta halka olmamalı")
	dogrula(h.blok_kaydet() == true, "25. blokta halka gelmeli")
	dogrula(h.halka_var == true, "25 blokta halka olmalı")


func test_en_fazla_bir() -> void:
	var h = _sayac()
	if h == null:
		return
	for i in 25:
		h.blok_kaydet()
	var sayac_once: int = h.sayac
	for i in 30:
		dogrula(h.blok_kaydet() == false, "halka varken yeni halka gelmemeli")
	dogrula(h.sayac == sayac_once, "halka varken sayaç artmamalı")


func test_kullaninca_sifirlanir() -> void:
	var h = _sayac()
	if h == null:
		return
	for i in 25:
		h.blok_kaydet()
	dogrula(h.halkayi_kullan() == true, "halka varken kullanılabilmeli")
	dogrula(h.halka_var == false, "kullanınca halka gitmeli")
	dogrula(h.sayac == 0, "kullanınca sayaç 0 olmalı")
	dogrula(h.halkayi_kullan() == false, "halka yokken kullanılamamalı")


func test_kullandiktan_sonra_tekrar_25() -> void:
	var h = _sayac()
	if h == null:
		return
	for i in 25:
		h.blok_kaydet()
	h.halkayi_kullan()
	for i in 24:
		h.blok_kaydet()
	dogrula(h.halka_var == false, "kullandıktan sonra 24 blokta halka olmamalı")
	dogrula(h.blok_kaydet() == true, "kullandıktan sonra 25. blokta yeni halka gelmeli")

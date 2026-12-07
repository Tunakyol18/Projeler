extends TestTemel

const BETIK := "res://scriptler/cifte_kalkan.gd"


func _kalkan() -> Object:
	return ornek_olustur(BETIK)


func test_30_blokta_ayna() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 29:
		dogrula(c.blok_kaydet(1) == 0, "%d. blokta hak gelmemeli" % (i + 1))
	dogrula(c.hak_var == false, "29 blokta ayna hakkı olmamalı")
	var kazanc: int = c.blok_kaydet(1)
	dogrula((kazanc & c.KAZANC_AYNA) != 0 and (kazanc & c.KAZANC_HALKA) == 0,
		"30. blokta yalnız KAZANC_AYNA dönmeli, %d" % kazanc)
	dogrula(c.hak_var == true, "30 blokta ayna hakkı olmalı")
	dogrula(c.halka_var == false, "30 blokta tam kalkan henüz olmamalı")


func test_halka_yavasta_50() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 49:
		c.blok_kaydet(1)
	dogrula(c.halka_var == false, "kademe 1'de 49 blokta halka olmamalı")
	var kazanc: int = c.blok_kaydet(1)
	dogrula((kazanc & c.KAZANC_HALKA) != 0, "kademe 1'de 50. blokta KAZANC_HALKA dönmeli, %d" % kazanc)
	dogrula(c.halka_var == true, "50 blokta halka dolmalı")


func test_halka_hizlida_25() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 24:
		dogrula(c.blok_kaydet(3) == 0, "kademe 3'te %d. blokta kazanç olmamalı" % (i + 1))
	var k3: int = c.blok_kaydet(3)
	dogrula((k3 & c.KAZANC_HALKA) != 0 and c.halka_var, "kademe 3'te 25. blokta halka dolmalı")
	dogrula(c.halka_gereken(4) == 25, "kademe 4'te halka eşiği 25 olmalı")
	var c4 = _kalkan()
	for i in 24:
		c4.blok_kaydet(4)
	dogrula((c4.blok_kaydet(4) & c4.KAZANC_HALKA) != 0, "kademe 4'te 25. blokta halka dolmalı")


func test_kademe_yukselince_esik_gecilmisse_hemen() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 30:
		c.blok_kaydet(2)
	dogrula(c.halka_var == false, "kademe 2'de 30 blokta halka olmamalı")
	var kazanc: int = c.blok_kaydet(3)
	dogrula((kazanc & c.KAZANC_HALKA) != 0 and c.halka_var,
		"kademe 3'e geçince eşik zaten geçildiyse sıradaki blokta halka gelmeli")


func test_ayna_dolunca_ayna_sayaci_durur() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 30:
		c.blok_kaydet(1)
	dogrula(c.hak_var and c.ayna_sayac == 0, "30 blokta ayna dolup sayacı 0'lanmalı")
	for i in 20:
		c.blok_kaydet(1)
	dogrula(c.ayna_sayac == 0, "ayna doluyken ayna_sayac 0 kalmalı, %d" % c.ayna_sayac)
	dogrula(c.halka_var, "ayna doluyken halka sayacı saymayı sürdürüp 50'de dolmalı")


func test_halka_dolunca_halka_sayaci_durur() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 25:
		c.blok_kaydet(3)
	dogrula(c.halka_var and c.halka_sayac == 0, "halka dolup sayacı 0'lanmalı")
	for i in 10:
		c.blok_kaydet(3)
	dogrula(c.halka_sayac == 0, "halka doluyken halka_sayac 0 kalmalı, %d" % c.halka_sayac)
	dogrula(c.hak_var, "halka doluyken ayna sayacı 30'da dolmalı")


func test_acikken_ayna_yeni_hakka_sayar() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	c.ac()
	for i in 29:
		dogrula(c.blok_kaydet(1) == 0, "açıldıktan sonra 29 blokta yeni hak gelmemeli")
	var kazanc: int = c.blok_kaydet(1)
	dogrula((kazanc & c.KAZANC_AYNA) != 0, "açıldıktan sonra 30. blokta yeni ayna hakkı gelmeli")
	dogrula(c.hak_var and c.halka_var, "yeni hakla ayna hakkı dolmalı, halka durmalı")


func test_hak_ver_ikisini_doldurur() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 10:
		c.blok_kaydet(1)
	c.hak_ver()
	dogrula(c.hak_var and c.halka_var, "hak_ver ikisini de doldurmalı")
	dogrula(c.ayna_sayac == 0 and c.halka_sayac == 0, "hak_ver iki sayacı da 0'lamalı")


func test_ac() -> void:
	var c = _kalkan()
	if c == null:
		return
	dogrula(c.ac() == false, "hak yokken açılmamalı")
	dogrula(c.acik == false, "hak yokken kapalı kalmalı")
	c.hak_ver()
	dogrula(c.ac() == true, "hak varken açılmalı")
	dogrula(c.acik == true, "açılınca açık olmalı")
	dogrula(c.hak_var == false, "açılınca hak gitmeli")
	dogrula(c.halka_var == true, "açılınca halka kalmalı")
	dogrula(c.ayna_sayac == 0, "açılınca ayna sayacı 0 olmalı")
	dogrula(is_equal_approx(c.kalan_sure, 8.0), "açılınca kalan süre 8 sn olmalı")
	dogrula(c.kalan_blok == 6, "açılınca 6 blok hakkı olmalı")
	dogrula(c.ac() == false, "açıkken tekrar açılmamalı")


func test_sure_dolunca_kapanir() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	c.ac()
	dogrula(c.ilerle(7.9) == false, "7,9 sn'de kapanmamalı")
	dogrula(c.acik == true, "7,9 sn'de açık kalmalı")
	dogrula(c.ilerle(0.2) == true, "8 sn dolunca kapandı bildirmeli")
	dogrula(c.acik == false, "8 sn dolunca kapanmalı")
	dogrula(c.ilerle(1.0) == false, "kapalıyken tekrar kapandı bildirmemeli")


func test_alti_karsi_blokta_kapanir() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	c.ac()
	for i in 5:
		dogrula(c.karsi_blok() == false, "%d. karşı blokta kapanmamalı" % (i + 1))
	dogrula(c.karsi_blok() == true, "6. karşı blokta kapanmalı")
	dogrula(c.acik == false, "6 karşı bloktan sonra kapalı olmalı")


func test_acikken_halka_vurusu_yutar() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	c.ac()
	dogrula(c.hakki_kullan() == true, "ayna açıkken üçüncü taraftan gelen oku halka yutmalı")
	dogrula(c.halka_var == false and c.acik, "yutunca halka gitmeli, ayna açık kalmalı")


func test_hak_vurusu_yutar() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	dogrula(c.hakki_kullan() == true, "halka varken vuruşu yutmalı")
	dogrula(c.halka_var == false, "yuttuktan sonra halka gitmeli")
	dogrula(c.hak_var == true, "halka kırılınca ayna hakkı kalmalı")
	dogrula(c.hakki_kullan() == false, "halka yokken yutmamalı")
	for i in 49:
		c.blok_kaydet(1)
	dogrula((c.blok_kaydet(1) & c.KAZANC_HALKA) != 0, "yuttuktan sonra 50. blokta halka geri gelmeli")
	dogrula(c.halka_var == true, "50 blokta halka dolmalı")

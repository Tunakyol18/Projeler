extends TestTemel

const BETIK := "res://scriptler/cifte_kalkan.gd"


func _kalkan() -> Object:
	return ornek_olustur(BETIK)


func _hak_kazandir(c: Object) -> void:
	for i in c.GEREKEN_BLOK:
		c.blok_kaydet()


func test_40_blokta_hak() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 39:
		dogrula(c.blok_kaydet() == false, "%d. blokta hak gelmemeli" % (i + 1))
	dogrula(c.hak_var == false, "39 blokta hak olmamalı")
	dogrula(c.blok_kaydet() == true, "40. blokta hak gelmeli")
	dogrula(c.hak_var == true, "40 blokta hak olmalı")
	dogrula(c.halka_var == true, "40 blokta halka da gelmeli")


func test_hak_varken_sayac_durur() -> void:
	var c = _kalkan()
	if c == null:
		return
	_hak_kazandir(c)
	var sayac_once: int = c.sayac
	for i in 30:
		dogrula(c.blok_kaydet() == false, "hak varken yeni hak gelmemeli")
	dogrula(c.sayac == sayac_once, "hak varken sayaç artmamalı")


func test_ac() -> void:
	var c = _kalkan()
	if c == null:
		return
	dogrula(c.ac() == false, "hak yokken açılmamalı")
	dogrula(c.acik == false, "hak yokken kapalı kalmalı")
	_hak_kazandir(c)
	dogrula(c.ac() == true, "hak varken açılmalı")
	dogrula(c.acik == true, "açılınca açık olmalı")
	dogrula(c.hak_var == false, "açılınca hak gitmeli")
	# Kullanıcı (2026-12-07, tablet): ayna açılınca halka (yedek can) kalsın.
	dogrula(c.halka_var == true, "açılınca halka kalmalı")
	dogrula(c.sayac == 0, "açılınca sayaç 0 olmalı")
	# Kullanıcı (2026-12-06, tablet): ayna kalkanının ok toleransı uzatıldı (3 → 6 ok, 5 → 8 sn).
	dogrula(is_equal_approx(c.kalan_sure, 8.0), "açılınca kalan süre 8 sn olmalı")
	dogrula(c.kalan_blok == 6, "açılınca 6 blok hakkı olmalı")
	dogrula(c.ac() == false, "açıkken tekrar açılmamalı")


func test_sure_dolunca_kapanir() -> void:
	var c = _kalkan()
	if c == null:
		return
	_hak_kazandir(c)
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
	_hak_kazandir(c)
	c.ac()
	for i in 5:
		dogrula(c.karsi_blok() == false, "%d. karşı blokta kapanmamalı" % (i + 1))
	dogrula(c.karsi_blok() == true, "6. karşı blokta kapanmalı")
	dogrula(c.acik == false, "6 karşı bloktan sonra kapalı olmalı")


func test_acikken_halka_vurusu_yutar() -> void:
	var c = _kalkan()
	if c == null:
		return
	_hak_kazandir(c)
	c.ac()
	dogrula(c.hakki_kullan() == true, "ayna açıkken üçüncü taraftan gelen oku halka yutmalı")
	dogrula(c.halka_var == false and c.acik, "yutunca halka gitmeli, ayna açık kalmalı")


func test_acikken_bloklar_yeni_hakka_sayar() -> void:
	var c = _kalkan()
	if c == null:
		return
	_hak_kazandir(c)
	c.ac()
	for i in 39:
		c.blok_kaydet()
	dogrula(c.blok_kaydet() == true, "açıldıktan sonra 40. blokta yeni hak gelmeli")
	dogrula(c.hak_var and c.halka_var, "yeni hakla ayna hakkı dolmalı, halka durmalı")


func test_hak_vurusu_yutar() -> void:
	var c = _kalkan()
	if c == null:
		return
	_hak_kazandir(c)
	dogrula(c.hakki_kullan() == true, "halka varken vuruşu yutmalı")
	dogrula(c.halka_var == false, "yuttuktan sonra halka gitmeli")
	dogrula(c.hak_var == true, "halka kırılınca ayna hakkı kalmalı")
	dogrula(c.hakki_kullan() == false, "halka yokken yutmamalı")
	for i in 39:
		c.blok_kaydet()
	dogrula(c.blok_kaydet() == true, "yuttuktan sonra 40. blokta halka geri gelmeli")
	dogrula(c.halka_var == true, "40 blokta halka dolmalı")

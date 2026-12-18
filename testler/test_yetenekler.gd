extends TestTemel

const BETIK := "res://scriptler/yetenekler.gd"


func _yetenek() -> Object:
	return ornek_olustur(BETIK)


# n kez blok kaydeder, son olayı döner.
func _bloklar(y: Object, n: int, kademe: int, halka_var: bool, puan: int = 1) -> int:
	var olay := 0
	for i in n:
		olay = y.blok_kaydet(puan, kademe, halka_var)
	return olay


func test_kademe1_hic_saymaz() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 100:
		dogrula(y.blok_kaydet(1, 1, false) == 0, "kademe 1'de olay olmamalı")
	dogrula(y.sayac == 0, "kademe 1'de sayaç 0 kalmalı, %d" % y.sayac)
	dogrula(y.kalkan_hakki == false, "kademe 1'de hak gelmemeli")
	dogrula(y.ulti_dolum == 0, "kademe 1'de ulti dolmamalı")


func test_25_blokta_hak() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 24:
		dogrula(y.blok_kaydet(1, 2, false) == 0, "%d. blokta olay olmamalı" % (i + 1))
	dogrula(not y.kalkan_hakki, "24 blokta hak olmamalı")
	var olay: int = y.blok_kaydet(1, 2, false)
	dogrula(olay == y.OLAY_HAK, "25. blokta OLAY_HAK dönmeli, %d" % olay)
	dogrula(y.kalkan_hakki, "25. blokta hak gelmeli")
	dogrula(y.sayac == 0, "tıktan sonra sayaç 0 olmalı, %d" % y.sayac)


func test_hak_varken_sayac_25te_durur() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 25, 2, false)
	dogrula(y.kalkan_hakki, "25 blokta hak gelmeli")
	# Hak varken sayaç 25'e kadar dolar ve orada durur; sonraki 10 blok da onu taşırmaz.
	for i in 35:
		dogrula(y.blok_kaydet(1, 2, false) == 0, "hak varken olay olmamalı")
	dogrula(y.sayac == 25, "hak varken sayaç 25'te durmalı, %d" % y.sayac)
	dogrula(y.kalkan_hakki, "hak kalmalı")
	dogrula(is_equal_approx(y.kalkan_orani(), 1.0), "kalkan_orani 1.0 olmalı, %f" % y.kalkan_orani())


func test_takinca_sayac_sifir() -> void:
	var y = _yetenek()
	if y == null:
		return
	dogrula(y.kalkan_tak() == false, "hak yokken takılmamalı")
	_bloklar(y, 60, 2, false)
	dogrula(y.sayac == 25, "takmadan önce sayaç 25'te beklemeli, %d" % y.sayac)
	dogrula(y.kalkan_tak() == true, "hak varken takılmalı")
	dogrula(y.sayac == 0, "takınca sayaç 0 olmalı, %d" % y.sayac)
	dogrula(y.yuk == 0, "takınca yük 0 olmalı")
	dogrula(y.kalkan_hakki == false, "takınca hak gitmeli")
	dogrula(y.kalkan_tak() == false, "hak harcandıktan sonra tekrar takılmamalı")


func test_kademe2_yuk_yok() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 50:
		dogrula(y.blok_kaydet(1, 2, true) == 0, "kademe 2'de halka takılıyken olay olmamalı")
	dogrula(y.yuk == 0, "kademe 2'de yük olmamalı, %d" % y.yuk)
	dogrula(y.sayac == 25, "kademe 2'de sayaç 25'te durmalı, %d" % y.sayac)
	dogrula(not y.kalkan_hakki, "halka varken hak gelmemeli")


func test_kademe3_yukler() -> void:
	var y = _yetenek()
	if y == null:
		return
	for tur in 3:
		for i in 24:
			dogrula(y.blok_kaydet(1, 3, true) == 0, "tıklar arası olay olmamalı")
		var olay: int = y.blok_kaydet(1, 3, true)
		dogrula(olay == y.OLAY_YUK, "%d. tıkta OLAY_YUK dönmeli, %d" % [tur + 1, olay])
		dogrula(y.yuk == tur + 1, "%d. tıkta yük %d olmalı" % [tur + 1, tur + 1])
	_bloklar(y, 24, 3, true)
	var son: int = y.blok_kaydet(1, 3, true)
	dogrula(son == (y.OLAY_YUK | y.OLAY_HAZIR), "100. blokta OLAY_YUK|OLAY_HAZIR dönmeli, %d" % son)
	dogrula(y.yuk == 4, "100 blokta yük 4 olmalı, %d" % y.yuk)
	for i in 25:
		dogrula(y.blok_kaydet(1, 3, true) == 0, "yük doluyken olay olmamalı")
	dogrula(y.yuk == 4, "yük 4'te kalmalı")
	dogrula(y.sayac == 25, "yük doluyken sayaç 25'te durmalı, %d" % y.sayac)


func test_kilpayi_devri() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 24, 2, false)
	var olay: int = y.blok_kaydet(y.KIL_PAYI_PUANI, 2, false)
	dogrula(olay == y.OLAY_HAK, "kılpayı 24→27: OLAY_HAK dönmeli, %d" % olay)
	dogrula(y.sayac == 2, "kılpayı devrinde sayaç 2 olmalı, %d" % y.sayac)
	# Hak varken devir olmaz: sayaç 25'te durur.
	var y2 = _yetenek()
	y2.kalkan_hakki = true
	_bloklar(y2, 24, 2, false)
	dogrula(y2.blok_kaydet(y2.KIL_PAYI_PUANI, 2, false) == 0, "hak varken kılpayı olay vermemeli")
	dogrula(y2.sayac == 25, "hak varken kılpayı sayacı 25'te durdurmalı, %d" % y2.sayac)


func test_kirilinca_sifir() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 60, 3, true)
	dogrula(y.yuk == 2, "60 blokta yük 2 olmalı, %d" % y.yuk)
	dogrula(y.sayac == 10, "60 blokta sayaç 10 olmalı, %d" % y.sayac)
	y.halka_kirildi()
	dogrula(y.yuk == 0, "kırılınca yük 0 olmalı")
	dogrula(y.sayac == 0, "kırılınca sayaç 0 olmalı")


func test_kademe2den_3e_gecis() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 30, 2, true)
	dogrula(y.sayac == 25 and y.yuk == 0, "kademe 2'de sayaç 25'te durmalı, yük 0")
	var olay: int = y.blok_kaydet(1, 3, true)
	dogrula(olay == y.OLAY_YUK, "kademe 3'te ilk blokta OLAY_YUK dönmeli, %d" % olay)
	dogrula(y.yuk == 1, "kademe 3'te ilk blokta yük 1 olmalı, %d" % y.yuk)
	dogrula(y.sayac == 1, "duran sayaç +1 → tık sonrası 1 olmalı, %d" % y.sayac)


func test_ulti_kademe4ten_once_dolmaz() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 200, 3, false)
	dogrula(y.ulti_dolum == 0, "kademe 3'te ulti dolmamalı, %d" % y.ulti_dolum)


func test_ulti_100de_hazir() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 99:
		var olay: int = y.blok_kaydet(1, 4, false)
		dogrula((olay & y.OLAY_ULTI_HAZIR) == 0, "%d. blokta OLAY_ULTI_HAZIR olmamalı" % (i + 1))
	dogrula(y.ulti_dolum == 99, "99 blokta dolum 99 olmalı, %d" % y.ulti_dolum)
	var yuzuncu: int = y.blok_kaydet(1, 4, false)
	dogrula((yuzuncu & y.OLAY_ULTI_HAZIR) != 0, "100. blokta OLAY_ULTI_HAZIR olmalı")
	dogrula(y.ulti_dolum == 100, "100 blokta dolum 100 olmalı")
	dogrula(is_equal_approx(y.ulti_orani(), 1.0), "ulti_orani 1.0 olmalı")
	var sonraki: int = y.blok_kaydet(1, 4, false)
	dogrula((sonraki & y.OLAY_ULTI_HAZIR) == 0, "101. blokta OLAY_ULTI_HAZIR tekrar gelmemeli")
	dogrula(y.ulti_dolum == 100, "dolum 100'de kalmalı, %d" % y.ulti_dolum)


func test_ulti_kilpayi_3() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 33:
		dogrula((y.blok_kaydet(y.KIL_PAYI_PUANI, 4, false) & y.OLAY_ULTI_HAZIR) == 0,
			"%d. kılpayında ulti hazır olmamalı" % (i + 1))
	dogrula(y.ulti_dolum == 99, "33 kılpayında dolum 99 olmalı, %d" % y.ulti_dolum)
	dogrula((y.blok_kaydet(1, 4, false) & y.OLAY_ULTI_HAZIR) != 0, "33 kılpayı + 1 blokta ulti hazır olmalı")
	dogrula(y.ulti_dolum == 100, "dolum 100 olmalı")


func test_ulti_baslat_ve_bitis() -> void:
	var y = _yetenek()
	if y == null:
		return
	dogrula(y.ulti_baslat() == false, "dolu değilken ulti başlamamalı")
	_bloklar(y, 50, 4, false)
	dogrula(y.ulti_baslat() == false, "dolum 50 iken ulti başlamamalı")
	dogrula(y.ulti_dolum == 50 and not y.ulti_aktif, "başlamayınca dolum korunmalı")
	_bloklar(y, 50, 4, false)
	dogrula(y.ulti_baslat() == true, "dolunca ulti başlamalı")
	dogrula(y.ulti_dolum == 0, "başlayınca dolum 0 olmalı")
	dogrula(y.ulti_aktif, "başlayınca ulti aktif olmalı")
	dogrula(is_equal_approx(y.ulti_kalan, y.ULTI_SURE), "başlayınca kalan süre ULTI_SURE olmalı")
	dogrula(y.ulti_baslat() == false, "aktifken tekrar başlamamalı")
	dogrula(y.ilerle(y.ULTI_SURE - 0.1) == false, "süre dolmadan bitmemeli")
	dogrula(y.ulti_aktif, "süre dolmadan aktif kalmalı")
	dogrula(y.ilerle(0.2) == true, "süre dolunca bitti bildirmeli")
	dogrula(y.ulti_aktif == false, "süre dolunca aktif olmamalı")
	dogrula(y.ilerle(1.0) == false, "aktif değilken tekrar bitti bildirmemeli")


func test_ulti_sirasinda_dolum_artmaz() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 100, 4, false)
	y.ulti_baslat()
	_bloklar(y, 50, 4, false)
	dogrula(y.ulti_dolum == 0, "ulti aktifken dolum artmamalı, %d" % y.ulti_dolum)


func test_olum_ultiyi_iptal_eder_dolumu_korur() -> void:
	var y = _yetenek()
	if y == null:
		return
	_bloklar(y, 100, 4, false)
	y.ulti_baslat()
	y.olum()
	dogrula(y.ulti_aktif == false, "ölünce ulti iptal olmalı")
	dogrula(y.ulti_dolum == 0, "aktif ulti iptalinde dolum 0 kalmalı, %d" % y.ulti_dolum)
	dogrula(y.ilerle(1.0) == false, "iptal edilen ulti bitti bildirmemeli")
	var y2 = _yetenek()
	_bloklar(y2, 60, 4, false)
	y2.olum()
	dogrula(y2.ulti_dolum == 60, "ölünce dolum 60 korunmalı, %d" % y2.ulti_dolum)


func test_acik_mi() -> void:
	var s = load(BETIK)
	if s == null:
		dogrula(false, "betik yüklenemedi")
		return
	dogrula(s.acik_mi("kalkan", 1) == false, "kalkan kademe 1'de kapalı")
	dogrula(s.acik_mi("kalkan", 2) == true, "kalkan kademe 2'de açık")
	dogrula(s.acik_mi("yuk", 2) == false, "yük kademe 2'de kapalı")
	dogrula(s.acik_mi("yuk", 3) == true, "yük kademe 3'te açık")
	dogrula(s.acik_mi("ulti", 3) == false, "ulti kademe 3'te kapalı")
	dogrula(s.acik_mi("ulti", 4) == true, "ulti kademe 4'te açık")


# --- Eşikli kayıt (Ustalık) ve elle patlama (2026-12-19) ---

func test_esikli_hak_50() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 49:
		dogrula(y.blok_kaydet_esik(1, 50, 0, false) == 0, "%d. blokta olay olmamalı" % (i + 1))
	var olay: int = y.blok_kaydet_esik(1, 50, 0, false)
	dogrula(olay == y.OLAY_HAK, "50. blokta OLAY_HAK, %d" % olay)
	dogrula(y.kalkan_hakki, "50. blokta hak gelmeli")
	dogrula(is_equal_approx(y.kalkan_orani(), 0.0), "hak sonrası oran 0")
	y.blok_kaydet_esik(1, 50, 0, true)
	dogrula(y.ulti_dolum == 0, "eşikli kayıt ultiyi doldurmaz")


func test_esikli_yuk_6() -> void:
	var y = _yetenek()
	if y == null:
		return
	var olay := 0
	for i in 24:
		olay = y.blok_kaydet_esik(1, 25, y.USTALIK_YUK_ESIK, true)
	dogrula(y.yuk == 4, "24 blokta 4 yük, %d" % y.yuk)
	dogrula((olay & y.OLAY_HAZIR) != 0, "4. yükte OLAY_HAZIR")
	dogrula(y.patlamaya_hazir(), "4 yükte patlamaya hazır")


func test_esikli_yuk_kapali() -> void:
	var y = _yetenek()
	if y == null:
		return
	for i in 100:
		dogrula(y.blok_kaydet_esik(1, 25, 0, true) == 0, "yük kapalıyken olay olmamalı")
	dogrula(y.yuk == 0, "yük kapalıyken yük 0")


func test_patlat() -> void:
	var y = _yetenek()
	if y == null:
		return
	y.yuk = 3
	y.sayac = 5
	dogrula(not y.patlat(), "3 yükte patlamaz")
	dogrula(y.yuk == 3, "patlamayınca yük kalır")
	y.yuk = 4
	dogrula(y.patlat(), "4 yükte patlar")
	dogrula(y.yuk == 0 and y.sayac == 0, "patlayınca yük ve sayaç 0")


func test_ulti_suresi_10() -> void:
	var y = _yetenek()
	if y == null:
		return
	dogrula(is_equal_approx(y.ULTI_SURE, 10.0), "ULTI_SURE 10 sn")

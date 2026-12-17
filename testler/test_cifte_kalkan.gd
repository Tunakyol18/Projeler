extends TestTemel

const BETIK := "res://scriptler/cifte_kalkan.gd"


func _kalkan() -> Object:
	return ornek_olustur(BETIK)


# Ayna hakkı artık blokla kazanılmaz: yalnızca Kıskaç saldırısı verir (bkz. 2026-12-12 tasarımı).
func test_blok_ayna_hakki_vermez() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 100:
		c.blok_kaydet(1)
	dogrula(c.hak_var == false, "100 blokta ayna hakkı verilmemeli")
	dogrula(c.halka_var == true, "100 blokta halka dolmalı")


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
	dogrula(c.hak_var == false, "bloklar halka doluyken de ayna hakkı vermemeli")


func test_hak_ver_halkayi_doldurur() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 10:
		c.blok_kaydet(1)
	c.hak_ver()
	dogrula(c.hak_var and c.halka_var, "hak_ver ikisini de doldurmalı")
	dogrula(c.halka_sayac == 0, "hak_ver halka sayacını 0'lamalı")


func test_hak_sil() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.hak_ver()
	c.hak_sil()
	dogrula(c.hak_var == false, "hak_sil ayna hakkını silmeli")
	# Açık ayna silinmez (oyuncu açtığı aynayı kaybetmez).
	var c2 = _kalkan()
	c2.hak_ver()
	c2.ac()
	c2.hak_sil()
	dogrula(c2.acik == true, "hak_sil açık aynayı kapatmamalı")
	dogrula(c2.acik and c2.kalan_sure > 0.0, "hak_sil açık aynanın süresine dokunmamalı")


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


func test_guclenme_halka_yokken_sayilmaz() -> void:
	var c = _kalkan()
	if c == null or not "guclu" in c:
		dogrula(false, "CifteKalkan.guclu yok")
		return
	for i in 49:
		c.blok_kaydet(1)
	dogrula(c.guclenme_sayac == 0 and not c.guclu, "halka yokken güçlenme sayacı artmamalı")


func test_guclenme_yavasta_50_hizlida_25() -> void:
	var c = _kalkan()
	if c == null or not "guclu" in c:
		dogrula(false, "CifteKalkan.guclu yok")
		return
	# Önce halkayı doldur.
	for i in 50:
		c.blok_kaydet(1)
	dogrula(c.halka_var and not c.guclu, "halka yeni dolduğunda henüz güçlü olmamalı")
	for i in 49:
		dogrula(c.blok_kaydet(1) == 0, "kademe 1'de %d. güçlenme bloğunda kazanç olmamalı" % (i + 1))
	var k1: int = c.blok_kaydet(1)
	dogrula((k1 & c.KAZANC_GUCLU) != 0 and c.guclu and c.guclenme_sayac == 0,
		"kademe 1'de 50. blokta KAZANC_GUCLU dönüp güçlü olmalı")
	# Güçlüyken sayaç durur.
	for i in 10:
		dogrula(c.blok_kaydet(1) == 0, "güçlüyken ek blok kazanç vermemeli")
	dogrula(c.guclenme_sayac == 0, "güçlüyken guclenme_sayac 0 kalmalı")
	# Kademe 3'te 25 blokta güçlenme.
	var c3 = _kalkan()
	for i in 25:
		c3.blok_kaydet(3)
	for i in 24:
		dogrula(c3.blok_kaydet(3) == 0, "kademe 3'te %d. güçlenme bloğunda kazanç olmamalı" % (i + 1))
	var k3: int = c3.blok_kaydet(3)
	dogrula((k3 & c3.KAZANC_GUCLU) != 0 and c3.guclu, "kademe 3'te 25. blokta güçlenmeli")


func test_hakki_kullan_sifirlar_hak_ver_korur() -> void:
	var c = _kalkan()
	if c == null or not "guclu" in c:
		dogrula(false, "CifteKalkan.guclu yok")
		return
	for i in 50:
		c.blok_kaydet(3)
	dogrula(c.guclu, "50 blokta (kademe 3: 25+25) güçlü olmalı")
	dogrula(c.hakki_kullan() == true, "hakki_kullan başarılı olmalı")
	dogrula(not c.guclu and c.guclenme_sayac == 0, "hakki_kullan güçlüyü ve sayacı sıfırlamalı")
	# Halka yokken hak_ver yeni (güçsüz) halka verir.
	c.hak_ver()
	dogrula(c.halka_var and not c.guclu and c.guclenme_sayac == 0, "halka yokken hak_ver güçsüz halka vermeli")
	# Halka varken hak_ver (Kıskaç) güçlenmeyi silmez.
	for i in 25:
		c.blok_kaydet(3)
	dogrula(c.guclu, "tekrar güçlü olmalı")
	c.hak_ver()
	dogrula(c.halka_var and c.guclu, "halka varken hak_ver güçlüyü korumalı")


# Ustalık eşikleri (2026-12-17/18): 0 tabanlı seviye; 1 tabanlı 5–6 → 50, 7 → 25, boss (7) → 25 + Kurtarıcı.
func test_ustalik_gereken() -> void:
	var s = load(BETIK)
	for sv in [0, 3]:
		dogrula(s.ustalik_gereken(sv) == 0, "seviye %d kalkan vermemeli" % sv)
	for sv in [4, 5]:
		dogrula(s.ustalik_gereken(sv) == 50, "seviye %d 50 olmalı" % sv)
	for sv in [6, 7, 8]:
		dogrula(s.ustalik_gereken(sv) == 25, "seviye %d 25 olmalı" % sv)


func test_ustalik_guclenme() -> void:
	var s = load(BETIK)
	dogrula(s.ustalik_guclenme_acik(6) == false, "7. seviyede Kurtarıcı kapalı")
	dogrula(s.ustalik_guclenme_acik(7) == true, "boss'ta (7) Kurtarıcı açık")


func test_esik_guclenme_kapali() -> void:
	var c = _kalkan()
	if c == null:
		return
	c.halka_var = true
	for i in 100:
		dogrula(c.blok_kaydet_esik(25, false) == 0, "güçlenme kapalıyken kazanç olmamalı")
	dogrula(c.guclu == false and c.guclenme_sayac == 0, "güçlenme sayacı ilerlememeli")


func test_ustalik_boss_kurtarici() -> void:
	var c = _kalkan()
	if c == null:
		return
	var s = load(BETIK)
	var gereken: int = s.ustalik_gereken(7)
	var acik: bool = s.ustalik_guclenme_acik(7)
	for i in 24:
		dogrula(c.blok_kaydet_esik(gereken, acik) == 0, "25'ten önce kazanç yok")
	dogrula(c.blok_kaydet_esik(gereken, acik) == s.KAZANC_HALKA, "25. blokta halka")
	for i in 24:
		c.blok_kaydet_esik(gereken, acik)
	dogrula(c.blok_kaydet_esik(gereken, acik) == s.KAZANC_GUCLU, "25 blok daha → Kurtarıcı")


func test_esik_sifir() -> void:
	var c = _kalkan()
	if c == null:
		return
	for i in 100:
		c.blok_kaydet_esik(0, false)
	dogrula(c.halka_var == false, "eşik 0 iken halka dolmamalı")

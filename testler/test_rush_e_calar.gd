extends TestTemel

# RushECalar (docs/superpowers/plans/2026-12-13-rush-e-modu.md, Task 5): saat ve nota havuzu.


func _yeni() -> RushECalar:
	return RushECalar.new()


func test_saat_baslamadan_negatif_sonra_artar() -> void:
	var c := _yeni()
	c.baslat()
	dogrula(is_equal_approx(c.saat(), -RushE.ON_BOSLUK), "başlangıç saati -ON_BOSLUK, %s" % c.saat())
	c.ilerle(1.0)
	dogrula(is_equal_approx(c.saat(), -RushE.ON_BOSLUK + 1.0), "1 sn sonra -1, %s" % c.saat())
	c.ilerle(3.0)
	dogrula(is_equal_approx(c.saat(), 2.0), "ön boşluk bitince saat kesintisiz akar (2.0 beklenir), %s" % c.saat())
	c.free()


func test_duraklat_saati_dondurur() -> void:
	var c := _yeni()
	c.baslat()
	c.ilerle(0.5)
	var once := c.saat()
	c.duraklat(true)
	c.ilerle(2.0)
	dogrula(c.saat() == once, "duraklatmada saat donmalı")
	c.duraklat(false)
	c.ilerle(0.5)
	dogrula(is_equal_approx(c.saat(), once + 0.5), "devamda saat kaldığı yerden akar")
	c.free()


func test_nota_cal_havuzu_asilmaz() -> void:
	var c := _yeni()
	for i in 40:
		c.nota_cal(64 + i % 5)
	dogrula(c.son_nota == 64 + 39 % 5, "son nota kaydedilmeli")
	c.free()


func test_eksik_dosyada_yukle_false_ya_da_true_tutarli() -> void:
	var c := _yeni()
	dogrula(c.yukle() == RushECalar.hazir_mi(), "yukle() hazır_mi ile tutarlı olmalı")
	c.free()


func test_durdur_sonrasi_ilerleme_yok() -> void:
	var c := _yeni()
	c.baslat()
	c.durdur()
	var s := c.saat()
	c.ilerle(1.0)
	dogrula(c.saat() == s, "durdurulmuş çalar ilerlememeli")
	c.free()


func test_melodi_vurusla_acilir_sonra_kisilir() -> void:
	var c := _yeni()
	c.dilim_modu = true
	c.baslat(0.0)
	c.ilerle(2.5)
	c.ilerle(0.3)
	c.ilerle(0.1)
	dogrula(c.hedef_db == RushECalar.ARKA_DB, "vurulmayan melodi kısık olmalı, %s" % c.hedef_db)
	c.dilim_ac(1.0)
	c.ilerle(0.5)
	dogrula(c.hedef_db == 0.0, "vurulan parça açılmalı, %s" % c.hedef_db)
	c.ilerle(1.0)
	c.ilerle(0.1)
	dogrula(c.hedef_db == RushECalar.ARKA_DB, "parça bitince yeniden kısılmalı, %s" % c.hedef_db)
	c.free()


func test_melodi_girisi_acik() -> void:
	var c := _yeni()
	c.dilim_modu = true
	c.baslat(1.0)
	c.ilerle(2.5)
	c.ilerle(0.5)
	dogrula(c.hedef_db == 0.0, "ilk oktan önceki giriş açık olmalı, %s" % c.hedef_db)
	c.free()

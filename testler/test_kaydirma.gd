extends TestTemel

const BETIK := "res://scriptler/kaydirma.gd"
const ESIK := 40.0
const BAS := Vector2(100, 100)


func _algilayici() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK).new(ESIK)


func test_esik_altinda_yon_yok() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	dogrula(k.hareket(0, BAS + Vector2(30, 0)) == Yon.YOK, "30 px eşiğin altında, yön çıkmamalı")


func test_esik_ustunde_aninda_yon() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	dogrula(k.hareket(0, BAS + Vector2(45, 0)) == Yon.SAG, "45 px sağa, parmak kalkmadan SAG çıkmalı")


func test_kaldirmadan_yon_degistirme() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	var sag := BAS + Vector2(45, 0)
	dogrula(k.hareket(0, sag) == Yon.SAG, "önce SAG çıkmalı")
	dogrula(k.hareket(0, sag + Vector2(0, -45)) == Yon.YUKARI, "oradan yukarı 45 px YUKARI çıkmalı")


func test_ayni_yonde_tekrar_yok() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.hareket(0, BAS + Vector2(45, 0))
	dogrula(k.hareket(0, BAS + Vector2(60, 0)) == Yon.YOK, "referans taşındığı için 15 px daha yön üretmemeli")


func test_baskin_eksen() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	dogrula(k.hareket(0, BAS + Vector2(30, -50)) == Yon.YUKARI, "(30,-50) YUKARI olmalı")


func test_ikinci_parmak_ilkini_bozmaz() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.basla(1, Vector2(500, 500))
	dogrula(k.hareket(0, BAS + Vector2(0, 45)) == Yon.ASAGI, "ikinci parmak değince ilk parmak çalışmaya devam etmeli")


# Tableti iki elle tutarken kenarda duran başparmak, diğer eldeki kaydırmayı engellememeli.
func test_dinlenen_parmak_digerini_engellemez() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, Vector2(10, 500))
	k.basla(1, BAS)
	dogrula(k.hareket(1, BAS + Vector2(45, 0)) == Yon.SAG, "ikinci parmağın kaydırması yön üretmeli")


func test_her_parmagin_kendi_referansi() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, Vector2(10, 500))
	k.basla(1, BAS)
	dogrula(k.hareket(1, BAS + Vector2(30, 0)) == Yon.YOK, "30 px kendi başlangıcına göre eşik altı, yön çıkmamalı")


func test_kalkan_parmak_birakilir() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.basla(1, Vector2(500, 500))
	k.bitir(1)
	dogrula(k.hareket(1, Vector2(600, 500)) == Yon.YOK, "kalkan parmak yön üretmemeli")


func test_bitirdikten_sonra_yon_yok() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.bitir(0)
	dogrula(k.hareket(0, BAS + Vector2(100, 0)) == Yon.YOK, "parmak kalktıktan sonra hareket yön üretmemeli")


func test_esik_dpi_yoksa_kisa_kenar() -> void:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var esik: float = load(BETIK).esik_hesapla(0, 1.0, 720.0)
	dogrula(is_equal_approx(esik, 28.8), "dpi yoksa eşik kısa kenarın %%4'ü (28.8) olmalı, %s geldi" % esik)


func test_esik_dpi_ile_6mm() -> void:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var esik: float = load(BETIK).esik_hesapla(254, 2.0, 720.0)
	dogrula(is_equal_approx(esik, 30.0), "254 dpi, ölçek 2 → 6 mm = 30 birim olmalı, %s geldi" % esik)

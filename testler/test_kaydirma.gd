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


# Çift dokunuş (ayna kalkanını açar): kaydırma olmayan iki dokunuş, kısa arayla ve yakın yerde.
func _dokun(k: Object, konum: Vector2, zaman: float) -> bool:
	k.basla(0, konum)
	return k.bitir(0, konum, zaman)


func test_cift_dokunus() -> void:
	var k = _algilayici()
	if k == null:
		return
	dogrula(not _dokun(k, BAS, 1.0), "tek dokunuş çift sayılmamalı")
	dogrula(_dokun(k, BAS + Vector2(10, 5), 1.2), "0,2 sn sonra yakın ikinci dokunuş çift dokunuş olmalı")
	dogrula(not _dokun(k, BAS, 1.35), "çift dokunuştan hemen sonraki üçüncü dokunuş yeni çift sayılmamalı")


func test_yavas_ya_da_uzak_dokunus_cift_degil() -> void:
	var k = _algilayici()
	if k == null:
		return
	_dokun(k, BAS, 1.0)
	dogrula(not _dokun(k, BAS, 1.0 + k.CIFT_DOKUNUS_SURESI + 0.1), "yavaş iki dokunuş çift sayılmamalı")
	_dokun(k, BAS, 3.0)
	dogrula(not _dokun(k, BAS + Vector2(ESIK * 10.0, 0), 3.1), "uzak iki dokunuş çift sayılmamalı")


func test_kaydirma_dokunus_sayilmaz() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.hareket(0, BAS + Vector2(60, 0))
	dogrula(not k.bitir(0, BAS + Vector2(60, 0), 1.0), "kaydırma dokunuş sayılmamalı")
	dogrula(not _dokun(k, BAS + Vector2(60, 0), 1.1), "kaydırmadan sonraki tek dokunuş çift sayılmamalı")
	k.basla(0, BAS + Vector2(60, 0))
	k.hareket(0, BAS + Vector2(60, 80))
	dogrula(not k.bitir(0, BAS + Vector2(60, 80), 1.2), "dokunuştan sonraki kaydırma çift dokunuş olmamalı")


# Öğretici uyarısı (PLAN.md §56): yerinde basılı tutulan parmak bir kez bildirilir; kayan parmak
# bildirilmez; basılı tutulup bırakılan parmak dokunuş sayılmaz.
func test_durgun_basili_ve_tek_dokunus() -> void:
	var k := KaydirmaAlgilayici.new(10.0)
	k.basla(0, Vector2.ZERO, 1.0)
	dogrula(not k.durgun_basili(1.2, 0.45), "0,2 sn'de uyarı olmamalı")
	dogrula(k.durgun_basili(1.5, 0.45), "0,5 sn basılı tutunca uyarı gelmeli")
	dogrula(not k.durgun_basili(2.0, 0.45), "aynı parmak için uyarı bir kez")
	k.bitir(0, Vector2.ZERO, 2.0)
	dogrula(not k.son_tek_dokunus, "uzun basış dokunuş sayılmamalı")
	k.basla(1, Vector2.ZERO, 3.0)
	k.hareket(1, Vector2(30.0, 0.0))
	dogrula(not k.durgun_basili(4.0, 0.45), "kayan parmak uyarı vermemeli")
	k.bitir(1, Vector2(30.0, 0.0), 4.0)
	k.basla(2, Vector2.ZERO, 5.0)
	k.bitir(2, Vector2.ZERO, 5.05)
	dogrula(k.son_tek_dokunus, "kısa dokunuş tek dokunuş sayılmalı")
	k.basla(3, Vector2.ZERO, 5.1)
	dogrula(k.bitir(3, Vector2.ZERO, 5.15) and not k.son_tek_dokunus, "ikinci dokunuş çift olmalı")


# Ulti kopya kalkanı (spec §6.4): yalnızca bir dokunuşun ilk yön olayı "ilk" sayılır; parmak
# kalkmadan eşik başına yeniden üretilen yönler ilk değildir.
func test_ilk_yon_isareti() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	var sag := BAS + Vector2(45, 0)
	dogrula(k.hareket(0, sag) == Yon.SAG, "ilk hareket SAG olmalı")
	dogrula(k.son_yon_ilk == true, "dokunuşun ilk yönü ilk sayılmalı")
	var sag2 := sag + Vector2(45, 0)
	dogrula(k.hareket(0, sag2) == Yon.SAG, "aynı yöne devam yine SAG üretmeli")
	dogrula(k.son_yon_ilk == false, "aynı dokunuştaki tekrar yön ilk sayılmamalı")
	dogrula(k.hareket(0, sag2 + Vector2(0, -45)) == Yon.YUKARI, "yön değişince YUKARI çıkmalı")
	dogrula(k.son_yon_ilk == false, "aynı dokunuşta farklı yön de ilk sayılmamalı")
	k.bitir(0)
	k.basla(0, BAS)
	dogrula(k.hareket(0, sag) == Yon.SAG, "yeni dokunuşta SAG çıkmalı")
	dogrula(k.son_yon_ilk == true, "yeni dokunuşun ilk yönü yine ilk sayılmalı")


func test_iki_parmak_ayri() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	k.basla(1, BAS + Vector2(300, 0))
	k.hareket(0, BAS + Vector2(45, 0))
	dogrula(k.son_yon_ilk == true, "0. parmağın ilk yönü ilk sayılmalı")
	k.hareket(0, BAS + Vector2(90, 0))
	dogrula(k.son_yon_ilk == false, "0. parmağın tekrarı ilk sayılmamalı")
	dogrula(k.hareket(1, BAS + Vector2(300, -45)) == Yon.YUKARI, "1. parmak YUKARI üretmeli")
	dogrula(k.son_yon_ilk == true, "1. parmağın ilk yönü 0. parmaktan etkilenmemeli")
	k.hareket(0, BAS + Vector2(135, 0))
	dogrula(k.son_yon_ilk == false, "1. parmak 0. parmağın ilk sayılmasını sıfırlamamalı")


# Düğmede başlayan dokunuş (cift_say=false) tek dokunuş sayılır ama çift dokunuş sayacına girmez:
# ne kendisi ilk dokunuş olur ne de bekleyen bir ilk dokunuşla eşleşir (ayna yanlışlıkla açılmaz).
func test_cift_sayilmayan_dokunus() -> void:
	var k = _algilayici()
	if k == null:
		return
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 1.0, false), "düğme dokunuşu çift sayılmamalı")
	dogrula(k.son_tek_dokunus, "düğme dokunuşu yine tek dokunuş sayılmalı")
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 1.1, false), "düğmeye ikinci hızlı dokunuş çift sayılmamalı")
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 1.2), "düğme dokunuşundan sonraki arena dokunuşu onunla eşleşmemeli")
	# Arena dokunuşu bekliyorken düğmeye dokunmak bekleyen ilk dokunuşu siler.
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 2.0), "ilk arena dokunuşu tek")
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 2.1, false), "düğme dokunuşu bekleyenle eşleşmemeli")
	k.basla(0, BAS)
	dogrula(not k.bitir(0, BAS, 2.2), "düğmeden sonraki arena dokunuşu eski ilk dokunuşla eşleşmemeli")

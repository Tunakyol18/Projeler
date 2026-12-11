extends TestTemel

# DikeyKaydirma: dikey sürükleme, fiske ve lastik mantığı (saf mantık, ekran yok).

const S := 800.0


func _yeni() -> DikeyKaydirma:
	var k := DikeyKaydirma.new()
	k.en_cok = 2000.0
	return k


func test_esik_altinda_surukleme_yok() -> void:
	var k := _yeni()
	k.basla(100.0)
	var sonuc := k.hareket(100.0 + 0.02 * S, S)
	dogrula(not sonuc, "Eşik altında sürükleme başlamamalı")
	dogrula(not k.surukleniyor, "surukleniyor false kalmalı")
	dogrula(is_zero_approx(k.konum), "Eşik altında konum değişmemeli")


func test_esik_ustunde_kayar() -> void:
	var k := _yeni()
	k.basla(500.0)
	var sonuc := k.hareket(500.0 - 0.1 * S, S)
	dogrula(sonuc, "Eşik üstünde sürükleme başlamalı")
	k.hareket(500.0 - 0.1 * S - 50.0, S)
	dogrula(k.konum > 0.0, "Parmak yukarı gidince konum artmalı")


func test_esik_asilinca_konum_sicramaz() -> void:
	var k := _yeni()
	k.basla(500.0)
	var y := 500.0 - 0.1 * S  # Eşiği (0.03 S) tek hamlede aşar.
	k.hareket(y, S)
	dogrula(absf(k.konum) < 0.01, "Eşik aşılırken konum sıçramamalı: %f" % k.konum)
	k.hareket(y - 40.0, S)
	dogrula(absf(k.konum - 40.0) < 0.01, "Eşikten sonra 1:1 kaymalı: %f" % k.konum)
	k.hareket(y - 100.0, S)
	dogrula(absf(k.konum - 100.0) < 0.01, "Devam eden hareket 1:1 kalmalı: %f" % k.konum)


func test_ustte_lastik() -> void:
	dogrula(is_equal_approx(DikeyKaydirma.lastikli(-100.0, 500.0), -35.0), "Üstte lastik -35 olmalı")


func test_altta_lastik() -> void:
	dogrula(is_equal_approx(DikeyKaydirma.lastikli(600.0, 500.0), 535.0), "Altta lastik 535 olmalı")


func test_fiske_kaydirir_ve_durur() -> void:
	var k := _yeni()
	k.basla(600.0)
	k.hareket(600.0 - 0.1 * S, S)
	var once := k.konum
	k.birak(-2.0 * S, S)
	for i in 60:
		k.ilerle(1.0 / 60.0)
	dogrula(k.konum > once, "Fiske konumu ilerletmeli")
	dogrula(k.konum <= k.en_cok, "Fiske en_cok'u geçmemeli")
	for i in 540:
		k.ilerle(1.0 / 60.0)
	var son := k.konum
	k.ilerle(1.0 / 60.0)
	dogrula(absf(k.konum - son) < 0.01, "600 kare sonra hız ~0 olmalı")


func test_sinir_disi_geri_doner() -> void:
	var k := _yeni()
	k.konum = -50.0
	for i in 120:
		k.ilerle(1.0 / 60.0)
	dogrula(absf(k.konum) < 0.5, "Sınır dışı konum 0'a dönmeli: %f" % k.konum)


# Lastik payı: sınır dışına taşan miktar (ekranda ızgaraya uygulanır).
func test_tasma_sinir_disi() -> void:
	dogrula(is_equal_approx(DikeyKaydirma.tasma(-40.0, 500.0), -40.0), "üstte taşma -40 olmalı")
	dogrula(is_equal_approx(DikeyKaydirma.tasma(520.0, 500.0), 20.0), "altta taşma 20 olmalı")
	dogrula(is_zero_approx(DikeyKaydirma.tasma(200.0, 500.0)), "sınır içinde taşma 0 olmalı")


# Taşma, geri dönüş bittikten sonra tam olarak sıfırlanır (lastik payı da kalmaz).
func test_tasma_ilerleyince_sifira_doner() -> void:
	var k := _yeni()
	k.konum = -100.0
	dogrula(DikeyKaydirma.tasma(k.konum, k.en_cok) < -1.0, "başta üstte taşma olmalı")
	for i in 120:
		k.ilerle(1.0 / 60.0)
	dogrula(is_zero_approx(DikeyKaydirma.tasma(k.konum, k.en_cok)), "üstte taşma sıfıra dönmeli: %f" % k.konum)
	k.konum = k.en_cok + 80.0
	dogrula(DikeyKaydirma.tasma(k.konum, k.en_cok) > 1.0, "başta altta taşma olmalı")
	for i in 120:
		k.ilerle(1.0 / 60.0)
	dogrula(is_zero_approx(DikeyKaydirma.tasma(k.konum, k.en_cok)), "altta taşma sıfıra dönmeli: %f" % k.konum)


# Kayan (fiske süren ya da lastik geri dönen) liste "hareketli" sayılır; durunca değil.
func test_hareketli_fiske_ve_lastik() -> void:
	var k := _yeni()
	dogrula(not k.hareketli(), "duran liste hareketli olmamalı")
	k.konum = -20.0
	dogrula(k.hareketli(), "lastik geri dönerken hareketli olmalı")
	k.konum = 0.0
	k.basla(600.0)
	k.hareket(600.0 - 0.1 * S, S)
	k.birak(-2.0 * S, S)
	dogrula(k.hareketli(), "fiske sürerken hareketli olmalı")
	for i in 600:
		k.ilerle(1.0 / 60.0)
	dogrula(not k.hareketli(), "fiske bitince hareketli olmamalı, konum %f" % k.konum)

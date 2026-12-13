extends TestTemel

# Arka plan halkaları, blok dalgası ve seri çöküşü (tatmin paketi, Adım A).

const BETIK := "res://scriptler/izgara_arka_plan.gd"


func _izgara() -> Control:
	var g = ornek_olustur(BETIK)
	if g != null:
		g.size = Vector2(720, 720)
		g.canli = true
	return g


func test_katman_setter_ve_sinir() -> void:
	var g = _izgara()
	if g == null:
		return
	dogrula(g.katman == 0, "başta katman 0 olmalı")
	g.katman = 2
	dogrula(g.katman == 2, "katman 2 olmalı, %d" % g.katman)
	for i in 10:
		g._process(0.1)
	dogrula(g._halka_gorunur[2] >= 0.99, "2. katman halkası belirmiş olmalı, %.2f" % g._halka_gorunur[2])
	dogrula(g._halka_gorunur[3] <= 0.01, "3. katman halkası görünmemeli, %.2f" % g._halka_gorunur[3])
	g.katman = 99
	dogrula(g.katman == 3, "katman üst sınırı 3 olmalı, %d" % g.katman)
	g.katman = -4
	dogrula(g.katman == 0, "katman alt sınırı 0 olmalı, %d" % g.katman)
	for i in 10:
		g._process(0.1)
	dogrula(g._halka_gorunur[1] <= 0.01 and g._halka_gorunur[2] <= 0.01, "azalan katman halkaları sönmeli")
	g.free()


func test_dalga_baslat_ve_sinir() -> void:
	var g = _izgara()
	if g == null:
		return
	g.dalga_baslat(1.0)
	dogrula(g._dalgalar.size() == 1, "1 dalga eklenmeli, %d" % g._dalgalar.size())
	for i in 10:
		g.dalga_baslat(1.5)
	dogrula(g._dalgalar.size() == 6, "en fazla 6 dalga tutulmalı, %d" % g._dalgalar.size())
	for i in 10:
		g._process(0.1)
	dogrula(g._dalgalar.is_empty(), "DALGA_OMUR sonunda dalgalar temizlenmeli, %d kaldı" % g._dalgalar.size())
	g.free()


func test_cokus_baslat() -> void:
	var g = _izgara()
	if g == null:
		return
	g.katman = 2
	for i in 8:
		g._process(0.1)
	g.cokus_baslat()
	dogrula(g._cokus_aktif, "çöküş başlamış olmalı")
	for i in 6:
		g._process(0.1)
	dogrula(g.katman == 0, "çöküş bitince katman 0 olmalı, %d" % g.katman)
	dogrula(not g._cokus_aktif, "çöküş COKUS_SURESI sonunda bitmeli")
	g.free()


func test_ayarla_merkez() -> void:
	var g = _izgara()
	if g == null:
		return
	g.ayarla(Vector2(300.0, 200.0))
	dogrula(g._merkez == Vector2(300.0, 200.0), "merkez saklanmalı")
	g.free()

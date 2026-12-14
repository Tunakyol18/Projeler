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


# 2026-12-14 (Uzun oyun madde 6): saniyeye göre ızgara kademesi (0..4) ayrı fonksiyondan gelir.
func test_sure_kademesi_esikleri() -> void:
	var betik = load(BETIK)
	if not betik.has_method("sure_kademesi"):
		dogrula(false, "IzgaraArkaPlan.sure_kademesi() yok")
		return
	dogrula(betik.sure_kademesi(0.0) == 0, "0 sn -> kademe 0")
	dogrula(betik.sure_kademesi(99.0) == 0, "99 sn -> kademe 0")
	dogrula(betik.sure_kademesi(100.0) == 1, "100 sn -> kademe 1")
	dogrula(betik.sure_kademesi(249.9) == 1, "249.9 sn -> kademe 1")
	dogrula(betik.sure_kademesi(250.0) == 2, "250 sn -> kademe 2")
	dogrula(betik.sure_kademesi(499.9) == 2, "499.9 sn -> kademe 2")
	dogrula(betik.sure_kademesi(500.0) == 3, "500 sn -> kademe 3")
	dogrula(betik.sure_kademesi(999.9) == 3, "999.9 sn -> kademe 3")
	dogrula(betik.sure_kademesi(1000.0) == 4, "1000 sn -> kademe 4")
	dogrula(betik.sure_kademesi(2500.0) == 4, "2500 sn -> kademe 4")


# Kademe 0'da ve kapatma bayrağı / 0 güçte ızgara tam olarak bugünkü hâline döner.
func test_kademe_sifir_ve_geri_alinabilirlik() -> void:
	var g = _izgara()
	if g == null:
		return
	if not g.has_method("sure_ayarla") or not g.has_method("etkin_guc") or not g.has_method("izgara_cizgi_rengi"):
		dogrula(false, "sure_ayarla / etkin_guc / izgara_cizgi_rengi eksik")
		g.free()
		return
	dogrula(g.IZGARA_KADEMELERI_ACIK == true, "IZGARA_KADEMELERI_ACIK varsayılan true olmalı")
	dogrula(is_equal_approx(g.IZGARA_ETKI_GUCU, 1.0), "IZGARA_ETKI_GUCU varsayılan 1.0 olmalı")
	g.sure_ayarla(50.0)
	dogrula(g.sure_kademe == 0, "50 sn'de sure_kademe 0 olmalı")
	dogrula(is_equal_approx(g.etkin_guc(), 0.0), "kademe 0'da etkin güç 0 olmalı")
	dogrula(g.izgara_cizgi_rengi().is_equal_approx(Tema.renk("izgara")),
		"kademe 0'da çizgi rengi tema ızgarasıyla birebir aynı olmalı")
	# Kademe 4'e çıkıp kapatınca tam olarak bugünkü hâle dönmeli.
	g.sure_ayarla(1200.0)
	for _i in 30:
		g._process(0.1)
	dogrula(g.etkin_guc() > 0.0, "kademe 4'te etkin güç > 0 olmalı")
	g.kademeler_acik = false
	dogrula(is_equal_approx(g.etkin_guc(), 0.0), "kademeler_acik=false iken etkin güç 0 olmalı")
	dogrula(g.izgara_cizgi_rengi().is_equal_approx(Tema.renk("izgara")),
		"kademeler_acik=false iken çizgi rengi bugünkü hâle dönmeli")
	g.kademeler_acik = true
	g.etki_gucu = 0.0
	dogrula(is_equal_approx(g.etkin_guc(), 0.0), "etki_gucu=0.0 iken etkin güç 0 olmalı")
	dogrula(g.izgara_cizgi_rengi().is_equal_approx(Tema.renk("izgara")),
		"etki_gucu=0.0 iken çizgi rengi bugünkü hâle dönmeli")
	g.free()


# Bölüm/menüde (canli=false) ve sifirla() sonrası kademe 0'a döner.
func test_bolum_ve_sifirlamada_kademe_sifir() -> void:
	var g = _izgara()
	if g == null:
		return
	if not g.has_method("sure_ayarla") or not g.has_method("etkin_guc"):
		dogrula(false, "sure_ayarla / etkin_guc yok")
		g.free()
		return
	g.sure_ayarla(600.0)
	for _i in 30:
		g._process(0.1)
	g.canli = false
	dogrula(is_equal_approx(g.etkin_guc(), 0.0), "canli=false (bölüm/menü) iken etkin güç 0 olmalı")
	g.canli = true
	g.sifirla()
	dogrula(g.sure_kademe == 0, "sifirla() sonrası sure_kademe 0 olmalı, %d" % g.sure_kademe)
	dogrula(is_equal_approx(g.etkin_guc(), 0.0), "sifirla() sonrası etkin güç 0 olmalı")
	g.free()


# 1000+ renk kayması yalnızca tema renkleri (izgara ↔ vurgu) arasında kalır.
func test_renk_kaymasi_yalniz_tema_renklerinden() -> void:
	var g = _izgara()
	if g == null:
		return
	if not g.has_method("sure_ayarla") or not g.has_method("izgara_cizgi_rengi"):
		dogrula(false, "sure_ayarla / izgara_cizgi_rengi yok")
		g.free()
		return
	var eski_tema: String = Tema.secili
	g.sure_ayarla(1200.0)
	for _i in 40:
		g._process(0.1)
	for ad: String in Tema.SIRA:
		Tema.sec(ad)
		var r: Color = g.izgara_cizgi_rengi()
		var a: Color = Tema.renk("izgara")
		var b: Color = Tema.renk("vurgu")
		dogrula(r.r >= minf(a.r, b.r) - 0.01 and r.r <= maxf(a.r, b.r) + 0.01,
			"%s temasında R kanalı tema renkleri arasında olmalı" % ad)
		dogrula(r.g >= minf(a.g, b.g) - 0.01 and r.g <= maxf(a.g, b.g) + 0.01,
			"%s temasında G kanalı tema renkleri arasında olmalı" % ad)
		dogrula(r.b >= minf(a.b, b.b) - 0.01 and r.b <= maxf(a.b, b.b) + 0.01,
			"%s temasında B kanalı tema renkleri arasında olmalı" % ad)
	Tema.sec(eski_tema)
	g.free()

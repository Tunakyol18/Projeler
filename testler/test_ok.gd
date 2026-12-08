extends TestTemel

const BETIK := "res://scriptler/ok.gd"


func _ok(yon: int, varis: float) -> Node2D:
	var ok = ornek_olustur(BETIK)
	if ok != null:
		ok.yon = yon
		ok.varis_suresi = varis
	return ok


func test_varis_suresinde_merkeze() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null:
		return
	dogrula(is_equal_approx(ok.oran, 1.0), "ok doğma çemberinde (oran 1) başlamalı")
	for i in 16:
		ok.ilerle(0.1)
	dogrula(ok.oran <= 0.001, "1.6 sn sonra merkeze varmalı, oran %s" % ok.oran)
	ok.free()


func test_yarida_yari_yolda() -> void:
	var ok = _ok(Yon.SAG, 2.0)
	if ok == null:
		return
	ok.ilerle(1.0)
	dogrula(is_equal_approx(ok.oran, 0.5), "varış süresinin yarısında oran 0.5 olmalı, %s geldi" % ok.oran)
	ok.free()


func test_dondurmede_oran_korunur() -> void:
	var ok = _ok(Yon.YUKARI, 1.6)
	if ok == null:
		return
	ok.oran = 0.5
	var yatay := Arena.new(Vector2(1280, 800))
	var dikey := Arena.new(Vector2(800, 1280))
	dogrula(is_equal_approx(ok.mesafe(yatay), 0.5 * yatay.dogma_yaricapi), "yatayda mesafe yarıçapın yarısı olmalı")
	dogrula(is_equal_approx(ok.mesafe(dikey), 0.5 * dikey.dogma_yaricapi), "dikeyde mesafe yarıçapın yarısı olmalı")
	var konum: Vector2 = ok.konum(dikey)
	dogrula(is_equal_approx(konum.distance_to(dikey.merkez), 0.5 * dikey.dogma_yaricapi), "dikeyde konum merkeze doğru uzaklıkta olmalı")
	dogrula(konum.y < dikey.merkez.y, "YUKARI ok merkezin üstünde olmalı")
	ok.free()


# Kalbe en kısa sürede varacak ok seçilir: yakın ama yavaş bir ok, uzak ama hızlı bir oktan sonra varabilir.
func test_siradaki_en_kisa_kalan_sure() -> void:
	var yakin_yavas = _ok(Yon.SAG, 4.0)
	var uzak_hizli = _ok(Yon.SOL, 0.8)
	var orta = _ok(Yon.YUKARI, 1.6)
	if yakin_yavas == null:
		return
	yakin_yavas.oran = 0.3  # kalan 1.2 sn
	uzak_hizli.oran = 0.9   # kalan 0.72 sn
	orta.oran = 0.6         # kalan 0.96 sn
	var betik = load(BETIK)
	dogrula(betik.siradaki([yakin_yavas, uzak_hizli, orta]) == uzak_hizli, "kalan süresi en kısa ok (uzak ama hızlı) seçilmeli")
	dogrula(betik.siradaki([]) == null, "ok yoksa null dönmeli")
	for ok in [yakin_yavas, uzak_hizli, orta]:
		ok.free()


# Aldatmaca'da sarı yalan söyler: yalancı ok yoldayken sarı ondadır, önce Aldatmaca'nın hızlı
# oku varsa bile.
func test_siradaki_yalanci_oncelikli() -> void:
	var yalanci = _ok(Yon.SAG, 4.0)
	var hizli = _ok(Yon.SOL, 0.8)
	if yalanci == null:
		return
	if not "yalanci" in yalanci or not "aldatmaca" in yalanci:
		dogrula(false, "Ok.yalanci / Ok.aldatmaca yok")
		yalanci.free()
		hizli.free()
		return
	yalanci.yalanci = true
	yalanci.aldatmaca = true
	hizli.aldatmaca = true
	yalanci.oran = 0.9  # kalan ~3,3 sn
	hizli.oran = 0.5    # kalan ~0,3 sn
	var betik = load(BETIK)
	dogrula(betik.siradaki([hizli, yalanci]) == yalanci, "yalancı ok yoldayken sarı onda kalmalı")
	yalanci.free()
	hizli.free()


# Yalan yalnızca Aldatmaca'nın kendi oklarını kapsar: başka bir ok (ör. ardından gelen serbest ok)
# önce varacaksa sarı ondadır.
func test_yalanci_baska_oku_saklamaz() -> void:
	var yalanci = _ok(Yon.SAG, 4.0)
	var serbest = _ok(Yon.SOL, 0.8)
	if yalanci == null:
		return
	if not "aldatmaca" in yalanci:
		dogrula(false, "Ok.aldatmaca yok")
		yalanci.free()
		serbest.free()
		return
	yalanci.yalanci = true
	yalanci.aldatmaca = true
	yalanci.oran = 0.9
	serbest.oran = 0.5
	var betik = load(BETIK)
	dogrula(betik.siradaki([yalanci, serbest]) == serbest, "Aldatmaca dışı ok önce varacaksa sarı onda olmalı")
	yalanci.free()
	serbest.free()


# Aldatmaca'nın iki yavaş oku aynı anda yoldaysa sarı önce varacak yalancıdadır.
func test_iki_yalancidan_once_varan_sari() -> void:
	var ilk = _ok(Yon.SAG, 4.0)
	var ikinci = _ok(Yon.SOL, 4.0)
	var hizli = _ok(Yon.YUKARI, 1.0)
	if ilk == null or not "aldatmaca" in ilk:
		dogrula(false, "Ok.aldatmaca yok")
		return
	for ok in [ilk, ikinci, hizli]:
		ok.aldatmaca = true
	ilk.yalanci = true
	ikinci.yalanci = true
	ilk.oran = 0.4
	ikinci.oran = 0.9
	hizli.oran = 0.5
	var betik = load(BETIK)
	dogrula(betik.siradaki([ikinci, hizli, ilk]) == ilk, "önce varacak yalancı sarı olmalı")
	dogrula(betik.siradaki([ilk, hizli, ikinci]) == ilk, "sıra değişse de önce varacak yalancı sarı olmalı")
	for ok in [ilk, ikinci, hizli]:
		ok.free()


func test_siradaki_kalbe_gore_secilir() -> void:
	# Yavaş ok kalbe daha erken varırken (0.378 sn), hızlı ok merkeze daha erken varır (0.56 vs 0.60 sn).
	var yakin_yavas = _ok(Yon.SAG, 2.0)
	var uzak_hizli = _ok(Yon.SOL, 0.7)
	if yakin_yavas == null:
		return
	yakin_yavas.oran = 0.30
	uzak_hizli.oran = 0.80
	var betik = load(BETIK)
	dogrula(betik.siradaki([yakin_yavas, uzak_hizli]) == yakin_yavas, "merkeze değil kalbe daha erken varan ok seçilmeli")
	yakin_yavas.free()
	uzak_hizli.free()


func test_kalan_sure() -> void:
	var ok = _ok(Yon.SAG, 2.0)
	if ok == null:
		return
	ok.oran = 0.25
	var beklenen := (0.25 - Arena.KALP_VARIS_ORANI) * 2.0
	dogrula(is_equal_approx(ok.kalan_sure(), beklenen), "kalbe kalan süre %.4f sn olmalı, %s geldi" % [beklenen, ok.kalan_sure()])
	ok.oran = Arena.KALP_VARIS_ORANI
	dogrula(is_equal_approx(ok.kalan_sure(), 0.0), "kalp yarıçapında kalan süre 0 olmalı, %s geldi" % ok.kalan_sure())
	ok.free()


func test_sarmal_karsidan_dogar() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	ok.set("yol", load("res://scriptler/ok_yolu.gd").SARMAL)
	ok.set("sapma", PI)
	ok.oran = 1.0
	var konum: Vector2 = ok.konum(arena)
	dogrula(konum.distance_to(arena.dogma_noktasi(Yon.SOL)) < 0.01, "sarmal ok vuracağı tarafın karşısında doğmalı, %s geldi" % konum)
	ok.free()


func test_acili_ok_merkeze_bakar() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	ok.set("yol", load("res://scriptler/ok_yolu.gd").ACILI)
	ok.set("sapma", 0.4)
	ok.oran = 0.7
	ok.guncelle(arena)
	var beklenen := wrapf(Yon.aci(Yon.SAG) + 0.4 + PI, -PI, PI)
	dogrula(is_equal_approx(wrapf(ok.rotation, -PI, PI), beklenen), "açılı ok merkeze bakmalı (%.3f), %.3f geldi" % [beklenen, ok.rotation])
	var konum: Vector2 = ok.konum(arena)
	var yon_vektoru := (arena.merkez - konum).normalized()
	dogrula(yon_vektoru.is_equal_approx(Vector2.from_angle(ok.rotation)), "açılı okun ucu merkeze doğrulmalı")
	ok.free()


func test_dogarken_kucuk_sonra_tam_boy() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null:
		return
	if not ok.has_method("olcek"):
		dogrula(false, "Ok.olcek() yok")
		ok.free()
		return
	dogrula(ok.olcek() < 0.5, "yeni doğan ok küçük başlamalı, %s geldi" % ok.olcek())
	var onceki: float = ok.olcek()
	for i in 10:
		ok.ilerle(ok.DOGUS_SURESI / 10.0)
		dogrula(ok.olcek() >= onceki, "doğarken ok küçülmemeli")
		onceki = ok.olcek()
	dogrula(is_equal_approx(ok.olcek(), 1.0), "doğuş süresinden sonra tam boy olmalı, %s geldi" % ok.olcek())
	ok.free()


func test_iz_dogarken_bos() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null or not ok.has_method("iz_noktalari"):
		dogrula(false, "Ok.iz_noktalari() yok")
		if ok != null:
			ok.free()
		return
	var arena := Arena.new(Vector2(720, 720))
	var noktalar: PackedVector2Array = ok.iz_noktalari(arena, 0.1, 6)
	dogrula(noktalar.size() == 6, "6 iz noktası gelmeli, %d geldi" % noktalar.size())
	for p in noktalar:
		dogrula(p.distance_to(ok.konum(arena)) < 0.01, "doğma anında iz uzunluğu 0 olmalı (çemberin dışına taşmaz)")
	ok.free()


func test_duz_iz_geriye_uzanir() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null or not ok.has_method("iz_noktalari"):
		dogrula(false, "Ok.iz_noktalari() yok")
		if ok != null:
			ok.free()
		return
	var arena := Arena.new(Vector2(720, 720))
	ok.oran = 0.5
	var noktalar: PackedVector2Array = ok.iz_noktalari(arena, 0.1, 5)
	dogrula(noktalar[0].distance_to(ok.konum(arena)) < 0.01, "iz okun bulunduğu yerden başlamalı")
	var son := arena.merkez + Vector2.from_angle(Yon.aci(Yon.SAG)) * 0.6 * arena.dogma_yaricapi
	dogrula(noktalar[-1].distance_to(son) < 0.01, "iz okun 0,1 oran gerisine uzanmalı, %s geldi" % noktalar[-1])
	ok.free()


func test_sarmal_iz_yolu_izler() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null or not ok.has_method("iz_noktalari"):
		dogrula(false, "Ok.iz_noktalari() yok")
		if ok != null:
			ok.free()
		return
	var arena := Arena.new(Vector2(720, 720))
	ok.yol = OkYolu.SARMAL
	ok.sapma = PI
	ok.oran = 0.7
	var noktalar: PackedVector2Array = ok.iz_noktalari(arena, 0.2, 5)
	for i in noktalar.size():
		var o := 0.7 + 0.2 * i / 4.0
		var beklenen := arena.merkez + Vector2.from_angle(Yon.aci(Yon.SAG) + OkYolu.kayma(OkYolu.SARMAL, PI, o)) * o * arena.dogma_yaricapi
		dogrula(noktalar[i].distance_to(beklenen) < 0.01, "sarmal iz %d. noktada yoldan sapmamalı" % i)
	ok.free()


func test_iz_ekranda_sabit_uzunlukta_kesilir() -> void:
	var b = load(BETIK)
	if not b.has_method("yolu_kirp"):
		dogrula(false, "Ok.yolu_kirp() yok")
		return
	var yol := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(20, 0)])
	var kirpik: PackedVector2Array = b.yolu_kirp(yol, 15.0)
	dogrula(kirpik.size() == 3 and kirpik[2].is_equal_approx(Vector2(15, 0)), "15 birimde kesilmeli, %s geldi" % kirpik)
	dogrula(b.yolu_kirp(yol, 30.0) == yol, "yol kısaysa olduğu gibi kalmalı")


func test_renk_anahtari() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null or not ok.has_method("renk_anahtari"):
		dogrula(false, "Ok.renk_anahtari() yok")
		if ok != null:
			ok.free()
		return
	dogrula(ok.renk_anahtari() == "ok", "sıradan ok beyaz ('ok') olmalı")
	ok.siradaki_mi = true
	dogrula(ok.renk_anahtari() == "siradaki_ok_1", "varsayılan kademe 1 → 'siradaki_ok_1' olmalı")
	ok.free()


func test_renk_anahtari_kademeli() -> void:
	var ok = _ok(Yon.SAG, 1.6)
	if ok == null or not "hiz_kademesi" in ok:
		dogrula(false, "Ok.hiz_kademesi yok")
		if ok != null:
			ok.free()
		return
	ok.siradaki_mi = true
	for k in [1, 2, 3, 4]:
		ok.hiz_kademesi = k
		dogrula(ok.renk_anahtari() == "siradaki_ok_%d" % k, "kademe %d anahtarı yanlış: %s" % [k, ok.renk_anahtari()])
	ok.hiz_kademesi = 0
	dogrula(ok.hiz_kademesi == 1 and ok.renk_anahtari() == "siradaki_ok_1", "alt sınır 1'e kırpılmalı")
	ok.hiz_kademesi = 9
	dogrula(ok.hiz_kademesi == 4 and ok.renk_anahtari() == "siradaki_ok_4", "üst sınır 4'e kırpılmalı")
	ok.free()

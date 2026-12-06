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

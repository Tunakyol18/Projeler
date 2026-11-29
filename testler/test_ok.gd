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

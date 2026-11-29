extends TestTemel


func _arena(boyut: Vector2) -> Object:
	var betik := "res://scriptler/arena.gd"
	if not ResourceLoader.exists(betik):
		dogrula(false, "Script bulunamadı: " + betik)
		return null
	return load(betik).new(boyut)


func _yon() -> Script:
	var betik := "res://scriptler/yon.gd"
	if not ResourceLoader.exists(betik):
		dogrula(false, "Script bulunamadı: " + betik)
		return null
	return load(betik)


func test_merkez_ve_kisa_kenar() -> void:
	var arena = _arena(Vector2(1280, 800))
	if arena == null:
		return
	dogrula(arena.merkez == Vector2(640, 400), "merkez (640,400) olmalı, %s geldi" % arena.merkez)
	dogrula(is_equal_approx(arena.kisa_kenar, 800.0), "kısa kenar 800 olmalı, %s geldi" % arena.kisa_kenar)


func test_dort_yon_esit_mesafe() -> void:
	var arena = _arena(Vector2(1000, 1600))
	var yon = _yon()
	if arena == null or yon == null:
		return
	for y in [yon.YUKARI, yon.SAG, yon.ASAGI, yon.SOL]:
		var mesafe: float = arena.dogma_noktasi(y).distance_to(arena.merkez)
		dogrula(is_equal_approx(mesafe, 450.0), "yön %d doğma mesafesi 450 olmalı, %s geldi" % [y, mesafe])


func test_dogma_noktasi_dogru_tarafta() -> void:
	var arena = _arena(Vector2(1000, 1600))
	var yon = _yon()
	if arena == null or yon == null:
		return
	dogrula(arena.dogma_noktasi(yon.YUKARI).y < arena.merkez.y, "YUKARI ok merkezin üstünden doğmalı")
	dogrula(arena.dogma_noktasi(yon.SAG).x > arena.merkez.x, "SAG ok merkezin sağından doğmalı")
	dogrula(arena.dogma_noktasi(yon.ASAGI).y > arena.merkez.y, "ASAGI ok merkezin altından doğmalı")
	dogrula(arena.dogma_noktasi(yon.SOL).x < arena.merkez.x, "SOL ok merkezin solundan doğmalı")


func test_yatay_dikey_ayni_yaricap() -> void:
	var yatay = _arena(Vector2(1280, 800))
	var dikey = _arena(Vector2(800, 1280))
	if yatay == null or dikey == null:
		return
	dogrula(is_equal_approx(yatay.dogma_yaricapi, dikey.dogma_yaricapi), "doğma yarıçapı yönden bağımsız olmalı")
	dogrula(is_equal_approx(yatay.kalkan_yaricapi, dikey.kalkan_yaricapi), "kalkan yarıçapı yönden bağımsız olmalı")
	dogrula(is_equal_approx(yatay.kalp_yaricapi, dikey.kalp_yaricapi), "kalp yarıçapı yönden bağımsız olmalı")


func test_yaricap_sirasi() -> void:
	var arena = _arena(Vector2(720, 720))
	if arena == null:
		return
	dogrula(arena.kalp_yaricapi < arena.halka_yaricapi, "halka kalbin dışında olmalı")
	dogrula(arena.halka_yaricapi < arena.kalkan_yaricapi, "kalkan halkanın dışında olmalı")
	dogrula(arena.kalkan_yaricapi < arena.dogma_yaricapi, "oklar kalkanın dışından doğmalı")


func test_yon_vektorden_baskin_eksen() -> void:
	var yon = _yon()
	if yon == null:
		return
	dogrula(yon.vektorden(Vector2(30, -50)) == yon.YUKARI, "(30,-50) YUKARI olmalı")
	dogrula(yon.vektorden(Vector2(-60, 20)) == yon.SOL, "(-60,20) SOL olmalı")
	dogrula(yon.vektorden(Vector2(10, 40)) == yon.ASAGI, "(10,40) ASAGI olmalı")
	dogrula(yon.vektorden(Vector2.ZERO) == yon.YOK, "sıfır vektör YOK olmalı")

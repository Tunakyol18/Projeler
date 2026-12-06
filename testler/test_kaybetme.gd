extends TestTemel

# Kaybetme canlandırması (PLAN.md §15 parça 5): ekran sarsılır, kalp titreyip parçalanır, sonra
# görüntü tüplü televizyon kapanır gibi yatay bir çizgiye ezilir, çizgi noktaya küçülüp söner.

const BETIK := "res://scriptler/kaybetme.gd"
const MERKEZ := Vector2(640, 400)
const KISA := 800.0


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func _kalp() -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	for i in 24:
		noktalar.append(MERKEZ + Vector2.from_angle(TAU * i / 24.0) * 40.0)
	return noktalar


func _kur() -> Node2D:
	var b := _betik()
	if b == null:
		return null
	var k = b.new()
	k.baslat(_kalp(), MERKEZ, KISA, MERKEZ)
	return k


func _ilerlet(k: Object, sure: float) -> void:
	var t := 0.0
	while t < sure - 0.0001:
		var d := minf(1.0 / 60.0, sure - t)
		k.ilerle(d)
		t += d


func test_toplam_sure_yaklasik_08() -> void:
	var b := _betik()
	if b == null:
		return
	dogrula(b.TOPLAM >= 0.7 and b.TOPLAM <= 0.95, "canlandırma ~0,8 sn sürmeli, %.2f" % b.TOPLAM)
	dogrula(b.SARSINTI_SURESI < b.EZILME_BASI and b.EZILME_BASI < b.CIZGI_ANI and b.CIZGI_ANI < b.NOKTA_ANI and b.NOKTA_ANI < b.TOPLAM,
		"sıra: sarsıntı → ezilme → çizgi → nokta → son")
	dogrula(b.KIRILMA_ANI < b.EZILME_BASI, "kalp TV kapanmadan önce kırılmalı")


func test_sarsinti_soner() -> void:
	var b := _betik()
	if b == null:
		return
	dogrula(b.genlik(0.0) > 0.0, "başta ekran sarsılmalı")
	var onceki: float = b.genlik(0.0)
	for i in range(1, 11):
		var simdi: float = b.genlik(b.SARSINTI_SURESI * i / 10.0)
		dogrula(simdi <= onceki, "sarsıntı sönmeli")
		onceki = simdi
	dogrula(b.genlik(b.SARSINTI_SURESI) == 0.0 and b.genlik(b.TOPLAM) == 0.0, "sarsıntı süresinden sonra sarsıntı yok")


func test_tv_gibi_ezilir() -> void:
	var b := _betik()
	if b == null:
		return
	dogrula(b.ezilme(0.0) == Vector2.ONE and b.ezilme(b.EZILME_BASI) == Vector2.ONE, "ezilmeden önce görüntü tam")
	var onceki: float = 1.0
	for i in range(1, 11):
		var e: Vector2 = b.ezilme(lerpf(b.EZILME_BASI, b.CIZGI_ANI, i / 10.0))
		dogrula(e.y < onceki and is_equal_approx(e.x, 1.0), "önce yalnızca dikeyde ezilmeli")
		onceki = e.y
	dogrula(b.ezilme(b.CIZGI_ANI).y <= 0.01, "çizgi anında görüntü ince bir çizgi olmalı")
	var nokta: Vector2 = b.ezilme(b.NOKTA_ANI)
	dogrula(nokta.x <= 0.01, "sonra çizgi yatayda noktaya küçülmeli, %s" % nokta)
	dogrula(b.ezilme(b.TOPLAM).x <= 0.01, "sonda görüntü kalmamalı")


func test_cizgi_parlakligi() -> void:
	var b := _betik()
	if b == null:
		return
	dogrula(b.cizgi_parlakligi(0.0) == 0.0, "başta çizgi yok")
	dogrula(is_equal_approx(b.cizgi_parlakligi(b.CIZGI_ANI), 1.0), "çizgi anında parlak")
	dogrula(b.cizgi_parlakligi(b.TOPLAM) <= 0.001, "sonda nokta sönmüş olmalı")


func test_donusum_ekran_merkezine_ezer() -> void:
	var k = _kur()
	if k == null:
		return
	dogrula(k.donusum().basis_xform(Vector2(0, 100)).length() > 99.0, "başta görüntü ezilmemeli")
	_ilerlet(k, k.CIZGI_ANI)
	var d: Transform2D = k.donusum()
	dogrula((d * MERKEZ).distance_to(MERKEZ) < 0.5, "ezilme ekran merkezine doğru olmalı")
	dogrula(absf((d * (MERKEZ + Vector2(0, 300))).y - MERKEZ.y) < 4.0, "çizgi anında dikey neredeyse sıfır")
	k.free()


func test_kalp_titrer_sonra_parcalanir() -> void:
	var k = _kur()
	if k == null:
		return
	_ilerlet(k, k.KIRILMA_ANI * 0.5)
	dogrula(not k.kalp_kirildi and k.parcalar.is_empty(), "kalp önce titremeli, hemen kırılmamalı")
	_ilerlet(k, k.KIRILMA_ANI * 0.5 + 0.02)
	dogrula(k.kalp_kirildi, "kalp kırılmalı")
	dogrula(k.parcalar.size() == k.KALP_PARCA_SAYISI, "kalp %d parçaya ayrılmalı, %d" % [k.KALP_PARCA_SAYISI, k.parcalar.size()])
	if k.parcalar.is_empty():
		k.free()
		return
	var once: float = k.parcalar[0]["konum"].distance_to(MERKEZ)
	_ilerlet(k, 0.1)
	dogrula(k.parcalar[0]["konum"].distance_to(MERKEZ) > once, "parçalar dışa savrulmalı")
	k.free()


func test_bitince_durur() -> void:
	var k = _kur()
	if k == null:
		return
	dogrula(k.calisiyor, "başlayınca çalışmalı")
	_ilerlet(k, k.TOPLAM + 0.05)
	dogrula(not k.calisiyor, "süre bitince durmalı")
	k.baslat(_kalp(), MERKEZ, KISA, MERKEZ)
	k.durdur()
	dogrula(not k.calisiyor and k.parcalar.is_empty(), "durdur her şeyi temizlemeli")
	k.free()

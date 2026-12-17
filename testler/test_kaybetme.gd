extends TestTemel

# Kaybetme canlandırması (PLAN.md §22): ekran sarsılır, kalp titreyip ortadan ikiye çatlar,
# yarımlar hafifçe ayrılıp ekranda kalır ve Ant melodisinin vuruşuyla atar (TV kapanması yok).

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


# Ayakkabı bağı (shoelace) formülüyle çokgen alanı.
func _alan(noktalar: PackedVector2Array) -> float:
	var toplam := 0.0
	var n := noktalar.size()
	for i in n:
		var a := noktalar[i]
		var b := noktalar[(i + 1) % n]
		toplam += a.x * b.y - b.x * a.y
	return absf(toplam) * 0.5


func test_toplam_sure_yaklasik_08() -> void:
	var b := _betik()
	if b == null:
		return
	if not "YARILMA_SURESI" in b:
		dogrula(false, "Kaybetme.YARILMA_SURESI yok")
		return
	dogrula(b.TOPLAM >= 0.7 and b.TOPLAM <= 0.95, "canlandırma ~0,8–0,9 sn sürmeli, %.2f" % b.TOPLAM)
	dogrula(b.KIRILMA_ANI < b.KIRILMA_ANI + b.YARILMA_SURESI and b.KIRILMA_ANI + b.YARILMA_SURESI < b.TOPLAM,
		"sıra: kırılma → yarılma → son")
	dogrula(b.SARSINTI_SURESI < b.TOPLAM, "sarsıntı toplamdan önce bitmeli")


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


func test_kalbi_ikiye_yarar() -> void:
	var b := _betik()
	if b == null:
		return
	if not b.has_method("kalbi_yar"):
		dogrula(false, "Kaybetme.kalbi_yar() yok")
		return
	var tam := _kalp()
	var yarimlar: Array = b.kalbi_yar(tam, MERKEZ, 40.0)
	dogrula(yarimlar.size() == 2, "kalbi_yar iki çokgen döndürmeli, %d geldi" % yarimlar.size())
	if yarimlar.size() < 2:
		return
	var sol: PackedVector2Array = yarimlar[0]
	var sag: PackedVector2Array = yarimlar[1]
	dogrula(sol.size() >= 3 and sag.size() >= 3, "iki yarım da en az 3 nokta içermeli")
	var pay: float = 0.12 * 40.0 + 0.01
	for p: Vector2 in sol:
		dogrula(p.x <= MERKEZ.x + pay, "sol yarım noktası çok sağa taşmamalı: %.2f" % p.x)
	for p: Vector2 in sag:
		dogrula(p.x >= MERKEZ.x - pay, "sağ yarım noktası çok sola taşmamalı: %.2f" % p.x)
	var oran := (_alan(sol) + _alan(sag)) / maxf(_alan(tam), 0.001)
	dogrula(oran >= 0.95 and oran <= 1.05, "iki yarımın toplam alanı tam kalple uyumlu olmalı, oran %.3f" % oran)
	# Gerçek parametrik kalp eğrisi (sivri alt uçta kendi kendini kesmeden üçgenlenebilmeli).
	var ac := load("res://scriptler/arena_cizim.gd")
	var gercek: PackedVector2Array = ac.kalp_noktalari(MERKEZ, 40.0)
	var gy: Array = b.kalbi_yar(gercek, MERKEZ, 40.0)
	dogrula(not Geometry2D.triangulate_polygon(gy[0]).is_empty(), "gerçek kalbin sol yarısı üçgenlenebilmeli")
	dogrula(not Geometry2D.triangulate_polygon(gy[1]).is_empty(), "gerçek kalbin sağ yarısı üçgenlenebilmeli")
	var g_oran := (_alan(gy[0]) + _alan(gy[1])) / maxf(_alan(gercek), 0.001)
	dogrula(g_oran >= 0.95 and g_oran <= 1.05, "gerçek kalp yarımlarının alanı tam kalple uyumlu olmalı, %.3f" % g_oran)


func test_kirilinca_kalp_kalir() -> void:
	var k = _kur()
	if k == null:
		return
	if not k.has_method("gorunur"):
		dogrula(false, "Kaybetme.gorunur() yok")
		k.free()
		return
	_ilerlet(k, k.TOPLAM + 1.0)
	dogrula(not k.calisiyor, "canlandırma süresi bitince calisiyor false olmalı")
	dogrula(k.kalp_kirildi, "kalp kırılmış olmalı")
	dogrula(k.gorunur(), "kırılan kalp durdur() çağrılana kadar ekranda kalmalı")
	k.free()


func test_ezilme_yok() -> void:
	var k = _kur()
	if k == null:
		return
	for sure in [0.0, 0.2, 0.3, 0.4]:
		if sure > 0.0:
			_ilerlet(k, sure)
		var olcek: Vector2 = k.donusum().get_scale()
		dogrula(olcek.is_equal_approx(Vector2.ONE), "görüntü ezilmemeli (ölçek 1 olmalı), %s geldi" % olcek)
	k.free()


func test_atis() -> void:
	var k = _kur()
	if k == null:
		return
	if not k.has_method("atmaya_basla") or not k.has_method("atis_olcegi"):
		dogrula(false, "Kaybetme.atmaya_basla() / atis_olcegi() yok")
		k.free()
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	k.atmaya_basla()
	_ilerlet(k, 0.01)
	var bas_olcek: float = k.atis_olcegi()
	dogrula(bas_olcek > 1.05, "vuruş başında atış ölçeği > 1,05 olmalı, %.3f" % bas_olcek)
	var vurus: float = k.atis_suresi(Muzik.KAYBETME_TEMPO)
	dogrula(vurus >= 1.5, "ölüm ekranında kalp atışı sakin ve yavaş (>= 1,5 sn) olmalı, %.2f" % vurus)
	_ilerlet(k, vurus * 0.65)
	var orta_olcek: float = k.atis_olcegi()
	dogrula(orta_olcek < 1.02, "vuruş ortasında atış ölçeği < 1,02 olmalı, %.3f" % orta_olcek)
	k.free()


func test_durdurunca_kaybolur() -> void:
	var k = _kur()
	if k == null:
		return
	if not k.has_method("gorunur"):
		dogrula(false, "Kaybetme.gorunur() yok")
		k.free()
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	k.durdur()
	dogrula(not k.calisiyor and not k.gorunur(), "durdur() kırık kalbi gizlemeli")
	k.free()


func test_atis_verilen_tempoya_uyar() -> void:
	var k = _kur()
	if k == null:
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	k.atmaya_basla(138.0)
	var vurus: float = k.atis_suresi(138.0)
	_ilerlet(k, vurus + 0.005)
	dogrula(k.atis_olcegi() > 1.05, "138 BPM ölçü başında atış > 1,05 olmalı, %.3f" % k.atis_olcegi())
	k.free()


func test_tamir_evreleri_ve_bitis() -> void:
	var k = _kur()
	if k == null:
		return
	if not k.has_method("tamir_baslat"):
		dogrula(false, "Kaybetme.tamir_baslat() yok")
		k.free()
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	k.atmaya_basla(138.0, Color(1.0, 0.55, 0.1))
	var birlesti_sayisi := [0]
	var bitti_sayisi := [0]
	k.tamir_birlesti.connect(func(): birlesti_sayisi[0] += 1)
	k.tamir_bitti.connect(func(): bitti_sayisi[0] += 1)
	k.tamir_baslat()
	dogrula(k.tamir_calisiyor, "tamir_baslat() sonrası tamir_calisiyor true olmalı")
	dogrula(is_equal_approx(k.atis_olcegi(), 1.0), "tamir sırasında kalp atışı durmalı")
	# Evre 1 (titreme): yarımlar hâlâ ayrı.
	_ilerlet(k, k.TAMIR_TITREME * 0.5)
	dogrula(is_equal_approx(k.tamir_ayrilma(), 1.0), "titreme evresinde ayrılma 1.0 olmalı, %.3f" % k.tamir_ayrilma())
	dogrula(birlesti_sayisi[0] == 0 and bitti_sayisi[0] == 0, "titreme evresinde sinyaller henüz yayılmamalı")
	# Evre 2 (birleşme ortası): yarımlar birbirine yaklaşmalı.
	_ilerlet(k, k.TAMIR_TITREME * 0.5 + k.TAMIR_BIRLESME * 0.5)
	var orta: float = k.tamir_ayrilma()
	dogrula(orta > 0.05 and orta < 0.95, "birleşme ortasında ayrılma 0..1 arasında olmalı, %.3f" % orta)
	# Evre 3 (birleşme anı sonrası parlama): yarımlar tamamen birleşmiş, hafif sarsıntı var.
	_ilerlet(k, k.TAMIR_BIRLESME * 0.5 + 0.03)
	dogrula(is_equal_approx(k.tamir_ayrilma(), 0.0), "parlama evresinde ayrılma 0.0 olmalı, %.3f" % k.tamir_ayrilma())
	dogrula(k.tamir_calisiyor, "parlama sürerken tamir_calisiyor true kalmalı")
	dogrula(birlesti_sayisi[0] == 1 and bitti_sayisi[0] == 0, "birleşme anında tamir_birlesti bir kez yayılmalı")
	dogrula(k.donusum().origin.length() > 0.0, "birleşme anında kısa mikro sarsıntı olmalı")
	# Bitiş: tamir biter, kırılma ve tamir temizlenir.
	_ilerlet(k, k.TAMIR_PARLAMA + 0.05)
	dogrula(not k.tamir_calisiyor, "TAMIR_TOPLAM sonrası tamir_calisiyor false olmalı")
	dogrula(not k.kalp_kirildi, "tamir bitince kalp_kirildi false olmalı")
	dogrula(not k.gorunur(), "tamir bitince gorunur() false olmalı")
	dogrula(birlesti_sayisi[0] == 1 and bitti_sayisi[0] == 1, "tamir bitince tamir_bitti bir kez yayılmalı")
	k.free()


func test_tamir_durdurunca_temizlenir() -> void:
	var k = _kur()
	if k == null:
		return
	if not k.has_method("tamir_baslat"):
		dogrula(false, "Kaybetme.tamir_baslat() yok")
		k.free()
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	k.tamir_baslat()
	_ilerlet(k, 0.2)
	k.durdur()
	dogrula(not k.tamir_calisiyor and not k.kalp_kirildi and not k.gorunur(),
		"durdur() tamir durumunu tamamen sıfırlamalı")
	dogrula(k.donusum() == Transform2D.IDENTITY, "durdur() sonrası dönüşüm birim olmalı")
	k.free()


func test_hale_rengi_ayarlanir() -> void:
	var k = _kur()
	if k == null:
		return
	_ilerlet(k, k.TOPLAM + 0.05)
	var altin := Color(1.0, 0.85, 0.2, 1.0)
	k.atmaya_basla(132.0, altin)
	dogrula(k.hale_rengi == altin, "hale_rengi atmaya_basla ile ayarlanmalı")
	k.durdur()
	dogrula(is_equal_approx(k.hale_rengi.a, 0.0), "durdur() sonrası hale_rengi sıfırlanmalı")
	k.free()


func test_ruh_catlar_sonra_parcalanir() -> void:
	var b := _betik()
	if b == null:
		return
	var k = b.new()
	k.baslat(_kalp(), MERKEZ, KISA, MERKEZ, "ruh")
	_ilerlet(k, k.TOPLAM + 0.1)
	dogrula(k.kalp_kirildi and not k.parcalandi, "ruh önce çatlamalı, devam süresi bitmeden parçalanmamalı")
	dogrula(k.gorunur(), "çatlak ruh görünür kalmalı")
	k.parcalan()
	dogrula(k.parcalandi, "parcalan() sonrası parcalandi true olmalı")
	_ilerlet(k, 0.35)
	dogrula(k.parcalanma_orani() > 0.0 and k.parcalanma_orani() < 1.0, "parçalanma zamanla ilerlemeli")
	_ilerlet(k, 1.5)
	dogrula(is_equal_approx(k.parcalanma_orani(), 1.0), "parçalanma süresi bitince oran 1.0 olmalı")
	k.durdur()
	dogrula(not k.parcalandi, "durdur() parçalanma durumunu sıfırlamalı")
	k.free()

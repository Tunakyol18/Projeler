extends TestTemel

# HalkaCizim birim testleri (PLAN.md §26 — "Nabızlı" tam kalkan).

const YOL := "res://scriptler/halka_cizim.gd"


func test_nefes_sinirli() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var en_az := 9.0
	var en_cok := 0.0
	for i in 200:
		var deger: float = h.nefes(i * 0.05)
		dogrula(deger >= 0.96 - 1e-5 and deger <= 1.04 + 1e-5,
			"nefes 0,96–1,04 arasında olmalı, %.4f" % deger)
		en_az = minf(en_az, deger)
		en_cok = maxf(en_cok, deger)
	dogrula(en_az < 0.97 and en_cok > 1.03, "nefes tüm genliği dolaşmalı (%.3f–%.3f)" % [en_az, en_cok])


func test_belirme_yaricapi_uclari() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var r := 100.0
	dogrula(is_equal_approx(h.belirme_yaricapi(r, 0.0), 60.0),
		"belirme=0 iken yarıçap 0,6r olmalı, %.2f" % h.belirme_yaricapi(r, 0.0))
	dogrula(is_equal_approx(h.belirme_yaricapi(r, 1.0), 100.0),
		"belirme=1 iken yarıçap r olmalı, %.2f" % h.belirme_yaricapi(r, 1.0))


func test_belirme_monoton() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var r := 100.0
	var onceki: float = h.belirme_yaricapi(r, 0.0)
	for i in range(1, 21):
		var simdi: float = h.belirme_yaricapi(r, float(i) / 20.0)
		dogrula(simdi >= onceki, "belirme yarıçapı monoton artmalı (%.3f < %.3f)" % [simdi, onceki])
		onceki = simdi

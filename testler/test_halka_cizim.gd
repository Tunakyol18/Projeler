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


# Kimmiş Patron ödülü "patron" kalkanı: geçerli bir kalkan stili ve kendine ait altın rengi olmalı.
func test_patron_stili() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	dogrula(h.ana_renk("patron") != h.ana_renk("kalp"), "patron halkası kalp renginde olmamalı")
	dogrula(h.ana_renk("patron") != h.ana_renk("bilinmeyen"), "patron rengi varsayılan halka renginden farklı olmalı")
	var renk: Color = h.ana_renk("patron")
	dogrula(renk.a > 0.0 and renk.get_luminance() > 0.3, "patron rengi parlak altın olmalı (%s)" % renk)
	dogrula(KalkanCizim.gecerli_mi("patron"), "patron kalkan stili geçerli olmalı")
	dogrula(KalkanCizim.gorev_skini_mi("patron"), "patron kalkanı görev skini sayılmalı")
	dogrula(not KalkanCizim.gorev_skini_mi("kalp"), "kalp kalkanı görev skini değil")
	dogrula(KalkanCizim.gorev_skini_mi("patron") and KalkanCizim.fiyat("patron") < 0,
		"görev skini fiyatı negatif olmalı")


func test_yeni_kalkan_halka_stilleri() -> void:
	var h = load(YOL)
	var varsayilan: Color = h.ana_renk("bilinmeyen")
	for stil: String in ["kanat", "sarmasik", "simsek", "kristal", "patron"]:
		var r: Color = h.ana_renk(stil)
		dogrula(r != varsayilan and r.a > 0.0, "%s halkası kendine özgü renge sahip olmalı (%s)" % [stil, r])

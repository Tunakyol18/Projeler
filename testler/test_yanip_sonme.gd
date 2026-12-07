extends TestTemel

# YanipSonme zamanlama eğrisi testleri (PLAN.md §25 — Kıskaç uyarısı).

const BETIK := "res://scriptler/yanip_sonme.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK)


func test_parlaklik_egri_ve_iki_tepe() -> void:
	var b := _betik()
	if b == null:
		return
	dogrula(is_equal_approx(b.parlaklik_an(0.0), 0.0), "t=0 parlaklık 0 olmalı")
	dogrula(is_equal_approx(b.parlaklik_an(0.15), 1.0), "t=0,15 ilk tepe 1 olmalı, %.3f" % b.parlaklik_an(0.15))
	dogrula(is_equal_approx(b.parlaklik_an(0.375), 0.0), "t=0,375 arada 0 olmalı, %.3f" % b.parlaklik_an(0.375))
	dogrula(is_equal_approx(b.parlaklik_an(0.6), 1.0), "t=0,60 ikinci tepe 1 olmalı, %.3f" % b.parlaklik_an(0.6))
	dogrula(is_equal_approx(b.parlaklik_an(0.8), 0.0), "t=0,80 bitmiş (0) olmalı, %.3f" % b.parlaklik_an(0.8))
	dogrula(is_equal_approx(b.toplam_sure(), 0.75), "toplam süre 0,75 sn olmalı, %.3f" % b.toplam_sure())
	var ornekler: Array[float] = []
	for i in 121:
		ornekler.append(b.parlaklik_an(float(i) / 120.0))
	var tepeler := 0
	for i in range(1, ornekler.size() - 1):
		if ornekler[i] > 0.9 and ornekler[i] >= ornekler[i - 1] and ornekler[i] > ornekler[i + 1]:
			tepeler += 1
	dogrula(tepeler == 2, "0..1 sn arasında tam 2 yerel tepe olmalı, %d geldi" % tepeler)


func test_baslat_ve_ilerle() -> void:
	var b := _betik()
	if b == null:
		return
	var y = b.new()
	dogrula(not y.aktif() and is_equal_approx(y.parlaklik(), 0.0), "başta pasif ve 0")
	y.baslat()
	dogrula(y.aktif(), "baslat() sonrası aktif olmalı")
	y.ilerle(0.15)
	dogrula(y.parlaklik() > 0.9, "0,15 sn'de parlak olmalı, %.3f" % y.parlaklik())
	y.ilerle(0.65)
	dogrula(not y.aktif() and is_equal_approx(y.parlaklik(), 0.0), "0,80 sn sonunda bitmiş ve 0 olmalı")

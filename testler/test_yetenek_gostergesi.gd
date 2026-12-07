extends TestTemel

# YetenekGostergesi (PLAN.md §19.5): sol alttaki ayna ve halka göstergesi.

const YOL := "res://arayuz/yetenek_gostergesi.gd"


func test_ayna_durumu() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var y = load(YOL)
	for ornek in [[true, false, "hazir"], [false, true, "acik"], [true, true, "acik"], [false, false, "yok"]]:
		var sonuc: String = y.ayna_durumu(ornek[0], ornek[1])
		dogrula(sonuc == ornek[2], "hak %s, açık %s → %s olmalı, %s geldi" % [ornek[0], ornek[1], ornek[2], sonuc])


func test_goster_saklar() -> void:
	var y = ornek_olustur(YOL)
	if y == null:
		return
	y.goster("acik", 0.5, true)
	dogrula(y.ayna == "acik", "ayna 'acik' olmalı, %s" % y.ayna)
	dogrula(is_equal_approx(y.kalan_oran, 0.5), "kalan_oran 0.5 olmalı, %s" % y.kalan_oran)
	dogrula(y.halka, "halka true olmalı")
	y.goster("hazir", 1.7, false)
	dogrula(is_equal_approx(y.kalan_oran, 1.0), "kalan_oran 1'e kırpılmalı, %s" % y.kalan_oran)
	dogrula(not y.halka, "halka false olmalı")
	y.free()

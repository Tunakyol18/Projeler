extends TestTemel

# RushEAkisi (docs/superpowers/plans/2026-12-13-rush-e-modu.md, Task 4): harita olaylarını
# şarkının duyulan saatine göre yayar.

const VARIS := 1.2
var _saat := 0.0


func _harita() -> Dictionary:
	return {
		"sure": 100.0,
		"on_bosluk": 2.0,
		"bolumler": [{"ad": "TEK", "den": 0.0}, {"ad": "CIFT", "den": 60.0}, {"ad": "FINAL", "den": 90.0}],
		"oklar": [
			{"zaman": 10.0, "nota": 64, "yon": 0, "bolum": 0, "dilim": 0.75},
			{"zaman": 11.0, "nota": 66, "yon": 1, "bolum": 0},
			{"zaman": 70.0, "nota": 68, "yon": 2, "bolum": 1},
		],
		"hayalet_notalari": [],
	}


func _yeni() -> RushEAkisi:
	_saat = -2.0
	return RushEAkisi.new(_harita(), func() -> float: return _saat, func() -> float: return VARIS)


func _uyarilar(olaylar: Array) -> Array:
	return olaylar.filter(func(o): return o["tur"] == "uyari")


func test_ilk_ok_zamaninda() -> void:
	var a := _yeni()
	a.ilerle(0.0, 0.0)  # açılış kartı
	_saat = 10.0 - SaldiriAkisi.UYARI_SURESI - VARIS - 0.001
	dogrula(_uyarilar(a.ilerle(0.016, 0.0)).is_empty(), "erken uyarı gelmemeli")
	_saat += 0.002
	var u := _uyarilar(a.ilerle(0.016, 0.0))
	dogrula(u.size() == 1 and u[0]["nota"] == 64 and u[0]["yon"] == 0 and is_equal_approx(u[0]["sure"], 1.0),
		"tam bir uyarı (nota 64, yön 0, sure 1.0) gelmeli, %s" % [u])
	dogrula(u.size() == 1 and is_equal_approx(u[0]["dilim"], 0.75), "uyarı dilim süresini taşımalı, %s" % [u])


func test_gec_kalan_kare_olay_kaybetmez() -> void:
	var a := _yeni()
	a.ilerle(0.0, 0.0)
	_saat = 20.0
	var u := _uyarilar(a.ilerle(0.016, 0.0))
	dogrula(u.size() == 2 and u[0]["nota"] == 64 and u[1]["nota"] == 66, "iki uyarı sırayla gelmeli, %s" % [u])


func test_bolum_karti() -> void:
	var a := _yeni()
	var ilk := a.ilerle(0.0, 0.0).filter(func(o): return o["tur"] == "kart")
	dogrula(ilk.size() == 1 and ilk[0]["ad"] == "RUSH_E_TEK", "açılışta TEK kartı, %s" % [ilk])
	_saat = 59.9
	a.ilerle(0.016, 0.0)
	_saat = 60.1
	var k := a.ilerle(0.016, 0.0).filter(func(o): return o["tur"] == "kart")
	dogrula(k.size() == 1 and k[0]["ad"] == "RUSH_E_CIFT", "60. sn'de CIFT kartı bir kez, %s" % [k])
	var k2 := a.ilerle(0.016, 0.0).filter(func(o): return o["tur"] == "kart")
	dogrula(k2.is_empty(), "kart tekrar gelmemeli")


func test_zafer_sonda() -> void:
	var a := _yeni()
	_saat = 99.0
	a.ilerle(0.016, 0.0)
	_saat = 100.5
	var z := a.ilerle(0.016, 0.0).filter(func(o): return o["tur"] == "zafer")
	dogrula(z.size() == 1 and a.bitti, "şarkı bitince tek zafer olayı")
	dogrula(a.ilerle(0.016, 0.0).filter(func(o): return o["tur"] == "zafer").is_empty(), "zafer ikinci kez gelmemeli")


func test_saat_donarsa_olay_yok() -> void:
	var a := _yeni()
	_saat = 30.0
	a.ilerle(0.016, 0.0)
	dogrula(a.ilerle(0.016, 0.0).is_empty(), "aynı saatte yeni olay gelmemeli")
	dogrula(a.baslangic_sn() == RushE.ON_BOSLUK, "baslangic_sn ON_BOSLUK olmalı")

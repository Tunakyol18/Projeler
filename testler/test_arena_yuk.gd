extends TestTemel

# ArenaCizim yük animasyonları (yetenekler spec 2026-12-18 §7.2): her yük bir yönden gelir,
# oturunca o çeyrek parlak kalır; 4. yük oturunca Kurtarıcı güçlenme parıltısı ve dalgası başlar.

const YOL := "res://scriptler/arena_cizim.gd"


func _kur() -> Node2D:
	return ornek_olustur(YOL) as Node2D


# Oyun döngüsü simülasyonu: süre adım adım _process'e verilir.
func _ilerlet(a: Node2D, sure: float, adim := 0.05) -> void:
	var gecen := 0.0
	while gecen < sure - 1e-6:
		var d: float = minf(adim, sure - gecen)
		a._process(d)
		gecen += d


func test_yuk_sayisi() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	for i in range(1, 4):
		a.yuk_eklendi(i)
	dogrula(a.yuk_sayisi == 3, "yuk_eklendi(1..3) sonra yuk_sayisi 3 olmalı, %d" % a.yuk_sayisi)
	a.halka_kirildi()
	dogrula(a.yuk_sayisi == 0, "halka_kirildi yuk_sayisi'ni 0 yapmalı, %d" % a.yuk_sayisi)
	a.yuk_eklendi(1)
	a.halka_patlat()
	dogrula(a.yuk_sayisi == 0, "halka_patlat yuk_sayisi'ni 0 yapmalı, %d" % a.yuk_sayisi)
	a.yuk_eklendi(2)
	a.halka_sifirla()
	dogrula(a.yuk_sayisi == 0, "halka_sifirla yuk_sayisi'ni 0 yapmalı, %d" % a.yuk_sayisi)
	a.free()


func test_yuk_yonu_sirasi() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL]
	for i in range(1, 5):
		a.yuk_eklendi(i)
		dogrula(a.son_yuk_yonu == beklenen[i - 1],
			"%d. yük %d yönünden gelmeli, %d" % [i, beklenen[i - 1], a.son_yuk_yonu])
		_ilerlet(a, a.YUK_GELIS + 0.05)
	a.free()


func test_dorduncu_yuk_guclendirir() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	a.yuk_eklendi(4)
	dogrula(not a.halka_guclu, "4. parça oturmadan güçlenme görünmemeli")
	_ilerlet(a, a.YUK_GELIS + 0.05)
	dogrula(a.halka_guclu, "4. yük oturunca halka_guclu true olmalı")
	dogrula(a._dalga_t >= 0.0 and a._guclenme_t >= 0.0,
		"4. yük oturunca güçlenme parıltısı ve dalgası başlamalı (dalga %.2f, nabız %.2f)" % [a._dalga_t, a._guclenme_t])
	dogrula(a._kazanma_t < 0.0, "4. yük 4'lü birleşmeyi başlatmamalı (tek parça gelir)")
	a.free()


# Duraklatmada (canli false) yük gelişi donar.
func test_yuk_duraklatmada_donar() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	a.yuk_eklendi(4)
	a.canli = false
	_ilerlet(a, a.YUK_GELIS * 3.0)
	dogrula(not a.halka_guclu and a._dalga_t < 0.0, "duraklatmada yük oturmamalı")
	a.canli = true
	_ilerlet(a, a.YUK_GELIS + 0.05)
	dogrula(a.halka_guclu, "devam edince yük oturmalı")
	a.free()


func test_ustalik_guclenme_yolu_duruyor() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	a.halka_guclendi()
	dogrula(a._kazanma_t >= 0.0, "halka_guclendi hâlâ 4'lü birleşmeyi başlatmalı")
	a.free()

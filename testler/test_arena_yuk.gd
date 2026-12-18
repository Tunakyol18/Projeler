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
	var oturan: Array = []
	a.yuk_oturdu.connect(func(y: int) -> void: oturan.append(y))
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL]
	for i in range(1, 5):
		a.yuk_eklendi(i)
		dogrula(a.son_yuk_yonu == beklenen[i - 1],
			"%d. yük %d çeyreğinde olmalı, %d" % [i, beklenen[i - 1], a.son_yuk_yonu])
		dogrula(oturan.size() == i, "%d. yük uçmadan hemen oturmalı (sinyal %d)" % [i, oturan.size()])
	a.free()


# Uçan parça yok (2026-12-19): 4. yük eklenir eklenmez güçlenme parıltısı ve dalgası başlar.
func test_dorduncu_yuk_guclendirir() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	a.yuk_eklendi(4)
	dogrula(a.halka_guclu, "4. yükte halka_guclu hemen true olmalı")
	dogrula(a._dalga_t >= 0.0 and a._guclenme_t >= 0.0,
		"4. yükte güçlenme parıltısı ve dalgası başlamalı (dalga %.2f, nabız %.2f)" % [a._dalga_t, a._guclenme_t])
	dogrula(a._kazanma_t < 0.0, "4. yük 4'lü birleşmeyi başlatmamalı")
	a.free()


# Halka görünmüyorken (ışık izi) yük sayısı tutulur ama sinyal yok.
func test_halka_yokken_yuk_sessiz() -> void:
	var a := _kur()
	if a == null:
		return
	var oturan: Array = []
	a.yuk_oturdu.connect(func(y: int) -> void: oturan.append(y))
	a.yuk_eklendi(1)
	dogrula(a.yuk_sayisi == 1 and oturan.is_empty(), "halka yokken sayı tutulur, oturma sinyali yok")
	a.free()


func test_ustalik_guclenme_yolu_duruyor() -> void:
	var a := _kur()
	if a == null:
		return
	a.halka_var = true
	a.halka_guclendi()
	dogrula(a._kazanma_t >= 0.0, "halka_guclendi hâlâ 4'lü birleşmeyi başlatmalı")
	a.free()


# Ulti sonrası nefes parıltısı (spec §6.4): sure kadar sürer, son 0,5 sn nabız hızlanır, duraklatmada
# donar; sure <= 0 ya da halka_sifirla kapatır.
func test_nefes_parlamasi() -> void:
	var a := _kur()
	if a == null:
		return
	a.nefes_baslat(1.0)
	dogrula(a.nefes_aktif(), "nefes_baslat parıltıyı açmalı")
	dogrula(a.nefes_frekansi(0.9, 1.0) > a.nefes_frekansi(0.3, 1.0) * 2.0,
		"son 0,5 sn'de nabız hızlanmalı (%.2f / %.2f)" % [a.nefes_frekansi(0.9, 1.0), a.nefes_frekansi(0.3, 1.0)])
	dogrula(is_equal_approx(a.nefes_frekansi(0.2, 1.0), a.nefes_frekansi(0.4, 1.0)), "ilk yarıda nabız sakin kalmalı")
	_ilerlet(a, 0.5)
	dogrula(a.nefes_parlakligi() > 0.0, "nefesin ortasında parlamalı")
	a.canli = false
	_ilerlet(a, 2.0)
	dogrula(a.nefes_aktif(), "duraklatmada nefes donmalı")
	a.canli = true
	_ilerlet(a, 0.55)
	dogrula(not a.nefes_aktif() and a.nefes_parlakligi() == 0.0, "sure dolunca nefes bitmeli")
	a.nefes_baslat(1.0)
	a.nefes_baslat(0.0)
	dogrula(not a.nefes_aktif(), "nefes_baslat(0) parıltıyı kapatmalı")
	a.nefes_baslat(1.0)
	a.halka_sifirla()
	dogrula(not a.nefes_aktif(), "halka_sifirla nefesi de kapatmalı")
	a.free()

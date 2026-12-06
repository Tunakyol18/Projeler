extends TestTemel

# Yumuşak ışıma: kodla üretilen geçiş dokuları (PNG yok), merkezde parlak, kenarda tamamen sönük.

const BETIK := "res://scriptler/isima.gd"


func test_serit_dokusu_ortada_parlak_kenarda_sonuk() -> void:
	var b = load(BETIK)
	if b == null or not b.has_method("serit_dokusu"):
		dogrula(false, "Isima.serit_dokusu() yok")
		return
	var g: Gradient = b.serit_dokusu().gradient
	dogrula(is_equal_approx(g.sample(0.5).a, 1.0), "şeridin ortası tam parlak olmalı")
	dogrula(g.sample(0.0).a < 0.01 and g.sample(1.0).a < 0.01, "şeridin kenarları sönük olmalı")
	var onceki := 0.0
	for i in range(1, 11):
		var a := g.sample(i / 20.0).a
		dogrula(a >= onceki, "kenardan ortaya parlaklık artmalı (%d)" % i)
		onceki = a


func test_parilti_dokusu_merkezden_soner() -> void:
	var b = load(BETIK)
	if b == null or not b.has_method("parilti_dokusu"):
		dogrula(false, "Isima.parilti_dokusu() yok")
		return
	var t: GradientTexture2D = b.parilti_dokusu()
	dogrula(t.fill == GradientTexture2D.FILL_RADIAL, "parıltı dokusu dairesel olmalı")
	dogrula(is_equal_approx(t.gradient.sample(0.0).a, 1.0), "merkez tam parlak olmalı")
	dogrula(t.gradient.sample(1.0).a < 0.01, "dış kenar sönük olmalı")


# Şerit dörtgenleri birbirine bitişik olmalı (üst üste binerse eklem yerlerinde parlak düğüm olur).
func test_serit_kenarlari_paylasilir() -> void:
	var b = load(BETIK)
	if b == null or not b.has_method("serit_kenarlari"):
		dogrula(false, "Isima.serit_kenarlari() yok")
		return
	var noktalar := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(20, 5)])
	var kenarlar: Array = b.serit_kenarlari(noktalar, 4.0)
	var sol: PackedVector2Array = kenarlar[0]
	var sag: PackedVector2Array = kenarlar[1]
	dogrula(sol.size() == 3 and sag.size() == 3, "her noktaya bir sol, bir sağ kenar noktası")
	dogrula(sol[0].distance_to(sag[0]) > 3.99 and sol[0].distance_to(sag[0]) < 4.01, "şerit genişliği verilen kalınlık olmalı")
	dogrula(sol[0].is_equal_approx(Vector2(0, -2)) or sol[0].is_equal_approx(Vector2(0, 2)), "ilk kenar noktası çizgiye dik olmalı")


# Kapalı halkada ilk ve son nokta aynı yerde: kenarları da aynı olmalı (ek yerinde çentik olmasın).
func test_kapali_halkada_ek_yeri_yok() -> void:
	var b = load(BETIK)
	if b == null or not b.has_method("serit_kenarlari"):
		return
	var noktalar := PackedVector2Array()
	for i in 9:
		noktalar.append(Vector2.from_angle(TAU * i / 8.0) * 10.0)
	var kenarlar: Array = b.serit_kenarlari(noktalar, 2.0, true)
	dogrula(kenarlar[0][0].is_equal_approx(kenarlar[0][8]) and kenarlar[1][0].is_equal_approx(kenarlar[1][8]),
		"kapalı halkanın başı ve sonu aynı kenarı paylaşmalı")


func test_dokular_bir_kez_kurulur() -> void:
	var b = load(BETIK)
	dogrula(b.serit_dokusu() == b.serit_dokusu(), "şerit dokusu her çağrıda aynı örnek olmalı")
	dogrula(b.parilti_dokusu() == b.parilti_dokusu(), "parıltı dokusu her çağrıda aynı örnek olmalı")

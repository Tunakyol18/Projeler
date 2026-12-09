extends TestTemel

# Logo ve uygulama ikonu (Neon Arma Kalkan): altıgen cam kalkan + merkez cam kalp + tepe yıldızı.

const LOGO_YOLU := "res://scriptler/logo.gd"
const IKON_YOLU := "res://araclar/ikon_uret.gd"


func _betik(yol: String) -> Script:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol)


func _sinir_kutusu(noktalar: PackedVector2Array) -> Rect2:
	var kutu := Rect2(noktalar[0], Vector2.ZERO)
	for p: Vector2 in noktalar:
		kutu = kutu.expand(p)
	return kutu


func test_kalp_kalkanin_icinde() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var sekil: Dictionary = logo.isaret(200.0)
	var kalkan_kutu := _sinir_kutusu(sekil["kalkan"])
	var kalp_kutu := _sinir_kutusu(sekil["kalp"])
	dogrula(kalkan_kutu.encloses(kalp_kutu), "kalp tamamen kalkan armasının içinde olmalı")
	dogrula(sekil["kalkan"].size() >= 20, "kalkan kıvrımlı noktalarla çizilmeli")


func test_tepe_yildizi_kalkan_tepesinde() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var sekil: Dictionary = logo.isaret(200.0)
	var tepe: Vector2 = sekil["kalkan"][0]
	var yildiz_m: Vector2 = sekil["tepe_yildiz_merkez"]
	dogrula(tepe.distance_to(yildiz_m) < 4.0, "tepe yıldızı kalkanın üst ucunda olmalı")
	dogrula(sekil["tepe_yildiz"].size() == 8, "tepe yıldızı 4 köşeli (8 noktalı) olmalı")


func test_geometri_k_ile_oranli() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var s1: Dictionary = logo.isaret(100.0)
	var s2: Dictionary = logo.isaret(200.0)
	dogrula((s1["merkez"] * 2.0).is_equal_approx(s2["merkez"]), "merkez k ile oranlı olmalı")
	dogrula(is_equal_approx(float(s1["kalinlik"]) * 2.0, float(s2["kalinlik"])), "kalınlık k ile oranlı olmalı")
	dogrula(s1["kalp"].size() == s2["kalp"].size() and s1["kalp"].size() >= 16, "kalp noktaları dolu olmalı")
	for i in s1["kalp"].size():
		dogrula((s1["kalp"][i] * 2.0).is_equal_approx(s2["kalp"][i]), "kalp noktası %d k ile oranlı olmalı" % i)
	for i in s1["kalkan"].size():
		dogrula((s1["kalkan"][i] * 2.0).is_equal_approx(s2["kalkan"][i]), "kalkan noktası %d k ile oranlı olmalı" % i)


func test_svg_uretir_ve_renkleri_icerir() -> void:
	var ikon = _betik(IKON_YOLU)
	if ikon == null:
		return
	var metin: String = ikon.svg_metni(432.0)
	dogrula(metin.begins_with("<svg"), "SVG metni '<svg' ile başlamalı")
	var tema = ornek_olustur("res://autoload/tema.gd")
	var neon: Dictionary = tema.TEMALAR["neon"]
	for anahtar in ["arka_plan", "kalp", "kalkan", "mavi_ok", "ok"]:
		dogrula(metin.contains(neon[anahtar]), "SVG '%s' rengini (%s) içermeli" % [anahtar, neon[anahtar]])
	tema.free()

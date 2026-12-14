extends TestTemel

# Logo ve uygulama ikonu (A2 — Arena Izgarası & Sekme):
# fasetli Ruh Kristali + incelen yay kalkan + sekme çizgileri + kırılan ok.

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


func test_kristal_kalkan_ve_ok_yerlesimi() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var sekil: Dictionary = logo.isaret(200.0)
	var kristal_kutu := _sinir_kutusu(sekil["kristal"])
	var kalkan_kutu := _sinir_kutusu(sekil["kalkan"])
	var ok_bas_kutu := _sinir_kutusu(sekil["ok_bas"])
	var ok_govde_kutu := _sinir_kutusu(sekil["ok_govde"])
	dogrula(kristal_kutu.end.x < kalkan_kutu.end.x, "kristal kalkanın gerisinde korunmalı")
	dogrula(ok_bas_kutu.position.x > kalkan_kutu.end.x - 4.0, "kırık ok başı kalkanın dış yüzeyinde olmalı")
	dogrula(ok_govde_kutu.position.x > ok_bas_kutu.position.x, "ok gövdesi ok başının sağında olmalı")
	dogrula(sekil["kalkan"].size() >= 40, "incelen yay kalkan pürüzsüz noktalı olmalı")


func test_geometri_k_ile_oranli() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var s1: Dictionary = logo.isaret(100.0)
	var s2: Dictionary = logo.isaret(200.0)
	dogrula((s1["merkez"] * 2.0).is_equal_approx(s2["merkez"]), "merkez k ile oranlı olmalı")
	dogrula(is_equal_approx(float(s1["izgara_adim"]) * 2.0, float(s2["izgara_adim"])), "ızgara adımı k ile oranlı olmalı")
	for anahtar in ["kristal", "kalkan", "ok_govde", "ok_bas"]:
		var a: PackedVector2Array = s1[anahtar]
		var b: PackedVector2Array = s2[anahtar]
		dogrula(a.size() == b.size() and a.size() >= 4, "%s noktaları dolu olmalı" % anahtar)
		for i in a.size():
			dogrula((a[i] * 2.0).is_equal_approx(b[i]), "%s[%d] k ile oranlı olmalı" % [anahtar, i])


func test_svg_uretir_ve_renkleri_icerir() -> void:
	var ikon = _betik(IKON_YOLU)
	if ikon == null:
		return
	var metin: String = ikon.svg_metni(432.0)
	dogrula(metin.begins_with("<svg"), "SVG metni '<svg' ile başlamalı")
	var tema = ornek_olustur("res://autoload/tema.gd")
	var neon: Dictionary = tema.RENKLER
	for anahtar in ["arka_plan", "arka_plan_ic", "kalkan", "mavi_ok", "siradaki_ok", "ok"]:
		dogrula(metin.contains(neon[anahtar]), "SVG '%s' rengini (%s) içermeli" % [anahtar, neon[anahtar]])
	tema.free()

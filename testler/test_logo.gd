extends TestTemel

# Logo ve uygulama ikonu (PLAN.md §17.4): kırılan ok + kalkan yayı + kalp + kıvılcımlar.

const LOGO_YOLU := "res://scriptler/logo.gd"
const IKON_YOLU := "res://araclar/ikon_uret.gd"


func _betik(yol: String) -> Script:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol)


# Bir noktanın AB doğru parçasına en kısa mesafesi.
func _nokta_parca_mesafesi(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var boy2 := ab.length_squared()
	if boy2 <= 0.0:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / boy2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


# İki doğru parçası arasındaki yaklaşık en kısa mesafe (uç noktalar üzerinden; kesişmeyen parçalar için).
func _parcalar_mesafesi(p1: Array, p2: Array) -> float:
	return minf(
		minf(_nokta_parca_mesafesi(p1[0], p2[0], p2[1]), _nokta_parca_mesafesi(p1[1], p2[0], p2[1])),
		minf(_nokta_parca_mesafesi(p2[0], p1[0], p1[1]), _nokta_parca_mesafesi(p2[1], p1[0], p1[1]))
	)


func test_ok_parcalari_yay_disinda() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var sekil: Dictionary = logo.isaret(200.0)
	var yay: Array = sekil["yay"]
	var merkez: Vector2 = yay[0]
	var yaricap: float = yay[1]
	var dis_yaricap: float = yaricap + float(yay[4]) * 0.5
	for parca in sekil["ok_parcalari"]:
		for nokta: Vector2 in parca:
			dogrula(nokta.distance_to(merkez) > dis_yaricap, "ok parçası yay çemberinin dışında olmalı")
	for nokta: Vector2 in sekil["uc"]:
		dogrula(nokta.distance_to(merkez) > dis_yaricap, "ok ucu yay çemberinin dışında olmalı")


func test_iki_govde_parcasi_ayri() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var sekil: Dictionary = logo.isaret(200.0)
	var parcalar: Array = sekil["ok_parcalari"]
	dogrula(parcalar.size() >= 2, "kırık ok en az 2 gövde parçası olmalı, %d geldi" % parcalar.size())
	if parcalar.size() >= 2:
		var bosluk := _parcalar_mesafesi(parcalar[0], parcalar[1])
		dogrula(bosluk > 2.0, "iki gövde parçası arasında boşluk olmalı, %.2f geldi" % bosluk)


func test_geometri_k_ile_oranli() -> void:
	var logo = _betik(LOGO_YOLU)
	if logo == null:
		return
	var s1: Dictionary = logo.isaret(100.0)
	var s2: Dictionary = logo.isaret(200.0)
	dogrula((s1["yay"][0] * 2.0).is_equal_approx(s2["yay"][0]), "yay merkezi k ile oranlı olmalı")
	dogrula(is_equal_approx(s1["yay"][1] * 2.0, s2["yay"][1]), "yay yarıçapı k ile oranlı olmalı")
	dogrula(is_equal_approx(s1["yay"][4] * 2.0, s2["yay"][4]), "yay kalınlığı k ile oranlı olmalı")
	dogrula(s1["kalp"].size() == s2["kalp"].size() and s1["kalp"].size() >= 16, "kalp noktaları dolu olmalı")
	for i in s1["kalp"].size():
		dogrula((s1["kalp"][i] * 2.0).is_equal_approx(s2["kalp"][i]), "kalp noktası %d k ile oranlı olmalı" % i)
	for i in s1["ok_parcalari"].size():
		dogrula((s1["ok_parcalari"][i][0] * 2.0).is_equal_approx(s2["ok_parcalari"][i][0]), "ok parçası k ile oranlı olmalı")
		dogrula((s1["ok_parcalari"][i][1] * 2.0).is_equal_approx(s2["ok_parcalari"][i][1]), "ok parçası bitişi k ile oranlı olmalı")
	dogrula(s1["kivilcimlar"].size() >= 2, "kıvılcımlar olmalı")


func test_svg_uretir_ve_renkleri_icerir() -> void:
	var ikon = _betik(IKON_YOLU)
	if ikon == null:
		return
	var metin: String = ikon.svg_metni(432.0)
	dogrula(metin.begins_with("<svg"), "SVG metni '<svg' ile başlamalı")
	var tema = ornek_olustur("res://autoload/tema.gd")
	var neon: Dictionary = tema.TEMALAR["neon"]
	for anahtar in ["kalp", "kalkan", "ok", "siradaki_ok"]:
		dogrula(metin.contains(neon[anahtar]), "SVG '%s' rengini (%s) içermeli" % [anahtar, neon[anahtar]])
	tema.free()

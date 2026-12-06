class_name Kaybetme
extends Node2D

# Kaybetme canlandırması (PLAN.md §15 parça 5). Kalbe ok değince: ekran sarsılır, kalp titreyip
# parçalanır, sonra görüntü tüplü televizyon kapanır gibi önce yatay bir çizgiye ezilir, çizgi
# bir noktaya küçülüp söner. Sarsıntı ve ezilmeyi oyun.gd donusum() ile tüm görüntüye uygular;
# bu düğüm titreyen kalbi, kalp parçalarını ve parlayan TV çizgisini çizer. Renkler temadan.

const SARSINTI_SURESI := 0.3
const SARSINTI_GENLIGI := 0.02   # Kısa kenar oranı; sönerek sıfıra iner.
const KIRILMA_ANI := 0.18        # Kalp bu ana kadar titrer, sonra parçalanır.
const EZILME_BASI := 0.35        # Görüntü dikeyde ezilmeye başlar...
const CIZGI_ANI := 0.55          # ...ince bir çizgi olur...
const NOKTA_ANI := 0.7           # ...çizgi yatayda noktaya küçülür...
const TOPLAM := 0.85             # ...nokta söner.
const EN_INCE := 0.004           # Ezilmenin en ince hali (sıfır ölçek tersinmez olurdu).
const TITREME_ORANI := 0.006     # Kalbin titreme genliği (kısa kenar oranı).
const KALP_PARCA_SAYISI := 8
const PARCA_HIZ_ORANI := 0.7     # Parçaların ilk hızı (kısa kenar / sn).
const PARCA_SURTUNME := 3.0
const CIZGI_KALINLIK_ORANI := 0.004
const NOKTA_ORANI := 0.01

var calisiyor := false
var kalp_kirildi := false
var parcalar: Array[Dictionary] = []  # { "noktalar" (ağırlık merkezine göre), "konum", "hiz", "aci", "donus" }

var _t := 0.0
var _kalp := PackedVector2Array()
var _kalp_merkezi := Vector2.ZERO
var _kisa_kenar := 0.0
var _ekran_merkezi := Vector2.ZERO
var _sarsinti_yonu := Vector2.ZERO
var _titreme := Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func baslat(kalp_noktalari: PackedVector2Array, kalp_merkezi: Vector2, kisa_kenar: float, ekran_merkezi: Vector2) -> void:
	_kalp = kalp_noktalari
	_kalp_merkezi = kalp_merkezi
	_kisa_kenar = kisa_kenar
	_ekran_merkezi = ekran_merkezi
	_t = 0.0
	kalp_kirildi = false
	parcalar.clear()
	_rng.randomize()
	_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
	calisiyor = true
	queue_redraw()


func durdur() -> void:
	calisiyor = false
	kalp_kirildi = false
	parcalar.clear()
	_kalp = PackedVector2Array()
	queue_redraw()


func ilerle(delta: float) -> void:
	if not calisiyor:
		return
	_t += delta
	_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
	_titreme = Vector2.from_angle(_rng.randf() * TAU) * TITREME_ORANI * _kisa_kenar
	if not kalp_kirildi and _t >= KIRILMA_ANI:
		_kalbi_kir()
	for parca in parcalar:
		parca["konum"] += parca["hiz"] * delta
		parca["hiz"] *= maxf(1.0 - PARCA_SURTUNME * delta, 0.0)
		parca["aci"] += parca["donus"] * delta
	if _t >= TOPLAM:
		calisiyor = false
	queue_redraw()


# Sarsıntının genliği (kısa kenar oranı): başta en büyük, karesel sönerek SARSINTI_SURESI'nde 0.
static func genlik(t: float) -> float:
	if t >= SARSINTI_SURESI:
		return 0.0
	var kalan := 1.0 - t / SARSINTI_SURESI
	return SARSINTI_GENLIGI * kalan * kalan


# TV kapanması: görüntünün ölçeği. Önce dikeyde çizgiye, sonra yatayda noktaya (hızlanarak).
static func ezilme(t: float) -> Vector2:
	var dikey := clampf((t - EZILME_BASI) / (CIZGI_ANI - EZILME_BASI), 0.0, 1.0)
	var yatay := clampf((t - CIZGI_ANI) / (NOKTA_ANI - CIZGI_ANI), 0.0, 1.0)
	return Vector2(lerpf(1.0, EN_INCE * 0.5, yatay * yatay), lerpf(1.0, EN_INCE, dikey * dikey))


# Parlayan TV çizgisinin/noktasının parlaklığı (0–1).
static func cizgi_parlakligi(t: float) -> float:
	var yanis := smoothstep(lerpf(EZILME_BASI, CIZGI_ANI, 0.5), CIZGI_ANI, t)
	return yanis * (1.0 - smoothstep(NOKTA_ANI, TOPLAM, t))


# Tüm görüntüye uygulanacak dönüşüm: ekran merkezine doğru ezilme + sarsıntı.
func donusum() -> Transform2D:
	var olcek := ezilme(_t)
	var kayma := _sarsinti_yonu * genlik(_t) * _kisa_kenar
	return Transform2D(0.0, olcek, 0.0, _ekran_merkezi - _ekran_merkezi * olcek + kayma)


# Kalbi merkezden yelpaze dilimlerine böler; her dilim dışa doğru savrulur.
func _kalbi_kir() -> void:
	kalp_kirildi = true
	var n := _kalp.size()
	if n < KALP_PARCA_SAYISI:
		return
	for i in KALP_PARCA_SAYISI:
		var bas := i * n / KALP_PARCA_SAYISI
		var son := (i + 1) * n / KALP_PARCA_SAYISI
		var dilim := PackedVector2Array([_kalp_merkezi])
		for j in range(bas, son + 1):
			dilim.append(_kalp[j % n])
		var agirlik := Vector2.ZERO
		for nokta in dilim:
			agirlik += nokta
		agirlik /= dilim.size()
		var goreli := PackedVector2Array()
		for nokta in dilim:
			goreli.append(nokta - agirlik)
		var yon := (agirlik - _kalp_merkezi).normalized()
		var hiz := PARCA_HIZ_ORANI * _kisa_kenar * _rng.randf_range(0.7, 1.2)
		parcalar.append({
			"noktalar": goreli, "konum": agirlik, "hiz": yon * hiz, "aci": 0.0,
			"donus": _rng.randf_range(-8.0, 8.0),
		})


func _draw() -> void:
	if not calisiyor and _kalp.is_empty():
		return
	var kalp_rengi := Tema.renk("kalp")
	if not kalp_kirildi and not _kalp.is_empty():
		var titreyen := PackedVector2Array()
		for nokta in _kalp:
			titreyen.append(nokta + _titreme)
		draw_colored_polygon(titreyen, kalp_rengi)
	for parca in parcalar:
		draw_set_transform(parca["konum"], parca["aci"])
		draw_colored_polygon(parca["noktalar"], kalp_rengi)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_cizgi_ciz()


# TV çizgisi/noktası ekran koordinatında çizilir (görüntüyle birlikte ezilmesin).
func _cizgi_ciz() -> void:
	var parlaklik := cizgi_parlakligi(_t)
	if parlaklik <= 0.0:
		return
	draw_set_transform_matrix(get_canvas_transform().affine_inverse())
	var renk := Tema.renk("yazi")
	renk.a = parlaklik
	var yari := _ekran_merkezi.x * ezilme(_t).x
	var kalinlik := CIZGI_KALINLIK_ORANI * _kisa_kenar
	var isima := Tema.efekt("isima")
	var sol := _ekran_merkezi - Vector2(yari, 0.0)
	var sag := _ekran_merkezi + Vector2(yari, 0.0)
	if isima > 0.0:
		var hale := renk
		hale.a = 0.5 * isima * parlaklik
		Isima.cizgi(self, sol, sag, hale, kalinlik * 6.0)
		Isima.parilti(self, _ekran_merkezi, NOKTA_ORANI * _kisa_kenar * 4.0, hale)
	draw_line(sol, sag, renk, kalinlik, true)
	draw_circle(_ekran_merkezi, NOKTA_ORANI * _kisa_kenar * parlaklik, renk, true, -1.0, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

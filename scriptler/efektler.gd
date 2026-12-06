extends Node2D

# Kısa görsel efektler (PLAN.md §15). Blokta: kalkandan dışa saçılan kıvılcımlar ve parçalanıp
# dönerek savrulan ok. Oynanışı etkilemez; kendi saatiyle akar, birkaç onda bir saniyede biter.
# Renkler ve ışıma temadan, boyutlar kısa kenardan.

const PARCA_SAYISI := 3            # Okun başı + gövdenin iki yarısı.
const KIVILCIM_YAYILMA := 1.1      # Kıvılcımlar dış yönün ± bu kadar (radyan) içine saçılır.
const KIVILCIM_HIZ := [0.6, 1.4]   # Kısa kenar / sn.
const KIVILCIM_OMUR := [0.18, 0.32]
const KIVILCIM_KUYRUK := 0.035     # Çizgi uzunluğu = hız × bu süre.
const PARCA_YAYILMA := 0.9
const PARCA_HIZ := [0.25, 0.5]
const PARCA_OMUR := 0.38
const PARCA_DONUS := 14.0          # Parçaların en hızlı dönüşü (radyan / sn).
const SURTUNME := 4.0              # Hız her saniye e^-4 katına iner.

var kivilcimlar: Array[Dictionary] = []  # { konum, hiz, yas, omur, renk }
var parcalar: Array[Dictionary] = []     # { konum, hiz, yas, omur, aci, donus, tur, renk }

var _rng := RandomNumberGenerator.new()
var _kisa_kenar := 720.0


func _init() -> void:
	_rng.randomize()


# nokta: okun kalkana değdiği yer; aci: merkezden o noktaya doğru (dış yön).
# renk: çarpan okun tema renk anahtarı; ok hangi renkteyse o renkte kırılır.
func blok(nokta: Vector2, aci: float, adet: int, kisa_kenar: float, renk := "ok") -> void:
	_kisa_kenar = kisa_kenar
	for i in adet:
		kivilcimlar.append({
			"konum": nokta,
			"hiz": Vector2.from_angle(aci + _rng.randf_range(-KIVILCIM_YAYILMA, KIVILCIM_YAYILMA))
				* kisa_kenar * _rng.randf_range(KIVILCIM_HIZ[0], KIVILCIM_HIZ[1]),
			"yas": 0.0,
			"omur": _rng.randf_range(KIVILCIM_OMUR[0], KIVILCIM_OMUR[1]),
			"renk": renk,
		})
	var dis := Vector2.from_angle(aci)
	# Ok merkeze bakıyordu: ucu noktada, gövdesi dışarıda.
	var yerler := [0.0, Ok.UZUNLUK_ORANI * 0.4, Ok.UZUNLUK_ORANI * 0.8]
	for i in PARCA_SAYISI:
		parcalar.append({
			"konum": nokta + dis * kisa_kenar * yerler[i],
			"hiz": Vector2.from_angle(aci + _rng.randf_range(-PARCA_YAYILMA, PARCA_YAYILMA))
				* kisa_kenar * _rng.randf_range(PARCA_HIZ[0], PARCA_HIZ[1]),
			"yas": 0.0,
			"omur": PARCA_OMUR,
			"aci": aci + PI,
			"donus": _rng.randf_range(-PARCA_DONUS, PARCA_DONUS),
			"tur": "bas" if i == 0 else "govde",
			"renk": renk,
		})
	queue_redraw()


func temizle() -> void:
	if kivilcimlar.is_empty() and parcalar.is_empty():
		return
	kivilcimlar.clear()
	parcalar.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if not kivilcimlar.is_empty() or not parcalar.is_empty():
		ilerle(delta)


func ilerle(delta: float) -> void:
	var yavaslama := exp(-SURTUNME * delta)
	for liste in [kivilcimlar, parcalar]:
		for i in range(liste.size() - 1, -1, -1):
			var k: Dictionary = liste[i]
			k["yas"] += delta
			if k["yas"] >= k["omur"]:
				liste.remove_at(i)
				continue
			k["konum"] += k["hiz"] * delta
			k["hiz"] *= yavaslama
			if k.has("aci"):
				k["aci"] += k["donus"] * delta
	queue_redraw()


func _draw() -> void:
	var isima := Tema.efekt("isima")
	var kk := _kisa_kenar
	for k in kivilcimlar:
		var kalan: float = 1.0 - k["yas"] / k["omur"]
		var bas: Vector2 = k["konum"]
		var son: Vector2 = bas - k["hiz"] * KIVILCIM_KUYRUK
		var renk := Tema.renk(k["renk"])
		if isima > 0.0:
			renk.a = 0.6 * isima * kalan
			Isima.cizgi(self, bas, son, renk, kk * 0.022)
		renk.a = kalan
		draw_line(bas, son, renk, kk * 0.005, true)
	var uc := kk * Ok.UC_ORANI
	for p in parcalar:
		var renk := Tema.renk(p["renk"])
		renk.a = 1.0 - p["yas"] / p["omur"]
		draw_set_transform(p["konum"], p["aci"])
		if p["tur"] == "bas":
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(-uc * 1.4, -uc * 0.8), Vector2(-uc * 1.4, uc * 0.8)]), renk)
		else:
			var yari := kk * Ok.UZUNLUK_ORANI * 0.22
			draw_line(Vector2(-yari, 0), Vector2(yari, 0), renk, kk * Ok.KALINLIK_ORANI, true)
	draw_set_transform(Vector2.ZERO, 0.0)

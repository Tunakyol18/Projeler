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
var halkalar: Array[Dictionary] = []     # { konum, yas, omur, bas_r, son_r, renk, hale_renk }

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


# Mavi ok kalple toplandığında merkezden dışa açılan büyülü halka ve kıvılcımlar.
func mavi_topla(merkez: Vector2, kisa_kenar: float) -> void:
	_kisa_kenar = kisa_kenar
	halkalar.append({
		"konum": merkez,
		"yas": 0.0,
		"omur": 0.48,
		"bas_r": kisa_kenar * 0.04,
		"son_r": kisa_kenar * 0.22,
		"renk": "mavi_ok",
		"hale_renk": "mavi_ok_parilti",
	})
	var renkler: Array[String] = ["mavi_ok", "mavi_ok_parilti", "mavi_ok_cekirdek"]
	for i in 14:
		var a: float = TAU * float(i) / 14.0 + _rng.randf_range(-0.18, 0.18)
		kivilcimlar.append({
			"konum": merkez,
			"hiz": Vector2.from_angle(a) * kisa_kenar * _rng.randf_range(0.45, 1.05),
			"yas": 0.0,
			"omur": _rng.randf_range(0.28, 0.48),
			"renk": renkler[i % renkler.size()],
		})
	queue_redraw()


func temizle() -> void:
	if kivilcimlar.is_empty() and parcalar.is_empty() and halkalar.is_empty():
		return
	kivilcimlar.clear()
	parcalar.clear()
	halkalar.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if not kivilcimlar.is_empty() or not parcalar.is_empty() or not halkalar.is_empty():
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
	for i in range(halkalar.size() - 1, -1, -1):
		var h: Dictionary = halkalar[i]
		h["yas"] = float(h["yas"]) + delta
		if float(h["yas"]) >= float(h["omur"]):
			halkalar.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var isima := Tema.efekt("isima")
	var kk := _kisa_kenar
	for h in halkalar:
		var p: float = clampf(float(h["yas"]) / float(h["omur"]), 0.0, 1.0)
		var e: float = 1.0 - (1.0 - p) * (1.0 - p)
		var kalan: float = 1.0 - p
		var r: float = lerpf(float(h["bas_r"]), float(h["son_r"]), e)
		var kalinlik: float = maxf(kk * 0.011 * kalan, 1.2)
		if isima > 0.0:
			var hale: Color = Tema.renk(String(h["hale_renk"]))
			hale.a = 0.5 * isima * kalan
			Isima.yay(self, Vector2(h["konum"]), r, 0.0, TAU, 48, hale, kalinlik * 4.5)
		var c: Color = Tema.renk(String(h["renk"]))
		c.a = kalan
		draw_arc(Vector2(h["konum"]), r, 0.0, TAU, 48, c, kalinlik, true)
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

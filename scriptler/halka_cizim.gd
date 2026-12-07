class_name HalkaCizim

# "Nabızlı" tam kalkan (koruma halkası) çizimi (PLAN.md §26): hem gerçek oyunda (arena_cizim)
# hem hayalet öğreticide (hayalet_gosterim) aynı kodla çizilir. Tüm ölçüler halka yarıçapı r'nin
# oranıdır; renkler yalnızca Tema'dan gelir.

const KALINLIK := 0.24
const NEFES_GENLIK := 0.04
const NEFES_HIZ := 2.4
const ISIK_HIZ := 1.6         # Çevrede dönen ışığın açısal hızı (rad/sn).
const KUYRUK := 10
const KUYRUK_ARA := 0.07      # Kuyruk noktaları arası açı (rad).
const NOKTA := 0.12
const BELIRME_SURESI := 0.45
const KIRILMA_SURESI := 0.5
const PARCA := 12
const PARCA_DOLULUK := 0.7
const KIRILMA_GENISLEME := 0.9
const PARCA_KAYMA := 0.18
const ISIMA_KATI := 2.2       # Işıma yayının kalınlık katı.
const ISIMA_ALFA := 0.35
const HALKA_NOKTA := 64
const PARCA_NOKTA := 10


static func nefes(zaman: float) -> float:
	return 1.0 + NEFES_GENLIK * sin(zaman * NEFES_HIZ)


static func belirme_yaricapi(r: float, belirme: float) -> float:
	var b := clampf(belirme, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - b, 3.0)
	return r * (0.6 + 0.4 * e)


# belirme: 0→1; kirilma: 0 = sağlam, 0 < k < 1 = kırılıyor, 1 = hiç çizme.
static func ciz(ci: CanvasItem, merkez: Vector2, r: float, zaman: float, belirme: float, kirilma: float) -> void:
	if kirilma >= 1.0 or r <= 0.0:
		return
	var renk := Tema.renk("halka")
	var isik_rengi := Tema.renk("yazi")
	var isima := Tema.efekt("isima")
	var kalinlik := KALINLIK * r
	if kirilma <= 0.0:
		var b := clampf(belirme, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - b, 3.0)
		if e <= 0.0:
			return
		var yaricap := belirme_yaricapi(r, b) * nefes(zaman)
		if isima > 0.0:
			var hale := renk
			hale.a = ISIMA_ALFA * isima * e
			Isima.yay(ci, merkez, yaricap, 0.0, TAU, HALKA_NOKTA, hale, ISIMA_KATI * kalinlik)
		var yay_renk := renk
		yay_renk.a = e
		ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, yay_renk, kalinlik, true)
		var bas_aci := zaman * ISIK_HIZ
		for k in range(KUYRUK - 1, -1, -1):
			var aci := bas_aci - float(k) * KUYRUK_ARA
			var pos := merkez + Vector2.from_angle(aci) * yaricap
			var nr := NOKTA * r * (1.0 - float(k) / 12.0)
			var nc := isik_rengi
			nc.a = e * (1.0 - float(k) / float(KUYRUK))
			ci.draw_circle(pos, nr, nc, true, -1.0, true)
	else:
		var k := clampf(kirilma, 0.0, 1.0)
		var kalan := 1.0 - k
		var dilim := TAU / float(PARCA)
		var yay_acisi := dilim * PARCA_DOLULUK
		var yaricap := r * (1.0 + KIRILMA_GENISLEME * k)
		var parca_kalinlik := maxf(kalinlik * kalan, 1.0)
		var pc := renk
		pc.a = kalan
		for i in PARCA:
			var orta_aci := (float(i) + 0.5) * dilim
			var ofset := Vector2.from_angle(orta_aci) * (PARCA_KAYMA * r * k)
			var bas := orta_aci - yay_acisi * 0.5
			var son := orta_aci + yay_acisi * 0.5
			if isima > 0.0:
				var hale := renk
				hale.a = ISIMA_ALFA * isima * kalan
				Isima.yay(ci, merkez + ofset, yaricap, bas, son, PARCA_NOKTA, hale, ISIMA_KATI * parca_kalinlik)
			ci.draw_arc(merkez + ofset, yaricap, bas, son, PARCA_NOKTA, pc, parca_kalinlik, true)

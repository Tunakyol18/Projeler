class_name HalkaCizim

# "Nabızlı" tam kalkan (koruma halkası) çizimi (PLAN.md §26): hem gerçek oyunda (arena_cizim)
# hem hayalet öğreticide (hayalet_gosterim) aynı kodla çizilir. Tüm ölçüler halka yarıçapı r'nin
# oranıdır. Halka seçili kalkan skininin stilinde çizilir (KalkanCizim.SIRA); belirme, nefes ve
# kırılma her stilde ortaktır. Kalkan yayından daha sakin/ince tutulur ki okları örtmesin.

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


# Kırılma parçaları ve ışıma için stilin ana rengi.
static func ana_renk(stil: String) -> Color:
	match stil:
		"alev":
			return Tema.renk("siradaki_ok_3")
		"kristal":
			return Tema.renk("mavi_ok")
		"reaktor":
			return Tema.renk("kalkan")
		"nova":
			return Tema.renk("siradaki_ok_2")
		"hilal":
			return Tema.renk("mavi_ok").lerp(Tema.renk("mavi_ok_parilti"), 0.28)
		"patron":
			return Color(KalkanCizim.PATRON_GOVDE)  # Görev ödülü altın halka (PLAN.md §41).
		"katana":
			return Color(KalkanCizim.KATANA_CELIK)  # 1000 seri ödülü (§48 B).
		_:
			return Tema.renk("halka")


# belirme: 0→1; kirilma: 0 = sağlam, 0 < k < 1 = kırılıyor, 1 = hiç çizme.
static func ciz(ci: CanvasItem, merkez: Vector2, r: float, zaman: float, belirme: float, kirilma: float,
		stil: String = KalkanCizim.VARSAYILAN) -> void:
	if kirilma >= 1.0 or r <= 0.0:
		return
	var renk := ana_renk(stil)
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
		match stil:
			"alev":
				_alev_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"kristal":
				_kristal_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"reaktor":
				_reaktor_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"nova":
				_nova_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"hilal":
				_hilal_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"patron":
				_patron_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
			"katana":
				_katana_ciz(ci, merkez, yaricap, kalinlik, zaman, e)
			_:
				_klasik_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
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


# Katana: çelik halka; dışta parlak ağız, içte koyu sırt, aradaki dalgalı hamon çizgisi, dört yanda kırmızı
# sargı baklavası ve halka boyunca dönen tek ışık (§48 B).
static func _katana_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var celik := Color(KalkanCizim.KATANA_CELIK, e)
	var agiz := Color(KalkanCizim.KATANA_AGIZ, e)
	var sirt := Color(KalkanCizim.KATANA_SIRT, e)
	var ito := Color(KalkanCizim.KATANA_ITO, e)
	var genislik: float = kalinlik * 0.62
	ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, celik, genislik, true)
	ci.draw_arc(merkez, yaricap + genislik * 0.5, 0.0, TAU, HALKA_NOKTA, agiz, maxf(kalinlik * 0.09, 1.0), true)
	ci.draw_arc(merkez, yaricap - genislik * 0.5, 0.0, TAU, HALKA_NOKTA, sirt, maxf(kalinlik * 0.08, 1.0), true)
	var hamon := PackedVector2Array()
	for i in HALKA_NOKTA * 2 + 1:
		var a: float = TAU * float(i) / float(HALKA_NOKTA * 2)
		hamon.append(merkez + Vector2.from_angle(a) * (yaricap + genislik * (0.12 + 0.1 * sin(a * 24.0))))
	ci.draw_polyline(hamon, Color(agiz, 0.7 * e), maxf(kalinlik * 0.06, 1.0), true)
	for i in 4:
		var a: float = TAU * (float(i) + 0.5) / 4.0
		var m := merkez + Vector2.from_angle(a) * yaricap
		var yon := Vector2.from_angle(a + PI * 0.5)
		var dik := Vector2.from_angle(a)
		var b: float = kalinlik * 0.26
		ci.draw_colored_polygon(PackedVector2Array([m + yon * b, m + dik * b, m - yon * b, m - dik * b]), ito)
	var isik_a: float = zaman * ISIK_HIZ
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(isik_a) * (yaricap + genislik * 0.3), kalinlik * 0.5,
		Color(agiz, 0.9 * e))


# Patron: altın bant, dışa bakan 8 taç dişi ve yavaş dönen parıltı (PLAN.md §41).
static func _patron_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var govde := Color(KalkanCizim.PATRON_GOVDE)
	var koyu := Color(KalkanCizim.PATRON_KOYU)
	var isik := Color(KalkanCizim.PATRON_ISIK)
	govde.a *= e
	koyu.a *= e
	isik.a *= e
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in HALKA_NOKTA + 1:
		var a := TAU * float(i) / float(HALKA_NOKTA)
		dis.append(merkez + Vector2.from_angle(a) * (yaricap + kalinlik * 0.5))
		ic.append(merkez + Vector2.from_angle(a) * (yaricap - kalinlik * 0.5))
	_bant(ci, dis, ic, govde)
	ci.draw_polyline(dis, koyu, maxf(kalinlik * 0.14, 1.0), true)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var taban: float = yaricap + kalinlik * 0.4
		var boy: float = kalinlik * 0.9
		var yari: float = kalinlik * 0.42 / maxf(yaricap, 1.0)
		var tepe := merkez + Vector2.from_angle(a) * (taban + boy)
		var sol := merkez + Vector2.from_angle(a - yari) * taban
		var sag := merkez + Vector2.from_angle(a + yari) * taban
		ci.draw_colored_polygon(PackedVector2Array([sol, tepe, sag]), govde)
		ci.draw_polyline(PackedVector2Array([sol, tepe, sag]), koyu, maxf(kalinlik * 0.1, 1.0), true)
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(zaman * ISIK_HIZ * 0.5) * yaricap,
		kalinlik * 1.1, Color(isik, 0.95 * e))


# Çevrede dönen, kuyruklu ışık noktası (kalp ve alev).
static func _donen_isik(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, zaman: float,
		e: float, isik_rengi: Color) -> void:
	var bas_aci := zaman * ISIK_HIZ
	for k in range(KUYRUK - 1, -1, -1):
		var aci := bas_aci - float(k) * KUYRUK_ARA
		var pos := merkez + Vector2.from_angle(aci) * yaricap
		var nr := NOKTA * r * (1.0 - float(k) / 12.0)
		var nc := isik_rengi
		nc.a = e * (1.0 - float(k) / float(KUYRUK))
		ci.draw_circle(pos, nr, nc, true, -1.0, true)


# İç ve dış kenar dizisinden kapalı halka bandı (iki yarım çokgen: tek çokgen delik açamaz).
static func _bant(ci: CanvasItem, dis: PackedVector2Array, ic: PackedVector2Array, renk: Color) -> void:
	var n := dis.size() - 1
	var yarim := n / 2
	for parca in [[0, yarim], [yarim, n]]:
		var poli := PackedVector2Array()
		for i in range(parca[0], parca[1] + 1):
			poli.append(dis[i])
		for i in range(parca[1], parca[0] - 1, -1):
			poli.append(ic[i])
		ci.draw_colored_polygon(poli, renk)


static func _klasik_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var yay_renk := Tema.renk("halka")
	yay_renk.a = e
	ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, yay_renk, kalinlik, true)
	_donen_isik(ci, merkez, yaricap, r, zaman, e, Tema.renk("yazi"))


# Alev: dış kenarı yavaşça dalgalanan turuncu bant, altın kenar, dönen kıvılcım.
static func _alev_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var turuncu := Tema.renk("siradaki_ok_3")
	var altin := Tema.renk("siradaki_ok_2")
	var kirmizi := Tema.renk("siradaki_ok_4")
	turuncu.a *= e
	altin.a *= e
	kirmizi.a *= e
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var ic_dis := PackedVector2Array()
	var ic_ic := PackedVector2Array()
	for i in HALKA_NOKTA + 1:
		var a := TAU * float(i) / float(HALKA_NOKTA)
		var dalga := 0.12 * sin(zaman * 7.0 + a * 9.0) + 0.07 * sin(zaman * 11.0 - a * 14.0)
		dis.append(merkez + Vector2.from_angle(a) * (yaricap + kalinlik * (0.45 + dalga)))
		ic.append(merkez + Vector2.from_angle(a) * (yaricap - kalinlik * 0.4))
		var ic_dalga := 0.08 * sin(zaman * 9.0 + a * 9.0 + 0.8)
		ic_dis.append(merkez + Vector2.from_angle(a) * (yaricap + kalinlik * (0.16 + ic_dalga)))
		ic_ic.append(merkez + Vector2.from_angle(a) * (yaricap - kalinlik * 0.18))
	_bant(ci, dis, ic, turuncu)
	_bant(ci, ic_dis, ic_ic, altin)
	ci.draw_polyline(dis, kirmizi, maxf(kalinlik * 0.18, 1.2), true)
	_donen_isik(ci, merkez, yaricap, r, zaman, e, altin)


# Kristal: köşeli (12 kenarlı) çerçeve, dönüşümlü renkli yüzeyler, yavaş dönen beyaz yıldız.
static func _kristal_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var renkler: Array[Color] = [Tema.renk("mavi_ok"), Tema.renk("mavi_ok_parilti"), Tema.renk("mavi_ok"), Tema.renk("mavi_ok_cekirdek")]
	var kenar := Tema.renk("mavi_ok_cekirdek")
	kenar.a *= e
	var n := 12
	var don := zaman * 0.25
	var dis: Array[Vector2] = []
	var ic: Array[Vector2] = []
	for i in n + 1:
		var a := don + TAU * float(i) / float(n)
		dis.append(merkez + Vector2.from_angle(a) * (yaricap + kalinlik * 0.46))
		ic.append(merkez + Vector2.from_angle(a) * (yaricap - kalinlik * 0.4))
	for i in n:
		var dortgen := PackedVector2Array([dis[i], dis[i + 1], ic[i + 1], ic[i]])
		var dolgu: Color = renkler[i % 4]
		dolgu.a *= e
		ci.draw_colored_polygon(dortgen, dolgu)
		var kapali := dortgen.duplicate()
		kapali.append(dortgen[0])
		ci.draw_polyline(kapali, kenar, maxf(kalinlik * 0.12, 1.0), true)
	var yildiz_konum := merkez + Vector2.from_angle(zaman * ISIK_HIZ * 0.6) * yaricap
	MaviOkCizim.yildiz_ciz(ci, yildiz_konum, kalinlik * 1.1, Color(1.0, 1.0, 1.0, 0.92 * e))


# Reaktör: iki ince ray arasında titreyen plazma, ray üzerinde dönen 3 mor enerji düğümü.
static func _reaktor_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var cyan := Tema.renk("kalkan")
	var mor := Tema.renk("mavi_ok_parilti")
	cyan.a *= e
	mor.a *= e
	for ofset: float in [-kalinlik * 0.38, kalinlik * 0.38]:
		ci.draw_arc(merkez, yaricap + ofset, 0.0, TAU, HALKA_NOKTA, cyan, maxf(kalinlik * 0.2, 1.2), true)
	var plazma := PackedVector2Array()
	for i in HALKA_NOKTA + 1:
		var a := TAU * float(i) / float(HALKA_NOKTA)
		var tit := sin(zaman * 18.0 + float(i) * 2.7) * kalinlik * 0.2
		plazma.append(merkez + Vector2.from_angle(a) * (yaricap + tit))
	ci.draw_polyline(plazma, Color(0.78, 0.97, 1.0, 0.7 * e), maxf(kalinlik * 0.18, 1.1), true)
	for j in 3:
		var a := zaman * ISIK_HIZ * 0.7 + TAU * float(j) / 3.0
		var rad := Vector2.from_angle(a)
		var teget := Vector2(-rad.y, rad.x)
		var uc := merkez + rad * yaricap
		var s := kalinlik * 0.6
		var elmas := PackedVector2Array([uc + rad * s, uc + teget * s * 0.7, uc - rad * s, uc - teget * s * 0.7])
		ci.draw_colored_polygon(elmas, mor)
		var kapali := elmas.duplicate()
		kapali.append(elmas[0])
		ci.draw_polyline(kapali, cyan, maxf(kalinlik * 0.12, 1.0), true)


# Nova: dolgun altın bant, krem kenar, çevrede dönen parlak yıldız ve arkasında sönen altın izler.
static func _nova_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var altin := Tema.renk("siradaki_ok_2")
	altin.a *= e
	ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, altin, kalinlik, true)
	var krem := Color(1.0, 0.96, 0.84, 0.75 * e)
	ci.draw_arc(merkez, yaricap + kalinlik * 0.5, 0.0, TAU, HALKA_NOKTA, krem, maxf(kalinlik * 0.12, 1.0), true)
	ci.draw_arc(merkez, yaricap - kalinlik * 0.5, 0.0, TAU, HALKA_NOKTA, krem, maxf(kalinlik * 0.12, 1.0), true)
	var bas_aci := zaman * ISIK_HIZ
	for k in range(1, 5):
		var iz := merkez + Vector2.from_angle(bas_aci - float(k) * 0.22) * yaricap
		MaviOkCizim.yildiz_ciz(ci, iz, kalinlik * 0.7 * (1.0 - float(k) / 5.0),
			Color(1.0, 0.96, 0.84, 0.8 * e * (1.0 - float(k) / 5.0)))
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(bas_aci) * yaricap, kalinlik * 1.4,
		Color(1.0, 1.0, 1.0, 0.98 * e))


# Hilal: bir yanı kalın, karşı yanı ince ay bandı; kalın yan yavaşça döner, en kalın noktada yıldız.
static func _hilal_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var mavi := Tema.renk("mavi_ok")
	var mor := Tema.renk("mavi_ok_parilti")
	var dolgu := mavi.lerp(mor, 0.28)
	dolgu.a *= e
	var don := zaman * 0.5
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in HALKA_NOKTA + 1:
		var a := TAU * float(i) / float(HALKA_NOKTA)
		var f := pow(0.5 + 0.5 * cos(a - don), 1.6)
		dis.append(merkez + Vector2.from_angle(a) * (yaricap + kalinlik * (0.12 + 0.42 * f)))
		ic.append(merkez + Vector2.from_angle(a) * (yaricap - kalinlik * (0.1 + 0.26 * f)))
	_bant(ci, dis, ic, dolgu)
	ci.draw_polyline(dis, Color(0.9, 0.97, 1.0, 0.8 * e), maxf(kalinlik * 0.13, 1.0), true)
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(don) * (yaricap + kalinlik * 0.1),
		kalinlik * 0.95, Color(1.0, 0.97, 0.88, 0.92 * e))

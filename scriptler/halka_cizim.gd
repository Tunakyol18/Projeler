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
			return Color(CekirdekCizim.PRIZMA_CAMGOBEGI)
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
		"kanat":
			return Color(KalkanCizim.KANAT_ALTIN)
		"sarmasik":
			return Color(KalkanCizim.SARMASIK_YAPRAK)
		"simsek":
			return Color(KalkanCizim.SIMSEK_ELEKTRIK)
		"ruh":
			return Color(KalkanCizim.RUH_MAVI)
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
			"kanat":
				_kanat_ciz(ci, merkez, yaricap, kalinlik, zaman, e)
			"sarmasik":
				_sarmasik_ciz(ci, merkez, yaricap, kalinlik, zaman, e)
			"simsek":
				_simsek_ciz(ci, merkez, yaricap, kalinlik, zaman, e)
			"ruh":
				_ruh_ciz(ci, merkez, yaricap, r, kalinlik, zaman, e)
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


# Patron: pürüzsüz 8 kubbeli kraliyet tacı halkası, metalik ışık şeridi, 4 yakut taş ve dönen parıltı.
static func _patron_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, _r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var govde := Color(KalkanCizim.PATRON_GOVDE, e)
	var koyu := Color(KalkanCizim.PATRON_KOYU, e)
	var isik := Color(KalkanCizim.PATRON_ISIK, e)
	var tas := Color(KalkanCizim.PATRON_TAS, e)
	var n := 72
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var serit := PackedVector2Array()
	for i in n + 1:
		var a: float = TAU * float(i) / float(n)
		var kubbe: float = pow(0.5 + 0.5 * cos(a * 8.0), 1.8) * 0.48
		var dr: float = yaricap + kalinlik * (0.44 + kubbe)
		var ir: float = yaricap - kalinlik * 0.42
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * dr)
		ic.append(merkez + yon * ir)
		serit.append(merkez + yon * lerpf(ir, dr, 0.64))
	_bant(ci, dis, ic, govde)
	ci.draw_polyline(serit, Color(isik, 0.68 * e), maxf(kalinlik * 0.20, 1.1), true)
	ci.draw_polyline(dis, Color(isik, 0.85 * e), maxf(kalinlik * 0.11, 1.0), true)
	ci.draw_polyline(ic, koyu, maxf(kalinlik * 0.13, 1.0), true)
	for i in 4:
		var a: float = TAU * float(i) / 4.0
		var pm := merkez + Vector2.from_angle(a) * (yaricap + kalinlik * 0.08)
		var tr: float = maxf(kalinlik * 0.30, 1.4)
		ci.draw_circle(pm, tr * 1.24, koyu, true, -1.0, true)
		ci.draw_circle(pm, tr, tas, true, -1.0, true)
		ci.draw_arc(pm, tr, 0.0, TAU, 12, isik, maxf(kalinlik * 0.07, 1.0), true)
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(zaman * ISIK_HIZ * 0.55) * (yaricap + kalinlik * 0.16),
		kalinlik * 1.0, Color(isik, 0.95 * e))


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


# Kristal Prizma: pürüzsüz camgöbeği → mor → pembe → altın spektrum halkası, beyaz cam kenarlar ve kırılma yıldızı.
static func _kristal_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, _r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var n := 36
	var don: float = zaman * 0.35
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in n + 1:
		var a: float = don + TAU * float(i) / float(n)
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * (yaricap + kalinlik * 0.46))
		ic.append(merkez + yon * (yaricap - kalinlik * 0.42))
	for i in n:
		var u: float = absf(fposmod((float(i) + 0.5) / float(n) * 2.0, 2.0) - 1.0)
		var renk: Color = KalkanCizim._prizma_spektrum(u)
		renk.a = e
		ci.draw_colored_polygon(PackedVector2Array([dis[i], dis[i + 1], ic[i + 1], ic[i]]), renk)
	ci.draw_arc(merkez, yaricap + kalinlik * 0.46, 0.0, TAU, HALKA_NOKTA, Color(1.0, 1.0, 1.0, 0.85 * e), maxf(kalinlik * 0.11, 1.0), true)
	ci.draw_arc(merkez, yaricap - kalinlik * 0.42, 0.0, TAU, HALKA_NOKTA, Color(1.0, 1.0, 1.0, 0.68 * e), maxf(kalinlik * 0.10, 1.0), true)
	var yildiz_konum := merkez + Vector2.from_angle(zaman * ISIK_HIZ * 0.7) * (yaricap + kalinlik * 0.06)
	MaviOkCizim.yildiz_ciz(ci, yildiz_konum, kalinlik * 1.05, Color(1.0, 1.0, 1.0, 0.95 * e))


# Melek Kanadı: ipek beyaz-krem 12 yumuşak tüy dalgalı halka, içte altın omurga çemberi ve 2 karşılıklı parıltı.
static func _kanat_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var n := 72
	var don: float = zaman * 0.28
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var ic_dis := PackedVector2Array()
	var ic_ic := PackedVector2Array()
	for i in n + 1:
		var a: float = TAU * float(i) / float(n)
		var tuy: float = pow(absf(sin((a - don) * 6.0)), 0.75) * 0.34
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * (yaricap + kalinlik * (0.32 + tuy)))
		ic.append(merkez + yon * (yaricap - kalinlik * 0.34))
		ic_dis.append(merkez + yon * (yaricap + kalinlik * (0.20 + tuy * 0.65)))
		ic_ic.append(merkez + yon * (yaricap - kalinlik * 0.20))
	_bant(ci, dis, ic, Color(KalkanCizim.KANAT_KREM, 0.65 * e))
	_bant(ci, ic_dis, ic_ic, Color(1.0, 1.0, 1.0, 0.92 * e))
	ci.draw_arc(merkez, yaricap - kalinlik * 0.16, 0.0, TAU, HALKA_NOKTA,
		Color(KalkanCizim.KANAT_ALTIN, 0.92 * e), maxf(kalinlik * 0.14, 1.1), true)
	for j in 2:
		var a: float = zaman * ISIK_HIZ * 0.55 + float(j) * PI
		MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(a) * (yaricap + kalinlik * 0.12),
			kalinlik * 0.95, Color("#FEF08A", 0.95 * e))


# Sarmaşık: birbirine dolanan çift yeşil dal halkası, 6 yaprak ve 2 karşılıklı pembe-altın çiçek tomurcuğu.
static func _sarmasik_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, kalinlik: float,
		zaman: float, e: float) -> void:
	for dal in 2:
		var pts := PackedVector2Array()
		for i in HALKA_NOKTA + 1:
			var a: float = TAU * float(i) / float(HALKA_NOKTA)
			var ofset: float = sin(a * 6.0 + float(dal) * PI + zaman * 1.1) * kalinlik * 0.26
			pts.append(merkez + Vector2.from_angle(a) * (yaricap + ofset))
		var rc: Color = Color(KalkanCizim.SARMASIK_KOYU, e) if dal == 0 else Color(KalkanCizim.SARMASIK_ACIK, 0.92 * e)
		ci.draw_polyline(pts, rc, maxf(kalinlik * (0.38 if dal == 0 else 0.20), 1.2), true)
	var don: float = zaman * 0.22
	for i in 6:
		var a: float = don + TAU * float(i) / 6.0
		var sgn: float = 1.0 if i % 2 == 0 else -1.0
		var pm := merkez + Vector2.from_angle(a) * (yaricap + sgn * kalinlik * 0.30)
		var egim: float = a + sgn * 0.55
		var y_pts := PackedVector2Array()
		for j in 10:
			var ang: float = TAU * float(j) / 10.0
			y_pts.append(pm + Vector2(cos(ang) * kalinlik * 0.42, sin(ang) * kalinlik * 0.18).rotated(egim))
		ci.draw_colored_polygon(y_pts, Color(KalkanCizim.SARMASIK_YAPRAK, 0.95 * e))
	for j in 2:
		var a: float = -don + float(j) * PI
		var cm := merkez + Vector2.from_angle(a) * yaricap
		ci.draw_circle(cm, maxf(kalinlik * 0.34, 1.5), Color(KalkanCizim.SARMASIK_CICEK, e), true, -1.0, true)
		ci.draw_circle(cm, maxf(kalinlik * 0.16, 1.0), Color("#FEF08A", e), true, -1.0, true)


# Şimşek: kobalt zırh halkası üzerinde kesintisiz dönen beyaz-camgöbeği elektrik arkı ve kıvılcım.
static func _simsek_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, kalinlik: float,
		zaman: float, e: float) -> void:
	ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, Color(KalkanCizim.SIMSEK_ZIRH, e), kalinlik * 0.72, true)
	ci.draw_arc(merkez, yaricap + kalinlik * 0.36, 0.0, TAU, HALKA_NOKTA, Color(KalkanCizim.SIMSEK_ELEKTRIK, 0.90 * e), maxf(kalinlik * 0.11, 1.0), true)
	ci.draw_arc(merkez, yaricap - kalinlik * 0.36, 0.0, TAU, HALKA_NOKTA, Color(KalkanCizim.SIMSEK_ELEKTRIK, 0.76 * e), maxf(kalinlik * 0.10, 1.0), true)
	var ark := PackedVector2Array()
	for i in HALKA_NOKTA + 1:
		var a: float = TAU * float(i) / float(HALKA_NOKTA)
		var tit: float = (sin(a * 14.0 + zaman * 18.0) * 0.24 + cos(a * 23.0 - zaman * 22.0) * 0.16) * kalinlik
		ark.append(merkez + Vector2.from_angle(a) * (yaricap + tit))
	ci.draw_polyline(ark, Color(KalkanCizim.SIMSEK_ARK, 0.96 * e), maxf(kalinlik * 0.19, 1.3), true)
	var k_aci: float = zaman * ISIK_HIZ * 1.15
	MaviOkCizim.yildiz_ciz(ci, merkez + Vector2.from_angle(k_aci) * yaricap, kalinlik * 1.1, Color(1.0, 1.0, 1.0, 0.96 * e))


# Gardını Al (Ruh): ince keskin kobalt mavisi tam kalkan halkası ve parlak elektrik mavisi dış kenar.
static func _ruh_ciz(ci: CanvasItem, merkez: Vector2, yaricap: float, r: float, kalinlik: float,
		zaman: float, e: float) -> void:
	var w: float = maxf(kalinlik * 0.52, 1.8)
	ci.draw_arc(merkez, yaricap, 0.0, TAU, HALKA_NOKTA, Color(KalkanCizim.RUH_MAVI, e), w, true)
	ci.draw_arc(merkez, yaricap + w * 0.5, 0.0, TAU, HALKA_NOKTA, Color(KalkanCizim.RUH_ACIK, 0.88 * e), maxf(w * 0.22, 1.0), true)
	_donen_isik(ci, merkez, yaricap, r, zaman, e, Color(KalkanCizim.RUH_ACIK, e))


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

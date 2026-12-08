class_name MaviOkCizim

# Minecraft büyülü oku estetiğinde çapraz parıl parıl mavi ok çizimi:
# HUD +1 bildirimi, Ana Menü rozeti, Bitiş Ekranı devam butonu ve uçan mavi ok parıltıları
# bu ortak yardımcı üzerinden çizilir. Tüm renkler Tema'dan gelir, PNG yoktur.

const YILDIZ_HIZ := 4.4
const PARILTI_HIZ := 1.8


# Sol-alt -> sağ-üst 45° çapraz büyülü mavi ok ikonu.
static func ikon_ciz(tuval: CanvasItem, merkez: Vector2, boy: float, zaman: float, alfa: float = 1.0) -> void:
	if boy <= 1.0 or alfa <= 0.01:
		return
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var isima: float = Tema.efekt("isima")
	var r: float = boy * 0.5
	var kuyruk: Vector2 = merkez + Vector2(-r * 0.72, r * 0.72)
	var uc: Vector2 = merkez + Vector2(r * 0.76, -r * 0.76)
	var yon: Vector2 = (uc - kuyruk).normalized()
	var dik: Vector2 = Vector2(-yon.y, yon.x)
	var govde_son: Vector2 = uc - yon * (boy * 0.24)
	var kalinlik: float = maxf(boy * 0.115, 1.8)

	# Dış büyülü mor-mavi ışıma halesi.
	if isima > 0.0:
		var hale := parilti
		hale.a = 0.42 * isima * alfa
		Isima.cizgi(tuval, kuyruk, uc, hale, kalinlik * 3.8)
		var mavi_hale := ana
		mavi_hale.a = 0.38 * isima * alfa
		Isima.parilti(tuval, merkez, boy * 0.62, mavi_hale)

	# Kuyruk tüyü (fletching).
	var tuy_renk := cekirdek
	tuy_renk.a = 0.85 * alfa
	var tuy_kalinlik: float = maxf(kalinlik * 0.65, 1.2)
	var tuy_boy: float = boy * 0.18
	tuval.draw_line(kuyruk + yon * (boy * 0.08), kuyruk - yon * (tuy_boy * 0.4) + dik * tuy_boy, tuy_renk, tuy_kalinlik, true)
	tuval.draw_line(kuyruk + yon * (boy * 0.08), kuyruk - yon * (tuy_boy * 0.4) - dik * tuy_boy, tuy_renk, tuy_kalinlik, true)

	# Ana gövde ve ok başı.
	var govde_renk := ana
	govde_renk.a = alfa
	tuval.draw_line(kuyruk, govde_son, govde_renk, kalinlik, true)
	var bas_gen: float = boy * 0.23
	var bas := PackedVector2Array([
		uc,
		govde_son + dik * bas_gen - yon * (boy * 0.04),
		govde_son - dik * bas_gen - yon * (boy * 0.04),
	])
	tuval.draw_colored_polygon(bas, govde_renk)

	# Parlak iç çekirdek + gövde boyunca kayan büyülü parıltı şeridi (glint).
	var ic := cekirdek
	ic.a = 0.72 * alfa
	tuval.draw_line(kuyruk + yon * (boy * 0.10), uc - yon * (boy * 0.14), ic, maxf(kalinlik * 0.36, 1.0), true)
	var kayma: float = fmod(zaman * PARILTI_HIZ, 1.6)
	if kayma <= 1.0:
		var p1: Vector2 = kuyruk.lerp(uc, maxf(kayma - 0.14, 0.0))
		var p2: Vector2 = kuyruk.lerp(uc, minf(kayma + 0.14, 1.0))
		var glint := Color(1.0, 1.0, 1.0, 0.92 * alfa * sin(kayma * PI))
		tuval.draw_line(p1, p2, glint, kalinlik * 0.78, true)

	# Etrafında yanıp sönen 3 büyülü yıldız kıvılcımı.
	var y1_n: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(zaman * YILDIZ_HIZ))
	var y2_n: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(zaman * YILDIZ_HIZ * 0.82 + 2.1))
	var y3_n: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(zaman * YILDIZ_HIZ * 1.15 + 4.2))
	var y1_renk := cekirdek
	y1_renk.a = y1_n * alfa
	var y2_renk := parilti.lerp(Color.WHITE, 0.5)
	y2_renk.a = y2_n * alfa
	var y3_renk := Color(1.0, 1.0, 1.0, y3_n * alfa)
	yildiz_ciz(tuval, merkez + Vector2(-r * 0.62, -r * 0.34), boy * 0.13 * y1_n, y1_renk)
	yildiz_ciz(tuval, merkez + Vector2(r * 0.58, r * 0.38), boy * 0.11 * y2_n, y2_renk)
	yildiz_ciz(tuval, merkez + Vector2(r * 0.08, -r * 0.74), boy * 0.08 * y3_n, y3_renk)


# 4 köşeli parlak yıldız kıvılcımı.
static func yildiz_ciz(tuval: CanvasItem, konum: Vector2, yaricap: float, renk: Color) -> void:
	if yaricap <= 0.4 or renk.a <= 0.02:
		return
	var ic: float = yaricap * 0.26
	var noktalar := PackedVector2Array([
		konum + Vector2(0.0, -yaricap),
		konum + Vector2(ic, -ic),
		konum + Vector2(yaricap, 0.0),
		konum + Vector2(ic, ic),
		konum + Vector2(0.0, yaricap),
		konum + Vector2(-ic, ic),
		konum + Vector2(-yaricap, 0.0),
		konum + Vector2(-ic, -ic),
	])
	tuval.draw_colored_polygon(noktalar, renk)

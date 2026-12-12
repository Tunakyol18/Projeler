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


# --- Yatay mavi ok (PLAN.md §44, 2026-12-12): bitiş ekranındaki mavi ok çubuğu ---

# Gövde üzerindeki yıldız kıvılcımlarının dolum oranları (kuyruktan uca). Tek-çift sırayla gövdenin
# üstünde ve altında yanarlar.
const YILDIZ_ORANLARI := [0.12, 0.28, 0.44, 0.60, 0.76, 0.92]
const YATAY_BAS_ENI := 2.0      # Ok başı eni / gövde kalınlığı.
const YATAY_BAS_UZUNLUK := 1.7  # Ok başı uzunluğu / gövde kalınlığı.
const YATAY_TUY := 1.4          # Bir tüy kanadının gövde boyunca uzunluğu / gövde kalınlığı.
const YATAY_TUY_DIS := 1.1      # Tüy ucunun gövde kenarından dışarı taşması / gövde kalınlığı.
const YATAY_TUY_ON := 3.6       # Öndeki tüy çiftinin gövdeye bağlandığı nokta (kuyruktan) / gövde kalınlığı.
const YATAY_TUY_ARA := 0.3      # İki tüy çifti arasındaki boşluk / gövde kalınlığı.
const YATAY_YILDIZ_UZAKLIK := 1.6  # Yıldızın gövdeden uzaklığı / gövde kalınlığı.
const YATAY_YILDIZ_ORANI := 0.42   # Yanan yıldızın yarıçapı / gövde kalınlığı.
const YATAY_SONME := 0.25          # Yıldızın yandığı an büyüyüp oturma süresi (sn).


# Dolum 0..1'e ulaşmış (yanan) yıldız sayısı.
static func yanan_yildiz_sayisi(dolum: float) -> int:
	var sayi := 0
	for oran: float in YILDIZ_ORANLARI:
		if dolum + 0.0001 >= oran:
			sayi += 1
	return sayi


# Solda kuyruk tüyü, ortada gövde, sağda üçgen ok başı: `ikon_ciz`in yatay ve uzun hâli. `dolum` 0..1
# gövde boyunca dolar; boş kısım soluk ve ince hatlıdır. Yıldızlar dolum oranlarına ulaşınca yanar.
# `sol`: kuyruğun (gövde başlangıcı) sol ucu; `kalinlik`: gövde kalınlığı.
# Uzun okun kuyruk tüyleri: 4 çokgen (iki çift, üst ve alt simetrik). Her çokgen
# [ön kök, arka kök, arka uç, ön uç]; kökler gövde içinde, uçlar gövdenin dışında ve geriye yatık.
static func kuyruk_cokgenleri(sol: Vector2, uzunluk: float, kalinlik: float) -> Array[PackedVector2Array]:
	var sonuc: Array[PackedVector2Array] = []
	if uzunluk <= 1.0 or kalinlik <= 0.5:
		return sonuc
	var k: float = kalinlik
	var yarim: float = k * 0.5
	var boy: float = k * YATAY_TUY
	var on_x: float = sol.x + minf(k * YATAY_TUY_ON, uzunluk * 0.3)
	for cift in 2:
		var xf: float = on_x - float(cift) * (boy + k * YATAY_TUY_ARA)
		for isaret: float in [-1.0, 1.0]:
			var kok_y: float = sol.y + isaret * yarim * 0.6
			var uc_y: float = sol.y + isaret * (yarim + k * YATAY_TUY_DIS)
			sonuc.append(PackedVector2Array([
				Vector2(xf, kok_y),
				Vector2(xf - boy, kok_y),
				Vector2(xf - boy - k * 0.6, uc_y),
				Vector2(xf - boy * 0.45, uc_y),
			]))
	return sonuc


static func yatay_ok_ciz(tuval: CanvasItem, sol: Vector2, uzunluk: float, kalinlik: float,
		dolum: float, zaman: float, alfa: float = 1.0) -> void:
	if uzunluk <= 1.0 or kalinlik <= 0.5 or alfa <= 0.01:
		return
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var isima: float = Tema.efekt("isima")
	var d: float = clampf(dolum, 0.0, 1.0)
	var orta_y: float = sol.y
	var yarim: float = kalinlik * 0.5
	var bas_yarim: float = kalinlik * YATAY_BAS_ENI * 0.5
	var bas_boy: float = kalinlik * YATAY_BAS_UZUNLUK
	var govde_son := Vector2(sol.x + maxf(uzunluk - bas_boy, kalinlik), orta_y)
	var uc := Vector2(sol.x + uzunluk, orta_y)

	# Kuyruk tüyleri (PLAN.md §44): iki çift geriye yatık dolu kanat + kanat damarı; gövdenin altında kalır.
	var tuy_dolgu := parilti
	tuy_dolgu.a = (0.85 if d > 0.0 else 0.3) * alfa
	var tuy_kenar := cekirdek
	tuy_kenar.a = (0.9 if d > 0.0 else 0.35) * alfa
	var kenar_kalinlik: float = maxf(kalinlik * 0.06, 1.0)
	for kanat: PackedVector2Array in kuyruk_cokgenleri(sol, uzunluk, kalinlik):
		tuval.draw_colored_polygon(kanat, tuy_dolgu)
		var kapali := kanat.duplicate()
		kapali.append(kanat[0])
		tuval.draw_polyline(kapali, tuy_kenar, kenar_kalinlik, true)
		tuval.draw_line(kanat[0].lerp(kanat[1], 0.15), kanat[3].lerp(kanat[2], 0.55), tuy_kenar, kenar_kalinlik, true)
	# Kuyruk ucu: düz kesik yerine küçük yuvarlak başlık (gez).
	var gez := cekirdek
	gez.a = (0.9 if d > 0.0 else 0.4) * alfa
	tuval.draw_circle(sol, kalinlik * 0.5, gez)

	# Boş kısım: gövde ve ok başı soluk, çevresinde ince dış hat.
	var bos := ana
	bos.a = 0.22 * alfa
	tuval.draw_line(Vector2(sol.x, orta_y), govde_son, bos, maxf(kalinlik * 0.85, 1.0), true)
	tuval.draw_colored_polygon(PackedVector2Array([
		uc,
		govde_son + Vector2(0.0, -bas_yarim),
		govde_son + Vector2(0.0, bas_yarim),
	]), bos)
	var hat := ana
	hat.a = 0.34 * alfa
	var hat_kalinlik: float = maxf(kalinlik * 0.07, 1.2)
	tuval.draw_line(Vector2(sol.x, orta_y - yarim), Vector2(govde_son.x, orta_y - yarim), hat, hat_kalinlik, true)
	tuval.draw_line(Vector2(sol.x, orta_y + yarim), Vector2(govde_son.x, orta_y + yarim), hat, hat_kalinlik, true)
	tuval.draw_line(Vector2(govde_son.x, orta_y - bas_yarim), uc, hat, hat_kalinlik, true)
	tuval.draw_line(Vector2(govde_son.x, orta_y + bas_yarim), uc, hat, hat_kalinlik, true)

	# Dolu kısım: kuyruktan `d` noktasına kadar tam parlak gövde + hale + parlak iç çekirdek.
	var dolu_en: float = uzunluk * d
	var dolu_son_x: float = minf(sol.x + dolu_en, govde_son.x)
	var dolu := ana
	dolu.a = alfa
	if isima > 0.0 and dolu_son_x > sol.x + 1.0:
		var hale := parilti
		hale.a = 0.45 * isima * alfa
		Isima.cizgi(tuval, sol, Vector2(dolu_son_x, orta_y), hale, kalinlik * 2.6)
	if dolu_en > 1.0:
		tuval.draw_line(sol, Vector2(dolu_son_x, orta_y), dolu, kalinlik, true)
	var ic := cekirdek
	ic.a = 0.75 * alfa
	if dolu_son_x > sol.x + kalinlik * 0.5:
		tuval.draw_line(Vector2(sol.x + kalinlik * 0.22, orta_y), Vector2(dolu_son_x, orta_y),
			ic, maxf(kalinlik * 0.30, 1.0), true)
	# Kayan beyaz parıltı (glint) yalnızca dolu kısmın içinde.
	if dolu_en > 1.0:
		var kayma: float = fmod(zaman * PARILTI_HIZ, 1.6)
		if kayma <= 1.0:
			var p1: Vector2 = Vector2(sol.x + dolu_en * maxf(kayma - 0.14, 0.0), orta_y)
			var p2: Vector2 = Vector2(sol.x + dolu_en * minf(kayma + 0.14, 1.0), orta_y)
			var glint := Color(1.0, 1.0, 1.0, 0.92 * alfa * sin(kayma * PI))
			tuval.draw_line(p1, p2, glint, kalinlik * 0.7, true)
	# Ok başı yalnız dolum 1.0 olunca tam parlar.
	if d >= 0.999:
		if isima > 0.0:
			var bas_hale := parilti
			bas_hale.a = 0.55 * isima * alfa
			Isima.parilti(tuval, uc, kalinlik * 2.4, bas_hale)
		tuval.draw_colored_polygon(PackedVector2Array([
			uc,
			govde_son + Vector2(0.0, -bas_yarim),
			govde_son + Vector2(0.0, bas_yarim),
		]), dolu)

	# Yıldız kıvılcımları: dolum oranına ulaşmayan küçük ve sönük; ulaşan tam boy, yanıp söner.
	var yanan: int = yanan_yildiz_sayisi(d)
	var yildiz_yaricap: float = kalinlik * YATAY_YILDIZ_ORANI
	for i in YILDIZ_ORANLARI.size():
		var oran: float = YILDIZ_ORANLARI[i]
		var yon: float = -1.0 if i % 2 == 0 else 1.0
		var merkez := Vector2(sol.x + uzunluk * oran, orta_y + yon * kalinlik * YATAY_YILDIZ_UZAKLIK)
		var renk: Color = cekirdek if i % 2 == 0 else parilti.lerp(Color.WHITE, 0.5)
		if i >= yanan:
			renk.a = 0.25 * alfa
			yildiz_ciz(tuval, merkez, yildiz_yaricap * 0.55, renk)
			continue
		var evre: float = fmod(zaman * YILDIZ_HIZ / TAU + float(i) * 0.37, 1.0)
		var parlak: float = 0.55 + 0.45 * sin(evre * TAU)
		renk.a = parlak * alfa
		var buyume := 1.0
		var gecen: float = evre * TAU / YILDIZ_HIZ
		if gecen < YATAY_SONME:
			buyume = 1.0 + 0.6 * sin(gecen / YATAY_SONME * PI)
		if isima > 0.0:
			var yildiz_hale := Color(renk.r, renk.g, renk.b, 0.35 * parlak * isima * alfa)
			Isima.parilti(tuval, merkez, yildiz_yaricap * 2.2 * buyume, yildiz_hale)
		yildiz_ciz(tuval, merkez, yildiz_yaricap * buyume, renk)

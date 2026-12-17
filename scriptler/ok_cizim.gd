class_name OkCizim

# 12 ok görünümü: 1 klasik başlangıç ("kalp") + 6 zıt/Nemesis ok (su, sonik, glitch, karadelik, gunes, diken)
# + 5 tematik ok (alev, kristal, reaktor, nova, hilal). Tüm stiller renk bilgisini (kademe 1..4 / beyaz) %100 korur.
# Çizim yerel koordinattadır: ok ucu (0, 0), gövde -X yönüne (kuyruk = -uzunluk) uzanır.

const VARSAYILAN: String = "kalp"
const ZIT_OKLAR: Array[String] = ["su", "sonik", "glitch", "karadelik", "gunes", "diken"]
const SIRA: Array[String] = [
	"kalp", "igne",
	"su", "sonik", "glitch", "karadelik", "gunes", "diken",
	"alev", "kristal", "reaktor", "nova", "hilal", "mizrak",
]
const FIYATLAR: Dictionary = {
	"kalp": 0, "igne": 5,
	"su": 30, "sonik": 30, "glitch": 40, "karadelik": 40, "gunes": 40, "diken": 30,
	"alev": 10, "kristal": 12, "reaktor": 30, "nova": 30, "hilal": 30, "mizrak": 100,
}
const ISIMA_KATMANI: float = 2.6
# Yeni ok skinlerinin ses kaynağı (PLAN.md §44): eşlenen ad mevcut bir ses dünyasını kullanır.
const SES_KAYNAGI: Dictionary = {"igne": "kalp"}
# Mavi Mızrak kimlik renkleri (gövde hep mavi/camgöbeği kalır; hız kademesinde yalnızca ışığı değişir).
const MIZRAK_DIS: String = "#88FAFF"
const MIZRAK_ORTA: String = "#00C8F2"
const MIZRAK_IC: String = "#005575"
const MIZRAK_OZ: String = "#ECFFFF"


static func gecerli_mi(ad: String) -> bool:
	return SIRA.has(ad)


static func zit_mi(ad: String) -> bool:
	return ZIT_OKLAR.has(ad)


static func fiyat(ad: String) -> int:
	return int(FIYATLAR.get(ad, 0))


static func ceviri_anahtari(ad: String) -> String:
	return "OK_" + ad.to_upper()


static func ciz(tuval: CanvasItem, stil: String, uzunluk: float, kalinlik: float, uc: float,
		renk: Color, isima: float, zaman: float) -> void:
	if uzunluk <= 1.0:
		return
	var kuyruk := Vector2(-uzunluk, 0.0)
	if isima > 0.0:
		var hale := renk
		if stil == "alev":  # Alev topu: düz gövde şeridi yerine başta daha geniş yuvarlak parıltı.
			hale.a = 0.5 * isima
			Isima.parilti(tuval, Vector2(-uc * 0.9, 0.0), uc * 3.0, hale)
		elif stil == "mizrak":  # Adaletin Mızrağı: kuyruğa doğru yumuşak sönen enerji ışığı (sert dikdörtgen kenar yok).
			var h_orta := Color(hale.r, hale.g, hale.b, 0.48 * isima * renk.a)
			var h_sonuk := Color(hale.r, hale.g, hale.b, 0.0)
			Isima.serit(tuval, PackedVector2Array([
				Vector2(-uzunluk * 1.08, 0.0),
				Vector2(-uzunluk * 0.55, 0.0),
				Vector2(-uc * 0.75, 0.0),
				Vector2(uc * 0.12, 0.0),
			]), PackedColorArray([h_sonuk, h_orta, h_orta, h_sonuk]), kalinlik * ISIMA_KATMANI * 2.1, false)
			hale.a = 0.48 * isima * renk.a
			Isima.parilti(tuval, Vector2(-uc * 0.72, 0.0), uc * 2.5, hale)
		else:
			hale.a = 0.45 * isima
			Isima.cizgi(tuval, kuyruk, Vector2.ZERO, hale, kalinlik * ISIMA_KATMANI * 2.2)
			hale.a = 0.40 * isima
			Isima.parilti(tuval, Vector2(-uc * 0.7, 0.0), uc * 2.4, hale)

	match stil:
		"igne":
			_igne_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"su":
			_su_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"sonik":
			_sonik_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"glitch":
			_glitch_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"karadelik":
			_karadelik_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"gunes":
			_gunes_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"diken":
			_diken_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"alev":
			_alev_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"kristal":
			_kristal_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"reaktor":
			_reaktor_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"nova":
			_nova_ciz(tuval, uzunluk, kalinlik, uc, renk, zaman)
		"hilal":
			_hilal_ciz(tuval, uzunluk, kalinlik, uc, renk)
		"mizrak":
			_mizrak_ciz(tuval, uzunluk, kalinlik, uc, renk, isima)
		_:
			_klasik_ciz(tuval, uzunluk, kalinlik, uc, renk)


static func _klasik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk, 0.0), Vector2(-uc, 0.0), renk, kalinlik, true)
	var bas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.4, -uc * 0.8), Vector2(-uc * 1.4, uc * 0.8),
	])
	tuval.draw_colored_polygon(bas, renk)
	tuval.draw_line(Vector2(-uzunluk * 0.85, 0.0), Vector2(-uc * 0.4, 0.0),
		Color(1.0, 1.0, 1.0, 0.65), maxf(kalinlik * 0.34, 1.0), true)


# İğne: ince uzun gövde, dar sivri uç ve kuyrukta küçük halka (PLAN.md §44). Renk kademeden gelir.
static func _igne_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var incelik: float = maxf(kalinlik * 0.45, 1.0)
	# Gövde: kuyruktan uca doğru ince hat.
	tuval.draw_line(Vector2(-uzunluk, 0.0), Vector2(-uc * 1.35, 0.0), renk, incelik, true)
	# Dar sivri uç.
	tuval.draw_colored_polygon(PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.70, -uc * 0.30), Vector2(-uc * 1.70, uc * 0.30),
	]), renk)
	# Kuyrukta küçük halka.
	tuval.draw_arc(Vector2(-uzunluk * 0.97, 0.0), maxf(incelik * 2.0, 2.0), 0.0, TAU, 16,
		renk, maxf(incelik * 0.62, 1.0), true)
	# İnce parlak iç çizgi.
	tuval.draw_line(Vector2(-uzunluk * 0.90, 0.0), Vector2(-uc * 1.50, 0.0),
		Color(1.0, 1.0, 1.0, 0.55), maxf(incelik * 0.38, 0.8), true)


# --- 6 Zıt (Nemesis) Ok ---

static func _su_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# Akışkan su damlası silüeti (önde dolgun kavis, arkaya süzülen kuyruk).
	var pts := PackedVector2Array()
	var n: int = 12
	var p0 := Vector2.ZERO
	var p1 := Vector2(-uc * 0.25, -uc * 0.72)
	var p2 := Vector2(-uc * 1.15, -uc * 0.76)
	var p3 := Vector2(-uzunluk * 0.98, 0.0)
	for i in n + 1:
		var t: float = float(i) / float(n)
		pts.append(_bezier(p0, p1, p2, p3, t))
	for i in range(n - 1, 0, -1):
		var t: float = float(i) / float(n)
		var b := _bezier(p0, p1, p2, p3, t)
		pts.append(Vector2(b.x, -b.y))
	tuval.draw_colored_polygon(pts, renk)
	# Parlak sıvı ışık yansıması + arkada süzülen su damlacıkları.
	tuval.draw_line(Vector2(-uc * 0.28, -uc * 0.26), Vector2(-uc * 1.15, -uc * 0.16),
		Color(1.0, 1.0, 1.0, 0.85), maxf(kalinlik * 0.34, 1.2), true)
	tuval.draw_circle(Vector2(-uc * 0.18, -uc * 0.10), maxf(kalinlik * 0.22, 1.1), Color.WHITE)
	for k in 3:
		var ph: float = fposmod(zaman * 2.4 + float(k) * 0.33, 1.0)
		var dx: float = -uc * 1.1 - ph * uzunluk * 0.9
		var dy: float = (1.0 if k % 2 == 0 else -1.0) * (kalinlik * 0.85 + sin(ph * PI) * kalinlik * 0.55)
		var dc := renk
		dc.a = (1.0 - ph) * 0.85
		tuval.draw_circle(Vector2(dx, dy), maxf(kalinlik * 0.34 * (1.0 - ph * 0.4), 1.2), dc)


static func _sonik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# 3 iç içe titreşen ses dalgası yayı + ortada frekans çizgisi.
	for k in 3:
		var ox: float = -float(k) * uc * 0.58
		var rr: float = uc * (0.54 + float(k) * 0.30)
		var nab: float = 1.0 + 0.08 * sin(zaman * 22.0 - float(k) * 1.4)
		var c: Color = Color.WHITE if k == 0 else renk
		tuval.draw_arc(Vector2(ox - rr * 0.45, 0.0), rr * nab, -0.78, 0.78, 12, c,
			maxf(kalinlik * (0.78 - float(k) * 0.14), 1.5), true)
	var omurga := PackedVector2Array()
	for i in 9:
		var u: float = float(i) / 8.0
		var x: float = -uc * 0.28 - u * uzunluk * 0.82
		var y: float = (1.0 if i % 2 == 0 else -1.0) * kalinlik * 0.48 * sin(u * PI) * sin(zaman * 28.0)
		omurga.append(Vector2(x, y))
	tuval.draw_polyline(omurga, renk, maxf(kalinlik * 0.55, 1.5), true)


static func _glitch_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	var tit: float = 1.0 if sin(zaman * 34.0) > 0.3 else -1.0
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.62, -uc * 0.76), Vector2(-uc * 0.62, -kalinlik * 0.48),
		Vector2(-uzunluk * 0.88, -kalinlik * 0.48), Vector2(-uzunluk * 0.88, kalinlik * 0.48),
		Vector2(-uc * 0.62, kalinlik * 0.48), Vector2(-uc * 0.62, uc * 0.76),
	])
	# Beyaz kaymış glitch yankısı.
	var yanki := PackedVector2Array()
	yanki.resize(govde.size())
	var kay := Vector2(tit * kalinlik * 0.35, -tit * kalinlik * 0.28)
	for i in govde.size():
		yanki[i] = govde[i] + kay
	tuval.draw_colored_polygon(yanki, Color(1.0, 1.0, 1.0, 0.42))
	tuval.draw_colored_polygon(govde, renk)
	# Arkada kırık piksel blokları.
	for k in 3:
		var bx: float = -uzunluk * 0.92 - float(k) * uzunluk * 0.22
		var by: float = (1.0 if k % 2 == 0 else -1.0) * kalinlik * 0.48 * tit
		var pc := renk
		pc.a = 0.8 - float(k) * 0.2
		tuval.draw_rect(Rect2(Vector2(bx - kalinlik * 0.5, by - kalinlik * 0.35), Vector2(kalinlik, kalinlik * 0.7)), pc)


static func _karadelik_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	# Dışı parlak kademe renginde, içi simsiyah boşluk çekirdekli mızrak.
	var dis := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.92, -uc * 0.78), Vector2(-uzunluk, 0.0), Vector2(-uc * 0.92, uc * 0.78),
	])
	tuval.draw_colored_polygon(dis, renk)
	var ic := PackedVector2Array([
		Vector2(-uc * 0.26, 0.0), Vector2(-uc * 0.88, -uc * 0.46), Vector2(-uzunluk * 0.78, 0.0), Vector2(-uc * 0.88, uc * 0.46),
	])
	tuval.draw_colored_polygon(ic, Color("#050510"))
	var kapali := ic.duplicate()
	kapali.append(ic[0])
	tuval.draw_polyline(kapali, Color(1.0, 1.0, 1.0, 0.80), maxf(kalinlik * 0.20, 1.0), true)
	# Etrafında dönen eğik olay ufku halkası.
	var m := Vector2(-uc * 0.78, 0.0)
	var halka := PackedVector2Array()
	var ang: float = zaman * 3.5
	for i in 17:
		var a: float = TAU * float(i) / 16.0
		halka.append(m + Vector2(cos(a) * uc * 0.65, sin(a) * uc * 0.24).rotated(ang))
	tuval.draw_polyline(halka, renk, maxf(kalinlik * 0.26, 1.2), true)


static func _gunes_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.72, -uc * 0.42), Vector2(-uc * 0.55, -uc * 0.94),
		Vector2(-uc * 1.02, -uc * 0.45), Vector2(-uzunluk, -kalinlik * 0.30), Vector2(-uzunluk, kalinlik * 0.30),
		Vector2(-uc * 1.02, uc * 0.45), Vector2(-uc * 0.55, uc * 0.94), Vector2(-uc * 0.72, uc * 0.42),
	])
	tuval.draw_colored_polygon(govde, renk)
	tuval.draw_line(Vector2(-uc * 0.15, 0.0), Vector2(-uzunluk * 0.88, 0.0), Color.WHITE, maxf(kalinlik * 0.45, 1.3), true)
	tuval.draw_circle(Vector2(-uc * 0.72, 0.0), maxf(uc * 0.22, 1.5), Color.WHITE)


static func _diken_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var govde := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 1.35, -uc * 0.84), Vector2(-uc * 0.95, -kalinlik * 0.36),
		Vector2(-uzunluk * 0.52, -kalinlik * 0.36), Vector2(-uzunluk * 0.64, -uc * 0.54),
		Vector2(-uzunluk * 0.68, -kalinlik * 0.30), Vector2(-uzunluk, -kalinlik * 0.26),
		Vector2(-uzunluk * 0.88, 0.0), Vector2(-uzunluk, kalinlik * 0.26),
		Vector2(-uzunluk * 0.68, kalinlik * 0.30), Vector2(-uzunluk * 0.64, uc * 0.54),
		Vector2(-uzunluk * 0.52, kalinlik * 0.36), Vector2(-uc * 0.95, kalinlik * 0.36),
		Vector2(-uc * 1.35, uc * 0.84),
	])
	tuval.draw_colored_polygon(govde, renk)
	tuval.draw_line(Vector2(-uc * 0.12, 0.0), Vector2(-uzunluk * 0.85, 0.0),
		Color(1.0, 1.0, 1.0, 0.72), maxf(kalinlik * 0.24, 1.0), true)


# --- 5 Tematik Ok ---

# Alev topu: önde yuvarlak baş, arkaya titreyerek incelen alev kuyruğu; üç katman (dış = kademe rengi,
# orta = açık ton, iç = beyaz çekirdek). Ok ucu (0, 0) başın ön kenarıdır.
static func _alev_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	var r: float = uc * 0.82
	var dis: Color = renk
	var orta: Color = renk.lerp(Color.WHITE, 0.5)
	if renk.s < 0.15:  # Beyaz ok: açık ton görünmez, katmanlar saydamlıkla ayrılır.
		dis.a *= 0.42
		orta.a *= 0.75
	tuval.draw_colored_polygon(_alev_topu(Vector2(-r, 0.0), r, uzunluk, zaman, 0.0), dis)
	tuval.draw_colored_polygon(_alev_topu(Vector2(-r * 1.08, 0.0), r * 0.66, uzunluk * 0.66, zaman, 1.7), orta)
	tuval.draw_colored_polygon(_alev_topu(Vector2(-r * 1.12, 0.0), r * 0.36, uzunluk * 0.34, zaman, 3.1),
		Color(1.0, 1.0, 1.0, 0.92))


# Alev topu silüeti: merkez c'deki r yarıçaplı ön yarım daire + c'den geriye (toplam boy) uzanan kuyruk.
static func _alev_topu(c: Vector2, r: float, boy: float, zaman: float, faz: float) -> PackedVector2Array:
	var adim: int = 12
	var kuyruk_boy: float = maxf(boy - r, r)
	var ust := PackedVector2Array()
	var alt := PackedVector2Array()
	for i in adim + 1:
		var t: float = float(i) / float(adim)  # 0 = baş, 1 = kuyruk ucu
		var x: float = c.x - t * kuyruk_boy
		var eksen: float = sin(zaman * 10.0 + t * 6.0 + faz) * r * 0.28 * t
		var dil: float = 1.0 + 0.16 * sin(t * PI * 3.0 - zaman * 9.0 + faz)
		var w: float = r * pow(1.0 - t, 0.75) * dil
		var tit_u: float = sin(zaman * 16.0 + t * 10.0 + faz) * r * 0.16 * t
		var tit_a: float = sin(zaman * 14.0 + t * 11.0 + faz + 1.3) * r * 0.16 * t
		ust.append(Vector2(x, c.y + eksen - maxf(w + tit_u, 0.0)))
		alt.append(Vector2(x, c.y + eksen + maxf(w + tit_a, 0.0)))
	var noktalar := PackedVector2Array()
	for i in range(adim, -1, -1):  # Üst kenar: kuyruk ucundan başa.
		noktalar.append(ust[i])
	for j in range(1, 12):  # Ön yarım daire: üstten öne, alta.
		var a: float = -PI * 0.5 + PI * float(j) / 12.0
		noktalar.append(c + Vector2.from_angle(a) * r)
	for i in range(0, adim):  # Alt kenar: baştan kuyruğa (uç tekrarlanmaz).
		noktalar.append(alt[i])
	return noktalar


static func _kristal_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	var elmas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.96, -uc * 0.64), Vector2(-uzunluk * 0.96, 0.0), Vector2(-uc * 0.96, uc * 0.64),
	])
	tuval.draw_colored_polygon(elmas, renk)
	var ust_faset := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.96, -uc * 0.64), Vector2(-uzunluk * 0.86, 0.0),
	])
	tuval.draw_colored_polygon(ust_faset, Color(1.0, 1.0, 1.0, 0.35))
	tuval.draw_line(Vector2.ZERO, Vector2(-uzunluk * 0.90, 0.0), Color(1.0, 1.0, 1.0, 0.85), maxf(kalinlik * 0.22, 1.0), true)


static func _reaktor_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk * 0.95, 0.0), Vector2(-kalinlik * 0.5, 0.0), renk, kalinlik * 1.45, true)
	tuval.draw_circle(Vector2(-kalinlik * 0.5, 0.0), kalinlik * 0.72, renk)
	tuval.draw_line(Vector2(-uc * 0.55, -uc * 0.56), Vector2(-uzunluk * 0.72, -uc * 0.56), renk, maxf(kalinlik * 0.36, 1.2), true)
	tuval.draw_line(Vector2(-uc * 0.55, uc * 0.56), Vector2(-uzunluk * 0.72, uc * 0.56), renk, maxf(kalinlik * 0.36, 1.2), true)
	tuval.draw_line(Vector2(-uzunluk * 0.78, 0.0), Vector2(-kalinlik * 0.4, 0.0), Color.WHITE, maxf(kalinlik * 0.56, 1.4), true)


static func _nova_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color, zaman: float) -> void:
	var kuyruk := PackedVector2Array([
		Vector2(-uc * 0.3, -kalinlik * 0.45), Vector2(-uzunluk * 1.04, 0.0), Vector2(-uc * 0.3, kalinlik * 0.45),
	])
	tuval.draw_colored_polygon(kuyruk, renk)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.48, 0.0), uc * 0.88, renk)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.48, 0.0), uc * 0.46, Color(1.0, 1.0, 1.0, 0.95))
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uzunluk * 0.92, sin(zaman * 12.0) * kalinlik * 0.7), uc * 0.26, Color(1.0, 1.0, 1.0, 0.78))


static func _hilal_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float, renk: Color) -> void:
	tuval.draw_line(Vector2(-uzunluk, 0.0), Vector2(-uc * 0.4, 0.0), renk, kalinlik * 0.88, true)
	var bas := PackedVector2Array([
		Vector2.ZERO, Vector2(-uc * 0.90, -uc * 0.88), Vector2(-uc * 1.45, -uc * 0.95),
		Vector2(-uc * 0.95, 0.0), Vector2(-uc * 1.45, uc * 0.95), Vector2(-uc * 0.90, uc * 0.88),
	])
	tuval.draw_colored_polygon(bas, renk)
	var tuy_k: float = maxf(kalinlik * 0.52, 1.3)
	tuval.draw_line(Vector2(-uzunluk * 0.82, 0.0), Vector2(-uzunluk * 1.14, -uc * 0.58), renk, tuy_k, true)
	tuval.draw_line(Vector2(-uzunluk * 0.82, 0.0), Vector2(-uzunluk * 1.14, uc * 0.58), renk, tuy_k, true)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 0.45, 0.0), uc * 0.34, Color(1.0, 1.0, 1.0, 0.90))


# Epik Mavi Mızrak: gövde her zaman ikonik camgöbeği/mavi paletini korur; hız kademesiyle
# (siradaki_ok_1..4) yalnızca dış ışığı ve enerji parıltısı renk değiştirir.
static func _mizrak_ciz(tuval: CanvasItem, uzunluk: float, kalinlik: float, uc: float,
		renk: Color, isima: float) -> void:
	var a: float = renk.a
	var dis_renk := Color(MIZRAK_DIS, a)
	var orta_renk := Color(MIZRAK_ORTA, a)
	var ic_renk := Color(MIZRAK_IC, a)
	var oz_renk := Color(MIZRAK_OZ, a)
	if isima > 0.0:
		var par := renk
		par.a = 0.48 * isima * a
		Isima.parilti(tuval, Vector2(-uc * 1.15, 0.0), uc * 1.35, par)
	var sap_y: float = maxf(kalinlik * 0.30, 1.5)
	var boyun_y: float = sap_y * 1.75
	var dis_poly := PackedVector2Array([
		Vector2.ZERO,
		Vector2(-uc * 1.62, -uc * 0.72),
		Vector2(-uc * 1.12, -boyun_y),
		Vector2(-uc * 1.48, -boyun_y * 1.12),
		Vector2(-uc * 1.72, -sap_y),
		Vector2(-uzunluk * 0.88, -sap_y * 0.72),
		Vector2(-uzunluk * 1.06, 0.0),
		Vector2(-uzunluk * 0.88, sap_y * 0.72),
		Vector2(-uc * 1.72, sap_y),
		Vector2(-uc * 1.48, boyun_y * 1.12),
		Vector2(-uc * 1.12, boyun_y),
		Vector2(-uc * 1.62, uc * 0.72),
	])
	tuval.draw_colored_polygon(dis_poly, dis_renk)
	var sap_m: float = sap_y * 0.56
	var boyun_m: float = boyun_y * 0.65
	var orta_poly := PackedVector2Array([
		Vector2(-uc * 0.16, 0.0),
		Vector2(-uc * 1.38, -uc * 0.50),
		Vector2(-uc * 1.00, -boyun_m),
		Vector2(-uc * 1.56, -sap_m),
		Vector2(-uzunluk * 0.94, -sap_m * 0.65),
		Vector2(-uzunluk * 1.02, 0.0),
		Vector2(-uzunluk * 0.94, sap_m * 0.65),
		Vector2(-uc * 1.56, sap_m),
		Vector2(-uc * 1.00, boyun_m),
		Vector2(-uc * 1.38, uc * 0.50),
	])
	tuval.draw_colored_polygon(orta_poly, orta_renk)
	var ic_poly := PackedVector2Array([
		Vector2(-uc * 0.30, 0.0),
		Vector2(-uc * 1.14, -uc * 0.30),
		Vector2(-uc * 0.92, 0.0),
		Vector2(-uc * 1.14, uc * 0.30),
	])
	tuval.draw_colored_polygon(ic_poly, ic_renk)
	tuval.draw_line(Vector2(-uzunluk * 0.86, 0.0), Vector2(-uc * 0.12, 0.0), oz_renk, maxf(sap_y * 0.42, 1.1), true)
	MaviOkCizim.yildiz_ciz(tuval, Vector2(-uc * 1.18, 0.0), uc * 0.30, Color(oz_renk.r, oz_renk.g, oz_renk.b, 0.92 * a))


static func _bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3

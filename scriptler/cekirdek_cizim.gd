class_name CekirdekCizim

# 6 merkez çekirdek görünümünün (skin) canlı, özel ölüm (bitiş) ve "Ama reddetti" tamir çizimleri.
# Tüm görseller saf GDScript 2D vektör çizimi (_draw + Isima) ile üretilir; PNG yoktur.
# Kimlik renkleri skin'e aittir (temadan bağımsız); Parlama Kapalı moduyla uyumludur.

const VARSAYILAN: String = "kristal"
const SIRA: Array[String] = ["kristal", "inci", "kalp", "alev", "reaktor", "prizma", "nova", "hilal", "gozcu", "karadelik", "ruh"]
const FIYATLAR: Dictionary = {
	"kristal": 0, "inci": 5, "kalp": 15, "alev": 35, "reaktor": 45,
	"prizma": 50, "nova": 60, "hilal": 60, "gozcu": 70, "karadelik": 85, "ruh": 150,
}
const NABIZ_HIZLARI: Array[float] = [0.9, 1.25, 1.65, 2.15]  # Hız kademesi 1..4 için nabız frekansı.
# Yeni çekirdek skinlerinin ses kaynağı (PLAN.md §44): eşlenen ad mevcut ses dünyasını kullanır.
# "ruh" kendi sesler/cekirdek/ruh/arka_1..4.ogg dosyalarını çalar.
const SES_KAYNAGI: Dictionary = {
	"inci": "kristal", "prizma": "kristal", "gozcu": "hilal", "karadelik": "nova",
}
# İnci skininin kendi kimlik renkleri (CLAUDE.md deri istisnası): inci beyazı, pembe yansıma, gölge.
const INCI_GOVDE: String = "#F4EEE6"
const INCI_YANSIMA: String = "#FFC9D9"
const INCI_GOLGE: String = "#B9AFC9"
const INCI_SONUK: String = "#23202B"
# Prizma, Gözcü ve Karadelik kimlik renkleri (CLAUDE.md deri istisnası).
const PRIZMA_CAMGOBEGI: String = "#38BDF8"
const PRIZMA_MOR: String = "#A78BFA"
const PRIZMA_PEMBE: String = "#F472B6"
const PRIZMA_ALTIN: String = "#FACC15"
const GOZCU_KOYU: String = "#064E3B"
const GOZCU_IRIS: String = "#10B981"
const GOZCU_KENAR: String = "#6EE7B7"
const GOZCU_BEBEK: String = "#022C22"
const KARADELIK_UFUK: String = "#07040F"
const KARADELIK_MOR: String = "#C084FC"
const KARADELIK_TURUNCU: String = "#FB923C"
const KARADELIK_FOTON: String = "#F5D0FE"
# Reaktör yörünge halkaları: [dönüş hızı, faz, yarı eksen x, yarı eksen y (r oranı), düğüm hızı].
# Üçüncü halka 2026-12-18'de eklendi (daha basık ve geniş, yavaş).
const REAKTOR_HALKALAR: Array = [
	[1.1, 0.0, 1.12, 0.48, 3.0],
	[-1.5, PI * 0.5, 1.12, 0.48, -3.0],
	[0.7, PI * 0.25, 1.26, 0.30, 2.2],
]
# Yeşil Ruh (9x8 düşük çözünürlüklü piksel kalp) kimlik renkleri ve ızgarası (CLAUDE.md deri istisnası).
const RUH_ANA: String = "#46FF18"
const RUH_KOYU: String = "#159908"
const RUH_PIKSEL_SATIRLAR: Array[String] = [
	".XX...XX.",
	"XXXX.XXXX",
	"XXXXXXXXX",
	"XXXXXXXXX",
	".XXXXXXX.",
	"..XXXXX..",
	"...XXX...",
	"....X....",
]
const RUH_CATLAK_BOLME: Array[int] = [4, 4, 4, 5, 4, 4, 5, 4]


static func gecerli_mi(ad: String) -> bool:
	return SIRA.has(ad)


static func fiyat(ad: String) -> int:
	return int(FIYATLAR.get(ad, 0))


static func ceviri_anahtari(ad: String) -> String:
	return "SKIN_" + ad.to_upper()


static func nabiz_hizi(kademe: int) -> float:
	return NABIZ_HIZLARI[clampi(kademe, 1, 4) - 1]


# Çift vuruşlu (lub-dub) canlı çekirdek nabzı (0..~1.6).
static func nabiz(zaman: float, kademe: int = 1) -> float:
	var evre: float = fposmod(zaman * nabiz_hizi(kademe), 1.0)
	var v1: float = exp(-pow((evre - 0.12) / 0.065, 2.0))
	var v2: float = 0.62 * exp(-pow((evre - 0.29) / 0.075, 2.0))
	return v1 + v2


static func ana_renk(skin: String) -> Color:
	match skin:
		"inci":
			return Color(INCI_GOVDE)
		"prizma":
			return Color(PRIZMA_CAMGOBEGI)
		"gozcu":
			return Color(GOZCU_IRIS)
		"karadelik":
			return Color(KARADELIK_MOR)
		"ruh":
			return Color(RUH_ANA)
		"alev":
			return Tema.renk("siradaki_ok_3")
		"kristal":
			return Tema.renk("mavi_ok")
		"reaktor":
			return Tema.renk("kalkan")
		"nova":
			return Tema.renk("siradaki_ok_2")
		"hilal":
			return Tema.renk("mavi_ok_parilti")
		_:
			return Tema.renk("kalp")


static func _kubik_bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3


# Alt ucu sivri olmayan, yumuşak kavisli ve tamamen simetrik cam kalp silüeti.
static func kalp_noktalari(merkez: Vector2, yaricap: float, segment_adimi: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var ust := Vector2(0.0, -0.44 * yaricap)
	var sag := Vector2(1.02 * yaricap, -0.20 * yaricap)
	var alt := Vector2(0.0, 0.94 * yaricap)
	var sol := Vector2(-1.02 * yaricap, -0.20 * yaricap)
	var parcalar: Array = [
		[ust, Vector2(0.28, -1.06) * yaricap, Vector2(1.10, -0.94) * yaricap, sag],
		[sag, Vector2(0.96, 0.36) * yaricap, Vector2(0.42, 0.92) * yaricap, alt],
		[alt, Vector2(-0.42, 0.92) * yaricap, Vector2(-0.96, 0.36) * yaricap, sol],
		[sol, Vector2(-1.10, -0.94) * yaricap, Vector2(-0.28, -1.06) * yaricap, ust],
	]
	for p: Array in parcalar:
		for i in segment_adimi:
			var t: float = float(i) / float(segment_adimi)
			pts.append(merkez + _kubik_bezier(p[0], p[1], p[2], p[3], t))
	return pts


# Seçili çekirdeğin canlı oyun/menü görünümünü çizer.
static func ciz(tuval: CanvasItem, skin: String, merkez: Vector2, yaricap: float, zaman: float,
		kademe: int = 1, uyari: float = 0.0, olcek_carpani: float = 1.0) -> void:
	var r: float = yaricap * olcek_carpani
	if r <= 0.5:
		return
	var isima: float = Tema.efekt("isima")
	var nab: float = nabiz(zaman, kademe)
	if uyari > 0.0 and isima > 0.0:
		var u_hale: Color = ana_renk(skin)
		u_hale.a = 0.85 * uyari * isima
		Isima.parilti(tuval, merkez, r * 2.5, u_hale)
	match skin:
		"inci":
			_inci_ciz(tuval, merkez, r, nab, isima, uyari)
		"prizma":
			_prizma_ciz(tuval, merkez, r, zaman, kademe, nab, isima, uyari)
		"gozcu":
			_gozcu_ciz(tuval, merkez, r, zaman, kademe, nab, isima, uyari)
		"karadelik":
			_karadelik_ciz(tuval, merkez, r, zaman, kademe, nab, isima, uyari)
		"alev":
			_alev_ciz(tuval, merkez, r, zaman, kademe, nab, isima, uyari)
		"ruh":
			_ruh_ciz(tuval, merkez, r, nab, isima, uyari)
		"kristal":
			_kristal_ciz(tuval, merkez, r, zaman, nab, isima, uyari)
		"reaktor":
			_reaktor_ciz(tuval, merkez, r, zaman, kademe, nab, isima, uyari)
		"nova":
			_nova_ciz(tuval, merkez, r, zaman, nab, isima, uyari)
		"hilal":
			_hilal_ciz(tuval, merkez, r, zaman, nab, isima, uyari)
		_:
			_kalp_ciz(tuval, merkez, r, nab, isima, uyari)


# --- Canlı çekirdek çizimleri ---

static func _kalp_ciz(tuval: CanvasItem, merkez: Vector2, r: float, nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.055)
	var ana: Color = Tema.renk("kalp").lerp(Tema.renk("yazi"), 0.42 * uyari)
	var koyu: Color = ana.darkened(0.32)
	var parlak: Color = ana.lerp(Color.WHITE, 0.45)
	if isima > 0.0:
		var hale := ana
		hale.a = (0.46 + 0.12 * nab) * isima
		Isima.parilti(tuval, merkez, s * (2.45 + nab * 0.30), hale)

	# Katmanlı cam derinliği: koyu dış gövde -> canlı ana gövde -> sıcak iç parlama.
	var dis_pts: PackedVector2Array = kalp_noktalari(merkez, s, 16)
	tuval.draw_colored_polygon(dis_pts, koyu)
	var orta_pts: PackedVector2Array = kalp_noktalari(merkez + Vector2(-0.04, -0.05) * s, s * 0.90, 14)
	tuval.draw_colored_polygon(orta_pts, ana)
	var ic_pts: PackedVector2Array = kalp_noktalari(merkez + Vector2(-0.12, -0.14) * s, s * 0.62, 12)
	tuval.draw_colored_polygon(ic_pts, parlak)
	if isima > 0.0:
		var cam_isik := Color(1.0, 0.92, 0.96, 0.58 * isima)
		Isima.parilti(tuval, merkez + Vector2(-0.22, -0.28) * s, s * 0.62, cam_isik)

	# Sol üst lobda cam ışık yansıması (yay + nokta) ve alt kaviste ince geri yansıma.
	var yansima_renk := Color(1.0, 1.0, 1.0, 0.78)
	tuval.draw_arc(merkez + Vector2(-0.42, -0.30) * s, 0.33 * s, PI * 1.05, PI * 1.52, 12,
		yansima_renk, maxf(s * 0.115, 2.0), true)
	tuval.draw_circle(merkez + Vector2(-0.68, -0.02) * s, maxf(s * 0.06, 1.4), Color(1.0, 1.0, 1.0, 0.84))
	tuval.draw_arc(merkez + Vector2(0.0, 0.56) * s, 0.32 * s, PI * 0.22, PI * 0.78, 10,
		Color(1.0, 0.84, 0.92, 0.36), maxf(s * 0.055, 1.3), true)

	# Yumuşak dış kenar çerçevesi.
	_kapali_kenar(tuval, dis_pts, Color(1.0, 0.86, 0.93, 0.58), maxf(s * 0.045, 1.3))


# İnci: yuvarlak inci gövde, sol üstte pembe yansıma, ince ışıyan kenar; nabızla atar (PLAN.md §44).
static func _inci_ciz(tuval: CanvasItem, merkez: Vector2, r: float, nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.045)
	var govde: Color = Color(INCI_GOVDE).lerp(Color.WHITE, 0.35 * uyari)
	var golge: Color = Color(INCI_GOLGE)
	var yansima: Color = Color(INCI_YANSIMA)
	if isima > 0.0:
		var hale := yansima
		hale.a = (0.36 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, s * 2.3, hale)
	# Alt sağda yumuşak gölge, üstünde inci gövdesi.
	tuval.draw_circle(merkez + Vector2(0.07, 0.11) * s, s * 0.98, Color(golge, 0.55))
	tuval.draw_circle(merkez, s, govde)
	# Sol üstte pembe yansıma elipsi ve küçük beyaz parlak nokta.
	var elips := PackedVector2Array()
	for i in 24:
		var a: float = TAU * float(i) / 24.0
		elips.append(merkez + Vector2(-0.32, -0.36) * s + Vector2(cos(a) * 0.30, sin(a) * 0.17) * s)
	tuval.draw_colored_polygon(elips, Color(yansima, 0.82))
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2(-0.45, -0.55) * s, s * 0.16, Color(1.0, 1.0, 1.0, 0.9))
	tuval.draw_arc(merkez, s * 0.99, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.58), maxf(s * 0.04, 1.2), true)


# İnci ölümü/tamiri: bölünmeden karararak söner (tamirde tekrar aydınlanır).
static func _inci_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, dagilma: float,
		zaman: float, atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p: float = clampf(dagilma, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 2.2)
	var canlilik: float = 1.0 - e
	var s: float = r * atis_olcegi * (1.0 - 0.06 * e)
	var m: Vector2 = merkez + titreme
	var govde: Color = Color(INCI_GOVDE).lerp(Color(INCI_SONUK), e * 0.92)
	var golge: Color = Color(INCI_GOLGE).lerp(Color("#121018"), e * 0.90)
	var yansima: Color = Color(INCI_YANSIMA)
	if isima > 0.0 and canlilik > 0.03:
		var hale := yansima
		hale.a = (0.34 * canlilik + 0.04 * canlilik * sin(zaman * 2.4)) * isima
		Isima.parilti(tuval, m, s * 2.2, hale)
	tuval.draw_circle(m + Vector2(0.07, 0.11) * s, s * 0.98, Color(golge, 0.55))
	tuval.draw_circle(m, s, govde)
	if canlilik > 0.04:
		var elips := PackedVector2Array()
		for i in 24:
			var a: float = TAU * float(i) / 24.0
			elips.append(m + Vector2(-0.32, -0.36) * s + Vector2(cos(a) * 0.30, sin(a) * 0.17) * s)
		tuval.draw_colored_polygon(elips, Color(yansima, 0.82 * canlilik))
		MaviOkCizim.yildiz_ciz(tuval, m + Vector2(-0.45, -0.55) * s, s * 0.16 * canlilik, Color(1.0, 1.0, 1.0, 0.9 * canlilik))
	var kenar: Color = Color(1.0, 1.0, 1.0, 0.58).lerp(Color(0.32, 0.30, 0.40, 0.35), e)
	tuval.draw_arc(m, s * 0.99, 0.0, TAU, 40, kenar, maxf(s * 0.04, 1.2), true)


static func _alev_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float, kademe: int,
		nab: float, isima: float, uyari: float) -> void:
	var hiz: float = nabiz_hizi(kademe)
	var salinim: float = sin(zaman * 4.2 * hiz) * r * 0.06
	var uzama: float = 1.0 + nab * 0.08
	var kirmizi: Color = Tema.renk("siradaki_ok_4").lerp(Color.WHITE, 0.38 * uyari)
	var turuncu: Color = Tema.renk("siradaki_ok_3").lerp(Color.WHITE, 0.32 * uyari)
	var altin: Color = Tema.renk("siradaki_ok_2").lerp(Color.WHITE, 0.25 * uyari)
	if isima > 0.0:
		var hale := turuncu
		hale.a = (0.48 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, r * 2.45, hale)

	var dis := _olcekle(merkez, PackedVector2Array([
		Vector2(salinim, -r * 1.18), Vector2(r * 0.56, -r * 0.36), Vector2(r * 0.86, r * 0.22),
		Vector2(r * 0.46, r * 0.86), Vector2(0.0, r * 1.0), Vector2(-r * 0.46, r * 0.86),
		Vector2(-r * 0.86, r * 0.22), Vector2(-r * 0.56, -r * 0.36),
	]), Vector2(1.0, uzama))
	var orta := _olcekle(merkez, PackedVector2Array([
		Vector2(salinim * 0.6, -r * 0.72), Vector2(r * 0.46, r * 0.14), Vector2(r * 0.26, r * 0.72),
		Vector2(0.0, r * 0.82), Vector2(-r * 0.26, r * 0.72), Vector2(-r * 0.46, r * 0.14),
	]), Vector2(1.0, uzama))
	var ic := _olcekle(merkez, PackedVector2Array([
		Vector2(0.0, -r * 0.24), Vector2(r * 0.22, r * 0.32), Vector2(0.0, r * 0.62), Vector2(-r * 0.22, r * 0.32),
	]), Vector2(1.0, uzama))

	tuval.draw_colored_polygon(dis, kirmizi)
	_kapali_kenar(tuval, dis, turuncu, maxf(r * 0.055, 1.5))
	tuval.draw_colored_polygon(orta, turuncu)
	_kapali_kenar(tuval, orta, altin, maxf(r * 0.04, 1.2))
	tuval.draw_colored_polygon(ic, Color("#FFF5CC"))


static func _kristal_parcalari(r: float) -> Array:
	var mavi: Color = Tema.renk("mavi_ok")
	var mor: Color = Tema.renk("mavi_ok_parilti")
	var acik: Color = Color("#A9EEFF")
	var ic_renk: Color = Color("#E6FAFF")
	var derin_mavi: Color = Color("#3B6CEB")
	var derin_mor: Color = Color("#4B28A8")
	var top := Vector2(0.0, -r * 1.15)
	var bot := Vector2(0.0, r * 1.15)
	var l_u := Vector2(-r * 0.72, -r * 0.28)
	var r_u := Vector2(r * 0.72, -r * 0.28)
	var l_d := Vector2(-r * 0.58, r * 0.34)
	var r_d := Vector2(r * 0.58, r * 0.34)
	var c_t := Vector2(0.0, -r * 0.38)
	var c_b := Vector2(0.0, r * 0.36)
	var c_l := Vector2(-r * 0.26, 0.0)
	var c_r := Vector2(r * 0.26, 0.0)
	return [
		{ "pts": PackedVector2Array([top, l_u, c_l, c_t]), "renk": acik, "yon": Vector2(-0.70, -0.95), "rot": -0.55 },
		{ "pts": PackedVector2Array([top, c_t, c_r, r_u]), "renk": mavi, "yon": Vector2(0.75, -0.90), "rot": 0.52 },
		{ "pts": PackedVector2Array([l_u, l_d, c_l]), "renk": mavi, "yon": Vector2(-1.15, 0.05), "rot": -0.85 },
		{ "pts": PackedVector2Array([r_u, c_r, r_d]), "renk": mor, "yon": Vector2(1.15, 0.08), "rot": 0.78 },
		{ "pts": PackedVector2Array([l_d, bot, c_b, c_l]), "renk": derin_mavi, "yon": Vector2(-0.68, 0.98), "rot": 0.62 },
		{ "pts": PackedVector2Array([r_d, c_r, c_b, bot]), "renk": derin_mor, "yon": Vector2(0.72, 0.95), "rot": -0.68 },
		{ "pts": PackedVector2Array([c_t, c_l, c_b, c_r]), "renk": ic_renk, "yon": Vector2(0.05, -0.15), "rot": 0.35 },
	]


static func _kristal_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float,
		nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.05)
	var mavi: Color = Tema.renk("mavi_ok")
	var kenar: Color = Tema.renk("mavi_ok_cekirdek")
	if isima > 0.0:
		var hale := mavi
		hale.a = (0.44 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, s * 2.4, hale)
	for p: Dictionary in _kristal_parcalari(s):
		var renk: Color = Color(p["renk"]).lerp(Color.WHITE, 0.40 * uyari)
		tuval.draw_colored_polygon(_kaydir(p["pts"], merkez), renk)
	var dis := _kaydir(PackedVector2Array([
		Vector2(0.0, -s * 1.15), Vector2(-s * 0.72, -s * 0.28), Vector2(-s * 0.58, s * 0.34),
		Vector2(0.0, s * 1.15), Vector2(s * 0.58, s * 0.34), Vector2(s * 0.72, -s * 0.28),
	]), merkez)
	_kapali_kenar(tuval, dis, kenar, maxf(s * 0.055, 1.6))
	var parilti_n: float = 0.5 + 0.5 * sin(zaman * 2.5)
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2(-0.28, -0.58) * s, s * (0.22 + 0.06 * parilti_n), Color(1.0, 1.0, 1.0, 0.88))


static func _reaktor_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float, kademe: int,
		nab: float, isima: float, uyari: float) -> void:
	var hiz: float = nabiz_hizi(kademe)
	var cyan: Color = Tema.renk("kalkan").lerp(Color.WHITE, 0.35 * uyari)
	var pembe: Color = Tema.renk("kalp").lerp(Color.WHITE, 0.45)
	var mor: Color = Tema.renk("mavi_ok_parilti")
	if isima > 0.0:
		var hale := cyan
		hale.a = (0.44 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, r * 2.35, hale)

	# Eğik yörünge halkaları kürenin arkasından geçip önünden döner (derinlik, 2026-12-18): önce arka
	# yarılar, sonra küre, sonra ön yarılar. Arka yarılar biraz sönük ve ince.
	var kalinlik: float = maxf(r * 0.075, 2.0)
	var renkler: Array[Color] = [cyan, pembe, mor.lerp(Color.WHITE, 0.35)]
	for on in [false, true]:
		if on:
			_reaktor_kure_ciz(tuval, merkez, r, nab, cyan, mor)
		for k in REAKTOR_HALKALAR.size():
			var h: Array = REAKTOR_HALKALAR[k]
			var egim: float = zaman * float(h[0]) * hiz + float(h[1])
			var rx: float = r * float(h[2])
			var ry: float = r * float(h[3])
			var renk: Color = renkler[k]
			var kal: float = kalinlik
			if not on:
				renk.a *= 0.55
				kal *= 0.8
			_egik_elips_katmani(tuval, merkez, rx, ry, egim, 0.0, TAU, on, renk, kal, 40, isima * 0.42)
			# Halka üstünde dönen parlak enerji düğümü; kendi yarısındayken çizilir.
			var da: float = zaman * float(h[4])
			if (sin(da) >= 0.0) == on:
				var dugum := merkez + Vector2(cos(da) * rx, sin(da) * ry).rotated(egim)
				var d_renk := Color.WHITE if on else Color(1.0, 1.0, 1.0, 0.5)
				tuval.draw_circle(dugum, maxf(r * (0.085 if on else 0.065), 2.0), d_renk)


static func _reaktor_kure_ciz(tuval: CanvasItem, merkez: Vector2, r: float, nab: float, cyan: Color,
		mor: Color) -> void:
	var cr: float = r * (0.56 + nab * 0.06)
	tuval.draw_circle(merkez, cr, mor.lerp(cyan, 0.35))
	tuval.draw_circle(merkez + Vector2(-0.08, -0.08) * cr, cr * 0.78, cyan)
	tuval.draw_circle(merkez + Vector2(-0.18, -0.18) * cr, cr * 0.45, Color(1.0, 1.0, 1.0, 0.92))
	tuval.draw_arc(merkez, cr, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.72), maxf(r * 0.045, 1.3), true)


static func _yildiz_cokgeni(merkez: Vector2, dis_r: float, ic_r: float, bas_aci: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 8:
		var a: float = bas_aci + float(i) * PI * 0.25
		var rr: float = dis_r if i % 2 == 0 else ic_r
		pts.append(merkez + Vector2(cos(a) * rr, sin(a) * rr))
	return pts


static func _nova_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float,
		nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.07)
	var rot: float = sin(zaman * 0.8) * 0.08
	var altin: Color = Tema.renk("siradaki_ok_2").lerp(Color.WHITE, 0.38 * uyari)
	var turuncu: Color = Tema.renk("siradaki_ok_3").lerp(Color.WHITE, 0.30 * uyari)
	if isima > 0.0:
		var hale := altin
		hale.a = (0.44 + 0.12 * nab) * isima
		Isima.parilti(tuval, merkez, s * 2.55, hale)
	var ara := _yildiz_cokgeni(merkez, s * 0.78, s * 0.26, PI * 0.25 + rot)
	tuval.draw_colored_polygon(ara, turuncu)
	_kapali_kenar(tuval, ara, altin, maxf(s * 0.04, 1.2))
	var ana := _yildiz_cokgeni(merkez, s * 1.18, s * 0.28, rot)
	tuval.draw_colored_polygon(ana, altin)
	_kapali_kenar(tuval, ana, Color("#FFF6D6"), maxf(s * 0.055, 1.5))
	MaviOkCizim.yildiz_ciz(tuval, merkez, s * (0.48 + nab * 0.08), Color(1.0, 1.0, 1.0, 0.96))


static func _hilal_cokgeni(merkez: Vector2, r: float, aci: float) -> PackedVector2Array:
	# Dış ve iç yay, iki çemberin kesişiminde buluşur (uçlar sivri; çokgen kendini kesmez,
	# yoksa üçgenleme her karede başarısız olur).
	var dis_r: float = 0.96
	var ic_r: float = 0.76
	var ic_x: float = 0.36
	var kes_x: float = (dis_r * dis_r - ic_r * ic_r + ic_x * ic_x) / (2.0 * ic_x)
	var kes_y: float = sqrt(maxf(dis_r * dis_r - kes_x * kes_x, 0.0))
	var dis_aci: float = atan2(kes_y, kes_x)
	var ic_aci: float = atan2(kes_y, kes_x - ic_x)
	var pts := PackedVector2Array()
	var n: int = 24
	for i in n + 1:
		var a: float = lerpf(dis_aci, TAU - dis_aci, float(i) / float(n))
		pts.append(merkez + (Vector2(cos(a), sin(a)) * (r * dis_r)).rotated(aci))
	var ic_merkez := Vector2(r * ic_x, 0.0)
	for i in range(1, n):  # Uç noktalar dış yayla ortak; tekrar eklenmez.
		var a: float = lerpf(TAU - ic_aci, ic_aci, float(i) / float(n))
		pts.append(merkez + (ic_merkez + Vector2(cos(a), sin(a)) * (r * ic_r)).rotated(aci))
	return pts


static func _hilal_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float,
		nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.04)
	var mavi: Color = Tema.renk("mavi_ok").lerp(Color.WHITE, 0.35 * uyari)
	var mor: Color = Tema.renk("mavi_ok_parilti").lerp(Color.WHITE, 0.30 * uyari)
	if isima > 0.0:
		var hale := mor
		hale.a = (0.46 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, s * 2.4, hale)
	var rot: float = -0.35 + sin(zaman * 1.1) * 0.08
	var hilal := _hilal_cokgeni(merkez, s, rot)
	tuval.draw_colored_polygon(hilal, mavi.lerp(mor, 0.38))
	var ic_hilal := _hilal_cokgeni(merkez + Vector2(-0.08, -0.06).rotated(rot) * s, s * 0.86, rot)
	tuval.draw_colored_polygon(ic_hilal, mavi.lerp(Color("#E5F8FF"), 0.32))
	_kapali_kenar(tuval, hilal, Color(1.0, 1.0, 1.0, 0.78), maxf(s * 0.045, 1.3))

	# Hilal içinde asılı parlayan yıldız özü + yörüngede dönen küçük kıvılcım.
	var oz := merkez + Vector2(0.26, -0.04) * s
	if isima > 0.0:
		Isima.parilti(tuval, oz, s * 0.65, Color(1.0, 1.0, 1.0, 0.55 * isima))
	MaviOkCizim.yildiz_ciz(tuval, oz, s * (0.34 + nab * 0.07), Color("#FFF6D6"))
	var sa: float = zaman * 1.7
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2(cos(sa), sin(sa)) * (s * 1.05), s * 0.15, Color("#D6F5FF"))


# --- Özel Ölüm (Bitiş Ekranı) Çizimleri ---
# ilerleme: 0 -> 1 (ölüm geçişi; 1 = bitiş ekranında kalan hali), zaman: sürekli akan animasyon saati.
static func olum_ciz(tuval: CanvasItem, skin: String, merkez: Vector2, r: float,
		ilerleme: float, zaman: float, atis_olcegi: float, titreme: Vector2, hale_rengi: Color) -> void:
	var isima: float = Tema.efekt("isima")
	if isima > 0.0 and hale_rengi.a > 0.0:
		var dis_hale := hale_rengi
		dis_hale.a = 0.52 * isima
		Isima.parilti(tuval, merkez, r * 3.6 * atis_olcegi, dis_hale)
	match skin:
		"inci":
			_inci_olum_ciz(tuval, merkez, r, ilerleme, zaman, atis_olcegi, titreme, isima)
		"prizma":
			_prizma_olum_ciz(tuval, merkez, r, ilerleme, zaman, atis_olcegi, titreme, isima)
		"gozcu":
			_gozcu_olum_ciz(tuval, merkez, r, ilerleme, zaman, atis_olcegi, titreme, isima)
		"karadelik":
			_karadelik_olum_ciz(tuval, merkez, r, ilerleme, zaman, atis_olcegi, titreme, isima)
		"alev":
			_alev_olum_ciz(tuval, merkez, r, ilerleme, zaman, isima, 0.0)
		"ruh":
			_ruh_olum_ciz(tuval, merkez, r, ilerleme, atis_olcegi, titreme, isima)
		"kristal":
			_kristal_olum_ciz(tuval, merkez, r, ilerleme, zaman, atis_olcegi, titreme, isima)
		"reaktor":
			_reaktor_olum_ciz(tuval, merkez, r, ilerleme, zaman, titreme, isima, 0.0)
		"nova":
			_nova_olum_ciz(tuval, merkez, r, ilerleme, zaman, isima, false)
		"hilal":
			_hilal_olum_ciz(tuval, merkez, r, ilerleme, zaman, isima)
		_:
			# Kalp ölümünü Kaybetme kendi zikzak yarımlarıyla (ve aşağıda cam parıltısıyla) çizer.
			_kalp_ciz(tuval, merkez + titreme, r * atis_olcegi, 0.0, isima, 0.0)


# --- Özel "Ama Reddetti" Tamir Çizimleri ---
# ayrilma: 1 (dağılmış) -> 0 (birleşti), enerji: 0 -> 1 (birleşmeye doğru artış).
static func tamir_ciz(tuval: CanvasItem, skin: String, merkez: Vector2, r: float,
		ayrilma: float, enerji: float, zaman: float, titreme: Vector2) -> void:
	var isima: float = Tema.efekt("isima")
	if isima > 0.0:
		var par := ana_renk(skin).lerp(Color.WHITE, enerji * 0.72)
		par.a = lerpf(0.30, 0.85, enerji) * isima
		Isima.parilti(tuval, merkez, r * lerpf(2.0, 3.2, enerji), par)
	match skin:
		"inci":
			_inci_olum_ciz(tuval, merkez, r, ayrilma, zaman, 1.0, titreme, isima)
		"prizma":
			_prizma_olum_ciz(tuval, merkez, r, ayrilma, zaman, 1.0, titreme, isima)
		"gozcu":
			_gozcu_olum_ciz(tuval, merkez, r, ayrilma, zaman, 1.0, titreme, isima)
		"karadelik":
			_karadelik_olum_ciz(tuval, merkez, r, ayrilma, zaman, 1.0, titreme, isima)
		"alev":
			_alev_olum_ciz(tuval, merkez, r, ayrilma, zaman, isima, enerji)
		"ruh":
			_ruh_olum_ciz(tuval, merkez, r, ayrilma, 1.0, titreme, isima)
		"kristal":
			_kristal_olum_ciz(tuval, merkez, r, ayrilma, zaman, 1.0, titreme, isima)
		"reaktor":
			_reaktor_olum_ciz(tuval, merkez, r, ayrilma, zaman, titreme, isima, enerji)
		"nova":
			_nova_olum_ciz(tuval, merkez, r, ayrilma, zaman, isima, true)
		"hilal":
			_hilal_olum_ciz(tuval, merkez, r, ayrilma, zaman, isima)
		_:
			_kalp_ciz(tuval, merkez + titreme, r, 0.0, isima, enerji * 0.5)


static func _alev_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, sonme: float,
		zaman: float, isima: float, tamir_enerjisi: float) -> void:
	var p: float = clampf(sonme, 0.0, 1.0)
	var alev_olcek: float
	if tamir_enerjisi > 0.0:
		alev_olcek = pow(1.0 - p, 1.8) * (1.10 - 0.10 * (1.0 - p))
	else:
		alev_olcek = maxf(0.0, (1.0 - p) * (1.0 + 0.16 * sin(p * 30.0)))
	var kor_alfa: float = clampf(p * 1.4, 0.0, 1.0) if tamir_enerjisi <= 0.0 else maxf(1.0 - tamir_enerjisi * 0.55, 0.0)
	var kirmizi: Color = Tema.renk("siradaki_ok_4")
	var turuncu: Color = Tema.renk("siradaki_ok_3")
	var altin: Color = Tema.renk("siradaki_ok_2")

	# Yükselen köz kıvılcımları ve yumuşak duman halkaları.
	var duman_solma: float = 1.0 if tamir_enerjisi <= 0.0 else maxf(1.0 - tamir_enerjisi * 1.35, 0.0)
	if duman_solma > 0.02:
		for i in 8:
			var tohum: float = float(i) * 1.37
			var omur: float = fposmod(zaman * 0.85 + float(i) * 0.22, 1.2) / 1.2
			var ex: float = sin(tohum * 3.0 + omur * 5.0) * r * (0.25 + omur * 0.55)
			var ey: float = r * 0.55 - omur * r * 2.4
			var a: float = sin(omur * PI) * 0.85 * duman_solma
			if i % 2 == 0:
				var kc: Color = altin if i % 4 == 0 else turuncu
				kc.a = a
				tuval.draw_circle(merkez + Vector2(ex, ey), maxf(r * 0.065 * (1.0 - omur * 0.5), 1.3), kc)
			else:
				tuval.draw_circle(merkez + Vector2(ex, ey), r * (0.14 + omur * 0.28), Color(0.55, 0.57, 0.72, a * 0.28))

	# Altta nefes alan sönük kırmızı kor.
	if kor_alfa > 0.02:
		var nefes: float = 0.68 + 0.32 * sin(zaman * 3.0)
		var guc: float = 1.0 + tamir_enerjisi * 1.3
		var kor_merkez := merkez + Vector2(0.0, r * 0.55)
		if isima > 0.0:
			var kh := kirmizi
			kh.a = 0.45 * kor_alfa * isima
			Isima.parilti(tuval, kor_merkez, r * 1.18 * nefes * guc, kh)
		var kor_dis := _kaydir(PackedVector2Array([
			Vector2(-0.36, 0.0) * r, Vector2(-0.18, -0.18) * r, Vector2(0.18, -0.16) * r,
			Vector2(0.36, 0.02) * r, Vector2(0.14, 0.18) * r, Vector2(-0.20, 0.16) * r,
		]), kor_merkez)
		tuval.draw_colored_polygon(kor_dis, Color("#5A1216"))
		_kapali_kenar(tuval, kor_dis, turuncu, maxf(r * 0.04, 1.3))
		var kor_ic := _kaydir(PackedVector2Array([
			Vector2(-0.18, 0.0) * r, Vector2(0.0, -0.10) * r, Vector2(0.18, 0.0) * r, Vector2(0.0, 0.09) * r,
		]), kor_merkez)
		tuval.draw_colored_polygon(kor_ic, altin if tamir_enerjisi > 0.25 else kirmizi)

	if alev_olcek > 0.03:
		var alev_merkez := merkez + Vector2(0.0, r * 0.55 * (1.0 - alev_olcek))
		_alev_ciz(tuval, alev_merkez, r * alev_olcek, zaman, 2, 0.0, isima, tamir_enerjisi * 0.35)


static func _kristal_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, dagilma: float,
		zaman: float, atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p: float = clampf(dagilma, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 3.0)
	var suzulme: float = e * (1.0 + sin(zaman * 2.2) * 0.04) * atis_olcegi
	var donus: float = e * (1.0 + sin(zaman * 1.4) * 0.08)
	var mavi: Color = Tema.renk("mavi_ok")
	var kenar: Color = Tema.renk("mavi_ok_cekirdek")
	if isima > 0.0:
		var hale := mavi
		hale.a = (0.34 - 0.10 * e) * isima
		Isima.parilti(tuval, merkez, r * (1.85 - 0.45 * e), hale)
	for parca: Dictionary in _kristal_parcalari(r):
		var pts: PackedVector2Array = parca["pts"]
		var orta := Vector2.ZERO
		for pt: Vector2 in pts:
			orta += pt
		orta /= maxf(float(pts.size()), 1.0)
		var yon: Vector2 = parca["yon"]
		var rot: float = float(parca["rot"]) * donus
		var hedef_merkez: Vector2 = merkez + titreme + orta + yon * (r * 0.85 * suzulme)
		var donmus := PackedVector2Array()
		donmus.resize(pts.size())
		for i in pts.size():
			donmus[i] = hedef_merkez + (pts[i] - orta).rotated(rot)
		tuval.draw_colored_polygon(donmus, parca["renk"])
		_kapali_kenar(tuval, donmus, kenar, maxf(r * 0.042, 1.3))


static func _reaktor_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, kesinti: float,
		zaman: float, titreme: Vector2, isima: float, tamir_enerjisi: float) -> void:
	var p: float = clampf(kesinti, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 3.0)
	var guc: float = lerpf(1.0, 0.12, p) if tamir_enerjisi <= 0.0 else lerpf(0.12, 1.0, tamir_enerjisi)
	var cyan: Color = Tema.renk("kalkan")
	var pembe: Color = Tema.renk("kalp").lerp(Color.WHITE, 0.45)
	var mor: Color = Tema.renk("mavi_ok_parilti")
	var m: Vector2 = merkez + titreme
	if isima > 0.0:
		var hale := cyan
		hale.a = 0.44 * guc * isima
		Isima.parilti(tuval, m, r * 2.0 * maxf(guc, 0.25), hale)

	# 6 kopuk halka kavis parçası dışa süzülür.
	var kalinlik: float = maxf(r * 0.072, 2.0)
	for i in 6:
		var a0: float = float(i) * TAU / 6.0 + (1.0 - e) * zaman * 1.8
		var a1: float = a0 + 0.68
		var orta_a: float = (a0 + a1) * 0.5
		var dist: float = r * 0.68 * e
		var parca_m := m + Vector2(cos(orta_a), sin(orta_a)) * dist
		var renk: Color = cyan if i % 2 == 0 else pembe
		renk.a = 0.35 + 0.65 * guc
		tuval.draw_arc(parca_m, r * 0.96, a0, a1, 14, renk, kalinlik, true)

	# Sönük çekirdek küre + elektrik kısa devre kıvılcımı.
	var cr: float = r * 0.54
	var ic_renk: Color = Color("#242848").lerp(mor.lerp(cyan, 0.5), guc)
	tuval.draw_circle(m, cr, ic_renk)
	var kenar := Color(cyan.r, cyan.g, cyan.b, lerpf(0.45, 0.95, guc))
	tuval.draw_arc(m, cr, 0.0, TAU, 28, kenar, maxf(r * 0.055, 1.5), true)
	if guc < 0.45 and sin(zaman * 24.0) > 0.35:
		var ang: float = fposmod(floor(zaman * 14.0) * 2.1, TAU)
		var p1 := m + Vector2.from_angle(ang) * cr
		var p2 := m + Vector2.from_angle(ang + 0.22) * (cr * 1.45)
		var p3 := m + Vector2.from_angle(ang - 0.12) * (cr * 1.85)
		tuval.draw_polyline(PackedVector2Array([p1, p2, p3]), Color("#B8F8FF"), maxf(r * 0.045, 1.4), true)


static func _nova_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, patlama: float,
		zaman: float, isima: float, tamir_mi: bool) -> void:
	var p: float = clampf(patlama, 0.0, 1.0)
	var altin: Color = Tema.renk("siradaki_ok_2")
	var sc: float
	var dagilma: float
	if tamir_mi:
		dagilma = p
		sc = lerpf(1.0, 0.20, p)
	elif p < 0.30:
		# İçe çöküş.
		var q: float = p / 0.30
		sc = 1.0 - 0.72 * q * q
		dagilma = 0.0
	else:
		var q: float = (p - 0.30) / 0.70
		dagilma = 1.0 - pow(1.0 - q, 3.0)
		sc = 0.22 + 0.03 * sin(zaman * 3.2)
		# Süpernova şok halkası.
		if q < 0.92:
			var h_renk := altin
			h_renk.a = (1.0 - q) * 0.85
			tuval.draw_arc(merkez, r * (0.4 + q * 2.1), 0.0, TAU, 36, h_renk, maxf(r * 0.08 * (1.0 - q), 1.5), true)

	if dagilma > 0.02:
		for i in 12:
			var yon_isaret: float = 1.0 if i % 2 == 0 else -1.0
			var a: float = float(i) * TAU / 12.0 + zaman * 0.35 * yon_isaret
			var dist: float = r * (0.35 + (0.65 + float(i % 3) * 0.32) * dagilma)
			var boy: float = r * (0.12 + float(i % 2) * 0.09) * (0.7 + 0.3 * sin(zaman * 5.0 + float(i)))
			var rc: Color = Color.WHITE if i % 3 == 0 else altin
			rc.a = 0.88 * dagilma
			MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2(cos(a), sin(a)) * dist, boy, rc)

	if dagilma < 0.55:
		_nova_ciz(tuval, merkez, r * sc, zaman, 0.0, isima, 0.0)
	else:
		if isima > 0.0:
			var hale := altin
			hale.a = 0.38 * isima
			Isima.parilti(tuval, merkez, r * 1.1, hale)
		MaviOkCizim.yildiz_ciz(tuval, merkez, r * 0.34 * (1.0 + 0.12 * sin(zaman * 3.2)), Color("#FFF6D6"))


static func _hilal_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, tutulma: float,
		zaman: float, isima: float) -> void:
	var p: float = clampf(tutulma, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 3.0)
	var mavi: Color = Tema.renk("mavi_ok")
	var mor: Color = Tema.renk("mavi_ok_parilti")

	# Karanlık tutulma çemberi.
	var tut_renk := mor
	tut_renk.a = 0.45 * e
	tuval.draw_arc(merkez, r * 0.72, 0.0, TAU, 36, tut_renk, maxf(r * 0.055, 1.6), true)

	# 4 kavis parçasına ayrılan hilal.
	var yaylar: Array = [
		{ "a0": 0.45, "a1": 1.55, "yon": Vector2(0.35, 0.92) },
		{ "a0": 1.70, "a1": 2.85, "yon": Vector2(-0.75, 0.65) },
		{ "a0": 3.00, "a1": 4.25, "yon": Vector2(-0.88, -0.45) },
		{ "a0": 4.40, "a1": 5.75, "yon": Vector2(0.42, -0.88) },
	]
	var kalinlik: float = maxf(r * 0.20 * (1.0 - e * 0.25), 2.5)
	for i in yaylar.size():
		var y: Dictionary = yaylar[i]
		var kayma: Vector2 = Vector2(y["yon"]).rotated(-0.35) * (r * 0.58 * e)
		var renk: Color = mavi if i < 2 else mor
		if isima > 0.0:
			var h := renk
			h.a = 0.40 * isima
			Isima.yay(tuval, merkez + kayma, r * 0.90, float(y["a0"]) - 0.35, float(y["a1"]) - 0.35, 14, h, kalinlik * 2.2)
		tuval.draw_arc(merkez + kayma, r * 0.90, float(y["a0"]) - 0.35, float(y["a1"]) - 0.35, 14, renk, kalinlik, true)

	# Sönen / yeniden doğan iç yıldız özü.
	var yildiz_alfa: float = maxf(1.0 - p * 1.5, 0.08 + 0.06 * sin(zaman * 2.5))
	var oz := merkez + Vector2(0.22 * (1.0 - e), 0.0) * r
	MaviOkCizim.yildiz_ciz(tuval, oz, r * 0.34, Color(1.0, 0.96, 0.84, yildiz_alfa))


# --- Prizma (dönen 3D cam oktahedron + spektrum kırılması) ---

static func _prizma_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float, kademe: int,
		nab: float, isima: float, uyari: float) -> void:
	var hiz: float = 0.55 + float(kademe) * 0.42
	var a: float = zaman * hiz
	var s: float = r * (1.02 + nab * 0.045)
	if isima > 0.0:
		var h1 := Color(PRIZMA_CAMGOBEGI)
		h1.a = (0.34 + 0.08 * nab) * isima
		Isima.parilti(tuval, merkez + Vector2(-s * 0.24, 0.0), s * 1.75, h1)
		var h2 := Color(PRIZMA_PEMBE)
		h2.a = (0.30 + 0.08 * nab) * isima
		Isima.parilti(tuval, merkez + Vector2(s * 0.24, 0.0), s * 1.75, h2)
	var ust := merkez + Vector2(0.0, -s * 1.05)
	var alt := merkez + Vector2(0.0, s * 1.05)
	var ekv: Array[Vector2] = []
	var derinlik: Array[float] = []
	for i in 4:
		var ang: float = a + float(i) * (PI * 0.5)
		ekv.append(merkez + Vector2(cos(ang) * s * 0.88, sin(ang) * s * 0.34))
		derinlik.append(sin(ang))
	var renkler: Array[Color] = [
		Color(PRIZMA_CAMGOBEGI, 0.72), Color(PRIZMA_MOR, 0.66),
		Color(PRIZMA_PEMBE, 0.72), Color(PRIZMA_ALTIN, 0.58),
	]
	for i in 4:
		var j: int = (i + 1) % 4
		if (derinlik[i] + derinlik[j]) * 0.5 < -0.15:
			continue
		var r_ust: Color = renkler[i].lerp(Color.WHITE, 0.35 * uyari)
		tuval.draw_colored_polygon(PackedVector2Array([ust, ekv[i], ekv[j]]), r_ust)
		var r_alt: Color = renkler[(i + 2) % 4]
		r_alt.a *= 0.62
		tuval.draw_colored_polygon(PackedVector2Array([alt, ekv[i], ekv[j]]), r_alt)
	var kenar := Color(0.97, 0.98, 1.0, 0.88)
	var kal: float = maxf(s * 0.052, 1.4)
	for i in 4:
		var j: int = (i + 1) % 4
		tuval.draw_line(ust, ekv[i], kenar, kal, true)
		tuval.draw_line(ekv[i], alt, kenar, kal, true)
		tuval.draw_line(ekv[i], ekv[j], kenar, kal, true)
	tuval.draw_circle(merkez, s * (0.14 + nab * 0.04), Color.WHITE)


static func _prizma_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, dagilma: float,
		zaman: float, atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p: float = clampf(dagilma, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 3.0)
	var s: float = r * atis_olcegi
	var m: Vector2 = merkez + titreme
	var renkler: Array[Color] = [
		Color(PRIZMA_CAMGOBEGI, 0.78), Color(PRIZMA_MOR, 0.74),
		Color(PRIZMA_PEMBE, 0.78), Color(PRIZMA_ALTIN, 0.68),
	]
	if isima > 0.0:
		var hale := Color(PRIZMA_CAMGOBEGI)
		hale.a = (0.34 - 0.14 * e) * isima
		Isima.parilti(tuval, m, s * (1.8 - 0.4 * e), hale)
	var kenar := Color(0.97, 0.98, 1.0, lerpf(0.88, 0.45, e))
	var kal: float = maxf(s * 0.045, 1.3)
	for i in 4:
		var a0: float = float(i) * (PI * 0.5) + 0.35
		var a1: float = a0 + PI * 0.5
		var p1 := Vector2(cos(a0) * s * 0.86, sin(a0) * s * 0.36)
		var p2 := Vector2(cos(a1) * s * 0.86, sin(a1) * s * 0.36)
		for kat in 2:
			var tepe := Vector2(0.0, -s * 1.02 if kat == 0 else s * 1.02)
			var pts := PackedVector2Array([tepe, p1, p2])
			var orta := (tepe + p1 + p2) / 3.0
			var yon := orta.normalized()
			var rot: float = (0.75 if (i + kat) % 2 == 0 else -0.75) * e * (1.0 + sin(zaman * 1.6) * 0.08)
			var hedef := m + orta + yon * (s * 0.82 * e)
			var donmus := PackedVector2Array()
			for pt: Vector2 in pts:
				donmus.append(hedef + (pt - orta).rotated(rot))
			var rc: Color = renkler[(i + kat * 2) % 4]
			rc.a *= lerpf(1.0, 0.65, e)
			tuval.draw_colored_polygon(donmus, rc)
			_kapali_kenar(tuval, donmus, kenar, kal)


# --- Gözcü (mistik zümrüt göz + dönen rün halkası) ---

static func _gozcu_badem(merkez: Vector2, gen: float, yuk: float, adim: int = 12) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var p_sol := merkez + Vector2(-gen, 0.0)
	var p_sag := merkez + Vector2(gen, 0.0)
	var k_ust := merkez + Vector2(0.0, -yuk)
	var k_alt := merkez + Vector2(0.0, yuk)
	for i in adim:
		var t: float = float(i) / float(adim)
		var u: float = 1.0 - t
		pts.append(u * u * p_sol + 2.0 * u * t * k_ust + t * t * p_sag)
	for i in adim:
		var t: float = float(i) / float(adim)
		var u: float = 1.0 - t
		pts.append(u * u * p_sag + 2.0 * u * t * k_alt + t * t * p_sol)
	return pts


static func _gozcu_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float, kademe: int,
		nab: float, isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.04)
	var iris_renk: Color = Color(GOZCU_IRIS).lerp(Color.WHITE, 0.35 * uyari)
	var kenar_renk: Color = Color(GOZCU_KENAR).lerp(Color.WHITE, 0.35 * uyari)
	if isima > 0.0:
		var hale := iris_renk
		hale.a = (0.38 + 0.12 * nab) * isima
		Isima.parilti(tuval, merkez, s * 2.05, hale)
	# Dönen kesikli dış rün halkası (8 yay parçası).
	var run_aci: float = zaman * (0.4 + float(kademe) * 0.35)
	var run_renk := Color(kenar_renk, 0.48)
	var run_kal: float = maxf(s * 0.05, 1.3)
	for i in 8:
		var a0: float = run_aci + float(i) * (TAU / 8.0)
		tuval.draw_arc(merkez, s * 1.12, a0, a0 + 0.42, 8, run_renk, run_kal, true)
	# Badem göz gövdesi.
	var badem := _gozcu_badem(merkez, s * 1.05, s * 0.88)
	tuval.draw_colored_polygon(badem, Color(GOZCU_KOYU))
	_kapali_kenar(tuval, badem, kenar_renk, maxf(s * 0.072, 1.8))
	# Etrafı hafifçe süzen zümrüt iris + kademeye göre daralan göz bebeği.
	var bak := Vector2(sin(zaman * (0.9 + float(kademe) * 0.3)) * s * 0.14,
		cos(zaman * (0.7 + float(kademe) * 0.2)) * s * 0.06)
	var iris_m := merkez + bak
	tuval.draw_circle(iris_m, s * 0.44, iris_renk)
	var bebek_gen: float = maxf(s * (0.18 - float(kademe) * 0.022 + nab * 0.03), s * 0.075)
	var bebek_pts := PackedVector2Array()
	for i in 20:
		var a: float = TAU * float(i) / 20.0
		bebek_pts.append(iris_m + Vector2(cos(a) * bebek_gen, sin(a) * s * 0.34))
	tuval.draw_colored_polygon(bebek_pts, Color(GOZCU_BEBEK))
	tuval.draw_circle(iris_m + Vector2(-s * 0.14, -s * 0.14), maxf(s * 0.10, 1.6), Color("#ECFDF5"))


static func _gozcu_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, kapanma: float,
		zaman: float, atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p: float = clampf(kapanma, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 2.4)
	var canlilik: float = 1.0 - e
	var s: float = r * atis_olcegi
	var m: Vector2 = merkez + titreme
	var iris_renk: Color = Color(GOZCU_IRIS).lerp(Color("#0D2620"), e * 0.85)
	var kenar_renk: Color = Color(GOZCU_KENAR).lerp(Color("#2D4F46"), e * 0.80)
	if isima > 0.0 and canlilik > 0.04:
		var hale := Color(GOZCU_IRIS)
		hale.a = 0.36 * canlilik * isima
		Isima.parilti(tuval, m, s * 1.9, hale)
	var run_renk := Color(kenar_renk, 0.45 * canlilik)
	if run_renk.a > 0.03:
		var run_aci: float = zaman * 0.25 * canlilik
		for i in 8:
			var a0: float = run_aci + float(i) * (TAU / 8.0)
			tuval.draw_arc(m, s * 1.12, a0, a0 + 0.42, 8, run_renk, maxf(s * 0.048, 1.2), true)
	var aciklik: float = maxf(1.0 - e * 0.94, 0.06)
	var badem := _gozcu_badem(m, s * 1.05, s * 0.88 * aciklik)
	tuval.draw_colored_polygon(badem, Color(GOZCU_KOYU).lerp(Color("#041511"), e))
	if aciklik > 0.14:
		var iris_r: float = s * 0.44 * aciklik
		tuval.draw_circle(m, iris_r, iris_renk)
		tuval.draw_circle(m, iris_r * 0.42, Color(GOZCU_BEBEK))
	_kapali_kenar(tuval, badem, kenar_renk, maxf(s * 0.072, 1.8))


# --- Karadelik (olay ufku + dönen mor-turuncu akresyon diski + foton halkası) ---

# [bas, son] aralığını PI katlarında [dilim_bas, dilim_son, on] parçalarına böler (on: sin >= 0 yarısı).
# Tam sayı indeksle sınırlı döngü: eski while sürümü PI katına çok yakın açıda (ör. 10π'nin hemen
# altı) ilerlemeyip oyunu donduruyordu (2026-12-18).
static func _elips_dilimleri(bas: float, son: float) -> Array:
	var dilimler: Array = []
	if son <= bas:
		return dilimler
	var k0: int = floori(bas / PI)
	var k1: int = ceili(son / PI)
	var onceki: float = bas
	for k in range(k0, k1 + 1):
		var dilim_son: float = minf((float(k) + 1.0) * PI, son)
		if dilim_son <= onceki:
			continue
		dilimler.append([onceki, dilim_son, sin((onceki + dilim_son) * 0.5) >= 0.0])
		onceki = dilim_son
		if onceki >= son:
			break
	return dilimler


# Eğik elips yayının yalnız ön (sin(a) >= 0, izleyiciye yakın alt yarı) ya da arka yarısını çizer.
# hale > 0 ise altına ışıma şeridi.
static func _egik_elips_katmani(tuval: CanvasItem, merkez: Vector2, rx: float, ry: float, egim: float,
		bas: float, son: float, on: bool, renk: Color, kalinlik: float, adim: int = 32,
		hale: float = 0.0) -> void:
	for d: Array in _elips_dilimleri(bas, son):
		if bool(d[2]) != on:
			continue
		var a: float = d[0]
		var sinir: float = d[1]
		var n: int = maxi(int(ceil(float(adim) * (sinir - a) / TAU)), 2)
		var pts := PackedVector2Array()
		pts.resize(n + 1)
		for i in n + 1:
			var t: float = lerpf(a, sinir, float(i) / float(n))
			pts[i] = merkez + Vector2(cos(t) * rx, sin(t) * ry).rotated(egim)
		if hale > 0.0:
			var h_renk := renk
			h_renk.a *= hale
			var renkler := PackedColorArray()
			renkler.resize(pts.size())
			renkler.fill(h_renk)
			Isima.serit(tuval, pts, renkler, kalinlik * 3.2, false)
		tuval.draw_polyline(pts, renk, kalinlik, true)


static func _karadelik_ciz(tuval: CanvasItem, merkez: Vector2, r: float, zaman: float, kademe: int,
		nab: float, isima: float, uyari: float) -> void:
	var hiz: float = 0.7 + float(kademe) * 0.55
	var mor := Color(KARADELIK_MOR)
	var turuncu := Color(KARADELIK_TURUNCU)
	var foton := Color(KARADELIK_FOTON).lerp(Color.WHITE, 0.4 * uyari)
	if isima > 0.0:
		var h1 := mor
		h1.a = (0.42 + 0.14 * nab) * isima
		Isima.parilti(tuval, merkez, r * 2.25, h1)
		var h2 := turuncu
		h2.a = (0.28 + 0.10 * nab) * isima
		Isima.parilti(tuval, merkez, r * 1.65, h2)
	var egim: float = -0.32 + sin(zaman * 0.8) * 0.08
	var disk_renkler: Array[Color] = [
		Color(turuncu, 0.86), Color(mor, 0.82), Color("#FED7AA", 0.76),
	]
	# Akresyon diski ufkun arkasından geçip önünden döner (derinlik, 2026-12-18): arka yarılar → ufuk →
	# ön yarılar. Arka yarılar sönük ve ince.
	var s: float = r * (0.76 + nab * 0.035)
	for on in [false, true]:
		if on:
			tuval.draw_arc(merkez, s + maxf(r * 0.045, 1.2), 0.0, TAU, 36, foton, maxf(r * 0.08, 1.8), true)
			tuval.draw_circle(merkez, s, Color(KARADELIK_UFUK))
			tuval.draw_arc(merkez, s * 0.94, 0.0, TAU, 32, Color(turuncu, 0.42), maxf(r * 0.05, 1.2), true)
		for i in 3:
			var aci: float = zaman * hiz * (1.2 + float(i) * 0.35) + float(i) * 2.1
			var rx: float = r * (1.42 - float(i) * 0.16)
			var ry: float = r * (0.44 - float(i) * 0.04)
			var kal: float = maxf(r * (0.11 - float(i) * 0.02), 1.4)
			var renk: Color = disk_renkler[i]
			if not on:
				renk.a *= 0.6
				kal *= 0.8
			_egik_elips_katmani(tuval, merkez, rx, ry, egim, aci, aci + PI * 1.35, on, renk, kal, 32)


static func _karadelik_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, cokus: float,
		zaman: float, atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p: float = clampf(cokus, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - p, 2.5)
	var canlilik: float = 1.0 - e
	var m: Vector2 = merkez + titreme
	var mor := Color(KARADELIK_MOR)
	var turuncu := Color(KARADELIK_TURUNCU)
	if isima > 0.0 and canlilik > 0.03:
		var hale := mor
		hale.a = 0.40 * canlilik * isima
		Isima.parilti(tuval, m, r * lerpf(2.2, 0.9, e), hale)
	# Çöküş şok halkası.
	if p > 0.05 and p < 0.90:
		var h_renk := Color(KARADELIK_FOTON, (1.0 - p) * 0.72)
		tuval.draw_arc(m, r * (0.7 + p * 1.5), 0.0, TAU, 36, h_renk, maxf(r * 0.06 * (1.0 - p), 1.2), true)
	# İçe daralıp sönen akresyon diski.
	var disk_olcek: float = lerpf(1.0, 0.42, e)
	if canlilik > 0.05:
		_karadelik_olum_diski(tuval, m, r, zaman, canlilik, disk_olcek, false)
	var s: float = r * atis_olcegi * lerpf(0.76, 0.54, e)
	var foton := Color(KARADELIK_FOTON, lerpf(0.95, 0.22, e))
	tuval.draw_arc(m, s + maxf(r * 0.04, 1.0), 0.0, TAU, 36, foton, maxf(r * 0.07, 1.4), true)
	tuval.draw_circle(m, s, Color(KARADELIK_UFUK))
	if canlilik > 0.05:
		_karadelik_olum_diski(tuval, m, r, zaman, canlilik, disk_olcek, true)


# Çöken diskin ön ya da arka yarısı (canlı çizimle aynı derinlik sırası).
static func _karadelik_olum_diski(tuval: CanvasItem, m: Vector2, r: float, zaman: float, canlilik: float,
		disk_olcek: float, on: bool) -> void:
	for i in 3:
		var aci: float = zaman * (0.4 + 0.8 * canlilik) + float(i) * 2.1
		var rc: Color = Color(Color(KARADELIK_TURUNCU) if i == 0 else Color(KARADELIK_MOR), 0.80 * canlilik)
		if not on:
			rc.a *= 0.6
		_egik_elips_katmani(tuval, m, r * (1.42 - float(i) * 0.16) * disk_olcek,
			r * (0.44 - float(i) * 0.04) * disk_olcek, -0.32, aci, aci + PI * 1.2, on, rc, maxf(r * 0.08, 1.2), 24)


# --- Yeşil Ruh (9x8 çizgisiz iri piksel kalp + Undertale 2 aşamalı çatlama ve parçalanma) ---

static func _ruh_ciz(tuval: CanvasItem, merkez: Vector2, r: float, nab: float,
		isima: float, uyari: float) -> void:
	var s: float = r * (1.0 + nab * 0.055)
	var ana: Color = Color(RUH_ANA).lerp(Color.WHITE, 0.35 * uyari)
	var koyu: Color = Color(RUH_KOYU)
	if isima > 0.0:
		var hale := ana
		hale.a = (0.24 + 0.08 * nab) * isima
		Isima.parilti(tuval, merkez, s * (2.10 + nab * 0.20), hale)
	var sutun: int = 9
	var satir: int = RUH_PIKSEL_SATIRLAR.size()
	var p: float = (s * 2.08) / float(sutun)
	var bas: Vector2 = merkez - Vector2(float(sutun) * 0.5, float(satir) * 0.5) * p
	var derinlik := Vector2(-p * 0.30, p * 0.24)
	for sy in satir:
		var s_str: String = RUH_PIKSEL_SATIRLAR[sy]
		for sx in sutun:
			if s_str[sx] == "X":
				tuval.draw_rect(Rect2(bas + Vector2(float(sx), float(sy)) * p + derinlik, Vector2(p + 0.5, p + 0.5)), koyu)
	for sy in satir:
		var s_str: String = RUH_PIKSEL_SATIRLAR[sy]
		for sx in sutun:
			if s_str[sx] == "X":
				tuval.draw_rect(Rect2(bas + Vector2(float(sx), float(sy)) * p, Vector2(p + 0.5, p + 0.5)), ana)


# Undertale 1. Aşama: ortadan piksel zikzak yarıkla çatlar, devam süresi bitene kadar böyle kalır.
static func _ruh_olum_ciz(tuval: CanvasItem, merkez: Vector2, r: float, ilerleme: float,
		atis_olcegi: float, titreme: Vector2, isima: float) -> void:
	var p_oran: float = clampf(ilerleme, 0.0, 1.0)
	var s: float = r * atis_olcegi
	var m: Vector2 = merkez + titreme
	var ana := Color(RUH_ANA)
	var koyu := Color(RUH_KOYU)
	if isima > 0.0:
		var hale := ana
		hale.a = 0.22 * isima
		Isima.parilti(tuval, m, s * 2.0, hale)
	var sutun: int = 9
	var satir: int = RUH_PIKSEL_SATIRLAR.size()
	var p: float = (s * 2.08) / float(sutun)
	var bas: Vector2 = m - Vector2(float(sutun) * 0.5, float(satir) * 0.5) * p
	var derinlik := Vector2(-p * 0.28, p * 0.22)
	var yarik: float = p * 0.52 * (1.0 - pow(1.0 - p_oran, 3.0))
	for kat in 2:
		var renk: Color = koyu if kat == 0 else ana
		var ofset: Vector2 = derinlik if kat == 0 else Vector2.ZERO
		for sy in satir:
			var s_str: String = RUH_PIKSEL_SATIRLAR[sy]
			var bol: int = RUH_CATLAK_BOLME[sy]
			for sx in sutun:
				if s_str[sx] != "X":
					continue
				var kay: float = -yarik if sx < bol else yarik
				var pos := bas + Vector2(float(sx) * p + kay, float(sy) * p) + ofset
				tuval.draw_rect(Rect2(pos, Vector2(p + 0.5, p + 0.5)), renk)


# Undertale 2. Aşama: devam süresi dolunca 6 yeşil piksel parçaya bölünüp parabolik dağılır.
static func parcalanma_ciz(tuval: CanvasItem, skin: String, merkez: Vector2, r: float, oran: float) -> void:
	if skin != "ruh":
		return
	var t: float = clampf(oran, 0.0, 1.0)
	if t >= 1.0:
		return
	var isima: float = Tema.efekt("isima")
	var ana := Color(RUH_ANA)
	var koyu := Color(RUH_KOYU)
	var p: float = (r * 2.08) / 9.0
	var g: float = r * 7.2
	var parcalar: Array = [
		{ "v": Vector2(-1.45, -1.65), "rot": -4.2, "boy": 1.45 },
		{ "v": Vector2(1.50, -1.55), "rot": 4.6, "boy": 1.45 },
		{ "v": Vector2(-1.95, -0.55), "rot": -5.5, "boy": 1.25 },
		{ "v": Vector2(1.90, -0.45), "rot": 5.1, "boy": 1.25 },
		{ "v": Vector2(-0.85, -2.10), "rot": -3.4, "boy": 1.15 },
		{ "v": Vector2(0.95, -1.95), "rot": 3.8, "boy": 1.15 },
	]
	var alfa: float = clampf(1.0 - maxf(t - 0.62, 0.0) / 0.38, 0.0, 1.0)
	for pc: Dictionary in parcalar:
		var vel: Vector2 = Vector2(pc["v"]) * (r * 2.8)
		var pos: Vector2 = merkez + vel * t + Vector2(0.0, 0.5 * g * t * t)
		var rot: float = float(pc["rot"]) * t
		var b: float = p * float(pc["boy"])
		if isima > 0.0:
			Isima.parilti(tuval, pos, b * 2.0, Color(ana, 0.28 * alfa * isima))
		var pts := PackedVector2Array([
			pos + Vector2(-b, -b * 0.55).rotated(rot),
			pos + Vector2(b * 0.9, -b * 0.25).rotated(rot),
			pos + Vector2(b * 0.2, b * 0.85).rotated(rot),
			pos + Vector2(-b * 0.75, b * 0.45).rotated(rot),
		])
		var golge_pts := PackedVector2Array()
		for pt: Vector2 in pts:
			golge_pts.append(pt + Vector2(-p * 0.22, p * 0.20))
		tuval.draw_colored_polygon(golge_pts, Color(koyu, alfa))
		tuval.draw_colored_polygon(pts, Color(ana, alfa))


# --- Yardımcı vektör işlevleri ---

static func _kapali_kenar(tuval: CanvasItem, noktalar: PackedVector2Array, renk: Color, kalinlik: float) -> void:
	if noktalar.size() < 2:
		return
	var kapali := noktalar.duplicate()
	kapali.append(noktalar[0])
	tuval.draw_polyline(kapali, renk, kalinlik, true)


static func _kaydir(noktalar: PackedVector2Array, kayma: Vector2) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(noktalar.size())
	for i in noktalar.size():
		sonuc[i] = noktalar[i] + kayma
	return sonuc


static func _olcekle(merkez: Vector2, yerel: PackedVector2Array, olcek: Vector2) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(yerel.size())
	for i in yerel.size():
		sonuc[i] = merkez + Vector2(yerel[i].x * olcek.x, yerel[i].y * olcek.y)
	return sonuc

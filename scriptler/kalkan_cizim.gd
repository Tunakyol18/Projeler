class_name KalkanCizim

# 6 kalkan görünümünün saf 2D vektör çizimi (_draw + Isima). 90° çarpışma yayı her skinde birebir korunur;
# ayna kalkanı (karşı yay) da aynı stilin yarı saydam/incelmiş halini çizer.

const VARSAYILAN: String = "kalp"
const SIRA: Array[String] = ["kalp", "tel", "alev", "kristal", "sarmasik", "reaktor", "nova", "hilal", "simsek", "kanat", "ruh", "patron", "katana"]
const FIYATLAR: Dictionary = {
	"kalp": 0, "tel": 5, "alev": 12, "kristal": 30, "sarmasik": 35,
	"reaktor": 40, "nova": 50, "hilal": 50, "simsek": 55, "kanat": 65, "ruh": 120,
	"patron": -1,  # Satılmaz: yalnızca "Kimmiş Patron?" başarımı toplanınca açılır (PLAN.md §41).
	"katana": -1,  # Satılmaz: tek oyunda 1000 seri başarımı (BASARIM_SERI_1000) toplanınca açılır (§48 B).
}
# Tel kalkanının kendi kimlik rengi (CLAUDE.md deri istisnası): tek ince neon tel.
const TEL_RENK: String = "#B388FF"
# Patron kalkanının kendi kimlik renkleri (CLAUDE.md deri istisnası): altın gövde, koyu altın kenar,
# açık parıltı ve ortadaki kırmızı taş.
const PATRON_GOVDE: String = "#FFC94D"
const PATRON_KOYU: String = "#B8862B"
const PATRON_ISIK: String = "#FFF1B8"
const PATRON_TAS: String = "#E8344E"
# Katana kalkanının kendi kimlik renkleri (CLAUDE.md deri istisnası): çelik namlu, parlak ağız, koyu sırt,
# altın tsuba, koyu sap ve kırmızı sargı.
const KATANA_CELIK: String = "#C3CEDB"
const KATANA_AGIZ: String = "#F6FAFF"
const KATANA_SIRT: String = "#66727F"
const KATANA_TSUBA: String = "#C9A24A"
const KATANA_SAP: String = "#1C1A22"
const KATANA_ITO: String = "#C8323C"
const KATANA_NAMLU_ORANI := 0.74  # Yayın namlu kısmı; kalanı tsuba + sap.
# Yeni kalkanların kimlik renkleri (CLAUDE.md deri istisnası).
const KANAT_ALTIN: String = "#FCD34D"
const KANAT_KREM: String = "#FEF3C7"
const SARMASIK_KOYU: String = "#16A34A"
const SARMASIK_ACIK: String = "#86EFAC"
const SARMASIK_YAPRAK: String = "#4ADE80"
const SARMASIK_CICEK: String = "#F9A8D4"
const SIMSEK_ZIRH: String = "#1E3A8A"
const SIMSEK_ELEKTRIK: String = "#38BDF8"
const SIMSEK_ARK: String = "#E0F2FE"
# Gardını Al (Ruh) kalkanı kimlik renkleri (CLAUDE.md deri istisnası); ok bloğunda eğik yay kırmızı parlar.
const RUH_MAVI: String = "#1644FF"
const RUH_ACIK: String = "#80BFFF"
const RUH_HALE: String = "#2B68FF"
const RUH_KIRMIZI: String = "#FF2424"
const RUH_KIRMIZI_ACIK: String = "#FF8A8A"
const YAY_GENISLIGI: float = PI * 0.5
const NOKTA_SAYISI: int = 32


static func gecerli_mi(ad: String) -> bool:
	return SIRA.has(ad)


static func fiyat(ad: String) -> int:
	return int(FIYATLAR.get(ad, 0))


# Fiyatı negatif olan deriler yalnızca görev/başarımla açılır; mağazada satılmaz.
static func gorev_skini_mi(ad: String) -> bool:
	return fiyat(ad) < 0


static func ceviri_anahtari(ad: String) -> String:
	return "KALKAN_" + ad.to_upper()


static func ciz(tuval: CanvasItem, stil: String, merkez: Vector2, yaricap: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float = 1.0) -> void:
	if yaricap <= 1.0 or guc <= 0.01:
		return
	var isima: float = Tema.efekt("isima")
	match stil:
		"tel":
			_tel_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
		"alev":
			_alev_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"kristal":
			_kristal_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"sarmasik":
			_sarmasik_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"simsek":
			_simsek_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"kanat":
			_kanat_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
		"ruh":
			_ruh_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
		"reaktor":
			_reaktor_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"nova":
			_nova_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
		"hilal":
			_hilal_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
		"patron":
			_patron_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		"katana":
			_katana_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, zaman, guc, isima)
		_:
			_klasik_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)


static func _klasik_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var renk: Color = Tema.renk("kalkan")
	renk.a *= guc
	if isima > 0.0:
		var hale := renk
		hale.a = (0.35 + 0.5 * parlama) * isima * guc
		var tasma: float = YAY_GENISLIGI * 0.2
		Isima.yay(tuval, merkez, r, aci - half - tasma, aci + half + tasma, NOKTA_SAYISI, hale, kalinlik * (3.2 + 1.6 * parlama))
	# Uçlara doğru incelip sivrilen yay.
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in NOKTA_SAYISI + 1:
		var u: float = float(i) / float(NOKTA_SAYISI)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = pow(minf(sin(u * PI) * 2.4, 1.0), 0.85)
		dis.append(merkez + Vector2.from_angle(a) * (r + kalinlik * 0.5 * env))
		ic.append(merkez + Vector2.from_angle(a) * (r - kalinlik * 0.5 * env))
	ic.reverse()
	dis.append_array(ic)
	tuval.draw_colored_polygon(dis, renk)


# Tel: 90° yayın tamamını kaplayan tek ince neon tel, iki uçta küçük yuvarlak başlık (PLAN.md §44).
# 90° çarpışma alanı değişmez; ayna kalkanı aynı stilin yarı saydamıdır (guc).
static func _tel_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var tel: Color = Color(TEL_RENK)
	tel.a *= guc
	var ic: Color = tel.lerp(Color.WHITE, 0.55)
	var tel_kalinlik: float = maxf(kalinlik * 0.40, 1.2)
	if isima > 0.0:
		var hale := tel
		hale.a = (0.34 + 0.45 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.08, aci + half + 0.08, 24, hale, tel_kalinlik * 4.2)
	tuval.draw_arc(merkez, r, aci - half, aci + half, 28, tel, tel_kalinlik, true)
	tuval.draw_arc(merkez, r - tel_kalinlik * 0.16, aci - half + 0.02, aci + half - 0.02, 28,
		Color(ic, 0.9 * guc), maxf(tel_kalinlik * 0.42, 1.0), true)
	for sgn: float in [-1.0, 1.0]:
		var uc := merkez + Vector2.from_angle(aci + sgn * half) * r
		tuval.draw_circle(uc, maxf(tel_kalinlik * 0.95, 1.8), tel)
		tuval.draw_circle(uc, maxf(tel_kalinlik * 0.48, 1.0), Color(1.0, 1.0, 1.0, 0.9 * guc))


static func _alev_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var turuncu: Color = Tema.renk("siradaki_ok_3")
	var kirmizi: Color = Tema.renk("siradaki_ok_4")
	var altin: Color = Tema.renk("siradaki_ok_2")
	turuncu.a *= guc
	kirmizi.a *= guc
	altin.a *= guc
	if isima > 0.0:
		var hale := turuncu
		hale.a = (0.42 + 0.48 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.18, aci + half + 0.18, 28, hale, kalinlik * (3.5 + 1.6 * parlama))
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var adim: int = 24
	for i in adim + 1:
		var u: float = float(i) / float(adim)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = sin(u * PI)
		var tit: float = sin(zaman * 14.0 + u * 16.0) * kalinlik * 0.24 * env
		var r_dis: float = r + kalinlik * (0.68 * env + 0.14) + tit + parlama * kalinlik * 0.25
		var r_ic: float = r - kalinlik * (0.48 * env + 0.08)
		dis.append(merkez + Vector2.from_angle(a) * r_dis)
		ic.append(merkez + Vector2.from_angle(a) * r_ic)
	ic.reverse()
	dis.append_array(ic)
	tuval.draw_colored_polygon(dis, turuncu)
	_kapali_kenar(tuval, dis, kirmizi, maxf(kalinlik * 0.16, 1.3))
	# İç katman: daha açık (altın) alev çekirdeği, dış kenarla aynı titreşimde ama daha dar.
	var ic_dis := PackedVector2Array()
	var ic_ic := PackedVector2Array()
	for i in adim + 1:
		var u: float = 0.1 + 0.8 * float(i) / float(adim)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = sin((u - 0.1) / 0.8 * PI)
		var tit: float = sin(zaman * 14.0 + u * 16.0 + 0.8) * kalinlik * 0.16 * env
		ic_dis.append(merkez + Vector2.from_angle(a) * (r + kalinlik * (0.4 * env + 0.04) + tit))
		ic_ic.append(merkez + Vector2.from_angle(a) * (r - kalinlik * (0.24 * env + 0.03)))
	ic_ic.reverse()
	ic_dis.append_array(ic_ic)
	tuval.draw_colored_polygon(ic_dis, altin)
	# İki uçta noktalar yerine yaydan kıvrılarak incelen sivri alev dilleri.
	for sgn: float in [-1.0, 1.0]:
		var a_bas: float = aci + sgn * (half - 0.04)
		var a_orta: float = aci + sgn * (half + 0.045)
		var a_uc: float = aci + sgn * (half + 0.13 + 0.03 * sin(zaman * 11.0 + sgn * 1.7))
		var r_uc: float = r + kalinlik * (0.22 + 0.16 * sin(zaman * 15.0 + sgn))
		var dil := PackedVector2Array([
			merkez + Vector2.from_angle(a_bas) * (r + kalinlik * 0.24),
			merkez + Vector2.from_angle(a_orta) * (r + kalinlik * 0.28),
			merkez + Vector2.from_angle(a_uc) * r_uc,
			merkez + Vector2.from_angle(a_bas) * (r - kalinlik * 0.14),
		])
		tuval.draw_colored_polygon(dil, turuncu.lerp(altin, 0.52))


static func _prizma_spektrum(u: float) -> Color:
	var c0 := Color(CekirdekCizim.PRIZMA_CAMGOBEGI)
	var c1 := Color(CekirdekCizim.PRIZMA_MOR)
	var c2 := Color(CekirdekCizim.PRIZMA_PEMBE)
	var c3 := Color(CekirdekCizim.PRIZMA_ALTIN)
	if u < 0.35:
		return c0.lerp(c1, u / 0.35)
	if u < 0.70:
		return c1.lerp(c2, (u - 0.35) / 0.35)
	return c2.lerp(c3, (u - 0.70) / 0.30)


# Kristal Prizma (Prizma Yayı): pürüzsüz cam gövde, camgöbeği → mor → pembe → altın spektrum geçişi
# ve yay boyunca süzülen kırılma ışığı.
static func _kristal_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	if isima > 0.0:
		var h1 := Color(CekirdekCizim.PRIZMA_CAMGOBEGI)
		h1.a = (0.34 + 0.38 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.10, aci, 16, h1, kalinlik * (3.1 + 1.4 * parlama))
		var h2 := Color(CekirdekCizim.PRIZMA_PEMBE)
		h2.a = (0.34 + 0.38 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci, aci + half + 0.10, 16, h2, kalinlik * (3.1 + 1.4 * parlama))
	var n := 28
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = pow(sin(u * PI), 0.72)
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * (r + kalinlik * 0.52 * env))
		ic.append(merkez + yon * (r - kalinlik * 0.44 * env))
	for i in n:
		var u_orta: float = (float(i) + 0.5) / float(n)
		var renk: Color = _prizma_spektrum(u_orta)
		renk.a = guc
		var dilim := PackedVector2Array([dis[i], dis[i + 1], ic[i + 1], ic[i]])
		tuval.draw_colored_polygon(dilim, renk)
	var kenar := Color(1.0, 1.0, 1.0, 0.88 * guc)
	tuval.draw_polyline(dis, kenar, maxf(kalinlik * 0.13, 1.2), true)
	tuval.draw_polyline(ic, Color(1.0, 1.0, 1.0, 0.72 * guc), maxf(kalinlik * 0.11, 1.1), true)
	var gecis: float = fposmod(zaman * 0.55, 1.0)
	var pa: float = aci - half * 0.72 + gecis * YAY_GENISLIGI * 0.72
	var p := merkez + Vector2.from_angle(pa) * (r + kalinlik * 0.10)
	MaviOkCizim.yildiz_ciz(tuval, p, kalinlik * (0.62 + 0.28 * parlama), Color(1.0, 1.0, 1.0, 0.95 * guc))


static func _reaktor_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var cyan: Color = Tema.renk("kalkan")
	var mor: Color = Tema.renk("mavi_ok_parilti")
	cyan.a *= guc
	mor.a *= guc
	if isima > 0.0:
		var hale := cyan
		hale.a = (0.38 + 0.48 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.15, aci + half + 0.15, 24, hale, kalinlik * (3.2 + 1.5 * parlama))
	# Dış ve iç ray çizgileri.
	for ofset: float in [-kalinlik * 0.32, kalinlik * 0.32]:
		tuval.draw_arc(merkez, r + ofset, aci - half, aci + half, 24, cyan, maxf(kalinlik * 0.24, 1.4), true)
	# Ortada titreyen beyaz plazma elektrik çizgisi.
	var plazma := PackedVector2Array()
	var n: int = 18
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = aci - half + u * YAY_GENISLIGI
		var tit: float = sin(zaman * 28.0 + float(i) * 2.7) * kalinlik * 0.28 * sin(u * PI)
		plazma.append(merkez + Vector2.from_angle(a) * (r + tit))
	tuval.draw_polyline(plazma, Color(0.78, 0.97, 1.0, 0.72 * guc), maxf(kalinlik * 0.22, 1.3), true)
	# İki uçta yuvarlak noktalar yerine iç/dış rayı birleştiren açılı enerji şevron kapakları.
	for sgn: float in [-1.0, 1.0]:
		var a_uc: float = aci + sgn * half
		var rad := Vector2.from_angle(a_uc)
		var teget := Vector2(-rad.y, rad.x) * sgn
		var uc := merkez + rad * r
		var kapak := PackedVector2Array([
			uc + rad * (kalinlik * 0.50) - teget * (kalinlik * 0.20),
			uc + rad * (kalinlik * 0.34) + teget * (kalinlik * 0.36),
			uc + teget * (kalinlik * 0.62),
			uc - rad * (kalinlik * 0.34) + teget * (kalinlik * 0.36),
			uc - rad * (kalinlik * 0.50) - teget * (kalinlik * 0.20),
		])
		tuval.draw_colored_polygon(kapak, mor)
		_kapali_kenar(tuval, kapak, cyan, maxf(kalinlik * 0.16, 1.3))
		tuval.draw_line(uc - teget * (kalinlik * 0.05), uc + teget * (kalinlik * 0.36),
			Color(0.84, 0.98, 1.0, 0.85 * guc), maxf(kalinlik * 0.16, 1.2), true)


static func _nova_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var altin: Color = Tema.renk("siradaki_ok_2")
	altin.a *= guc
	if isima > 0.0:
		var hale := altin
		hale.a = (0.40 + 0.48 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.16, aci + half + 0.16, 26, hale, kalinlik * (3.4 + 1.6 * parlama))
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var adim: int = 24
	for i in adim + 1:
		var u: float = float(i) / float(adim)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = pow(sin(u * PI), 0.72)
		dis.append(merkez + Vector2.from_angle(a) * (r + kalinlik * 0.62 * env))
		ic.append(merkez + Vector2.from_angle(a) * (r - kalinlik * 0.50 * env))
	ic.reverse()
	dis.append_array(ic)
	tuval.draw_colored_polygon(dis, altin)
	var krem := Color("#FFF6D6")
	krem.a = 0.88 * guc
	_kapali_kenar(tuval, dis, krem, maxf(kalinlik * 0.15, 1.2))
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2.from_angle(aci) * r,
		kalinlik * (1.15 + 0.38 * parlama), Color(1.0, 1.0, 1.0, 0.98 * guc))


static func _hilal_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var mavi: Color = Tema.renk("mavi_ok")
	var mor: Color = Tema.renk("mavi_ok_parilti")
	mavi.a *= guc
	mor.a *= guc
	if isima > 0.0:
		var hale := mor
		hale.a = (0.42 + 0.45 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.16, aci + half + 0.16, 26, hale, kalinlik * (3.4 + 1.5 * parlama))
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var adim: int = 24
	for i in adim + 1:
		var u: float = float(i) / float(adim)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = sin(u * PI)
		dis.append(merkez + Vector2.from_angle(a) * (r + kalinlik * 0.56 * pow(env, 0.55)))
		ic.append(merkez + Vector2.from_angle(a) * (r - kalinlik * 0.42 * pow(env, 1.35)))
	ic.reverse()
	dis.append_array(ic)
	tuval.draw_colored_polygon(dis, mavi.lerp(mor, 0.28))
	var kenar := Color("#E5F8FF")
	kenar.a = 0.86 * guc
	_kapali_kenar(tuval, dis, kenar, maxf(kalinlik * 0.15, 1.3))
	# Keskin hilal boynuzlarını koru; uçlardaki noktalar yerine merkezde tek zarif ay parıltısı.
	var ic_parilti := Color(0.92, 0.96, 1.0, 0.42 * guc)
	tuval.draw_arc(merkez, r + kalinlik * 0.18, aci - half * 0.58, aci + half * 0.58, 16,
		ic_parilti, maxf(kalinlik * 0.14, 1.1), true)
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2.from_angle(aci) * (r + kalinlik * 0.06),
		kalinlik * (0.58 + 0.28 * parlama), Color(1.0, 0.97, 0.88, 0.92 * guc))


# Patron: pürüzsüz, tek parça kavisli kraliyet tacı kalkanı (PLAN.md §41). Uçlara doğru ipek gibi
# incelir; dış kenarda 3 yumuşak altın taç kubbesi, katmanlı metalik ışıltı, ortada yuvalı yakut taş.
static func _patron_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var govde := Color(PATRON_GOVDE)
	var koyu := Color(PATRON_KOYU)
	var isik := Color(PATRON_ISIK)
	var tas := Color(PATRON_TAS)
	govde.a *= guc
	koyu.a *= guc
	isik.a *= guc
	tas.a *= guc
	if isima > 0.0:
		var hale := govde
		hale.a = (0.36 + 0.48 * parlama) * isima * guc
		var tasma: float = YAY_GENISLIGI * 0.18
		Isima.yay(tuval, merkez, r, aci - half - tasma, aci + half + tasma, NOKTA_SAYISI, hale,
			kalinlik * (3.2 + 1.5 * parlama))
	# Tek parça smooth taç profili: dışta 3 yumuşak kubbe (ortada yüksek, yanlarda zarif omuzlar).
	var n := 48
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var parlak_serit := PackedVector2Array()
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = pow(sin(u * PI), 0.72)
		var kubbe_orta: float = exp(-pow((u - 0.50) / 0.105, 2.0)) * 0.62
		var kubbe_yan: float = (exp(-pow((u - 0.27) / 0.085, 2.0)) + exp(-pow((u - 0.73) / 0.085, 2.0))) * 0.34
		var dis_r: float = r + kalinlik * (0.44 * env + (kubbe_orta + kubbe_yan) * env)
		var ic_r: float = r - kalinlik * (0.44 * pow(sin(u * PI), 0.85))
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * dis_r)
		ic.append(merkez + yon * ic_r)
		if u >= 0.12 and u <= 0.88:
			parlak_serit.append(merkez + yon * lerpf(ic_r, dis_r, 0.66))
	var govde_pts := dis.duplicate()
	var ic_ters := ic.duplicate()
	ic_ters.reverse()
	govde_pts.append_array(ic_ters)
	tuval.draw_colored_polygon(govde_pts, govde)
	# Yumuşak metalik ışık şeridi ve koyu altın konturlar.
	if parlak_serit.size() >= 2:
		tuval.draw_polyline(parlak_serit, Color(isik, 0.72 * guc), maxf(kalinlik * 0.22, 1.3), true)
	tuval.draw_polyline(dis, Color(isik, 0.88 * guc), maxf(kalinlik * 0.11, 1.1), true)
	tuval.draw_polyline(ic, koyu, maxf(kalinlik * 0.14, 1.2), true)
	# 3 taç kubbesinin ucunda ince inci/altın parıltı damlaları.
	for u_tepe: float in [0.27, 0.50, 0.73]:
		var a_t: float = aci - half + u_tepe * YAY_GENISLIGI
		var yuk: float = 1.06 if is_equal_approx(u_tepe, 0.50) else 0.74
		var p_t := merkez + Vector2.from_angle(a_t) * (r + kalinlik * yuk)
		tuval.draw_circle(p_t, maxf(kalinlik * (0.14 if is_equal_approx(u_tepe, 0.50) else 0.10), 1.2), isik, true, -1.0, true)
	# Ortada altın yuvaya oturmuş fasetli yakut taş.
	var orta := merkez + Vector2.from_angle(aci) * (r + kalinlik * 0.08)
	var tas_r: float = maxf(kalinlik * 0.36, 1.6)
	tuval.draw_circle(orta, tas_r * 1.26, koyu, true, -1.0, true)
	tuval.draw_circle(orta, tas_r, tas, true, -1.0, true)
	tuval.draw_circle(orta + Vector2.from_angle(aci - 0.5) * (tas_r * 0.32), tas_r * 0.32, Color(1.0, 0.85, 0.88, 0.88 * guc), true, -1.0, true)
	tuval.draw_arc(orta, tas_r * 1.04, 0.0, TAU, 20, isik, maxf(kalinlik * 0.08, 1.0), true)
	# Yay boyunca yumuşakça süzülen parıltı.
	var p := merkez + Vector2.from_angle(aci + sin(zaman * 1.6) * half * 0.72) * (r + kalinlik * 0.14)
	MaviOkCizim.yildiz_ciz(tuval, p, kalinlik * (0.62 + 0.22 * parlama), Color(isik, 0.92 * guc))


# Katana: yayın kendisi kavisli bir samuray kılıcı (§48 B, 1000 seri ödülü). Bir uçta sivri kissaki, dış
# kenarda parlak ağız ve dalgalı hamon çizgisi, içte koyu sırt; diğer uçta altın tsuba ve kırmızı sargılı sap.
# Namlu boyunca ara ara ışık süzülür. Kılıç tam 90° yaya sığar (çarpışma yayı değişmez).
static func _katana_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var bas: float = aci - half
	var celik := Color(KATANA_CELIK, guc)
	var agiz := Color(KATANA_AGIZ, guc)
	var sirt := Color(KATANA_SIRT, guc)
	var tsuba := Color(KATANA_TSUBA, guc)
	var sap := Color(KATANA_SAP, guc)
	var ito := Color(KATANA_ITO, guc)
	var namlu_son: float = bas + YAY_GENISLIGI * KATANA_NAMLU_ORANI
	if isima > 0.0:
		var hale := Color(KATANA_AGIZ, (0.22 + 0.35 * parlama) * isima * guc)
		Isima.yay(tuval, merkez, r, bas, namlu_son, NOKTA_SAYISI, hale, kalinlik * (2.6 + 1.2 * parlama))
	# Namlu: dış kenar ağız (oklara bakan taraf), iç kenar sırt; kissaki ucunda incelir.
	var genislik: float = kalinlik * 0.78
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	var hamon := PackedVector2Array()
	var n := NOKTA_SAYISI
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = bas + u * (namlu_son - bas)
		var uc: float = clampf(u / 0.22, 0.0, 1.0)
		var dis_r: float = r + genislik * (0.5 * pow(uc, 0.6) - 0.15 * (1.0 - uc))
		var ic_r: float = r - genislik * (0.5 * pow(uc, 1.6) + 0.15 * (1.0 - uc))
		dis.append(merkez + Vector2.from_angle(a) * dis_r)
		ic.append(merkez + Vector2.from_angle(a) * ic_r)
		var dalga: float = 0.08 * sin(u * 46.0) + 0.04 * sin(u * 97.0)
		hamon.append(merkez + Vector2.from_angle(a) * (r + genislik * (0.12 + dalga) * uc))
	var govde := dis.duplicate()
	var ters := ic.duplicate()
	ters.reverse()
	govde.append_array(ters)
	tuval.draw_colored_polygon(govde, celik)
	tuval.draw_polyline(hamon, Color(agiz, 0.75 * guc), maxf(kalinlik * 0.07, 1.0), true)
	tuval.draw_polyline(dis, agiz, maxf(kalinlik * 0.12, 1.0), true)
	tuval.draw_polyline(ic, sirt, maxf(kalinlik * 0.1, 1.0), true)
	# Tsuba: namlu ile sap arasında altın disk.
	var tsuba_aci: float = namlu_son + YAY_GENISLIGI * 0.025
	var tsuba_m := merkez + Vector2.from_angle(tsuba_aci) * r
	var tsuba_r: float = kalinlik * 0.62
	tuval.draw_circle(tsuba_m, tsuba_r, tsuba, true, -1.0, true)
	tuval.draw_arc(tsuba_m, tsuba_r, 0.0, TAU, 20, Color(sirt, 0.9 * guc), maxf(kalinlik * 0.08, 1.0), true)
	tuval.draw_circle(tsuba_m, tsuba_r * 0.32, sap, true, -1.0, true)
	# Sap: koyu gövde, üstünde çapraz kırmızı sargı baklavaları, ucunda küçük altın kapak.
	var sap_bas: float = tsuba_aci + YAY_GENISLIGI * 0.035
	var sap_son: float = aci + half
	tuval.draw_arc(merkez, r, sap_bas, sap_son, 12, sap, kalinlik * 0.5, true)
	var sargi := 4
	for i in sargi:
		var a: float = lerpf(sap_bas, sap_son, (float(i) + 0.5) / float(sargi))
		var m := merkez + Vector2.from_angle(a) * r
		var yon := Vector2.from_angle(a + PI * 0.5)
		var dik := Vector2.from_angle(a)
		var b: float = kalinlik * 0.2
		tuval.draw_colored_polygon(PackedVector2Array([m + yon * b, m + dik * b, m - yon * b, m - dik * b]), ito)
	tuval.draw_circle(merkez + Vector2.from_angle(sap_son) * r, kalinlik * 0.24, tsuba, true, -1.0, true)
	# Namlu boyunca süzülen ışık (her 2,2 sn'de bir geçer).
	var gecis: float = fmod(zaman, 2.2) / 1.1
	if gecis < 1.0:
		var a: float = lerpf(bas, namlu_son, gecis)
		var p := merkez + Vector2.from_angle(a) * (r + genislik * 0.3)
		MaviOkCizim.yildiz_ciz(tuval, p, kalinlik * (0.55 + 0.3 * parlama) * sin(gecis * PI), Color(agiz, 0.95 * guc))


static func _kanat_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	if isima > 0.0:
		var hale := Color(KANAT_KREM)
		hale.a = (0.32 + 0.44 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.12, aci + half + 0.12, NOKTA_SAYISI, hale,
			kalinlik * (3.1 + 1.5 * parlama))
	var katmanlar: Array = [
		{ "boy": 1.0, "renk": Color(KANAT_KREM, 0.58 * guc) },
		{ "boy": 0.86, "renk": Color("#F8FAFC", 0.88 * guc) },
		{ "boy": 0.62, "renk": Color(1.0, 1.0, 1.0, guc) },
	]
	var n := 40
	for ki in katmanlar.size():
		var kat: Dictionary = katmanlar[ki]
		var boy: float = float(kat["boy"])
		var dis := PackedVector2Array()
		var ic := PackedVector2Array()
		for i in n + 1:
			var u: float = float(i) / float(n)
			var a: float = aci - half + u * YAY_GENISLIGI
			var env: float = sin(u * PI)
			var tuy: float = pow(absf(sin(u * PI * 6.0)), 0.7) * 0.28 * (1.0 - float(ki) * 0.25)
			var yon := Vector2.from_angle(a)
			dis.append(merkez + yon * (r + kalinlik * (0.36 + tuy) * env * boy))
			ic.append(merkez + yon * (r - kalinlik * 0.34 * pow(env, 0.9) * boy))
		ic.reverse()
		dis.append_array(ic)
		tuval.draw_colored_polygon(dis, kat["renk"])
	tuval.draw_arc(merkez, r - kalinlik * 0.14, aci - half * 0.82, aci + half * 0.82, 24,
		Color(KANAT_ALTIN, 0.92 * guc), maxf(kalinlik * 0.16, 1.4), true)
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2.from_angle(aci) * (r + kalinlik * 0.12),
		kalinlik * (0.68 + 0.30 * parlama), Color("#FEF08A", 0.95 * guc))


static func _sarmasik_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	if isima > 0.0:
		var hale := Color(SARMASIK_YAPRAK)
		hale.a = (0.30 + 0.42 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.10, aci + half + 0.10, NOKTA_SAYISI, hale,
			kalinlik * (2.9 + 1.4 * parlama))
	for dal in 2:
		var pts := PackedVector2Array()
		for i in 37:
			var u: float = float(i) / 36.0
			var a: float = aci - half + u * YAY_GENISLIGI
			var env: float = sin(u * PI)
			var ofset: float = sin(u * PI * 4.0 + float(dal) * PI + zaman * 1.2) * kalinlik * 0.24 * env
			pts.append(merkez + Vector2.from_angle(a) * (r + ofset))
		var rc: Color = Color(SARMASIK_KOYU, guc) if dal == 0 else Color(SARMASIK_ACIK, 0.92 * guc)
		tuval.draw_polyline(pts, rc, maxf(kalinlik * (0.38 if dal == 0 else 0.20), 1.4), true)
	var yaprak_u: Array[float] = [0.20, 0.38, 0.62, 0.80]
	for idx in yaprak_u.size():
		var u: float = yaprak_u[idx]
		var a: float = aci - half + u * YAY_GENISLIGI
		var sgn: float = 1.0 if idx % 2 == 0 else -1.0
		var pm := merkez + Vector2.from_angle(a) * (r + sgn * kalinlik * 0.28)
		var egim: float = a + sgn * 0.55
		var y_pts := PackedVector2Array()
		for j in 12:
			var ang: float = TAU * float(j) / 12.0
			y_pts.append(pm + Vector2(cos(ang) * kalinlik * 0.42, sin(ang) * kalinlik * 0.18).rotated(egim))
		tuval.draw_colored_polygon(y_pts, Color(SARMASIK_YAPRAK, 0.95 * guc))
	var orta := merkez + Vector2.from_angle(aci) * (r + kalinlik * 0.05)
	tuval.draw_circle(orta, maxf(kalinlik * 0.34, 1.6), Color(SARMASIK_CICEK, guc), true, -1.0, true)
	tuval.draw_circle(orta, maxf(kalinlik * 0.16, 1.0), Color("#FEF08A", guc), true, -1.0, true)


static func _simsek_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, zaman: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	if isima > 0.0:
		var hale := Color(SIMSEK_ELEKTRIK)
		hale.a = (0.40 + 0.48 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.12, aci + half + 0.12, NOKTA_SAYISI, hale,
			kalinlik * (3.3 + 1.6 * parlama))
	var n := 32
	var dis := PackedVector2Array()
	var ic := PackedVector2Array()
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = aci - half + u * YAY_GENISLIGI
		var env: float = pow(sin(u * PI), 0.70)
		var yon := Vector2.from_angle(a)
		dis.append(merkez + yon * (r + kalinlik * 0.46 * env))
		ic.append(merkez + yon * (r - kalinlik * 0.38 * env))
	var govde := dis.duplicate()
	var ic_ters := ic.duplicate()
	ic_ters.reverse()
	govde.append_array(ic_ters)
	tuval.draw_colored_polygon(govde, Color(SIMSEK_ZIRH, guc))
	tuval.draw_polyline(dis, Color(SIMSEK_ELEKTRIK, 0.92 * guc), maxf(kalinlik * 0.13, 1.2), true)
	tuval.draw_polyline(ic, Color(SIMSEK_ELEKTRIK, 0.78 * guc), maxf(kalinlik * 0.11, 1.1), true)
	var ark := PackedVector2Array()
	for i in 27:
		var u: float = float(i) / 26.0
		var a: float = aci - half * 0.90 + u * YAY_GENISLIGI * 0.90
		var env: float = sin(u * PI)
		var tit: float = (sin(u * 28.0 + zaman * 18.0) * 0.25 + cos(u * 47.0 - zaman * 23.0) * 0.18) * kalinlik * env
		ark.append(merkez + Vector2.from_angle(a) * (r + tit))
	tuval.draw_polyline(ark, Color(SIMSEK_ARK, 0.96 * guc), maxf(kalinlik * 0.20, 1.6), true)
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2.from_angle(aci) * r,
		kalinlik * (0.58 + 0.32 * parlama), Color(1.0, 1.0, 1.0, 0.96 * guc))


# Gardını Al (Ruh): ince, düzleştirilmiş 90° yay, keskin köşe ve tamamen düz iç kol.
# Ok bloklandığında (parlama > 0) yalnızca eğik yay tarafı anlık kırmızı parlar; düz iç kol mavi kalır.
static func _ruh_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var a_bas: float = aci - half
	var a_son: float = aci + half
	var p_kirmizi: float = clampf(parlama, 0.0, 1.0)
	var kol_mavi := Color(RUH_MAVI)
	var yay_renk: Color = kol_mavi.lerp(Color(RUH_KIRMIZI), p_kirmizi)
	var kol_acik := Color(RUH_ACIK)
	var yay_acik: Color = kol_acik.lerp(Color(RUH_KIRMIZI_ACIK), p_kirmizi)
	kol_mavi.a *= guc
	yay_renk.a *= guc
	kol_acik.a *= guc
	yay_acik.a *= guc
	var w: float = maxf(kalinlik * 0.40, 2.0)
	var duzluk: float = 0.60
	var p_uc_bas: Vector2 = merkez + Vector2.from_angle(a_bas) * r
	var p_uc_son: Vector2 = merkez + Vector2.from_angle(a_son) * r
	var n: int = 28
	var omurga := PackedVector2Array()
	for i in n + 1:
		var u: float = float(i) / float(n)
		var a: float = lerpf(a_bas, a_son, u)
		var yay_p: Vector2 = merkez + Vector2.from_angle(a) * r
		var kiris_p: Vector2 = p_uc_bas.lerp(p_uc_son, u)
		var p_orta: Vector2 = yay_p.lerp(kiris_p, duzluk)
		omurga.append(p_orta + Vector2.from_angle(aci) * (r * 0.16))
	if isima > 0.0:
		var hale: Color = Color(RUH_HALE).lerp(Color(RUH_KIRMIZI), p_kirmizi)
		var taban_alfa: float = (0.40 + 0.48 * p_kirmizi) * isima * guc
		var h_renkler := PackedColorArray()
		h_renkler.resize(omurga.size())
		for i in omurga.size():
			var u: float = float(i) / float(n)
			var c := hale
			c.a = taban_alfa * smoothstep(0.0, 0.22, u) * smoothstep(0.0, 0.22, 1.0 - u)
			h_renkler[i] = c
		Isima.serit(tuval, omurga, h_renkler, w * (4.4 + 2.0 * p_kirmizi), false)
	var dis_yay := PackedVector2Array()
	var ic_yay := PackedVector2Array()
	for i in n + 1:
		var t_vec: Vector2
		if i == 0:
			t_vec = (omurga[1] - omurga[0]).normalized()
		elif i == n:
			t_vec = (omurga[n] - omurga[n - 1]).normalized()
		else:
			t_vec = (omurga[i + 1] - omurga[i - 1]).normalized()
		var dis_n := Vector2(t_vec.y, -t_vec.x)
		if dis_n.dot(omurga[i] - merkez) < 0.0:
			dis_n = -dis_n
		dis_yay.append(omurga[i] + dis_n * (w * 0.5))
		ic_yay.append(omurga[i] - dis_n * (w * 0.5))
	var p_bas_ic: Vector2 = ic_yay[0]
	var p_bas_dis: Vector2 = dis_yay[0]
	var teget_bas: Vector2 = (omurga[1] - omurga[0]).normalized()
	var rad_bas: Vector2 = (p_bas_dis - p_bas_ic).normalized()
	# İç kol tamamen dümdüz (yayın kirişine paralel, kalkan yönüne tam dik).
	var kol_yon: Vector2 = (p_uc_son - p_uc_bas).normalized()
	var kol_dis_normal := Vector2(-kol_yon.y, kol_yon.x)
	if kol_dis_normal.dot(rad_bas) > 0.0:
		kol_dis_normal = -kol_dis_normal
	var kol_dis_bas: Vector2 = p_bas_ic + kol_dis_normal * w
	var denom: float = teget_bas.x * kol_yon.y - teget_bas.y * kol_yon.x
	var miter_dis: Vector2 = p_bas_dis - teget_bas * (w * 1.1)
	if absf(denom) > 0.001:
		var diff: Vector2 = kol_dis_bas - p_bas_dis
		var t: float = (diff.x * kol_yon.y - diff.y * kol_yon.x) / denom
		miter_dis = p_bas_dis + teget_bas * clampf(t, -w * 3.8, -w * 0.2)
	var kol_boy: float = r * 0.78
	var kol_uc_ic: Vector2 = p_bas_ic + kol_yon * kol_boy
	var kol_uc_dis: Vector2 = kol_uc_ic + kol_dis_normal * w
	# Düz iç kol önce (her zaman mavi); eğik yay üstte (ok değince kırmızı parlar).
	var kol_poly := PackedVector2Array([miter_dis, kol_uc_dis, kol_uc_ic, p_bas_ic])
	tuval.draw_colored_polygon(kol_poly, kol_mavi)
	var yay_poly := PackedVector2Array([miter_dis])
	yay_poly.append_array(dis_yay)
	var ic_ters := ic_yay.duplicate()
	ic_ters.reverse()
	yay_poly.append_array(ic_ters)
	tuval.draw_colored_polygon(yay_poly, yay_renk)
	var kenar_kal: float = maxf(w * 0.16, 1.1)
	tuval.draw_line(miter_dis, kol_uc_dis, Color(kol_acik, 0.78 * guc), kenar_kal, true)
	var dis_yay_hat := PackedVector2Array([miter_dis])
	for i in range(1, dis_yay.size()):
		dis_yay_hat.append(dis_yay[i])
	tuval.draw_polyline(dis_yay_hat, Color(yay_acik, 0.88 * guc), kenar_kal, true)


static func _kapali_kenar(tuval: CanvasItem, noktalar: PackedVector2Array, renk: Color, kalinlik: float) -> void:
	if noktalar.size() < 2:
		return
	var kapali := noktalar.duplicate()
	kapali.append(noktalar[0])
	tuval.draw_polyline(kapali, renk, kalinlik, true)

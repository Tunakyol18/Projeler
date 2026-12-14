class_name KalkanCizim

# 6 kalkan görünümünün saf 2D vektör çizimi (_draw + Isima). 90° çarpışma yayı her skinde birebir korunur;
# ayna kalkanı (karşı yay) da aynı stilin yarı saydam/incelmiş halini çizer.

const VARSAYILAN: String = "kalp"
const SIRA: Array[String] = ["kalp", "tel", "alev", "kristal", "reaktor", "nova", "hilal", "patron", "katana"]
const FIYATLAR: Dictionary = {
	"kalp": 0, "tel": 5, "alev": 12, "kristal": 30, "reaktor": 40, "nova": 50, "hilal": 50,
	"patron": -1,  # Satılmaz: yalnızca "Kimmiş Patron?" başarımı toplanınca açılır (PLAN.md §41).
	"katana": -1,  # Satılmaz: tek oyunda 1000 seri görevi (GOREV_SERI_7) toplanınca açılır (§48 B).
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
			_kristal_ciz(tuval, merkez, yaricap, aci, kalinlik, parlama, guc, isima)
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


static func _kristal_ciz(tuval: CanvasItem, merkez: Vector2, r: float, aci: float,
		kalinlik: float, parlama: float, guc: float, isima: float) -> void:
	var half: float = YAY_GENISLIGI * 0.5
	var mavi: Color = Tema.renk("mavi_ok")
	var mor: Color = Tema.renk("mavi_ok_parilti")
	var kenar: Color = Tema.renk("mavi_ok_cekirdek")
	kenar.a *= guc
	if isima > 0.0:
		var hale := mavi
		hale.a = (0.38 + 0.45 * parlama) * isima * guc
		Isima.yay(tuval, merkez, r, aci - half - 0.15, aci + half + 0.15, 24, hale, kalinlik * (3.2 + 1.5 * parlama))
	var parca: int = 5
	var dis: Array[Vector2] = []
	var ic: Array[Vector2] = []
	for i in parca + 1:
		var u: float = float(i) / float(parca)
		var a: float = aci - half + u * YAY_GENISLIGI
		var tepe: float = 0.15 if (i == 0 or i == parca) else 1.0
		dis.append(merkez + Vector2.from_angle(a) * (r + kalinlik * 0.65 * tepe))
		ic.append(merkez + Vector2.from_angle(a) * (r - kalinlik * 0.55 * tepe))
	for i in parca:
		var dortgen := PackedVector2Array([dis[i], dis[i + 1], ic[i + 1], ic[i]])
		var dolgu: Color = mavi if i % 2 == 0 else (Color("#A9EEFF") if i == 2 else mor)
		dolgu.a *= guc
		tuval.draw_colored_polygon(dortgen, dolgu)
		_kapali_kenar(tuval, dortgen, kenar, maxf(kalinlik * 0.16, 1.3))
	var par := Color(1.0, 1.0, 1.0, 0.92 * guc)
	MaviOkCizim.yildiz_ciz(tuval, merkez + Vector2.from_angle(aci) * (r + kalinlik * 0.08),
		kalinlik * (0.68 + 0.35 * parlama), par)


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


# Patron: altın, taç dişli kalkan. Uçlar kalp kalkanı gibi sivri incelir; dış kenarda 5 taç dişi,
# yayın ortasında kırmızı taş, üstünde hafifçe gezen parıltı (PLAN.md §41).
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
		hale.a = (0.35 + 0.5 * parlama) * isima * guc
		var tasma: float = YAY_GENISLIGI * 0.2
		Isima.yay(tuval, merkez, r, aci - half - tasma, aci + half + tasma, NOKTA_SAYISI, hale,
			kalinlik * (3.2 + 1.6 * parlama))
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
	tuval.draw_colored_polygon(dis, govde)
	var kenar := PackedVector2Array()
	for i in NOKTA_SAYISI + 1:
		kenar.append(dis[i])
	tuval.draw_polyline(kenar, koyu, maxf(kalinlik * 0.13, 1.1), true)
	# Dış kenarda 5 taç dişi (üçgen, tepesi dışa bakar).
	var tac := 5
	for i in tac:
		var u: float = (float(i) + 0.5) / float(tac)
		var a: float = aci - half + u * YAY_GENISLIGI
		var taban: float = r + kalinlik * 0.28
		var boy: float = kalinlik * 0.85
		var yari: float = kalinlik * 0.62 / maxf(r, 1.0)
		var tepe := merkez + Vector2.from_angle(a) * (taban + boy)
		var sol := merkez + Vector2.from_angle(a - yari) * taban
		var sag := merkez + Vector2.from_angle(a + yari) * taban
		tuval.draw_colored_polygon(PackedVector2Array([sol, tepe, sag]), govde)
		tuval.draw_polyline(PackedVector2Array([sol, tepe, sag]), koyu, maxf(kalinlik * 0.1, 1.0), true)
	# Yayın ortasında küçük kırmızı taş.
	var orta := merkez + Vector2.from_angle(aci) * r
	var tas_r: float = maxf(kalinlik * 0.34, 1.2)
	tuval.draw_circle(orta, tas_r, tas, true, -1.0, true)
	tuval.draw_arc(orta, tas_r, 0.0, TAU, 16, isik, maxf(kalinlik * 0.08, 1.0), true)
	# Yayın üstünde hafifçe gezen parıltı.
	var p := merkez + Vector2.from_angle(aci + sin(zaman * 1.8) * half * 0.75) * r
	MaviOkCizim.yildiz_ciz(tuval, p, kalinlik * (0.7 + 0.2 * parlama), Color(isik, 0.92 * guc))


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


static func _kapali_kenar(tuval: CanvasItem, noktalar: PackedVector2Array, renk: Color, kalinlik: float) -> void:
	if noktalar.size() < 2:
		return
	var kapali := noktalar.duplicate()
	kapali.append(noktalar[0])
	tuval.draw_polyline(kapali, renk, kalinlik, true)

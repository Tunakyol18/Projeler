class_name SaldiriGorseli
extends Control

# Bölümler ekranında bir saldırının durağan resmi (PLAN.md §19.5; taslak:
# build/ses_deneme/saldiri_gorselleri.html). Çizim 200×200 birimlik kutuda, merkez (100, 100);
# kutu Control'ün kısa kenarına ölçeklenir. Açılar derece, 0° sağ, saat yönünde artar (ekranda y aşağı).
# Taslaktaki SVG ışığı Isima ile, bulanıklık ise yumuşak kenarlı kalın şeritle taklit edilir.
# kilitli: aynı çizim renksiz, soluk gri ve ortasında kilit; yakinda: yalnızca çember ve "?" (PLAN.md §20).

const ADLAR := ["KISKAC", "YAGMUR", "GIRDAP", "PINGPONG", "KUSATMA", "ALDATMACA", "FIRTINA", "BUMERANG"]
const ArenaCizimBetik := preload("res://scriptler/arena_cizim.gd")

const BIRIM := 200.0
const MERKEZ := Vector2(100.0, 100.0)
const KALP_YARICAP := 13.0
const KALKAN_YARICAP := 31.0
const KALKAN_KALINLIK := 5.5
const KALKAN_GEN := 90.0
const ZEMIN_YARICAP := 92.0
const OK_BOY := 15.0
const OK_UC := 4.2
const OK_KALINLIK := 2.4
const IZ_PARCA := 5.0
const ISIK_ALFA := 0.45        # Işık katmanı (Tema "isima" ile çarpılır).
const ISIK_KAT := 2.6          # Işık şeridinin kalınlığı, çizginin katı.
const BULANIK_KAT := 1.8       # Bulanık yayın kalınlığı, çizginin katı.
const NOKTA_SAYISI := 20
# Girdap: oyundaki sarmal yol (OkYolu.SARMAL); doğma yarıçapı ve iz boyu (Tema iz 0,11 / doğma 0,45).
const DOGMA := 90.0
const IZ_ORAN := 0.244
const SARMAL_IZ_PARCA := 14
const KILITLI_ALFA := 0.25     # Kilitli çizim Tema "yazi" rengiyle bu saydamlıkta.
const KILIT_BOYU := 56.0       # Birim.
const SORU_BOYU := 96.0        # "Pek yakında"daki "?" (birim).
const SORU_ALFA := 0.5

var ad := "":
	set(deger):
		ad = deger
		queue_redraw()

var kilitli := false:
	set(deger):
		kilitli = deger
		queue_redraw()
var yakinda := false:
	set(deger):
		yakinda = deger
		queue_redraw()

var _k := 1.0
var _kayma := Vector2.ZERO
var _isima := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func cizer_var(ad_: String) -> bool:
	return ad_ in ADLAR


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_k = minf(size.x, size.y) / BIRIM
	_kayma = (size - Vector2.ONE * BIRIM * _k) / 2.0
	_isima = 0.0 if kilitli else Tema.efekt("isima")
	draw_arc(_n(MERKEZ), ZEMIN_YARICAP * _k, 0.0, TAU, 64, _renk("kilavuz", 0.7), 1.2 * _k, true)
	if yakinda:
		_soru_isareti()
		return
	match ad:
		"KISKAC": _kiskac()
		"KUSATMA": _kusatma()
		"GIRDAP": _girdap()
		"PINGPONG": _pingpong()
		"YAGMUR": _yagmur()
		"ALDATMACA": _aldatmaca()
		"FIRTINA": _firtina()
		"BUMERANG": _bumerang()
		_:
			_kalp()
			_yay(-90.0)
	if kilitli:
		KilitSimgesi.ciz(self, _n(MERKEZ), KILIT_BOYU * _k, _alfali(Tema.renk("yazi"), 0.85))


func _soru_isareti() -> void:
	var yazi_tipi: Font = ArayuzStil.BASLIK_FONTU
	var boy := maxi(int(SORU_BOYU * _k), 8)
	var olcu := yazi_tipi.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var taban := _n(MERKEZ) + Vector2(-olcu.x / 2.0, yazi_tipi.get_ascent(boy) / 2.0 - yazi_tipi.get_descent(boy) / 2.0)
	draw_string(yazi_tipi, taban, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, boy, _renk("yazi", SORU_ALFA))


# --- Saldırılar ---

# Ayna açık: kalkan sağda, aynası solda; iki yandan gelen oklar ikisinde birden kırılır.
# Sağ altta "çift dokun" ipucu halkaları.
func _kiskac() -> void:
	_kalp()
	_yay(0.0)
	_yay(180.0, {"op": 0.85})
	_gelen(80.0, -90.0, {"op": 0.45, "iz": 2})
	_gelen(80.0, 90.0, {"op": 0.45, "iz": 2})
	_gelen(35.5, 0.0, {"iz": 4})
	_gelen(35.5, 180.0, {"iz": 4})
	_kivilcim(34.0, 0.0)
	_kivilcim(34.0, 180.0)
	var dokunus := _n(Vector2(178.0, 178.0))
	draw_circle(dokunus, 2.6 * _k, _renk("kalkan"), true, -1.0, true)
	draw_arc(dokunus, 7.0 * _k, 0.0, TAU, 32, _renk("kalkan"), 1.4 * _k, true)
	draw_arc(dokunus, 12.0 * _k, 0.0, TAU, 40, _renk("kalkan", 0.6), 1.0 * _k, true)


# Kalkan net olarak sağda; arkasında solan hayaletleri ve hız yayları çok hızlı döndüğünü anlatır.
func _kusatma() -> void:
	_kalp()
	for i in 11:
		_yay(-30.0 * (i + 1), {"op": 0.42 * (1.0 - i / 11.0), "bulanik": true, "w": 6.0, "gen": 70.0})
	for katman in [[40.0, 0.55], [44.5, 0.3]]:
		for i in 6:
			_yay(-14.0 - i * 14.0, {"r": katman[0], "gen": 14.0, "w": 1.3, "op": katman[1] * (1.0 - i / 6.0)})
	_yay(0.0)
	_gelen(40.0, 3.0, {"renk": "siradaki_ok", "iz": 2})
	for o in [[80.0, -4.0], [57.0, -86.0], [84.0, -95.0], [50.0, 184.0], [78.0, 176.0], [66.0, 94.0], [86.0, 87.0]]:
		_gelen(o[0], o[1], {"iz": 2})


# Oyundaki gibi: oklar vuracağı tarafın karşısında doğar, uzakta yarım tur döner, sonra düz iner.
func _girdap() -> void:
	_kalp()
	_yay(-90.0)
	_sarmal_ok(0.97, 180.0, {"op": 0.8})
	_sarmal_ok(0.78, 90.0, {})
	_sarmal_ok(0.6, 0.0, {})
	_sarmal_ok(0.41, -90.0, {"renk": "siradaki_ok"})


# Üst ve alt ışıklar (ping / pong); oklar iki karşı taraftan sırayla.
func _pingpong() -> void:
	var renk := _renk("kalkan", 0.18)
	var y := 14.0
	while y < 186.0:  # Eksen: üstten alta soluk kesikli çizgi.
		draw_line(_n(Vector2(MERKEZ.x, y)), _n(Vector2(MERKEZ.x, minf(y + 2.0, 186.0))), renk, 1.0 * _k, true)
		y += 7.0
	_kalp()
	_yay(90.0, {"op": 0.3, "bulanik": true, "w": 7.0})
	_yay(-90.0)
	for konum in [-90.0, 90.0]:
		_yay(konum, {"r": 86.0, "gen": 22.0, "w": 4.5})
		_yay(konum, {"r": 92.0, "gen": 14.0, "w": 1.4, "op": 0.6})
		_yay(konum, {"r": 98.0, "gen": 10.0, "w": 1.4, "op": 0.35})
	_gelen(43.0, -90.0, {"iz": 3})
	_gelen(58.0, 90.0, {"iz": 3})
	_gelen(70.0, -90.0, {"iz": 3, "op": 0.8})


# Bütün oklar üstten, farklı açılarla.
func _yagmur() -> void:
	_kalp()
	_yay(-90.0)
	_gelen(39.0, -94.0, {"renk": "siradaki_ok", "iz": 3})
	for o in [[55.0, -76.0], [66.0, -112.0], [74.0, -63.0], [84.0, -98.0]]:
		_gelen(o[0], o[1], {"iz": 3})
	_gelen(86.0, -84.0, {"iz": 2, "op": 0.7})


# Yavaş, çift görüntülü sarı ok "sıradaki" gibi durur; hızlı beyaz oklar onu sollar.
func _aldatmaca() -> void:
	_kalp()
	_yay(0.0)
	var uc := _pol(80.0, -90.0)
	_ok(uc + Vector2(4.0, 0.0), 90.0, {"renk": "siradaki_ok", "boy": 18.0, "u": 5.4, "op": 0.35, "isiksiz": true})
	_ok(uc, 90.0, {"renk": "siradaki_ok", "boy": 18.0, "u": 5.4, "iz": 6})
	_gelen(52.0, -84.0, {"hiz": true})
	_gelen(64.0, 186.0, {"hiz": true})
	_gelen(35.5, 0.0, {"iz": 3, "hiz": true})
	_kivilcim(34.0, 0.0)


# Farklı taraflardan sıkı sağanaklar; kalkan sola yeni dönmüş (arkasında dönüş izi).
func _firtina() -> void:
	_kalp()
	_yay(-150.0, {"op": 0.14, "bulanik": true, "w": 7.0})
	_yay(-118.0, {"op": 0.08, "bulanik": true, "w": 7.0})
	_yay(180.0)
	_gelen(39.0, 186.0, {"renk": "siradaki_ok", "iz": 2})
	for o in [[51.0, 174.0], [63.0, 181.0], [74.0, -80.0], [86.0, -100.0], [58.0, 104.0], [68.0, 82.0], [78.0, 96.0]]:
		_gelen(o[0], o[1], {"iz": 2})
	_gelen(87.0, 75.0, {"iz": 2, "op": 0.7})


# Bumerang: çekirdek + kalkan, sağdan rüzgarlı gelen ok ve kalkandan sekip geniş U-yayıyla
# geri dönen ok hareketi (solda dengeleyici ikinci soluk dönüş yayı).
func _bumerang() -> void:
	_kalp()
	_yay(0.0)
	# Sol tarafta daha soluk ikinci bumerang dönüş yayı (dairesel denge).
	_bumerang_donus_yayi(-1.0, 0.35)
	_ok(_pol(68.0, 166.0), -14.0, {"renk": "siradaki_ok", "op": 0.45, "iz": 2, "isiksiz": true})
	# Sağ tarafta ana gidiş-dönüş hareketi:
	# 1) Kalkandan dışa sekip yukarıdan geri kıvrılan dönüş yayı.
	_bumerang_donus_yayi(1.0, 0.85)
	# 2) Alt kolda rüzgar kalkanıyla gelen bumerang oku + kıvrımlı rüzgar yayı.
	var gelen_uc := _pol(44.0, 16.0)
	_ok(gelen_uc, 196.0, {"renk": "siradaki_ok", "iz": 3})
	var ruzgar_merkez := gelen_uc + Vector2.from_angle(deg_to_rad(16.0)) * 4.0
	draw_arc(_n(ruzgar_merkez), 10.5 * _k, deg_to_rad(196.0 - 52.0), deg_to_rad(196.0 + 52.0),
		12, _renk("ruzgar", 0.78), 2.2 * _k, true)
	# 3) Üst kolda geri dönen parlak ok (ikinci geliş).
	_ok(_pol(52.0, -18.0), 162.0, {"renk": "ok", "iz": 3})


# yon_x: +1 sağ, -1 sol. Kalkandan sekip dış çembere açılarak geri dönen kesintisiz U-yayı.
func _bumerang_donus_yayi(yon_x: float, op: float) -> void:
	var noktalar := PackedVector2Array()
	var parca := 18
	for i in parca + 1:
		var u := float(i) / float(parca)  # 0 (alt gidiş) -> 0.5 (tepe dönüş) -> 1.0 (üst dönüş)
		var aci := lerpf(0.28, -0.32, u)
		var rad := lerpf(40.0, 82.0, sin(u * PI))
		var p := Vector2(MERKEZ.x + yon_x * cos(aci) * rad, MERKEZ.y + sin(aci) * rad)
		noktalar.append(_n(p))
	var renk := _renk("ruzgar", 0.65 * op)
	if _isima > 0.0 and op > 0.5:
		for i in noktalar.size() - 1:
			var t := float(i) / float(noktalar.size() - 1)
			Isima.cizgi(self, noktalar[i], noktalar[i + 1], _renk("kalkan", 0.22 * _isima * op * t), 5.0 * _k)
	for i in noktalar.size() - 1:
		var t := 0.25 + 0.75 * (float(i) / float(noktalar.size() - 1))
		draw_line(noktalar[i], noktalar[i + 1], _alfali(renk, t), (1.4 + 1.2 * t) * _k, true)


# --- Parçalar (birimler 200'lük kutuda) ---

func _kalp() -> void:
	var noktalar: PackedVector2Array = ArenaCizimBetik.kalp_noktalari(_n(MERKEZ), KALP_YARICAP * _k)
	if _isima > 0.0:
		Isima.parilti(self, _n(MERKEZ), KALP_YARICAP * 2.0 * _k, _renk("kalp", 0.5 * _isima))
	draw_colored_polygon(noktalar, _renk("kalp"))


# Kalbin çevresinde, aci yönüne bakan kalkan yayı. o: r, w, gen, op, renk, bulanik.
func _yay(aci: float, o := {}) -> void:
	var r: float = o.get("r", KALKAN_YARICAP) * _k
	var w: float = o.get("w", KALKAN_KALINLIK) * _k
	var gen: float = o.get("gen", KALKAN_GEN)
	var renk := _renk(o.get("renk", "kalkan"), o.get("op", 1.0))
	var bas := deg_to_rad(aci - gen / 2.0)
	var son := deg_to_rad(aci + gen / 2.0)
	var nokta := maxi(4, int(gen / 4.0))
	if o.get("bulanik", false):
		Isima.yay(self, _n(MERKEZ), r, bas, son, nokta, renk, w * BULANIK_KAT)
		return
	if _isima > 0.0:
		var hale := renk
		hale.a *= ISIK_ALFA * _isima
		Isima.yay(self, _n(MERKEZ), r, bas, son, nokta, hale, w * ISIK_KAT)
	draw_arc(_n(MERKEZ), r, bas, son, nokta, renk, w, true)
	for a in [bas, son]:  # Yuvarlak uçlar.
		draw_circle(_n(MERKEZ) + Vector2.from_angle(a) * r, w / 2.0, renk, true, -1.0, true)


# konum yönünde, merkezden r uzakta, kalbe doğru gelen ok.
func _gelen(r: float, konum: float, o := {}) -> void:
	_ok(_pol(r, konum), konum + 180.0, o)


# Ucu uc olan, aci yönünde giden ok. o: renk, boy, u (baş), w, iz (solan parça sayısı), hiz
# (yanlarında hız çizgileri), op, isiksiz.
func _ok(uc: Vector2, aci: float, o := {}) -> void:
	var op: float = o.get("op", 1.0)
	var renk := _renk(o.get("renk", "ok"), op)
	var boy: float = o.get("boy", OK_BOY)
	var u: float = o.get("u", OK_UC)
	var iz: int = o.get("iz", 0)
	var d := Vector2.from_angle(deg_to_rad(aci))
	var n := Vector2(-d.y, d.x)
	var kuyruk := uc - boy * d
	for i in iz:
		var a := kuyruk - i * IZ_PARCA * d
		var oran := 1.0 - float(i) / iz
		_cizgi(a, a - IZ_PARCA * d, _alfali(renk, 0.5 * oran), 2.2 * oran)
	if o.get("hiz", false):
		for yan in [-1.0, 1.0]:
			var kay: Vector2 = yan * 4.5 * n
			_cizgi(kuyruk + kay + 3.0 * d, kuyruk + kay - 13.0 * d, _alfali(renk, 0.5), 1.0)
	var boyun := uc - u * d
	var w: float = o.get("w", OK_KALINLIK)
	if _isima > 0.0 and not o.get("isiksiz", false):
		Isima.cizgi(self, _n(kuyruk), _n(uc), _alfali(renk, ISIK_ALFA * _isima), w * ISIK_KAT * _k)
	_cizgi(kuyruk, boyun, renk, w)
	var taban := uc - 1.4 * u * d
	draw_colored_polygon(PackedVector2Array([_n(uc), _n(taban + 0.8 * u * n), _n(taban - 0.8 * u * n)]), renk)


# Blok anı: kalkana çarpan okun yerinde dışa saçılan kıvılcımlar.
func _kivilcim(r: float, konum: float) -> void:
	var p := _pol(r, konum)
	if _isima > 0.0:
		Isima.parilti(self, _n(p), 14.0 * _k, _renk("ok", 0.4 * _isima))
	draw_circle(_n(p), 2.6 * _k, _renk("ok"), true, -1.0, true)
	var sapmalar := [-62.0, -38.0, -14.0, 12.0, 36.0, 60.0]
	for i in sapmalar.size():
		var d := Vector2.from_angle(deg_to_rad(konum + sapmalar[i]))
		var u1 := 5.0 + (i % 2) * 2.0
		var u2 := u1 + 6.0 + (i % 3) * 2.0
		_cizgi(p + u1 * d, p + u2 * d, _renk("siradaki_ok" if i % 2 else "kalkan"), 1.6)


# Sarmal yoldaki ok: oran 1 → 0,5 arasında sapma kadar döner, sonra düz gelir; yolu izleyen solan iz.
func _sarmal_ok(oran: float, vurus: float, o: Dictionary) -> void:
	var renk := _renk(o.get("renk", "ok"), o.get("op", 1.0))
	for i in SARMAL_IZ_PARCA:
		var o1 := minf(oran + 0.03 + IZ_ORAN * i / SARMAL_IZ_PARCA, 1.0)
		var o2 := minf(oran + 0.03 + IZ_ORAN * (i + 1) / SARMAL_IZ_PARCA, 1.0)
		if o1 >= 1.0:
			break
		var kat := 1.0 - float(i) / SARMAL_IZ_PARCA
		_cizgi(_pol(o1 * DOGMA, _sarmal_aci(vurus, o1)), _pol(o2 * DOGMA, _sarmal_aci(vurus, o2)),
				_alfali(renk, 0.55 * kat), 2.4 * kat)
	_gelen(oran * DOGMA, _sarmal_aci(vurus, oran), o)


static func _sarmal_aci(vurus: float, oran: float) -> float:
	return vurus - 180.0 * clampf((oran - 0.5) / 0.5, 0.0, 1.0)


# --- Yardımcılar ---

func _cizgi(a: Vector2, b: Vector2, renk: Color, w: float) -> void:
	draw_line(_n(a), _n(b), renk, w * _k, true)


# Birim → Control koordinatı.
func _n(p: Vector2) -> Vector2:
	return _kayma + p * _k


static func _pol(r: float, aci: float) -> Vector2:
	return MERKEZ + Vector2.from_angle(deg_to_rad(aci)) * r


# Kilitliyken her parça renksiz, soluk gri.
func _renk(anahtar: String, alfa := 1.0) -> Color:
	if kilitli:
		return _alfali(Tema.renk("yazi"), alfa * KILITLI_ALFA)
	return _alfali(Tema.renk(anahtar), alfa)


static func _alfali(renk: Color, alfa: float) -> Color:
	var c := renk
	c.a *= alfa
	return c

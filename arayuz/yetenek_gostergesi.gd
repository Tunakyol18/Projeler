class_name YetenekGostergesi
extends Control

# Sol alttaki yetenek göstergesi (PLAN.md §19.5), dokunulmaz: solda ayna "( • )", sağda halka
# (kalbin etrafındaki yedek can). 60×26 birimlik çizim kutuya ölçeklenir.
# Ayna: hazırsa parlak, açıkken yaylar kalan süreyle kısalır. Halka: varsa parlak çember.
# Olmayan yetenek renksiz, ince gri bir taslak: ince yay / çember, içi boş nokta (kullanıcı, 2026-12-07).

const BIRIM := Vector2(60.0, 26.0)
const AYNA_MERKEZ := Vector2(14.0, 13.0)
const AYNA_YARICAP := 9.0
const AYNA_YAY := PI / 2.0
const AYNA_KALINLIK := 2.6
const AYNA_GOLGE_KALINLIK := 2.4   # Açık aynanın arkasındaki tam yay.
const AYNA_GOLGE_ALFA := 0.18
const HALKA_MERKEZ := Vector2(40.0, 13.0)
const HALKA_YARICAP := 6.5
const HALKA_KALINLIK := 1.8
const NOKTA_YARICAP := 2.6
const TASLAK_KALINLIK := 1.1   # Olmayan yeteneğin çizgileri (birim).
const TASLAK_ALFA := 0.4       # Tema "yazi" rengiyle.
const NOKTA_SAYISI := 24
const PARILTI_ALFA := 0.35     # Parlak parçaların ardındaki ışık (Tema "isima" ile çarpılır).
const PARILTI_BOYU := 2.6      # Işık yarıçapı, çizgi kalınlığının katı.

var ayna := "yok"
var kalan_oran := 0.0
var halka := false
var vurgu := 0.0:  # Kıskaç uyarısında ayna simgesinin eşzamanlı parlaması (0–1, PLAN.md §25).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, vurgu):
			vurgu = k
			queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


# hak_var: ayna kalkanı hakkı birikmiş mi; acik: şu an açık mı.
static func ayna_durumu(hak_var: bool, acik: bool) -> String:
	if acik:
		return "acik"
	return "hazir" if hak_var else "yok"


# Durum değişince yeniden çizer (ayna açıkken kalan_oran her karede değişir).
func goster(ayna_: String, kalan_oran_: float, halka_: bool) -> void:
	var oran := clampf(kalan_oran_, 0.0, 1.0)
	if ayna_ == ayna and is_equal_approx(oran, kalan_oran) and halka_ == halka:
		return
	ayna = ayna_
	kalan_oran = oran
	halka = halka_
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var k := minf(size.x / BIRIM.x, size.y / BIRIM.y)
	var kayma := (size - BIRIM * k) / 2.0
	var kalkan := Tema.renk("kalkan")
	var kalp := Tema.renk("kalp")
	var isima := Tema.efekt("isima")
	_ayna_ciz(kayma + AYNA_MERKEZ * k, k, kalkan, kalp, isima)
	_halka_ciz(kayma + HALKA_MERKEZ * k, k, kalkan, kalp, isima)


func _ayna_ciz(merkez: Vector2, k: float, kalkan: Color, kalp: Color, isima: float) -> void:
	var r := AYNA_YARICAP * k
	var ayna_renk := kalkan.lerp(Tema.renk("yazi"), 0.4 * vurgu)
	var kalin := AYNA_KALINLIK * k * (1.0 + 0.35 * vurgu)
	var parilti := PARILTI_ALFA + 0.6 * vurgu
	for yon in [0.0, PI]:
		if ayna == "yok":
			_yay(merkez, r, yon, AYNA_YAY, _taslak_rengi(), TASLAK_KALINLIK * k, 0.0)
			continue
		if ayna == "acik":
			_yay(merkez, r, yon, AYNA_YAY, _alfali(kalkan, AYNA_GOLGE_ALFA), AYNA_GOLGE_KALINLIK * k, 0.0)
		var gen := AYNA_YAY * (kalan_oran if ayna == "acik" else 1.0)
		_yay(merkez, r, yon, gen, ayna_renk, kalin, isima, parilti)
	_nokta(merkez, k, kalp, ayna != "yok", isima)


func _halka_ciz(merkez: Vector2, k: float, kalkan: Color, kalp: Color, isima: float) -> void:
	var r := HALKA_YARICAP * k
	if halka:
		if isima > 0.0:
			Isima.yay(self, merkez, r, 0.0, TAU, NOKTA_SAYISI, _alfali(kalkan, PARILTI_ALFA * isima),
					HALKA_KALINLIK * k * PARILTI_BOYU)
		draw_arc(merkez, r, 0.0, TAU, NOKTA_SAYISI * 2, kalkan, HALKA_KALINLIK * k, true)
	else:
		draw_arc(merkez, r, 0.0, TAU, NOKTA_SAYISI * 2, _taslak_rengi(), TASLAK_KALINLIK * k, true)
	_nokta(merkez, k, kalp, halka, isima)


# yon yönünde ortalanmış, gen genişliğinde yay; isima > 0 ise arkasında ışık.
func _yay(merkez: Vector2, r: float, yon: float, gen: float, renk: Color, kalinlik: float, isima: float, parilti := PARILTI_ALFA) -> void:
	if gen <= 0.001:
		return
	var bas := yon - gen / 2.0
	var son := yon + gen / 2.0
	if isima > 0.0:
		Isima.yay(self, merkez, r, bas, son, NOKTA_SAYISI, _alfali(renk, parilti * isima), kalinlik * PARILTI_BOYU)
	draw_arc(merkez, r, bas, son, NOKTA_SAYISI, renk, kalinlik, true)
	# Yuvarlak uçlar (SVG'deki stroke-linecap="round").
	if renk.a < 0.95:  # Saydam yayda uç daireleri üst üste binip parlak nokta yapar.
		return
	for a in [bas, son]:
		draw_circle(merkez + Vector2.from_angle(a) * r, kalinlik / 2.0, renk, true, -1.0, true)


func _nokta(merkez: Vector2, k: float, kalp: Color, parlak: bool, isima: float) -> void:
	var r := NOKTA_YARICAP * k
	if not parlak:  # İçi boş taslak nokta.
		draw_arc(merkez, r - TASLAK_KALINLIK * k / 2.0, 0.0, TAU, NOKTA_SAYISI, _taslak_rengi(), TASLAK_KALINLIK * k, true)
		return
	if isima > 0.0:
		Isima.parilti(self, merkez, r * 3.0, _alfali(kalp, 0.5 * isima))
	draw_circle(merkez, r, kalp, true, -1.0, true)


static func _taslak_rengi() -> Color:
	return _alfali(Tema.renk("yazi"), TASLAK_ALFA)


static func _alfali(renk: Color, alfa: float) -> Color:
	var c := renk
	c.a *= alfa
	return c

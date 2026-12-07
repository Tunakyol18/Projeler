extends Node2D

# Saldırı öğreticilerinin oyun dünyasındaki ipucu çizimleri (PLAN.md §23).
# Tema autoload'una bağlı olduğundan class_name verilmez; oyun.gd preload ile kurar.

const YAY_NOKTA := 28
const HALKA_NOKTA := 40

const YAY_KALINLIK_ORANI := 0.016     # Yağmur/Fırtına/Girdap ipucu yayı kalınlığı (kalkana yakın).
const YAY_YARICAP_KATI := 1.18        # Kalkanın hemen dış çeperi (kalkanla çakışıp kaybolmasın).
const YAY_ALFA_ALT := 0.72
const YAY_ALFA_UST := 0.94
const YAY_NABIZ_HIZI := 2.2           # Nabız frekansı (Hz).
const FIRTINA_YAY := PI / 3.0         # 60° parlayan yay (Yağmur ve Fırtına).
const GIRDAP_YAY := PI / 4.0          # 45° kısa yay.

const ALDATMACA_DONGU := 0.4
const ALDATMACA_HALKA_ORANI := 0.04
const ALDATMACA_KALINLIK_ORANI := 0.0075
const ALDATMACA_ALFA_ALT := 0.55
const ALDATMACA_ALFA_UST := 0.95

const CIFT_DONGU := 1.05
const CIFT_DALGA_SURE := 0.58
const CIFT_IKINCI_GECIKME := 0.24
const CIFT_KALINLIK_ORANI := 0.009    # Yedek can halkası kalınlığına denk belirginlik.
const CIFT_ALFA := 0.92

const KUSATMA_ADET := 3
const KUSATMA_YAZI_ORANI := 0.064     # En az iki kat büyük, tam opak sıra numaraları.
const KUSATMA_KAYMA_ORANI := 0.068

var ad := ""

var _arena: Arena
var _oklar: Array = []
var _t := 0.0
var _kalan := 0.0


func _ready() -> void:
	visible = false


func goster(ad_: String, sure := 0.0) -> void:
	ad = ad_
	_t = 0.0
	_kalan = sure
	visible = true
	queue_redraw()


func gizle() -> void:
	ad = ""
	_kalan = 0.0
	visible = false
	queue_redraw()


func guncelle(arena_: Arena, oklar_: Array, delta: float) -> void:
	_arena = arena_
	if not visible or ad == "":
		return
	_oklar = oklar_
	_t += delta
	if _kalan > 0.0:
		_kalan -= delta
		if _kalan <= 0.0:
			gizle()
			return
	queue_redraw()


func _draw() -> void:
	if _arena == null or ad == "":
		return
	var s := _arena.kisa_kenar
	var isima := Tema.efekt("isima")
	match ad:
		"YAGMUR":
			_yagmur_ciz(s, isima)
		"FIRTINA":
			_firtina_ciz(s, isima)
		"PINGPONG":
			pass  # Işıklar zaten yanıyor; çizim yok.
		"GIRDAP":
			_girdap_ciz(s, isima)
		"ALDATMACA":
			_aldatmaca_ciz(s, isima)
		"KISKAC", "AYNA":
			_cift_dokunus_ciz(s, isima)
		"KUSATMA":
			_kusatma_ciz(s)


# Yağmur: okların geldiği tarafta "burada kal" diyen kalın, parlak, nabız atan yay.
func _yagmur_ciz(s: float, isima: float) -> void:
	var hedef_yon := Yon.YOK
	for ok in _oklar:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion():
			hedef_yon = ok.yon
			break
	if hedef_yon == Yon.YOK:
		return
	var aci := Yon.aci(hedef_yon)
	var nabiz := 0.5 + 0.5 * sin(_t * TAU * YAY_NABIZ_HIZI)
	var renk := Tema.renk("vurgu")
	renk.a = lerpf(YAY_ALFA_ALT, YAY_ALFA_UST, nabiz)
	_parlak_yay_ciz(aci, FIRTINA_YAY, renk, s * YAY_KALINLIK_ORANI, isima, nabiz)


# En yakın (sıradaki) okun yön tarafında kalın, parlak, nabız atan 60°'lik yay.
func _firtina_ciz(s: float, isima: float) -> void:
	var hedef_yon := Yon.YOK
	for ok in _oklar:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion() and ok.siradaki_mi:
			hedef_yon = ok.yon
			break
	if hedef_yon == Yon.YOK:
		return
	var aci := Yon.aci(hedef_yon)
	var nabiz := 0.5 + 0.5 * sin(_t * TAU * YAY_NABIZ_HIZI)
	var renk := Tema.renk("vurgu")
	renk.a = lerpf(YAY_ALFA_ALT, YAY_ALFA_UST, nabiz)
	_parlak_yay_ciz(aci, FIRTINA_YAY, renk, s * YAY_KALINLIK_ORANI, isima, nabiz)


# Sarmal (Girdap) okların çarpacağı yön tarafında kalın, parlak, nabız atan kısa yaylar.
func _girdap_ciz(s: float, isima: float) -> void:
	var yonler := {}
	for ok in _oklar:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion() and ok.yol == OkYolu.SARMAL:
			yonler[ok.yon] = true
	var nabiz := 0.5 + 0.5 * sin(_t * TAU * YAY_NABIZ_HIZI)
	var renk := Tema.renk("kalkan")
	renk.a = lerpf(YAY_ALFA_ALT, YAY_ALFA_UST, nabiz)
	for y in yonler.keys():
		_parlak_yay_ciz(Yon.aci(y), GIRDAP_YAY, renk, s * YAY_KALINLIK_ORANI, isima, nabiz)


# Aldatmaca'nın hızlı (beyaz) oklarının çevresinde 0,4 sn'de bir parlayan belirgin halka.
func _aldatmaca_ciz(s: float, isima: float) -> void:
	var nabiz := 0.5 + 0.5 * sin(_t / ALDATMACA_DONGU * TAU)
	var renk := Tema.renk("yazi")
	renk.a = lerpf(ALDATMACA_ALFA_ALT, ALDATMACA_ALFA_UST, nabiz)
	var r := s * ALDATMACA_HALKA_ORANI
	var kalinlik := maxf(s * ALDATMACA_KALINLIK_ORANI, 2.0)
	for ok in _oklar:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion() and ok.aldatmaca and not ok.yalanci:
			if isima > 0.0:
				var hale := renk
				hale.a = (0.35 + 0.25 * nabiz) * isima
				Isima.parilti(self, ok.position, r * 2.2, hale)
			draw_arc(ok.position, r, 0.0, TAU, HALKA_NOKTA, renk, kalinlik, true)


# Kalbin üstünde iki kez genişleyip sönen belirgin çift dokunuş halkaları.
func _cift_dokunus_ciz(s: float, isima: float) -> void:
	var evre := fposmod(_t, CIFT_DONGU)
	var renk := Tema.renk("kalkan")
	var kalinlik := maxf(s * CIFT_KALINLIK_ORANI, 2.5)
	for bas: float in [0.0, CIFT_IKINCI_GECIKME]:
		var yerel: float = evre - bas
		if yerel < 0.0 or yerel > CIFT_DALGA_SURE:
			continue
		var p: float = yerel / CIFT_DALGA_SURE
		var r := lerpf(_arena.kalp_yaricapi * 0.7, _arena.kalkan_yaricapi * 1.35, 1.0 - (1.0 - p) * (1.0 - p))
		var solma := 1.0 - p * p  # Orta bölümde daha uzun süre parlak kalır, sonda söner.
		var halka := renk
		halka.a = CIFT_ALFA * solma
		if isima > 0.0:
			var hale := renk
			hale.a = 0.45 * isima * solma
			Isima.yay(self, _arena.merkez, r, 0.0, TAU, HALKA_NOKTA, hale, kalinlik * 3.0)
		draw_arc(_arena.merkez, r, 0.0, TAU, HALKA_NOKTA, halka, kalinlik, true)


# Kuşatma: kalan_sure()'ye göre ilk 3 okun yanında büyük, tam opak 1, 2, 3 numaraları.
func _kusatma_ciz(s: float) -> void:
	var yoldakiler: Array = []
	for ok in _oklar:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	if yoldakiler.is_empty():
		return
	yoldakiler.sort_custom(func(a, b): return a.kalan_sure() < b.kalan_sure())
	var boy := maxi(roundi(s * KUSATMA_YAZI_ORANI), 24)
	var renk := Tema.renk("vurgu")
	renk.a = 1.0
	var font := ArayuzStil.BASLIK_FONTU
	var adet := mini(KUSATMA_ADET, yoldakiler.size())
	for i in adet:
		var ok = yoldakiler[i]
		var metin := str(i + 1)
		var olcu := font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
		var yan := Vector2.from_angle(ok.aci() + PI * 0.5) * (s * KUSATMA_KAYMA_ORANI)
		var konum: Vector2 = ok.position + yan + Vector2(-olcu.x * 0.5, olcu.y * 0.35)
		draw_string(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)


func _parlak_yay_ciz(aci: float, genislik: float, renk: Color, kalinlik: float, isima: float, nabiz: float) -> void:
	var r := _arena.kalkan_yaricapi * YAY_YARICAP_KATI
	var bas := aci - genislik * 0.5
	var bit := aci + genislik * 0.5
	if isima > 0.0:
		var hale := renk
		hale.a = (0.42 + 0.32 * nabiz) * isima
		var tasma := genislik * 0.18
		Isima.yay(self, _arena.merkez, r, bas - tasma, bit + tasma, YAY_NOKTA, hale, kalinlik * (2.8 + 0.9 * nabiz))
	draw_arc(_arena.merkez, r, bas, bit, YAY_NOKTA, renk, kalinlik, true)

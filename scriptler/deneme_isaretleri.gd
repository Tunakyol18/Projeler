extends Node2D

# Temel öğreticinin "Kalkanı Çevir" adımındaki yön yayı (PLAN.md §56–57): dört ok işareti yok;
# yalnız istenen kenarda kalkan yayı biçiminde ince, nabız atan bir yay çizilir (vurgu rengi,
# alfa 0,35–0,8). Zorunlu adımlarda oyuncunun parmak izi ve dokunuş halkaları da burada çizilir (iz_ac).
# Tema autoload'una bağlı olduğundan class_name verilmez; oyun.gd preload ile kurar.

const YAY_ACISI := PI / 2.0    # Kalkan yayıyla aynı açıklık.
const YAY_KALINLIK_ORANI := 0.012  # Yay kalınlığı (kısa kenar oranı).
const NABIZ_HIZI := 3.0        # Alfa nabız hızı.
const NABIZ_ALFA_ALT := 0.35
const NABIZ_ALFA_UST := 0.8
const YAY_NOKTA := 24
const ISIMA_KATI := 2.6

var arena: Arena
var gorunur := false

var istenen := Yon.YOK
var iz_acik := false

var _zaman := 0.0
var _iz: Array = []        # [konum, kalan ömür] — oyuncunun parmak izi
var _halkalar: Array = []  # [konum, kalan ömür] — dokunuş halkaları

const IZ_OMRU := 0.35       # Parmak izi noktasının ömrü (sn).
const HALKA_OMRU := 0.45    # Dokunuş halkasının ömrü (sn).
const IZ_KALINLIK := 0.018  # İz kalınlığı (kısa kenar oranı).
const HALKA_ORANI := 0.07   # Dokunuş halkasının son yarıçapı (kısa kenar oranı).


func _ready() -> void:
	visible = false


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# İstenen yönü alır; yalnız o kenarda nabız atan yay gösterilir.
func goster(istenen_: int) -> void:
	istenen = istenen_ if istenen_ in Yon.HEPSI else Yon.YOK
	gorunur = istenen != Yon.YOK
	visible = gorunur or iz_acik
	queue_redraw()


func gizle() -> void:
	gorunur = false
	istenen = Yon.YOK
	visible = iz_acik
	queue_redraw()


# Oyuncunun parmak izini ve dokunuş halkalarını açar/kapatır.
func iz_ac(acik: bool) -> void:
	iz_acik = acik
	if not acik:
		_iz.clear()
		_halkalar.clear()
	visible = gorunur or iz_acik
	queue_redraw()


func iz_ekle(konum: Vector2) -> void:
	if iz_acik:
		_iz.append([konum, IZ_OMRU])


func dokunus_ekle(konum: Vector2) -> void:
	if iz_acik:
		_halkalar.append([konum, HALKA_OMRU])


func _process(delta: float) -> void:
	if not gorunur and not iz_acik:
		return
	for liste: Array in [_iz, _halkalar]:
		for i in range(liste.size() - 1, -1, -1):
			liste[i][1] = float(liste[i][1]) - delta
			if float(liste[i][1]) <= 0.0:
				liste.remove_at(i)
	if iz_acik:
		queue_redraw()
	if not gorunur:
		return
	_zaman += delta
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	if iz_acik:
		_izi_ciz()
	if not gorunur or not (istenen in Yon.HEPSI):
		return
	var s := arena.kisa_kenar
	var kalinlik := maxf(s * YAY_KALINLIK_ORANI, 2.0)
	var aci := Yon.aci(istenen)
	var bas := aci - YAY_ACISI * 0.5
	var son := aci + YAY_ACISI * 0.5
	var nabiz := 0.5 + 0.5 * sin(_zaman * NABIZ_HIZI)
	var alfa := lerpf(NABIZ_ALFA_ALT, NABIZ_ALFA_UST, nabiz)
	var renk: Color = Tema.renk("vurgu")
	renk.a = alfa
	var isima := Tema.efekt("isima")
	if isima > 0.0:
		var hale := renk
		hale.a = alfa * 0.55 * isima
		Isima.yay(self, arena.merkez, arena.kalkan_yaricapi, bas, son, YAY_NOKTA, hale, kalinlik * ISIMA_KATI)
	draw_arc(arena.merkez, arena.kalkan_yaricapi, bas, son, YAY_NOKTA, renk, kalinlik, true)


func _izi_ciz() -> void:
	var s := arena.kisa_kenar
	var renk: Color = Tema.renk("vurgu")
	var kalinlik := maxf(s * IZ_KALINLIK, 3.0)
	for i in range(1, _iz.size()):
		var c := renk
		c.a = float(_iz[i][1]) / IZ_OMRU
		draw_line(_iz[i - 1][0], _iz[i][0], c, kalinlik * c.a, true)
	for h: Array in _halkalar:
		var p: float = 1.0 - float(h[1]) / HALKA_OMRU
		var c := renk
		c.a = 1.0 - p
		draw_arc(h[0], s * HALKA_ORANI * (0.3 + 0.7 * p), 0.0, TAU, 32, c, maxf(s * 0.006, 2.0), true)

extends Node2D

# Kalbin önündeki 90 derecelik kalın yay. Çarpışma için yönü (yon) anında değişir; ekranda ise
# DONUS_SURESI içinde yumuşakça döner (gorunen_aci). Blokta kısa bir an parlar ve şişer.
# Çifte kalkan açıkken tam karşısında ikinci bir yay çizilir; kalan süreyle solup incelir.

const YAY_GENISLIGI := PI / 2.0
const KALINLIK_ORANI := 0.022
const NOKTA_SAYISI := 32
const DONUS_SURESI := 0.08     # Görünen dönüş (oynanışı etkilemez).
const PARLAMA_SURESI := 0.18   # Blok parlamasının sönme süresi.
const PARLAMA_SISME := 0.35    # Parlarken kalınlık bu oranda artar.

var arena: Arena
var yon: int = Yon.YUKARI
var karsi_oran := 0.0  # 0 = karşı kalkan yok, 1 = tam
var gorunen_aci := Yon.aci(Yon.YUKARI)
var parlama := 0.0     # 1 = blok anı, 0 = söndü

var _donus_bas := gorunen_aci
var _donus_hedef := gorunen_aci
var _donus_gecen := DONUS_SURESI


# Görünen açıdan hedef yöne gidilecek açı: en kısa yoldan; tam karşıya giderken saat yönünde
# (+180°). Dönüş yarıdayken gelen kaydırma bulunduğu açıdan devam eder.
static func hedef_aci(gorunen: float, hedef: float) -> float:
	var fark := wrapf(hedef - gorunen, -PI, PI)
	if absf(absf(fark) - PI) < 0.001:
		fark = PI
	return gorunen + fark


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


func cevir(y: int) -> void:
	if y == Yon.YOK or y == yon:
		return
	yon = y
	_donus_bas = gorunen_aci
	_donus_hedef = hedef_aci(gorunen_aci, Yon.aci(y))
	_donus_gecen = 0.0
	queue_redraw()


func sifirla() -> void:
	yon = Yon.YUKARI
	karsi_oran = 0.0
	parlama = 0.0
	gorunen_aci = Yon.aci(Yon.YUKARI)
	_donus_bas = gorunen_aci
	_donus_hedef = gorunen_aci
	_donus_gecen = DONUS_SURESI
	queue_redraw()


func karsi_goster(oran: float) -> void:
	if is_equal_approx(oran, karsi_oran):
		return
	karsi_oran = oran
	queue_redraw()


func parla() -> void:
	parlama = 1.0
	queue_redraw()


func _process(delta: float) -> void:
	gorunum_ilerle(delta)


# Dönüşü ve parlamayı ilerletir (oyun duraklasa da kısa animasyonlar biter).
func gorunum_ilerle(delta: float) -> void:
	var degisti := false
	if _donus_gecen < DONUS_SURESI:
		_donus_gecen = minf(_donus_gecen + delta, DONUS_SURESI)
		var x := _donus_gecen / DONUS_SURESI
		gorunen_aci = lerpf(_donus_bas, _donus_hedef, 1.0 - (1.0 - x) * (1.0 - x))
		if _donus_gecen >= DONUS_SURESI:
			gorunen_aci = wrapf(_donus_hedef, -PI, PI)  # Açı büyüyüp gitmesin.
			_donus_bas = gorunen_aci
			_donus_hedef = gorunen_aci
		degisti = true
	if parlama > 0.0:
		parlama = maxf(parlama - delta / PARLAMA_SURESI, 0.0)
		degisti = true
	if degisti:
		queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var kalinlik := arena.kisa_kenar * KALINLIK_ORANI * (1.0 + PARLAMA_SISME * parlama)
	_yay_ciz(gorunen_aci, Tema.renk("kalkan"), kalinlik, 1.0)
	if karsi_oran > 0.0:
		var renk := Tema.renk("kalkan")
		renk.a = 0.35 + 0.65 * karsi_oran
		_yay_ciz(gorunen_aci + PI, renk, kalinlik * (0.5 + 0.5 * karsi_oran), karsi_oran)


# Işımalı temada yayın altına saydam, kalın bir katman; blokta güçlenir.
func _yay_ciz(aci: float, renk: Color, kalinlik: float, guc: float) -> void:
	var isima := Tema.efekt("isima")
	if isima > 0.0:
		var hale := renk
		hale.a = (0.35 + 0.5 * parlama) * isima * guc
		# Işıma yayı biraz taşar; uçları sönerken yayın kendisi tam parlak kalır.
		var tasma := YAY_GENISLIGI * 0.2
		Isima.yay(self, arena.merkez, arena.kalkan_yaricapi, aci - YAY_GENISLIGI / 2.0 - tasma,
			aci + YAY_GENISLIGI / 2.0 + tasma, NOKTA_SAYISI, hale, kalinlik * (3.2 + 1.6 * parlama))
	_yay(aci, renk, kalinlik)


func _yay(aci: float, renk: Color, kalinlik: float) -> void:
	draw_arc(
		arena.merkez,
		arena.kalkan_yaricapi,
		aci - YAY_GENISLIGI / 2.0,
		aci + YAY_GENISLIGI / 2.0,
		NOKTA_SAYISI,
		renk,
		kalinlik,
		true
	)

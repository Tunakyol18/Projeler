extends Node2D

# Temel öğreticinin "Kalkanı Çevir" adımındaki yön işaretleri (tasarım §5.2): kalkan çeperinin
# dışında dört küçük ok başı. Oyuncu o yöne kaydırınca işaret onay rengine döner ve kısa parlar.
# Tema autoload'una bağlı olduğundan class_name verilmez; oyun.gd preload ile kurar.

const UZAKLIK_ORANI := 0.17    # İşaret merkezinin kalpten uzaklığı (kısa kenar oranı).
const BOY_ORANI := 0.05        # Ok başının boyu (kısa kenar oranı).
const KALINLIK_ORANI := 0.012  # Çizgi kalınlığı (kısa kenar oranı).
const KANAT_ORANI := 0.5       # Kanat boyu / ok başı boyu.
const NEFES_HIZI := 3.0        # Bekleyen işaretin hafif nefes alma hızı.
const NEFES_DERINLIGI := 0.18
const PARLAMA_SURESI := 0.25   # Tamamlanan işaretin parlaması (sn).
const BEKLEYEN_ALFA := 0.85
const TAMAM_ALFA := 0.35
const ISIMA_KATI := 2.6
const POP_KATI := 0.25         # Yeni tamamlanan işaret parlarken bu kadar büyüyüp geri döner (öğretici cilası).

var arena: Arena
var tamamlanan: Array = []
var gorunur := false

var _parlama: Dictionary = {}  # yön → parlamanın kalan oranı (0–1)
var _zaman := 0.0


func _ready() -> void:
	visible = false


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# O an tamamlanmış yönleri alır; yeni tamamlananlar kısa bir parlama oynatır.
func goster(yapilan: Array) -> void:
	for y in yapilan:
		if not tamamlanan.has(y):
			_parlama[y] = 1.0
	tamamlanan = yapilan.duplicate()
	gorunur = true
	visible = true
	queue_redraw()


func gizle() -> void:
	gorunur = false
	visible = false
	tamamlanan.clear()
	_parlama.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if not gorunur:
		return
	_zaman += delta
	for y in _parlama.keys():
		var kalan: float = maxf(float(_parlama[y]) - delta / PARLAMA_SURESI, 0.0)
		if kalan <= 0.0:
			_parlama.erase(y)
		else:
			_parlama[y] = kalan
	queue_redraw()


func _draw() -> void:
	if arena == null or not gorunur:
		return
	var s := arena.kisa_kenar
	var uzaklik := s * UZAKLIK_ORANI
	var boy := s * BOY_ORANI
	var kalinlik := maxf(s * KALINLIK_ORANI, 2.0)
	var isima := Tema.efekt("isima")
	for y: int in Yon.HEPSI:
		var yon := Yon.vektor(y)
		var merkez := arena.merkez + yon * uzaklik
		var tamam: bool = tamamlanan.has(y)
		var parlama: float = float(_parlama.get(y, 0.0))
		var renk: Color = Tema.renk("siradaki_ok_1") if tamam else Tema.renk("vurgu")
		var alfa: float
		if tamam:
			alfa = lerpf(TAMAM_ALFA, 1.0, parlama)
		else:
			alfa = BEKLEYEN_ALFA * (1.0 - NEFES_DERINLIGI * 0.5 + NEFES_DERINLIGI * 0.5 * sin(_zaman * NEFES_HIZI))
		renk.a = alfa
		var pop_boy := boy * (1.0 + POP_KATI * sin(PI * parlama))  # parlama 1 → 0: büyüyüp geri döner.
		var tip := merkez + yon * pop_boy * 0.5
		var arka := tip - yon * pop_boy
		var kanat := yon.rotated(PI * 0.5) * pop_boy * KANAT_ORANI
		if isima > 0.0 and (tamam or parlama > 0.0):
			var hale := renk
			hale.a = 0.5 * isima * alfa
			Isima.parilti(self, merkez, boy * ISIMA_KATI, hale)
		draw_line(arka + kanat, tip, renk, kalinlik, true)
		draw_line(arka - kanat, tip, renk, kalinlik, true)

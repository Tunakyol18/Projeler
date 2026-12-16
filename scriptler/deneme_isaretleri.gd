extends Node2D

# Temel öğreticinin "Kalkanı Çevir" adımındaki yön işaretleri (tasarım §5.2, §56): kalkan çeperinin
# dışında dört küçük ok başı; sıradaki istenen yön büyük ve parlak, diğerleri soluk. Oyuncu o yöne
# kaydırınca işaret onay rengine döner ve kısa parlar. Zorunlu adımlarda oyuncunun parmak izi ve
# dokunuş halkaları da burada çizilir (iz_ac).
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

var istenen := Yon.YOK
var iz_acik := false

var _parlama: Dictionary = {}  # yön → parlamanın kalan oranı (0–1)
var _zaman := 0.0
var _iz: Array = []        # [konum, kalan ömür] — oyuncunun parmak izi
var _halkalar: Array = []  # [konum, kalan ömür] — dokunuş halkaları

const IZ_OMRU := 0.35       # Parmak izi noktasının ömrü (sn).
const HALKA_OMRU := 0.45    # Dokunuş halkasının ömrü (sn).
const IZ_KALINLIK := 0.018  # İz kalınlığı (kısa kenar oranı).
const HALKA_ORANI := 0.07   # Dokunuş halkasının son yarıçapı (kısa kenar oranı).
const SOLUK_ALFA := 0.3     # İstenmeyen (sırası gelmemiş) yönün opaklığı.
const ISTENEN_BUYUME := 1.5 # İstenen yönün işaret büyüklüğü katı.


func _ready() -> void:
	visible = false


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# O an tamamlanmış yönleri alır; yeni tamamlananlar kısa bir parlama oynatır.
func goster(yapilan: Array, istenen_: int = Yon.YOK) -> void:
	istenen = istenen_
	for y in yapilan:
		if not tamamlanan.has(y):
			_parlama[y] = 1.0
	tamamlanan = yapilan.duplicate()
	gorunur = true
	visible = true
	queue_redraw()


func gizle() -> void:
	gorunur = false
	visible = iz_acik
	tamamlanan.clear()
	_parlama.clear()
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
	for y in _parlama.keys():
		var kalan: float = maxf(float(_parlama[y]) - delta / PARLAMA_SURESI, 0.0)
		if kalan <= 0.0:
			_parlama.erase(y)
		else:
			_parlama[y] = kalan
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	if iz_acik:
		_izi_ciz()
	if not gorunur:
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
		var sirada: bool = istenen == Yon.YOK or y == istenen
		var alfa: float
		if tamam:
			alfa = lerpf(TAMAM_ALFA, 1.0, parlama)
		elif not sirada:
			alfa = SOLUK_ALFA
		else:
			alfa = BEKLEYEN_ALFA * (1.0 - NEFES_DERINLIGI * 0.5 + NEFES_DERINLIGI * 0.5 * sin(_zaman * NEFES_HIZI))
		renk.a = alfa
		var buyume: float = ISTENEN_BUYUME if (y == istenen and not tamam) else 1.0
		var pop_boy := boy * buyume * (1.0 + POP_KATI * sin(PI * parlama))  # parlama 1 → 0: büyüyüp geri döner.
		var tip := merkez + yon * pop_boy * 0.5
		var arka := tip - yon * pop_boy
		var kanat := yon.rotated(PI * 0.5) * pop_boy * KANAT_ORANI
		if isima > 0.0 and (tamam or parlama > 0.0):
			var hale := renk
			hale.a = 0.5 * isima * alfa
			Isima.parilti(self, merkez, boy * ISIMA_KATI, hale)
		draw_line(arka + kanat, tip, renk, kalinlik, true)
		draw_line(arka - kanat, tip, renk, kalinlik, true)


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

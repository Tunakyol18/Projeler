class_name SavurmaDugmesi
extends Control

# Kalkan savurması yetenek düğmesi (2026-12-13): sol altta yuvarlak düğme, ortada savurma ikonu, çevresinde
# dairesel dolum halkası. Dolu olunca halka "tamam" renginde nabız gibi parlar; dolmamışken ikon soluk.
# Dokunuş ham okunur ve tüketilir (kalkan dönmez, çift dokunuş sayılmaz). Kodla çizilir.

signal basildi

const NABIZ_HIZ := 5.0         # Dolu halkanın nabız hızı (rad/sn).
const TITREME_SURESI := 0.25   # Dolmamışken dokununca kısa titreme (sn).
const HALKA_KALINLIK := 0.16   # Halka kalınlığı / yarıçap.
const IKON_ORANI := 1.05       # İkon boyu / yarıçap.

var merkez := Vector2.ZERO     # Düğme merkezi (yerel = HUD koordinatı).
var yaricap: float = 40.0
var dolum_orani: float = 1.0   # 0..1
var kullanilabilir: bool = true  # Kıskaç gibi anlarda false: soluk görünür.

var _zaman: float = 0.0
var _titreme: float = 0.0
var _parmak: int = -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func yerlestir(merkez_: Vector2, yaricap_: float) -> void:
	merkez = merkez_
	yaricap = maxf(yaricap_, 8.0)
	queue_redraw()


func durum_ayarla(oran: float, kullanilabilir_: bool) -> void:
	var yeni: float = clampf(oran, 0.0, 1.0)
	if not is_equal_approx(yeni, dolum_orani) or kullanilabilir_ != kullanilabilir:
		dolum_orani = yeni
		kullanilabilir = kullanilabilir_
		queue_redraw()


func hazir() -> bool:
	return dolum_orani >= 1.0 and kullanilabilir


# Dolmamışken basılınca küçük titreme.
func titre() -> void:
	_titreme = TITREME_SURESI


func icinde_mi(konum: Vector2) -> bool:
	return visible and (get_global_transform().affine_inverse() * konum).distance_to(merkez) <= yaricap * 1.15


func _process(delta: float) -> void:
	if not visible:
		return
	_zaman += delta
	_titreme = maxf(_titreme - delta, 0.0)
	if hazir() or _titreme > 0.0:
		queue_redraw()


func _input(olay: InputEvent) -> void:
	if not visible:
		return
	if olay is InputEventScreenTouch:
		if olay.pressed:
			if _parmak != -1 or not icinde_mi(olay.position):
				return
			_parmak = olay.index
			_tuket()
			basildi.emit()
		elif olay.index == _parmak:
			_parmak = -1
			_tuket()
	elif olay is InputEventScreenDrag and olay.index == _parmak:
		_tuket()


func _tuket() -> void:
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var m: Vector2 = merkez
	if _titreme > 0.0:
		m.x += sin(_titreme * 90.0) * yaricap * 0.08 * (_titreme / TITREME_SURESI)
	var zemin: Color = Tema.renk("arka_plan_ic")
	zemin.a = 0.8
	draw_circle(m, yaricap, zemin)
	var kalinlik: float = maxf(yaricap * HALKA_KALINLIK, 2.0)
	var halka_r: float = yaricap - kalinlik * 0.5
	var bos: Color = Tema.renk("kalkan")
	bos.a = 0.22
	draw_arc(m, halka_r, 0.0, TAU, 48, bos, kalinlik, true)
	var dolu_renk: Color = Tema.renk(GorevKuyrugu.TAMAM_RENK_ANAHTARI) if hazir() else Tema.renk("kalkan")
	if not kullanilabilir:
		dolu_renk.a = 0.35
	if dolum_orani > 0.0:
		var bas: float = -PI * 0.5
		draw_arc(m, halka_r, bas, bas + TAU * dolum_orani, maxi(int(48 * dolum_orani), 4), dolu_renk, kalinlik, true)
	if hazir():
		var nabiz: float = 0.5 + 0.5 * sin(_zaman * NABIZ_HIZ)
		var hale: Color = dolu_renk
		hale.a = 0.25 + 0.35 * nabiz
		draw_arc(m, yaricap + kalinlik * (0.4 + 0.4 * nabiz), 0.0, TAU, 48, hale, kalinlik * 0.6, true)
	var ikon_renk: Color = Tema.renk("yazi")
	ikon_renk.a = 1.0 if hazir() else 0.4
	IkonCizim.ciz(self, "savurma", m, yaricap * IKON_ORANI, ikon_renk)

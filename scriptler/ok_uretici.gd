extends Node2D

# Belirli aralıklarla rastgele bir yönden ok üretir. Her oktan UYARI_SURESI önce
# doğacağı noktada bir parıltı çizer. Zaman oyun döngüsünün çağırdığı ilerle() ile
# akar; böylece duraklatma kolaydır.

signal ok_dogdu(ok: Ok)

const UYARI_SURESI := 0.3
const ILK_GECIKME := 0.6
const PARILTI_ORANI := 0.03

var arena: Arena
var varis_suresi := 1.6
var aralik := 1.1

var _calisiyor := false
var _sayac := 0.0
var _uyarilar: Array[Dictionary] = []  # { "yon": int, "kalan": float }


func baslat() -> void:
	_calisiyor = true
	_sayac = ILK_GECIKME
	_uyarilar.clear()


func durdur() -> void:
	_calisiyor = false
	_uyarilar.clear()
	queue_redraw()


func ilerle(delta: float) -> void:
	if not _calisiyor:
		return
	_sayac -= delta
	if _sayac <= 0.0:
		_sayac += aralik
		_uyarilar.append({ "yon": Yon.HEPSI.pick_random(), "kalan": UYARI_SURESI })
	for uyari in _uyarilar.duplicate():
		uyari["kalan"] -= delta
		if uyari["kalan"] <= 0.0:
			_uyarilar.erase(uyari)
			_ok_olustur(uyari["yon"], -uyari["kalan"])
	queue_redraw()


func _ok_olustur(yon: int, gecen_sure: float) -> void:
	var ok := Ok.new()
	ok.yon = yon
	ok.varis_suresi = varis_suresi
	ok.ilerle(gecen_sure)
	ok_dogdu.emit(ok)


func _draw() -> void:
	if arena == null:
		return
	var renk := Tema.renk("uyari")
	for uyari in _uyarilar:
		var ilerleme: float = 1.0 - uyari["kalan"] / UYARI_SURESI
		renk.a = 0.25 + 0.6 * ilerleme
		var yaricap := arena.kisa_kenar * PARILTI_ORANI * (0.6 + 0.4 * ilerleme)
		draw_circle(arena.dogma_noktasi(uyari["yon"]), yaricap, renk, true, -1.0, true)

class_name LevelGostergesi
extends Control

# Level modunda HUD'un üstündeki skor / hedef göstergesi.
# İnce dolum çubuğu + üstte "Level N · skor / hedef" yazısı; tüm renkler Tema'dan.

const CUBUK_PAY := 0.12
const BOS_ALFA := 0.35
const YAZI_ORANI := 0.56

var level_no: int = 0
var skor: int = 0
var hedef: int = 1

var _etiket: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_etiket = Label.new()
	_etiket.name = "LevelEtiket"
	_etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_etiket)


func ayarla(level_no_: int, hedef_: int) -> void:
	level_no = level_no_
	hedef = maxi(hedef_, 1)
	skor = 0
	_metni_guncelle()
	queue_redraw()


func guncelle(skor_: int) -> void:
	skor = maxi(skor_, 0)
	_metni_guncelle()
	queue_redraw()


func stil_uygula() -> void:
	var boy := maxi(roundi(size.y * YAZI_ORANI), 14)
	ArayuzStil.yazi(_etiket, boy, true, "yazi")
	_etiket.position = Vector2(0.0, 0.0)
	_etiket.size = Vector2(size.x, size.y * 0.65)
	_metni_guncelle()
	queue_redraw()


func _metni_guncelle() -> void:
	if _etiket == null:
		return
	var gosterilen: int = mini(skor, hedef)
	_etiket.text = "%s  ·  %d / %d" % [tr("LEVEL_ADI") % (level_no + 1), gosterilen, hedef]


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var cubuk_y: float = size.y * 0.72
	var cubuk_h: float = maxf(size.y * 0.24, 4.0)
	var alan := Rect2(0.0, cubuk_y, size.x, cubuk_h)
	var bos := Tema.renk("kilavuz")
	bos.a *= BOS_ALFA
	draw_rect(alan, bos, true)
	var oran: float = clampf(float(skor) / float(maxi(hedef, 1)), 0.0, 1.0)
	if oran <= 0.0:
		return
	var dolu := Tema.renk("dugme")
	var dolan := Rect2(alan.position, Vector2(alan.size.x * oran, alan.size.y))
	var isima := Tema.efekt("isima")
	if isima > 0.0:
		var hale := dolu
		hale.a *= 0.18 * isima
		draw_rect(dolan.grow_individual(0.0, cubuk_h * 0.5, 0.0, cubuk_h * 0.5), hale, true)
	draw_rect(dolan, dolu, true)

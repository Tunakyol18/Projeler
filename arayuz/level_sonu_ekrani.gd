class_name LevelSonuEkrani
extends Control

# Level sonu ekranı (kayıp ve zafer): pause_ekrani deseninde sade, küçük panel.
# Kayıpta skor/rekor/devam satın alma yoktur: yalnızca "Tekrar" (aynı level, aynı tohum) ve "Leveller".
# Zaferde "Level geçildi!", varsa ilk geçiş mavi ok ödülü, "Sonraki level" ve "Menü".

signal tekrar_istendi
signal sonraki_istendi
signal leveller_istendi
signal menu_istendi

const KARARTMA_OPAKLIK := 0.35

var arkaplan: ColorRect
var sutun: PanelContainer
var kutu: VBoxContainer
var baslik: Label
var alt_yazi: Label
var odul_yazi: Label
var bosluk: Control
var ana_buton: Button
var ikinci_buton: Button

var _zafer := false
var _level_no := 0
var _skor := 0
var _hedef := 1
var _odul := 0
var _sonraki_var := false
var _temel_sutun := Rect2()
var _yatay := true


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	arkaplan = ColorRect.new()
	arkaplan.name = "Arkaplan"
	arkaplan.set_anchors_preset(Control.PRESET_FULL_RECT)
	arkaplan.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(arkaplan)

	sutun = PanelContainer.new()
	sutun.name = "Sutun"
	sutun.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(sutun)

	kutu = VBoxContainer.new()
	kutu.name = "Kutu"
	kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sutun.add_child(kutu)

	baslik = Label.new()
	baslik.name = "Baslik"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kutu.add_child(baslik)

	alt_yazi = Label.new()
	alt_yazi.name = "AltYazi"
	alt_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kutu.add_child(alt_yazi)

	odul_yazi = Label.new()
	odul_yazi.name = "OdulYazi"
	odul_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	odul_yazi.visible = false
	kutu.add_child(odul_yazi)

	bosluk = Control.new()
	bosluk.name = "Bosluk"
	kutu.add_child(bosluk)

	ana_buton = Button.new()
	ana_buton.name = "AnaButon"
	ana_buton.focus_mode = Control.FOCUS_NONE
	ana_buton.pressed.connect(_ana_buton_basildi)
	kutu.add_child(ana_buton)

	ikinci_buton = Button.new()
	ikinci_buton.name = "IkinciButon"
	ikinci_buton.focus_mode = Control.FOCUS_NONE
	ikinci_buton.pressed.connect(_ikinci_buton_basildi)
	kutu.add_child(ikinci_buton)

	visible = false


func goster_kayip(level_no_: int, skor_: int, hedef_: int) -> void:
	_zafer = false
	_level_no = level_no_
	_skor = skor_
	_hedef = maxi(hedef_, 1)
	_odul = 0
	_sonraki_var = false
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func goster_zafer(level_no_: int, odul_: int, sonraki_var_: bool) -> void:
	_zafer = true
	_level_no = level_no_
	_odul = maxi(odul_, 0)
	_sonraki_var = sonraki_var_
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func gizle() -> void:
	visible = false


func zafer_mi() -> bool:
	return _zafer


func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	var m := Yerlesim.menu(ekran)
	_yatay = m["yatay"]
	_temel_sutun = m["sutun"] if _yatay else Yerlesim.pencere(ekran, Yerlesim.KUCUK_PENCERE_EN, Yerlesim.KUCUK_PENCERE_BOY)
	_stil_uygula()
	if not _yatay:
		var en: float = _temel_sutun.size.x
		var stil_boy := Vector2(en, en * 1.1)
		ArayuzStil.pencere_stili(sutun, stil_boy, 0.1, 0.06)
		var boy: float = kutu.get_combined_minimum_size().y + 2.0 * stil_boy.y * 0.06
		_temel_sutun = Rect2(_temel_sutun.position.x, (ekran.y - boy) * 0.5, en, boy)
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size


func _stil_uygula() -> void:
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0)
	arkaplan.color = Color(Tema.renk("arka_plan"), KARARTMA_OPAKLIK)
	if _yatay:
		ArayuzStil.sutun_stili(sutun, true, _temel_sutun.size, 0.90, 0.11, 0.05)
	else:
		ArayuzStil.pencere_stili(sutun, _temel_sutun.size, 0.1, 0.06)
	kutu.add_theme_constant_override("separation", int(olcu * 0.035))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * 0.03)

	var baslik_boy := int(clampf(olcu * 0.10, 22.0, 52.0))
	var alt_boy := int(clampf(olcu * 0.058, 16.0, 30.0))
	var ana_boy := int(clampf(olcu * 0.068, 18.0, 34.0))
	var dugme_boy := int(clampf(olcu * 0.056, 16.0, 28.0))
	var ana_min := Vector2(0.0, olcu * 0.14)
	var dugme_min := Vector2(0.0, olcu * 0.115)

	ArayuzStil.yazi(baslik, baslik_boy, true, "vurgu" if _zafer else "yazi")
	ArayuzStil.yazi(alt_yazi, alt_boy, false, "yazi")
	ArayuzStil.yazi(odul_yazi, alt_boy, true, "mavi_ok")
	ana_buton.custom_minimum_size = ana_min
	ArayuzStil.vurgulu_buton(ana_buton, ana_boy)
	ikinci_buton.custom_minimum_size = dugme_min
	ArayuzStil.buton(ikinci_buton, dugme_boy)

	if _zafer:
		baslik.text = tr("LEVEL_GECILDI")
		alt_yazi.text = tr("LEVEL_ADI") % (_level_no + 1)
		odul_yazi.visible = _odul > 0
		if _odul > 0:
			odul_yazi.text = tr("ODUL_MAVI_OK") % _odul
		ana_buton.text = tr("SONRAKI_LEVEL") if _sonraki_var else tr("LEVELLER")
		ikinci_buton.text = tr("ANA_MENU")
	else:
		baslik.text = tr("LEVEL_ADI") % (_level_no + 1)
		alt_yazi.text = "%s: %d / %d" % [tr("HEDEF"), mini(_skor, _hedef), _hedef]
		odul_yazi.visible = false
		ana_buton.text = tr("YENIDEN")
		ikinci_buton.text = tr("LEVELLER")


func _ana_buton_basildi() -> void:
	if _zafer:
		if _sonraki_var:
			sonraki_istendi.emit()
		else:
			leveller_istendi.emit()
	else:
		tekrar_istendi.emit()


func _ikinci_buton_basildi() -> void:
	if _zafer:
		menu_istendi.emit()
	else:
		leveller_istendi.emit()

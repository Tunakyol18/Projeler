extends Control

# Duraklatma ekranı — C düzeni (PLAN.md §17.4): oyun olduğu yerde donar, hafif kararır,
# sağ sütun / alt panel kayarak gelir (Devam, Tekrar, Ayarlar, Menü).

signal devam_istendi
signal tekrar_istendi
signal menu_istendi
signal ayarlar_istendi

const KARARTMA_OPAKLIK := 0.35

@onready var arkaplan: ColorRect = $Arkaplan
@onready var sutun: PanelContainer = $Sutun
@onready var kutu: VBoxContainer = $Sutun/Kutu
@onready var baslik: Label = $Sutun/Kutu/Baslik
@onready var bosluk: Control = $Sutun/Kutu/Bosluk
@onready var devam_butonu: Button = $Sutun/Kutu/Devam
@onready var tekrar_butonu: Button = $Sutun/Kutu/Tekrar
@onready var ayarlar_butonu: Button = $Sutun/Kutu/Ayarlar
@onready var menu_butonu: Button = $Sutun/Kutu/Menu

var _temel_sutun := Rect2()
var _yatay := true


func _ready() -> void:
	devam_butonu.pressed.connect(devam_istendi.emit)
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	ayarlar_butonu.pressed.connect(ayarlar_istendi.emit)
	visible = false


func goster() -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func gizle() -> void:
	visible = false


func yerlesimi_uygula(ekran: Vector2) -> void:
	var m := Yerlesim.menu(ekran)
	_temel_sutun = m["sutun"]
	_yatay = m["yatay"]
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	_stil_uygula()


func _stil_uygula() -> void:
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0)
	arkaplan.color = Color(Tema.renk("arka_plan"), KARARTMA_OPAKLIK)
	ArayuzStil.sutun_stili(sutun, _yatay, _temel_sutun.size, 0.90, 0.11 if _yatay else 0.14, 0.05)
	kutu.add_theme_constant_override("separation", int(olcu * (0.032 if _yatay else 0.02)))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * (0.03 if _yatay else 0.01))

	var baslik_boy := int(clampf(olcu * (0.105 if _yatay else 0.085), 24.0, 56.0))
	var ana_boy := int(clampf(olcu * (0.068 if _yatay else 0.052), 18.0, 34.0))
	var dugme_boy := int(clampf(olcu * (0.056 if _yatay else 0.044), 16.0, 28.0))
	var ana_min := Vector2(0.0, olcu * (0.14 if _yatay else 0.108))
	var dugme_min := Vector2(0.0, olcu * (0.115 if _yatay else 0.092))

	ArayuzStil.yazi(baslik, baslik_boy, true)
	devam_butonu.custom_minimum_size = ana_min
	ArayuzStil.vurgulu_buton(devam_butonu, ana_boy)
	for buton in [tekrar_butonu, ayarlar_butonu, menu_butonu]:
		buton.custom_minimum_size = dugme_min
		ArayuzStil.buton(buton, dugme_boy)

	baslik.text = tr("DURAKLATILDI")
	devam_butonu.text = tr("DEVAM")
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	ayarlar_butonu.text = tr("AYARLAR")

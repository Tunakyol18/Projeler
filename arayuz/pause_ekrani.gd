extends Control

# Duraklatma ekranı: Devam, Tekrar, Menü.

signal devam_istendi
signal tekrar_istendi
signal menu_istendi

@onready var arkaplan: ColorRect = $Arkaplan
@onready var baslik: Label = $Kutu/Baslik
@onready var devam_butonu: Button = $Kutu/Devam
@onready var tekrar_butonu: Button = $Kutu/Tekrar
@onready var menu_butonu: Button = $Kutu/Menu


func _ready() -> void:
	devam_butonu.pressed.connect(devam_istendi.emit)
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	visible = false


func goster() -> void:
	arkaplan.color = Color(Tema.renk("arka_plan"), 0.8)
	ArayuzStil.yazi(baslik, 64, true)
	for buton in [devam_butonu, tekrar_butonu, menu_butonu]:
		ArayuzStil.buton(buton, 36)
	baslik.text = tr("DURAKLATILDI")
	devam_butonu.text = tr("DEVAM")
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	visible = true


func gizle() -> void:
	visible = false

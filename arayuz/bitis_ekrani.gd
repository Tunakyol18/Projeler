extends Control

# Oyun bitince skoru, rekoru ve (varsa) yeni rekor uyarısını gösterir.

signal tekrar_istendi
signal menu_istendi

@onready var arkaplan: ColorRect = $Arkaplan
@onready var baslik: Label = $Kutu/Baslik
@onready var skor_basligi: Label = $Kutu/SkorBasligi
@onready var skor_degeri: Label = $Kutu/SkorDegeri
@onready var rekor: Label = $Kutu/Rekor
@onready var yeni_rekor: Label = $Kutu/YeniRekor
@onready var tekrar_butonu: Button = $Kutu/Butonlar/Tekrar
@onready var menu_butonu: Button = $Kutu/Butonlar/Menu


func _ready() -> void:
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	visible = false


func goster(skor: int, en_yuksek: int, yeni_mi: bool) -> void:
	arkaplan.color = Color(Tema.renk("arka_plan"), 0.85)
	ArayuzStil.yazi(baslik, 64, true)
	ArayuzStil.yazi(skor_basligi, 28)
	ArayuzStil.yazi(skor_degeri, 120, true)
	ArayuzStil.yazi(rekor, 32)
	ArayuzStil.yazi(yeni_rekor, 36, true, "vurgu")
	ArayuzStil.buton(tekrar_butonu, 36)
	ArayuzStil.buton(menu_butonu, 36)

	baslik.text = tr("OYUN_BITTI")
	skor_basligi.text = tr("SKOR")
	skor_degeri.text = str(skor)
	rekor.text = "%s: %d" % [tr("REKOR"), en_yuksek]
	yeni_rekor.text = tr("YENI_REKOR")
	yeni_rekor.visible = yeni_mi
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")

	modulate.a = 0.0
	visible = true
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func gizle() -> void:
	visible = false

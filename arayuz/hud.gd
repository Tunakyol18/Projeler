extends Control

# Oyun sırasındaki gösterge: sol üstte skor, sağ üstte duraklat butonu, ortada geri sayım.

signal duraklat_istendi

@onready var skor_etiketi: Label = $Skor
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var geri_sayim: Label = $GeriSayim


func _ready() -> void:
	ArayuzStil.yazi(skor_etiketi, 56, true)
	ArayuzStil.yazi(geri_sayim, 160, true)
	geri_sayim.visible = false
	duraklat_butonu.pressed.connect(duraklat_istendi.emit)


func skor_goster(skor: int) -> void:
	skor_etiketi.text = str(skor)


func duraklat_butonu_goster(goster: bool) -> void:
	duraklat_butonu.visible = goster


func geri_sayim_goster(sayi: int) -> void:
	geri_sayim.text = str(sayi)
	geri_sayim.visible = true
	geri_sayim.pivot_offset = geri_sayim.size / 2.0
	geri_sayim.scale = Vector2.ONE * 1.4
	create_tween().tween_property(geri_sayim, "scale", Vector2.ONE, 0.25)


func geri_sayim_gizle() -> void:
	geri_sayim.visible = false


# Çentik/yuvarlak köşe gibi alanlardan kaçınmak için kenar boşlukları (viewport birimi).
func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	offset_left = sol
	offset_top = ust
	offset_right = -sag
	offset_bottom = -alt

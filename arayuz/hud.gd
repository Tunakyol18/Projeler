extends Control

# Oyun sırasındaki gösterge: sol üstte skor.

@onready var skor_etiketi: Label = $Skor


func _ready() -> void:
	ArayuzStil.yazi(skor_etiketi, 56, true)


func skor_goster(skor: int) -> void:
	skor_etiketi.text = str(skor)

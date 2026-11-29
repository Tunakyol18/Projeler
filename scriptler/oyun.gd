extends Node2D

# Oyunun kök düğümü. Şimdilik yalnızca arka plan rengini temadan ayarlar.


func _ready() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))

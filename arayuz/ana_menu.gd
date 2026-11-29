extends Control

# Açılış ekranı: oyun adı, "kaydırarak başla" ipucu ve rekor. Kaydırmayı oyun.gd yakalar
# (bu ekran dokunmaları engellemez).

@onready var baslik: Label = $Ust/Baslik
@onready var rekor: Label = $Ust/Rekor
@onready var ipucu: Label = $Ipucu

var _nabiz: Tween


func goster(en_yuksek: int) -> void:
	ArayuzStil.yazi(baslik, 88, true)
	ArayuzStil.yazi(rekor, 32)
	ArayuzStil.yazi(ipucu, 36)
	baslik.text = "TheShield"
	rekor.text = "%s: %d" % [tr("REKOR"), en_yuksek]
	rekor.visible = en_yuksek > 0
	ipucu.text = tr("BASLA_IPUCU")
	visible = true
	if _nabiz:
		_nabiz.kill()
	_nabiz = create_tween().set_loops()
	_nabiz.tween_property(ipucu, "modulate:a", 0.35, 0.8)
	_nabiz.tween_property(ipucu, "modulate:a", 1.0, 0.8)


func gizle() -> void:
	visible = false
	if _nabiz:
		_nabiz.kill()

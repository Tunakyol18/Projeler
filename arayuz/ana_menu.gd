extends Control

# Açılış ekranı: oyun adı, rekor, sağ üstte ayarlar çarkı, sağ altta Bölümler butonu ve
# "kaydırarak başla" ipucu (PLAN.md §16; tema ayarlara taşındı). Kaydırmayı
# oyun.gd yakalar (bu ekran dokunmaları engellemez; yalnızca butonlar dokunuş alır).
# Test (debug) sürümünde ayrıca oyunu ileri bir saniyeden başlatan kısayol butonu görünür.

signal kisayol_istendi
signal bolumler_istendi
signal ayarlar_istendi

@onready var baslik: Label = $Ust/Baslik
@onready var rekor: Label = $Ust/Rekor
@onready var ayarlar_butonu: Button = $AyarlarButonu
@onready var bolumler_butonu: Button = $BolumlerButonu
@onready var kisayol_butonu: Button = $KisayolButonu
@onready var ipucu: Label = $Ipucu

var _nabiz: Tween
var _en_yuksek := 0


func _ready() -> void:
	ayarlar_butonu.pressed.connect(func(): Ses.cal("tik"))
	ayarlar_butonu.pressed.connect(ayarlar_istendi.emit)
	bolumler_butonu.pressed.connect(bolumler_istendi.emit)
	kisayol_butonu.visible = OS.is_debug_build()
	kisayol_butonu.pressed.connect(kisayol_istendi.emit)


func goster(en_yuksek: int) -> void:
	_en_yuksek = en_yuksek
	_yazilari_guncelle()
	visible = true
	if _nabiz:
		_nabiz.kill()
	ipucu.modulate.a = 1.0
	_nabiz = create_tween().set_loops()
	_nabiz.tween_property(ipucu, "modulate:a", 0.35, 0.8)
	_nabiz.tween_property(ipucu, "modulate:a", 1.0, 0.8)


func gizle() -> void:
	visible = false
	if _nabiz:
		_nabiz.kill()


func _yazilari_guncelle() -> void:
	ArayuzStil.yazi(baslik, 88, true)
	ArayuzStil.yazi(rekor, 32)
	ArayuzStil.yazi(ipucu, 36)
	ayarlar_butonu.queue_redraw()
	ArayuzStil.buton(bolumler_butonu, 26)
	bolumler_butonu.text = tr("BOLUMLER")
	ArayuzStil.buton(kisayol_butonu, 20)
	kisayol_butonu.text = tr("KISAYOL")
	baslik.text = "TheShield"
	rekor.text = "%s: %d" % [tr("REKOR"), _en_yuksek]
	rekor.visible = _en_yuksek > 0
	ipucu.text = tr("BASLA_IPUCU")

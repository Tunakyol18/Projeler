extends Control

# Oyun sırasındaki gösterge: sol üstte skor, sağ üstte duraklat butonu, sağ altta çifte kalkan
# butonu, ortada geri sayım.

signal duraklat_istendi
signal cifte_kalkan_istendi

@onready var skor_etiketi: Label = $Skor
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var cifte_kalkan_butonu: Button = $CifteKalkanButonu
@onready var geri_sayim: Label = $GeriSayim
@onready var bildirim: Label = $Bildirim
@onready var saldiri_karti: Label = $SaldiriKarti

var _bildirim_tween: Tween
var _kart_tween: Tween


func _ready() -> void:
	stil_uygula()
	geri_sayim.visible = false
	bildirim.visible = false
	saldiri_karti.visible = false
	duraklat_butonu.pressed.connect(duraklat_istendi.emit)
	cifte_kalkan_butonu.pressed.connect(cifte_kalkan_istendi.emit)


func stil_uygula() -> void:
	ArayuzStil.yazi(skor_etiketi, 56, true)
	ArayuzStil.yazi(geri_sayim, 160, true)
	ArayuzStil.yazi(bildirim, 48, true, "vurgu")
	ArayuzStil.yazi(saldiri_karti, 72, true, "kalkan")
	duraklat_butonu.queue_redraw()
	cifte_kalkan_butonu.queue_redraw()


func skor_goster(skor: int) -> void:
	ArayuzStil.yazi(skor_etiketi, 56, true)
	skor_etiketi.text = str(skor)


# Bölümde skor yerine saldırının adı ve kademesi ("Girdap · Hız 2/4").
func bolum_goster(metin: String) -> void:
	ArayuzStil.yazi(skor_etiketi, 30, true)
	skor_etiketi.text = metin


func duraklat_butonu_goster(goster: bool) -> void:
	duraklat_butonu.visible = goster
	cifte_kalkan_butonu.visible = goster


func cifte_kalkan_hazir(hazir: bool) -> void:
	cifte_kalkan_butonu.hazir = hazir


func geri_sayim_goster(sayi: int) -> void:
	geri_sayim.text = str(sayi)
	geri_sayim.visible = true
	geri_sayim.pivot_offset = geri_sayim.size / 2.0
	geri_sayim.scale = Vector2.ONE * 1.4
	create_tween().tween_property(geri_sayim, "scale", Vector2.ONE, 0.25)


func geri_sayim_gizle() -> void:
	geri_sayim.visible = false


func temizle() -> void:
	geri_sayim_gizle()
	if _bildirim_tween:
		_bildirim_tween.kill()
	bildirim.visible = false
	if _kart_tween:
		_kart_tween.kill()
	saldiri_karti.visible = false


# Kısa süre görünüp kaybolan üst bildirim ("Daha hızlı!" gibi).
func bildirim_goster(metin: String) -> void:
	if _bildirim_tween:
		_bildirim_tween.kill()
	bildirim.text = metin
	bildirim.visible = true
	bildirim.modulate.a = 0.0
	_bildirim_tween = create_tween()
	_bildirim_tween.tween_property(bildirim, "modulate:a", 1.0, 0.2)
	_bildirim_tween.tween_interval(1.0)
	_bildirim_tween.tween_property(bildirim, "modulate:a", 0.0, 0.4)
	_bildirim_tween.tween_callback(func(): bildirim.visible = false)


# Saldırı başlamadan önceki ~1 sn'lik isim kartı ("Daha hızlı!" satırının altında).
func saldiri_karti_goster(metin: String) -> void:
	if _kart_tween:
		_kart_tween.kill()
	saldiri_karti.text = metin
	saldiri_karti.visible = true
	saldiri_karti.modulate.a = 0.0
	saldiri_karti.pivot_offset = saldiri_karti.size / 2.0
	saldiri_karti.scale = Vector2.ONE * 1.3
	_kart_tween = create_tween()
	_kart_tween.set_parallel()
	_kart_tween.tween_property(saldiri_karti, "modulate:a", 1.0, 0.15)
	_kart_tween.tween_property(saldiri_karti, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_kart_tween.chain().tween_interval(0.65)
	_kart_tween.chain().tween_property(saldiri_karti, "modulate:a", 0.0, 0.2)
	_kart_tween.chain().tween_callback(func(): saldiri_karti.visible = false)


# Çentik/yuvarlak köşe gibi alanlardan kaçınmak için kenar boşlukları (viewport birimi).
func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	offset_left = sol
	offset_top = ust
	offset_right = -sag
	offset_bottom = -alt

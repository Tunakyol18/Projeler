extends Control

# Bölümler ekranı (PLAN.md §14.5): her saldırı için bir satır — adı ve 4 hız kademesi butonu.
# Bir kademe butonu o saldırının bölümünü o kademeden başlatır. (Kilitler §14.8 Adım 2'de.)

signal bolum_secildi(ad: String, kademe: int)
signal geri_istendi

const AD_BOYUTU := 28
const BUTON_BOYUTU := 26
const BUTON_EN_KUCUK := Vector2(64, 56)

@onready var arkaplan: ColorRect = $Arkaplan
@onready var geri_butonu: Button = $Kutu/Ust/GeriButonu
@onready var baslik: Label = $Kutu/Ust/Baslik
@onready var liste: VBoxContainer = $Kutu/Kaydirma/Liste

var _butonlar := {}  # ad → [Button × kademe sayısı]


func _ready() -> void:
	geri_butonu.pressed.connect(geri_istendi.emit)
	visible = false


func goster() -> void:
	arkaplan.color = Color(Tema.renk("arka_plan"), 0.95)
	ArayuzStil.buton(geri_butonu, 26)
	ArayuzStil.yazi(baslik, 44, true)
	geri_butonu.text = tr("GERI")
	baslik.text = tr("BOLUMLER")
	_listeyi_kur()
	visible = true


func gizle() -> void:
	visible = false


func kademe_butonu(ad: String, kademe: int) -> Button:
	if not _butonlar.has(ad) or kademe < 0 or kademe >= _butonlar[ad].size():
		return null
	return _butonlar[ad][kademe]


func _listeyi_kur() -> void:
	for cocuk in liste.get_children():
		liste.remove_child(cocuk)
		cocuk.queue_free()
	_butonlar.clear()
	for tanim in Saldirilar.LISTE:
		var ad: String = tanim["ad"]
		var satir := HBoxContainer.new()
		satir.add_theme_constant_override("separation", 10)
		var etiket := Label.new()
		etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ArayuzStil.yazi(etiket, AD_BOYUTU, true)
		etiket.text = tr("SALDIRI_" + ad)
		satir.add_child(etiket)
		var butonlar := []
		for kademe in BolumAkisi.KADEMELER.size():
			var buton := Button.new()
			buton.focus_mode = Control.FOCUS_NONE
			buton.custom_minimum_size = BUTON_EN_KUCUK
			ArayuzStil.buton(buton, BUTON_BOYUTU)
			buton.text = str(kademe + 1)
			buton.pressed.connect(bolum_secildi.emit.bind(ad, kademe))
			satir.add_child(buton)
			butonlar.append(buton)
		_butonlar[ad] = butonlar
		liste.add_child(satir)

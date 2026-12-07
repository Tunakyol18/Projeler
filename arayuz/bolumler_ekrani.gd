extends Control

# Bölümler ekranı (PLAN.md §14.5, §17.9): tam ekran sayfa; her saldırı için bir satır
# (resmi + adı + 4 hız kademesi butonu), liste kısa kenara göre sınırlı enle ortada.

signal bolum_secildi(ad: String, kademe: int)
signal geri_istendi

const ICERIK_EN := 1.2  # Liste eni / kısa kenar.
const GORSEL_KAT := 1.4  # Saldırı resminin kenarı / kademe butonu yüksekliği.

@onready var sutun: PanelContainer = $Sutun
@onready var geri_butonu: Button = $Sutun/Kutu/Ust/GeriButonu
@onready var baslik: Label = $Sutun/Kutu/Ust/Baslik
@onready var liste: VBoxContainer = $Sutun/Kutu/Kaydirma/Liste

var _butonlar := {}  # ad → [Button × kademe sayısı]
var _ekran := Vector2(1280, 800)


func _ready() -> void:
	geri_butonu.pressed.connect(geri_istendi.emit)
	visible = false


func goster() -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, Vector2.ZERO, false)


func gizle() -> void:
	visible = false


func yerlesimi_uygula(ekran: Vector2) -> void:
	_ekran = ekran
	sutun.position = Vector2.ZERO
	sutun.size = ekran
	_stil_ve_liste()


func kademe_butonu(ad: String, kademe: int) -> Button:
	if not _butonlar.has(ad) or kademe < 0 or kademe >= _butonlar[ad].size():
		return null
	return _butonlar[ad][kademe]


func _stil_ve_liste() -> void:
	var en := maxf(ArayuzStil.sayfa_stili(sutun, _ekran, ICERIK_EN), 320.0)
	ArayuzStil.buton(geri_butonu, int(clampf(en * 0.034, 18.0, 26.0)))
	ArayuzStil.yazi(baslik, int(clampf(en * 0.055, 24.0, 42.0)), true)
	geri_butonu.text = tr("GERI")
	baslik.text = tr("BOLUMLER")
	_listeyi_kur(en)


func _listeyi_kur(en: float) -> void:
	for cocuk in liste.get_children():
		liste.remove_child(cocuk)
		cocuk.queue_free()
	_butonlar.clear()
	var ad_boy := int(clampf(en * 0.036, 17.0, 26.0))
	var dugme_boy := int(clampf(en * 0.034, 17.0, 24.0))
	var dugme_min := Vector2(clampf(en * 0.105, 44.0, 64.0), clampf(en * 0.078, 42.0, 54.0))
	for tanim in Saldirilar.LISTE:
		var ad: String = tanim["ad"]
		var satir := HBoxContainer.new()
		satir.add_theme_constant_override("separation", int(clampf(en * 0.012, 6.0, 10.0)))
		var gorsel := SaldiriGorseli.new()  # Satırın başında saldırının resmi (PLAN.md §19).
		gorsel.ad = ad
		gorsel.custom_minimum_size = Vector2.ONE * dugme_min.y * GORSEL_KAT
		satir.add_child(gorsel)
		var etiket := Label.new()
		etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ArayuzStil.yazi(etiket, ad_boy, true)
		etiket.text = tr("SALDIRI_" + ad)
		satir.add_child(etiket)
		var butonlar := []
		for kademe in BolumAkisi.KADEMELER.size():
			var buton := Button.new()
			buton.focus_mode = Control.FOCUS_NONE
			buton.custom_minimum_size = dugme_min
			ArayuzStil.buton(buton, dugme_boy)
			buton.text = str(kademe + 1)
			buton.pressed.connect(bolum_secildi.emit.bind(ad, kademe))
			satir.add_child(buton)
			butonlar.append(buton)
		_butonlar[ad] = butonlar
		liste.add_child(satir)

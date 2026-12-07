extends Control

# Oyun Bitti ve bölüm sonu ekranı (PLAN.md §14, §17.4, §17.9): yatayda sağ sütunda, dikeyde
# ortada pencerede skor, rekor (ya da saldırı/ulaşılan hız), Tekrar ve Menü butonları;
# arkada demo yeniden oynar.

signal tekrar_istendi
signal menu_istendi

@onready var sutun: PanelContainer = $Sutun
@onready var kutu: VBoxContainer = $Sutun/Kutu
@onready var baslik: Label = $Sutun/Kutu/Baslik
@onready var skor_basligi: Label = $Sutun/Kutu/SkorBasligi
@onready var skor_degeri: Label = $Sutun/Kutu/SkorDegeri
@onready var rekor: Label = $Sutun/Kutu/Rekor
@onready var yeni_rekor: Label = $Sutun/Kutu/YeniRekor
@onready var bosluk: Control = $Sutun/Kutu/Bosluk
@onready var butonlar: HBoxContainer = $Sutun/Kutu/Butonlar
@onready var tekrar_butonu: Button = $Sutun/Kutu/Butonlar/Tekrar
@onready var menu_butonu: Button = $Sutun/Kutu/Butonlar/Menu

var _temel_sutun := Rect2()
var _yatay := true


func _ready() -> void:
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	visible = false


func goster(skor: int, en_yuksek: int, yeni_mi: bool) -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	baslik.text = tr("OYUN_BITTI")
	skor_basligi.text = tr("SKOR")
	skor_degeri.text = str(skor)
	rekor.text = "%s: %d" % [tr("REKOR"), en_yuksek]
	rekor.visible = true
	yeni_rekor.text = tr("YENI_REKOR")
	yeni_rekor.visible = yeni_mi
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	_ac()


# kademe: 0 tabanlı, ulaşılan kademe; tamam: (açık) son kademe de geçildi; kilit_notu: kilitli
# kademe kaldı, nasıl açılacağı yazılsın.
func bolum_goster(saldiri_metni: String, kademe: int, tamam: bool, kilit_notu := false) -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	baslik.text = saldiri_metni
	skor_basligi.text = tr("ULASILAN_HIZ")
	skor_degeri.text = "%d/%d" % [kademe + 1, BolumAkisi.KADEMELER.size()]
	rekor.text = tr("KILIT_NOTU")  # Bölümde rekor satırı yok; yerinde iki satırlık kilit notu.
	rekor.visible = kilit_notu
	yeni_rekor.text = tr("TAMAMLANDI")
	yeni_rekor.visible = tamam
	tekrar_butonu.text = tr("YENIDEN") if tamam else tr("BU_HIZDAN")
	menu_butonu.text = tr("BOLUMLER")
	_ac()


func yerlesimi_uygula(ekran: Vector2) -> void:
	var m := Yerlesim.menu(ekran)
	_yatay = m["yatay"]
	_temel_sutun = m["sutun"] if _yatay else Yerlesim.pencere(ekran, Yerlesim.KUCUK_PENCERE_EN, Yerlesim.KUCUK_PENCERE_BOY)
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	_stil_uygula()


func _stil_uygula() -> void:
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0)
	if _yatay:
		ArayuzStil.sutun_stili(sutun, true, _temel_sutun.size, 0.88, 0.09, 0.05)
	else:
		ArayuzStil.pencere_stili(sutun, _temel_sutun.size, 0.08, 0.05)
	kutu.add_theme_constant_override("separation", int(olcu * 0.022))
	butonlar.add_theme_constant_override("separation", int(olcu * 0.032))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * 0.035)

	ArayuzStil.yazi(baslik, int(clampf(olcu * 0.105, 24.0, 54.0)), true)
	ArayuzStil.yazi(skor_basligi, int(clampf(olcu * 0.05, 15.0, 26.0)))
	ArayuzStil.yazi(skor_degeri, int(clampf(olcu * 0.21, 44.0, 108.0)), true)
	ArayuzStil.yazi(rekor, int(clampf(olcu * 0.054, 16.0, 28.0)))
	ArayuzStil.yazi(yeni_rekor, int(clampf(olcu * 0.062, 18.0, 32.0)), true, "vurgu")

	var dugme_boy := int(clampf(olcu * 0.056, 16.0, 28.0))
	var dugme_min := Vector2(0.0, olcu * 0.13)
	tekrar_butonu.custom_minimum_size = dugme_min
	menu_butonu.custom_minimum_size = dugme_min
	ArayuzStil.vurgulu_buton(tekrar_butonu, dugme_boy)
	ArayuzStil.buton(menu_butonu, dugme_boy)


func _ac() -> void:
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func gizle() -> void:
	visible = false

extends Control

# Panelsiz Oyun Bitti ve bölüm sonu ekranı (PLAN.md §14, §22): kırık kalbin (ya da tamamlanan
# bölümde sağlam kalbin) üstünde başlık, skor ve rekor; altında Tekrar ve Menü butonları.

signal tekrar_istendi
signal menu_istendi

const ACILIS_SURESI := 0.35

@onready var ust_kutu: VBoxContainer = $UstKutu
@onready var baslik: Label = $UstKutu/Baslik
@onready var skor_basligi: Label = $UstKutu/SkorBasligi
@onready var skor_satiri: BoxContainer = $UstKutu/SkorSatiri
@onready var skor_degeri: Label = $UstKutu/SkorSatiri/SkorDegeri
@onready var rekor: Label = $UstKutu/SkorSatiri/Rekor
@onready var yeni_rekor: Label = $UstKutu/YeniRekor
@onready var butonlar: BoxContainer = $Butonlar
@onready var tekrar_butonu: Button = $Butonlar/Tekrar
@onready var menu_butonu: Button = $Butonlar/Menu

var _bolum_modu := false
var _acilis_tween: Tween


func _ready() -> void:
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	visible = false


func goster(skor: int, en_yuksek: int, yeni_mi: bool) -> void:
	_bolum_modu = false
	baslik.text = tr("OYUN_BITTI")
	skor_basligi.text = tr("SKOR")
	skor_basligi.visible = false  # Ana oyunda taslaktaki gibi başlık altında doğrudan skor + rekor.
	skor_degeri.text = str(skor)
	rekor.text = "%s %d" % [tr("REKOR"), en_yuksek]
	rekor.visible = true
	yeni_rekor.text = tr("YENI_REKOR")
	yeni_rekor.visible = yeni_mi
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	yerlesimi_uygula(get_viewport_rect().size)
	_ac()


# kademe: 0 tabanlı, ulaşılan kademe; tamam: (açık) son kademe de geçildi; kilit_notu: kilitli
# kademe kaldı, nasıl açılacağı yazılsın.
func bolum_goster(saldiri_metni: String, kademe: int, tamam: bool, kilit_notu := false) -> void:
	_bolum_modu = true
	baslik.text = saldiri_metni
	skor_basligi.text = tr("ULASILAN_HIZ")
	skor_basligi.visible = true
	skor_degeri.text = "%d/%d" % [kademe + 1, BolumAkisi.KADEMELER.size()]
	rekor.text = tr("KILIT_NOTU")  # Bölümde rekor satırı yok; yerinde iki satırlık kilit notu.
	rekor.visible = kilit_notu
	yeni_rekor.text = tr("TAMAMLANDI")
	yeni_rekor.visible = tamam
	tekrar_butonu.text = tr("YENIDEN") if tamam else tr("BU_HIZDAN")
	menu_butonu.text = tr("BOLUMLER")
	yerlesimi_uygula(get_viewport_rect().size)
	_ac()


func yerlesimi_uygula(ekran: Vector2) -> void:
	var b := Yerlesim.bitis(ekran)
	var ust: Rect2 = b["ust"]
	var alt: Rect2 = b["butonlar"]
	var yatay: bool = b["yatay"]
	var dugme: Vector2 = b["dugme"]
	var aralik: float = b["aralik"]
	var yazi: Dictionary = b["yazi"]
	var s := minf(ekran.x, ekran.y)

	ust_kutu.position = ust.position
	ust_kutu.size = ust.size
	ust_kutu.add_theme_constant_override("separation", int(s * (0.01 if yatay else 0.016)))

	# Yatayda ana oyunda skor ve rekor yan yana; dikeyde ya da kilit notu varken alt alta.
	skor_satiri.vertical = not yatay or _bolum_modu
	skor_satiri.add_theme_constant_override("separation", int(s * (0.05 if not skor_satiri.vertical else 0.012)))
	rekor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if _bolum_modu else TextServer.AUTOWRAP_OFF

	butonlar.vertical = not yatay
	butonlar.position = alt.position
	butonlar.size = alt.size
	butonlar.add_theme_constant_override("separation", int(aralik))

	ArayuzStil.yazi(baslik, yazi["baslik"], true)
	ArayuzStil.yazi(skor_basligi, yazi["kucuk"])
	ArayuzStil.yazi(skor_degeri, yazi["skor"], true)
	ArayuzStil.yazi(rekor, yazi["kucuk"])
	ArayuzStil.yazi(yeni_rekor, yazi["kucuk"], true, "vurgu")

	var dugme_yazi := maxi(int(yazi["kucuk"] * 1.05), 16)
	tekrar_butonu.custom_minimum_size = dugme
	menu_butonu.custom_minimum_size = dugme
	ArayuzStil.vurgulu_buton(tekrar_butonu, dugme_yazi)
	ArayuzStil.buton(menu_butonu, dugme_yazi)


func _ac() -> void:
	if _acilis_tween:
		_acilis_tween.kill()
	modulate.a = 0.0
	visible = true
	if is_inside_tree():
		_acilis_tween = create_tween()
		_acilis_tween.tween_property(self, "modulate:a", 1.0, ACILIS_SURESI)
	else:
		modulate.a = 1.0


func gizle() -> void:
	if _acilis_tween:
		_acilis_tween.kill()
	modulate.a = 1.0
	visible = false

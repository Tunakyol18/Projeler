extends Control

# Duraklatma ekranı (PLAN.md §17.4, §17.9): oyun olduğu yerde donar, hafif kararır; yatayda
# sağ sütun, dikeyde ortada pencere kayarak gelir (Devam, Tekrar, Ayarlar, Menü).
# Ayrıca bitmeye en yakın üç görev canlı ilerlemesiyle ve "Tüm görevler" düğmesi (PLAN.md §41):
# yatayda sütunun solunda ayrı panel, dikeyde pencerenin altında.

signal devam_istendi
signal tekrar_istendi
signal menu_istendi
signal ayarlar_istendi
signal gorevler_istendi

const KARARTMA_OPAKLIK := 0.35
const GOREV_PANEL_ARA := 0.02        # Panel ile sütun arası (kısa kenar oranı).
const GOREV_PANEL_EN_DIKEY := 1.0    # Dikeyde panel eni / sütun eni.
const GOREV_PANEL_BOY_DIKEY := 0.42  # Dikeyde panel boyu (kısa kenar oranı).
const GOREV_SAYISI := 3              # Panelde gösterilecek en yakın görev sayısı.

@onready var arkaplan: ColorRect = $Arkaplan
@onready var sutun: PanelContainer = $Sutun
@onready var kutu: VBoxContainer = $Sutun/Kutu
@onready var baslik: Label = $Sutun/Kutu/Baslik
@onready var bosluk: Control = $Sutun/Kutu/Bosluk
@onready var devam_butonu: Button = $Sutun/Kutu/Devam
@onready var tekrar_butonu: Button = $Sutun/Kutu/Tekrar
@onready var ayarlar_butonu: Button = $Sutun/Kutu/Ayarlar
@onready var menu_butonu: Button = $Sutun/Kutu/Menu

var gorev_paneli: PanelContainer
var gorev_baslik: Label
var gorev_satirlari: VBoxContainer
var tum_gorevler_butonu: Button

var _temel_sutun := Rect2()
var _yatay := true
var _son_ekran := Vector2(1280.0, 800.0)
var _gorev_sayilari: Dictionary = {}  # görev id → "ilerleme / hedef" etiketi


func _ready() -> void:
	devam_butonu.pressed.connect(devam_istendi.emit)
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	ayarlar_butonu.pressed.connect(ayarlar_istendi.emit)
	_gorev_panelini_kur()
	visible = false


func goster() -> void:
	_son_ekran = get_viewport_rect().size
	gorevleri_guncelle()  # Önce içerik: dikey yerleşim panelin asgari boyuna göre hesaplanır.
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func gizle() -> void:
	visible = false


func yerlesimi_uygula(ekran: Vector2) -> void:
	_son_ekran = ekran
	var m := Yerlesim.menu(ekran)
	_yatay = m["yatay"]
	_temel_sutun = m["sutun"] if _yatay else Yerlesim.pencere(ekran, Yerlesim.KUCUK_PENCERE_EN, Yerlesim.KUCUK_PENCERE_BOY)
	# Ölçüler önce uygulanır: eski yazı/boşluklarla verilen boyut, pencerenin asgari enine
	# takılıp daralan ekranda olduğundan geniş kalabiliyordu (Görev 6).
	_stil_uygula()
	if not _yatay and gorev_paneli != null:
		_dikey_birlikte_yerlestir(ekran)
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	if _yatay:
		_gorev_panelini_yerlestir(ekran)


# Dikey: pencere içeriği kadar kısalır, görev paneli hemen altında; ikisi birlikte ekrana ortalanır.
# Sığmazsa paneldeki son görev satırları gizlenir ("Tüm görevler" düğmesi hep görünür).
func _dikey_birlikte_yerlestir(ekran: Vector2) -> void:
	var s: float = minf(ekran.x, ekran.y)
	var pay: float = maxf(s * GOREV_PANEL_ARA, 8.0)
	var en: float = _temel_sutun.size.x
	var stil_boy := Vector2(en, en * 1.2)  # Kenar payları enle orantılı kalsın diye sabit oranlı boyut.
	ArayuzStil.pencere_stili(sutun, stil_boy, 0.1, 0.05)
	ArayuzStil.pencere_stili(gorev_paneli, Vector2(en, en * 0.6), 0.06, 0.06)
	var pencere_boy: float = kutu.get_combined_minimum_size().y + 2.0 * stil_boy.y * 0.05
	var satirlar: Array = gorev_satirlari.get_children()
	for satir: Control in satirlar:
		satir.visible = true
	# Üstteki skor kutusunun altından başla (pencere skoru örtmesin); yer yetmezse en üste kadar çıkar.
	var hud_alt: float = Yerlesim.hud(ekran)["kutu"].end.y + pay
	var kullanilabilir: float = ekran.y - pay - hud_alt
	var panel_boy: float = gorev_paneli.get_combined_minimum_size().y
	var i: int = satirlar.size() - 1
	while pencere_boy + pay + panel_boy > kullanilabilir and i >= 0:
		satirlar[i].visible = false
		i -= 1
		panel_boy = gorev_paneli.get_combined_minimum_size().y
	var toplam: float = pencere_boy + pay + panel_boy
	var ust: float = maxf(hud_alt, (ekran.y - toplam) * 0.5)
	if ust + toplam > ekran.y - pay:
		ust = maxf(pay, ekran.y - pay - toplam)
	_temel_sutun = Rect2(_temel_sutun.position.x, ust, en, pencere_boy)
	gorev_paneli.position = Vector2(_temel_sutun.position.x, ust + pencere_boy + pay)
	gorev_paneli.size = Vector2(en, panel_boy)
	gorev_paneli.visible = true


# Panelde gösterilecek görevleri (bitmeye en yakın 3) canlı ilerlemeyle yeniler.
func gorevleri_guncelle() -> void:
	if gorev_satirlari == null:
		return
	for cocuk in gorev_satirlari.get_children():
		gorev_satirlari.remove_child(cocuk)
		cocuk.queue_free()
	_gorev_sayilari.clear()
	var adaylar: Array[String] = Gorevler.en_yakin(Kayit.gorev_sayaclari, GOREV_SAYISI)
	gorev_baslik.text = tr("BU_OYUNDA") if not adaylar.is_empty() else tr("GOREV_HEPSI_BITTI")
	var taban: float = maxf(Yerlesim.ui_taban(_son_ekran), 200.0)
	for id: String in adaylar:
		gorev_satirlari.add_child(_gorev_satiri(id, taban))
	_gorev_panelini_stille(taban)


func gorev_ilerleme_metni(id: String) -> String:
	var etiket = _gorev_sayilari.get(id)
	return String(etiket.text) if etiket != null else ""


func _gorev_panelini_kur() -> void:
	gorev_paneli = PanelContainer.new()
	gorev_paneli.name = "GorevPaneli"
	gorev_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	gorev_paneli.clip_contents = true
	add_child(gorev_paneli)
	var icerik := VBoxContainer.new()
	icerik.name = "Kutu"
	icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gorev_paneli.add_child(icerik)
	gorev_baslik = Label.new()
	gorev_baslik.name = "Baslik"
	gorev_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icerik.add_child(gorev_baslik)
	gorev_satirlari = VBoxContainer.new()
	gorev_satirlari.name = "Satirlar"
	gorev_satirlari.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icerik.add_child(gorev_satirlari)
	tum_gorevler_butonu = Button.new()
	tum_gorevler_butonu.name = "TumGorevler"
	tum_gorevler_butonu.focus_mode = Control.FOCUS_NONE
	tum_gorevler_butonu.size_flags_vertical = Control.SIZE_SHRINK_END
	tum_gorevler_butonu.pressed.connect(gorevler_istendi.emit)
	icerik.add_child(tum_gorevler_butonu)


func _gorev_satiri(id: String, taban: float) -> Control:
	var tanim := Gorevler.bul(id)
	var satir := HBoxContainer.new()
	satir.name = "Gorev_" + id
	satir.add_theme_constant_override("separation", int(taban * 0.012))
	var sol := VBoxContainer.new()
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sol.add_theme_constant_override("separation", int(taban * 0.004))
	satir.add_child(sol)
	var ad := Label.new()
	ad.name = "Ad"
	ad.text = tr(Gorevler.ceviri_ad(id))
	ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS  # Satır kaydırma asgari boyu şişiriyordu.
	ad.clip_text = true
	ArayuzStil.yazi(ad, maxi(int(taban * 0.028), 11), true, "yazi")
	sol.add_child(ad)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", int(taban * 0.008))
	sol.add_child(alt)
	var cubuk := IlerlemeCubugu.new()
	cubuk.name = "Cubuk"
	cubuk.custom_minimum_size = Vector2(0.0, maxf(taban * 0.015, 5.0))
	cubuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cubuk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var simdiki: int = Gorevler.ilerleme(id, Kayit.gorev_sayaclari)
	var hedef: int = maxi(int(tanim["hedef"]), 1)
	cubuk.oran = float(simdiki) / float(hedef)
	var kademeler: Array[String] = Gorevler.grup_kademeleri(Gorevler.grup_anahtari(tanim), String(tanim["tur"]))
	cubuk.kademe_sayisi = kademeler.size()
	cubuk.biten = maxi(kademeler.find(id), 0)
	alt.add_child(cubuk)
	var sayi := Label.new()
	sayi.name = "Sayi"
	sayi.text = "%d / %d" % [simdiki, hedef]
	ArayuzStil.yazi(sayi, maxi(int(taban * 0.022), 9), false, "yazi")
	alt.add_child(sayi)
	_gorev_sayilari[id] = sayi
	var odul := OdulRozeti.new()
	odul.name = "Odul"
	odul.yazi_boy = maxi(int(taban * 0.026), 10)
	odul.ayarla(tanim)
	odul.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	satir.add_child(odul)
	return satir


func _gorev_panelini_yerlestir(ekran: Vector2) -> void:
	if gorev_paneli == null:
		return
	var s: float = minf(ekran.x, ekran.y)
	var pay: float = maxf(s * GOREV_PANEL_ARA, 8.0)
	if _yatay:
		# Buton sütununun solunda ayrı panel; ekran dışına taşmaz.
		var en: float = minf(_temel_sutun.size.x * 1.05, maxf(_temel_sutun.position.x - pay * 2.0, s * 0.3))
		gorev_paneli.position = Vector2(maxf(_temel_sutun.position.x - pay - en, pay), _temel_sutun.position.y)
		gorev_paneli.size = Vector2(minf(en, _temel_sutun.position.x - pay), _temel_sutun.size.y)
	else:
		# Pencerenin altında kalan alan kadar.
		var ust: float = _temel_sutun.end.y + pay
		var kalan: float = maxf(ekran.y - ust - pay, 0.0)
		var boy: float = minf(kalan, s * GOREV_PANEL_BOY_DIKEY)
		gorev_paneli.position = Vector2(_temel_sutun.position.x, ust)
		gorev_paneli.size = Vector2(minf(_temel_sutun.size.x * GOREV_PANEL_EN_DIKEY, ekran.x - pay * 2.0), maxf(boy, 0.0))
	gorev_paneli.visible = gorev_paneli.size.y > s * 0.06


func _gorev_panelini_stille(taban: float) -> void:
	if gorev_paneli == null:
		return
	ArayuzStil.pencere_stili(gorev_paneli, gorev_paneli.size)
	ArayuzStil.yazi(gorev_baslik, maxi(int(taban * 0.028), 11), true, "vurgu")
	tum_gorevler_butonu.text = tr("TUM_GOREVLER")
	tum_gorevler_butonu.custom_minimum_size = Vector2(0.0, maxf(taban * 0.085, 30.0))
	ArayuzStil.buton(tum_gorevler_butonu, maxi(int(taban * 0.028), 11))
	gorev_satirlari.add_theme_constant_override("separation", int(taban * 0.014))


func _stil_uygula() -> void:
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0)
	arkaplan.color = Color(Tema.renk("arka_plan"), KARARTMA_OPAKLIK)
	if _yatay:
		ArayuzStil.sutun_stili(sutun, true, _temel_sutun.size, 0.90, 0.11, 0.05)
	else:
		ArayuzStil.pencere_stili(sutun, _temel_sutun.size, 0.1, 0.05)
	kutu.add_theme_constant_override("separation", int(olcu * 0.032))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * 0.03)

	var baslik_boy := int(clampf(olcu * 0.105, 24.0, 56.0))
	var ana_boy := int(clampf(olcu * 0.068, 18.0, 34.0))
	var dugme_boy := int(clampf(olcu * 0.056, 16.0, 28.0))
	var ana_min := Vector2(0.0, olcu * 0.14)
	var dugme_min := Vector2(0.0, olcu * 0.115)

	ArayuzStil.yazi(baslik, baslik_boy, true)
	devam_butonu.custom_minimum_size = ana_min
	ArayuzStil.vurgulu_buton(devam_butonu, ana_boy)
	for buton in [tekrar_butonu, ayarlar_butonu, menu_butonu]:
		buton.custom_minimum_size = dugme_min
		ArayuzStil.buton(buton, dugme_boy)

	baslik.text = tr("DURAKLATILDI")
	devam_butonu.text = tr("DEVAM")
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	ayarlar_butonu.text = tr("AYARLAR")

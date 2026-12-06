extends Control

# Ayarlar ekranı — C düzeni (PLAN.md §16, §17.4): geniş sütunda/panelde tema, parlama,
# ses efektleri, ses düzeyi, ok sesi ve FPS sayacı. Ana menüden veya duraklatmadan açılan
# bir katmandır; oyunun durumunu değiştirmez. Her değişiklik hemen uygulanır ve Kayit'a yazılır.

signal geri_istendi

const TUTAMAK_CAPI := 32

@onready var sutun: PanelContainer = $Sutun
@onready var geri_butonu: Button = $Sutun/Kutu/Ust/GeriButonu
@onready var baslik: Label = $Sutun/Kutu/Ust/Baslik
@onready var izgara: GridContainer = $Sutun/Kutu/Kaydirma/Izgara

var duzey_kaydirici: HSlider
var _etiketler := {}         # çeviri anahtarı → Label
var _tema_butonlari := {}    # tema adı → Button
var _parlama_butonlari := {} # true/false → Button
var _ses_butonlari := {}     # true/false → Button
var _ok_butonlari := {}      # ok sesi adı → Button
var _fps_butonlari := {}     # true/false → Button
var _temel_sutun := Rect2()
var _yatay := true


func _ready() -> void:
	geri_butonu.pressed.connect(geri_istendi.emit)
	_kur()
	visible = false


func goster() -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	_secimleri_goster()
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, _yatay)


func gizle() -> void:
	visible = false


func yerlesimi_uygula(ekran: Vector2) -> void:
	var m := Yerlesim.menu(ekran, true)
	_temel_sutun = m["sutun"]
	_yatay = m["yatay"]
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	_stil_uygula()


func tema_butonu(ad: String) -> Button:
	return _tema_butonlari.get(ad)


func parlama_butonu(acik: bool) -> Button:
	return _parlama_butonlari.get(acik)


func ses_butonu(acik: bool) -> Button:
	return _ses_butonlari.get(acik)


func ok_sesi_butonu(ad: String) -> Button:
	return _ok_butonlari.get(ad)


func fps_butonu(acik: bool) -> Button:
	return _fps_butonlari.get(acik)


func _kur() -> void:
	var tema_satiri := _satir("TEMA")
	for ad in Tema.SIRA:
		_tema_butonlari[ad] = _secenek(tema_satiri, _tema_sec.bind(ad))
	var parlama_satiri := _satir("PARLAMA")
	for acik in [true, false]:
		_parlama_butonlari[acik] = _secenek(parlama_satiri, _parlama_ac.bind(acik))
	var ses_satiri := _satir("SES_EFEKTLERI")
	for acik in [true, false]:
		_ses_butonlari[acik] = _secenek(ses_satiri, _ses_ac.bind(acik))
	var duzey_satiri := _satir("SES_DUZEYI")
	duzey_kaydirici = HSlider.new()
	duzey_kaydirici.min_value = 0
	duzey_kaydirici.max_value = 100
	duzey_kaydirici.step = 5
	duzey_kaydirici.focus_mode = Control.FOCUS_NONE
	duzey_kaydirici.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	duzey_kaydirici.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	duzey_kaydirici.value_changed.connect(_duzey_degisti)
	duzey_kaydirici.drag_ended.connect(func(_degisti): Ses.cal("blok"))
	duzey_satiri.add_child(duzey_kaydirici)
	var ok_satiri := _satir("OK_SESI")
	for ad in Ses.OK_SESLERI:
		_ok_butonlari[ad] = _secenek(ok_satiri, _ok_sesi_sec.bind(ad))
	var fps_satiri := _satir("FPS_SAYACI")
	for acik in [true, false]:
		_fps_butonlari[acik] = _secenek(fps_satiri, _fps_ac.bind(acik))


# Izgaraya bir satır ekler: solda ayarın adı, sağda seçeneklerin dizileceği kutu.
func _satir(anahtar: String) -> HBoxContainer:
	var etiket := Label.new()
	etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_etiketler[anahtar] = etiket
	izgara.add_child(etiket)
	var kutu := HBoxContainer.new()
	kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.add_theme_constant_override("separation", 10)
	izgara.add_child(kutu)
	return kutu


func _secenek(kutu: HBoxContainer, secilince: Callable) -> Button:
	var buton := Button.new()
	buton.toggle_mode = true
	buton.focus_mode = Control.FOCUS_NONE
	buton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buton.pressed.connect(secilince)
	kutu.add_child(buton)
	return buton


func _stil_uygula() -> void:
	var en := maxf(_temel_sutun.size.x, 320.0)
	var etiket_boy := int(clampf(en * 0.034, 16.0, 26.0))
	var dugme_boy := int(clampf(en * 0.030, 15.0, 22.0))
	var dugme_min := Vector2(clampf(en * 0.21, 96.0, 170.0), clampf(en * 0.072, 42.0, 54.0))

	ArayuzStil.sutun_stili(sutun, _yatay, _temel_sutun.size, 1.0, 0.055, 0.04)
	ArayuzStil.buton(geri_butonu, int(clampf(en * 0.034, 18.0, 26.0)))
	ArayuzStil.yazi(baslik, int(clampf(en * 0.055, 24.0, 42.0)), true)
	geri_butonu.text = tr("GERI")
	baslik.text = tr("AYARLAR")
	for anahtar in _etiketler:
		ArayuzStil.yazi(_etiketler[anahtar], etiket_boy, true)
		_etiketler[anahtar].text = tr(anahtar)
	for ad in _tema_butonlari:
		_secenek_stili(_tema_butonlari[ad], "TEMA_" + ad.to_upper(), dugme_boy, dugme_min)
	_secenek_stili(_parlama_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_parlama_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	_secenek_stili(_ses_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_ses_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	for ad in _ok_butonlari:
		_secenek_stili(_ok_butonlari[ad], "OK_SESI_" + ad.to_upper(), dugme_boy, dugme_min)
	_secenek_stili(_fps_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_fps_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	duzey_kaydirici.custom_minimum_size = Vector2(duzme_genisligi(dugme_min), dugme_min.y)
	_kaydirici_stili()


func duzme_genisligi(dugme_min: Vector2) -> float:
	return dugme_min.x * 2.0 + 10.0


func _secenek_stili(buton: Button, anahtar: String, boyut: int, en_kucuk: Vector2) -> void:
	buton.custom_minimum_size = en_kucuk
	ArayuzStil.secenek(buton, boyut)
	buton.text = tr(anahtar)


# Kaydırıcı: ince çizgi (kılavuz rengi), dolu kısım ve yuvarlak tutamak kalkan renginde.
func _kaydirici_stili() -> void:
	var cizgi := StyleBoxFlat.new()
	cizgi.bg_color = Tema.renk("kilavuz")
	cizgi.set_corner_radius_all(4)
	cizgi.content_margin_top = 4
	cizgi.content_margin_bottom = 4
	var dolu := cizgi.duplicate()
	dolu.bg_color = Tema.renk("kalkan")
	duzey_kaydirici.add_theme_stylebox_override("slider", cizgi)
	duzey_kaydirici.add_theme_stylebox_override("grabber_area", dolu)
	duzey_kaydirici.add_theme_stylebox_override("grabber_area_highlight", dolu)
	var tutamak := _daire_dokusu(Tema.renk("kalkan"))
	for ad in ["grabber", "grabber_highlight", "grabber_disabled"]:
		duzey_kaydirici.add_theme_icon_override(ad, tutamak)


# Kodla çizilmiş dolu daire (PNG yok).
func _daire_dokusu(renk: Color) -> ImageTexture:
	var resim := Image.create(TUTAMAK_CAPI, TUTAMAK_CAPI, false, Image.FORMAT_RGBA8)
	var merkez := Vector2.ONE * (TUTAMAK_CAPI - 1) / 2.0
	for y in TUTAMAK_CAPI:
		for x in TUTAMAK_CAPI:
			var kenar := TUTAMAK_CAPI / 2.0 - Vector2(x, y).distance_to(merkez)
			resim.set_pixel(x, y, Color(renk, clampf(kenar, 0.0, 1.0)))  # Kenarda yumuşak geçiş.
	return ImageTexture.create_from_image(resim)


# Seçili seçenekler basılı görünür; ayarlar Kayit/Tema/Ses'ten okunur.
func _secimleri_goster() -> void:
	for ad in _tema_butonlari:
		_tema_butonlari[ad].set_pressed_no_signal(ad == Tema.aktif)
	for acik in _parlama_butonlari:
		_parlama_butonlari[acik].set_pressed_no_signal(acik == Tema.parlama)
	for acik in _ses_butonlari:
		_ses_butonlari[acik].set_pressed_no_signal(acik == Ses.acik)
	for ad in _ok_butonlari:
		_ok_butonlari[ad].set_pressed_no_signal(ad == Ses.ok_sesi)
	for acik in _fps_butonlari:
		_fps_butonlari[acik].set_pressed_no_signal(acik == Kayit.fps_goster)
	duzey_kaydirici.set_value_no_signal(roundf(Ses.duzey * 100.0))


func _tema_sec(ad: String) -> void:
	Tema.sec(ad)
	Kayit.tema = Tema.aktif
	Kayit.kaydet()
	_stil_uygula()
	_secimleri_goster()


func _parlama_ac(acik: bool) -> void:
	Tema.parlama_ayarla(acik)
	_secimleri_goster()


func _ses_ac(acik: bool) -> void:
	Ses.acik = acik
	Kayit.ses_acik = acik
	Kayit.kaydet()
	_secimleri_goster()


func _duzey_degisti(deger: float) -> void:
	Ses.duzey = deger / 100.0
	Kayit.ses_duzeyi = Ses.duzey
	Kayit.kaydet()


func _ok_sesi_sec(ad: String) -> void:
	Ses.ok_sesi = ad
	Kayit.ok_sesi = ad
	Kayit.kaydet()
	_secimleri_goster()
	Ses.cal(Ses.ok_sesi_adi())  # Seçileni bir kez dinlet.


# FPS göstergesi Kayit.fps_goster'i her karede okur; ayrıca haber vermek gerekmez.
func _fps_ac(acik: bool) -> void:
	Kayit.fps_goster = acik
	Kayit.kaydet()
	_secimleri_goster()

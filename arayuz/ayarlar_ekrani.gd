extends Control

# Ayarlar ekranı (PLAN.md §16, §17.9): ekranın ortasında açılan pencerede ayarlar
# SES / DİL / GÖRÜNTÜ / OYUN başlıkları altında gruplanır. Ana menüden veya duraklatmadan açılan
# bir katmandır; oyunun durumunu değiştirmez. Her değişiklik hemen uygulanır ve Kayit'a yazılır.

signal geri_istendi
signal beta_degisti  # BeatShield beta anahtarı değişti: ana menü düğmesi yenilenir.

const TUTAMAK_CAPI := 32
const KAYDIRMA_ESIGI_ORANI := 0.02  # Kısa kenarın oranı: tuş üstünden başlayan sürükleme de kaydırır.
const BASLIK_BOY_CARPANI := 1.3

@onready var karartma: ColorRect = $Karartma
@onready var sutun: PanelContainer = $Sutun
@onready var geri_butonu: Button = $Sutun/Kutu/Ust/GeriButonu
@onready var baslik: Label = $Sutun/Kutu/Ust/Baslik
@onready var izgara: GridContainer = $Sutun/Kutu/Kaydirma/Izgara
@onready var kaydirma: ScrollContainer = $Sutun/Kutu/Kaydirma

var duzey_kaydirici: HSlider
var _etiketler := {}         # çeviri anahtarı → Label
var _basliklar: Array[String] = []   # bölüm başlığı anahtarları (ekrandaki sırayla)
var _baslik_etiketleri: Array[Label] = []
var _dil_butonlari: Dictionary = {}  # dil kodu ("tr"/"en") → Button
var _parlama_butonlari := {} # true/false → Button
var _ses_butonlari := {}     # true/false → Button
var _tini_butonlari := {}    # true/false → Button (arka tını)
var _fps_butonlari := {}     # true/false → Button
var _titresim_butonlari := {} # true/false → Button
var _beta_butonlari := {}    # true/false → Button (BeatShield beta; yalnız şarkı dosyaları varsa)
var _ogretici_sifirla_butonu: Button
var _rekor_sifirla_butonu: Button
var _rekor_onay_bekliyor: bool = false
var _temel_sutun := Rect2()


func _ready() -> void:
	geri_butonu.pressed.connect(geri_istendi.emit)
	_kur()
	visible = false


func goster() -> void:
	_ogretici_sifirla_butonu.disabled = false
	_rekor_onay_bekliyor = false
	_rekor_sifirla_butonu.disabled = Kayit.rekor <= 0
	yerlesimi_uygula(get_viewport_rect().size)
	_secimleri_goster()
	visible = true
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, false)


func gizle() -> void:
	visible = false


func yerlesimi_uygula(ekran: Vector2) -> void:
	_temel_sutun = Yerlesim.pencere(ekran, Yerlesim.PENCERE_EN, Yerlesim.PENCERE_BOY, Yerlesim.TELEFON_PENCERE_BOY)
	# Ölçüler önce uygulanır: eski (daha büyük) yazı ve boşluklarla verilen boyut, pencerenin
	# asgari enine takılıp daralan ekranda olduğundan geniş kalabiliyordu (Görev 6).
	_stil_uygula()
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size


func dil_butonu(kod: String) -> Button:
	return _dil_butonlari.get(kod)


func parlama_butonu(acik: bool) -> Button:
	return _parlama_butonlari.get(acik)


func ses_butonu(acik: bool) -> Button:
	return _ses_butonlari.get(acik)


func arka_tini_butonu(acik: bool) -> Button:
	return _tini_butonlari.get(acik)


func fps_butonu(acik: bool) -> Button:
	return _fps_butonlari.get(acik)


func titresim_butonu(acik: bool) -> Button:
	return _titresim_butonlari.get(acik)


func beta_butonu(acik: bool) -> Button:
	return _beta_butonlari.get(acik)


func ogretici_sifirla_butonu() -> Button:
	return _ogretici_sifirla_butonu


func rekor_sifirla_butonu() -> Button:
	return _rekor_sifirla_butonu


# Ekrandaki sırayla bölüm başlığı çeviri anahtarları (test için).
func bolum_basliklari() -> Array[String]:
	return _basliklar


func _kur() -> void:
	_baslik_satiri("AYAR_SES")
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
	duzey_satiri.add_child(duzey_kaydirici)
	var tini_satiri := _satir("ARKA_TINI")
	for acik in [true, false]:
		_tini_butonlari[acik] = _secenek(tini_satiri, _arka_tini_ac.bind(acik))
	_baslik_satiri("AYAR_DIL")
	var dil_satiri := _satir("")
	for kod: String in Kayit.diller():
		_dil_butonlari[kod] = _secenek(dil_satiri, _dil_sec.bind(kod))
	_baslik_satiri("AYAR_GORUNTU")
	var parlama_satiri := _satir("PARLAMA")
	for acik in [true, false]:
		_parlama_butonlari[acik] = _secenek(parlama_satiri, _parlama_ac.bind(acik))
	var fps_satiri := _satir("FPS_SAYACI")
	for acik in [true, false]:
		_fps_butonlari[acik] = _secenek(fps_satiri, _fps_ac.bind(acik))
	_baslik_satiri("AYAR_OYUN")
	var titresim_satiri := _satir("TITRESIM")
	for acik in [true, false]:
		_titresim_butonlari[acik] = _secenek(titresim_satiri, _titresim_ac.bind(acik))
	if RushECalar.hazir_mi():  # Şarkı dosyaları yalnız geliştirici bilgisayarında üretilir (gitignore).
		var beta_satiri := _satir("BEATSHIELD_BETA")
		for acik in [true, false]:
			_beta_butonlari[acik] = _secenek(beta_satiri, _beta_ac.bind(acik))
	var ogretici_satiri := _satir("OGRETICILER")
	_ogretici_sifirla_butonu = Button.new()
	_ogretici_sifirla_butonu.focus_mode = Control.FOCUS_NONE
	_ogretici_sifirla_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ogretici_sifirla_butonu.pressed.connect(_ogreticileri_sifirla)
	ogretici_satiri.add_child(_ogretici_sifirla_butonu)
	var rekor_satiri := _satir("REKOR")
	_rekor_sifirla_butonu = Button.new()
	_rekor_sifirla_butonu.focus_mode = Control.FOCUS_NONE
	_rekor_sifirla_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rekor_sifirla_butonu.pressed.connect(_rekoru_sifirla)
	rekor_satiri.add_child(_rekor_sifirla_butonu)


# Bölüm başlığı: ızgara iki hücreyi kaplayamadığı için başlık etiketi + boş hücre.
func _baslik_satiri(anahtar: String) -> void:
	var etiket := Label.new()
	etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basliklar.append(anahtar)
	_baslik_etiketleri.append(etiket)
	izgara.add_child(etiket)
	izgara.add_child(Control.new())


# Izgaraya bir satır ekler: solda ayarın adı (anahtar boşsa boş hücre), sağda seçenek kutusu.
func _satir(anahtar: String) -> HBoxContainer:
	if anahtar.is_empty():
		izgara.add_child(Control.new())
	else:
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

	karartma.color = Color(Tema.renk("arka_plan"), ArayuzStil.PENCERE_KARARTMA)
	ArayuzStil.pencere_stili(sutun, _temel_sutun.size, 0.06, 0.05)
	ArayuzStil.buton(geri_butonu, int(clampf(en * 0.034, 18.0, 26.0)))
	ArayuzStil.yazi(baslik, int(clampf(en * 0.055, 24.0, 42.0)), true)
	geri_butonu.text = tr("GERI")
	baslik.text = tr("AYARLAR")
	for anahtar in _etiketler:
		ArayuzStil.yazi(_etiketler[anahtar], etiket_boy, true)
		_etiketler[anahtar].text = tr(anahtar)
	for i in _basliklar.size():
		ArayuzStil.yazi(_baslik_etiketleri[i], int(etiket_boy * BASLIK_BOY_CARPANI), true, "vurgu")
		_baslik_etiketleri[i].text = tr(_basliklar[i])
	kaydirma.scroll_deadzone = int(minf(_temel_sutun.size.x, _temel_sutun.size.y) * KAYDIRMA_ESIGI_ORANI)
	for kod: String in _dil_butonlari:
		_secenek_stili(_dil_butonlari[kod], "", dugme_boy, dugme_min)
		# İstisna: her dil kendi adıyla görünür (değer zaten çeviri tablosundan gelir), tr() yok.
		_dil_butonlari[kod].text = Kayit.dil_adi(kod)
	_secenek_stili(_parlama_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_parlama_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	_secenek_stili(_ses_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_ses_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	_secenek_stili(_tini_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_tini_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	_secenek_stili(_fps_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_fps_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	_secenek_stili(_titresim_butonlari[true], "ACIK", dugme_boy, dugme_min)
	_secenek_stili(_titresim_butonlari[false], "KAPALI", dugme_boy, dugme_min)
	for acik in _beta_butonlari:
		_secenek_stili(_beta_butonlari[acik], "ACIK" if acik else "KAPALI", dugme_boy, dugme_min)
	_ogretici_sifirla_butonu.custom_minimum_size = Vector2(duzme_genisligi(dugme_min), dugme_min.y)
	ArayuzStil.buton(_ogretici_sifirla_butonu, dugme_boy)
	_ogretici_sifirla_butonu.text = tr("SIFIRLANDI") if _ogretici_sifirla_butonu.disabled else tr("SIFIRLA")
	_rekor_sifirla_butonu.custom_minimum_size = Vector2(duzme_genisligi(dugme_min), dugme_min.y)
	if _rekor_onay_bekliyor:
		ArayuzStil.vurgulu_buton(_rekor_sifirla_butonu, dugme_boy)
		_rekor_sifirla_butonu.text = tr("EMIN_MISIN")
	else:
		ArayuzStil.buton(_rekor_sifirla_butonu, dugme_boy)
		_rekor_sifirla_butonu.text = tr("SIFIRLANDI") if _rekor_sifirla_butonu.disabled else tr("SIFIRLA")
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
	var secili_dil: String = Kayit.aktif_dil()
	for kod: String in _dil_butonlari:
		_dil_butonlari[kod].set_pressed_no_signal(kod == secili_dil)
	for acik in _parlama_butonlari:
		_parlama_butonlari[acik].set_pressed_no_signal(acik == Tema.parlama)
	for acik in _ses_butonlari:
		_ses_butonlari[acik].set_pressed_no_signal(acik == Ses.acik)
	for acik in _tini_butonlari:
		_tini_butonlari[acik].set_pressed_no_signal(acik == Ses.arka_tini)
	for acik in _fps_butonlari:
		_fps_butonlari[acik].set_pressed_no_signal(acik == Kayit.fps_goster)
	for acik in _titresim_butonlari:
		_titresim_butonlari[acik].set_pressed_no_signal(acik == Kayit.titresim)
	for acik in _beta_butonlari:
		_beta_butonlari[acik].set_pressed_no_signal(acik == Kayit.beatshield_beta)
	duzey_kaydirici.set_value_no_signal(roundf(Ses.duzey * 100.0))


func _dil_sec(kod: String) -> void:
	Kayit.dil_sec(kod)
	_stil_uygula()
	_secimleri_goster()


func _parlama_ac(acik: bool) -> void:
	Tema.parlama_ayarla(acik)
	_secimleri_goster()


func _ses_ac(acik: bool) -> void:
	Ses.acik_ayarla(acik)
	Kayit.ses_acik = acik
	Kayit.kaydet()
	_secimleri_goster()


func _duzey_degisti(deger: float) -> void:
	Ses.duzey_ayarla(deger / 100.0)
	Kayit.ses_duzeyi = Ses.duzey
	Kayit.kaydet()


# FPS göstergesi Kayit.fps_goster'i her karede okur; ayrıca haber vermek gerekmez.
func _arka_tini_ac(acik: bool) -> void:
	Ses.arka_tini_ayarla(acik)
	Kayit.arka_tini = acik
	Kayit.kaydet()
	_secimleri_goster()


func _fps_ac(acik: bool) -> void:
	Kayit.fps_goster = acik
	Kayit.kaydet()
	_secimleri_goster()


func _titresim_ac(acik: bool) -> void:
	Kayit.titresim = acik
	Kayit.kaydet()
	_secimleri_goster()


func _beta_ac(acik: bool) -> void:
	Kayit.beatshield_beta = acik
	Kayit.kaydet()
	_secimleri_goster()
	beta_degisti.emit()


func _ogreticileri_sifirla() -> void:
	Kayit.ogreticileri_sifirla()
	Kayit.kaydet()
	_ogretici_sifirla_butonu.disabled = true
	_ogretici_sifirla_butonu.text = tr("SIFIRLANDI")


# Yanlışlıkla sıfırlamayı önlemek için iki dokunuşlu onay: Sıfırla → Emin misin? → Sıfırlandı.
func _rekoru_sifirla() -> void:
	if not _rekor_onay_bekliyor:
		_rekor_onay_bekliyor = true
		_stil_uygula()
		return
	_rekor_onay_bekliyor = false
	Kayit.rekoru_sifirla()
	Kayit.kaydet()
	_rekor_sifirla_butonu.disabled = true
	_stil_uygula()

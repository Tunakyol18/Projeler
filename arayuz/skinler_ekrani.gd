extends Control

# 3 sekmeli Skinler ekranı: Çekirdek (6) · Kalkan (6) · Ok (12: Klasik + 6 Zıt/Nemesis + 5 Tematik).
# Başlangıç klasikleri ücretsiz; diğer tüm skinler Mavi Ok ile 2 dokunuşlu onayla kalıcı açılır.

signal geri_istendi
signal skin_degisti(ad: String)

const DEMO_TOPLAM: float = 3.20
const SEKMELER: Array[String] = ["cekirdek", "kalkan", "ok"]
const OK_ONIZLEME_NOTALARI: Array[int] = [64, 62, 60, 67, 69]

var karartma: ColorRect
var sutun: PanelContainer
var geri_butonu: Button
var baslik: Label
var bakiye_rozet: Control
var onizle_butonu: Button
var sekme_satiri: HBoxContainer
var kaydirma: ScrollContainer
var izgara: GridContainer

var _sekme: String = "cekirdek"
var _sekme_butonlari: Dictionary = {}  # kategori -> Button
var _kartlar: Dictionary = {}          # aktif sekmedeki skin adı -> Button
var _onay_bekleyen: String = ""        # 2 dokunuşlu satın alma onayı bekleyen skin adı
var _onizlenen_cekirdek: String = ""    # Kilitli çekirdeğin geçici dinletilen müziği
var _ok_onizleme_indeks: int = 0
var _temel_sutun := Rect2()
var _ekran := Vector2(1280.0, 800.0)
var _anim_t: float = 0.0
var _demo_t: float = -1.0
var _kuruldu: bool = false


func _ready() -> void:
	if _kuruldu:
		return
	_kuruldu = true
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	karartma = ColorRect.new()
	karartma.name = "Karartma"
	karartma.set_anchors_preset(Control.PRESET_FULL_RECT)
	karartma.color = Color(0.0, 0.0, 0.0, ArayuzStil.PENCERE_KARARTMA)
	add_child(karartma)

	sutun = PanelContainer.new()
	sutun.name = "Sutun"
	add_child(sutun)

	var kutu := VBoxContainer.new()
	kutu.name = "Kutu"
	kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sutun.add_child(kutu)

	var ust := HBoxContainer.new()
	ust.name = "Ust"
	ust.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.add_child(ust)

	geri_butonu = Button.new()
	geri_butonu.name = "GeriButonu"
	geri_butonu.focus_mode = Control.FOCUS_NONE
	geri_butonu.pressed.connect(geri_istendi.emit)
	ust.add_child(geri_butonu)

	baslik = Label.new()
	baslik.name = "Baslik"
	baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ust.add_child(baslik)

	bakiye_rozet = Control.new()
	bakiye_rozet.name = "BakiyeRozet"
	bakiye_rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bakiye_rozet.draw.connect(_bakiye_ciz)
	ust.add_child(bakiye_rozet)

	onizle_butonu = Button.new()
	onizle_butonu.name = "OnizleButonu"
	onizle_butonu.focus_mode = Control.FOCUS_NONE
	onizle_butonu.pressed.connect(_demo_baslat)
	ust.add_child(onizle_butonu)

	sekme_satiri = HBoxContainer.new()
	sekme_satiri.name = "Sekmeler"
	sekme_satiri.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.add_child(sekme_satiri)
	for kat: String in SEKMELER:
		var sb := Button.new()
		sb.name = "Sekme_" + kat
		sb.focus_mode = Control.FOCUS_NONE
		sb.toggle_mode = true
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.pressed.connect(sekme_sec.bind(kat))
		sekme_satiri.add_child(sb)
		_sekme_butonlari[kat] = sb

	kaydirma = ScrollContainer.new()
	kaydirma.name = "Kaydirma"
	kaydirma.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kutu.add_child(kaydirma)

	izgara = GridContainer.new()
	izgara.name = "Izgara"
	izgara.columns = 3
	izgara.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	izgara.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(izgara)

	_kartlari_kur()
	set_process(false)


func goster() -> void:
	_demo_t = -1.0
	_onay_bekleyen = ""
	var boyut: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(boyut)
	visible = true
	set_process(true)
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, false)
	_kartlari_yenile()
	bakiye_rozet.queue_redraw()
	Ses.magaza_modu(true, _sekme)


func gizle() -> void:
	visible = false
	_demo_t = -1.0
	_onay_bekleyen = ""
	_onizlenen_cekirdek = ""
	set_process(false)
	Ses.cekirdek_sec(Kayit.skin)  # Dinletilen geçici müzik kayıtlı çekirdeğe döner.
	Ses.magaza_modu(false)


func sekme_sec(kategori: String) -> void:
	if not (kategori in SEKMELER):
		return
	_sekme = kategori
	_onay_bekleyen = ""
	_demo_t = -1.0
	if _onizlenen_cekirdek != "":
		_onizlenen_cekirdek = ""
		Ses.cekirdek_sec(Kayit.skin)
	if visible:
		Ses.magaza_modu(true, _sekme)
	if kaydirma != null:
		kaydirma.scroll_vertical = 0
	_kartlari_kur()
	_stil_uygula()


func kart_butonu(ad: String) -> Button:
	return _kartlar.get(ad)


func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_ekran = ekran
	var yatay: bool = ekran.x >= ekran.y
	_temel_sutun = Yerlesim.pencere(ekran, 1.24 if yatay else 0.94, 0.94 if yatay else 1.38)
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	izgara.columns = 3 if yatay else 2
	_stil_uygula()


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_anim_t += delta
	if _demo_t >= 0.0:
		_demo_t += delta
		if _demo_t >= DEMO_TOPLAM:
			_demo_t = -1.0
	_kartlari_yenile()
	if bakiye_rozet != null:
		bakiye_rozet.queue_redraw()


func _demo_baslat() -> void:
	if _sekme == "cekirdek":
		_demo_t = 0.0
		_kartlari_yenile()


func _aktif_liste() -> Array[String]:
	match _sekme:
		"kalkan":
			return KalkanCizim.SIRA
		"ok":
			return OkCizim.SIRA
		_:
			return CekirdekCizim.SIRA


func _aktif_secili() -> String:
	match _sekme:
		"kalkan":
			return Kayit.kalkan_skin
		"ok":
			return Kayit.ok_skin
		_:
			return Kayit.skin


func _fiyat(kategori: String, ad: String) -> int:
	match kategori:
		"kalkan":
			return KalkanCizim.fiyat(ad)
		"ok":
			return OkCizim.fiyat(ad)
		_:
			return CekirdekCizim.fiyat(ad)


func _ad_anahtari(kategori: String, ad: String) -> String:
	match kategori:
		"kalkan":
			return KalkanCizim.ceviri_anahtari(ad)
		"ok":
			return OkCizim.ceviri_anahtari(ad)
		_:
			return CekirdekCizim.ceviri_anahtari(ad)


func _kartlari_kur() -> void:
	for cocuk in izgara.get_children():
		izgara.remove_child(cocuk)
		cocuk.queue_free()
	_kartlar.clear()
	for ad: String in _aktif_liste():
		var kart := Button.new()
		kart.name = "Skin_%s_%s" % [_sekme, ad]
		kart.focus_mode = Control.FOCUS_NONE
		kart.text = ""
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kart.size_flags_vertical = Control.SIZE_EXPAND_FILL
		kart.pressed.connect(_kart_tiklandi.bind(ad))
		kart.draw.connect(_kart_ciz.bind(ad))
		izgara.add_child(kart)
		_kartlar[ad] = kart


func _kart_tiklandi(ad: String) -> void:
	if _sekme == "ok":  # Bakiye yetse de yetmese de okun sesi dinletilir.
		Ses.ok_onizle(ad, OK_ONIZLEME_NOTALARI[_ok_onizleme_indeks])
		_ok_onizleme_indeks = (_ok_onizleme_indeks + 1) % OK_ONIZLEME_NOTALARI.size()
	if _sekme == "cekirdek" and not Kayit.skin_acik("cekirdek", ad):
		_onizlenen_cekirdek = ad
		Ses.cekirdek_sec(ad)
	if Kayit.skin_acik(_sekme, ad):
		_onay_bekleyen = ""
		_onizlenen_cekirdek = ""
		match _sekme:
			"kalkan":
				Kayit.kalkan_skin_sec(ad)
			"ok":
				Kayit.ok_skin_sec(ad)
			_:
				Kayit.skin_sec(ad)
		_kart_stilleri()
		_kartlari_yenile()
		skin_degisti.emit(ad)
		return
	var bedel: int = _fiyat(_sekme, ad)
	if Kayit.mavi_ok < bedel:
		_onay_bekleyen = ""
		_kart_stilleri()
		_kartlari_yenile()
		return
	if _onay_bekleyen != ad:
		_onay_bekleyen = ad
		_kart_stilleri()
		_kartlari_yenile()
		return
	if Kayit.skin_satin_al(_sekme, ad, bedel):
		_onay_bekleyen = ""
		_onizlenen_cekirdek = ""
		Ses.an_cal("hak")
		_kart_stilleri()
		_kartlari_yenile()
		if bakiye_rozet != null:
			bakiye_rozet.queue_redraw()
		skin_degisti.emit(ad)


func _kartlari_yenile() -> void:
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		if kart != null:
			kart.queue_redraw()


func _stil_uygula() -> void:
	var boyut: Vector2 = _temel_sutun.size
	if boyut.x <= 0.0 or boyut.y <= 0.0:
		return
	var olcu: float = minf(boyut.x, boyut.y)
	ArayuzStil.pencere_stili(sutun, boyut, 0.04, 0.036)
	var baslik_boy: int = int(clampf(olcu * 0.064, 20.0, 42.0))
	var dugme_boy: int = int(clampf(olcu * 0.034, 13.0, 24.0))
	ArayuzStil.yazi(baslik, baslik_boy, true)
	ArayuzStil.buton(geri_butonu, dugme_boy)
	ArayuzStil.buton(onizle_butonu, dugme_boy)
	baslik.text = tr("SKINLER")
	geri_butonu.text = tr("GERI")
	onizle_butonu.text = tr("SKIN_ONIZLE")
	onizle_butonu.visible = _sekme == "cekirdek"
	var rozet_h: float = clampf(olcu * 0.085, 36.0, 56.0)
	bakiye_rozet.custom_minimum_size = Vector2(rozet_h * 2.15, rozet_h)

	var sekme_adlari := {
		"cekirdek": tr("SEKME_CEKIRDEK"),
		"kalkan": tr("SEKME_KALKAN"),
		"ok": tr("SEKME_OK"),
	}
	for kat: String in SEKMELER:
		var sb: Button = _sekme_butonlari[kat]
		ArayuzStil.secenek(sb, dugme_boy)
		sb.text = sekme_adlari[kat]
		sb.set_pressed_no_signal(kat == _sekme)

	var aralik: int = maxi(int(olcu * 0.02), 8)
	var kutu: VBoxContainer = sutun.get_node("Kutu")
	kutu.add_theme_constant_override("separation", aralik)
	sekme_satiri.add_theme_constant_override("separation", aralik)
	izgara.add_theme_constant_override("h_separation", aralik)
	izgara.add_theme_constant_override("v_separation", aralik)

	# Kartların rahat dokunulabilir ve kaydırılabilir yüksekliği.
	var ic_en: float = boyut.x * 0.90
	var sutun_sayisi: int = maxi(izgara.columns, 1)
	var kart_en: float = maxf((ic_en - float(aralik * (sutun_sayisi - 1))) / float(sutun_sayisi), 110.0)
	var kart_boy: float = clampf(kart_en * 0.84, 118.0, 220.0)
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		kart.custom_minimum_size = Vector2(0.0, kart_boy)

	_kart_stilleri()
	_kartlari_yenile()
	bakiye_rozet.queue_redraw()


func _kart_stilleri() -> void:
	var secili_ad: String = _aktif_secili()
	var kalkan_r: Color = Tema.renk("kalkan")
	var kilavuz_r: Color = Tema.renk("kilavuz")
	var mavi_r: Color = Tema.renk("mavi_ok")
	var vurgu_r: Color = Tema.renk("vurgu")
	var arka: Color = Tema.renk("arka_plan")
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		ArayuzStil.buton(kart, 18)
		var acik: bool = Kayit.skin_acik(_sekme, ad)
		var secili: bool = acik and ad == secili_ad
		var onayda: bool = not acik and ad == _onay_bekleyen
		var normal := StyleBoxFlat.new()
		if secili:
			normal.bg_color = arka.lerp(kalkan_r, 0.13)
			normal.border_color = kalkan_r
			normal.set_border_width_all(3)
		elif onayda:
			normal.bg_color = arka.lerp(mavi_r, 0.22)
			normal.border_color = vurgu_r
			normal.set_border_width_all(3)
		elif acik:
			normal.bg_color = arka.lerp(kalkan_r, 0.03)
			normal.border_color = kilavuz_r
			normal.set_border_width_all(2)
		else:
			normal.bg_color = arka.lerp(Color.BLACK, 0.25)
			normal.border_color = Color(kilavuz_r.r, kilavuz_r.g, kilavuz_r.b, 0.72)
			normal.set_border_width_all(2)
		normal.set_corner_radius_all(16)
		var basili: StyleBoxFlat = normal.duplicate()
		basili.bg_color = normal.bg_color.lerp(kalkan_r, 0.16)
		kart.add_theme_stylebox_override("normal", normal)
		kart.add_theme_stylebox_override("hover", normal)
		kart.add_theme_stylebox_override("pressed", basili)


func _bakiye_ciz() -> void:
	if bakiye_rozet == null:
		return
	var boy: Vector2 = bakiye_rozet.size
	if boy.x <= 4.0 or boy.y <= 4.0:
		return
	var ana: Color = Tema.renk("mavi_ok")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(ana.r, ana.g, ana.b, 0.16)
	kutu.border_color = Color(ana.r, ana.g, ana.b, 0.72)
	kutu.set_border_width_all(2)
	kutu.set_corner_radius_all(int(boy.y * 0.5))
	bakiye_rozet.draw_style_box(kutu, Rect2(Vector2.ZERO, boy))
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = maxi(roundi(boy.y * 0.48), 14)
	var metin: String = str(Kayit.mavi_ok)
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = boy.y * 0.68
	var ara: float = maxf(boy.y * 0.16, 4.0)
	var toplam: float = ikon_boy + ara + olcu.x
	var bas_x: float = (boy.x - toplam) * 0.5
	var cy: float = boy.y * 0.5
	MaviOkCizim.ikon_ciz(bakiye_rozet, Vector2(bas_x + ikon_boy * 0.5, cy), ikon_boy, _anim_t, 1.0)
	bakiye_rozet.draw_string(font, Vector2(bas_x + ikon_boy + ara, cy + font.get_ascent(yazi_boy) * 0.36),
		metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, cekirdek)


func _kart_ciz(ad: String) -> void:
	var kart: Button = _kartlar.get(ad)
	if kart == null:
		return
	var boy: Vector2 = kart.size
	if boy.x <= 8.0 or boy.y <= 8.0:
		return
	var kisa: float = minf(boy.x, boy.y)
	var acik: bool = Kayit.skin_acik(_sekme, ad)
	var secili: bool = acik and ad == _aktif_secili()
	var onayda: bool = not acik and ad == _onay_bekleyen
	var merkez := Vector2(boy.x * 0.5, boy.y * 0.46)

	# 1. Canlı görsel önizleme.
	match _sekme:
		"cekirdek":
			var r: float = clampf(kisa * 0.21, 14.0, 40.0)
			if _demo_t >= 0.0:
				_kart_demo_ciz(kart, ad, merkez, r)
			else:
				CekirdekCizim.ciz(kart, ad, merkez, r, _anim_t, 2, 0.0)
		"kalkan":
			var r: float = clampf(kisa * 0.28, 22.0, 56.0)
			var th: float = maxf(kisa * 0.055, 5.0)
			var ang: float = -PI * 0.5 + sin(_anim_t * 1.1) * 0.55
			var fl: float = pow(maxf(0.0, sin(_anim_t * 2.4)), 14.0)
			kart.draw_circle(merkez, maxf(kisa * 0.05, 4.0), Tema.renk("kilavuz"))
			KalkanCizim.ciz(kart, ad, merkez, r, ang, th, fl, _anim_t, 1.0 if acik else 0.78)
		"ok":
			var uzunluk: float = clampf(kisa * 0.34, 24.0, 58.0)
			var kalinlik: float = maxf(uzunluk * 0.115, 2.4)
			var uc: float = uzunluk * 0.31
			var isima: float = Tema.efekt("isima")
			var kayma: float = sin(_anim_t * 2.6) * 5.0
			var x1: float = boy.x * 0.66 + kayma
			var x2: float = boy.x * 0.60 - kayma
			kart.draw_set_transform(Vector2(x1, boy.y * 0.38), 0.0, Vector2.ONE)
			OkCizim.ciz(kart, ad, uzunluk, kalinlik, uc, Tema.renk("siradaki_ok_1"), isima, _anim_t)
			kart.draw_set_transform(Vector2(x2, boy.y * 0.58), 0.0, Vector2.ONE)
			var alt_renk: Color = Tema.renk("su_ok") if ad == "su" else Tema.renk("ok")
			OkCizim.ciz(kart, ad, uzunluk, kalinlik, uc, alt_renk, isima, _anim_t + 1.1)
			kart.draw_set_transform_matrix(Transform2D.IDENTITY)

	# 2. Alt satırda skin adı.
	var font: Font = ArayuzStil.BASLIK_FONTU
	var ad_metni: String = tr(_ad_anahtari(_sekme, ad))
	var yazi_boy: int = maxi(int(clampf(kisa * 0.11, 12.0, 22.0)), 11)
	var olcu: Vector2 = font.get_string_size(ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var max_en: float = maxf(boy.x - 16.0, 40.0)
	if olcu.x > max_en and olcu.x > 0.0:
		yazi_boy = maxi(int(float(yazi_boy) * max_en / olcu.x), 10)
		olcu = font.get_string_size(ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var y_yazi: float = boy.y - maxf(kisa * 0.09, 10.0)
	var ad_renk: Color = Tema.renk("yazi") if acik else Color(0.82, 0.85, 0.95, 0.82)
	kart.draw_string(font, Vector2((boy.x - olcu.x) * 0.5, y_yazi), ad_metni,
		HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, ad_renk)

	var pad: float = maxf(kisa * 0.055, 7.0)
	# 3. Zıt ok etiketi (sol üstte, Ok sekmesinde).
	if _sekme == "ok" and OkCizim.zit_mi(ad):
		var zit_metin: String = tr("ZIT_ETIKET")
		var zit_boy: int = maxi(int(clampf(kisa * 0.075, 10.0, 14.0)), 9)
		kart.draw_string(font, Vector2(pad, pad + font.get_ascent(zit_boy)),
			zit_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, zit_boy, Tema.renk("kalp"))

	# 4. Sağ üst durum: Seçili / Onayla / Fiyat (Mavi Ok ×N).
	if secili:
		var sec_metin: String = "★ " + tr("SECILI")
		var sec_boy: int = maxi(int(clampf(kisa * 0.08, 10.0, 15.0)), 10)
		var sec_olcu: Vector2 = font.get_string_size(sec_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, sec_boy)
		kart.draw_string(font, Vector2(boy.x - pad - sec_olcu.x, pad + font.get_ascent(sec_boy)),
			sec_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, sec_boy, Tema.renk("kalkan"))
	elif not acik:
		var bedel: int = _fiyat(_sekme, ad)
		var yetiyor: bool = Kayit.mavi_ok >= bedel
		var f_boy: int = maxi(int(clampf(kisa * 0.088, 11.0, 16.0)), 10)
		var f_metin: String = ("%s ×%d" % [tr("AC_ONAY"), bedel]) if onayda else ("×%d" % bedel)
		var f_olcu: Vector2 = font.get_string_size(f_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy)
		var ikon_b: float = float(f_boy) * 1.25
		var ara: float = 4.0
		var sag_x: float = boy.x - pad - f_olcu.x
		var cy: float = pad + maxf(ikon_b * 0.5, font.get_ascent(f_boy) * 0.55)
		var alfa: float = 1.0 if yetiyor else 0.45
		MaviOkCizim.ikon_ciz(kart, Vector2(sag_x - ara - ikon_b * 0.5, cy), ikon_b, _anim_t, alfa)
		var f_renk: Color = Tema.renk("vurgu") if onayda else Tema.renk("mavi_ok_cekirdek")
		f_renk.a = alfa
		kart.draw_string(font, Vector2(sag_x, cy + font.get_ascent(f_boy) * 0.36),
			f_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy, f_renk)


func _kart_demo_ciz(kart: Button, ad: String, merkez: Vector2, r: float) -> void:
	if _demo_t < 1.95:
		var ilerleme: float = clampf(_demo_t / 0.80, 0.0, 1.0)
		if ad == "kalp":
			var pts: PackedVector2Array = CekirdekCizim.kalp_noktalari(merkez, r, 12)
			var yarimlar: Array = Kaybetme.kalbi_yar(pts, merkez, r)
			var e: float = 1.0 - pow(1.0 - ilerleme, 3.0)
			var kayma: float = r * 0.50 * e
			var ana: Color = Tema.renk("kalp")
			for i in 2:
				var yon: float = -1.0 if i == 0 else 1.0
				var yer := PackedVector2Array()
				for p: Vector2 in yarimlar[i]:
					yer.append(merkez + Vector2(yon * kayma, 0.0) + (p - merkez).rotated(yon * 0.14 * e))
				kart.draw_colored_polygon(yer, ana)
		else:
			CekirdekCizim.olum_ciz(kart, ad, merkez, r, ilerleme, _anim_t, 1.0, Vector2.ZERO, Color(0, 0, 0, 0))
	elif _demo_t < 2.80:
		var p: float = (_demo_t - 1.95) / 0.85
		var ayrilma: float = 1.0 - p * p * p
		if ad == "kalp":
			var pts: PackedVector2Array = CekirdekCizim.kalp_noktalari(merkez, r, 12)
			var yarimlar: Array = Kaybetme.kalbi_yar(pts, merkez, r)
			var kayma: float = r * 0.50 * ayrilma
			var ana: Color = Tema.renk("kalp").lerp(Color.WHITE, p * 0.35)
			for i in 2:
				var yon: float = -1.0 if i == 0 else 1.0
				var yer := PackedVector2Array()
				for pt: Vector2 in yarimlar[i]:
					yer.append(merkez + Vector2(yon * kayma, 0.0) + (pt - merkez).rotated(yon * 0.14 * ayrilma))
				kart.draw_colored_polygon(yer, ana)
		else:
			CekirdekCizim.tamir_ciz(kart, ad, merkez, r, ayrilma, p, _anim_t, Vector2.ZERO)
	else:
		var fp: float = clampf((_demo_t - 2.80) / 0.40, 0.0, 1.0)
		var halka_r: float = r * lerpf(1.0, 2.4, fp)
		kart.draw_arc(merkez, halka_r, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, (1.0 - fp) * 0.85), 2.5, true)
		CekirdekCizim.ciz(kart, ad, merkez, r, _anim_t, 2, (1.0 - fp) * 0.65, 1.0 + 0.15 * (1.0 - fp))

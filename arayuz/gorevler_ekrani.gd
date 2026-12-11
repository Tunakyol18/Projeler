class_name GorevlerEkrani
extends Control

# Görevler ve başarımlar ekranı (PLAN.md §41): iki sekme (Başarımlar / Görevler), her satırda ad,
# açıklama, ilerleme çubuğu ve ödül düğmesi ("+N" ve mavi ok; bitmemişse soluk ve basılamaz, hepsi
# toplanınca ✓). Liste Mağaza gibi parmakla sürüklenir/fiskelenir (ham dokunuşlar, DikeyKaydirma). Ayarlar ekranının kalıbıyla ekranın
# ortasında pencere olarak açılır; oyunun durumunu değiştirmez. Ödül yalnızca "Topla" ile verilir.

signal geri_istendi

const SEKMELER: Array[String] = ["basarim", "gorev"]
const PENCERE_EN_YATAY := 1.24
const PENCERE_BOY_YATAY := 0.94
const PENCERE_EN_DIKEY := 0.94
const PENCERE_BOY_DIKEY := 1.38
const SATIR_ALFA := 0.5       # Satır zemininin saydamlığı.
const CARPI := "✓"
# Ölçüler ekranın kısa kenarına (Yerlesim.ui_taban) oranla; Mağaza ekranıyla aynı dokunma boyları.
const SEKME_BOY := 0.10       # Sekme düğmesi boyu.
const SEKME_ARASI := 0.06     # İki sekme arası boşluk.
const GERI_EN_YATAY := 0.22   # Sağ alt Geri düğmesi eni (Mağaza ile aynı).
const GERI_EN_DIKEY := 0.34
const GERI_BOY := 0.085
const KILITLI_ALFA := 0.42    # Henüz toplanamayan ödül düğmesinin soluk görünümü.

var sekme: String = "basarim"

var karartma: ColorRect
var sutun: PanelContainer
var geri_butonu: Button
var baslik: Label
var sekme_satiri: HBoxContainer
var kaydirma: ScrollContainer
var satirlar_kutusu: VBoxContainer

var _sekme_butonlari: Dictionary = {}  # sekme adı → Button
var _satir_ad: Dictionary = {}         # görev id → ad etiketi
var _satir_topla: Dictionary = {}      # görev id → "Topla" düğmesi
var _temel_sutun := Rect2()
var _ekran := Vector2(1280.0, 800.0)
var _guvenli := Vector4.ZERO
var _kuruldu: bool = false
var _kaydirma := DikeyKaydirma.new()
var _parmak: int = -1          # Kaydırmayı yöneten ilk parmağın indeksi.
var _surukledi: bool = false
var _durduran: bool = false    # Bu dokunuş yalnızca kayan listeyi durdurdu (ödül toplanmaz).
var _son_hiz: float = 0.0
var _basla_yer := Vector2.ZERO
var _basta_odul: String = ""   # Dokunuşun başladığı ödül düğmesinin satır id'si.


# İlerleme çubukları ayrı betikte (arayuz/ilerleme_cubugu.gd): duraklatma paneli de aynısını kullanır.


func _ready() -> void:
	if _kuruldu:
		return
	_kuruldu = true
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)

	karartma = ColorRect.new()
	karartma.name = "Karartma"
	karartma.set_anchors_preset(Control.PRESET_FULL_RECT)
	karartma.color = Color(Tema.renk("arka_plan"), ArayuzStil.PENCERE_KARARTMA)
	karartma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(karartma)

	sutun = PanelContainer.new()
	sutun.name = "Sutun"
	add_child(sutun)

	var kutu := VBoxContainer.new()
	kutu.name = "Kutu"
	kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sutun.add_child(kutu)

	baslik = Label.new()
	baslik.name = "Baslik"
	baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kutu.add_child(baslik)

	sekme_satiri = HBoxContainer.new()
	sekme_satiri.name = "Sekmeler"
	sekme_satiri.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.add_child(sekme_satiri)
	for ad: String in SEKMELER:
		var dugme := Button.new()
		dugme.name = "Sekme_" + ad
		dugme.focus_mode = Control.FOCUS_NONE
		dugme.toggle_mode = true
		dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dugme.pressed.connect(sekme_sec.bind(ad))
		sekme_satiri.add_child(dugme)
		_sekme_butonlari[ad] = dugme

	kaydirma = ScrollContainer.new()
	kaydirma.name = "Kaydirma"
	kaydirma.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydirma.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	kaydirma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kutu.add_child(kaydirma)

	satirlar_kutusu = VBoxContainer.new()
	satirlar_kutusu.name = "Satirlar"
	satirlar_kutusu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	satirlar_kutusu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kaydirma.add_child(satirlar_kutusu)

	# Geri düğmesi diğer ekranlardaki gibi sağ altta.
	var alt := HBoxContainer.new()
	alt.name = "Alt"
	alt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kutu.add_child(alt)
	var bosluk := Control.new()
	bosluk.name = "Bosluk"
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alt.add_child(bosluk)
	geri_butonu = Button.new()
	geri_butonu.name = "GeriButonu"
	geri_butonu.focus_mode = Control.FOCUS_NONE
	geri_butonu.pressed.connect(geri_istendi.emit)
	alt.add_child(geri_butonu)

	if not Tema.degisti.is_connected(_tema_degisti):
		Tema.degisti.connect(_tema_degisti)
	_stil_uygula(_ekran)
	_secimleri_goster()
	_satirlari_kur()


func _tema_degisti() -> void:
	if _kuruldu:
		_stil_uygula(_ekran)
		_satirlari_kur()


func goster() -> void:
	yerlesimi_uygula(get_viewport_rect().size)
	_secimleri_goster()
	_satirlari_kur()
	_kaydirmayi_sifirla()
	visible = true
	set_process(true)
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, false)


func gizle() -> void:
	visible = false


func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	var yeni := Vector4(sol, ust, sag, alt)
	if yeni == _guvenli:
		return
	_guvenli = yeni
	if sutun != null and _ekran.x > 0.0 and _ekran.y > 0.0:
		yerlesimi_uygula(_ekran)


# O sekmede gösterilen satırların id'leri (LISTE sırasıyla); test bunu okur. Görevler sekmesinde her
# kademe grubu tek satırdır ve satırın id'si grubun şu anki kademesidir.
func satir_idleri() -> Array[String]:
	var sonuc: Array[String] = []
	if sekme == "gorev":
		for sayac: String in Gorevler.gruplar("gorev"):
			sonuc.append(Gorevler.grup_simdiki(sayac, Kayit.gorev_sayaclari))
		return sonuc
	for tanim: Dictionary in Gorevler.LISTE:
		if String(tanim["tur"]) == sekme:
			sonuc.append(String(tanim["id"]))
	return sonuc


# Satırdaki ad metni (gizli ve bitmemiş görevde "???").
func ad_metni(id: String) -> String:
	var etiket = _satir_ad.get(id)
	return String(etiket.text) if etiket != null else ""


func satir_topla_butonu(id: String) -> Button:
	return _satir_topla.get(id)


func sekme_sec(ad: String) -> void:
	if not (ad in SEKMELER):
		return
	sekme = ad
	_secimleri_goster()
	_satirlari_kur()
	_kaydirmayi_sifirla()


# Ödülü verir: yalnızca toplanabilir görevde true döner ve listeyi tazeler.
func topla(id: String) -> bool:
	if not Kayit.gorev_topla(id):
		return false
	Ses.an_cal("hak")
	call_deferred("_satirlari_kur")  # Düğme kendi sinyalinde silinmesin.
	return true


func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_ekran = ekran
	var yatay: bool = ekran.x >= ekran.y
	_temel_sutun = Yerlesim.pencere(ekran, PENCERE_EN_YATAY if yatay else PENCERE_EN_DIKEY,
		PENCERE_BOY_YATAY if yatay else PENCERE_BOY_DIKEY, Yerlesim.TELEFON_PENCERE_BOY)
	var guvenli := Rect2(_guvenli.x, _guvenli.y, ekran.x - _guvenli.x - _guvenli.z, ekran.y - _guvenli.y - _guvenli.w)
	if guvenli.size.x > 0.0 and guvenli.size.y > 0.0:
		_temel_sutun = _temel_sutun.intersection(guvenli)
	_stil_uygula(ekran)
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	_satirlari_kur()


func _stil_uygula(ekran: Vector2) -> void:
	var taban: float = maxf(Yerlesim.ui_taban(ekran), 200.0)
	ArayuzStil.pencere_stili(sutun, _temel_sutun.size)
	karartma.color = Color(Tema.renk("arka_plan"), ArayuzStil.PENCERE_KARARTMA)
	baslik.text = tr("GOREVLER")
	ArayuzStil.yazi(baslik, maxi(int(taban * 0.052), 18), true, "rekor")
	geri_butonu.text = tr("GERI")
	ArayuzStil.buton(geri_butonu, maxi(int(taban * 0.034), 13))
	var yatay: bool = ekran.x >= ekran.y
	var geri_en: float = (GERI_EN_YATAY if yatay else GERI_EN_DIKEY) * taban
	if _temel_sutun.size.x > 0.0:
		geri_en = minf(geri_en, _temel_sutun.size.x * 0.5)
	geri_butonu.custom_minimum_size = Vector2(geri_en, GERI_BOY * taban)
	var sekme_yazi := maxi(int(taban * 0.032), 12)
	for ad: String in SEKMELER:
		var dugme: Button = _sekme_butonlari.get(ad)
		if dugme == null:
			continue
		dugme.text = tr("BASARIMLAR") if ad == "basarim" else tr("GOREVLER_SEKME")
		ArayuzStil.secenek(dugme, sekme_yazi)
		dugme.custom_minimum_size = Vector2(0.0, maxf(taban * SEKME_BOY, 40.0))
	sekme_satiri.add_theme_constant_override("separation", int(taban * SEKME_ARASI))
	satirlar_kutusu.add_theme_constant_override("separation", int(taban * 0.018))
	var kutu: VBoxContainer = sutun.get_node_or_null("Kutu")
	if kutu != null:
		kutu.add_theme_constant_override("separation", int(taban * 0.028))


func _secimleri_goster() -> void:
	for ad: String in SEKMELER:
		var dugme: Button = _sekme_butonlari.get(ad)
		if dugme != null:
			dugme.button_pressed = ad == sekme


func _satirlari_kur() -> void:
	if satirlar_kutusu == null:
		return
	for cocuk in satirlar_kutusu.get_children():
		satirlar_kutusu.remove_child(cocuk)
		cocuk.queue_free()
	_satir_ad.clear()
	_satir_topla.clear()
	var taban: float = maxf(Yerlesim.ui_taban(_ekran), 200.0)
	for id: String in satir_idleri():
		satirlar_kutusu.add_child(_satir_kur(id, taban))
	_fareyi_kapat(satirlar_kutusu)


# Satırların hiçbir parçası dokunmayı yutmaz: kaydırma ve ödül dokunuşu _input'ta çözülür.
func _fareyi_kapat(dugum: Node) -> void:
	for cocuk in dugum.get_children():
		if cocuk is Control:
			(cocuk as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fareyi_kapat(cocuk)


func _kaydirmayi_sifirla() -> void:
	_kaydirma = DikeyKaydirma.new()
	_parmak = -1
	_surukledi = false
	_durduran = false
	_basta_odul = ""
	if kaydirma != null:
		kaydirma.scroll_vertical = 0
	if satirlar_kutusu != null:
		satirlar_kutusu.position.y = 0.0


func _notification(ne: int) -> void:
	if ne == NOTIFICATION_APPLICATION_FOCUS_OUT or ne == NOTIFICATION_APPLICATION_PAUSED:
		# Bırakma olayı hiç gelmeyebilir: sürükleme durumu temizlenir.
		if _parmak != -1:
			_kaydirma.birak(0.0, minf(_ekran.x, _ekran.y))
		_parmak = -1
		_surukledi = false
		_basta_odul = ""


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	var en_cok: float = maxf(satirlar_kutusu.get_combined_minimum_size().y - kaydirma.size.y, 0.0)
	_kaydirma.en_cok = en_cok
	_kaydirma.ilerle(delta)
	var sinirli: float = clampf(_kaydirma.konum, 0.0, en_cok)
	kaydirma.scroll_vertical = int(sinirli)
	# Lastik payı: taşan kısım listeyi görsel olarak kaydırır (Mağaza ekranıyla aynı).
	satirlar_kutusu.position.y = -sinirli - DikeyKaydirma.tasma(_kaydirma.konum, en_cok)


# Ham dokunuşlar (mouse emülasyonu çift işlemesin diye yalnızca ScreenTouch/ScreenDrag): sürükleme
# ve fiske listeyi kaydırır; sürüklenmeden aynı ödül düğmesinde biten kısa dokunuş ödülü toplar.
func _input(olay: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var kisa: float = minf(_ekran.x, _ekran.y)
	if olay is InputEventScreenTouch:
		var yer: Vector2 = make_input_local(olay).position
		if olay.pressed:
			if _parmak != -1 or not kaydirma.get_global_rect().has_point(yer):
				return
			_durduran = _kaydirma.hareketli()
			_parmak = olay.index
			_surukledi = false
			_son_hiz = 0.0
			_basla_yer = yer
			_basta_odul = "" if _durduran else _odul_bul(yer)
			_kaydirma.basla(yer.y)
		elif olay.index == _parmak:
			_parmak = -1
			var iptal: bool = olay.canceled
			_kaydirma.birak(0.0 if iptal else _son_hiz, kisa)
			if not (_durduran or iptal or _surukledi) and _basta_odul != "" and _odul_bul(yer) == _basta_odul:
				var dugme: Button = _satir_topla.get(_basta_odul)
				if dugme != null:
					dugme.pressed.emit()
			_basta_odul = ""
			_durduran = false
	elif olay is InputEventScreenDrag and olay.index == _parmak:
		var yer: Vector2 = make_input_local(olay).position
		var kaydi: bool = _kaydirma.hareket(yer.y, kisa)
		if not _surukledi and (kaydi or (yer - _basla_yer).length() >= DikeyKaydirma.ESIK * kisa):
			_surukledi = true
		_son_hiz = olay.velocity.y


# Ham dokunuş konumundaki toplanabilir ödül düğmesinin satır id'si ("" = yok).
func _odul_bul(konum: Vector2) -> String:
	for id: String in _satir_topla:
		var dugme: Button = _satir_topla[id]
		if dugme != null and dugme.is_visible_in_tree() and dugme.get_global_rect().has_point(konum):
			return id
	return ""


func _satir_kur(id: String, taban: float) -> Control:
	var tanim := Gorevler.bul(id)
	var tamam: bool = Gorevler.tamam_mi(id, Kayit.gorev_sayaclari)
	# Kademe grubu: bitenler dolu, şu anki kısmen dolu, sonrakiler gizli. Toplanmamış en eski kademenin
	# "Topla"sı bu satırda durur; grubun tüm kademeleri toplanınca ✓.
	var kademeler: Array[String] = Gorevler.grup_kademeleri(String(tanim["sayac"]))
	var biten: int = 0
	var odul_id: String = id
	var toplandi: bool = true
	for k: String in kademeler:
		if Gorevler.tamam_mi(k, Kayit.gorev_sayaclari):
			biten += 1
		if not Kayit.toplanan_gorevler.has(k):
			toplandi = false
	for k: String in kademeler:
		if Kayit.gorev_toplanabilir(k):
			odul_id = k
			break
	var gizli: bool = bool(tanim.get("gizli", false)) and not tamam
	var patron: bool = id == "BASARIM_PATRON"

	var panel := PanelContainer.new()
	panel.name = "Satir_" + id
	panel.add_theme_stylebox_override("panel", _satir_stili(taban, patron))
	var satir := HBoxContainer.new()
	satir.add_theme_constant_override("separation", int(taban * 0.026))
	panel.add_child(satir)

	var metin := VBoxContainer.new()
	metin.name = "Metin"
	metin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	metin.add_theme_constant_override("separation", int(taban * 0.008))
	satir.add_child(metin)

	var ad := Label.new()
	ad.name = "Ad"
	ad.text = "???" if gizli else tr(Gorevler.ceviri_ad(id))
	ArayuzStil.yazi(ad, maxi(int(taban * 0.036), 13), true, "vurgu" if patron else "yazi")
	metin.add_child(ad)
	_satir_ad[id] = ad

	var aciklama := Label.new()
	aciklama.name = "Aciklama"
	aciklama.text = tr("GIZLI_GOREV") if gizli else tr(Gorevler.ceviri_aciklama(id))
	aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ArayuzStil.yazi(aciklama, maxi(int(taban * 0.025), 10), false, "yazi")
	aciklama.modulate.a = 0.78
	metin.add_child(aciklama)

	if tanim.has("saldiri"):
		var seviye: int = Kayit.bolum_seviyesi(String(tanim["saldiri"]))
		if seviye > 0:
			var en_iyi := Label.new()
			en_iyi.name = "EnIyiSeviye"
			en_iyi.text = tr("EN_IYI_SEVIYE") % (seviye + 1)
			ArayuzStil.yazi(en_iyi, maxi(int(taban * 0.022), 9), false, "yazi")
			en_iyi.modulate.a = 0.6
			metin.add_child(en_iyi)

	var alt := HBoxContainer.new()
	alt.name = "Ilerleme"
	alt.add_theme_constant_override("separation", int(taban * 0.010))
	metin.add_child(alt)
	var cubuk := IlerlemeCubugu.new()
	cubuk.name = "Cubuk"
	cubuk.custom_minimum_size = Vector2(0.0, maxf(taban * 0.018, 6.0))
	cubuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cubuk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var simdiki: int = Gorevler.ilerleme(id, Kayit.gorev_sayaclari)
	var hedef: int = maxi(int(tanim["hedef"]), 1)
	cubuk.oran = float(simdiki) / float(hedef)
	cubuk.kademe_sayisi = kademeler.size()
	cubuk.biten = mini(biten, kademeler.size() - 1) if biten >= kademeler.size() else biten
	alt.add_child(cubuk)
	var sayi := Label.new()
	sayi.name = "Sayi"
	sayi.text = "%d / %d" % [simdiki, hedef]
	ArayuzStil.yazi(sayi, maxi(int(taban * 0.023), 9), false, "yazi")
	sayi.modulate.a = 0.8
	alt.add_child(sayi)

	if toplandi:
		var tik := Label.new()
		tik.name = "Toplandi"
		tik.text = CARPI
		ArayuzStil.yazi(tik, maxi(int(taban * 0.046), 16), true, "dugme")
		tik.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		satir.add_child(tik)
	else:
		# Ödül düğmesi: toplanabilirse parlak ve basılır, değilse soluk ve basılamaz (kilit simgesi yok).
		var toplanabilir: bool = Kayit.gorev_toplanabilir(odul_id)
		var dugme := Button.new()
		dugme.name = "Topla" if toplanabilir else "Odul"
		dugme.focus_mode = Control.FOCUS_NONE
		var yazi_boy: int = maxi(int(taban * 0.030), 11)
		if toplanabilir:
			ArayuzStil.vurgulu_buton(dugme, yazi_boy)
			dugme.pressed.connect(topla.bind(odul_id))
			_satir_topla[id] = dugme
		else:
			ArayuzStil.buton(dugme, yazi_boy)
			dugme.disabled = true
			dugme.add_theme_stylebox_override("disabled", dugme.get_theme_stylebox("normal"))
			dugme.modulate.a = KILITLI_ALFA
		var rozet := OdulRozeti.new()
		rozet.name = "Rozet"
		rozet.set_anchors_preset(Control.PRESET_FULL_RECT)
		rozet.yazi_boy = yazi_boy
		rozet.renk_anahtari = "oyna_yazi" if toplanabilir else "yazi"
		rozet.ayarla(Gorevler.bul(odul_id))
		dugme.add_child(rozet)
		dugme.custom_minimum_size = Vector2(maxf(taban * 0.20, rozet.get_combined_minimum_size().x + yazi_boy * 1.6),
			taban * 0.085)
		dugme.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		satir.add_child(dugme)
	return panel


func _satir_stili(taban: float, patron: bool) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	var zemin := Tema.renk("arka_plan_ic")
	zemin.a = SATIR_ALFA
	kutu.bg_color = zemin
	var kenar := Tema.renk("rekor") if patron else Tema.renk("kilavuz")
	kenar.a = 0.9 if patron else 0.45
	kutu.border_color = kenar
	kutu.set_border_width_all(maxi(1, roundi(taban * 0.0025)))
	kutu.anti_aliasing = true
	kutu.set_corner_radius_all(maxi(6, roundi(taban * 0.022)))
	kutu.content_margin_left = taban * 0.028
	kutu.content_margin_right = taban * 0.028
	kutu.content_margin_top = taban * 0.020
	kutu.content_margin_bottom = taban * 0.020
	return kutu

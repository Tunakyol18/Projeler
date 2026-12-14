extends Control

# 5 sekmeli Mağaza ekranı: Çekirdek (6) · Kalkan (6) · Ok (12: Klasik + 6 Zıt/Nemesis + 5 Tematik) ·
# Temalar (4) · Eşyalar (3). Başlangıç klasikleri ücretsiz; diğer skinler Mavi Ok ile BASILI TUTARAK
# kalıcı açılır (kısa dokunuş asla satın almaz). Eşyalar tek oyunluktur ve biriktirilebilir (PLAN.md §43).

signal geri_istendi
signal skin_degisti(ad: String)

const DEMO_TOPLAM: float = 3.20
const SATIN_ALMA_TUTMA := 0.8    # sn: kilitli kartta basılı tutma süresi (dolunca satın alınır).
const KAPLAMA_GERI := 0.15       # sn: iptal/bırakışta kaplamanın geri çekilme süresi.
const YETERSIZ_SURE := 0.35      # sn: bakiye yetmeyince kartın titreme/yanıp sönme süresi.
const YETERSIZ_SALLANTI := 0.03  # Titreme genliği / kart eni.
const YETERSIZ_DEVIR := 4.0      # Titreme devri (süre boyunca).
const YETERSIZ_ALFA := 0.25      # Yanıp sönme kaplamasının en yüksek saydamlığı.
const PARLAMA_SURE := 0.45       # sn: satın alınca kartın parlama süresi.
const PARLAMA_ALFA := 0.55       # Parlamanın en yüksek saydamlığı.
const KAPLAMA_ALFA := 0.35       # Dolum kaplamasının saydamlığı.
const KAPLAMA_KENAR_ALFA := 0.95 # Dolumun sağ kenar çizgisinin saydamlığı.
const KAPLAMA_KENAR_KALINLIK := 0.018  # Kenar çizgisi kalınlığı / kart kısa kenarı.
const KAPLAMA_IC_PAY := 0.02     # Kaplamanın kart kenarından içeri payı / kart kısa kenarı.
const KART_KOSE_ORANI := 0.10    # Köşe yarıçapı / kart kısa kenarı (kart stili ve kaplama aynı).
const AZAMI_KARE_SURESI := 0.05  # sn: tek karede tutma/animasyon ilerlemesi üst sınırı (takılma = kazara satın alma olmasın).
const IPUCU_BOY := 0.075         # "Basılı tut" ipucu yazı boyu / kart kısa kenarı.
const SEKMELER: Array[String] = ["cekirdek", "kalkan", "ok", "tema", "esya"]
const OK_ONIZLEME_NOTALARI: Array[int] = [64, 62, 60, 67, 69]
const SEKME_YAZI_ORANI := 0.042   # Sekme yazı boyu hedefi = pencere kısa kenarı x bu; dört sekme sığmazsa küçülür.
const SEKME_YATAY_PAY := 0.4     # Sekme kapsülünün sol/sağ iç boşluğu = sekme yazı boyu x bu.
const SEKME_YAZI_ASGARI := 12    # Sekme yazı boyunun inebileceği en küçük değer.
const PENCERE_YATAY_PAY := 0.04  # Pencere içeriğinin yan payı (ArayuzStil.pencere_stili ile aynı).
const TEMA_IZGARA_ARALIK_ORANI := 0.075    # Tema önizleme ızgara aralığı / kart kısa kenarı (sık ve ince).
const TEMA_IZGARA_KALINLIK_ORANI := 0.006  # Tema önizleme ızgara çizgisi kalınlığı / kart kısa kenarı.
const TEMA_KENAR_ORANI := 0.10             # Önizleme içeriğinin kart yanlarından payı / kart kısa kenarı.
const TEMA_UST_ORANI := 0.05               # Önizleme grubunun kart üstünden payı / kart kısa kenarı.
const TEMA_AD_ARALIGI_ORANI := 0.04        # Önizleme grubu ile ad yazısı arası / kart kısa kenarı.
const TEMA_ISIMA_YARICAP_ORANI := 0.5      # Arka plan ışımasının yarıçapı / kart kısa kenarı (kart dışına taşmaz).
const TEMA_ARC_YARICAP_ORANI := 0.19       # Kalkan yayının yarıçapı / kart kısa kenarı.
const TEMA_ARC_KALINLIK_ORANI := 0.032     # Kalkan yayının kalınlığı / kart kısa kenarı.
const TEMA_ARC_KAYMA_ORANI := 0.02         # Yay merkezinin kalp merkezinden yukarı kayması / kart kısa kenarı.
const TEMA_ARC_ACI := 100.0                # Kalkan yayının açısı (derece); kalbin üstünde.
const TEMA_KALP_ORANI := 0.095             # Kalbin yarıçapı / kart kısa kenarı (arena birimi).
const TEMA_KALP_OYNA_ARALIGI := 0.05       # Kalp altı ile Oyna kapsülü arası / kart kısa kenarı.
const TEMA_OYNA_EN_ORANI := 0.46           # Oyna kapsülü eni / kart kısa kenarı.
const TEMA_OYNA_BOY_ORANI := 0.135         # Oyna kapsülü boyu / kart kısa kenarı.
const TEMA_OYNA_UCGEN_ORANI := 0.042       # Oyna kapsülündeki üçgenin boyu / kart kısa kenarı.
const TEMA_ALT_ARALIGI_ORANI := 0.035      # Oyna ile ikincil kapsül satırı arası / kart kısa kenarı.
const TEMA_IKINCI_EN_ORANI := 0.215        # İkincil kapsül eni / kart kısa kenarı.
const TEMA_IKINCI_BOY_ORANI := 0.10        # İkincil kapsül boyu / kart kısa kenarı.
const TEMA_IKINCI_ARALIK_ORANI := 0.03     # İki ikincil kapsül arası / kart kısa kenarı.
const DOKUNMA_HEDEFI := 0.12    # Kartın en kısa kenarı >= ekran kısa kenarı x bu.
const KART_ORANI := 0.9          # Kart boyu / eni (dikeyde daha büyük, rahat dokunulur kartlar).
const GERI_EN_YATAY := 0.22      # Sağ alt Geri butonu eni / ekran kısa kenarı.
const GERI_EN_DIKEY := 0.34
const GERI_BOY := 0.085          # Geri butonu boyu / ekran kısa kenarı.

var karartma: ColorRect
var sutun: PanelContainer
var geri_butonu: Button
var baslik: Label
var bakiye_rozet: Control
var sekme_satiri: HBoxContainer
var kaydirma: ScrollContainer
var izgara: GridContainer
var satin_alma: SatinAlmaGosterisi  # Satın alma gösterisi (PLAN.md §44); mağazanın üstünde.

var _sekme: String = "cekirdek"
var _sekme_butonlari: Dictionary = {}  # kategori -> Button
var _kartlar: Dictionary = {}          # aktif sekmedeki skin adı -> Button
var _tutulan: String = ""              # Basılı tutarak satın alınmakta olan skin.
var _kaplama: float = 0.0              # 0..1 dolum (iptalde geri çekilir).
var _kaplama_ad: String = ""
var _dokunus_ad: String = ""           # Şu an basılı kart ("" = yok / iptal).
var _dokunus_tamam: bool = false       # Bu dokunuşta satın alma bitti; bırakınca bir şey yapma.
var _kose: int = 0                     # Kart köşe yarıçapı (piksel; _stil_uygula'da kart boyundan).
var _yetersiz_ad: String = ""
var _yetersiz_t: float = 0.0
var _parlama_ad: String = ""
var _parlama_t: float = 0.0
var _demo_ad: String = ""
var _basla_yer := Vector2.ZERO
var _onizlenen_cekirdek: String = ""    # Kilitli çekirdeğin geçici dinletilen müziği
var _ok_onizleme_indeks: int = 0
var _temel_sutun := Rect2()
var _guvenli := Vector4.ZERO            # sol, üst, sağ, alt güvenli alan payları.
var _kaydirma := DikeyKaydirma.new()
var _parmak: int = -1                   # Kaydırmayı yöneten ilk parmağın indeksi.
var _durduran: bool = false             # Bu dokunuş yalnızca kayan listeyi durdurdu (kısa dokunuş değil).
var _surukledi: bool = false
var _basta_kart: String = ""
var _son_hiz: float = 0.0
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
	karartma.color = Color(Tema.renk("arka_plan"), ArayuzStil.PENCERE_KARARTMA)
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
	kaydirma.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	kaydirma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kutu.add_child(kaydirma)

	izgara = GridContainer.new()
	izgara.name = "Izgara"
	izgara.columns = 3
	izgara.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	izgara.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(izgara)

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

	_kartlari_kur()
	satin_alma = SatinAlmaGosterisi.new()
	satin_alma.name = "SatinAlmaGosterisi"
	add_child(satin_alma)  # En son çocuk: her şeyin üstünde çizilir ve dokunuşu yutar.
	if not Tema.degisti.is_connected(_tema_degisti):
		Tema.degisti.connect(_tema_degisti)
	set_process(false)


func _tema_degisti() -> void:
	if _kuruldu:
		_stil_uygula()
		_kartlari_yenile()


func goster() -> void:
	if satin_alma != null:
		satin_alma.kapat()  # Önceki oturumdan açık kalmış gösteri varsa kapanır.
	Kayit.magaza_goruldu()  # Mağaza noktası, mağaza görülünce söner (PLAN.md §44).
	_demo_t = -1.0
	_kaydirmayi_sifirla()
	var boyut: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(boyut)
	visible = true
	set_process(true)
	ArayuzStil.sutun_kaydir(sutun, _temel_sutun.position, false)
	_kartlari_yenile()
	bakiye_rozet.queue_redraw()
	Ses.magaza_modu(true, _sekme)


func gizle() -> void:
	if satin_alma != null:
		satin_alma.kapat()
	visible = false
	_kaydirmayi_sifirla()
	_demo_t = -1.0
	_onizlenen_cekirdek = ""
	set_process(false)
	Ses.cekirdek_sec(Kayit.skin)  # Dinletilen geçici müzik kayıtlı çekirdeğe döner.
	Ses.magaza_modu(false)


func sekme_sec(kategori: String) -> void:
	if not (kategori in SEKMELER):
		return
	_sekme = kategori
	_demo_t = -1.0
	if _onizlenen_cekirdek != "":
		_onizlenen_cekirdek = ""
		Ses.cekirdek_sec(Kayit.skin)
	if visible:
		Ses.magaza_modu(true, _sekme)
	_kaydirmayi_sifirla()
	_kartlari_kur()
	_stil_uygula()


func _kaydirmayi_sifirla() -> void:
	_kaydirma = DikeyKaydirma.new()
	_parmak = -1
	_surukledi = false
	_basta_kart = ""
	_tutmayi_sifirla()
	if kaydirma != null:
		kaydirma.scroll_vertical = 0


func _notification(ne: int) -> void:
	if ne == NOTIFICATION_APPLICATION_FOCUS_OUT or ne == NOTIFICATION_APPLICATION_PAUSED:
		# Bırakma olayı hiç gelmeyebilir: tutma ve sürükleme durumu temizlenir.
		dokunus_iptal()
		if _parmak != -1:
			_kaydirma.birak(0.0, minf(_ekran.x, _ekran.y))
		_parmak = -1
		_surukledi = false
		_basta_kart = ""


func _tutmayi_sifirla() -> void:
	_tutulan = ""
	_kaplama = 0.0
	_kaplama_ad = ""
	_dokunus_ad = ""
	_dokunus_tamam = false
	_yetersiz_t = 0.0
	_parlama_t = 0.0


func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	var yeni := Vector4(sol, ust, sag, alt)
	if yeni == _guvenli:
		return
	_guvenli = yeni
	if sutun != null and _ekran.x > 0.0 and _ekran.y > 0.0:
		yerlesimi_uygula(_ekran)


func kart_butonu(ad: String) -> Button:
	return _kartlar.get(ad)


func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_ekran = ekran
	var yatay: bool = ekran.x >= ekran.y
	_temel_sutun = Yerlesim.pencere(ekran, 1.24 if yatay else 0.94, 0.94 if yatay else 1.38)
	var guvenli := Rect2(_guvenli.x, _guvenli.y, ekran.x - _guvenli.x - _guvenli.z, ekran.y - _guvenli.y - _guvenli.w)
	if guvenli.size.x > 0.0 and guvenli.size.y > 0.0:
		_temel_sutun = _temel_sutun.intersection(guvenli)
	izgara.columns = 3 if yatay else 2
	# Ölçüler yeni boyuta göre ÖNCE uygulanır: eski (geniş) yazı/boşluklarla verilen boyut pencerenin
	# asgari enine takılıp dar ekranda ekranın dışına taşabiliyordu (Ayarlar penceresindeki düzeltmeyle aynı).
	_stil_uygula()
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_anim_t += delta
	if _demo_t >= 0.0:
		_demo_t += delta
		if _demo_t >= DEMO_TOPLAM:
			_demo_t = -1.0
	tutma_ilerle(delta)
	_kartlari_yenile()
	if bakiye_rozet != null:
		bakiye_rozet.queue_redraw()
	_kaydirmayi_isle(delta)


func _kaydirmayi_isle(delta: float) -> void:
	var en_cok: float = maxf(izgara.get_combined_minimum_size().y - kaydirma.size.y, 0.0)
	_kaydirma.en_cok = en_cok
	_kaydirma.ilerle(delta)
	var sinirli: float = clampf(_kaydirma.konum, 0.0, en_cok)
	kaydirma.scroll_vertical = int(sinirli)
	# Lastik payı: kaydırma sınırda kalır, taşan kısım ızgarayı görsel olarak kaydırır (her karede
	# yeniden uygulanır; konteyner yerleşimi sıfırlasa bile bir sonraki karede geri gelir).
	izgara.position.y = -sinirli - DikeyKaydirma.tasma(_kaydirma.konum, en_cok)  # Parmakla aynı yöne.


# Ham dokunuşlar: sürükleme/fiske ile kaydırma, kısa dokunuş/basılı tutma karta gider
# (mouse emülasyonu çift işlemesin diye yalnızca ScreenTouch/ScreenDrag).
func _input(olay: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var kisa: float = minf(_ekran.x, _ekran.y)
	if olay is InputEventScreenTouch:
		var yer: Vector2 = make_input_local(olay).position
		if olay.pressed:
			if _parmak != -1 or not kaydirma.get_global_rect().has_point(yer):
				return
			# Kayan (fiske süren ya da lastik dönen) listeye dokunmak yalnızca onu durdurur:
			# kısa dokunuş sayılmaz, satın alma/takma yanlışlıkla tetiklenmez.
			_durduran = _kaydirma.hareketli()
			_parmak = olay.index
			_surukledi = false
			_son_hiz = 0.0
			_basla_yer = yer
			_basta_kart = "" if _durduran else _kart_bul(yer)
			_kaydirma.basla(yer.y)
			if not _durduran:
				dokunus_basladi(_basta_kart)
		elif olay.index == _parmak:
			_parmak = -1
			var iptal: bool = olay.canceled
			_kaydirma.birak(0.0 if iptal else _son_hiz, kisa)
			if _durduran or iptal or _surukledi:
				dokunus_iptal()
			elif _kart_bul(yer) == _basta_kart:
				dokunus_bitti()
			else:
				dokunus_iptal()
			_basta_kart = ""
			_durduran = false
	elif olay is InputEventScreenDrag and olay.index == _parmak:
		var yer: Vector2 = make_input_local(olay).position
		var kaydi: bool = _kaydirma.hareket(yer.y, kisa)
		if not _surukledi and (kaydi or (yer - _basla_yer).length() >= DikeyKaydirma.ESIK * kisa):
			_surukledi = true
			dokunus_iptal()
		_son_hiz = olay.velocity.y


# Ham dokunuş konumundaki kartın adı ("" = yok).
func _kart_bul(konum: Vector2) -> String:
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		if kart != null and kart.get_global_rect().has_point(konum):
			return ad
	return ""


func _aktif_liste() -> Array[String]:
	match _sekme:
		"tema":
			return Tema.SIRA
		"kalkan":
			return KalkanCizim.SIRA
		"ok":
			return OkCizim.SIRA
		"esya":
			return _esya_idleri()
		_:
			return CekirdekCizim.SIRA


# Eşya kartlarının sırası Esyalar.LISTE ile aynıdır (Mağaza ve oyun içi düğmeler tek kaynaktan).
func _esya_idleri() -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in Esyalar.LISTE:
		sonuc.append(String(tanim["id"]))
	return sonuc


func _aktif_secili() -> String:
	match _sekme:
		"tema":
			return Tema.secili
		"kalkan":
			return Kayit.kalkan_skin
		"ok":
			return Kayit.ok_skin
		"esya":
			return ""  # Eşya kartı "sahip olunan" bir skin değildir; takma/seçme yoktur.
		_:
			return Kayit.skin


func _fiyat(kategori: String, ad: String) -> int:
	match kategori:
		"tema":
			return 0
		"kalkan":
			return KalkanCizim.fiyat(ad)
		"ok":
			return OkCizim.fiyat(ad)
		"esya":
			return int(Esyalar.bul(ad).get("fiyat", 0))
		_:
			return CekirdekCizim.fiyat(ad)


func _ad_anahtari(kategori: String, ad: String) -> String:
	match kategori:
		"tema":
			return "TEMA_" + ad.to_upper()
		"kalkan":
			return KalkanCizim.ceviri_anahtari(ad)
		"ok":
			return OkCizim.ceviri_anahtari(ad)
		"esya":
			return Esyalar.ceviri_ad(ad)
		_:
			return CekirdekCizim.ceviri_anahtari(ad)


func _acik_mi(kategori: String, ad: String) -> bool:
	if kategori == "tema":
		return true
	if kategori == "esya":
		return false  # Eşya her seferinde yeniden alınır (stok birikir).
	return Kayit.skin_acik(kategori, ad)


func _kartlari_kur() -> void:
	for cocuk in izgara.get_children():
		izgara.remove_child(cocuk)
		cocuk.queue_free()
	_kartlar.clear()
	for ad: String in _aktif_liste():
		var kart := Button.new()
		kart.name = "Skin_%s_%s" % [_sekme, ad]
		kart.focus_mode = Control.FOCUS_NONE
		kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kart.text = ""
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kart.size_flags_vertical = Control.SIZE_EXPAND_FILL
		kart.draw.connect(_kart_ciz.bind(ad))
		izgara.add_child(kart)
		_kartlar[ad] = kart


# Bir karta basıldı: ok sesi hemen çalar; kilitli ve bakiye yetiyorsa tutma başlar.
func dokunus_basladi(ad: String) -> void:
	_dokunus_ad = ad
	_dokunus_tamam = false
	if ad == "" or not _kartlar.has(ad):
		_dokunus_ad = ""
		return
	if _sekme == "tema":
		return
	if _sekme == "esya":
		_esya_dokunus_basladi(ad)
		return
	if _sekme == "ok":  # Bakiye yetse de yetmese de okun sesi dinletilir.
		Ses.ok_onizle(ad, OK_ONIZLEME_NOTALARI[_ok_onizleme_indeks])
		_ok_onizleme_indeks = (_ok_onizleme_indeks + 1) % OK_ONIZLEME_NOTALARI.size()
	if _acik_mi(_sekme, ad):
		return
	if _fiyat(_sekme, ad) < 0:  # Görev ödülü satılmaz: tutma başlamaz (PLAN.md §41).
		return
	if Kayit.mavi_ok >= _fiyat(_sekme, ad):
		_tutulan = ad
		_kaplama_ad = ad
		_kaplama = 0.0


# Eşya kartında tutma: stok doluysa ya da bakiye yetmiyorsa başlamaz (PLAN.md §43).
func _esya_dokunus_basladi(ad: String) -> void:
	if Kayit.esya_sayisi(ad) >= Esyalar.AZAMI_STOK:
		return
	var bedel: int = _fiyat("esya", ad)
	if bedel < 0 or Kayit.mavi_ok < bedel:
		return
	_tutulan = ad
	_kaplama_ad = ad
	_kaplama = 0.0


# Kısa dokunuş (tutma dolmadan bırakıldı): açık skin takılır, çekirdek önizlenir.
func dokunus_bitti() -> void:
	var ad: String = _dokunus_ad
	var tamam: bool = _dokunus_tamam
	_dokunus_ad = ""
	_dokunus_tamam = false
	_tutulan = ""  # Kaplama KAPLAMA_GERI sürede geri çekilir.
	if ad == "" or tamam:
		return
	if _sekme == "esya":
		# Eşya kartında kısa dokunuş hiçbir şey yapmaz; yalnızca basılı tutma alır.
		if Kayit.mavi_ok < _fiyat("esya", ad):
			_yetersiz_ad = ad
			_yetersiz_t = YETERSIZ_SURE
		_kartlari_yenile()
		return
	if _sekme == "tema":
		Tema.sec(ad)
		_kartlari_yenile()
		return
	var acik: bool = _acik_mi(_sekme, ad)
	if not acik and _fiyat(_sekme, ad) >= 0 and Kayit.mavi_ok < _fiyat(_sekme, ad):  # Yetersiz bakiye: yalnız kısa dokunuşta uyarı.
		_yetersiz_ad = ad
		_yetersiz_t = YETERSIZ_SURE
	if _sekme == "cekirdek":
		_demo_ad = ad
		_demo_t = 0.0
		if not acik:
			_onizlenen_cekirdek = ad
		Ses.cekirdek_sec(ad)
	if acik:
		_onizlenen_cekirdek = ""
		match _sekme:
			"kalkan":
				Kayit.kalkan_skin_sec(ad)
			"ok":
				Kayit.ok_skin_sec(ad)
			_:
				Kayit.skin_sec(ad)
		_kart_stilleri()
		skin_degisti.emit(ad)
	_kartlari_yenile()


# Sürükleme/iptal: tutma bırakılır, kısa dokunuş sayılmaz.
func dokunus_iptal() -> void:
	_dokunus_ad = ""
	_dokunus_tamam = false
	_tutulan = ""


func tutma_ilerle(delta_ham: float) -> void:
	var delta: float = minf(delta_ham, AZAMI_KARE_SURESI)
	if _yetersiz_t > 0.0:
		_yetersiz_t = maxf(_yetersiz_t - delta, 0.0)
	if _parlama_t > 0.0:
		_parlama_t = maxf(_parlama_t - delta, 0.0)
	if _tutulan != "":
		_kaplama += delta / SATIN_ALMA_TUTMA
		if _kaplama >= 1.0:
			_satin_al(_tutulan)
	elif _kaplama > 0.0:
		_kaplama = maxf(_kaplama - delta / KAPLAMA_GERI, 0.0)


func tutma_orani(ad: String) -> float:
	return clampf(_kaplama, 0.0, 1.0) if ad != "" and ad == _kaplama_ad else 0.0


func _satin_al(ad: String) -> void:
	_tutulan = ""
	_kaplama = 0.0
	_dokunus_tamam = true
	if _sekme == "esya":
		_esya_al(ad)
		return
	if not Kayit.skin_satin_al(_sekme, ad, _fiyat(_sekme, ad)):
		return
	_onizlenen_cekirdek = ""
	_parlama_ad = ad
	_parlama_t = PARLAMA_SURE
	Ses.an_cal("hak")
	_kart_stilleri()
	_kartlari_yenile()
	if bakiye_rozet != null:
		bakiye_rozet.queue_redraw()
	skin_degisti.emit(ad)
	if satin_alma != null:
		satin_alma.goster(_sekme, ad)  # Satın alma gösterisi (PLAN.md §44).


# Eşya alımı: stok +1, bakiye düşer; takma/seçme ve skin değişikliği yoktur (PLAN.md §43).
func _esya_al(ad: String) -> void:
	if not Kayit.esya_al(ad):
		_yetersiz_ad = ad
		_yetersiz_t = YETERSIZ_SURE
		_kartlari_yenile()
		return
	_parlama_ad = ad
	_parlama_t = PARLAMA_SURE
	Ses.an_cal("hak")
	_kartlari_yenile()
	if bakiye_rozet != null:
		bakiye_rozet.queue_redraw()


func _kartlari_yenile() -> void:
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		if kart != null:
			kart.queue_redraw()


# Sekme yazı boyu: hedef oran kadar büyük, ama dört sekme tek satıra sığacak kadar küçük.
# adlar: sekme yazıları (dile göre), en: sekme satırına kalan en, aralik: sekmeler arası boşluk.
static func sekme_yazi_boyu(adlar: Array, en: float, aralik: float, kisa: float) -> int:
	var boy: int = int(clampf(kisa * SEKME_YAZI_ORANI, 13.0, 30.0))
	while boy > SEKME_YAZI_ASGARI:
		var toplam: float = aralik * float(adlar.size() - 1)
		for ad: String in adlar:
			toplam += sekme_en(ad, boy)
		if toplam <= en:
			break
		boy -= 1
	return boy


# Sekme kapsülünün en dar eni: yazı + yan boşluklar + kenar çizgisi (ArayuzStil._kutu ile aynı).
static func sekme_en(ad: String, boy: int) -> float:
	var yazi: float = ArayuzStil.BASLIK_FONTU.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	var kenar: float = maxf(2.0, float(boy) * ArayuzStil.KAPSUL_KENAR)
	return yazi + 2.0 * float(boy) * SEKME_YATAY_PAY + 2.0 * kenar


func _stil_uygula() -> void:
	var boyut: Vector2 = _temel_sutun.size
	if boyut.x <= 0.0 or boyut.y <= 0.0:
		return
	var olcu: float = minf(boyut.x, boyut.y)
	ArayuzStil.pencere_stili(sutun, boyut, PENCERE_YATAY_PAY, 0.036)
	var baslik_boy: int = int(clampf(olcu * 0.064, 20.0, 42.0))
	var dugme_boy: int = int(clampf(olcu * 0.034, 13.0, 24.0))
	ArayuzStil.yazi(baslik, baslik_boy, true)
	ArayuzStil.buton(geri_butonu, dugme_boy)
	baslik.text = tr("MAGAZA")
	geri_butonu.text = tr("GERI")
	var rozet_h: float = clampf(olcu * 0.085, 36.0, 56.0)
	bakiye_rozet.custom_minimum_size = Vector2(rozet_h * 2.15, rozet_h)

	var aralik: int = maxi(int(olcu * 0.02), 8)
	var sekme_adlari := {
		"cekirdek": tr("SEKME_CEKIRDEK"),
		"kalkan": tr("SEKME_KALKAN"),
		"ok": tr("SEKME_OK"),
		"tema": tr("SEKME_TEMA"),
		"esya": tr("ESYALAR_SEKME"),
	}
	var ekran_kisa_sekme: float = Yerlesim.ui_taban(_ekran)
	# Beş sekme tek satıra sığsın: yazı boyu hedeften başlar, sığmazsa küçülür (geri tuşu taşmaz).
	var sekme_alan: float = boyut.x * (1.0 - 2.0 * PENCERE_YATAY_PAY)
	var sekme_yazi_boy: int = sekme_yazi_boyu(sekme_adlari.values(), sekme_alan, float(aralik), ekran_kisa_sekme)
	for kat: String in SEKMELER:
		var sb: Button = _sekme_butonlari[kat]
		ArayuzStil.secenek(sb, sekme_yazi_boy)
		for durum in ["normal", "hover", "pressed", "hover_pressed"]:  # Dört sekme dar ekrana sığsın: kapsül yan boşluğu daraltılır.
			var sekme_kutusu := sb.get_theme_stylebox(durum)
			if sekme_kutusu is StyleBoxFlat:
				sekme_kutusu.content_margin_left = sekme_yazi_boy * SEKME_YATAY_PAY
				sekme_kutusu.content_margin_right = sekme_yazi_boy * SEKME_YATAY_PAY
		sb.custom_minimum_size.y = ekran_kisa_sekme * DOKUNMA_HEDEFI
		sb.text = sekme_adlari[kat]
		sb.set_pressed_no_signal(kat == _sekme)

	var kutu: VBoxContainer = sutun.get_node("Kutu")
	kutu.add_theme_constant_override("separation", aralik)
	sekme_satiri.add_theme_constant_override("separation", aralik)
	izgara.add_theme_constant_override("h_separation", aralik)
	izgara.add_theme_constant_override("v_separation", aralik)

	# Kartların rahat dokunulabilir ve kaydırılabilir yüksekliği.
	var ic_en: float = boyut.x * 0.90
	var sutun_sayisi: int = maxi(izgara.columns, 1)
	var kart_en: float = maxf((ic_en - float(aralik * (sutun_sayisi - 1))) / float(sutun_sayisi), 110.0)
	var ekran_kisa: float = Yerlesim.ui_taban(_ekran)
	var kart_boy: float = clampf(kart_en * KART_ORANI, 118.0, maxf(220.0, ekran_kisa * 0.5))
	kart_boy = maxf(kart_boy, ekran_kisa * DOKUNMA_HEDEFI)
	var geri_en: float = minf((GERI_EN_YATAY if _ekran.x >= _ekran.y else GERI_EN_DIKEY) * ekran_kisa, boyut.x * 0.5)
	geri_butonu.custom_minimum_size = Vector2(geri_en, GERI_BOY * ekran_kisa)
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		kart.custom_minimum_size = Vector2(0.0, kart_boy)
	_kose = maxi(roundi(minf(kart_en, kart_boy) * KART_KOSE_ORANI), 4)

	_kart_stilleri()
	_kartlari_yenile()
	bakiye_rozet.queue_redraw()


func _kart_stilleri() -> void:
	var secili_ad: String = _aktif_secili()
	var kalkan_r: Color = Tema.renk("kalkan")
	var kilavuz_r: Color = Tema.renk("kilavuz")
	var arka: Color = Tema.renk("arka_plan")
	for ad: String in _kartlar:
		var kart: Button = _kartlar[ad]
		ArayuzStil.buton(kart, 18)
		var acik: bool = _acik_mi(_sekme, ad)
		var secili: bool = acik and ad == secili_ad
		var normal := StyleBoxFlat.new()
		if _sekme == "tema":
			normal.bg_color = Tema.renk_temadan(ad, "arka_plan")
			if secili:
				normal.border_color = Tema.renk_temadan(ad, "dugme")
				normal.set_border_width_all(4)
			else:
				normal.border_color = Tema.renk_temadan(ad, "kilavuz")
				normal.set_border_width_all(2)
		elif secili:
			normal.bg_color = arka.lerp(kalkan_r, 0.13)
			normal.border_color = kalkan_r
			normal.set_border_width_all(3)
		elif acik:
			normal.bg_color = arka.lerp(kalkan_r, 0.03)
			normal.border_color = kilavuz_r
			normal.set_border_width_all(2)
		else:
			normal.bg_color = arka.darkened(0.25)
			normal.border_color = Color(kilavuz_r.r, kilavuz_r.g, kilavuz_r.b, 0.72)
			normal.set_border_width_all(2)
		normal.set_corner_radius_all(_kose)
		var basili: StyleBoxFlat = normal.duplicate()
		if _sekme == "tema":
			basili.bg_color = normal.bg_color.lerp(Tema.renk_temadan(ad, "dugme"), 0.16)
		else:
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


# Tema önizlemesinin yerleşimi (saf): tema kartı, o temanın renkleriyle ana menünün minyatürüdür.
# Yerleşim sırası: arka plan ışıması → ızgara → kalkan yayı → kalp → Oyna kapsülü → iki ikincil kapsül.
# Hepsi adın üstünde kalan alana sığar; alan darsa grup orantılı küçülür (ad yazısına hiç değmez).
# boy: kart boyutu, kisa: kartın kısa kenarı, ad_ust: ad yazısının üst kenarı (kart koordinatı).
static func tema_onizleme_yerlesimi(boy: Vector2, kisa: float, ad_ust: float) -> Dictionary:
	var alan := Rect2(
		Vector2(kisa * TEMA_KENAR_ORANI, kisa * TEMA_UST_ORANI),
		Vector2(maxf(boy.x - 2.0 * kisa * TEMA_KENAR_ORANI, kisa * 0.15), 0.0))
	var alan_alt: float = ad_ust - kisa * TEMA_AD_ARALIGI_ORANI
	alan.size.y = maxf(alan_alt - alan.position.y, kisa * 0.15)

	# Grubun doğal boyu: yayın üstünden ikincil kapsül satırının altına kadar (kısa kenar oranı).
	var yay_ust_orani: float = TEMA_ARC_YARICAP_ORANI + TEMA_ARC_KALINLIK_ORANI * 0.5 + TEMA_ARC_KAYMA_ORANI
	var grup_orani: float = yay_ust_orani + TEMA_KALP_ORANI * 0.94 + TEMA_KALP_OYNA_ARALIGI \
		+ TEMA_OYNA_BOY_ORANI + TEMA_ALT_ARALIGI_ORANI + TEMA_IKINCI_BOY_ORANI
	var oran: float = minf(1.0, alan.size.y / maxf(grup_orani * kisa, 0.001))
	var grup_ust: float = alan.position.y + (alan.size.y - grup_orani * kisa * oran) * 0.5
	var merkez_x: float = boy.x * 0.5

	var yay_yaricap: float = kisa * TEMA_ARC_YARICAP_ORANI * oran
	var yay_kalinlik: float = kisa * TEMA_ARC_KALINLIK_ORANI * oran
	var yay_merkez := Vector2(merkez_x, grup_ust + (yay_ust_orani - TEMA_ARC_KAYMA_ORANI) * kisa * oran)
	var kalp_yaricap: float = kisa * TEMA_KALP_ORANI * oran
	var kalp_merkez := yay_merkez + Vector2(0.0, kisa * TEMA_ARC_KAYMA_ORANI * oran)

	var oyna_boy := Vector2(kisa * TEMA_OYNA_EN_ORANI, kisa * TEMA_OYNA_BOY_ORANI) * oran
	var oyna_ust: float = kalp_merkez.y + kalp_yaricap * 0.94 + kisa * TEMA_KALP_OYNA_ARALIGI * oran
	var oyna := Rect2(Vector2(merkez_x - oyna_boy.x * 0.5, oyna_ust), oyna_boy)

	var ikinci_boy := Vector2(kisa * TEMA_IKINCI_EN_ORANI, kisa * TEMA_IKINCI_BOY_ORANI) * oran
	var ikinci_ara: float = kisa * TEMA_IKINCI_ARALIK_ORANI * oran
	var ikinci_ust: float = oyna.end.y + kisa * TEMA_ALT_ARALIGI_ORANI * oran
	var ikinci_en: float = ikinci_boy.x * 2.0 + ikinci_ara
	var ikinci_sol: float = merkez_x - ikinci_en * 0.5
	var ikinci: Array[Rect2] = [
		Rect2(Vector2(ikinci_sol, ikinci_ust), ikinci_boy),
		Rect2(Vector2(ikinci_sol + ikinci_boy.x + ikinci_ara, ikinci_ust), ikinci_boy),
	]

	# Kalbin ve yayın kapladığı kutular (çizim yardımcılarının gerçek sınırları).
	var kalp_kutu := Rect2(kalp_merkez + Vector2(-1.10, -1.06) * kalp_yaricap, Vector2(2.20, 2.00) * kalp_yaricap)
	var yay_kutu := Rect2(Vector2.ZERO, Vector2.ZERO)
	var yay_ilk := true
	var yarim_aci: float = deg_to_rad(TEMA_ARC_ACI) * 0.5
	for i in 9:
		var aci: float = lerpf(-PI * 0.5 - yarim_aci, -PI * 0.5 + yarim_aci, float(i) / 8.0)
		for r in [yay_yaricap - yay_kalinlik * 0.5, yay_yaricap + yay_kalinlik * 0.5]:
			var nokta: Vector2 = yay_merkez + Vector2.from_angle(aci) * r
			if yay_ilk:
				yay_kutu = Rect2(nokta, Vector2.ZERO)
				yay_ilk = false
			else:
				yay_kutu = yay_kutu.expand(nokta)

	return {
		"alan": alan,
		"yay_merkez": yay_merkez,
		"yay_yaricap": yay_yaricap,
		"yay_kalinlik": yay_kalinlik,
		"yay_kutu": yay_kutu,
		"kalp_merkez": kalp_merkez,
		"kalp_yaricap": kalp_yaricap,
		"kalp_kutu": kalp_kutu,
		"oyna": oyna,
		"ikinci": ikinci,
	}


# Tema sekmesi önizlemesi: o temanın renkleriyle ana menünün minyatürü (kartın içinde kalır).
func _tema_kart_ciz(kart: Button, ad: String, boy: Vector2, kisa: float, ad_ust: float) -> void:
	var yer: Dictionary = tema_onizleme_yerlesimi(boy, kisa, ad_ust)
	var alan: Rect2 = yer["alan"]
	var isima: float = Tema.efekt("isima")

	# 1. Arka plan: merkezde "arka_plan_ic", kenarlara doğru "arka_plan" (kart zemini zaten o renk).
	_arka_isimasi_ciz(kart, ad, boy, alan.get_center(), kisa)

	# 2. İnce ızgara (tüm kart).
	var kart_alani := Rect2(Vector2.ZERO, boy)
	var aralik: float = maxf(kisa * TEMA_IZGARA_ARALIK_ORANI, 3.0)
	var kalinlik: float = maxf(1.0, kisa * TEMA_IZGARA_KALINLIK_ORANI)
	var izgara_rengi: Color = Tema.renk_temadan(ad, "izgara")
	var x: float = kart_alani.position.x + aralik
	while x < kart_alani.end.x:
		kart.draw_line(Vector2(x, kart_alani.position.y), Vector2(x, kart_alani.end.y), izgara_rengi, kalinlik, true)
		x += aralik
	var y: float = kart_alani.position.y + aralik
	while y < kart_alani.end.y:
		kart.draw_line(Vector2(kart_alani.position.x, y), Vector2(kart_alani.end.x, y), izgara_rengi, kalinlik, true)
		y += aralik

	# 3. Kalkan yayı (kalbin üstünde, yuvarlak uçlu).
	var yay_merkez: Vector2 = yer["yay_merkez"]
	var yay_yaricap: float = yer["yay_yaricap"]
	var yay_kalinlik: float = yer["yay_kalinlik"]
	var yay_rengi: Color = Tema.renk_temadan(ad, "kalkan")
	var yarim_aci: float = deg_to_rad(TEMA_ARC_ACI) * 0.5
	var yay_bas: float = -PI * 0.5 - yarim_aci
	var yay_son: float = -PI * 0.5 + yarim_aci
	if isima > 0.0:
		Isima.yay(kart, yay_merkez, yay_yaricap, yay_bas, yay_son, 12,
			Color(yay_rengi, 0.35 * isima), yay_kalinlik * 3.0)
	kart.draw_arc(yay_merkez, yay_yaricap, yay_bas, yay_son, 16, yay_rengi, yay_kalinlik, true)
	var uc: float = yay_kalinlik * 0.5
	for aci: float in [yay_bas, yay_son]:
		kart.draw_circle(yay_merkez + Vector2.from_angle(aci) * yay_yaricap, uc, yay_rengi, true, -1.0, true)

	# 4. Kalp (yumuşak ışımayla).
	var kalp_merkez: Vector2 = yer["kalp_merkez"]
	var kalp_yaricap: float = yer["kalp_yaricap"]
	var kalp_rengi: Color = Tema.renk_temadan(ad, "kalp")
	if isima > 0.0:
		Isima.parilti(kart, kalp_merkez, kalp_yaricap * 2.2, Color(kalp_rengi, 0.5 * isima))
	kart.draw_colored_polygon(CekirdekCizim.kalp_noktalari(kalp_merkez, kalp_yaricap), kalp_rengi)

	# 5. Oyna düğmesi (dolu kapsül + üçgen) ve altında iki ikincil kapsül.
	_tema_oyna_ciz(kart, ad, yer["oyna"], kisa, isima)
	for kutu: Rect2 in yer["ikinci"]:
		_tema_ikincil_ciz(kart, ad, kutu)


# Arka plan ışıması: dairesel parıltı kartın içinde kalır (yarıçap en yakın kenara sığar).
func _arka_isimasi_ciz(kart: Button, ad: String, boy: Vector2, merkez: Vector2, kisa: float) -> void:
	var yaricap: float = minf(kisa * TEMA_ISIMA_YARICAP_ORANI,
		minf(minf(merkez.x, boy.x - merkez.x), minf(merkez.y, boy.y - merkez.y)))
	if yaricap <= 0.5:
		return
	Isima.parilti(kart, merkez, yaricap, Tema.renk_temadan(ad, "arka_plan_ic"))


# Minyatürdeki Oyna düğmesi: "oyna" dolgulu kapsül, içinde sağa bakan üçgen ("oyna_yazi").
func _tema_oyna_ciz(kart: Button, ad: String, kutu: Rect2, kisa: float, isima: float) -> void:
	var rengi: Color = Tema.renk_temadan(ad, "oyna")
	var kapsul := StyleBoxFlat.new()
	kapsul.bg_color = rengi
	kapsul.set_corner_radius_all(int(roundi(kutu.size.y * 0.5)))
	if isima > 0.0:
		kapsul.shadow_color = Color(rengi, 0.5 * isima)
		kapsul.shadow_size = int(roundi(kutu.size.y * 0.4))
	kart.draw_style_box(kapsul, kutu)
	var uc: float = kisa * TEMA_OYNA_UCGEN_ORANI
	if uc <= 0.5:
		return
	var merkez := kutu.get_center()
	var ucgen := PackedVector2Array([
		merkez + Vector2(-uc * 0.45, -uc * 0.5),
		merkez + Vector2(-uc * 0.45, uc * 0.5),
		merkez + Vector2(uc * 0.55, 0.0),  # Sağa bakan oynat üçgeni.
	])
	kart.draw_colored_polygon(ucgen, Tema.renk_temadan(ad, "oyna_yazi"))


# Minyatürdeki ikincil düğmeler: "dugme" kenarlı, arka planla karıştırılmış opak dolgu.
func _tema_ikincil_ciz(kart: Button, ad: String, kutu: Rect2) -> void:
	var kenar: Color = Tema.renk_temadan(ad, "dugme")
	var kapsul := StyleBoxFlat.new()
	kapsul.bg_color = Tema.renk_temadan(ad, "arka_plan").lerp(kenar, ArayuzStil.KAPSUL_DOLGU)
	kapsul.border_color = kenar
	kapsul.set_border_width_all(maxi(1, int(roundi(kutu.size.y * 0.09))))
	kapsul.set_corner_radius_all(int(roundi(kutu.size.y * 0.5)))
	kart.draw_style_box(kapsul, kutu)


func _kart_ciz(ad: String) -> void:
	var kart: Button = _kartlar.get(ad)
	if kart == null:
		return
	var boy: Vector2 = kart.size
	if boy.x <= 8.0 or boy.y <= 8.0:
		return
	var kisa: float = minf(boy.x, boy.y)
	var acik: bool = _acik_mi(_sekme, ad)
	var secili: bool = acik and ad == _aktif_secili()
	# Dolu stoklu eşya kartı soluk görünür: tutma başlamaz (PLAN.md §43).
	var soluk: bool = _sekme == "esya" and Kayit.esya_sayisi(ad) >= Esyalar.AZAMI_STOK
	var merkez := Vector2(boy.x * 0.5, boy.y * 0.46)

	# Ad satırı önce ölçülür (yazı gerekirse küçültülür): tema önizlemesi adın üstünde kalan
	# alana yerleşir, böylece elmas ve kapsül ad yazısının üstüne binmez.
	var font: Font = ArayuzStil.BASLIK_FONTU
	var ad_metni: String = tr(_ad_anahtari(_sekme, ad))
	var yazi_boy: int = maxi(int(clampf(kisa * 0.11, 12.0, 22.0)), 11)
	var olcu: Vector2 = font.get_string_size(ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var max_en: float = maxf(boy.x - 16.0, 40.0)
	if olcu.x > max_en and olcu.x > 0.0:
		yazi_boy = maxi(int(float(yazi_boy) * max_en / olcu.x), 10)
		olcu = font.get_string_size(ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var y_yazi: float = boy.y - maxf(kisa * 0.09, 10.0)
	var ad_ust: float = y_yazi - font.get_ascent(yazi_boy)

	# 1. Canlı görsel önizleme.
	match _sekme:
		"tema":
			_tema_kart_ciz(kart, ad, boy, kisa, ad_ust)
		"cekirdek":
			var r: float = clampf(kisa * 0.21, 14.0, 40.0)
			if _demo_t >= 0.0 and ad == _demo_ad:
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
		"esya":
			_esya_kart_ciz(kart, ad, boy, kisa, font, soluk)

	# 2. Alt satırda skin adı.
	var ad_renk: Color
	if _sekme == "tema":
		ad_renk = Tema.renk_temadan(ad, "yazi")
	else:
		ad_renk = Tema.renk("yazi") if acik else Color(Tema.renk("yazi"), 0.6)
	if soluk:
		ad_renk.a *= 0.45
	kart.draw_string(font, Vector2((boy.x - olcu.x) * 0.5, y_yazi), ad_metni,
		HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, ad_renk)

	if _sekme != "tema" and _sekme != "esya":
		var pad: float = maxf(kisa * 0.055, 7.0)
		# 3. Zıt ok etiketi (sol üstte, Ok sekmesinde).
		if _sekme == "ok" and OkCizim.zit_mi(ad):
			var zit_metin: String = tr("ZIT_ETIKET")
			var zit_boy: int = maxi(int(clampf(kisa * 0.075, 10.0, 14.0)), 9)
			kart.draw_string(font, Vector2(pad, pad + font.get_ascent(zit_boy)),
				zit_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, zit_boy, Tema.renk("kalp"))

		# 4. Sağ üst durum: Seçili / Fiyat (Mavi Ok ×N).
		if secili:
			var sec_metin: String = "★ " + tr("SECILI")
			var sec_boy: int = maxi(int(clampf(kisa * 0.08, 10.0, 15.0)), 10)
			var sec_olcu: Vector2 = font.get_string_size(sec_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, sec_boy)
			kart.draw_string(font, Vector2(boy.x - pad - sec_olcu.x, pad + font.get_ascent(sec_boy)),
				sec_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, sec_boy, Tema.renk("kalkan"))
		elif not acik:
			var bedel: int = _fiyat(_sekme, ad)
			if bedel < 0:
				# Görev/başarım ödülü: fiyat ve "basılı tut" yerine nasıl açıldığı yazar (PLAN.md §41).
				var k_boy: int = maxi(int(clampf(kisa * 0.06, 9.0, 13.0)), 8)
				var k_metin: String = tr("SKIN_GOREV_KILIDI_" + ad.to_upper())
				var k_sinir: float = maxf(boy.x - pad * 2.0, 1.0)
				var k_olcu: Vector2 = font.get_string_size(k_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, k_boy)
				if k_olcu.x > k_sinir and k_olcu.x > 0.0:
					k_boy = maxi(int(float(k_boy) * k_sinir / k_olcu.x), 8)
					k_olcu = font.get_string_size(k_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, k_boy)
				var k_renk: Color = Tema.renk("vurgu")
				k_renk.a = 0.92
				kart.draw_string(font, Vector2(boy.x - pad - k_olcu.x, pad + font.get_ascent(k_boy)),
					k_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, k_boy, k_renk)
			else:
				var yetiyor: bool = Kayit.mavi_ok >= bedel
				var f_boy: int = maxi(int(clampf(kisa * 0.088, 11.0, 16.0)), 10)
				var f_metin: String = "×%d" % bedel
				var f_olcu: Vector2 = font.get_string_size(f_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy)
				var ikon_b: float = float(f_boy) * 1.25
				var ara: float = 4.0
				var sag_x: float = boy.x - pad - f_olcu.x
				if _yetersiz_t > 0.0 and ad == _yetersiz_ad:  # Bakiye yetmiyor: kısa titreme.
					sag_x += sin((1.0 - _yetersiz_t / YETERSIZ_SURE) * TAU * YETERSIZ_DEVIR) * boy.x * YETERSIZ_SALLANTI
				var cy: float = pad + maxf(ikon_b * 0.5, font.get_ascent(f_boy) * 0.55)
				var alfa: float = 1.0 if yetiyor else 0.45
				MaviOkCizim.ikon_ciz(kart, Vector2(sag_x - ara - ikon_b * 0.5, cy), ikon_b, _anim_t, alfa)
				var f_renk: Color = Tema.renk("mavi_ok_cekirdek")
				f_renk.a = alfa
				kart.draw_string(font, Vector2(sag_x, cy + font.get_ascent(f_boy) * 0.36),
					f_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy, f_renk)
				var ip_boy: int = maxi(int(kisa * IPUCU_BOY), 9)
				var ip_metin: String = tr("BASILI_TUT_AL")
				var ip_olcu: Vector2 = font.get_string_size(ip_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, ip_boy)
				var ip_renk: Color = Tema.renk("mavi_ok_cekirdek")
				ip_renk.a = alfa * 0.75
				kart.draw_string(font, Vector2(boy.x - pad - ip_olcu.x, cy + ikon_b * 0.5 + pad * 0.6 + font.get_ascent(ip_boy)),
					ip_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, ip_boy, ip_renk)

	_kart_kaplama_ciz(kart, ad, boy, kisa)


# Eşya kartı (PLAN.md §43): sağ üstte fiyat (sayı + mavi ok) ve stok ("x2", 0 ise gizli), ortada
# kodla çizilmiş ikon, altında TEK satır açıklama. Autowrap yoktur: açıklama sığmazsa yazı küçülür,
# yine sığmazsa "…" ile kırpılır; böylece kartın yüksekliği metinden bağımsız kalır (UI KURALI 4).
func _esya_kart_ciz(kart: Button, ad: String, boy: Vector2, kisa: float, font: Font, soluk: bool) -> void:
	var tanim := Esyalar.bul(ad)
	if tanim.is_empty():
		return
	var pad: float = maxf(kisa * 0.055, 7.0)
	var alfa: float = 0.45 if soluk else 1.0
	var bedel: int = int(tanim.get("fiyat", 0))
	# Fiyat: skin kartlarının fiyat çizimiyle aynı (sayı + mavi ok).
	var f_boy: int = maxi(int(clampf(kisa * 0.088, 11.0, 16.0)), 10)
	var f_metin: String = "×%d" % bedel
	var f_olcu: Vector2 = font.get_string_size(f_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy)
	var ikon_b: float = float(f_boy) * 1.25
	var ara: float = 4.0
	var sag_x: float = boy.x - pad - f_olcu.x
	var cy: float = pad + maxf(ikon_b * 0.5, font.get_ascent(f_boy) * 0.55)
	var f_alfa: float = (1.0 if Kayit.mavi_ok >= bedel else 0.45) * alfa
	MaviOkCizim.ikon_ciz(kart, Vector2(sag_x - ara - ikon_b * 0.5, cy), ikon_b, _anim_t, f_alfa)
	var f_renk: Color = Tema.renk("mavi_ok_cekirdek")
	f_renk.a = f_alfa
	kart.draw_string(font, Vector2(sag_x, cy + font.get_ascent(f_boy) * 0.36), f_metin,
		HORIZONTAL_ALIGNMENT_LEFT, -1, f_boy, f_renk)
	# Stok: sağ üstte, fiyatın altında ("x2"); 0 ise gösterilmez.
	var stok: int = Kayit.esya_sayisi(ad)
	if stok > 0:
		var s_boy: int = maxi(int(clampf(kisa * 0.075, 10.0, 14.0)), 9)
		var s_metin: String = tr("ESYA_STOK") % stok
		var s_olcu: Vector2 = font.get_string_size(s_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, s_boy)
		var s_renk: Color = Tema.renk("vurgu")
		s_renk.a = 0.95 * alfa
		kart.draw_string(font, Vector2(boy.x - pad - s_olcu.x,
			cy + ikon_b * 0.5 + pad * 0.7 + font.get_ascent(s_boy)),
			s_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, s_boy, s_renk)
	# İkon (kodla çizilir; skin çizimlerinin kendi kimlik renkleri korunur).
	var ikon_boy: float = clampf(kisa * 0.38, 22.0, 64.0)
	var ikon_renk: Color = Tema.renk("kalkan")
	ikon_renk.a = alfa
	IkonCizim.ciz(kart, String(tanim["ikon"]), Vector2(boy.x * 0.5, boy.y * 0.34), ikon_boy, ikon_renk)
	# Tek satır açıklama: önce yazı küçülür, sonra gerekirse kırpılır.
	var ac_metin: String = tr(Esyalar.ceviri_aciklama(ad))
	var ac_boy: int = maxi(int(clampf(kisa * 0.062, 9.0, 12.0)), 9)
	var ac_en: float = maxf(boy.x - pad * 2.0, 24.0)
	while ac_boy > 8 and font.get_string_size(ac_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, ac_boy).x > ac_en:
		ac_boy -= 1
	var ac_renk: Color = Tema.renk("yazi")
	ac_renk.a = 0.82 * alfa
	kart.draw_string(font, Vector2(pad, boy.y * 0.60 + font.get_ascent(ac_boy)),
		kirp_metin(font, ac_metin, ac_boy, ac_en), HORIZONTAL_ALIGNMENT_CENTER, ac_en, ac_boy, ac_renk)


# Metni azami ene sığacak biçimde "…" ile kısaltır (autowrap/label gerekmez).
static func kirp_metin(font: Font, metin: String, boy: int, azami_en: float) -> String:
	if font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x <= azami_en:
		return metin
	var kirpik := "…"
	var sonuc := ""
	for i in metin.length():
		var deneme: String = sonuc + metin[i]
		if font.get_string_size(deneme + kirpik, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > azami_en:
			break
		sonuc = deneme
	return sonuc + kirpik


# Basılı tutma dolumu (soldan sağa), yetersiz bakiye yanıp sönmesi ve satın alma parlaması.
func _kart_kaplama_ciz(kart: Button, ad: String, boy: Vector2, kisa: float) -> void:
	var pay: float = kisa * KAPLAMA_IC_PAY
	var alan := Rect2(Vector2(pay, pay), boy - Vector2(pay, pay) * 2.0)
	var oran: float = tutma_orani(ad)
	if oran > 0.0:
		var mavi: Color = Tema.renk("mavi_ok")
		var kutu := StyleBoxFlat.new()
		kutu.bg_color = Color(mavi.r, mavi.g, mavi.b, KAPLAMA_ALFA)
		kutu.corner_radius_top_left = _kose
		kutu.corner_radius_bottom_left = _kose
		if oran >= 0.98:
			kutu.set_corner_radius_all(_kose)
		var en: float = alan.size.x * oran
		kart.draw_style_box(kutu, Rect2(alan.position, Vector2(en, alan.size.y)))
		var kenar: Color = mavi.lerp(Tema.renk("yazi"), 0.6)
		kenar.a = KAPLAMA_KENAR_ALFA
		var x: float = alan.position.x + en
		kart.draw_line(Vector2(x, alan.position.y + _kose * 0.5), Vector2(x, alan.end.y - _kose * 0.5),
			kenar, maxf(kisa * KAPLAMA_KENAR_KALINLIK, 2.0))
	if _yetersiz_t > 0.0 and ad == _yetersiz_ad:
		var kirmizi: Color = Tema.renk("kalp")
		kirmizi.a = YETERSIZ_ALFA * (_yetersiz_t / YETERSIZ_SURE)
		var yan := StyleBoxFlat.new()
		yan.bg_color = kirmizi
		yan.set_corner_radius_all(_kose)
		kart.draw_style_box(yan, alan)
	if _parlama_t > 0.0 and ad == _parlama_ad:
		var beyaz: Color = Tema.renk("yazi")
		beyaz.a = PARLAMA_ALFA * (_parlama_t / PARLAMA_SURE)
		var par := StyleBoxFlat.new()
		par.bg_color = beyaz
		par.set_corner_radius_all(_kose)
		kart.draw_style_box(par, alan)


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
			var ana: Color = Tema.renk("kalp").lerp(Tema.renk("yazi"), p * 0.35)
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
		kart.draw_arc(merkez, halka_r, 0.0, TAU, 32, Color(Tema.renk("yazi"), (1.0 - fp) * 0.85), 2.5, true)
		CekirdekCizim.ciz(kart, ad, merkez, r, _anim_t, 2, (1.0 - fp) * 0.65, 1.0 + 0.15 * (1.0 - fp))

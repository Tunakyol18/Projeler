extends Control

# Bölümler (PLAN.md §20): iki görünüm.
#   Dizi: saldırılar zorluk sırasıyla yatay dizilir; odaktaki ortada büyük ve çerçeveli, altında adı;
#   komşular yanlarda küçük ve soluk. Bir kaydırma (ya da ok tuşu, ya da yan karta dokunuş) bir kart
#   ilerletir. Görülmemiş saldırı kilitli; sonda "Pek yakında" kartları.
#   Sayfa: odaktaki saldırının resmi, adı ve 4 hız kademesi; görülmemiş kademe kilitli.
# Kaydırma/dokunmayı ekran kendi _input'unda yakalar (butonlar dokunuşu yutmasın; oyunun kaydırma
# algılayıcısı bu ekranda yalnızca ok tuşlarını iletir). Ölçüler kısa kenar S'ye göre.

signal bolum_secildi(ad: String, kademe: int)
signal ana_menu_istendi

const YAKINDA := "YAKINDA"
const YAKINDA_SAYISI := 3
const KADEME_SAYISI := 4
# Dizi
const BUYUK := 0.44            # Odaktaki kartın kenarı.
const KUCUK := 0.2             # Komşu kartın kenarı.
const ARALIK := 0.46           # Komşu kartın merkeze uzaklığı.
const YAN_ALFA := 0.35
const KART_Y := 0.5            # Kart merkezinin yüksekliği, ekran boyunun oranı.
const KAYMA_SURESI := 0.22
const KAYDIRMA_ESIGI := 0.06   # Parmağın sürükleme sayılması için gereken yatay yol.
const LASTIK := 0.35           # Uçtan taşan kaymanın uygulanan oranı.
const FISKE_ESIGI := 1.2       # S/sn; bunun altı yavaş bırakış.
const FISKE_KART_HIZI := 1.2   # S/sn başına bir kart.
const FISKE_EN_COK := 4
const COKLU_KAYMA_EK := 0.07   # Her ek kart için oturma süresine eklenen sn.
const AD_YAZI := 0.055
const IPUCU_YAZI := 0.03
const AD_ARASI := 0.035        # Kartın alt kenarı ile ad arası.
const GORSEL_PAY := 0.86       # Resmin çerçeve içindeki payı.
# Sayfa
const SAYFA_GORSEL := 0.34
const SAYFA_Y := 0.38          # Resmin merkezi, ekran boyunun oranı (uzun dikey ekranlar).
const SAYFA_Y_KISA := 0.32     # Yatay ve kareye yakın ekranlarda sağ alt butonlarla çakışmaması için.
const DUGME := Vector2(0.13, 0.11)
const DUGME_ARASI := 0.03
const KILIT := 0.035           # Kademe butonundaki kilidin boyu.
# Ortak
const KENAR := 0.045
const UST_DUGME_YAZI := 0.04
const KOSE_DUGME_EN_DIKEY := 0.34
const KOSE_DUGME_EN_YATAY := 0.26
const KOSE_DUGME_BOY := 0.072
const KOSE_ARA := 0.02
const BASLIK_YAZI := 0.055
const KOSE := 0.04
const KILITLI_DUGME_ALFA := 0.4

@onready var sutun: PanelContainer = $Sutun

var ana_menu_butonu := Button.new()
var geri_butonu := Button.new()
var odak := 0
var sayfa_acik := false
var sayfa_adi := ""

var _baslik := Label.new()
var _cerceve := Control.new()      # Çerçeveler bu katmanda çizilir (resimlerin altında).
var _kartlar: Array = []           # SaldiriGorseli, kart_adlari() sırasıyla.
var _ad := Label.new()
var _ipucu := Label.new()
var _sayfa_gorseli := SaldiriGorseli.new()
var _kademeler: Array = []         # Button × KADEME_SAYISI
var _kilitler: Array = []          # KilitSimgesi × KADEME_SAYISI
var _kayma := 0.0                  # Görünen odak (kayarken ondalık).
var _kayma_tween: Tween
var _ekran := Vector2(1280, 800)
var _guvenli_sol: float = 0.0
var _guvenli_ust: float = 0.0
var _guvenli_sag: float = 0.0
var _guvenli_alt: float = 0.0
var _dokunus_bas := Vector2.ZERO
var _dokunus_var := false
var _dokunus_index := -1
var _kaydirildi := false
var _bas_kayma := 0.0
var _son_hiz := 0.0


static func kart_adlari() -> Array:
	var adlar: Array = Saldirilar.SIRA.duplicate()
	for i in YAKINDA_SAYISI:
		adlar.append(YAKINDA)
	return adlar


static func odak_sinirla(i: int, kart_sayisi: int) -> int:
	return clampi(i, 0, kart_sayisi - 1)


static func lastikli_kayma(ham: float, kart_sayisi: int) -> float:
	var son := float(kart_sayisi - 1)
	if ham < 0.0:
		return ham * LASTIK
	if ham > son:
		return son + (ham - son) * LASTIK
	return ham


# parmak_hizi: S/sn cinsinden işaretli yatay hız (sağa +). Parmak sola = sonraki kart.
static func birakma_hedefi(kayma: float, parmak_hizi: float, kart_sayisi: int) -> int:
	var mutlak := absf(parmak_hizi)
	if mutlak < FISKE_ESIGI:
		return odak_sinirla(roundi(kayma), kart_sayisi)
	var yon := -1 if parmak_hizi > 0.0 else 1
	var ek := clampi(int(mutlak / FISKE_KART_HIZI), 1, FISKE_EN_COK)
	var taban := floori(kayma) if yon > 0 else ceili(kayma)
	return odak_sinirla(taban + yon * ek, kart_sayisi)


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cerceve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cerceve.draw.connect(_cerceveleri_ciz)
	add_child(_cerceve)
	for ad in kart_adlari():
		var kart := SaldiriGorseli.new()
		kart.ad = ad
		kart.yakinda = ad == YAKINDA
		add_child(kart)
		_kartlar.append(kart)
	add_child(_sayfa_gorseli)
	for etiket in [_baslik, _ad, _ipucu]:
		etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
		etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(etiket)
	for k in KADEME_SAYISI:
		var dugme := Button.new()
		dugme.focus_mode = Control.FOCUS_NONE
		dugme.text = str(k + 1)
		dugme.pressed.connect(func(): bolum_secildi.emit(sayfa_adi, k))
		var kilit := KilitSimgesi.new()
		dugme.add_child(kilit)
		add_child(dugme)
		_kademeler.append(dugme)
		_kilitler.append(kilit)
	for dugme in [ana_menu_butonu, geri_butonu]:
		dugme.focus_mode = Control.FOCUS_NONE
		add_child(dugme)
	ana_menu_butonu.pressed.connect(ana_menu_istendi.emit)
	geri_butonu.pressed.connect(geri)


# odak_ad verilirse o saldırının sayfası açılır; yoksa dizi son odakta.
func goster(odak_ad := "") -> void:
	if odak_ad != "":
		var i := kart_adlari().find(odak_ad)
		if i >= 0:
			odak_ayarla(i)
	sayfa_acik = false
	if odak_ad != "":
		_sayfayi_ac(odak_ad)
	yerlesimi_uygula(get_viewport_rect().size)
	visible = true
	ArayuzStil.sutun_kaydir(sutun, Vector2.ZERO, false)


func gizle() -> void:
	visible = false
	_suruklemeyi_iptal_et()


# Odağı canlandırmasız kurar.
func odak_ayarla(i: int) -> void:
	if _kayma_tween:
		_kayma_tween.kill()
	odak = odak_sinirla(i, _kartlar.size())
	_kayma = odak
	_diziyi_yerlestir()


# adim kadar kart ilerler (+ sağa / sonraki, − sola / önceki); sayfa açıkken bir şey yapmaz.
func kaydir(adim: int) -> void:
	if sayfa_acik:
		return
	var yeni := odak_sinirla(odak + adim, _kartlar.size())
	if yeni == odak:
		return
	_oturt(yeni, KAYMA_SURESI)


func _oturt(hedef: int, sure: float) -> void:
	odak = hedef
	if _kayma_tween:
		_kayma_tween.kill()
	if not is_inside_tree():
		_kayma = odak
		return
	_kayma_tween = create_tween()
	_kayma_tween.tween_method(_kaymayi_ayarla, _kayma, float(odak), sure) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


# Yalnızca parmak dizideyken oturtur; ok tuşuyla başlamış bir kayma kendi hedefine gider.
func _suruklemeyi_iptal_et() -> void:
	var parmak_vardi := _dokunus_var
	_dokunus_var = false
	_dokunus_index = -1
	_kaydirildi = false
	_son_hiz = 0.0
	if parmak_vardi and not _kartlar.is_empty() and not is_equal_approx(_kayma, float(odak)):
		odak_ayarla(roundi(_kayma))


# Ekrandaki bir noktaya dokunuş: odaktaki açık karta → sayfası; yandaki karta → ona kayar.
func dokun(konum: Vector2) -> void:
	if sayfa_acik:
		return
	for i in _kartlar.size():
		var kart: Control = _kartlar[i]
		if not kart.visible or not kart.get_rect().has_point(konum):
			continue
		if i != odak:
			kaydir(i - odak)
		elif _acik_mi(kart_adlari()[i]):
			_sayfayi_ac(kart_adlari()[i])
		return


# Telefon geri tuşu / Geri butonu: sayfa açıksa diziye döner ve true; dizideyse false.
func geri() -> bool:
	if not sayfa_acik:
		return false
	sayfa_acik = false
	_gorunumu_guncelle()
	return true


func kademe_butonu(kademe: int) -> Button:
	return _kademeler[kademe] if kademe >= 0 and kademe < _kademeler.size() else null


# Görünen merkezi (kayarken yerinde olmayabilir).
func kart_merkezi(i: int) -> Vector2:
	var kart: Control = _kartlar[i]
	return kart.position + kart.size / 2.0


func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	if is_equal_approx(sol, _guvenli_sol) and is_equal_approx(ust, _guvenli_ust) \
			and is_equal_approx(sag, _guvenli_sag) and is_equal_approx(alt, _guvenli_alt):
		return
	_guvenli_sol = sol
	_guvenli_ust = ust
	_guvenli_sag = sag
	_guvenli_alt = alt
	if _ekran.x > 0.0 and _ekran.y > 0.0:
		yerlesimi_uygula(_ekran)


func yerlesimi_uygula(ekran: Vector2) -> void:
	_ekran = ekran
	_suruklemeyi_iptal_et()
	sutun.position = Vector2.ZERO
	sutun.size = ekran
	ArayuzStil.sayfa_stili(sutun, ekran, 1.0)
	var s := minf(ekran.x, ekran.y)
	var b := Yerlesim.ui_taban(ekran)
	var telefon: bool = maxf(ekran.x, ekran.y) / maxf(s, 1.0) > Yerlesim.TELEFON_ORANI
	var kenar: float = KENAR * s
	var sag_pay: float = kenar + _guvenli_sag
	var alt_pay: float = kenar + (Yerlesim.TELEFON_ALT * s if telefon else 0.0) + _guvenli_alt
	var ust_pay: float = kenar + (Yerlesim.TELEFON_UST * s if telefon else 0.0) + _guvenli_ust
	var ust_boy := int(clampf(b * UST_DUGME_YAZI, 16.0, 34.0))
	ArayuzStil.buton(ana_menu_butonu, ust_boy)
	ArayuzStil.buton(geri_butonu, ust_boy)
	ana_menu_butonu.text = tr("ANA_MENU")
	geri_butonu.text = tr("GERI")
	var dugme_en: float = minf((KOSE_DUGME_EN_YATAY if ekran.x >= ekran.y else KOSE_DUGME_EN_DIKEY) * b, ekran.x * Yerlesim.EN_SINIRI)
	var dugme_boy_y: float = KOSE_DUGME_BOY * b
	var ara: float = KOSE_ARA * b
	var min_en: float = dugme_en
	var min_boy: float = dugme_boy_y
	for dugme: Button in [ana_menu_butonu, geri_butonu]:
		dugme.custom_minimum_size = Vector2.ZERO
		var dogal: Vector2 = dugme.get_minimum_size()
		min_en = maxf(min_en, dogal.x)
		min_boy = maxf(min_boy, dogal.y)
	var kose_boyut := Vector2(min_en, min_boy)
	for dugme: Button in [ana_menu_butonu, geri_butonu]:
		dugme.size = kose_boyut
	ana_menu_butonu.position = Vector2(ekran.x - sag_pay - kose_boyut.x, ekran.y - alt_pay - kose_boyut.y)
	geri_butonu.position = Vector2(ana_menu_butonu.position.x, ana_menu_butonu.position.y - ara - kose_boyut.y)
	ArayuzStil.yazi(_baslik, int(BASLIK_YAZI * b), true)
	_baslik.text = tr("BOLUMLER")
	_baslik.size = Vector2(ekran.x, kose_boyut.y)
	_baslik.position = Vector2(0.0, ust_pay)
	ArayuzStil.yazi(_ad, int(AD_YAZI * b), true)
	ArayuzStil.yazi(_ipucu, maxi(int(IPUCU_YAZI * b), 10))
	_ipucu.modulate.a = 0.7
	var dugme_boy := DUGME * b
	var satir_en := KADEME_SAYISI * dugme_boy.x + (KADEME_SAYISI - 1) * DUGME_ARASI * b
	var satir_sinir: float = ekran.x * Yerlesim.EN_SINIRI
	if satir_en > satir_sinir:  # Dört kademe butonu dar ekrana sığsın.
		var olcek: float = satir_sinir / satir_en
		dugme_boy *= olcek
		satir_en = satir_sinir
	var sayfa_merkez := Vector2(ekran.x / 2.0, ekran.y * _sayfa_y(ekran, b))
	var dugme_y := sayfa_merkez.y + SAYFA_GORSEL * b / 2.0 + AD_ARASI * b * 2.0 + AD_YAZI * b * 1.4
	for k in KADEME_SAYISI:
		var dugme: Button = _kademeler[k]
		ArayuzStil.buton(dugme, int(clampf(b * 0.05, 18.0, 38.0)))
		dugme.custom_minimum_size = dugme_boy
		dugme.size = dugme_boy
		dugme.position = Vector2(ekran.x / 2.0 - satir_en / 2.0 + k * (dugme_boy.x + DUGME_ARASI * b), dugme_y)
		var kilit: Control = _kilitler[k]
		kilit.size = Vector2.ONE * KILIT * b
		kilit.position = Vector2(dugme_boy.x - kilit.size.x * 1.3, kilit.size.x * 0.3)
	_sayfa_gorseli.size = Vector2.ONE * SAYFA_GORSEL * b * GORSEL_PAY
	_sayfa_gorseli.position = sayfa_merkez - _sayfa_gorseli.size / 2.0
	_gorunumu_guncelle()


# --- İç işler ---

func _acik_mi(ad: String) -> bool:
	return ad != YAKINDA and Kayit.saldiri_acik(ad)


func _sayfayi_ac(ad: String) -> void:
	sayfa_acik = true
	sayfa_adi = ad
	_gorunumu_guncelle()


func _kaymayi_ayarla(deger: float) -> void:
	_kayma = deger
	_diziyi_yerlestir()


func _gorunumu_guncelle() -> void:
	geri_butonu.visible = sayfa_acik
	_baslik.visible = not sayfa_acik
	_sayfa_gorseli.visible = sayfa_acik
	for dugme in _kademeler:
		dugme.visible = sayfa_acik
	_diziyi_yerlestir()  # Sayfa açıkken kartları gizler.
	if sayfa_acik:
		_sayfayi_yerlestir()
	_cerceve.size = _ekran
	_cerceve.queue_redraw()


func _diziyi_yerlestir() -> void:
	if sayfa_acik:
		for kart in _kartlar:
			kart.visible = false
		return
	var s := Yerlesim.ui_taban(_ekran)
	var merkez := Vector2(_ekran.x / 2.0, _ekran.y * KART_Y)
	var adlar := kart_adlari()
	for i in _kartlar.size():
		var kart: SaldiriGorseli = _kartlar[i]
		var uzaklik := absf(i - _kayma)
		var yakin := minf(uzaklik, 1.0)
		var alfa := lerpf(1.0, YAN_ALFA, yakin) * clampf(2.0 - uzaklik, 0.0, 1.0)
		kart.visible = alfa > 0.01
		if not kart.visible:
			continue
		var kenar := lerpf(BUYUK, KUCUK, yakin) * s * GORSEL_PAY
		kart.size = Vector2.ONE * kenar
		kart.position = merkez + Vector2((i - _kayma) * ARALIK * s, 0.0) - kart.size / 2.0
		kart.modulate.a = alfa
		kart.kilitli = adlar[i] != YAKINDA and not Kayit.saldiri_acik(adlar[i])
		kart.queue_redraw()
	# Ad ve ipucu: en yakın kartın; kayarken solar.
	var en_yakin := clampi(roundi(_kayma), 0, adlar.size() - 1)
	var ad: String = adlar[en_yakin]
	_ad.text = tr(YAKINDA) if ad == YAKINDA else tr("SALDIRI_" + ad)
	_ipucu.text = tr("KILITLI_IPUCU") if ad != YAKINDA and not Kayit.saldiri_acik(ad) else ""
	var gorunurluk := clampf(1.0 - 2.0 * absf(_kayma - en_yakin), 0.0, 1.0)
	var ad_y := merkez.y + BUYUK * s / 2.0 + AD_ARASI * s
	_yaziyi_yerlestir(_ad, ad_y, gorunurluk)
	_yaziyi_yerlestir(_ipucu, ad_y + _ad.size.y, gorunurluk * 0.7)
	_cerceve.queue_redraw()


func _sayfa_y(ekran: Vector2, s: float) -> float:
	return SAYFA_Y_KISA if ekran.y <= s * 1.25 else SAYFA_Y


func _sayfayi_yerlestir() -> void:
	var s := Yerlesim.ui_taban(_ekran)
	_sayfa_gorseli.ad = sayfa_adi
	_sayfa_gorseli.kilitli = false
	_sayfa_gorseli.queue_redraw()
	_ad.text = tr("SALDIRI_" + sayfa_adi)
	var ad_y := _ekran.y * _sayfa_y(_ekran, s) + SAYFA_GORSEL * s / 2.0 + AD_ARASI * s
	_yaziyi_yerlestir(_ad, ad_y, 1.0)
	var kilitli_var := false
	for k in KADEME_SAYISI:
		var acik := Kayit.kademe_acik(sayfa_adi, k + 1)
		var dugme: Button = _kademeler[k]
		dugme.disabled = not acik
		dugme.modulate.a = 1.0 if acik else KILITLI_DUGME_ALFA
		_kilitler[k].visible = not acik
		kilitli_var = kilitli_var or not acik
	_ipucu.text = tr("KADEME_IPUCU") if kilitli_var else ""
	var dugme_alti: float = _kademeler[0].position.y + _kademeler[0].size.y + AD_ARASI * s
	_yaziyi_yerlestir(_ipucu, dugme_alti, 0.7)
	# İpucu sağ alt butonların dikey bandına giriyorsa buton sütununun solunda tut.
	if _ipucu.visible and dugme_alti + _ipucu.size.y > geri_butonu.position.y - KENAR * s * 0.4:
		var kenar: float = KENAR * s
		var sol_sinir: float = kenar + _guvenli_sol
		var sag_sinir: float = geri_butonu.position.x - kenar * 0.6
		var kalan_en: float = sag_sinir - sol_sinir
		if kalan_en > 0.0:
			_ipucu.size = Vector2(minf(_ipucu.size.x, kalan_en), 0.0)
			_ipucu.position = Vector2(sol_sinir + (kalan_en - _ipucu.size.x) * 0.5, dugme_alti)


# Ekran eninde ortalı, en fazla kısa kenar kadar geniş yazı.
func _yaziyi_yerlestir(etiket: Label, y: float, alfa: float) -> void:
	var en := minf(_ekran.x * Yerlesim.EN_SINIRI, Yerlesim.ui_taban(_ekran) * 1.1)
	etiket.size = Vector2(en, 0.0)
	etiket.position = Vector2((_ekran.x - en) / 2.0, y)
	etiket.modulate.a = alfa
	etiket.visible = etiket.text != ""


# Odaktaki kartın (sayfada resmin) çerçevesi; kayarken kart ortadan uzaklaştıkça söner.
func _cerceveleri_ciz() -> void:
	var s := Yerlesim.ui_taban(_ekran)
	if sayfa_acik:
		_cerceve_ciz(_sayfa_gorseli.position + _sayfa_gorseli.size / 2.0, SAYFA_GORSEL * s, 1.0, s)
		return
	for i in _kartlar.size():
		var kart: Control = _kartlar[i]
		var yakinlik := 1.0 - minf(absf(i - _kayma), 1.0)
		if kart.visible and yakinlik > 0.0:
			_cerceve_ciz(kart.position + kart.size / 2.0, kart.size.x / GORSEL_PAY, yakinlik, s)


func _cerceve_ciz(merkez: Vector2, kenar: float, alfa: float, s: float) -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("kilavuz")
	kutu.bg_color.a = SkorKutusu.DOLGU_ALFA * alfa
	kutu.border_color = Tema.renk("kalkan")
	kutu.border_color.a = SkorKutusu.CERCEVE_ALFA * alfa
	kutu.set_border_width_all(maxi(roundi(s * 0.004), 1))
	kutu.set_corner_radius_all(int(KOSE * s))
	kutu.anti_aliasing = true
	_cerceve.draw_style_box(kutu, Rect2(merkez - Vector2.ONE * kenar / 2.0, Vector2.ONE * kenar))


func _buton_icinde_mi(konum: Vector2) -> bool:
	for dugme: Button in [ana_menu_butonu, geri_butonu]:
		if dugme.visible and dugme.get_rect().has_point(konum):
			return true
	return false


# Dizide parmakla sürükleme (parmağı birebir takip eder), fiske ve dokunma (PLAN.md §24).
func _input(olay: InputEvent) -> void:
	if not is_visible_in_tree() or sayfa_acik:
		return
	var s := minf(_ekran.x, _ekran.y)
	if olay is InputEventScreenTouch:
		var konum: Vector2 = make_input_local(olay).position
		if olay.pressed:
			if _buton_icinde_mi(konum):
				return
			if not _dokunus_var:
				_dokunus_var = true
				_dokunus_index = olay.index
				_kaydirildi = false
				_dokunus_bas = konum
				_bas_kayma = _kayma
				_son_hiz = 0.0
				if _kayma_tween:
					_kayma_tween.kill()
		elif _dokunus_var and olay.index == _dokunus_index:
			_dokunus_var = false
			_dokunus_index = -1
			if not _kaydirildi and konum.distance_to(_dokunus_bas) < KAYDIRMA_ESIGI * s:
				dokun(konum)
				# Hareket halindeki diziye dokunulduysa arada asılı kalmasın: sayfa açıldıysa dizi
				# görünmezken anında, açılmadıysa kayarak en yakın karta oturur.
				if sayfa_acik:
					if not is_equal_approx(_kayma, float(odak)):
						odak_ayarla(odak)
				elif not is_equal_approx(_kayma, float(odak)) \
						and (_kayma_tween == null or not _kayma_tween.is_running()):
					_oturt(birakma_hedefi(_kayma, 0.0, _kartlar.size()), KAYMA_SURESI)
			else:
				var hedef := birakma_hedefi(_kayma, _son_hiz / maxf(s, 1.0), _kartlar.size())
				var sure := KAYMA_SURESI + COKLU_KAYMA_EK * maxi(absi(hedef - roundi(_bas_kayma)) - 1, 0)
				_oturt(hedef, sure)
	elif olay is InputEventScreenDrag and _dokunus_var and olay.index == _dokunus_index:
		var konum: Vector2 = make_input_local(olay).position
		var fark: float = konum.x - _dokunus_bas.x
		if not _kaydirildi and absf(fark) >= KAYDIRMA_ESIGI * s:
			_kaydirildi = true
		if _kaydirildi:
			_son_hiz = olay.velocity.x
			_kayma = lastikli_kayma(_bas_kayma - fark / (ARALIK * s), _kartlar.size())
			_gorunumu_guncelle()

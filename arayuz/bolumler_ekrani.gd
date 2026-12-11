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
const SAYFA_Y_KISA := 0.27     # Yatay ve kareye yakın ekranlarda sağ alt butonlarla çakışmaması için.
const OYNA_BOY := Vector2(0.36, 0.085)
const SECICI_BOY := 0.06       # Test seviye seçici düğmesinin kenarı (S oranı).
const SECICI_ARA := 0.012
const CIZGI_YUKSEKLIK := 0.04  # Seviye çizgisinin yüksekliği (S oranı).
const TEST_BOY := Vector2(0.22, 0.055)
# Ortak
const KENAR := 0.045
const UST_DUGME_YAZI := 0.04
const KOSE_DUGME_EN_DIKEY := 0.34
const KOSE_DUGME_EN_YATAY := 0.26
const KOSE_DUGME_BOY := 0.072
const KOSE_ARA := 0.02
const BASLIK_YAZI := 0.055
const KOSE := 0.04

@onready var sutun: PanelContainer = $Sutun

var ana_menu_butonu := Button.new()
var geri_butonu := Button.new()
var odak := 0
var sayfa_acik := false
var sayfa_adi := ""
var test_modu := false  # Debug'da "Test: tümü açık": kayda yazmaz, seviye seçici gösterir.

var _baslik := Label.new()
var _cerceve := Control.new()      # Çerçeveler bu katmanda çizilir (resimlerin altında).
var _kartlar: Array = []           # SaldiriGorseli, kart_adlari() sırasıyla.
var _ad := Label.new()
var _ipucu := Label.new()
var _sayfa_gorseli := SaldiriGorseli.new()
var oyna_dugmesi := Button.new()
var test_dugmesi: Button
var _seviye_cizgisi := SeviyeCizgisi.new()
var _seciciler: Array = []         # Test modu seviye düğmeleri (en çok 9).
var _secici_sayisi := 0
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
	_seviye_cizgisi.yanip_sonme = false
	_seviye_cizgisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_seviye_cizgisi)
	oyna_dugmesi.focus_mode = Control.FOCUS_NONE
	oyna_dugmesi.text = tr("OYNA")
	oyna_dugmesi.pressed.connect(func(): bolum_secildi.emit(sayfa_adi, 0))
	add_child(oyna_dugmesi)
	for i in 9:
		var secici := Button.new()
		secici.focus_mode = Control.FOCUS_NONE
		secici.text = str(i + 1)
		secici.pressed.connect(func(): bolum_secildi.emit(sayfa_adi, i))
		add_child(secici)
		_seciciler.append(secici)
	if OS.is_debug_build():
		test_dugmesi = Button.new()
		test_dugmesi.focus_mode = Control.FOCUS_NONE
		test_dugmesi.text = tr("TEST_TUMU")
		test_dugmesi.pressed.connect(_test_modunu_degistir)
		add_child(test_dugmesi)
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


func oyna_butonu() -> Button:
	return oyna_dugmesi


# Test modunda seviye seçici düğmesi (0–7 seviyeler, boss varsa sonuncusu boss).
func seviye_secici_butonu(i: int) -> Button:
	return _seciciler[i] if i >= 0 and i < _seciciler.size() else null


func _test_modunu_degistir() -> void:
	test_modu = not test_modu
	_gorunumu_guncelle()
	yerlesimi_uygula(_ekran)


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
	var oyna_boy := Vector2(OYNA_BOY.x * b, OYNA_BOY.y * b)
	oyna_dugmesi.custom_minimum_size = oyna_boy
	oyna_dugmesi.size = oyna_boy
	oyna_dugmesi.text = tr("OYNA")
	ArayuzStil.vurgulu_buton(oyna_dugmesi, int(clampf(b * 0.05, 18.0, 38.0)))
	var sayfa_merkez := Vector2(ekran.x / 2.0, ekran.y * _sayfa_y(ekran, b))
	var cizgi_y := sayfa_merkez.y + SAYFA_GORSEL * b / 2.0 + AD_ARASI * b + AD_YAZI * b * 1.5
	var cizgi_en := minf(ekran.x * 0.72, b * 1.2)
	_seviye_cizgisi.position = Vector2((ekran.x - cizgi_en) / 2.0, cizgi_y)
	_seviye_cizgisi.size = Vector2(cizgi_en, CIZGI_YUKSEKLIK * b)
	var icerik_y := cizgi_y + CIZGI_YUKSEKLIK * b + AD_ARASI * b * 1.2
	var secici_boy := SECICI_BOY * b
	var secici_ara := SECICI_ARA * b
	var secici_en := float(_secici_sayisi) * secici_boy + float(maxi(_secici_sayisi - 1, 0)) * secici_ara
	var sinir: float = ekran.x * Yerlesim.EN_SINIRI
	if secici_en > sinir and secici_en > 0.0:
		var olcek: float = sinir / secici_en
		secici_boy *= olcek
		secici_ara *= olcek
		secici_en = sinir
	for i in _seciciler.size():
		var secici: Button = _seciciler[i]
		secici.custom_minimum_size = Vector2.ONE * secici_boy
		secici.size = Vector2.ONE * secici_boy
		secici.position = Vector2((ekran.x - secici_en) / 2.0 + i * (secici_boy + secici_ara), icerik_y)
		secici.text = tr("BOSS") if i == _secici_sayisi - 1 and BolumTablolari.boss_var(sayfa_adi) else str(i + 1)
		ArayuzStil.buton(secici, int(clampf(secici_boy * 0.42, 12.0, 24.0)))
	var oyna_y := icerik_y + (secici_boy + AD_ARASI * b if test_modu else 0.0)
	oyna_y = minf(oyna_y, geri_butonu.position.y - AD_ARASI * b - oyna_boy.y)
	oyna_dugmesi.position = Vector2((ekran.x - oyna_boy.x) / 2.0, oyna_y)
	if test_dugmesi != null:
		var test_boy := Vector2(TEST_BOY.x * b, TEST_BOY.y * b)
		test_dugmesi.size = test_boy
		test_dugmesi.position = Vector2(kenar, ust_pay + kose_boyut.y + AD_ARASI * b)
		test_dugmesi.text = tr("TEST_TUMU")
		if test_modu:
			ArayuzStil.vurgulu_buton(test_dugmesi, int(clampf(b * 0.028, 12.0, 22.0)))
		else:
			ArayuzStil.buton(test_dugmesi, int(clampf(b * 0.028, 12.0, 22.0)))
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
	oyna_dugmesi.visible = sayfa_acik
	_seviye_cizgisi.visible = sayfa_acik
	if test_dugmesi != null:
		test_dugmesi.visible = sayfa_acik
	for i in _seciciler.size():
		_seciciler[i].visible = sayfa_acik and test_modu and i < _secici_sayisi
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
	var seviye_sayisi := BolumTablolari.seviye_sayisi(sayfa_adi)
	var boss := BolumTablolari.boss_var(sayfa_adi)
	var yenildi := Kayit.boss_yenildi_mi(sayfa_adi)
	_seviye_cizgisi.seviye_sayisi = seviye_sayisi
	_seviye_cizgisi.boss = boss
	_seviye_cizgisi.seviye = seviye_sayisi + 1 if yenildi else Kayit.bolum_seviyesi(sayfa_adi)
	_seviye_cizgisi.yanip_sonme = false
	_seviye_cizgisi.boss_hasar = 0.0
	_seviye_cizgisi.kirilma = 0.0
	_secici_sayisi = seviye_sayisi + (1 if boss else 0)
	for i in _seciciler.size():
		if i < _secici_sayisi:
			_seciciler[i].text = tr("BOSS") if boss and i == _secici_sayisi - 1 else str(i + 1)
			_seciciler[i].visible = test_modu
		else:
			_seciciler[i].visible = false
	var acik := Kayit.saldiri_acik(sayfa_adi) or test_modu
	oyna_dugmesi.disabled = not acik
	oyna_dugmesi.modulate.a = 1.0 if acik else 0.4
	_ipucu.text = "" if acik else tr("KILITLI_IPUCU")
	var ip_y := oyna_dugmesi.position.y + oyna_dugmesi.size.y + AD_ARASI * s
	_yaziyi_yerlestir(_ipucu, ip_y, 0.7)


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

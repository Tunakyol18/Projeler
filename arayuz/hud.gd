extends Control

# Oyun sırasındaki gösterge (PLAN.md §19, §26, §43): sol üstte skor kutusu (skor | rekor, hız oku),
# sağ üstte duraklat butonu, kutunun altında kayan saldırı adı, ortada tanıtım kartı / "Sıra sende!" /
# geri sayım. Yerler Yerlesim.hud'dan, HUD'un (güvenli alan içindeki) boyutuna göre; boyut değişince
# yeniden yerleşir. Sol alttaki yetenek ikonları kalktı (§43): halka ve ayna zaten arenada görünüyor.

signal duraklat_istendi
signal ogretici_gec_istendi

# Saldırı adı süreleri SaldiriDuyurusu sabitleriyle aynı tutulur.
const AD_GELIS := SaldiriDuyurusu.GELIS
const AD_DURUS := SaldiriDuyurusu.DURUS
const AD_GIDIS := SaldiriDuyurusu.GIDIS
const AD_HARF_ARALIGI := SaldiriDuyurusu.HARF_ARALIGI
const AD_EGIM := SaldiriDuyurusu.EGIM
const TANITIM_AZAMI_EN := 0.62          # Tanıtım bloğunun azami genişliği (kısa kenar oranı).
const TANITIM_BASLIK_YAZI := 0.046      # Tanıtım başlığı yazı boyu (kısa kenar oranı).
const TANITIM_ACIKLAMA_YAZI_YATAY := 0.0289  # Yatayda açıklama yazı boyu (kısa kenar oranı; eski 0,034 × 0,85).
const TANITIM_ACIKLAMA_YAZI_DIKEY := 0.0357  # Dikeyde açıklama yazı boyu (kısa kenar oranı; eski 0,042 × 0,85).
const TANITIM_ACIKLAMA_ALFA := 0.72     # Açıklama yazısının opaklığı.
const SATIR_SIKILIK := -0.08            # Açıklama ve görev yazılarında satır aralığı (yazı boyu oranı).
const TANITIM_ARA := 0.2                # Başlık–açıklama arası (başlık boyunun oranı).
const KART_KAYMA := 0.02                # Kart ilk açılırken yukarıdan kayma payı (kısa kenar oranı).
const KART_ACILIS := 0.25               # Kart ilk açılış süresi (sn).
const METIN_GECIS := 0.15               # Adım değişince metin belirme süresi (sn).
const KART_ZEMIN_ALFA := 0.93           # Kartın arkasındaki koyu zeminin opaklığı.
const KART_KENAR_ALFA := 0.18           # Kart kenar çerçevesinin opaklığı (yazi rengi).
const KART_ZEMIN_PAYI := 0.02           # Zeminin metin bloğundan taşma payı (kısa kenar oranı).
const KART_ZEMIN_KOSE := 0.035          # Zemin köşe yarıçapı (kısa kenar oranı).
const KART_ZEMIN_KENAR := 0.002         # Zemin ince çerçevesi (kısa kenar oranı).
const KART_GOLGE := 0.015               # Kart dış ışıma boyu (kısa kenar oranı).
const KART_GOLGE_ALFA := 0.0            # Kart dış ışıma opaklığı (kapalı; tema parlaması kartı boğuyor).
const UST_ARA := 0.02                   # Üst kartın duraklat tuşuyla arası (kısa kenar oranı).
const BASLIK_SIGMA := 0.92              # Başlığın kart enine sığma payı.
const GOREV_ARA := 0.35                 # Açıklama ile görev şeridi arası (açıklama boyu oranı).
const GOREV_ZEMIN_ALFA := 0.10          # Görev şeridi zemin opaklığı.
const GOREV_KOSE := 0.014               # Görev şeridi köşe yarıçapı (kısa kenar oranı).
const GOREV_YATAY_PAY := 0.022          # Görev şeridi iç yatay boşluk (kısa kenar oranı).
const GOREV_DIKEY_PAY := 0.01           # Görev şeridi iç dikey boşluk (kısa kenar oranı).
const GOREV_POP := 1.25                 # Yeni yön yapılınca sayacın büyüme katı.
const GOREV_POP_SURE := 0.15            # Sayaç büyüyüp geri dönme süresi (sn).
const GOREV_TAMAM_SURE := 0.3           # Dört yön bitince şeridin kalkan rengine geçiş süresi (sn).
const ILERLEME_BOY := 0.007             # İlerleme çizgisi kalınlığı (kısa kenar oranı).
const ILERLEME_ARA := 0.018             # İçerik ile ilerleme çizgisi arası (kısa kenar oranı).
const ILERLEME_GECIS := 0.18            # Tek sürekli ilerleme çubuğunun yumuşak dolma süresi (sn).
const UYARI_SURE := 1.8                 # Yanlış hareket uyarısının görev şeridinde kalma süresi (sn).
const UYARI_ZEMIN_ALFA := 0.45          # Uyarıda şerit zemininin opaklığı (çekirdek rengi).
const UYARI_SALLANMA := 0.012           # Uyarıda kartın yana sallanma payı (kısa kenar oranı).
const IPUCU_YAZI := 0.06                # Oyun içi hatırlatma yazı boyu (kısa kenar oranı).
const IPUCU_ALT := 0.3                  # Hatırlatmanın ekran merkezinin altındaki uzaklığı (kısa kenar oranı).
const IPUCU_SURE := 1.6                 # Hatırlatmanın ekranda kalma süresi (sn).
const IZ_KALINLIK := 0.012              # Kalkan düğmesinden çekirdeğe ışık izi kalınlığı (kısa kenar oranı).
const IZ_KUYRUK := 0.45                 # İzin parlak başının ardındaki solan kuyruk (yol oranı).
const IZ_PARCA := 8                     # Kuyruğun solma basamağı.
const IZ_BAS_OLCEK := 1.4               # Parlak baş yarıçapı (kalınlık katı).
const EL_BOY := 0.75                    # Yetenek öğreticisinde düğmeyi gösteren elin boyu (düğme eni oranı).
const EL_UC := 0.12                     # Parmak ucunun düğme merkezinin üstünde durduğu yer (düğme eni oranı).
const EL_EGIM := PI + 0.22              # El yukarıdan aşağı, düğmeye doğru işaret eder (radyan).
const EL_PERIYOT := 1.1                 # Elin bir basış döngüsü (sn).
const ULTI_IPUCU_YAZI := 0.045          # "Aynı yöne kaydır!" yazı boyu (kısa kenar oranı).
const ULTI_IPUCU_PAY := 0.03            # İpucunun baloncuk kenarının üstündeki payı (kısa kenar oranı).
const GEC_YAZI := 0.045                 # Alt düğme yazı boyu (kısa kenar oranı).
const GEC_PASIF_ALFA := 0.45            # İlk 0,6 sn tuşun soluk görünümü.
const ALT_DUGME_KENAR := 0.003          # Çerçeveli "Geç" düğmesinin kenar kalınlığı (kısa kenar oranı).
const SIRA_SENDE_YAZI := 0.09           # "Sıra sende!" yazı boyu (kısa kenar oranı).
const SIRA_SENDE_YUKSEKLIK := 0.3       # Ekran merkezinin bu × S üstünde.
const SIRA_SENDE_ACILIS := 0.25
const SIRA_SENDE_KAPANIS := 0.25
const SIRA_SENDE_SURESI := 0.9
const MAVI_BELIRME: float = 0.25
const MAVI_DURUS: float = 1.40
const MAVI_SOLMA: float = 0.75
const MAVI_TOPLAM: float = MAVI_BELIRME + MAVI_DURUS + MAVI_SOLMA
# Görev bildirimi: skor kutusunun hemen altında küçük "Görev Tamam" kutusu (PLAN.md §41, 2026-12-13: bitiş
# ekranı kutusunun aynısı). Yatayda arenanın solunda kalacak kadar dar, dikeyde çemberin üstünde kalır.
const GOREV_BILDIRIM_SURE := 2.0
const GOREV_BILDIRIM_GECIS := 0.2
const GOREV_SERIT_EN := 0.35
const GOREV_SERIT_EN_DIKEY := 0.72
const GOREV_SERIT_ARA := 0.018
const GOREV_SERIT_PAY := 0.014
const GOREV_BASLIK_YAZI := 0.025  # "Görev Tamam" / kısa kenar (2026-12-13: ölüm ekranındaki kuyruk kalktı, büyüdü).
const GOREV_AD_YAZI := 0.033      # Görev adı / kısa kenar.
const GOREV_IKON := 0.048         # Tik ikonu / kısa kenar.
const GOREV_KUTU_EN_AZ := 0.36  # Görev kutusunun en dar hâli / kısa kenar.

@onready var skor_kutusu: SkorKutusu = $SkorKutusu
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var geri_sayim: Label = $GeriSayim
@onready var saldiri_duyurusu: SaldiriDuyurusu = $SaldiriDuyurusu
@onready var tanitim: Control = $Tanitim
@onready var tanitim_baslik: Label = $Tanitim/TanitimBaslik
@onready var tanitim_aciklama: Label = $Tanitim/TanitimAciklama
@onready var sira_sende: Label = $SiraSende

var seviye_cizgisi: SeviyeCizgisi  # Bölümde skor kutusunun yerine; ana oyunda gizli.
var level_gostergesi: LevelGostergesi  # Level modunda skor / hedef göstergesi.
var saldiri_adi: Label:
	get:
		return saldiri_duyurusu.etiket if saldiri_duyurusu != null else null
var mavi_bildirim: Control
var tanitim_zemini: Panel
var tanitim_gorev_kutusu: Panel
var tanitim_gorev: Label
var tanitim_gorev_sayac: Label
var _gorev_yapilan := 0
var _gorev_tamam := false
var _gorev_pop_tween: Tween
var _gorev_uyari := false        # Görev şeridi yanlış hareket uyarısı gösteriyor (kırmızımsı).
var _gorev_metni := ""           # Uyarı bitince geri yazılacak görev metni.
var _uyari_tween: Tween
var ipucu: Label                 # Oyun içi kısa hatırlatma (ör. Kıskaç'ta "Çift dokun!").
var _ipucu_tween: Tween
var tanitim_ilerleme_cubugu: TanitimIlerleme
var _ilerleme_tween: Tween
var _ilerleme_hedef := -1.0
var gec_butonu: Button
var _alt_dugme_devam := false
var _tanitim_hedef_y := 0.0
var _tanitim_tween: Tween
var _tanitim_metin_tween: Tween
var _tanitim_baslik_boyu := 0
var _tanitim_aciklama_boyu := 0
var _sira_tween: Tween
var _sira_yazi_boyu := 0
var _mavi_bildirim_adet: int = 0
var _mavi_bildirim_sure: float = 0.0
var _mavi_bildirim_t: float = 0.0
var gorev_bildirim: Control            # Görev tamamlandı şeridi (kodla kurulur).
var gorev_metni: String = ""           # Kutunun tüm metni tek satırda (test için).
var _gorev_parcalar: Dictionary = {}   # Kutuda çizilen parçalar: baslik, ad, odul, skin.
var gorev_gosterilen: String = ""      # O an gösterilen görev id'si; boşsa şerit kapalı.
var gorev_kuyrugu: Array[String] = []  # Sırada bekleyen görev id'leri.
var _gorev_tween: Tween
var _son_hud_ekran: Vector2 = Vector2.ZERO
var _son_hud: Dictionary = {}
var seri_gostergesi: SeriGostergesi    # Sağ üstte seri sayacı ve kıl payı yazısı (§47).
# Yetenekler (spec 2026-12-18 §6.5): yalnız ana oyunda görünür (yetenekler_gorunur).
var kalkan_dugmesi: YetenekDugmesi
var ulti_dugmesi: YetenekDugmesi
var kademe_gostergesi: KademeGostergesi
var _yetenek_modu := false
var _kademe_modu := false          # Kademe göstergesi ve üst alan düzeni (yalnız ana oyun; Ustalıkta düğme var, gösterge yok).
var kalkan_izi: Control           # Kalkan düğmesinden çekirdeğe ışık izi katmanı.
var _iz_oran := -1.0              # İzin ilerlemesi 0..1; < 0 iz yok.
var el_katmani: Control           # Yetenek öğreticisinin ISARET adımında düğmeyi gösteren el (düğmelerin üstünde).
var _el_tur := ""                 # Elin gösterdiği düğme ("kalkan" / "ulti"); boşsa el yok.
var _el_t := 0.0                  # El basış animasyonunun saati (oyundan ilerler; duraklatmada donar).
var ulti_ipucu: Label             # Ulti öğreticisinden sonra baloncuğun üstünde "Aynı yöne kaydır!".


func _ready() -> void:
	stil_uygula()
	geri_sayim.visible = false
	saldiri_duyurusu.gizle()
	tanitim.visible = false
	tanitim_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tanitim_aciklama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sira_sende.visible = false
	seviye_cizgisi = SeviyeCizgisi.new()
	seviye_cizgisi.name = "SeviyeCizgisi"
	seviye_cizgisi.visible = false
	add_child(seviye_cizgisi)
	level_gostergesi = LevelGostergesi.new()
	level_gostergesi.name = "LevelGostergesi"
	level_gostergesi.visible = false
	add_child(level_gostergesi)
	tanitim_zeminini_kur()
	mavi_bildirim = Control.new()
	mavi_bildirim.name = "MaviOkBildirim"
	mavi_bildirim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mavi_bildirim.visible = false
	mavi_bildirim.draw.connect(_mavi_bildirim_ciz)
	add_child(mavi_bildirim)
	gorev_bildirim = Control.new()
	gorev_bildirim.name = "GorevBildirim"
	gorev_bildirim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorev_bildirim.visible = false
	gorev_bildirim.draw.connect(_gorev_bildirim_ciz)
	add_child(gorev_bildirim)
	ipucu = Label.new()
	ipucu.name = "Ipucu"
	ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ipucu.visible = false
	add_child(ipucu)
	seri_gostergesi = SeriGostergesi.new()
	seri_gostergesi.name = "SeriGostergesi"
	add_child(seri_gostergesi)
	_yetenekleri_kur()
	set_process(false)
	duraklat_butonu.pressed.connect(duraklat_istendi.emit)
	resized.connect(func(): yerlesimi_uygula(size))
	yerlesimi_uygula(size)


func stil_uygula() -> void:
	skor_kutusu.stil_uygula()
	ArayuzStil.yazi(geri_sayim, 160, true)
	saldiri_duyurusu.stil_uygula()
	_tanitim_stili()
	_sira_sende_stili()
	if tanitim.visible and _son_hud_ekran.x > 0.0:
		var ekran: Vector2 = _son_hud_ekran
		var h := Yerlesim.hud(ekran)
		_tanitimi_yerlestir(ekran, h["kutu"].position.x, minf(ekran.x, ekran.y))
	if tanitim_ilerleme_cubugu != null:
		tanitim_ilerleme_cubugu.queue_redraw()
	duraklat_butonu.queue_redraw()
	if mavi_bildirim != null:
		mavi_bildirim.queue_redraw()
	if gorev_bildirim != null:
		gorev_bildirim.queue_redraw()
	if seri_gostergesi != null:
		seri_gostergesi.queue_redraw()
	for dugum: Control in [kalkan_dugmesi, ulti_dugmesi, kademe_gostergesi]:
		if dugum != null:
			dugum.queue_redraw()  # Tema değişince yeni renklerle (spec §8 satır 20).
	if level_gostergesi != null:
		level_gostergesi.stil_uygula()
	if gec_butonu != null:
		gec_butonu.text = tr("OGRETICI_DEVAM" if _alt_dugme_devam else "OGRETICI_GEC")
		_gec_stili(_son_hud_ekran)


# Tanıtım kartının arkasındaki zemin, görev şeridi, tek ilerleme çizgisi ve alt düğme.
func tanitim_zeminini_kur() -> void:
	tanitim_zemini = Panel.new()
	tanitim_zemini.name = "TanitimZemini"
	tanitim_zemini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim.add_child(tanitim_zemini)
	tanitim.move_child(tanitim_zemini, 0)
	tanitim_gorev_kutusu = Panel.new()
	tanitim_gorev_kutusu.name = "TanitimGorevKutusu"
	tanitim_gorev_kutusu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim_gorev_kutusu.visible = false
	tanitim.add_child(tanitim_gorev_kutusu)
	tanitim_gorev = Label.new()
	tanitim_gorev.name = "TanitimGorev"
	tanitim_gorev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim_gorev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_gorev.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tanitim_gorev.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tanitim_gorev_kutusu.add_child(tanitim_gorev)
	tanitim_gorev_sayac = Label.new()
	tanitim_gorev_sayac.name = "TanitimGorevSayac"
	tanitim_gorev_sayac.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim_gorev_sayac.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_gorev_sayac.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tanitim_gorev_kutusu.add_child(tanitim_gorev_sayac)
	tanitim_gorev_sayac.draw.connect(_gorev_tiki_ciz)
	tanitim_ilerleme_cubugu = TanitimIlerleme.new()
	tanitim_ilerleme_cubugu.name = "TanitimIlerleme"
	tanitim_ilerleme_cubugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim.add_child(tanitim_ilerleme_cubugu)
	gec_butonu = Button.new()
	gec_butonu.name = "GecButonu"
	gec_butonu.focus_mode = Control.FOCUS_NONE
	gec_butonu.visible = false
	gec_butonu.pressed.connect(ogretici_gec_istendi.emit)
	add_child(gec_butonu)


# Göstergeleri ekrana yerleştirir (ekran = HUD'un boyutu).
func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_son_hud_ekran = ekran
	var h := Yerlesim.hud(ekran, _kademe_modu)
	_son_hud = h
	var kutu: Rect2 = h["kutu"]
	skor_kutusu.position = kutu.position
	skor_kutusu.size = kutu.size
	_seviye_cizgisi_yerlestir()
	_level_gostergesi_yerlestir()
	var duraklat: Rect2 = h["duraklat"]
	duraklat_butonu.position = duraklat.position
	duraklat_butonu.size = duraklat.size
	if seri_gostergesi != null:
		var seri: Rect2 = h["seri"]
		seri_gostergesi.position = seri.position
		seri_gostergesi.size = seri.size
		var kil: Rect2 = h["kil_payi"]
		seri_gostergesi.kil_merkezi = kil.get_center() - seri.position
	saldiri_duyurusu.yerlesimi_uygula(ekran, h)
	_yetenekleri_yerlestir(ekran, h)
	var s := minf(ekran.x, ekran.y)
	var yatay := ekran.x >= ekran.y
	var baslik_boy := roundi(TANITIM_BASLIK_YAZI * s)
	var aciklama_boy := roundi((TANITIM_ACIKLAMA_YAZI_YATAY if yatay else TANITIM_ACIKLAMA_YAZI_DIKEY) * s)
	if baslik_boy != _tanitim_baslik_boyu or aciklama_boy != _tanitim_aciklama_boyu:
		_tanitim_baslik_boyu = baslik_boy
		_tanitim_aciklama_boyu = aciklama_boy
		_tanitim_stili()
	_tanitimi_yerlestir(ekran, kutu.position.x, s)
	var sira_boy := roundi(SIRA_SENDE_YAZI * s)
	if sira_boy != _sira_yazi_boyu:
		_sira_yazi_boyu = sira_boy
		_sira_sende_stili()
	var sira_h := sira_boy * 1.4
	sira_sende.position = Vector2(0.0, ekran.y * 0.5 - SIRA_SENDE_YUKSEKLIK * s - sira_h * 0.5)
	sira_sende.size = Vector2(ekran.x, sira_h)
	sira_sende.pivot_offset = sira_sende.size * 0.5
	_mavi_bildirim_yerlestir()
	_gorev_bildirim_yerlestir()
	_gec_yerlestir()


# Kartı, metinleri, görev şeridini, tek ilerleme çizgisini ve zemini yerleştirir.
# Kart her adımda ekranın üstünde durur; arena ve çekirdek hiçbir zaman kartın altında kalmaz.
func _tanitimi_yerlestir(ekran: Vector2, kenar: float, s: float) -> void:
	var yatay := ekran.x >= ekran.y
	var pay := KART_ZEMIN_PAYI * s
	var en := minf(ekran.x - 2.0 * kenar - 2.0 * pay, TANITIM_AZAMI_EN * s)
	var baslik_boy := maxi(roundi(TANITIM_BASLIK_YAZI * s), 1)
	var aciklama_taban := TANITIM_ACIKLAMA_YAZI_YATAY if yatay else TANITIM_ACIKLAMA_YAZI_DIKEY
	var aciklama_boy := maxi(roundi(aciklama_taban * s), 1)
	_kart_baslik_stili(tanitim_baslik, baslik_boy)
	_aciklama_stili(tanitim_aciklama, aciklama_boy)
	if tanitim_gorev != null:
		ArayuzStil.yazi(tanitim_gorev, aciklama_boy, true, "yazi")
		_satir_sikiligi(tanitim_gorev, aciklama_boy)
	if tanitim_gorev_sayac != null:
		ArayuzStil.yazi(tanitim_gorev_sayac, aciklama_boy, true, "vurgu")
	# Uzun başlık kart enine sığsın.
	if not tanitim_baslik.text.is_empty():
		var font_baslik: Font = tanitim_baslik.get_theme_font("font")
		var olcu := font_baslik.get_string_size(tanitim_baslik.text, HORIZONTAL_ALIGNMENT_LEFT, -1, baslik_boy)
		var sinir := en * BASLIK_SIGMA
		if olcu.x > sinir and olcu.x > 0.0:
			baslik_boy = maxi(roundi(float(baslik_boy) * sinir / olcu.x), 12)
			_kart_baslik_stili(tanitim_baslik, baslik_boy)
	var y_ic := 0.0
	var baslik_h := maxf(tanitim_baslik.get_minimum_size().y, float(baslik_boy) * 1.18)
	tanitim_baslik.position = Vector2(0.0, y_ic)
	tanitim_baslik.size = Vector2(en, baslik_h)
	y_ic += baslik_h + float(baslik_boy) * TANITIM_ARA
	tanitim_aciklama.position = Vector2(0.0, y_ic)
	tanitim_aciklama.size = Vector2(en, 0.0)
	var aciklama_h := maxf(tanitim_aciklama.get_minimum_size().y, float(aciklama_boy) * 1.25)
	tanitim_aciklama.size = Vector2(en, aciklama_h)
	y_ic += aciklama_h
	if tanitim_gorev != null and tanitim_gorev_kutusu != null:
		var gorev_metni: bool = not tanitim_gorev.text.is_empty()
		if gorev_metni:
			y_ic += float(aciklama_boy) * GOREV_ARA
			var yatay_pay := GOREV_YATAY_PAY * s
			var dikey_pay := GOREV_DIKEY_PAY * s
			var sayac_en := maxf(float(aciklama_boy) * 2.4, 36.0)
			var metin_en := maxf(en - 2.0 * yatay_pay - sayac_en, 24.0)
			tanitim_gorev.size = Vector2(metin_en, 0.0)
			var metin_h := maxf(tanitim_gorev.get_minimum_size().y, float(aciklama_boy) * 1.25)
			var serit_h := metin_h + 2.0 * dikey_pay
			tanitim_gorev_kutusu.position = Vector2(0.0, y_ic)
			tanitim_gorev_kutusu.size = Vector2(en, serit_h)
			tanitim_gorev_kutusu.add_theme_stylebox_override("panel", _gorev_seridi_stili(s))
			tanitim_gorev.position = Vector2(yatay_pay, dikey_pay)
			tanitim_gorev.size = Vector2(metin_en, metin_h)
			if tanitim_gorev_sayac != null:
				tanitim_gorev_sayac.position = Vector2(en - yatay_pay - sayac_en, dikey_pay)
				tanitim_gorev_sayac.size = Vector2(sayac_en, metin_h)
			y_ic += serit_h
		tanitim_gorev_kutusu.visible = gorev_metni
		tanitim_gorev.visible = gorev_metni
	if tanitim_ilerleme_cubugu != null:
		y_ic += ILERLEME_ARA * s
		var cubuk_h := maxf(ILERLEME_BOY * s, 3.0)
		tanitim_ilerleme_cubugu.position = Vector2(0.0, y_ic)
		tanitim_ilerleme_cubugu.size = Vector2(en, cubuk_h)
		tanitim_ilerleme_cubugu.queue_redraw()
		y_ic += cubuk_h
	var toplam_h := y_ic
	tanitim.size = Vector2(en, toplam_h)
	var y := kenar + pay
	# Kart duraklat tuşunun hizasına geliyorsa (dar ekran) tuşun altına in.
	if _son_hud.has("duraklat"):
		var duraklat: Rect2 = _son_hud["duraklat"]
		if ekran.x * 0.5 + en * 0.5 + pay > duraklat.position.x - UST_ARA * s:
			y = maxf(y, duraklat.end.y + UST_ARA * s + pay)
	_tanitim_hedef_y = y
	tanitim.position = Vector2((ekran.x - en) * 0.5, y)
	if tanitim_zemini != null:
		tanitim_zemini.position = Vector2(-pay, -pay)
		tanitim_zemini.size = Vector2(en + pay * 2.0, toplam_h + pay * 2.0)
		tanitim_zemini.add_theme_stylebox_override("panel", _kart_zemini_stili(s))


func _kart_zemini_stili(s: float) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(Tema.renk("arka_plan_ic"), KART_ZEMIN_ALFA)
	kutu.border_color = Color(Tema.renk("yazi"), KART_KENAR_ALFA)
	kutu.set_border_width_all(maxi(1, roundi(KART_ZEMIN_KENAR * s)))
	kutu.set_corner_radius_all(maxi(2, roundi(KART_ZEMIN_KOSE * s)))
	if Tema.parlama and KART_GOLGE_ALFA > 0.0:
		kutu.shadow_color = Color(Tema.renk("kalkan"), KART_GOLGE_ALFA)
		kutu.shadow_size = maxi(1, roundi(KART_GOLGE * s))
	else:
		kutu.shadow_size = 0
	return kutu


func _gorev_seridi_stili(s: float) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	if _gorev_uyari:
		kutu.bg_color = Color(Tema.renk("kalp"), UYARI_ZEMIN_ALFA)
	else:
		kutu.bg_color = Color(Tema.renk("kalkan" if _gorev_tamam else "vurgu"), GOREV_ZEMIN_ALFA * (2.0 if _gorev_tamam else 1.0))
	kutu.set_corner_radius_all(maxi(2, roundi(GOREV_KOSE * s)))
	return kutu


func skor_goster(skor: int) -> void:
	skor_kutusu.skor_goster(skor, Kayit.rekor)
	if seviye_cizgisi != null:
		seviye_cizgisi.visible = false
	if level_gostergesi != null:
		level_gostergesi.visible = false
	if not tanitim.visible:
		skor_kutusu.visible = true


# Hız oku kademesi (1–4); sesli ise yükselişte kademe sesi ve parlama.
func hiz_kademesi(kademe: int, sesli: bool) -> void:
	skor_kutusu.hiz_oku.kademe_ayarla(kademe, sesli)


# Bölümde skor kutusu gizlenir, yerine seviye çizgisi gelir (tasarım §8).
func bolumde_goster(seviye_sayisi: int, boss: bool) -> void:
	skor_kutusu.bolumde_goster()
	skor_kutusu.visible = false
	if level_gostergesi != null:
		level_gostergesi.visible = false
	if seviye_cizgisi == null:
		return
	seviye_cizgisi.seviye_sayisi = seviye_sayisi
	seviye_cizgisi.boss = boss
	seviye_cizgisi.seviye = 0
	seviye_cizgisi.ilerleme = 0.0
	seviye_cizgisi.boss_hasar = 0.0
	seviye_cizgisi.kirilma = 0.0
	seviye_cizgisi.visible = true
	_seviye_cizgisi_yerlestir()
	_level_gostergesi_yerlestir()


func seviye_goster(seviye: int) -> void:
	if seviye_cizgisi != null:
		seviye_cizgisi.seviye = seviye
		seviye_cizgisi.ilerleme = 0.0


# Şu anki seviyenin geçilen payı (0–1); parça soldan sağa dolar.
func seviye_ilerleme(oran: float) -> void:
	if seviye_cizgisi != null:
		seviye_cizgisi.ilerleme = clampf(oran, 0.0, 1.0)


func boss_hasari(oran: float) -> void:
	if seviye_cizgisi != null:
		seviye_cizgisi.boss_hasar = clampf(oran, 0.0, 1.0)


# Boss parçasını 0,6 sn'de parçalar; ağır çekimde de gerçek hızda aksın.
func boss_kir() -> void:
	if seviye_cizgisi == null:
		return
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.tween_property(seviye_cizgisi, "kirilma", 1.0, 0.6)


func _seviye_cizgisi_yerlestir() -> void:
	if seviye_cizgisi == null or _son_hud.is_empty():
		return
	var alan: Rect2 = _son_hud["seviye_cizgisi"]
	seviye_cizgisi.position = alan.position
	seviye_cizgisi.size = alan.size


func levelde_goster(level_no: int, hedef: int) -> void:
	skor_kutusu.bolumde_goster()
	skor_kutusu.visible = false
	if seviye_cizgisi != null:
		seviye_cizgisi.visible = false
	if level_gostergesi == null:
		return
	level_gostergesi.ayarla(level_no, hedef)
	level_gostergesi.visible = true
	_level_gostergesi_yerlestir()


func level_ilerleme(skor: int) -> void:
	if level_gostergesi != null:
		level_gostergesi.guncelle(skor)


func _level_gostergesi_yerlestir() -> void:
	if level_gostergesi == null or _son_hud.is_empty():
		return
	var alan: Rect2 = _son_hud["seviye_cizgisi"]
	var s: float = minf(_son_hud_ekran.x, _son_hud_ekran.y)
	var boy: float = maxf(alan.size.y * 2.4, s * 0.065)
	level_gostergesi.position = Vector2(alan.position.x, maxf(alan.position.y - boy * 0.15, 0.0))
	level_gostergesi.size = Vector2(alan.size.x, boy)
	level_gostergesi.stil_uygula()


func duraklat_butonu_goster(goster: bool) -> void:
	duraklat_butonu.visible = goster
	_process_guncelle()


func geri_sayim_goster(sayi: int) -> void:
	geri_sayim.text = str(sayi)
	geri_sayim.visible = true
	geri_sayim.pivot_offset = geri_sayim.size / 2.0
	geri_sayim.scale = Vector2.ONE * 1.4
	create_tween().tween_property(geri_sayim, "scale", Vector2.ONE, 0.25)


func geri_sayim_gizle() -> void:
	geri_sayim.visible = false


func temizle() -> void:
	geri_sayim_gizle()
	skor_kutusu.sifirla()
	if seviye_cizgisi != null:
		seviye_cizgisi.visible = false
	if level_gostergesi != null:
		level_gostergesi.visible = false
	skor_kutusu.visible = true
	saldiri_duyurusu.gizle()
	tanitim_gizle()
	sira_sende_gizle()
	_mavi_bildirim_gizle()
	gorev_bildirimlerini_temizle()
	if seri_gostergesi != null:
		seri_gostergesi.temizle()


# Mavi ok toplandığında skor kutusunun altında +1 ve çapraz büyülü mavi ok gösterir, sonra yavaşça solar.
func mavi_ok_kazanildi() -> void:
	if mavi_bildirim == null:
		return
	_mavi_bildirim_adet += 1
	_mavi_bildirim_sure = 0.0
	mavi_bildirim.visible = true
	_mavi_bildirim_yerlestir()
	mavi_bildirim.queue_redraw()
	_process_guncelle()


func _mavi_bildirim_gizle() -> void:
	_mavi_bildirim_adet = 0
	_mavi_bildirim_sure = 0.0
	if mavi_bildirim != null:
		mavi_bildirim.visible = false
	_process_guncelle()


func _process_guncelle() -> void:
	var mavi_acik: bool = mavi_bildirim != null and mavi_bildirim.visible
	set_process(mavi_acik)


func _mavi_bildirim_yerlestir() -> void:
	if mavi_bildirim == null or _son_hud.is_empty():
		return
	var s: float = minf(_son_hud_ekran.x, _son_hud_ekran.y)
	var kutu: Rect2 = _son_hud["kutu"]
	var ad_ustte: bool = bool(_son_hud.get("ad_ustte", false))
	var y: float = float(_son_hud.get("kutu_alti", kutu.end.y)) + 0.018 * s
	if not ad_ustte and saldiri_duyurusu != null and saldiri_duyurusu.visible:
		y = float(_son_hud["ad_y"]) + 0.018 * s
	var boy: float = maxf(0.082 * s, 32.0)
	var en: float = maxf(0.24 * s, 96.0)
	mavi_bildirim.position = Vector2(kutu.position.x, y)
	mavi_bildirim.size = Vector2(en, boy)


func _process(delta: float) -> void:
	_mavi_bildirim_t += delta
	if mavi_bildirim != null and mavi_bildirim.visible:
		_mavi_bildirim_sure += delta
		if _mavi_bildirim_sure >= MAVI_TOPLAM:
			_mavi_bildirim_gizle()
		else:
			mavi_bildirim.queue_redraw()
	_process_guncelle()


func _mavi_bildirim_ciz() -> void:
	if mavi_bildirim == null or not mavi_bildirim.visible or _mavi_bildirim_adet <= 0:
		return
	var s: float = minf(_son_hud_ekran.x, _son_hud_ekran.y) if _son_hud_ekran.x > 0.0 else 720.0
	var alfa: float = 1.0
	var kayma_y: float = 0.0
	var olcek: float = 1.0
	if _mavi_bildirim_sure < MAVI_BELIRME:
		var p: float = clampf(_mavi_bildirim_sure / MAVI_BELIRME, 0.0, 1.0)
		var e: float = 1.0 - pow(1.0 - p, 3.0)
		alfa = e
		kayma_y = lerpf(s * 0.018, 0.0, e)
		olcek = lerpf(0.84, 1.04, e)
	elif _mavi_bildirim_sure > MAVI_BELIRME + MAVI_DURUS:
		var p: float = clampf((_mavi_bildirim_sure - MAVI_BELIRME - MAVI_DURUS) / MAVI_SOLMA, 0.0, 1.0)
		alfa = 1.0 - p * p
		kayma_y = lerpf(0.0, -s * 0.018, p)
	else:
		var p2: float = clampf((_mavi_bildirim_sure - MAVI_BELIRME) / 0.14, 0.0, 1.0)
		olcek = lerpf(1.04, 1.0, p2)

	var h: float = mavi_bildirim.size.y
	var cy: float = h * 0.5 + kayma_y
	var yazi_boy: int = maxi(roundi(h * 0.62 * olcek), 16)
	var metin: String = "+%d" % _mavi_bildirim_adet
	var font: Font = ArayuzStil.BASLIK_FONTU
	var metin_boy: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var x0: float = h * 0.12
	var baseline_y: float = cy + font.get_ascent(yazi_boy) * 0.36
	var isima: float = Tema.efekt("isima")
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	if isima > 0.0:
		var hale := ana
		hale.a = 0.42 * isima * alfa
		Isima.parilti(mavi_bildirim, Vector2(x0 + metin_boy.x * 0.5, cy), maxf(metin_boy.x * 0.72, h * 0.55), hale)
		var yazi_hale := parilti
		yazi_hale.a = 0.34 * isima * alfa
		mavi_bildirim.draw_string(font, Vector2(x0, baseline_y), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_hale)
	var yazi_renk := cekirdek
	yazi_renk.a = alfa
	mavi_bildirim.draw_string(font, Vector2(x0, baseline_y), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_renk)

	var ikon_boy: float = h * 0.88 * olcek
	var ikon_merkez := Vector2(x0 + metin_boy.x + ikon_boy * 0.68, cy)
	MaviOkCizim.ikon_ciz(mavi_bildirim, ikon_merkez, ikon_boy, _mavi_bildirim_t, alfa)


# Saldırı başlarken adı: dikeyde üst boşlukta neon başlık, yatayda sol üstten kayan yazı.
func saldiri_adi_goster(metin: String) -> void:
	saldiri_duyurusu.goster(metin)
	if mavi_bildirim != null and mavi_bildirim.visible:
		_mavi_bildirim_yerlestir()


func _egik_baslik_stili(etiket: Label, boy: int) -> void:
	var b := maxi(boy, 1)
	ArayuzStil.yazi(etiket, b, true)
	var yazi_tipi := ArayuzStil.baslik_varyasyonu()
	yazi_tipi.spacing_glyph = roundi(b * AD_HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, AD_EGIM), Vector2(0.0, 1.0), Vector2.ZERO)  # Godot bunu devrik uygular: x yataylığı y ile kayar.
	etiket.add_theme_font_override("font", yazi_tipi)


# Öğretici kartı başlığı: düz (eğim yok), harf aralığı 0.
func _kart_baslik_stili(etiket: Label, boy: int) -> void:
	ArayuzStil.yazi(etiket, maxi(boy, 1), true)


func _aciklama_stili(etiket: Label, boy: int) -> void:
	ArayuzStil.yazi(etiket, maxi(boy, 1), false, "yazi")
	etiket.add_theme_color_override("font_color", Color(Tema.renk("yazi"), TANITIM_ACIKLAMA_ALFA))
	_satir_sikiligi(etiket, boy)


# Açıklama ve görev yazılarında satır arasını sıkılaştırır.
func _satir_sikiligi(etiket: Label, boy: int) -> void:
	etiket.add_theme_constant_override("line_spacing", roundi(float(maxi(boy, 1)) * SATIR_SIKILIK))


func _tanitim_stili() -> void:
	_kart_baslik_stili(tanitim_baslik, _tanitim_baslik_boyu)
	_aciklama_stili(tanitim_aciklama, _tanitim_aciklama_boyu)
	if tanitim_gorev != null:
		ArayuzStil.yazi(tanitim_gorev, maxi(_tanitim_aciklama_boyu, 1), true, "yazi")
		_satir_sikiligi(tanitim_gorev, _tanitim_aciklama_boyu)
	if tanitim_gorev_sayac != null:
		ArayuzStil.yazi(tanitim_gorev_sayac, maxi(_tanitim_aciklama_boyu, 1), true, "vurgu")


# Öğretici kartını üstte gösterir; kart zaten açıksa yerinde kalır ve yalnızca metinler yenilenir.
func tanitim_goster(baslik: String, aciklama: String, _etiket := "", _adim := 0, _adim_sayisi := 0, gorev := "") -> void:
	var zaten_acik: bool = tanitim.visible
	if _tanitim_tween:
		_tanitim_tween.kill()
	if _tanitim_metin_tween:
		_tanitim_metin_tween.kill()
	tanitim_baslik.text = baslik
	tanitim_aciklama.text = aciklama
	_gorev_metni = gorev
	_uyari_bitir()
	if tanitim_gorev != null:
		tanitim_gorev.text = gorev
	if tanitim_gorev_sayac != null and gorev.is_empty():
		tanitim_gorev_sayac.text = ""
	if not zaten_acik:
		tanitim_ilerleme(0.0, true)
	var ekran: Vector2 = _son_hud_ekran if (_son_hud_ekran.x > 0.0 and _son_hud_ekran.y > 0.0) else size
	var s := minf(ekran.x, ekran.y) if ekran.x > 0.0 and ekran.y > 0.0 else 720.0
	if ekran.x > 0.0 and ekran.y > 0.0:
		var h := Yerlesim.hud(ekran)
		_tanitimi_yerlestir(ekran, h["kutu"].position.x, s)
	skor_kutusu.visible = false  # Kartın arkasında skor kutusu kalmasın; öğreticide skor donmuştur.
	if not zaten_acik:
		_tanitim_metin_alfasi(1.0)
		tanitim.position.y = _tanitim_hedef_y - KART_KAYMA * s
		tanitim.modulate.a = 0.0
		tanitim.visible = true
		_tanitim_tween = create_tween().set_parallel(true)
		_tanitim_tween.tween_property(tanitim, "position:y", _tanitim_hedef_y, KART_ACILIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tanitim_tween.tween_property(tanitim, "modulate:a", 1.0, KART_ACILIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		tanitim.position.y = _tanitim_hedef_y
		tanitim.modulate.a = 1.0
		_tanitim_metin_gecisi_oynat()
	_kademe_gorunurlugu()  # Kart görünür olduktan sonra: kartla çakışan üst alan öğeleri gizlenir.


# Kart açıkken adım geçişinde metin geçişini oynatır (üst etiket/sayaç satırı kaldırıldı, §57 D).
func tanitim_etiketi(_etiket: String, _adim: int) -> void:
	if tanitim.visible:
		_tanitim_metin_gecisi_oynat()


# Tek sürekli ilerleme çubuğunu (0–1) yumuşak tween ile doldurur; anlik=true sıfırlamada doğrudan yazar.
func tanitim_ilerleme(oran: float, anlik := false) -> void:
	if tanitim_ilerleme_cubugu == null:
		return
	var hedef: float = clampf(oran, 0.0, 1.0)
	if anlik or not is_inside_tree():
		if _ilerleme_tween:
			_ilerleme_tween.kill()
		_ilerleme_hedef = hedef
		tanitim_ilerleme_cubugu.oran = hedef
		return
	if is_equal_approx(_ilerleme_hedef, hedef):
		return
	_ilerleme_hedef = hedef
	if _ilerleme_tween:
		_ilerleme_tween.kill()
	_ilerleme_tween = create_tween()
	_ilerleme_tween.tween_property(tanitim_ilerleme_cubugu, "oran", hedef, ILERLEME_GECIS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


# Deneme adımındaki görev şeridinin sağındaki sayacı günceller (ör. "2/4").
func gorev_sayaci(yapilan: int, toplam: int) -> void:
	if tanitim_gorev_sayac == null:
		return
	var artti: bool = yapilan > _gorev_yapilan
	_gorev_yapilan = yapilan
	var tamam: bool = toplam > 0 and yapilan >= toplam
	if tamam != _gorev_tamam:
		_gorev_tamam = tamam
		_gorev_seridini_boya()
	# Tamamlanınca sayı yerine ✓ çizilir (_gorev_tiki_ciz); metin boş kalır.
	tanitim_gorev_sayac.text = "" if tamam else "%d/%d" % [yapilan, toplam]
	tanitim_gorev_sayac.queue_redraw()
	if artti:
		_gorev_sayaci_pop()


# Yeni yön yapılınca sayaç kısa bir "pop" yapar (öğretici cilası, PLAN.md §51).
func _gorev_sayaci_pop() -> void:
	if _gorev_pop_tween:
		_gorev_pop_tween.kill()
	tanitim_gorev_sayac.pivot_offset = tanitim_gorev_sayac.size * 0.5
	tanitim_gorev_sayac.scale = Vector2.ONE * GOREV_POP
	_gorev_pop_tween = create_tween()
	_gorev_pop_tween.tween_property(tanitim_gorev_sayac, "scale", Vector2.ONE, GOREV_POP_SURE)


# Dört yön bitince şerit kalkan rengine yumuşakça geçer; yeni öğreticide vurgu rengine döner.
func _gorev_seridini_boya() -> void:
	if tanitim_gorev_kutusu == null:
		return
	var s := minf(_son_hud_ekran.x, _son_hud_ekran.y) if _son_hud_ekran.x > 0.0 else minf(size.x, size.y)
	tanitim_gorev_kutusu.add_theme_stylebox_override("panel", _gorev_seridi_stili(s))
	if _gorev_tamam:
		tanitim_gorev_kutusu.modulate = Color(1.0, 1.0, 1.0, 0.0)
		create_tween().tween_property(tanitim_gorev_kutusu, "modulate:a", 1.0, GOREV_TAMAM_SURE)
	else:
		tanitim_gorev_kutusu.modulate = Color.WHITE


# Görev tamamlandığında sayacın yerine iki çizgiden ✓ (font karakteri değil).
func _gorev_tiki_ciz() -> void:
	if not _gorev_tamam or tanitim_gorev_sayac == null:
		return
	var b: Vector2 = tanitim_gorev_sayac.size
	var h: float = minf(b.y, b.x) * 0.6
	var sag: Vector2 = Vector2(b.x - h * 0.15, b.y * 0.5 - h * 0.45)
	var dip: Vector2 = Vector2(b.x - h * 0.75, b.y * 0.5 + h * 0.4)
	var sol: Vector2 = dip + Vector2(-h * 0.4, -h * 0.4)
	var kalin: float = maxf(h * 0.16, 2.0)
	var renk: Color = Tema.renk("kalkan")
	tanitim_gorev_sayac.draw_line(sol, dip, renk, kalin, true)
	tanitim_gorev_sayac.draw_line(dip, sag, renk, kalin, true)


func _tanitim_metin_alfasi(alfa: float) -> void:
	for dugum: Control in [tanitim_baslik, tanitim_aciklama, tanitim_gorev_kutusu]:
		if dugum != null:
			dugum.modulate.a = alfa


func _tanitim_metin_gecisi_oynat() -> void:
	if _tanitim_metin_tween:
		_tanitim_metin_tween.kill()
	_tanitim_metin_alfasi(0.0)
	_tanitim_metin_tween = create_tween().set_parallel(true)
	for dugum: Control in [tanitim_baslik, tanitim_aciklama, tanitim_gorev_kutusu]:
		if dugum != null:
			_tanitim_metin_tween.tween_property(dugum, "modulate:a", 1.0, METIN_GECIS)


func tanitim_gizle() -> void:
	if _tanitim_tween:
		_tanitim_tween.kill()
	if _tanitim_metin_tween:
		_tanitim_metin_tween.kill()
	if _ilerleme_tween:
		_ilerleme_tween.kill()
	_ilerleme_hedef = -1.0
	tanitim.visible = false
	tanitim.modulate.a = 1.0
	_tanitim_metin_alfasi(1.0)
	skor_kutusu.visible = true
	_kademe_gorunurlugu()


func tanitim_duraklat(durakla: bool) -> void:
	for tw: Tween in [_tanitim_tween, _tanitim_metin_tween, _ilerleme_tween]:
		if tw and tw.is_valid():
			if durakla:
				tw.pause()
			else:
				tw.play()


# Alt düğmeyi ekranın en altında, ortada gösterir: devam=true "Devam" (dolu), false "Geç" (çerçeveli).
func alt_dugme_goster(devam: bool) -> void:
	if gec_butonu == null:
		return
	_alt_dugme_devam = devam
	gec_butonu.text = tr("OGRETICI_DEVAM" if devam else "OGRETICI_GEC")
	gec_butonu.visible = true
	_gec_yerlestir()


func gec_gizle() -> void:
	if gec_butonu != null:
		gec_butonu.visible = false


# İlk 0,6 sn tuş soluk ve devre dışıdır; kazara dokunuş öğreticiyi geçmesin.
func gec_etkin(etkin: bool) -> void:
	if gec_butonu == null:
		return
	gec_butonu.disabled = not etkin
	gec_butonu.modulate.a = 1.0 if etkin else GEC_PASIF_ALFA


func _gec_yerlestir() -> void:
	if gec_butonu == null or _son_hud.is_empty() or not gec_butonu.visible:
		return
	var ekran: Vector2 = _son_hud_ekran
	var alan: Rect2 = Yerlesim.alt_dugme(ekran)
	gec_butonu.size = alan.size
	gec_butonu.position = alan.position
	_gec_stili(ekran)


func _gec_stili(ekran: Vector2) -> void:
	if gec_butonu == null:
		return
	var s := minf(ekran.x, ekran.y) if ekran.x > 0.0 and ekran.y > 0.0 else 720.0
	var boyut := maxi(roundi(GEC_YAZI * s), 14)
	ArayuzStil.buton(gec_butonu, boyut)
	var kalkan := Tema.renk("kalkan")
	var arka := Tema.renk("arka_plan")
	var kenar_px := maxi(2, roundi(ALT_DUGME_KENAR * s))
	if _alt_dugme_devam:
		for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			gec_butonu.add_theme_color_override(durum, arka)
		gec_butonu.add_theme_stylebox_override("normal", _alt_dugme_kutusu(kalkan, kalkan, kenar_px, boyut))
		gec_butonu.add_theme_stylebox_override("hover", _alt_dugme_kutusu(Color(kalkan, 0.9), kalkan, kenar_px, boyut))
		gec_butonu.add_theme_stylebox_override("pressed", _alt_dugme_kutusu(kalkan.darkened(0.15), kalkan, kenar_px, boyut))
		gec_butonu.add_theme_stylebox_override("hover_pressed", _alt_dugme_kutusu(kalkan.darkened(0.15), kalkan, kenar_px, boyut))
	else:
		for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			gec_butonu.add_theme_color_override(durum, kalkan)
		gec_butonu.add_theme_stylebox_override("normal", _alt_dugme_kutusu(Color(0, 0, 0, 0), kalkan, kenar_px, boyut, false))
		gec_butonu.add_theme_stylebox_override("hover", _alt_dugme_kutusu(Color(kalkan, 0.12), kalkan, kenar_px, boyut, false))
		gec_butonu.add_theme_stylebox_override("pressed", _alt_dugme_kutusu(Color(kalkan, 0.24), kalkan, kenar_px, boyut, false))
		gec_butonu.add_theme_stylebox_override("hover_pressed", _alt_dugme_kutusu(Color(kalkan, 0.24), kalkan, kenar_px, boyut, false))
	gec_butonu.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _alt_dugme_kutusu(zemin: Color, kenar: Color, kenar_px: int, boyut: int, golgeli := true) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = zemin
	kutu.border_color = kenar
	kutu.set_border_width_all(kenar_px)
	kutu.set_corner_radius_all(ArayuzStil.KAPSUL_KOSE)
	kutu.content_margin_left = boyut * ArayuzStil.KAPSUL_YATAY_PAY
	kutu.content_margin_right = boyut * ArayuzStil.KAPSUL_YATAY_PAY
	kutu.content_margin_top = boyut * ArayuzStil.KAPSUL_DIKEY_PAY
	kutu.content_margin_bottom = boyut * ArayuzStil.KAPSUL_DIKEY_PAY
	if golgeli and Tema.parlama:
		kutu.shadow_color = Color(kenar, 0.45)
		kutu.shadow_size = int(boyut * ArayuzStil.KAPSUL_PARLAMA * 0.7)
	return kutu


func sira_sende_goster() -> void:
	tanitim_gizle()
	if _sira_tween:
		_sira_tween.kill()
	sira_sende.text = tr("OGRETICI_SIRA_SENDE")
	sira_sende.pivot_offset = sira_sende.size * 0.5
	sira_sende.scale = Vector2.ONE * 1.4
	sira_sende.modulate.a = 1.0
	sira_sende.visible = true
	_sira_tween = create_tween()
	_sira_tween.tween_property(sira_sende, "scale", Vector2.ONE, SIRA_SENDE_ACILIS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var bekle := maxf(SIRA_SENDE_SURESI - SIRA_SENDE_ACILIS - SIRA_SENDE_KAPANIS, 0.0)
	if bekle > 0.0:
		_sira_tween.tween_interval(bekle)
	_sira_tween.tween_property(sira_sende, "modulate:a", 0.0, SIRA_SENDE_KAPANIS)
	_sira_tween.tween_callback(func(): sira_sende.visible = false)


func sira_sende_gizle() -> void:
	if _sira_tween:
		_sira_tween.kill()
	sira_sende.visible = false
	sira_sende.modulate.a = 1.0
	sira_sende.scale = Vector2.ONE


func _sira_sende_stili() -> void:
	var boy := maxi(_sira_yazi_boyu, 1)
	ArayuzStil.yazi(sira_sende, boy, true, "yazi")


# Çentik/yuvarlak köşe gibi alanlardan kaçınmak için kenar boşlukları (viewport birimi).
func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	offset_left = sol
	offset_top = ust
	offset_right = -sag
	offset_bottom = -alt
	# Boyut değişmeden çentik karşı kenara geçerse resized gelmez; düğmeler arenaya göre yeniden yerleşir.
	if not _son_hud.is_empty() and size.x > 0.0 and size.y > 0.0:
		yerlesimi_uygula(size)


# --- Seri sayacı ve kıl payı (PLAN.md §47) ---

func seri_basamak(basamak: int, katman_esigi: bool = false) -> void:
	seri_gostergesi.basamak_goster(basamak, katman_esigi)


func seri_ilerleme(sayi: int) -> void:
	if seri_gostergesi != null:
		seri_gostergesi.ilerleme_goster(sayi)


func seri_katman_soku() -> void:
	if seri_gostergesi != null:
		seri_gostergesi.katman_soku()


func seri_sifirla(animasyonlu: bool = true) -> void:
	seri_gostergesi.sifirla(animasyonlu)


func kil_payi() -> void:
	# Görev kutusu o an görünüyorsa kıl payı yazısı onun hemen altına düşer (üst üste binmez).
	if _son_hud.has("kil_payi"):
		var kil: Rect2 = _son_hud["kil_payi"]
		var merkez: Vector2 = kil.get_center()
		if gorev_bildirim != null and gorev_bildirim.visible:
			merkez.y = maxf(merkez.y, gorev_bildirim.position.y + gorev_bildirim.size.y + kil.size.y * 0.35)
		seri_gostergesi.kil_merkezi = merkez - seri_gostergesi.position
	seri_gostergesi.kil_payi()


# --- Görev bildirimi (PLAN.md §41) ---

# Görev/başarım tamamlandı: 2 sn'lik ince şerit. Aynı anda birkaç görev biterse sıraya alınır.
func gorev_bildirimi(id: String) -> void:
	if gorev_bildirim == null or id.is_empty():
		return
	gorev_kuyrugu.append(id)
	if gorev_gosterilen.is_empty():
		_gorev_sonraki()


func gorev_bildirimlerini_temizle() -> void:
	if _gorev_tween != null:
		_gorev_tween.kill()
		_gorev_tween = null
	gorev_kuyrugu.clear()
	gorev_gosterilen = ""
	gorev_metni = ""
	_gorev_parcalar = {}
	if gorev_bildirim != null:
		gorev_bildirim.visible = false
		gorev_bildirim.modulate.a = 1.0


func _gorev_sonraki() -> void:
	if gorev_kuyrugu.is_empty():
		gorev_gosterilen = ""
		gorev_metni = ""
		if gorev_bildirim != null:
			gorev_bildirim.visible = false
			gorev_bildirim.modulate.a = 1.0
		return
	gorev_gosterilen = gorev_kuyrugu.pop_front()
	var tanim := Gorevler.bul(gorev_gosterilen)
	var odul: int = int(tanim.get("odul", 0))
	var skin_mi: bool = String(tanim.get("skin", "")) != ""
	var ek: String = tr("ODUL_SKIN") if skin_mi else "+%d" % odul
	var baslik: String = tr(GorevKuyrugu.baslik_anahtari(gorev_gosterilen))
	var ad: String = tr(Gorevler.ceviri_ad(gorev_gosterilen))
	_gorev_parcalar = {"baslik": baslik, "ad": ad, "odul": ek, "skin": skin_mi}
	gorev_metni = "%s · %s · %s" % [baslik, ad, ek]
	gorev_bildirim.visible = true
	gorev_bildirim.modulate.a = 0.0
	_gorev_bildirim_yerlestir()
	gorev_bildirim.queue_redraw()
	_gorev_tween = create_tween()
	_gorev_tween.set_ignore_time_scale(true)
	_gorev_tween.tween_property(gorev_bildirim, "modulate:a", 1.0, GOREV_BILDIRIM_GECIS)
	_gorev_tween.tween_interval(GOREV_BILDIRIM_SURE)
	_gorev_tween.tween_property(gorev_bildirim, "modulate:a", 0.0, GOREV_BILDIRIM_GECIS)
	_gorev_tween.tween_callback(_gorev_sonraki)


# Şerit skor kutusunun hemen altında, sola yaslı; yatayda arena çemberinin solunda kalır.
func _gorev_bildirim_yerlestir() -> void:
	if gorev_bildirim == null or _son_hud.is_empty():
		return
	var ekran: Vector2 = _son_hud_ekran
	var s: float = minf(ekran.x, ekran.y)
	var kutu: Rect2 = _son_hud["kutu"]
	var ara: float = GOREV_SERIT_ARA * s
	var en: float = GOREV_SERIT_EN * s
	if ekran.x >= ekran.y:
		# Yatayda çember sol kenardan hemen sonra başlar: şerit onun solunda kalmalı.
		var daire_sol: float = ekran.x * 0.5 - Arena.DOGMA_ORANI * s
		en = minf(en, maxf(daire_sol - kutu.position.x - ara, 0.12 * s))
	else:
		en = minf(GOREV_SERIT_EN_DIKEY * s, ekran.x - 2.0 * kutu.position.x)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var pay: float = maxf(GOREV_SERIT_PAY * s, 5.0)
	# Kutu içeriği kadar geniş (2026-12-13: sabit genişlik dikeyde gereksiz uzundu); üst sınır yukarıdaki en.
	en = clampf(_gorev_icerik_eni(s), minf(GOREV_KUTU_EN_AZ * s, en), en)
	var boy: float = pay * 2.0 + font.get_height(_gorev_yazi_boyu(GOREV_BASLIK_YAZI, s)) \
		+ font.get_height(_gorev_yazi_boyu(GOREV_AD_YAZI, s))
	boy = maxf(boy, maxf(GOREV_IKON * s, 14.0) + pay * 2.0)
	gorev_bildirim.position = Vector2(kutu.position.x, float(_son_hud.get("kutu_alti", kutu.end.y)) + ara)
	gorev_bildirim.size = Vector2(en, boy)


# Başlık/ad (geniş olanı), tik ikonu ve ödülün tam boy sığdığı kutu eni.
func _gorev_icerik_eni(s: float) -> float:
	if _gorev_parcalar.is_empty():
		return 0.0
	var font: Font = ArayuzStil.BASLIK_FONTU
	var pay: float = maxf(GOREV_SERIT_PAY * s, 5.0)
	var ikon: float = maxf(GOREV_IKON * s, 14.0)
	var ad_boy: int = _gorev_yazi_boyu(GOREV_AD_YAZI, s)
	var metin_en: float = maxf(
		font.get_string_size(String(_gorev_parcalar["baslik"]), HORIZONTAL_ALIGNMENT_LEFT, -1,
			_gorev_yazi_boyu(GOREV_BASLIK_YAZI, s)).x,
		font.get_string_size(String(_gorev_parcalar["ad"]), HORIZONTAL_ALIGNMENT_LEFT, -1, ad_boy).x)
	var odul_en: float = font.get_string_size(String(_gorev_parcalar["odul"]), HORIZONTAL_ALIGNMENT_LEFT, -1,
		ad_boy).x
	if not bool(_gorev_parcalar.get("skin", false)):
		odul_en += font.get_height(ad_boy) * 0.9 + pay * 0.3
	return pay + ikon + pay * 0.8 + metin_en + pay * 0.8 + odul_en + pay


static func _gorev_yazi_boyu(oran: float, s: float) -> int:
	return maxi(roundi(oran * s), 9)


# Bitiş ekranındaki Görev Tamam kutusunun küçüğü: zemin + tik ikonu + başlık/ad + sağda ödül.
func _gorev_bildirim_ciz() -> void:
	if gorev_bildirim == null or not gorev_bildirim.visible or _gorev_parcalar.is_empty():
		return
	var s: float = minf(_son_hud_ekran.x, _son_hud_ekran.y) if _son_hud_ekran.x > 0.0 else 720.0
	var boyut: Vector2 = gorev_bildirim.size
	gorev_bildirim.draw_style_box(GorevKuyrugu.kutu_stili(s), Rect2(Vector2.ZERO, boyut))
	var font: Font = ArayuzStil.BASLIK_FONTU
	var pay: float = maxf(GOREV_SERIT_PAY * s, 5.0)
	var tamam: Color = Tema.renk(GorevKuyrugu.TAMAM_RENK_ANAHTARI)
	var ikon: float = maxf(GOREV_IKON * s, 14.0)
	IkonCizim.ciz(gorev_bildirim, "tik", Vector2(pay + ikon * 0.5, boyut.y * 0.5), ikon * 0.9, tamam)
	# Sağda ödül: "+N" ve küçük mavi ok (skin ödülünde yalnız yazı).
	var odul_boy: int = _gorev_yazi_boyu(GOREV_AD_YAZI, s)
	var odul: String = String(_gorev_parcalar.get("odul", ""))
	var skin_mi: bool = bool(_gorev_parcalar.get("skin", false))
	var ok_boy: float = 0.0 if skin_mi else font.get_height(odul_boy) * 0.9
	var odul_en: float = font.get_string_size(odul, HORIZONTAL_ALIGNMENT_LEFT, -1, odul_boy).x
	var odul_sag: float = boyut.x - pay
	if ok_boy > 0.0:
		MaviOkCizim.ikon_ciz(gorev_bildirim, Vector2(odul_sag - ok_boy * 0.5, boyut.y * 0.5), ok_boy, 0.0)
		odul_sag -= ok_boy + pay * 0.3
	var odul_x: float = odul_sag - odul_en
	gorev_bildirim.draw_string(font, Vector2(odul_x, boyut.y * 0.5 + font.get_ascent(odul_boy) * 0.36), odul,
		HORIZONTAL_ALIGNMENT_LEFT, -1, odul_boy, Tema.renk("rekor"))
	# Ortada başlık ve ad: kalan ene sığdırılır (küçült → "…").
	var x: float = pay + ikon + pay * 0.8
	var en: float = maxf(odul_x - pay * 0.8 - x, 1.0)
	var bs: Dictionary = GorevKuyrugu.sigdir(String(_gorev_parcalar["baslik"]), font,
		_gorev_yazi_boyu(GOREV_BASLIK_YAZI, s), en)
	var ads: Dictionary = GorevKuyrugu.sigdir(String(_gorev_parcalar["ad"]), font,
		_gorev_yazi_boyu(GOREV_AD_YAZI, s), en)
	var baslik_boy: int = int(bs["boy"])
	var ad_boy: int = int(ads["boy"])
	var y: float = pay + font.get_ascent(baslik_boy)
	gorev_bildirim.draw_string(font, Vector2(x, y), String(bs["metin"]), HORIZONTAL_ALIGNMENT_LEFT, -1,
		baslik_boy, tamam)
	y += font.get_descent(baslik_boy) + font.get_ascent(ad_boy)
	gorev_bildirim.draw_string(font, Vector2(x, y), String(ads["metin"]), HORIZONTAL_ALIGNMENT_LEFT, -1,
		ad_boy, Tema.renk("yazi"))


# Öğretici kartının altındaki tek sürekli ilerleme çubuğu (PLAN.md §57 D): 0–1 oran soldan sağa dolar.
class TanitimIlerleme extends Control:
	var oran: float = 0.0:
		set(v):
			oran = clampf(v, 0.0, 1.0)
			queue_redraw()

	func _draw() -> void:
		if size.x <= 0.0 or size.y <= 0.0:
			return
		var r: int = maxi(1, roundi(size.y * 0.5))
		_kapsul_ciz(Rect2(Vector2.ZERO, size), r, Tema.renk("kilavuz"))
		var dolgu_en: float = size.x * oran
		if dolgu_en > 0.5:
			_kapsul_ciz(Rect2(0.0, 0.0, dolgu_en, size.y), r, Tema.renk("kalkan"))

	func _kapsul_ciz(kutu: Rect2, r: int, renk: Color) -> void:
		var stil := StyleBoxFlat.new()
		stil.bg_color = renk
		stil.set_corner_radius_all(r)
		draw_style_box(stil, kutu)


# Zorunlu öğretici adımında yanlış hareket: görev şeridi çekirdek renginde yanar, uyarı metni
# görev yerine yazılır ve kart kısa sallanır; UYARI_SURE sonra görev metni geri gelir (PLAN.md §56).
func ogretici_uyari(metin: String) -> void:
	if tanitim_gorev == null or not tanitim.visible:
		return
	if _uyari_tween:
		_uyari_tween.kill()
	_gorev_uyari = true
	_gorev_seridini_boya()
	tanitim_gorev.text = metin
	var s := minf(_son_hud_ekran.x, _son_hud_ekran.y) if _son_hud_ekran.x > 0.0 else minf(size.x, size.y)
	var x0: float = tanitim.position.x
	var pay := UYARI_SALLANMA * s
	_uyari_tween = create_tween()
	for k: float in [1.0, -1.0, 0.6, -0.6, 0.0]:
		_uyari_tween.tween_property(tanitim, "position:x", x0 + pay * k, 0.05)
	_uyari_tween.tween_interval(UYARI_SURE)
	_uyari_tween.tween_callback(_uyari_bitir)


func uyari_acik() -> bool:
	return _gorev_uyari


func _uyari_bitir() -> void:
	if not _gorev_uyari:
		return
	_gorev_uyari = false
	if tanitim_gorev != null:
		tanitim_gorev.text = _gorev_metni
	_gorev_seridini_boya()


# Oyun içi kısa hatırlatma: çekirdeğin altında belirir, IPUCU_SURE sonra söner.
func ipucu_goster(metin: String) -> void:
	if ipucu == null:
		return
	var ekran: Vector2 = _son_hud_ekran if _son_hud_ekran.x > 0.0 else size
	var s := minf(ekran.x, ekran.y)
	ArayuzStil.yazi(ipucu, maxi(roundi(IPUCU_YAZI * s), 1), true, "vurgu")
	ipucu.text = metin
	ipucu.size = Vector2(ekran.x, IPUCU_YAZI * s * 1.6)
	ipucu.position = Vector2(0.0, ekran.y * 0.5 + IPUCU_ALT * s)
	ipucu.modulate.a = 0.0
	ipucu.visible = true
	if _ipucu_tween:
		_ipucu_tween.kill()
	_ipucu_tween = create_tween()
	_ipucu_tween.tween_property(ipucu, "modulate:a", 1.0, 0.15)
	_ipucu_tween.tween_interval(IPUCU_SURE)
	_ipucu_tween.tween_property(ipucu, "modulate:a", 0.0, 0.3)
	_ipucu_tween.tween_callback(func(): ipucu.visible = false)


func ipucu_gizle() -> void:
	if _ipucu_tween:
		_ipucu_tween.kill()
	if ipucu != null:
		ipucu.visible = false


# --- Yetenek düğmeleri ve kademe göstergesi (spec 2026-12-18 §6.5) ---

func _yetenekleri_kur() -> void:
	# Işık izi düğmelerin altında çizilir; HUD'u kaplar, dokunuşu geçirir.
	kalkan_izi = Control.new()
	kalkan_izi.name = "KalkanIzi"
	kalkan_izi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kalkan_izi.set_anchors_preset(Control.PRESET_FULL_RECT)
	kalkan_izi.draw.connect(_kalkan_izi_ciz)
	add_child(kalkan_izi)
	kademe_gostergesi = KademeGostergesi.new()
	kademe_gostergesi.name = "KademeGostergesi"
	kademe_gostergesi.visible = false
	add_child(kademe_gostergesi)
	# Tuş harfi yalnız klavyeli platformda: masaüstü (pc), editör ve masaüstü web. Karar yalnız platform
	# özelliklerine dayanır: emulate_touch_from_mouse açık olduğu için masaüstünde de
	# is_touchscreen_available() true döner. Telefondaki web (web_android / web_ios) klavyesiz sayılır.
	var web_masaustu: bool = OS.has_feature("web") and not OS.has_feature("web_android") and not OS.has_feature("web_ios")
	var klavyeli: bool = web_masaustu or OS.has_feature("editor") or OS.has_feature("pc")
	for tur: String in ["kalkan", "ulti"]:
		var d := YetenekDugmesi.new()
		d.name = "KalkanDugmesi" if tur == "kalkan" else "UltiDugmesi"
		d.tur = tur
		d.asgari_hedef = Yerlesim.GEC_ASGARI_BOY  # "Geç" ile aynı dokunma hedefi.
		if klavyeli:
			d.tus_harfi = "Q" if tur == "kalkan" else "E"
		add_child(d)
		if tur == "kalkan":
			kalkan_dugmesi = d
		else:
			ulti_dugmesi = d
	el_katmani = Control.new()
	el_katmani.name = "ElIsareti"
	el_katmani.mouse_filter = Control.MOUSE_FILTER_IGNORE
	el_katmani.set_anchors_preset(Control.PRESET_FULL_RECT)
	el_katmani.draw.connect(_el_ciz)
	add_child(el_katmani)
	ulti_ipucu = Label.new()
	ulti_ipucu.name = "UltiIpucu"
	ulti_ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ulti_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ulti_ipucu.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	ulti_ipucu.visible = false
	add_child(ulti_ipucu)


# Düğmeler viewport koordinatında hesaplanır (arena viewport'un ortasında, HUD ise güvenli alan kadar
# kaymış), sonra HUD'un kendi koordinatına çevrilir. Gösterge Yerlesim.hud'un "kademe" alanındadır.
func _yetenekleri_yerlestir(ekran: Vector2, h: Dictionary) -> void:
	if kalkan_dugmesi == null:
		return
	var g: Rect2 = h["kademe"] if h.has("kademe") else Yerlesim.kademe_gostergesi(ekran, h["kutu"], h["duraklat"])
	kademe_gostergesi.position = g.position
	kademe_gostergesi.size = g.size
	# HUD tam ekrana tutturulmuş; güvenli alan kenar boşlukları (offset) çıkarılınca ekran kalır.
	var kayma := Vector2(offset_left, offset_top)
	var vp: Vector2 = ekran + kayma + Vector2(-offset_right, -offset_bottom)
	var arena_alt: float = vp.y * 0.5 + Arena.DOGMA_ORANI * minf(vp.x, vp.y)
	var r: Dictionary = Yerlesim.yetenek_dugmeleri(vp, Rect2(kayma, ekran), arena_alt)
	for tur: String in ["kalkan", "ulti"]:
		var d: YetenekDugmesi = kalkan_dugmesi if tur == "kalkan" else ulti_dugmesi
		var alan: Rect2 = r[tur]
		d.position = alan.position - kayma
		d.size = alan.size
		d.queue_redraw()
	if el_katmani != null:
		el_katmani.queue_redraw()
	_ulti_ipucu_yerlestir()


# Ana oyunda (true, true); Ustalıkta (true, false): kalkan düğmesi var, kademe göstergesi ve ulti yok;
# level ve menüde false. Kademe modu değişince üst alan yeniden dağıtılır.
func yetenekler_gorunur(gorunur: bool, kademe_gorunur: bool = true) -> void:
	if kalkan_dugmesi == null:
		return
	var yeni_kademe: bool = gorunur and kademe_gorunur
	var degisti: bool = yeni_kademe != _kademe_modu
	_yetenek_modu = gorunur
	_kademe_modu = yeni_kademe
	if not gorunur:
		kalkan_dugmesi.durum_ayarla(YetenekDugmesi.Durum.GIZLI, 0.0)
		ulti_dugmesi.durum_ayarla(YetenekDugmesi.Durum.GIZLI, 0.0)
	_kademe_gorunurlugu()
	if degisti and size.x > 0.0 and size.y > 0.0:
		yerlesimi_uygula(size)


# Öğretici kartı açıkken üst alanın kartla çakışan öğeleri gizlenir: kademe göstergesi ve seri sayacı
# (kılpayı yazısı da onun içinde çizilir). Dikey telefonda yetenek düzeninde seri satırı kartın altına
# düşer (Yerlesim.hud); kart kapanınca ikisi de geri gelir.
func _kademe_gorunurlugu() -> void:
	if kademe_gostergesi != null:
		kademe_gostergesi.visible = _kademe_modu and not tanitim.visible
	if seri_gostergesi != null:
		seri_gostergesi.visible = not tanitim.visible


# Duraklatmada düğme ve gösterge animasyonları durur (spec §7).
# Kalkan düğmesinden çekirdeğe ışık izi (spec §7.1). İlerleme oyundan gelir (duraklatmada donar);
# oran 0..1, bitince kalkan_izi_bitir.
func kalkan_izi_ayarla(oran: float) -> void:
	_iz_oran = clampf(oran, 0.0, 1.0)
	if kalkan_izi != null:
		kalkan_izi.queue_redraw()


func kalkan_izi_bitir() -> void:
	_iz_oran = -1.0
	if kalkan_izi != null:
		kalkan_izi.queue_redraw()


func kalkan_izi_aktif() -> bool:
	return _iz_oran >= 0.0


# Düğme merkezinden çekirdeğe (viewport ortası, HUD koordinatında) solan kuyruklu parlak baş.
func _kalkan_izi_ciz() -> void:
	if _iz_oran < 0.0 or kalkan_dugmesi == null:
		return
	var kayma := Vector2(offset_left, offset_top)
	var vp: Vector2 = size + kayma + Vector2(-offset_right, -offset_bottom)
	var bas: Vector2 = kalkan_dugmesi.position + kalkan_dugmesi.size * 0.5
	var son: Vector2 = vp * 0.5 - kayma
	var kalinlik: float = IZ_KALINLIK * minf(size.x, size.y)
	var renk: Color = Tema.renk("yetenek_hazir")
	var kuyruk: float = maxf(_iz_oran - IZ_KUYRUK, 0.0)
	for i in IZ_PARCA:
		var a: float = lerpf(kuyruk, _iz_oran, float(i) / IZ_PARCA)
		var b: float = lerpf(kuyruk, _iz_oran, float(i + 1) / IZ_PARCA)
		var c := Color(renk, renk.a * float(i + 1) / IZ_PARCA)
		kalkan_izi.draw_line(bas.lerp(son, a), bas.lerp(son, b), c, kalinlik, true)
	kalkan_izi.draw_circle(bas.lerp(son, _iz_oran), kalinlik * IZ_BAS_OLCEK, renk)


func yetenekleri_dondur(donuk: bool) -> void:
	for dugum in [kalkan_dugmesi, ulti_dugmesi, kademe_gostergesi]:
		if dugum != null:
			dugum.canli = not donuk


# Her kare (ana oyun ve Ustalık): düğme durumları. Halka varken 4 yük doluysa kalkan düğmesi HAZIR
# (basınca Kurtarıcı patlar, 2026-12-19); yük açıksa KULLANIMDA (yük noktaları), değilse PASIF.
func yetenekleri_guncelle(y: Yetenekler, kalkan_acik: bool, yuk_acik: bool, ulti_acik: bool, halka_var: bool) -> void:
	if kalkan_dugmesi == null or not _yetenek_modu or y == null:
		return
	var D := YetenekDugmesi.Durum
	if not kalkan_acik:
		kalkan_dugmesi.durum_ayarla(D.GIZLI, 0.0)
	elif halka_var:
		if y.patlamaya_hazir():
			kalkan_dugmesi.durum_ayarla(D.HAZIR, 1.0, y.yuk)
		elif yuk_acik:
			kalkan_dugmesi.durum_ayarla(D.KULLANIMDA, 1.0, y.yuk)
		else:
			kalkan_dugmesi.durum_ayarla(D.PASIF, 0.0)
	elif y.kalkan_hakki:
		kalkan_dugmesi.durum_ayarla(D.HAZIR, 1.0)
	else:
		kalkan_dugmesi.durum_ayarla(D.DOLUYOR, y.kalkan_orani())
	if not ulti_acik:
		ulti_dugmesi.durum_ayarla(D.GIZLI, 0.0)
	elif y.ulti_aktif:
		ulti_dugmesi.durum_ayarla(D.KULLANIMDA, y.ulti_kalan / Yetenekler.ULTI_SURE)
	elif y.ulti_orani() >= 1.0:
		ulti_dugmesi.durum_ayarla(D.HAZIR, 1.0)
	else:
		ulti_dugmesi.durum_ayarla(D.DOLUYOR, y.ulti_orani())


# --- Yetenek öğreticisi: el işareti ve ulti ipucu (spec §6.6) ---

# ISARET adımında el verilen düğmeyi ("kalkan" / "ulti") yukarıdan gösterir.
func el_isareti_goster(tur: String) -> void:
	_el_tur = tur
	_el_t = 0.0
	if el_katmani != null:
		el_katmani.queue_redraw()


func el_isareti_gizle() -> void:
	_el_tur = ""
	if el_katmani != null:
		el_katmani.queue_redraw()


func el_isareti_turu() -> String:
	return _el_tur


# Elin basış döngüsü oyunun karesinden ilerler (duraklatmada oyun buraya gelmez, el donar).
func el_isareti_ilerle(delta: float) -> void:
	if _el_tur == "":
		return
	_el_t += delta
	if el_katmani != null:
		el_katmani.queue_redraw()


# Parmak ucunun düğmedeki yeri (HUD koordinatı; el yoksa Vector2.INF).
func el_ucu() -> Vector2:
	var d: YetenekDugmesi = _el_dugmesi()
	if d == null:
		return Vector2.INF
	return d.position + d.size * 0.5 - Vector2(0.0, EL_UC * d.size.x)


func _el_dugmesi() -> YetenekDugmesi:
	if _el_tur == "kalkan":
		return kalkan_dugmesi
	if _el_tur == "ulti":
		return ulti_dugmesi
	return null


func _el_ciz() -> void:
	var d: YetenekDugmesi = _el_dugmesi()
	if d == null:
		return
	# Basınç yumuşak bir dalgayla 0→1→0: el düğmeye iner ve kalkar.
	var basinc: float = 0.5 - 0.5 * cos(TAU * _el_t / EL_PERIYOT)
	ParmakCizim.ciz(el_katmani, el_ucu(), EL_BOY * d.size.x, basinc, 1.0, Tema.renk("yazi"),
		Tema.renk("arka_plan"), EL_EGIM)


# Ulti öğreticisinden sonra baloncuğun üstünde kalıcı ipucu: ilk kopya ya da ulti bitince gizlenir.
func ulti_ipucu_goster(metin: String) -> void:
	if ulti_ipucu == null:
		return
	ulti_ipucu.text = metin
	ulti_ipucu.visible = true
	_ulti_ipucu_yerlestir()


func ulti_ipucu_gizle() -> void:
	if ulti_ipucu != null:
		ulti_ipucu.visible = false


func ulti_ipucu_acik() -> bool:
	return ulti_ipucu != null and ulti_ipucu.visible


# Arena viewport'un ortasında; HUD güvenli alan kadar kaymış (bkz. _kalkan_izi_ciz). Yazının alt kenarı
# baloncuk kenarının biraz üstünde durur.
func _ulti_ipucu_yerlestir() -> void:
	if ulti_ipucu == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var kayma := Vector2(offset_left, offset_top)
	var vp: Vector2 = size + kayma + Vector2(-offset_right, -offset_bottom)
	var s_vp: float = minf(vp.x, vp.y)
	var merkez: Vector2 = vp * 0.5 - kayma
	var balon_r: float = ZamanBaloncugu.BALON_ORANI * Arena.KALKAN_ORANI * s_vp
	var boy: int = maxi(roundi(ULTI_IPUCU_YAZI * s_vp), 1)
	ArayuzStil.yazi(ulti_ipucu, boy, true, "vurgu")
	var yukseklik: float = boy * 1.6
	ulti_ipucu.size = Vector2(size.x, yukseklik)
	ulti_ipucu.position = Vector2(0.0, merkez.y - balon_r - ULTI_IPUCU_PAY * s_vp - yukseklik)

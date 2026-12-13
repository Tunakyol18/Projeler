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
const TANITIM_YUKSEKLIK := 0.3          # Ekran merkezinin bu × S üstünde (Sıra sende ile aynı).
const TANITIM_YUKSEKLIK_DIKEY := 0.4    # Dikeyde kart + "Geç" kalbin üstünde kalsın diye daha yukarı.
const TANITIM_AZAMI_EN := 1.2           # Tanıtım bloğunun azami genişliği (kısa kenar oranı).
const TANITIM_BASLIK_YAZI := 0.085      # Tanıtım başlığı yazı boyu (kısa kenar oranı).
const TANITIM_ACIKLAMA_YAZI_YATAY := 0.04  # Yatayda açıklama yazı boyu (kısa kenar oranı).
const TANITIM_ACIKLAMA_YAZI_DIKEY := 0.05  # Dikeyde açıklama yazı boyu (kısa kenar oranı).
const TANITIM_ARA := 0.25               # Başlık–açıklama arası (başlık boyunun oranı).
const TANITIM_ACILIS := 0.25            # Belirme süresi (sn).
const KART_ZEMIN_ALFA := 0.85           # Kartın arkasındaki koyu zeminin opaklığı.
const KART_ZEMIN_PAYI := 0.35           # Zeminin metin bloğundan taşma payı (başlık boyu oranı).
const KART_ZEMIN_KOSE := 0.05           # Zemin köşe yarıçapı (kısa kenar oranı).
const KART_ZEMIN_KENAR := 0.002         # Zemin ince çerçevesi (kısa kenar oranı).
const UST_OLCEK := 0.82                 # Üst karta kayınca yazıların küçülme oranı (arena görünsün).
const UST_ARA := 0.02                   # Üst kartın duraklat tuşuyla arası (kısa kenar oranı).
const BASLIK_SIGMA := 0.92              # Başlığın kart enine sığma payı.
const GOREV_ARA := 0.35                 # Açıklama ile görev satırı arası (açıklama boyu oranı).
const GEC_EN := 0.34                    # "Geç" tuşu eni (kısa kenar oranı).
const GEC_BOY := 0.09                   # "Geç" tuşu boyu (kısa kenar oranı).
const GEC_ASGARI_BOY := 44.0            # Dokunma hedefi alt sınırı.
const GEC_YAZI := 0.045                 # "Geç" yazı boyu (kısa kenar oranı).
const GEC_ARA := 0.03                   # Kart ile tuş arası (kısa kenar oranı).
const GEC_PASIF_ALFA := 0.45            # İlk 0,6 sn tuşun soluk görünümü.
const SIRA_SENDE_YAZI := 0.09           # "Sıra sende!" yazı boyu (kısa kenar oranı).
const SIRA_SENDE_YUKSEKLIK := 0.3       # Ekran merkezinin bu × S üstünde.
const SIRA_SENDE_ACILIS := 0.25
const SIRA_SENDE_KAPANIS := 0.25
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
const SAVURMA_DUGME_YARICAP := 0.055  # Savurma düğmesi yarıçapı / kısa kenar.

@onready var skor_kutusu: SkorKutusu = $SkorKutusu
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var geri_sayim: Label = $GeriSayim
@onready var saldiri_duyurusu: SaldiriDuyurusu = $SaldiriDuyurusu
@onready var tanitim: Control = $Tanitim
@onready var tanitim_baslik: Label = $Tanitim/TanitimBaslik
@onready var tanitim_aciklama: Label = $Tanitim/TanitimAciklama
@onready var sira_sende: Label = $SiraSende

var seviye_cizgisi: SeviyeCizgisi  # Bölümde skor kutusunun yerine; ana oyunda gizli.
var kenar_uyarisi_cizimi: KenarUyarisi  # Boss'un son aşamasında ekran kenarı çerçevesi.
var saldiri_adi: Label:
	get:
		return saldiri_duyurusu.etiket if saldiri_duyurusu != null else null
var mavi_bildirim: Control
var tanitim_zemini: Panel
var tanitim_gorev: Label
var gec_butonu: Button
var _tanitim_ust := false
var _gec_kart_altinda := false
var _tanitim_tween: Tween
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
var esya_cubugu: EsyaCubugu            # Oyun başı eşya düğmeleri (kodla eklenir, §43).
var savurma_dugmesi: SavurmaDugmesi    # Sol alttaki Kalkan savurması yetenek düğmesi (2026-12-13).
var seri_gostergesi: SeriGostergesi    # Sağ üstte seri sayacı ve kıl payı yazısı (§47).
var _esya_idleri: Array[String] = []   # Çubukta gösterilen eşyalar (yerleşim yenilenince tekrar çizilir).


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
	kenar_uyarisi_cizimi = KenarUyarisi.new()
	kenar_uyarisi_cizimi.name = "KenarUyarisi"
	kenar_uyarisi_cizimi.visible = false
	add_child(kenar_uyarisi_cizimi)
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
	esya_cubugu = EsyaCubugu.new()
	esya_cubugu.name = "EsyaCubugu"
	add_child(esya_cubugu)
	savurma_dugmesi = SavurmaDugmesi.new()
	savurma_dugmesi.name = "SavurmaDugmesi"
	add_child(savurma_dugmesi)
	seri_gostergesi = SeriGostergesi.new()
	seri_gostergesi.name = "SeriGostergesi"
	add_child(seri_gostergesi)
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
		_tanitimi_yerlestir(ekran, h["kutu"].position.x, minf(ekran.x, ekran.y), _tanitim_ust)
	duraklat_butonu.queue_redraw()
	if mavi_bildirim != null:
		mavi_bildirim.queue_redraw()
	if gorev_bildirim != null:
		gorev_bildirim.queue_redraw()
	if seri_gostergesi != null:
		seri_gostergesi.queue_redraw()
	if gec_butonu != null:
		gec_butonu.text = tr("OGRETICI_GEC")
		_gec_stili(_son_hud_ekran)


# Tanıtım kartının arkasındaki koyu zemin, görev satırı ve "Geç" tuşu (tasarım §5.1).
func tanitim_zeminini_kur() -> void:
	tanitim_zemini = Panel.new()
	tanitim_zemini.name = "TanitimZemini"
	tanitim_zemini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim.add_child(tanitim_zemini)
	tanitim.move_child(tanitim_zemini, 0)
	tanitim_gorev = Label.new()
	tanitim_gorev.name = "TanitimGorev"
	tanitim_gorev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tanitim_gorev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_gorev.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tanitim.add_child(tanitim_gorev)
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
	var h := Yerlesim.hud(ekran)
	_son_hud = h
	var kutu: Rect2 = h["kutu"]
	skor_kutusu.position = kutu.position
	skor_kutusu.size = kutu.size
	_seviye_cizgisi_yerlestir()
	if kenar_uyarisi_cizimi != null:
		kenar_uyarisi_cizimi.position = Vector2.ZERO
		kenar_uyarisi_cizimi.size = ekran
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
	var s := minf(ekran.x, ekran.y)
	var yatay := ekran.x >= ekran.y
	var baslik_boy := roundi(TANITIM_BASLIK_YAZI * s)
	var aciklama_boy := roundi((TANITIM_ACIKLAMA_YAZI_YATAY if yatay else TANITIM_ACIKLAMA_YAZI_DIKEY) * s)
	if baslik_boy != _tanitim_baslik_boyu or aciklama_boy != _tanitim_aciklama_boyu:
		_tanitim_baslik_boyu = baslik_boy
		_tanitim_aciklama_boyu = aciklama_boy
		_tanitim_stili()
	_tanitimi_yerlestir(ekran, kutu.position.x, s, _tanitim_ust)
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
	_savurma_dugmesi_yerlestir(ekran, kutu.position.x, s)
	_gec_yerlestir()
	# Eşya çubuğu görünürse yeni boyuta göre yeniden yerleşir.
	if esya_cubugu != null and not _esya_idleri.is_empty():
		esya_cubugu.goster(_esya_idleri, ekran, Rect2(Vector2.ZERO, ekran))


# Kartı, metinleri ve zemini yerleştirir; ust true ise arena görünsün diye üst kısma yerleşir.
func _tanitimi_yerlestir(ekran: Vector2, kenar: float, s: float, ust := false) -> void:
	_tanitim_ust = ust
	var yatay := ekran.x >= ekran.y
	var en := minf(ekran.x - 2.0 * kenar, TANITIM_AZAMI_EN * s)
	var olcek := UST_OLCEK if ust else 1.0
	var baslik_boy := maxi(roundi(TANITIM_BASLIK_YAZI * olcek * s), 1)
	var aciklama_taban := TANITIM_ACIKLAMA_YAZI_YATAY if yatay else TANITIM_ACIKLAMA_YAZI_DIKEY
	var aciklama_boy := maxi(roundi(aciklama_taban * olcek * s), 1)
	_egik_baslik_stili(tanitim_baslik, baslik_boy)
	ArayuzStil.yazi(tanitim_aciklama, aciklama_boy, false, "yazi")
	if tanitim_gorev != null:
		ArayuzStil.yazi(tanitim_gorev, aciklama_boy, true, "vurgu")
	# Uzun başlık (ör. "Önce Parlayanı Karşıla") kart enine sığsın.
	if not tanitim_baslik.text.is_empty():
		var font_baslik: Font = tanitim_baslik.get_theme_font("font")
		var olcu := font_baslik.get_string_size(tanitim_baslik.text, HORIZONTAL_ALIGNMENT_LEFT, -1, baslik_boy)
		var sinir := en * BASLIK_SIGMA
		if olcu.x > sinir and olcu.x > 0.0:
			baslik_boy = maxi(roundi(float(baslik_boy) * sinir / olcu.x), 12)
			_egik_baslik_stili(tanitim_baslik, baslik_boy)
	var baslik_h := maxf(tanitim_baslik.get_minimum_size().y, baslik_boy * 1.2)
	tanitim_baslik.position = Vector2.ZERO
	tanitim_baslik.size = Vector2(en, baslik_h)
	var ara := baslik_boy * TANITIM_ARA
	tanitim_aciklama.position = Vector2(0.0, baslik_h + ara)
	tanitim_aciklama.size = Vector2(en, 0.0)
	var aciklama_h := maxf(tanitim_aciklama.get_minimum_size().y, float(aciklama_boy) * 1.3)
	tanitim_aciklama.size = Vector2(en, aciklama_h)
	var toplam_h := baslik_h + ara + aciklama_h
	if tanitim_gorev != null:
		var gorev_metni: bool = not tanitim_gorev.text.is_empty()
		if gorev_metni:
			tanitim_gorev.position = Vector2(0.0, toplam_h + float(aciklama_boy) * GOREV_ARA)
			tanitim_gorev.size = Vector2(en, 0.0)
			var gorev_h := maxf(tanitim_gorev.get_minimum_size().y, float(aciklama_boy) * 1.3)
			tanitim_gorev.size = Vector2(en, gorev_h)
			toplam_h += float(aciklama_boy) * GOREV_ARA + gorev_h
		tanitim_gorev.visible = gorev_metni
	tanitim.size = Vector2(en, toplam_h)
	var y := ekran.y * 0.5 - (TANITIM_YUKSEKLIK if yatay else TANITIM_YUKSEKLIK_DIKEY) * s - toplam_h * 0.5
	# "Geç" kartın altına geleceği için kart + tuş bloğu kalkanın üstünde kalsın (kalp görünsün).
	if not ust:
		var blok_alt := y + toplam_h + GEC_ARA * s + maxf(GEC_BOY * s, GEC_ASGARI_BOY)
		var blok_sinir := ekran.y * 0.5 - Arena.KALP_ORANI * s - GEC_ARA * s
		if blok_alt > blok_sinir:
			y = maxf(y - (blok_alt - blok_sinir), kenar)
	if ust:
		y = kenar
		# Kart duraklat tuşunun hizasına geliyorsa (dar ekran) tuşun altına in.
		if _son_hud.has("duraklat"):
			var duraklat: Rect2 = _son_hud["duraklat"]
			if ekran.x * 0.5 + en * 0.5 > duraklat.position.x:
				y = maxf(kenar, duraklat.end.y + UST_ARA * s)
	tanitim.position = Vector2((ekran.x - en) * 0.5, y)
	if tanitim_zemini != null:
		var pay := float(baslik_boy) * KART_ZEMIN_PAYI
		tanitim_zemini.position = Vector2(-pay, -pay)
		tanitim_zemini.size = Vector2(en + pay * 2.0, toplam_h + pay * 2.0)
		tanitim_zemini.add_theme_stylebox_override("panel", _kart_zemini_stili(s))


func _kart_zemini_stili(s: float) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(Tema.renk("arka_plan"), KART_ZEMIN_ALFA)
	kutu.border_color = Color(Tema.renk("kilavuz"), 0.5)
	kutu.set_border_width_all(maxi(1, roundi(KART_ZEMIN_KENAR * s)))
	kutu.set_corner_radius_all(maxi(2, roundi(KART_ZEMIN_KOSE * s)))
	return kutu


func skor_goster(skor: int) -> void:
	skor_kutusu.skor_goster(skor, Kayit.rekor)
	if seviye_cizgisi != null:
		seviye_cizgisi.visible = false
	if kenar_uyarisi_cizimi != null:
		kenar_uyarisi_cizimi.guc = 0.0
	if not tanitim.visible:
		skor_kutusu.visible = true


# Hız oku kademesi (1–4); sesli ise yükselişte kademe sesi ve parlama.
func hiz_kademesi(kademe: int, sesli: bool) -> void:
	skor_kutusu.hiz_oku.kademe_ayarla(kademe, sesli)


# Bölümde skor kutusu gizlenir, yerine seviye çizgisi gelir (tasarım §8).
func bolumde_goster(seviye_sayisi: int, boss: bool) -> void:
	skor_kutusu.bolumde_goster()
	skor_kutusu.visible = false
	if seviye_cizgisi == null:
		return
	seviye_cizgisi.seviye_sayisi = seviye_sayisi
	seviye_cizgisi.boss = boss
	seviye_cizgisi.seviye = 0
	seviye_cizgisi.ilerleme = 0.0
	seviye_cizgisi.boss_hasar = 0.0
	seviye_cizgisi.kirilma = 0.0
	seviye_cizgisi.visible = true
	if kenar_uyarisi_cizimi != null:
		kenar_uyarisi_cizimi.guc = 0.0
	_seviye_cizgisi_yerlestir()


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


# Boss'un son aşamasında ekran kenarlarında titreyen çerçeve (0 = kapalı).
func kenar_uyarisi(guc: float) -> void:
	if kenar_uyarisi_cizimi != null:
		kenar_uyarisi_cizimi.guc = clampf(guc, 0.0, 1.0)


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


func duraklat_butonu_goster(goster: bool) -> void:
	duraklat_butonu.visible = goster
	_process_guncelle()


# --- Oyun başı eşya düğmeleri (PLAN.md §43) ---

# Sahip olunan başlangıç eşyalarının düğmelerini gösterir (yerleşim HUD'un boyutuna göre).
func esya_cubugu_goster(idler: Array[String]) -> void:
	if esya_cubugu == null:
		return
	_esya_idleri = idler.duplicate()
	var ekran: Vector2 = _son_hud_ekran if _son_hud_ekran.x > 0.0 and _son_hud_ekran.y > 0.0 else size
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	esya_cubugu.position = Vector2.ZERO
	esya_cubugu.goster(_esya_idleri, ekran, Rect2(Vector2.ZERO, ekran))


func esya_cubugu_gizle() -> void:
	_esya_idleri = []
	if esya_cubugu != null:
		esya_cubugu.gizle()


# Pencerenin kalan süresi (0..1): düğmelerin altındaki ince çubuk.
func esya_cubugu_kalan_orani(oran: float) -> void:
	if esya_cubugu != null:
		esya_cubugu.kalan_orani(oran)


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
	if kenar_uyarisi_cizimi != null:
		kenar_uyarisi_cizimi.guc = 0.0
	skor_kutusu.visible = true
	saldiri_duyurusu.gizle()
	tanitim_gizle()
	sira_sende_gizle()
	_mavi_bildirim_gizle()
	gorev_bildirimlerini_temizle()
	esya_cubugu_gizle()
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
	var y: float = kutu.end.y + 0.018 * s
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


func _tanitim_stili() -> void:
	_egik_baslik_stili(tanitim_baslik, _tanitim_baslik_boyu)
	ArayuzStil.yazi(tanitim_aciklama, maxi(_tanitim_aciklama_boyu, 1), false, "yazi")
	if tanitim_gorev != null:
		ArayuzStil.yazi(tanitim_gorev, maxi(_tanitim_aciklama_boyu, 1), true, "vurgu")


# İlk kez görülen saldırı, tam kalkan ya da temel öğretici kartı (PLAN.md §26, tasarım §5.1).
# Kart süreyle kapanmaz; "Geç" tuşu ilerletir. gorev doluysa açıklamanın altında ikinci satır olur;
# ust true ise kart arena görünsün diye ekranın üst kısmına yerleşir.
func tanitim_goster(baslik: String, aciklama: String, gorev := "", ust := false) -> void:
	if _tanitim_tween:
		_tanitim_tween.kill()
	tanitim_baslik.text = baslik
	tanitim_aciklama.text = aciklama
	if tanitim_gorev != null:
		tanitim_gorev.text = gorev
	var ekran: Vector2 = _son_hud_ekran if (_son_hud_ekran.x > 0.0 and _son_hud_ekran.y > 0.0) else size
	if ekran.x > 0.0 and ekran.y > 0.0:
		var h := Yerlesim.hud(ekran)
		_tanitimi_yerlestir(ekran, h["kutu"].position.x, minf(ekran.x, ekran.y), ust)
	tanitim.modulate.a = 0.0
	tanitim.visible = true
	skor_kutusu.visible = false  # Kartın arkasında skor kutusu kalmasın; öğreticide skor donmuştur.
	_tanitim_tween = create_tween()
	_tanitim_tween.tween_property(tanitim, "modulate:a", 1.0, TANITIM_ACILIS)


func tanitim_gizle() -> void:
	if _tanitim_tween:
		_tanitim_tween.kill()
	tanitim.visible = false
	tanitim.modulate.a = 1.0
	skor_kutusu.visible = true


func tanitim_duraklat(durakla: bool) -> void:
	if _tanitim_tween and _tanitim_tween.is_valid():
		if durakla:
			_tanitim_tween.pause()
		else:
			_tanitim_tween.play()


# "Geç" tuşunu gösterir: kart_altinda ise kartın hemen altında, değilse ekranın altında (güvenli alan içinde).
func gec_goster(kart_altinda: bool) -> void:
	if gec_butonu == null:
		return
	_gec_kart_altinda = kart_altinda
	gec_butonu.text = tr("OGRETICI_GEC")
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
	var s := minf(ekran.x, ekran.y)
	var kenar: float = Yerlesim.HUD_KENAR * s
	var en := minf(GEC_EN * s, ekran.x - 2.0 * kenar)
	var boy := maxf(GEC_BOY * s, GEC_ASGARI_BOY)
	gec_butonu.size = Vector2(en, boy)
	var x := (ekran.x - en) * 0.5
	var y: float
	if _gec_kart_altinda:
		y = tanitim.position.y + tanitim.size.y + GEC_ARA * s
		var alt_sinir: float = ekran.y - kenar - boy
		y = minf(y, alt_sinir)
	else:
		var telefon: bool = bool(_son_hud.get("telefon", false))
		var alt: float = kenar + (Yerlesim.TELEFON_ALT * s if telefon else 0.0)
		y = ekran.y - alt - boy
	gec_butonu.position = Vector2(x, maxf(y, kenar))
	_gec_stili(ekran)


func _gec_stili(ekran: Vector2) -> void:
	if gec_butonu == null:
		return
	var s := minf(ekran.x, ekran.y) if ekran.x > 0.0 and ekran.y > 0.0 else 720.0
	ArayuzStil.vurgulu_buton(gec_butonu, maxi(roundi(GEC_YAZI * s), 14))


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
	var bekle := maxf(Ogretici.SIRA_SENDE_SURESI - SIRA_SENDE_ACILIS - SIRA_SENDE_KAPANIS, 0.0)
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
	gorev_bildirim.position = Vector2(kutu.position.x, kutu.end.y + ara)
	gorev_bildirim.size = Vector2(en, boy)


# Savurma düğmesi sol alt köşede, skor kutusuyla aynı kenar boşluğunda (güvenli alan içinde).
func _savurma_dugmesi_yerlestir(ekran: Vector2, kenar: float, s: float) -> void:
	if savurma_dugmesi == null:
		return
	var r: float = SAVURMA_DUGME_YARICAP * s
	savurma_dugmesi.position = Vector2.ZERO
	savurma_dugmesi.size = ekran
	savurma_dugmesi.yerlestir(Vector2(kenar + r, ekran.y - kenar - r), r)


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

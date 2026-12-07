extends Control

# Oyun sırasındaki gösterge (PLAN.md §19): sol üstte skor kutusu (skor | rekor, hız oku), sağ üstte
# duraklat butonu, sol altta yetenekler (ayna, halka; dokunulmaz), kutunun altında kayan saldırı adı,
# ortada geri sayım. Yerler Yerlesim.hud'dan,
# HUD'un (güvenli alan içindeki) boyutuna göre; boyut değişince yeniden yerleşir.

signal duraklat_istendi

# Saldırı adı: sol dışarıdan kutunun sol hizasına gelir, durur, yine sola ekrandan çıkar (sn).
const AD_GELIS := 0.28
const AD_DURUS := 1.4
const AD_GIDIS := 0.35
const AD_YAZI := 0.046          # Yazı boyu, kısa kenarın oranı.
const AD_HARF_ARALIGI := 0.14   # Harf aralığı, yazı boyunun oranı.
const AD_EGIM := 0.22           # Eğik yazı: harfin üstü boyunun bu oranı kadar sağa yatar.
const OGRETICI_YAZI_YATAY := 0.032  # Yatayda öğretici yazı boyu (kısa kenar oranı).
const OGRETICI_YAZI_DIKEY := 0.046  # Dikeyde daha büyük öğretici yazı boyu (kısa kenar oranı).
const OGRETICI_EN_YATAY := 0.44     # Yatayda sol sütun eni (yukarıdan gelen okların yolundan uzak).
const OGRETICI_ARA := 0.35          # Saldırı adı taban çizgisinin bu × ad yazı boyu altında.
const OGRETICI_ACILIS := 0.25       # Belirme süresi (sn).
const OGRETICI_KAPANIS := 0.3       # Kaybolma süresi (sn).

@onready var skor_kutusu: SkorKutusu = $SkorKutusu
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var yetenekler: YetenekGostergesi = $YetenekGostergesi
@onready var geri_sayim: Label = $GeriSayim
@onready var saldiri_adi: Label = $SaldiriAdi
@onready var ogretici_yazisi: Label = $OgreticiYazisi

var _ad_tween: Tween
var _ad_yazi_boyu := 0
var _ogretici_tween: Tween
var _ogretici_yazi_boyu := 0


func _ready() -> void:
	stil_uygula()
	geri_sayim.visible = false
	saldiri_adi.visible = false
	ogretici_yazisi.visible = false
	ogretici_yazisi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ogretici_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	duraklat_butonu.pressed.connect(duraklat_istendi.emit)
	resized.connect(func(): yerlesimi_uygula(size))
	yerlesimi_uygula(size)


func stil_uygula() -> void:
	skor_kutusu.stil_uygula()
	ArayuzStil.yazi(geri_sayim, 160, true)
	_ad_stili()
	_ogretici_stili()
	duraklat_butonu.queue_redraw()
	yetenekler.queue_redraw()


# Göstergeleri ekrana yerleştirir (ekran = HUD'un boyutu).
func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	var h := Yerlesim.hud(ekran)
	var kutu: Rect2 = h["kutu"]
	skor_kutusu.position = kutu.position
	skor_kutusu.size = kutu.size
	var duraklat: Rect2 = h["duraklat"]
	duraklat_butonu.position = duraklat.position
	duraklat_butonu.size = duraklat.size
	var yetenek: Rect2 = h["yetenek"]
	yetenekler.position = yetenek.position
	yetenekler.size = yetenek.size
	var boy := roundi(AD_YAZI * minf(ekran.x, ekran.y))
	if boy != _ad_yazi_boyu:
		_ad_yazi_boyu = boy
		_ad_stili()
	# ad_y yazının taban çizgisi; etiketin üstü yaklaşık bir yazı boyu yukarıda.
	saldiri_adi.position.y = h["ad_y"] - boy
	saldiri_adi.size = Vector2.ZERO  # Metne göre kendini boyutlar.
	var s := minf(ekran.x, ekran.y)
	var yatay := ekran.x >= ekran.y
	var ogretici_boy := roundi((OGRETICI_YAZI_YATAY if yatay else OGRETICI_YAZI_DIKEY) * s)
	if ogretici_boy != _ogretici_yazi_boyu:
		_ogretici_yazi_boyu = ogretici_boy
		_ogretici_stili()
	var ogretici_en := OGRETICI_EN_YATAY * s if yatay else maxf(ekran.x - 2.0 * kutu.position.x, s * 0.5)
	ogretici_yazisi.position = Vector2(kutu.position.x, h["ad_y"] + boy * OGRETICI_ARA)
	ogretici_yazisi.size = Vector2(ogretici_en, 0.0)


func skor_goster(skor: int) -> void:
	skor_kutusu.skor_goster(skor, Kayit.rekor)


# Hız oku kademesi (1–4); sesli ise yükselişte kademe sesi ve parlama.
func hiz_kademesi(kademe: int, sesli: bool) -> void:
	skor_kutusu.hiz_oku.kademe_ayarla(kademe, sesli)


# Bölümde kutuda rekor ve skor yerine "–" (PLAN.md §20).
func bolumde_goster() -> void:
	skor_kutusu.bolumde_goster()


func duraklat_butonu_goster(goster: bool) -> void:
	duraklat_butonu.visible = goster
	yetenekler.visible = goster


# Sol alttaki yetenekler: ayna "hazir"/"acik"/"yok", açıkken kalan süre oranı, halka var mı.
func yetenekleri_goster(ayna: String, kalan_oran: float, halka: bool) -> void:
	yetenekler.goster(ayna, kalan_oran, halka)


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
	if _ad_tween:
		_ad_tween.kill()
	saldiri_adi.visible = false
	if _ogretici_tween:
		_ogretici_tween.kill()
	ogretici_yazisi.visible = false
	ogretici_yazisi.modulate.a = 1.0


# Saldırı başlarken adı: sol dışarıdan kutunun sol hizasına yavaşlayarak gelir, durur, hızlanarak
# yine sola ekrandan çıkar (kullanıcı, 2026-12-07). Yeni ad gelirse eskisi kesilir.
func saldiri_adi_goster(metin: String) -> void:
	if _ad_tween:
		_ad_tween.kill()
	saldiri_adi.text = metin
	saldiri_adi.size = Vector2.ZERO
	saldiri_adi.position.x = -saldiri_adi.size.x
	saldiri_adi.visible = true
	var hedef: float = Yerlesim.hud(size)["kutu"].position.x
	_ad_tween = create_tween()
	_ad_tween.tween_property(saldiri_adi, "position:x", hedef, AD_GELIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_ad_tween.tween_interval(AD_DURUS)
	_ad_tween.tween_property(saldiri_adi, "position:x", -saldiri_adi.size.x, AD_GIDIS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_ad_tween.tween_callback(func(): saldiri_adi.visible = false)


func _ad_stili() -> void:
	var boy := maxi(_ad_yazi_boyu, 1)
	ArayuzStil.yazi(saldiri_adi, boy, true)
	var yazi_tipi := FontVariation.new()
	yazi_tipi.base_font = ArayuzStil.BASLIK_FONTU
	yazi_tipi.spacing_glyph = roundi(boy * AD_HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, AD_EGIM), Vector2(0.0, 1.0), Vector2.ZERO)  # Godot bunu devrik uygular: x yataylığı y ile kayar.
	saldiri_adi.add_theme_font_override("font", yazi_tipi)


func ogretici_goster(metin: String, sure := 0.0) -> void:
	if _ogretici_tween:
		_ogretici_tween.kill()
	ogretici_yazisi.text = metin
	ogretici_yazisi.modulate.a = 0.0
	ogretici_yazisi.visible = true
	_ogretici_tween = create_tween()
	_ogretici_tween.tween_property(ogretici_yazisi, "modulate:a", 1.0, OGRETICI_ACILIS)
	if sure > 0.0:
		_ogretici_tween.tween_interval(sure)
		_ogretici_tween.tween_property(ogretici_yazisi, "modulate:a", 0.0, OGRETICI_KAPANIS)
		_ogretici_tween.tween_callback(func(): ogretici_yazisi.visible = false)


func ogretici_gizle() -> void:
	if _ogretici_tween:
		_ogretici_tween.kill()
	if not ogretici_yazisi.visible:
		return
	_ogretici_tween = create_tween()
	_ogretici_tween.tween_property(ogretici_yazisi, "modulate:a", 0.0, OGRETICI_KAPANIS)
	_ogretici_tween.tween_callback(func(): ogretici_yazisi.visible = false)


func _ogretici_stili() -> void:
	var boy := maxi(_ogretici_yazi_boyu, 1)
	ArayuzStil.yazi(ogretici_yazisi, boy, false, "yazi")

# Çentik/yuvarlak köşe gibi alanlardan kaçınmak için kenar boşlukları (viewport birimi).
func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	offset_left = sol
	offset_top = ust
	offset_right = -sag
	offset_bottom = -alt

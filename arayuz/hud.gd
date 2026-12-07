extends Control

# Oyun sırasındaki gösterge (PLAN.md §19, §26): sol üstte skor kutusu (skor | rekor, hız oku), sağ üstte
# duraklat butonu, sol altta yetenekler (ayna, halka; dokunulmaz), kutunun altında kayan saldırı adı,
# ortada tanıtım kartı / "Sıra sende!" / geri sayım. Yerler Yerlesim.hud'dan, HUD'un (güvenli alan
# içindeki) boyutuna göre; boyut değişince yeniden yerleşir.

signal duraklat_istendi

# Saldırı adı: sol dışarıdan kutunun sol hizasına gelir, durur, yine sola ekrandan çıkar (sn).
const AD_GELIS := 0.28
const AD_DURUS := 1.4
const AD_GIDIS := 0.35
const AD_YAZI := 0.046          # Yazı boyu, kısa kenarın oranı.
const AD_HARF_ARALIGI := 0.14   # Harf aralığı, yazı boyunun oranı.
const AD_EGIM := 0.22           # Eğik yazı: harfin üstü boyunun bu oranı kadar sağa yatar.
const TANITIM_YUKSEKLIK := 0.3          # Ekran merkezinin bu × S üstünde (Sıra sende ile aynı).
const TANITIM_AZAMI_EN := 1.2           # Tanıtım bloğunun azami genişliği (kısa kenar oranı).
const TANITIM_BASLIK_YAZI := 0.085      # Tanıtım başlığı yazı boyu (kısa kenar oranı).
const TANITIM_ACIKLAMA_YAZI_YATAY := 0.04  # Yatayda açıklama yazı boyu (kısa kenar oranı).
const TANITIM_ACIKLAMA_YAZI_DIKEY := 0.05  # Dikeyde açıklama yazı boyu (kısa kenar oranı).
const TANITIM_ARA := 0.25               # Başlık–açıklama arası (başlık boyunun oranı).
const TANITIM_ACILIS := 0.25            # Belirme süresi (sn).
const TANITIM_KAPANIS := 0.3            # Kaybolma süresi (sn).
const SIRA_SENDE_YAZI := 0.09           # "Sıra sende!" yazı boyu (kısa kenar oranı).
const SIRA_SENDE_YUKSEKLIK := 0.3       # Ekran merkezinin bu × S üstünde.
const SIRA_SENDE_ACILIS := 0.25
const SIRA_SENDE_KAPANIS := 0.25

@onready var skor_kutusu: SkorKutusu = $SkorKutusu
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var yetenekler: YetenekGostergesi = $YetenekGostergesi
@onready var geri_sayim: Label = $GeriSayim
@onready var saldiri_adi: Label = $SaldiriAdi
@onready var tanitim: Control = $Tanitim
@onready var tanitim_baslik: Label = $Tanitim/TanitimBaslik
@onready var tanitim_aciklama: Label = $Tanitim/TanitimAciklama
@onready var sira_sende: Label = $SiraSende

var _ad_tween: Tween
var _ad_yazi_boyu := 0
var _tanitim_tween: Tween
var _tanitim_baslik_boyu := 0
var _tanitim_aciklama_boyu := 0
var _sira_tween: Tween
var _sira_yazi_boyu := 0


func _ready() -> void:
	stil_uygula()
	geri_sayim.visible = false
	saldiri_adi.visible = false
	tanitim.visible = false
	tanitim_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tanitim_aciklama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sira_sende.visible = false
	duraklat_butonu.pressed.connect(duraklat_istendi.emit)
	resized.connect(func(): yerlesimi_uygula(size))
	yerlesimi_uygula(size)


func stil_uygula() -> void:
	skor_kutusu.stil_uygula()
	ArayuzStil.yazi(geri_sayim, 160, true)
	_ad_stili()
	_tanitim_stili()
	_sira_sende_stili()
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
	var s := minf(ekran.x, ekran.y)
	var boy := roundi(AD_YAZI * s)
	if boy != _ad_yazi_boyu:
		_ad_yazi_boyu = boy
		_ad_stili()
	# ad_y yazının taban çizgisi; etiketin üstü yaklaşık bir yazı boyu yukarıda.
	saldiri_adi.position.y = h["ad_y"] - boy
	saldiri_adi.size = Vector2.ZERO  # Metne göre kendini boyutlar.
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


func _tanitimi_yerlestir(ekran: Vector2, kenar: float, s: float) -> void:
	var en := minf(ekran.x - 2.0 * kenar, TANITIM_AZAMI_EN * s)
	var baslik_boy := maxi(_tanitim_baslik_boyu, 1)
	var baslik_h := maxf(tanitim_baslik.get_minimum_size().y, baslik_boy * 1.2)
	tanitim_baslik.position = Vector2.ZERO
	tanitim_baslik.size = Vector2(en, baslik_h)
	var ara := baslik_boy * TANITIM_ARA
	tanitim_aciklama.position = Vector2(0.0, baslik_h + ara)
	tanitim_aciklama.size = Vector2(en, 0.0)
	var aciklama_h := maxf(tanitim_aciklama.get_minimum_size().y, float(maxi(_tanitim_aciklama_boyu, 1)) * 1.3)
	tanitim_aciklama.size = Vector2(en, aciklama_h)
	var toplam_h := baslik_h + ara + aciklama_h
	tanitim.size = Vector2(en, toplam_h)
	tanitim.position = Vector2((ekran.x - en) * 0.5, ekran.y * 0.5 - TANITIM_YUKSEKLIK * s - toplam_h * 0.5)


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


func yetenek_vurgusu(deger: float) -> void:
	yetenekler.vurgu = deger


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
	tanitim_gizle()
	sira_sende_gizle()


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


func _egik_baslik_stili(etiket: Label, boy: int) -> void:
	var b := maxi(boy, 1)
	ArayuzStil.yazi(etiket, b, true)
	var yazi_tipi := FontVariation.new()
	yazi_tipi.base_font = ArayuzStil.BASLIK_FONTU
	yazi_tipi.spacing_glyph = roundi(b * AD_HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, AD_EGIM), Vector2(0.0, 1.0), Vector2.ZERO)  # Godot bunu devrik uygular: x yataylığı y ile kayar.
	etiket.add_theme_font_override("font", yazi_tipi)


func _ad_stili() -> void:
	_egik_baslik_stili(saldiri_adi, _ad_yazi_boyu)


func _tanitim_stili() -> void:
	_egik_baslik_stili(tanitim_baslik, _tanitim_baslik_boyu)
	ArayuzStil.yazi(tanitim_aciklama, maxi(_tanitim_aciklama_boyu, 1), false, "yazi")


# İlk kez görülen saldırı ya da tam kalkan tanıtım kartı (PLAN.md §26).
func tanitim_goster(baslik: String, aciklama: String) -> void:
	if _tanitim_tween:
		_tanitim_tween.kill()
	tanitim_baslik.text = baslik
	tanitim_aciklama.text = aciklama
	if size.x > 0.0 and size.y > 0.0:
		var h := Yerlesim.hud(size)
		_tanitimi_yerlestir(size, h["kutu"].position.x, minf(size.x, size.y))
	tanitim.modulate.a = 0.0
	tanitim.visible = true
	_tanitim_tween = create_tween()
	_tanitim_tween.tween_property(tanitim, "modulate:a", 1.0, TANITIM_ACILIS)
	var bekle := maxf(Ogretici.TANITIM_SURESI - TANITIM_ACILIS - TANITIM_KAPANIS, 0.0)
	if bekle > 0.0:
		_tanitim_tween.tween_interval(bekle)
	_tanitim_tween.tween_property(tanitim, "modulate:a", 0.0, TANITIM_KAPANIS)
	_tanitim_tween.tween_callback(func(): tanitim.visible = false)


func tanitim_gizle() -> void:
	if _tanitim_tween:
		_tanitim_tween.kill()
	tanitim.visible = false
	tanitim.modulate.a = 1.0


func tanitim_duraklat(durakla: bool) -> void:
	if _tanitim_tween and _tanitim_tween.is_valid():
		if durakla:
			_tanitim_tween.pause()
		else:
			_tanitim_tween.play()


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

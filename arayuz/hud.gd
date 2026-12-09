extends Control

# Oyun sırasındaki gösterge (PLAN.md §19, §26): sol üstte skor kutusu (skor | rekor, hız oku), sağ üstte
# duraklat butonu, sol altta yetenekler (ayna, halka; dokunulmaz), kutunun altında kayan saldırı adı,
# ortada tanıtım kartı / "Sıra sende!" / geri sayım. Yerler Yerlesim.hud'dan, HUD'un (güvenli alan
# içindeki) boyutuna göre; boyut değişince yeniden yerleşir.

signal duraklat_istendi
signal kademe_atla_istendi

# Saldırı adı süreleri SaldiriDuyurusu sabitleriyle aynı tutulur.
const AD_GELIS := SaldiriDuyurusu.GELIS
const AD_DURUS := SaldiriDuyurusu.DURUS
const AD_GIDIS := SaldiriDuyurusu.GIDIS
const AD_HARF_ARALIGI := SaldiriDuyurusu.HARF_ARALIGI
const AD_EGIM := SaldiriDuyurusu.EGIM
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
const MAVI_BELIRME: float = 0.25
const MAVI_DURUS: float = 1.40
const MAVI_SOLMA: float = 0.75
const MAVI_TOPLAM: float = MAVI_BELIRME + MAVI_DURUS + MAVI_SOLMA

@onready var skor_kutusu: SkorKutusu = $SkorKutusu
@onready var duraklat_butonu: Button = $DuraklatButonu
@onready var yetenekler: YetenekGostergesi = $YetenekGostergesi
@onready var geri_sayim: Label = $GeriSayim
@onready var saldiri_duyurusu: SaldiriDuyurusu = $SaldiriDuyurusu
@onready var tanitim: Control = $Tanitim
@onready var tanitim_baslik: Label = $Tanitim/TanitimBaslik
@onready var tanitim_aciklama: Label = $Tanitim/TanitimAciklama
@onready var sira_sende: Label = $SiraSende

var saldiri_adi: Label:
	get:
		return saldiri_duyurusu.etiket if saldiri_duyurusu != null else null
var mavi_bildirim: Control
var kademe_atla_butonu: Button
var _tanitim_tween: Tween
var _tanitim_baslik_boyu := 0
var _tanitim_aciklama_boyu := 0
var _sira_tween: Tween
var _sira_yazi_boyu := 0
var _mavi_bildirim_adet: int = 0
var _mavi_bildirim_sure: float = 0.0
var _mavi_bildirim_t: float = 0.0
var _kademe_atla_maliyet: int = 0
var _kademe_atla_istenen: bool = false
var _kademe_atla_yazi_boyu: int = 24
var _son_hud_ekran: Vector2 = Vector2.ZERO
var _son_hud: Dictionary = {}


func _ready() -> void:
	stil_uygula()
	geri_sayim.visible = false
	saldiri_duyurusu.gizle()
	tanitim.visible = false
	tanitim_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tanitim_aciklama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tanitim_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sira_sende.visible = false
	mavi_bildirim = Control.new()
	mavi_bildirim.name = "MaviOkBildirim"
	mavi_bildirim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mavi_bildirim.visible = false
	mavi_bildirim.draw.connect(_mavi_bildirim_ciz)
	add_child(mavi_bildirim)
	kademe_atla_butonu = Button.new()
	kademe_atla_butonu.name = "KademeAtlaButonu"
	kademe_atla_butonu.focus_mode = Control.FOCUS_NONE
	kademe_atla_butonu.text = ""
	kademe_atla_butonu.visible = false
	kademe_atla_butonu.pressed.connect(kademe_atla_istendi.emit)
	kademe_atla_butonu.draw.connect(_kademe_atla_ciz)
	add_child(kademe_atla_butonu)
	_kademe_atla_stili()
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
	duraklat_butonu.queue_redraw()
	yetenekler.queue_redraw()
	if mavi_bildirim != null:
		mavi_bildirim.queue_redraw()
	_kademe_atla_stili()
	if kademe_atla_butonu != null:
		kademe_atla_butonu.queue_redraw()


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
	var duraklat: Rect2 = h["duraklat"]
	duraklat_butonu.position = duraklat.position
	duraklat_butonu.size = duraklat.size
	var yetenek: Rect2 = h["yetenek"]
	yetenekler.position = yetenek.position
	yetenekler.size = yetenek.size
	saldiri_duyurusu.yerlesimi_uygula(ekran, h)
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
	_kademe_atla_yerlestir()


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
	if kademe_atla_butonu != null:
		kademe_atla_butonu.visible = goster and _kademe_atla_istenen
	_process_guncelle()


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
	saldiri_duyurusu.gizle()
	tanitim_gizle()
	sira_sende_gizle()
	_mavi_bildirim_gizle()
	kademe_atla_gizle()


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


func kademe_atla_goster(maliyet: int) -> void:
	if kademe_atla_butonu == null or maliyet <= 0:
		kademe_atla_gizle()
		return
	_kademe_atla_maliyet = maliyet
	_kademe_atla_istenen = true
	kademe_atla_butonu.visible = duraklat_butonu == null or duraklat_butonu.visible
	_kademe_atla_yerlestir()
	kademe_atla_butonu.queue_redraw()
	_process_guncelle()


func kademe_atla_gizle() -> void:
	_kademe_atla_maliyet = 0
	_kademe_atla_istenen = false
	if kademe_atla_butonu != null:
		kademe_atla_butonu.visible = false
	_process_guncelle()


func _process_guncelle() -> void:
	var mavi_acik: bool = mavi_bildirim != null and mavi_bildirim.visible
	var atla_acik: bool = kademe_atla_butonu != null and kademe_atla_butonu.visible
	set_process(mavi_acik or atla_acik)


func _kademe_atla_stili() -> void:
	if kademe_atla_butonu == null:
		return
	ArayuzStil.buton(kademe_atla_butonu, _kademe_atla_yazi_boyu)
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var normal := StyleBoxFlat.new()
	normal.bg_color = ana.lerp(parilti, 0.35)
	normal.bg_color.a = 0.88
	normal.border_color = cekirdek
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	var basili: StyleBoxFlat = normal.duplicate()
	basili.bg_color = parilti.lerp(ana, 0.35)
	basili.bg_color.a = 0.96
	kademe_atla_butonu.add_theme_stylebox_override("normal", normal)
	kademe_atla_butonu.add_theme_stylebox_override("hover", normal)
	kademe_atla_butonu.add_theme_stylebox_override("pressed", basili)


func _kademe_atla_yerlestir() -> void:
	if kademe_atla_butonu == null or _son_hud.is_empty():
		return
	var ekran: Vector2 = _son_hud_ekran
	var s: float = minf(ekran.x, ekran.y)
	var kenar: float = Yerlesim.HUD_KENAR * s
	var telefon: bool = bool(_son_hud.get("telefon", false))
	var alt: float = kenar + (Yerlesim.TELEFON_ALT * s if telefon else 0.0)
	var yetenek: Rect2 = _son_hud["yetenek"]
	var yatay: bool = ekran.x >= ekran.y
	var en: float
	var boy: float
	var konum: Vector2
	if yatay:
		en = clampf(0.36 * s, 180.0, minf(ekran.x * 0.32, ekran.x - 2.0 * kenar))
		boy = maxf(0.095 * s, 44.0)
		konum = Vector2(ekran.x - kenar - en, ekran.y - alt - boy)
	else:
		en = clampf(0.56 * s, 180.0, ekran.x - 2.0 * kenar)
		boy = maxf(0.105 * s, 44.0)
		var arena_alt: float = ekran.y * 0.5 + Arena.DOGMA_ORANI * s
		var ust_sinir: float = arena_alt + 0.03 * s
		var alt_sinir: float = minf(yetenek.position.y - 0.025 * s, ekran.y - alt)
		var y: float = ust_sinir + maxf((alt_sinir - ust_sinir - boy) * 0.5, 0.0)
		konum = Vector2((ekran.x - en) * 0.5, y)
	kademe_atla_butonu.position = konum
	kademe_atla_butonu.size = Vector2(en, boy)
	_kademe_atla_yazi_boyu = maxi(roundi(boy * 0.38), 14)
	_kademe_atla_stili()


func _kademe_atla_ciz() -> void:
	if kademe_atla_butonu == null or not kademe_atla_butonu.visible or _kademe_atla_maliyet <= 0:
		return
	var b_boy: Vector2 = kademe_atla_butonu.size
	if b_boy.x <= 4.0 or b_boy.y <= 4.0:
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = maxi(roundi(b_boy.y * 0.38), 13)
	var sol_metin: String = tr("KADEME_ATLA")
	var sag_metin: String = "×%d" % _kademe_atla_maliyet
	var sol_olcu: Vector2 = font.get_string_size(sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var sag_olcu: Vector2 = font.get_string_size(sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = minf(b_boy.y * 0.56, float(yazi_boy) * 1.45)
	var ara: float = maxf(b_boy.y * 0.14, 5.0)
	var toplam_en: float = sol_olcu.x + ara + ikon_boy + ara * 0.45 + sag_olcu.x
	var max_en: float = maxf(b_boy.x - 24.0, 40.0)
	if toplam_en > max_en and toplam_en > 0.0:
		var olcek: float = max_en / toplam_en
		yazi_boy = maxi(roundi(float(yazi_boy) * olcek), 11)
		sol_olcu = font.get_string_size(sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
		sag_olcu = font.get_string_size(sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
		ikon_boy *= olcek
		ara *= olcek
		toplam_en = sol_olcu.x + ara + ikon_boy + ara * 0.45 + sag_olcu.x
	var bas_x: float = (b_boy.x - toplam_en) * 0.5
	var cy: float = b_boy.y * 0.5
	var baseline_y: float = cy + font.get_ascent(yazi_boy) * 0.36
	kademe_atla_butonu.draw_string(font, Vector2(bas_x, baseline_y), sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("yazi"))
	var ikon_x: float = bas_x + sol_olcu.x + ara + ikon_boy * 0.5
	MaviOkCizim.ikon_ciz(kademe_atla_butonu, Vector2(ikon_x, cy), ikon_boy, _mavi_bildirim_t, 1.0)
	var sag_x: float = ikon_x + ikon_boy * 0.5 + ara * 0.45
	kademe_atla_butonu.draw_string(font, Vector2(sag_x, baseline_y), sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("mavi_ok_cekirdek"))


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
	if kademe_atla_butonu != null and kademe_atla_butonu.visible:
		kademe_atla_butonu.queue_redraw()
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
	var yazi_tipi := FontVariation.new()
	yazi_tipi.base_font = ArayuzStil.BASLIK_FONTU
	yazi_tipi.spacing_glyph = roundi(b * AD_HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, AD_EGIM), Vector2(0.0, 1.0), Vector2.ZERO)  # Godot bunu devrik uygular: x yataylığı y ile kayar.
	etiket.add_theme_font_override("font", yazi_tipi)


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

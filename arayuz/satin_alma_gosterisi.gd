class_name SatinAlmaGosterisi
extends Control

# Satın alma gösterisi (PLAN.md §44): skin alınınca ekran kararır, skin ortada büyüyüp yerleşir,
# kendi efekti ve sesi bir kez oynar; 0,5 sn'de adı ve "Takıldı" yazısı belirir, 2,2 sn sonra
# kendiliğinden kapanır. 0,4 sn'den sonra dokunuşla erken kapanır. Dokunmayı yutar (STOP).

signal kapandi

const ACILIS := 0.25        # Zeminin koyulaşma süresi (sn).
const OLCEK_SURESI := 0.4   # Skinin 0 → 1,15 → 1,0 yerleşme süresi (sn).
const AD_GECIKME := 0.5     # Ad ve "Takıldı" yazısının belirme anı (sn).
const KALMA := 2.2          # Kendiliğinden kapanma (sn).
const ERKEN_KAPANMA := 0.4  # Bu andan sonra dokunuş kapatır (sn).
const DONUS_ARALIGI := 0.12 # Kalkanın dört yöne dönüş aralığı (sn).
const UCUS_SURESI := 0.35   # Okun soldan merkeze uçuşu (sn).
const ZEMIN_ALFA := 0.90
const CEKIRDEK_ORANI := 0.16  # Skin yarıçapı / ekran kısa kenarı.
const PATLAMA_ORANI := 0.42   # Işık patlaması yarıçapı / kısa kenar.
const HALKA_ORANI := 0.34     # Genişleyen halkanın en büyük yarıçapı / kısa kenar.

var _kategori: String = ""
var _ad: String = ""
var _t: float = 0.0
var _donus_i: int = -1
var _ucus_carpti: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)  # Mağaza ekranının tamamını kaplar.
	set_process(false)


# Gösteriyi başlatır: kategori "cekirdek"/"kalkan"/"ok", ad skin adı.
func goster(kategori: String, ad: String) -> void:
	_kategori = kategori
	_ad = ad
	_t = 0.0
	_donus_i = -1
	_ucus_carpti = false
	visible = true
	set_process(true)
	queue_redraw()


# Gösteriyi kapatır (durdur() gibi sessiz; kapandi yayar).
func kapat() -> void:
	if not visible:
		set_process(false)
		return
	visible = false
	set_process(false)
	kapandi.emit()


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_t += delta
	# Kalkan dört yöne döner; dönüşte ses çalmaz (2026-12-13: tıklar rahatsız ediciydi).
	if _kategori == "kalkan":
		_donus_i = int(_t / DONUS_ARALIGI) % 4
	elif _kategori == "ok" and not _ucus_carpti and _t >= UCUS_SURESI:
		_ucus_carpti = true
		Ses.ok_onizle(_ad)
	if _t >= KALMA:
		kapat()
		return
	queue_redraw()


# Dokunuş: 0,4 sn'den sonra gösteriyi erken kapatır (düğme yok, ekranın her yeri).
func _input(olay: InputEvent) -> void:
	if not visible or _t < ERKEN_KAPANMA:
		return
	if olay is InputEventScreenTouch and olay.pressed:
		kapat()
	elif olay is InputEventMouseButton and olay.pressed and olay.button_index == MOUSE_BUTTON_LEFT:
		kapat()


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0 or _ad == "":
		return
	var s: float = minf(size.x, size.y)
	var merkez: Vector2 = size * 0.5
	var isima: float = Tema.efekt("isima")
	# Zemin koyulaşır.
	var zemin_alfa: float = clampf(_t / ACILIS, 0.0, 1.0) * ZEMIN_ALFA
	draw_rect(Rect2(Vector2.ZERO, size), Color(Tema.renk("arka_plan"), zemin_alfa))
	# Işık patlaması ve genişleyen halka.
	var p: float = clampf(_t / OLCEK_SURESI, 0.0, 1.0)
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	if isima > 0.0:
		var hale := parilti
		hale.a = 0.55 * isima * (1.0 - p * 0.5)
		Isima.parilti(self, merkez, s * PATLAMA_ORANI * (0.6 + 0.4 * p), hale)
	if p < 1.0:
		var halka := parilti
		halka.a = (1.0 - p) * 0.8
		draw_arc(merkez, s * HALKA_ORANI * (0.15 + p), 0.0, TAU, 48, halka, maxf(s * 0.006, 2.0), true)
	# Ölçek zarfı: 0 → 1,15 (yaylanma) → 1,0.
	var olcek: float = 0.0
	if p > 0.0:
		olcek = 1.15 * (p / 0.55) if p <= 0.55 else 1.15 - 0.15 * ((p - 0.55) / 0.45)
	var r: float = s * CEKIRDEK_ORANI * olcek
	var yazi_alfa: float = clampf((_t - AD_GECIKME) / 0.2, 0.0, 1.0)
	if _kategori == "cekirdek":
		CekirdekCizim.ciz(self, _ad, merkez, r, _t, 2, 0.0)
	elif _kategori == "kalkan":
		var aci: float = -PI * 0.5 + float(maxi(_donus_i, 0)) * PI * 0.5
		var fl: float = pow(maxf(0.0, sin(_t * 2.4)), 14.0)
		KalkanCizim.ciz(self, _ad, merkez, r, aci, maxf(s * 0.02 * olcek, 4.0), fl, _t)
	else:
		_ok_ciz(merkez, s, olcek)
	if yazi_alfa > 0.01:
		_metinleri_ciz(merkez, s, yazi_alfa)


# Ok: soldan merkeze uçar, ortadaki klasik kalkana çarpar; çarpınca halka parlaması.
func _ok_ciz(merkez: Vector2, s: float, olcek: float) -> void:
	var gidis: float = clampf(_t / UCUS_SURESI, 0.0, 1.0)
	var x: float = lerpf(merkez.x - s * 0.55, merkez.x, gidis)
	var uzunluk: float = s * 0.16 * maxf(olcek, 0.35)
	var kalinlik: float = maxf(uzunluk * 0.115, 2.4)
	if gidis < 1.0:
		draw_set_transform(Vector2(x, merkez.y), 0.0, Vector2.ONE)
		OkCizim.ciz(self, _ad, uzunluk, kalinlik, uzunluk * 0.31, Tema.renk("siradaki_ok_1"),
			Tema.efekt("isima"), _t)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	# Ortadaki klasik kalkan (ok ona çarpar).
	KalkanCizim.ciz(self, KalkanCizim.VARSAYILAN, merkez, s * 0.17 * maxf(olcek, 0.4),
		-PI * 0.5, maxf(s * 0.022, 4.0), 0.0, _t)
	if gidis >= 1.0:
		var q: float = clampf((_t - UCUS_SURESI) / 0.3, 0.0, 1.0)
		var halka: Color = Tema.renk("mavi_ok")
		halka.a = (1.0 - q) * 0.85
		draw_arc(merkez, s * (0.18 + 0.10 * q), 0.0, TAU, 40, halka, maxf(s * 0.007, 2.0), true)


func _metinleri_ciz(merkez: Vector2, s: float, alfa: float) -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var ad_boy: int = maxi(int(s * 0.052), 16)
	var alt_boy: int = maxi(int(s * 0.032), 12)
	var ad_metni: String = tr(_ad_anahtari())
	var alt_metni: String = tr("TAKILDI")
	var ad_en: float = font.get_string_size(ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, ad_boy).x
	var y_ust: float = merkez.y + s * 0.24
	var y_alt: float = y_ust + float(ad_boy) * 1.35
	var yazi: Color = Tema.renk("yazi")
	yazi.a = alfa
	var vurgu: Color = Tema.renk("mavi_ok_cekirdek")
	vurgu.a = alfa
	if Tema.efekt("isima") > 0.0:
		var hale := yazi
		hale.a = 0.20 * alfa * Tema.efekt("isima")
		Isima.parilti(self, Vector2(merkez.x, y_ust + float(ad_boy) * 0.4), s * 0.20, hale)
	draw_string(font, Vector2(merkez.x - ad_en * 0.5, y_ust + font.get_ascent(ad_boy) * 0.36),
		ad_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, ad_boy, yazi)
	var alt_en: float = font.get_string_size(alt_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, alt_boy).x
	draw_string(font, Vector2(merkez.x - alt_en * 0.5, y_alt + font.get_ascent(alt_boy) * 0.36),
		alt_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, alt_boy, vurgu)


func _ad_anahtari() -> String:
	match _kategori:
		"cekirdek":
			return CekirdekCizim.ceviri_anahtari(_ad)
		"kalkan":
			return KalkanCizim.ceviri_anahtari(_ad)
	return OkCizim.ceviri_anahtari(_ad)

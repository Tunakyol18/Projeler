class_name YetenekDugmesi
extends Control

# Yetenek düğmesi (spec 2026-12-18 §6.5, animasyonlar §7.1): Kalkan ya da Ulti (Zaman Baloncuğu). Kodla
# çizilir; dokunuşu yutmaz (MOUSE_FILTER_IGNORE): basma kararı oyun.gd'nin dokunma akışında, dokunuşun
# başladığı yer icinde_mi ise ve dokunuş kaydırma değilse verilir. Bütün büyüme/kayma _draw() içinde
# yapılır; Control'ün yeri ve boyu (isabet dairesi) hiç oynamaz. Renkler temadan, kalkan ikonu oyuncunun
# kalkan skininden gelir.

enum Durum { GIZLI, DOLUYOR, HAZIR, KULLANIMDA, PASIF }

# --- Ölçüler (yarıçap oranı) ---
const ZEMIN_ORANI := 0.9          # Koyu disk.
const HALKA_ORANI := 0.9          # Dolum halkasının yarıçapı.
const HALKA_KALINLIK := 0.11      # Dolum halkası kalınlığı.
const IZ_ALFA := 0.28             # Dolum halkasının boş izi.
const IKON_ORANI := 0.46          # İkonun yarıçapı.
const YUK_NOKTA_ORANI := 0.13     # Yük noktası yarıçapı (2026-12-19: 0,085'ten büyüdü, yük düğmeden okunur).
const YUK_ISIMA := 2.2            # Dolu yük noktasının ışıma yarıçapı (nokta yarıçapı katı).
const TUS_YAZI := 0.34            # Tuş harfi yazı boyu.
const ETIKET_YAZI := 0.36         # "AÇILDI" yazı boyu.
const PASIF_ALFA := 0.38
const DOLUYOR_IKON_GUC := 0.55    # Dolarken ikon sönük.
const PARILTI_ALFA := 0.22        # Hazırken dış ışıma.

# --- Süreler ve animasyon (§7.1) ---
const POP_SURE := 0.25
const POP_OLCEK := 1.15
const DALGA_SURE := 0.6
const DALGA_YARICAP := 1.7        # Halka dalgasının son yarıçapı (düğme yarıçapı katı).
const NEFES_PERIYOT := 1.6
const NEFES_PAY := 0.06
const BASMA_SURE := 0.18
const BASMA_OLCEK := 0.9
const KILIT_SURE := 0.4           # Alttan kayarak ve saydamlıktan gelme.
const KILIT_KAYMA := 0.8          # Kayma yolu (düğme boyu oranı).
const ACILDI_SURE := 1.2          # "AÇILDI" etiketinin görünme süresi.
const ACILDI_SOLMA := 0.3
const YUK_POP_SURE := 0.25        # Yeni dolan yük noktasının pop süresi (sn).
const YUK_POP_OLCEK := 1.6

var tur := "kalkan"               # "kalkan" ya da "ulti"
var tus_harfi := ""               # Boş değilse ikonun altında çizilir (klavyeli platform).
var durum: int = Durum.GIZLI
var oran := 0.0                   # DOLUYOR: dolum; ulti KULLANIMDA: kalan süre oranı.
var yuk := 0                      # Kalkan KULLANIMDA: takılı kalkanın yükleri.
var canli := true                 # false iken (duraklatma) animasyon saatleri durur.
var asgari_hedef := 44.0          # Dokunma hedefi en az bu çap (HUD Yerlesim.GEC_ASGARI_BOY verir).

var _t := 0.0                     # Genel saat (nefes, skin animasyonu).
var _hazir_t := -1.0              # HAZIR'a geçişten beri geçen süre; -1 değilse pop/dalga oynar.
var _basma_t := -1.0
var _kilit_t := -1.0
var _yuk_pop_t := -1.0             # Yük artınca son dolan noktanın pop saati.


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _notification(bildirim: int) -> void:
	if bildirim == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()  # Dil değişince yazılar yeni dilde (spec §8 satır 19).


func durum_ayarla(d: int, oran_: float, yuk_: int = 0) -> void:
	if d == Durum.HAZIR and durum != Durum.HAZIR:
		_hazir_t = 0.0
	elif d != Durum.HAZIR:
		_hazir_t = -1.0
	if tur == "kalkan" and yuk_ > yuk and durum != Durum.GIZLI:  # Yeni yük: o nokta pop yapar.
		_yuk_pop_t = 0.0
	var degisti: bool = d != durum or not is_equal_approx(oran_, oran) or yuk_ != yuk
	durum = d
	oran = clampf(oran_, 0.0, 1.0)
	yuk = yuk_
	visible = d != Durum.GIZLI
	if degisti:
		queue_redraw()


# Kilit açılışı (§7.1): düğme alttan kayarak ve saydamlıktan gelir, üstünde "AÇILDI" yazar.
func kilit_ac() -> void:
	_kilit_t = 0.0
	queue_redraw()


func basildi_animasyonu() -> void:
	_basma_t = 0.0
	queue_redraw()


# konum oyunun dokunma koordinatında (viewport). İsabet dairesel; çap en az asgari_hedef.
func icinde_mi(konum: Vector2) -> bool:
	if not visible or durum == Durum.GIZLI:
		return false
	var sol_ust: Vector2 = get_global_transform().origin if is_inside_tree() else position
	var merkez: Vector2 = sol_ust + size * 0.5
	var r: float = maxf(minf(size.x, size.y), asgari_hedef) * 0.5
	return konum.distance_to(merkez) <= r


func _process(delta: float) -> void:
	if not visible or not canli:
		return
	_t += delta
	if _hazir_t >= 0.0:
		_hazir_t += delta
	if _basma_t >= 0.0:
		_basma_t += delta
		if _basma_t >= BASMA_SURE:
			_basma_t = -1.0
	if _yuk_pop_t >= 0.0:
		_yuk_pop_t += delta
		if _yuk_pop_t >= YUK_POP_SURE:
			_yuk_pop_t = -1.0
	if _kilit_t >= 0.0:
		_kilit_t += delta
		if _kilit_t >= maxf(KILIT_SURE, ACILDI_SURE):
			_kilit_t = -1.0
	queue_redraw()


# ease-out-back: 0 → 1, sonda hafif taşma.
static func _geri_tasma(x: float) -> float:
	var c := 1.70158
	var u := x - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u


func _olcek() -> float:
	var o := 1.0
	if durum == Durum.HAZIR and _hazir_t >= 0.0:
		if _hazir_t < POP_SURE:
			# 0,25 sn'de %115'e çıkıp geri döner.
			o *= 1.0 + (POP_OLCEK - 1.0) * sin(clampf(_geri_tasma(_hazir_t / POP_SURE), 0.0, 1.2) * PI)
		else:
			o *= 1.0 + NEFES_PAY * (0.5 - 0.5 * cos((_hazir_t - POP_SURE) / NEFES_PERIYOT * TAU))
	if _basma_t >= 0.0:
		o *= lerpf(BASMA_OLCEK, 1.0, 1.0 - sin(_basma_t / BASMA_SURE * PI))
	return o


func _draw() -> void:
	if durum == Durum.GIZLI:
		return
	var r0: float = minf(size.x, size.y) * 0.5
	var merkez: Vector2 = size * 0.5
	var alfa := PASIF_ALFA if durum == Durum.PASIF else 1.0
	if _kilit_t >= 0.0 and _kilit_t < KILIT_SURE:
		var e: float = 1.0 - pow(1.0 - _kilit_t / KILIT_SURE, 3.0)
		merkez.y += (1.0 - e) * KILIT_KAYMA * size.y
		alfa *= e
	var r: float = r0 * _olcek()
	var hazir_renk := Tema.renk("yetenek_hazir")
	var dolum_renk := Tema.renk("yetenek_dolum")
	var kilit_renk := Tema.renk("yetenek_kilit")
	# Hazırken dış ışıma ve bir kez yayılan halka dalgası.
	if durum == Durum.HAZIR:
		if Tema.parlama:
			var nefes: float = 0.5 - 0.5 * cos(_t / NEFES_PERIYOT * TAU)
			draw_circle(merkez, r * (1.05 + 0.1 * nefes), _renk(hazir_renk, PARILTI_ALFA * (0.6 + 0.4 * nefes) * alfa))
		if _hazir_t >= 0.0 and _hazir_t < DALGA_SURE:
			var w: float = _hazir_t / DALGA_SURE
			draw_arc(merkez, r * lerpf(1.0, DALGA_YARICAP, w), 0.0, TAU, 48,
				_renk(hazir_renk, (1.0 - w) * 0.8 * alfa), r * HALKA_KALINLIK * (1.0 - 0.6 * w), true)
	draw_circle(merkez, r * ZEMIN_ORANI, _renk(Tema.renk("yetenek_zemin"), alfa))
	var halka_r: float = r * HALKA_ORANI
	var kalinlik: float = maxf(r * HALKA_KALINLIK, 1.5)
	draw_arc(merkez, halka_r, 0.0, TAU, 48, _renk(kilit_renk, IZ_ALFA * alfa), kalinlik, true)
	match durum:
		Durum.DOLUYOR:
			_yay(merkez, halka_r, oran, _renk(dolum_renk, alfa), kalinlik)
		Durum.HAZIR:
			draw_arc(merkez, halka_r, 0.0, TAU, 48, _renk(hazir_renk, alfa), kalinlik, true)
			if tur == "kalkan" and yuk > 0:  # 4 yük: Kurtarıcı patlamaya hazır.
				_yuk_noktalari(merkez, halka_r, r, hazir_renk, kilit_renk, alfa)
		Durum.KULLANIMDA:
			if tur == "ulti":
				_yay(merkez, halka_r, oran, _renk(hazir_renk, alfa), kalinlik)
			else:
				_yuk_noktalari(merkez, halka_r, r, hazir_renk, kilit_renk, alfa)
		Durum.PASIF:
			draw_arc(merkez, halka_r, 0.0, TAU, 48, _renk(kilit_renk, alfa), kalinlik, true)
	var guc: float = (DOLUYOR_IKON_GUC if durum == Durum.DOLUYOR else 1.0) * alfa
	if tur == "ulti":
		ulti_ikonu_ciz(self, merkez, r * IKON_ORANI, hazir_renk, guc)
	else:
		kalkan_ikonu_ciz(self, merkez, r * IKON_ORANI, _t, guc)
	var font: Font = ArayuzStil.BASLIK_FONTU
	if not tus_harfi.is_empty():
		var boy := maxi(roundi(r0 * TUS_YAZI), 8)
		var yazi_renk := _renk(Tema.renk("yazi"), 0.6 * alfa)
		draw_string(font, Vector2(merkez.x - r0, merkez.y + r0 + boy * 1.05), tus_harfi,
			HORIZONTAL_ALIGNMENT_CENTER, r0 * 2.0, boy, yazi_renk)
	if _kilit_t >= 0.0:
		var a: float = clampf((ACILDI_SURE - _kilit_t) / ACILDI_SOLMA, 0.0, 1.0)
		var boy := maxi(roundi(r0 * ETIKET_YAZI), 8)
		var gen: float = r0 * 4.0
		draw_string(font, Vector2(size.x * 0.5 - gen * 0.5, size.y * 0.5 - r0 * 1.15), tr("YETENEK_ACILDI"),
			HORIZONTAL_ALIGNMENT_CENTER, gen, boy, _renk(hazir_renk, a))


func _renk(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)


# Tepeden saat yönünde oran kadar yay.
func _yay(merkez: Vector2, r: float, o: float, renk: Color, kalinlik: float) -> void:
	if o <= 0.001:
		return
	draw_arc(merkez, r, -PI * 0.5, -PI * 0.5 + TAU * o, maxi(int(48 * o), 4), renk, kalinlik, true)


# Takılı kalkanın yükleri: halkada üst, sağ, alt, sol dört nokta (§7.2 sırası). Dolu nokta parlak ve
# ışımalı, son dolan nokta pop yapar.
func _yuk_noktalari(merkez: Vector2, halka_r: float, r: float, dolu: Color, bos: Color, alfa: float) -> void:
	draw_arc(merkez, halka_r, 0.0, TAU, 48, _renk(dolu, 0.45 * alfa), maxf(r * HALKA_KALINLIK * 0.6, 1.0), true)
	var nr: float = maxf(r * YUK_NOKTA_ORANI, 2.5)
	for i in Yetenekler.AZAMI_YUK:
		var p: Vector2 = merkez + Vector2.from_angle(-PI * 0.5 + i * PI * 0.5) * halka_r
		if i < yuk:
			var o := 1.15
			if _yuk_pop_t >= 0.0 and i == yuk - 1:
				o *= 1.0 + (YUK_POP_OLCEK - 1.0) * sin(clampf(_yuk_pop_t / YUK_POP_SURE, 0.0, 1.0) * PI)
			if Tema.parlama:
				Isima.parilti(self, p, nr * o * YUK_ISIMA, _renk(dolu, 0.55 * alfa))
			draw_circle(p, nr * o, _renk(dolu, alfa))
		else:
			draw_circle(p, nr, _renk(Tema.renk("yetenek_zemin"), alfa))
			draw_arc(p, nr, 0.0, TAU, 16, _renk(bos, alfa), maxf(nr * 0.35, 1.0), true)


# Kalkan ikonu: oyuncunun kalkan skininde küçük bir yay ve altında çekirdek noktası (oyundaki görünüm).
static func kalkan_ikonu_ciz(ci: CanvasItem, merkez: Vector2, r: float, zaman: float, guc: float) -> void:
	var yay_r: float = r * 1.25
	var m: Vector2 = merkez + Vector2(0.0, yay_r * 0.42)
	KalkanCizim.ciz(ci, Kayit.kalkan_skin, m, yay_r, -PI * 0.5, maxf(r * 0.36, 2.0), 0.0, zaman, guc)
	var cekirdek := Tema.renk("kalp")
	cekirdek.a *= guc
	ci.draw_circle(m, maxf(r * 0.24, 1.5), cekirdek, true, -1.0, true)


# Ulti ikonu: baloncuk (yarı saydam disk, ince kenar, parıltı) ve saat motifi (iki ibre).
static func ulti_ikonu_ciz(ci: CanvasItem, merkez: Vector2, r: float, renk: Color, guc: float) -> void:
	var dolgu := renk
	dolgu.a *= 0.22 * guc
	ci.draw_circle(merkez, r, dolgu, true, -1.0, true)
	var kenar := renk
	kenar.a *= guc
	var k: float = maxf(r * 0.12, 1.2)
	ci.draw_arc(merkez, r, 0.0, TAU, 40, kenar, k, true)
	ci.draw_arc(merkez, r * 0.72, PI * 1.08, PI * 1.42, 10, kenar, k * 0.8, true)  # Baloncuk parıltısı.
	ci.draw_line(merkez, merkez + Vector2(0.0, -r * 0.62), kenar, k, true)
	ci.draw_line(merkez, merkez + Vector2.from_angle(PI / 6.0) * r * 0.45, kenar, k, true)
	ci.draw_circle(merkez, k * 0.9, kenar, true, -1.0, true)

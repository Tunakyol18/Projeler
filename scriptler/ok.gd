class_name Ok
extends Node2D

# Bir ok, geldiği yönde doğma çemberinden merkeze doğru ilerler.
# Konum ekran koordinatı olarak değil "oran" olarak tutulur (1 = çember, 0 = merkez);
# böylece ekran dönse bile ok yeni arenada aynı oranda yerinde kalır.

const UZUNLUK_ORANI := 0.07
const KALINLIK_ORANI := 0.008
const UC_ORANI := 0.022
const DOGUS_SURESI := 0.15     # Ok bu sürede küçükten tam boya büyür.
const DOGUS_BASLANGIC := 0.3   # Doğarkenki boyu (tam boyun oranı).
const IZ_NOKTA_SAYISI := 16
const ISIMA_KATMANI := 2.6     # Işımalı temada okun altındaki saydam kalın katman (kalınlık katı).

var yon: int = Yon.YUKARI  # Vuruş yönü: çarpışma ve adillik buna bakar.
var yol: int = OkYolu.DUZ
var sapma := 0.0           # Yolun açı farkı (radyan), bkz. OkYolu.
var oran: float = 1.0
var varis_suresi: float = 1.6
var yalanci := false      # Aldatmaca'nın yavaş oku: yoldayken sarı hep onda (sarı yalan söyler).
var aldatmaca := false    # Aldatmaca'nın oklarından biri (yalan yalnızca bunları kapsar).
var isirik := false       # Kıskaç ısırığının oku (Carpisma.ok_kontrol).
var cift := -1            # Isırığın numarası; eşi aynı numarayı taşır.
var esi_bloklandi := false  # Eşini asıl kalkan durdurdu: bunu artık yalnızca ayna durdurur.
var siradaki_mi := false:  # Kalbe ilk varacak ok sarı çizilir.
	set(deger):
		if deger != siradaki_mi:
			siradaki_mi = deger
			queue_redraw()
var _kisa_kenar := 0.0
var _yas := 0.0
var _arena: Arena
# Her karede yeniden dizi ayırmamak için okun kendi tampon dizileri (PLAN.md §17.4 / Görev 8).
var _bas := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _iz_noktalar := PackedVector2Array()
var _iz_renkler := PackedColorArray()
var _iz_haleler := PackedColorArray()


func ilerle(delta: float) -> void:
	oran = maxf(oran - delta / varis_suresi, 0.0)
	_yas += delta


# Doğuş büyümesi: DOGUS_BASLANGIC'tan 1'e, yumuşak biterek.
func olcek() -> float:
	var x := minf(_yas / DOGUS_SURESI, 1.0)
	return lerpf(DOGUS_BASLANGIC, 1.0, 1.0 - (1.0 - x) * (1.0 - x))


# Yolu baştan itibaren en fazla "azami" uzunlukta keser (son nokta ara yerden).
static func yolu_kirp(noktalar: PackedVector2Array, azami: float) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	var toplam := 0.0
	for i in noktalar.size():
		if i == 0:
			sonuc.append(noktalar[0])
			continue
		var parca := noktalar[i - 1].distance_to(noktalar[i])
		if toplam + parca >= azami:
			sonuc.append(noktalar[i - 1].lerp(noktalar[i], (azami - toplam) / maxf(parca, 0.0001)))
			return sonuc
		toplam += parca
		sonuc.append(noktalar[i])
	return sonuc


# Okun arkasındaki iz: okun az önce geçtiği yol noktaları (ekran koordinatı), oktan geriye doğru.
# Yoldan hesaplanır (geçmiş konum tutulmaz); doğma çemberinin dışına taşmaz.
func iz_noktalari(arena: Arena, uzunluk: float, adet: int) -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	for i in adet:
		var o := minf(oran + uzunluk * i / float(adet - 1), 1.0)
		var a := Yon.aci(yon) + OkYolu.kayma(yol, sapma, o)
		noktalar.append(arena.merkez + Vector2.from_angle(a) * o * arena.dogma_yaricapi)
	return noktalar


# Kalbe (vuruş yarıçapına) varmasına kalan süre (saniye).
func kalan_sure() -> float:
	return maxf(oran - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi


# Kalbe en kısa sürede varacak ok (yakın ama yavaş bir ok, uzak ama hızlı bir oktan sonra varabilir).
# Aldatmaca: gerçekte ilk varacak ok saldırının kendi oklarındansa ve yolda yalancı ok varsa
# sarı (önce varacak) yalancıdadır; başka bir ok önce varacaksa sarı dürüsttür.
static func siradaki(oklar: Array) -> Ok:
	var en_yakin: Ok = null
	var yalanci_ok: Ok = null
	for ok: Ok in oklar:
		if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
			en_yakin = ok
		if ok.yalanci and (yalanci_ok == null or ok.kalan_sure() < yalanci_ok.kalan_sure()):
			yalanci_ok = ok
	if en_yakin != null and en_yakin.aldatmaca and yalanci_ok != null:
		return yalanci_ok
	return en_yakin


func mesafe(arena: Arena) -> float:
	return oran * arena.dogma_yaricapi


# Ekrandaki açısı: vuruş yönü + yolun o andaki kayması.
func aci() -> float:
	return Yon.aci(yon) + OkYolu.kayma(yol, sapma, oran)


func konum(arena: Arena) -> Vector2:
	return arena.merkez + Vector2.from_angle(aci()) * mesafe(arena)


# Ekrandaki yerini ve boyutunu arenaya göre günceller. Ucu (0,0) noktasıdır ve merkeze bakar.
func guncelle(arena: Arena) -> void:
	position = konum(arena)
	rotation = aci() + PI
	_kisa_kenar = arena.kisa_kenar
	_arena = arena
	queue_redraw()  # İz ve doğuş her karede değişir.


# Temadaki renk anahtarı: kalbe ilk varacak ok sarı, diğerleri beyaz.
func renk_anahtari() -> String:
	return "siradaki_ok" if siradaki_mi else "ok"


func _draw() -> void:
	var renk := Tema.renk(renk_anahtari())
	var isima := Tema.efekt("isima")
	var kalinlik := _kisa_kenar * KALINLIK_ORANI
	var k := olcek()
	var uc := _kisa_kenar * UC_ORANI * k
	var kuyruk := Vector2(-_kisa_kenar * UZUNLUK_ORANI * k, 0)
	if _arena != null:
		_iz_ciz(renk, kalinlik, isima, kuyruk)
	_bas[0] = Vector2.ZERO
	_bas[1] = Vector2(-uc * 1.4, -uc * 0.8)
	_bas[2] = Vector2(-uc * 1.4, uc * 0.8)
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * isima
		Isima.cizgi(self, kuyruk, Vector2.ZERO, hale, kalinlik * ISIMA_KATMANI * 2.2)
		hale.a = 0.4 * isima
		Isima.parilti(self, Vector2(-uc * 0.7, 0), uc * 2.4, hale)
	draw_line(kuyruk, Vector2(-uc, 0), renk, kalinlik * k, true)
	draw_colored_polygon(_bas, renk)


# İz: oktan geriye incelip solan parçalar. Noktalar ekran (üst düğüm) koordinatından okun
# kendi koordinatına çevrilir. Üye diziler tekrar kullanılır (her karede yeni dizi ayrılmaz).
func _iz_ciz(renk: Color, kalinlik: float, isima: float, kuyruk: Vector2) -> void:
	var boy := Tema.efekt("iz") * _kisa_kenar - kuyruk.x
	var uzunluk := boy / _arena.dogma_yaricapi
	var ters := transform.affine_inverse()
	var taban_aci := Yon.aci(yon)
	var toplam := 0.0
	var onceki := Vector2.ZERO
	var sayi := 0
	_iz_noktalar.resize(IZ_NOKTA_SAYISI)
	for i in IZ_NOKTA_SAYISI:
		var o := minf(oran + uzunluk * i / float(IZ_NOKTA_SAYISI - 1), 1.0)
		var a := taban_aci + OkYolu.kayma(yol, sapma, o)
		var nokta := _arena.merkez + Vector2.from_angle(a) * o * _arena.dogma_yaricapi
		if i == 0:
			_iz_noktalar[0] = ters * nokta
			onceki = nokta
			sayi = 1
			continue
		var parca := onceki.distance_to(nokta)
		if toplam + parca >= boy:
			var kesik := onceki.lerp(nokta, (boy - toplam) / maxf(parca, 0.0001))
			_iz_noktalar[sayi] = ters * kesik
			sayi += 1
			break
		toplam += parca
		_iz_noktalar[sayi] = ters * nokta
		onceki = nokta
		sayi += 1
	if sayi < 2:
		return
	_iz_noktalar.resize(sayi)
	_iz_renkler.resize(sayi)
	var hale_var := isima > 0.0
	if hale_var:
		_iz_haleler.resize(sayi)
	var ok_olcegi := olcek()
	var bolen := float(sayi - 1)
	for i in sayi:
		var kalan := 1.0 - float(i) / bolen  # Oka yakın 1, uçta 0.
		var c := renk
		c.a = 0.6 * kalan * ok_olcegi
		_iz_renkler[i] = c
		if hale_var:
			c.a *= 0.55 * isima
			_iz_haleler[i] = c
	if hale_var:
		Isima.serit(self, _iz_noktalar, _iz_haleler, kalinlik * ISIMA_KATMANI * 2.0)
	draw_polyline_colors(_iz_noktalar, _iz_renkler, kalinlik * 0.9, true)

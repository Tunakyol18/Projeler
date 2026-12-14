class_name Ok
extends Node2D

# Bir ok, geldiği yönde doğma çemberinden merkeze doğru ilerler.
# Konum ekran koordinatı olarak değil "oran" olarak tutulur (1 = çember, 0 = merkez);
# böylece ekran dönse bile ok yeni arenada aynı oranda yerinde kalır.

enum BumerangDurum { RUZGARLI, SEKIYOR, BEKLIYOR, DONUYOR }

const UZUNLUK_ORANI := 0.07
const KALINLIK_ORANI := 0.008
const UC_ORANI := 0.022
const DOGUS_SURESI := 0.15     # Ok bu sürede küçükten tam boya büyür.
const DOGUS_BASLANGIC := 0.3   # Doğarkenki boyu (tam boyun oranı).
const IZ_NOKTA_SAYISI := 16
const ISIMA_KATMANI := 2.6     # Işımalı temada okun altındaki saydam kalın katman (kalınlık katı).
const BUMERANG_SEKME_ORANI := Bumerang.SEKME_ORANI
const BUMERANG_DONUS_GECIKMESI := Bumerang.DONUS_GECIKMESI
const BUMERANG_SEKME_PAYI := Bumerang.SEKME_PAYI
const BUMERANG_DONUS_SURE_CARPANI := Bumerang.DONUS_SURE_CARPANI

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
var son_an := false        # Kalkan yarıçapının içindeyken kalkan başka yöne bakıyordu (kıl payı adayı, §47).
var mavi: bool = false      # Nadir Mavi Ok: bilerek ıskalanıp kalple toplanır.
var bumerang: bool = false  # Bumerang oku: ilk blokta seker, bekler, yavaşça tekrar döner (mavi/ısırık olmaz).
var bumerang_durum: int = BumerangDurum.RUZGARLI
var pingpong_ses: String = ""  # Ping-Pong oku ise "ping" veya "pong" (duyuru noktasıyla aynı ses).
var skin: String = OkCizim.VARSAYILAN
var siradaki_mi := false:  # Kalbe ilk varacak ok hız kademesine göre renkli çizilir.
	set(deger):
		if deger != siradaki_mi:
			siradaki_mi = deger
			queue_redraw()
var soluk_siradaki_mi := false:  # Bekleyen/seken bumerang sıradaki rengini soluk taşır.
	set(deger):
		if deger != soluk_siradaki_mi:
			soluk_siradaki_mi = deger
			queue_redraw()
var hiz_kademesi: int = 1:  # 1: yeşil, 2: sarı, 3: turuncu, 4: kırmızı.
	set(deger):
		var sinirli: int = clampi(deger, 1, 4)
		if sinirli != hiz_kademesi:
			hiz_kademesi = sinirli
			queue_redraw()
var _kisa_kenar := 0.0
var _yas := 0.0
var _arena: Arena
var _bumerang_baslangic_orani := 0.0
var _bumerang_gecen := 0.0
# Her karede yeniden dizi ayırmamak için okun kendi tampon dizileri (PLAN.md §17.4 / Görev 8).
var _bas := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _iz_noktalar := PackedVector2Array()
var _iz_renkler := PackedColorArray()
var _iz_haleler := PackedColorArray()


func bumerang_mi() -> bool:
	return bumerang and not mavi and not isirik


func bumerang_ruzgarli_mi() -> bool:
	return bumerang_mi() and bumerang_durum == BumerangDurum.RUZGARLI


func bumerang_carpisma_kapali_mi() -> bool:
	return bumerang_mi() and (bumerang_durum == BumerangDurum.SEKIYOR or bumerang_durum == BumerangDurum.BEKLIYOR)


func donus_varis_suresi() -> float:
	return varis_suresi * BUMERANG_DONUS_SURE_CARPANI


# Doğuş anından ikinci kez kalbe varışına kadar geçen süre (kalkan bloğu varsayımıyla).
static func bumerang_ikinci_varis_suresi(varis_suresi_: float) -> float:
	return Bumerang.ikinci_varis_suresi(varis_suresi_)


# Rüzgarlı bumerang kalkana (veya çevre kalkanına) çarpınca geri sekme aşamasına geçer.
func sek() -> void:
	if not bumerang_ruzgarli_mi():
		return
	_bumerang_baslangic_orani = oran
	_bumerang_gecen = 0.0
	bumerang_durum = BumerangDurum.SEKIYOR
	son_an = false


func ilerle(delta: float) -> void:
	_yas += delta
	if bumerang_mi():
		match bumerang_durum:
			BumerangDurum.SEKIYOR, BumerangDurum.BEKLIYOR:
				_bumerang_gecen += delta
				var sekme_suresi: float = BUMERANG_DONUS_GECIKMESI * BUMERANG_SEKME_PAYI
				if _bumerang_gecen >= BUMERANG_DONUS_GECIKMESI:
					var fazla: float = _bumerang_gecen - BUMERANG_DONUS_GECIKMESI
					oran = BUMERANG_SEKME_ORANI
					bumerang_durum = BumerangDurum.DONUYOR
					son_an = false
					if fazla > 0.0:
						oran = maxf(oran - fazla / donus_varis_suresi(), 0.0)
				elif _bumerang_gecen >= sekme_suresi:
					oran = BUMERANG_SEKME_ORANI
					bumerang_durum = BumerangDurum.BEKLIYOR
				else:
					var p: float = _bumerang_gecen / sekme_suresi
					var e: float = 1.0 - (1.0 - p) * (1.0 - p)  # Ease-out: dışarı doğru yavaşlayarak durur.
					oran = lerpf(_bumerang_baslangic_orani, BUMERANG_SEKME_ORANI, e)
					bumerang_durum = BumerangDurum.SEKIYOR
				return
			BumerangDurum.DONUYOR:
				oran = maxf(oran - delta / donus_varis_suresi(), 0.0)
				return
	oran = maxf(oran - delta / varis_suresi, 0.0)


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
	if bumerang_mi():
		match bumerang_durum:
			BumerangDurum.SEKIYOR, BumerangDurum.BEKLIYOR:
				var kalan_gecikme: float = maxf(BUMERANG_DONUS_GECIKMESI - _bumerang_gecen, 0.0)
				var donus_sure: float = maxf(BUMERANG_SEKME_ORANI - Arena.KALP_VARIS_ORANI, 0.0) * donus_varis_suresi()
				return kalan_gecikme + donus_sure
			BumerangDurum.DONUYOR:
				return maxf(oran - Arena.KALP_VARIS_ORANI, 0.0) * donus_varis_suresi()
	return maxf(oran - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi


# Kalbe en kısa sürede varacak ok (yakın ama yavaş bir ok, uzak ama hızlı bir oktan sonra varabilir).
# Aldatmaca: gerçekte ilk varacak ok saldırının kendi oklarındansa ve yolda yalancı ok varsa
# sarı (önce varacak) yalancıdadır; başka bir ok önce varacaksa sarı dürüsttür.
static func siradaki(oklar: Array) -> Ok:
	var en_yakin: Ok = null
	var yalanci_ok: Ok = null
	for ok: Ok in oklar:
		if ok.mavi:
			continue
		if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
			en_yakin = ok
		if ok.yalanci and (yalanci_ok == null or ok.kalan_sure() < yalanci_ok.kalan_sure()):
			yalanci_ok = ok
	if en_yakin != null and en_yakin.aldatmaca and yalanci_ok != null:
		return yalanci_ok
	return en_yakin


# Sahnede aktif okların sıradaki / soluk sıradaki bayraklarını ve hız kademesini işaretler.
# Bekleyen/seken bumeranglar soluk sarı taşır; hareket eden sıradaki ok tam parlaktır.
static func siradaki_isaretle(oklar: Array, kademe: int) -> Ok:
	var s := siradaki(oklar)
	for ok: Ok in oklar:
		var bekleyen: bool = ok.bumerang_carpisma_kapali_mi()
		ok.siradaki_mi = (ok == s) and not bekleyen
		ok.soluk_siradaki_mi = bekleyen
		if ok.siradaki_mi or ok.soluk_siradaki_mi:
			ok.hiz_kademesi = kademe
	return s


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


# Temadaki renk anahtarı: mavi ok hep mavi; kalbe ilk varacak normal ok kademe renginde;
# Su Oku normalde açık mavi gelir, sıradaki olunca kademe rengine döner; diğerleri beyaz.
func renk_anahtari() -> String:
	if mavi:
		return "mavi_ok"
	if siradaki_mi or soluk_siradaki_mi:
		return "siradaki_ok_%d" % hiz_kademesi
	return "su_ok" if skin == "su" else "ok"


func cizim_alfasi() -> float:
	if soluk_siradaki_mi:
		return clampf(Bumerang.SOLUK_ALFA_TABAN + Bumerang.SOLUK_ALFA_NABIZ * sin(_yas * Bumerang.SOLUK_NABIZ_HIZI), 0.1, 0.9)
	return 1.0


func _draw() -> void:
	var renk := Tema.renk(renk_anahtari())
	renk.a *= cizim_alfasi()
	var isima := Tema.efekt("isima") * (Bumerang.SOLUK_ISIMA_CARPANI if soluk_siradaki_mi else 1.0)
	var kalinlik := _kisa_kenar * KALINLIK_ORANI
	var k := olcek()
	var uc := _kisa_kenar * UC_ORANI * k
	var kuyruk := Vector2(-_kisa_kenar * UZUNLUK_ORANI * k, 0)
	if _arena != null:
		_iz_ciz(renk, kalinlik, isima, kuyruk)
	if mavi:
		_bas[0] = Vector2.ZERO
		_bas[1] = Vector2(-uc * 1.4, -uc * 0.8)
		_bas[2] = Vector2(-uc * 1.4, uc * 0.8)
		if isima > 0.0:
			var hale := Tema.renk("mavi_ok_parilti")
			hale.a = 0.58 * isima
			Isima.cizgi(self, kuyruk, Vector2.ZERO, hale, kalinlik * ISIMA_KATMANI * 3.0)
			hale.a = 0.52 * isima
			Isima.parilti(self, Vector2(-uc * 0.7, 0), uc * 3.0, hale)
		draw_line(kuyruk, Vector2(-uc, 0), renk, kalinlik * k, true)
		draw_colored_polygon(_bas, renk)
		var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
		cekirdek.a = 0.88
		draw_line(kuyruk * 0.82, Vector2(-uc * 0.35, 0.0), cekirdek, maxf(kalinlik * k * 0.42, 1.0), true)
		var y1: float = 0.4 + 0.6 * (0.5 + 0.5 * sin(_yas * 7.0))
		var y2: float = 0.4 + 0.6 * (0.5 + 0.5 * sin(_yas * 5.8 + 2.2))
		var r1 := cekirdek
		r1.a = y1
		var r2: Color = Tema.renk("mavi_ok_parilti").lerp(Color.WHITE, 0.55)
		r2.a = y2
		MaviOkCizim.yildiz_ciz(self, Vector2(kuyruk.x * 0.52, -uc * 0.95), uc * 0.48 * y1, r1)
		MaviOkCizim.yildiz_ciz(self, Vector2(kuyruk.x * 0.85, uc * 0.85), uc * 0.40 * y2, r2)
	else:
		OkCizim.ciz(self, skin, _kisa_kenar * UZUNLUK_ORANI * k, kalinlik * k, uc, renk, isima, _yas)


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
		c.a = 0.6 * kalan * ok_olcegi * renk.a
		_iz_renkler[i] = c
		if hale_var:
			c.a *= 0.55 * isima
			_iz_haleler[i] = c
	if hale_var:
		Isima.serit(self, _iz_noktalar, _iz_haleler, kalinlik * ISIMA_KATMANI * 2.0)
	draw_polyline_colors(_iz_noktalar, _iz_renkler, kalinlik * 0.9, true)

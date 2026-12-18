class_name Ok
extends Node2D

# Bir ok, geldiği yönde doğma çemberinden merkeze doğru ilerler.
# Konum ekran koordinatı olarak değil "oran" olarak tutulur (1 = çember, 0 = merkez);
# böylece ekran dönse bile ok yeni arenada aynı oranda yerinde kalır.

enum BumerangDurum { RUZGARLI, SEKIYOR, DONUYOR }

const UZUNLUK_ORANI := 0.07
const KALINLIK_ORANI := 0.008
const UC_ORANI := 0.022
const DOGUS_SURESI := 0.15     # Ok bu sürede küçükten tam boya büyür.
const DOGUS_BASLANGIC := 0.3   # Doğarkenki boyu (tam boyun oranı).
const IZ_NOKTA_SAYISI := 16
const ISIMA_KATMANI := 2.6     # Işımalı temada okun altındaki saydam kalın katman (kalınlık katı).
const BUMERANG_SEKME_ORANI := Bumerang.SEKME_ORANI
const BUMERANG_DONUS_GECIKMESI := Bumerang.DONUS_GECIKMESI
const BUMERANG_DONUS_SURE_CARPANI := Bumerang.DONUS_SURE_CARPANI
# Zaman Baloncuğu (spec §7.3): baloncuktaki ok yavaşladıkça izi uzar, soluklaşıp titreşir ve rengi soğuk
# tona (Tema "ulti_soguk") kayar.
const BALONCUK_IZ_UZAMA := 1.5     # Tam yavaşken iz bu kadar kat daha uzun.
const BALONCUK_SOGUK_TON := 0.5    # Tam yavaşken renk soğuk tona bu oranda kayar.
const BALONCUK_IZ_SOLUKLUK := 0.55 # Tam yavaşken izin saydamlık katı.
const BALONCUK_TITRESIM_HZ := 7.0  # İzin titreşme hızı (gerçek zamanla, ok yavaş olsa da sezilsin).
const BALONCUK_TITRESIM := 0.35    # Titreşimin iz saydamlığındaki payı.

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
var bumerang: bool = false  # Bumerang oku: ilk blokta seker, duraksamadan yavaşça geri döner (mavi/ısırık olmaz).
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
var baloncukta := false    # Ulti baloncuğunun içinde yavaşlıyor (oyun.gd her kare ayarlar).
var yavas_oran := 1.0      # O anki hız çarpanı (1 = tam hız); iz uzunluğu ve soğuk ton bundan.
var hiz_kademesi: int = 1:  # 1: yeşil, 2: sarı, 3: turuncu, 4: kırmızı.
	set(deger):
		var sinirli: int = clampi(deger, 1, 4)
		if sinirli != hiz_kademesi:
			hiz_kademesi = sinirli
			queue_redraw()
var _kisa_kenar := 0.0
var _yas := 0.0
var _titresim_zamani := 0.0  # Baloncukta izin titreşimi için yavaşlamamış saat.
var _arena: Arena
var _bumerang_baslangic_orani := 0.0
var _bumerang_gecen := 0.0
var _ruzgar_dagiliyor := false
var _ruzgar_dagilma_gecen := 0.0
var _ruzgar_dagilma_oran := 0.0
# Her karede yeniden dizi ayırmamak için okun kendi tampon dizileri (PLAN.md §17.4 / Görev 8).
var _bas := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _iz_noktalar := PackedVector2Array()
var _iz_renkler := PackedColorArray()
var _iz_haleler := PackedColorArray()
var _ruzgar_noktalar := PackedVector2Array()
var _ruzgar_renkler := PackedColorArray()
var _ruzgar_hale := PackedColorArray()
var _dagilma_cizgiler := PackedVector2Array()


func bumerang_mi() -> bool:
	return bumerang and not mavi and not isirik


func bumerang_ruzgarli_mi() -> bool:
	return bumerang_mi() and bumerang_durum == BumerangDurum.RUZGARLI


func bumerang_carpisma_kapali_mi() -> bool:
	return bumerang_mi() and bumerang_durum == BumerangDurum.SEKIYOR


func ruzgar_gorunur() -> bool:
	return bumerang_ruzgarli_mi()


func ruzgar_dagiliyor_mu() -> bool:
	return _ruzgar_dagiliyor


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
	_ruzgar_dagiliyor = true
	_ruzgar_dagilma_gecen = 0.0
	_ruzgar_dagilma_oran = oran
	bumerang_durum = BumerangDurum.SEKIYOR
	son_an = false


func ilerle(delta: float) -> void:
	_yas += delta
	if baloncukta:
		_titresim_zamani += delta / maxf(yavas_oran, ZamanBaloncugu.ULTI_YAVAS)  # Çarpanı geri al: gerçek zaman.
	if _ruzgar_dagiliyor:
		_ruzgar_dagilma_gecen += delta
		if _ruzgar_dagilma_gecen >= Bumerang.RUZGAR_DAGILMA_SURESI:
			_ruzgar_dagiliyor = false
	if bumerang_mi():
		match bumerang_durum:
			BumerangDurum.SEKIYOR:
				_bumerang_gecen += delta
				if _bumerang_gecen >= BUMERANG_DONUS_GECIKMESI:
					var fazla: float = _bumerang_gecen - BUMERANG_DONUS_GECIKMESI
					oran = BUMERANG_SEKME_ORANI
					bumerang_durum = BumerangDurum.DONUYOR
					son_an = false
					if fazla > 0.0:
						oran = maxf(oran - fazla / donus_varis_suresi(), 0.0)
				else:
					var p: float = _bumerang_gecen / BUMERANG_DONUS_GECIKMESI
					var e: float = 1.0 - (1.0 - p) * (1.0 - p)  # Yavaşlayarak tepeye çıkar, duraksamadan döner.
					oran = lerpf(_bumerang_baslangic_orani, BUMERANG_SEKME_ORANI, e)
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
			BumerangDurum.SEKIYOR:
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
# Su Oku ve Mavi Mızrak normalde açık mavi gelir, sıradaki olunca kademe rengine döner; diğerleri beyaz.
func renk_anahtari() -> String:
	if mavi:
		return "mavi_ok"
	if siradaki_mi or soluk_siradaki_mi:
		return "siradaki_ok_%d" % hiz_kademesi
	return "su_ok" if skin == "su" or skin == "mizrak" else "ok"


# 0..1: baloncuktaki yavaşlığın görsel gücü (soğuk ton ve iz).
func soguk_orani() -> float:
	return clampf(1.0 - yavas_oran, 0.0, 1.0) if baloncukta else 0.0


func iz_carpani() -> float:
	return 1.0 + BALONCUK_IZ_UZAMA * soguk_orani()


func cizim_alfasi() -> float:
	if soluk_siradaki_mi:
		return clampf(Bumerang.SOLUK_ALFA_TABAN + Bumerang.SOLUK_ALFA_NABIZ * sin(_yas * Bumerang.SOLUK_NABIZ_HIZI), 0.1, 0.9)
	return 1.0


func _draw() -> void:
	var renk := Tema.renk(renk_anahtari())
	renk.a *= cizim_alfasi()
	var soguk := soguk_orani()
	if soguk > 0.0:
		var a := renk.a
		renk = renk.lerp(Tema.renk("ulti_soguk"), BALONCUK_SOGUK_TON * soguk)
		renk.a = a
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
	if ruzgar_gorunur():
		_ruzgar_ciz(k, Tema.efekt("isima"))
	elif _ruzgar_dagiliyor:
		_ruzgar_dagilma_ciz(k, Tema.efekt("isima"))


# Rüzgarlı bumerangın önündeki şeffaf, akışkan rüzgar kalkanı (3 ince kıvrımlı şerit).
func _ruzgar_ciz(k: float, isima: float) -> void:
	var taban_renk: Color = Tema.renk(Bumerang.RUZGAR_RENK_ANAHTARI)
	var merkez := Vector2(-_kisa_kenar * Bumerang.RUZGAR_MERKEZ_GERI * k, 0.0)
	var r_taban: float = _kisa_kenar * Bumerang.RUZGAR_YARICAP * k
	var kalinlik: float = _kisa_kenar * Bumerang.RUZGAR_KALINLIK * k
	var dalga: float = _kisa_kenar * Bumerang.RUZGAR_DALGA_ORANI * k
	var n: int = Bumerang.RUZGAR_NOKTA_SAYISI
	if _ruzgar_noktalar.size() != n:
		_ruzgar_noktalar.resize(n)
		_ruzgar_renkler.resize(n)
		_ruzgar_hale.resize(n)
	var bolen: float = float(n - 1)
	# 3 şerit: [yarıçap katı, yay açısı katı, alfa katı, kalınlık katı, dalga fazı, akış yönü]
	var seritler: Array = [
		[1.00, 1.00, 1.00, 1.00, 0.0, 1.0],
		[1.16, 0.80, 0.62, 0.65, 2.1, -1.2],
		[0.85, 0.72, 0.55, 0.60, 4.3, 1.4],
	]
	for s_idx in seritler.size():
		var s: Array = seritler[s_idx]
		var r_s: float = r_taban * float(s[0])
		var yarim_aci: float = Bumerang.RUZGAR_YAY_ACISI * float(s[1])
		var tepe_alfa: float = Bumerang.RUZGAR_ALFA * float(s[2])
		var faz: float = float(s[4])
		var yon_hiz: float = Bumerang.RUZGAR_AKIS_HIZI * float(s[5])
		for i in n:
			var u: float = float(i) / bolen
			var a: float = lerpf(-yarim_aci, yarim_aci, u)
			var akis: float = sin(u * TAU + _yas * yon_hiz + faz) * dalga
			_ruzgar_noktalar[i] = merkez + Vector2.from_angle(a) * (r_s + akis)
			var c: Color = taban_renk
			c.a = tepe_alfa * sin(u * PI)  # Uçlarda 0: saydam uçta parlak nokta oluşmaz.
			_ruzgar_renkler[i] = c
			if s_idx == 0 and isima > 0.0:
				var h: Color = taban_renk
				h.a = c.a * 0.5 * isima * Bumerang.RUZGAR_ISIMA_CARPANI
				_ruzgar_hale[i] = h
		if s_idx == 0 and isima > 0.0:
			Isima.serit(self, _ruzgar_noktalar, _ruzgar_hale, kalinlik * ISIMA_KATMANI * 1.8)
		draw_polyline_colors(_ruzgar_noktalar, _ruzgar_renkler, maxf(kalinlik * float(s[3]), 1.0), true)


# İlk çarpmada rüzgar kalkanının çarpma noktasında yanlara ve dışa savrulup sönmesi (tek draw_multiline).
func _ruzgar_dagilma_ciz(k: float, isima: float) -> void:
	var p: float = clampf(_ruzgar_dagilma_gecen / Bumerang.RUZGAR_DAGILMA_SURESI, 0.0, 1.0)
	var e: float = 1.0 - (1.0 - p) * (1.0 - p)
	var kalan_alfa: float = (1.0 - p) * (1.0 - p)
	if kalan_alfa <= 0.01:
		return
	var x_fark: float = (oran - _ruzgar_dagilma_oran) * _arena.dogma_yaricapi if _arena != null else 0.0
	var merkez := Vector2(x_fark - _kisa_kenar * Bumerang.RUZGAR_MERKEZ_GERI * k, 0.0)
	var r_bas: float = _kisa_kenar * Bumerang.RUZGAR_YARICAP * k
	var savrulma_mesafe: float = e * _kisa_kenar * Bumerang.RUZGAR_DAGILMA_MESAFE
	var parca_sayisi: int = Bumerang.RUZGAR_DAGILMA_PARCA
	var toplam_nokta: int = parca_sayisi * 4  # Her parça 2 segment (4 uç nokta) kavisli çizgi.
	if _dagilma_cizgiler.size() != toplam_nokta:
		_dagilma_cizgiler.resize(toplam_nokta)
	var yarim_parca_aci: float = 0.18 * (1.0 - 0.35 * p)
	var yaz := 0
	for i in parca_sayisi:
		var u: float = float(i) / float(maxi(parca_sayisi - 1, 1))
		var a_orta: float = lerpf(-Bumerang.RUZGAR_YAY_ACISI, Bumerang.RUZGAR_YAY_ACISI, u)
		# Kalkanın içine (+X) değil, yanlara (±Y) ve dışa (-X) savrulur.
		var kayma_yon := Vector2(-0.65, sin(a_orta) * 1.25).normalized()
		var kayma: Vector2 = kayma_yon * savrulma_mesafe * (0.85 + 0.3 * absf(sin(a_orta)))
		var p0: Vector2 = merkez + Vector2.from_angle(a_orta - yarim_parca_aci) * r_bas + kayma
		var p1: Vector2 = merkez + Vector2.from_angle(a_orta) * (r_bas + _kisa_kenar * 0.005 * (1.0 - p)) + kayma
		var p2: Vector2 = merkez + Vector2.from_angle(a_orta + yarim_parca_aci) * r_bas + kayma
		_dagilma_cizgiler[yaz] = p0
		_dagilma_cizgiler[yaz + 1] = p1
		_dagilma_cizgiler[yaz + 2] = p1
		_dagilma_cizgiler[yaz + 3] = p2
		yaz += 4
	var renk: Color = Tema.renk(Bumerang.RUZGAR_RENK_ANAHTARI)
	renk.a = Bumerang.RUZGAR_ALFA * kalan_alfa
	var kalinlik: float = maxf(_kisa_kenar * Bumerang.RUZGAR_KALINLIK * (1.0 - 0.35 * p), 1.0)
	if isima > 0.0:
		var hale: Color = renk
		hale.a *= 0.55 * isima * Bumerang.RUZGAR_ISIMA_CARPANI
		draw_multiline(_dagilma_cizgiler, hale, kalinlik * ISIMA_KATMANI * 1.8, true)
	draw_multiline(_dagilma_cizgiler, renk, kalinlik, true)


# İz: oktan geriye incelip solan parçalar. Noktalar ekran (üst düğüm) koordinatından okun
# kendi koordinatına çevrilir. Üye diziler tekrar kullanılır (her karede yeni dizi ayrılmaz).
func _iz_ciz(renk: Color, kalinlik: float, isima: float, kuyruk: Vector2) -> void:
	var boy := Tema.efekt("iz") * _kisa_kenar * iz_carpani() - kuyruk.x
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
	var soguk := soguk_orani()
	var iz_alfa := 1.0
	if soguk > 0.0:  # Baloncukta soluk ve titreşen iz.
		var titresim := 0.5 + 0.5 * sin(_titresim_zamani * TAU * BALONCUK_TITRESIM_HZ)
		iz_alfa = lerpf(1.0, BALONCUK_IZ_SOLUKLUK * (1.0 - BALONCUK_TITRESIM + BALONCUK_TITRESIM * titresim), soguk)
	var bolen := float(sayi - 1)
	for i in sayi:
		var kalan := 1.0 - float(i) / bolen  # Oka yakın 1, uçta 0.
		var c := renk
		c.a = 0.6 * kalan * ok_olcegi * renk.a * iz_alfa
		_iz_renkler[i] = c
		if hale_var:
			c.a *= 0.55 * isima
			_iz_haleler[i] = c
	if hale_var:
		Isima.serit(self, _iz_noktalar, _iz_haleler, kalinlik * ISIMA_KATMANI * 2.0)
	draw_polyline_colors(_iz_noktalar, _iz_renkler, kalinlik * 0.9, true)

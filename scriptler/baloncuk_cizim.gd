class_name BaloncukCizim
extends Node2D

# Zaman Baloncuğu (ulti) görselleri (spec 2026-12-18 §7.3): açılış küresi ve örtü, dalgalanan kenar,
# dönen zaman halkaları, skinli kopya kalkanlar, son saniye yanıp sönmesi ve patlama (pop). Mantık
# ZamanBaloncugu'nda, besleme oyun.gd'de. Arena çiziminin altında durur: çekirdek, kalkan ve oklar üstte.
# Animasyonlar yalnız _process ile ilerler ve canli false iken (oyun dışında) donar. Boyutlar kalkan
# yarıçapından ve ekrandan, renkler Tema'dan (ulti_ortu, ulti_baloncuk), kopyanın rengi skinden gelir.

enum Evre { KAPALI, ACILIS, SURUYOR, PATLAMA }

const ORTU_AZAMI := 0.25           # Baloncuk dışını karartan örtünün en yüksek saydamlığı.
const IC_DOLGU_ALFA := 0.08        # Baloncuğun içindeki soluk dolgu.
const IC_KENAR_ALFA := 0.12        # İç kenar bandı (küre hissi); dolguyla toplamı ORTU_AZAMI'yı geçmez.
const IC_KENAR_KATMAN := 3         # Bant kenara doğru koyulaşan bu kadar ince katmandan oluşur (yumuşak geçiş).
const IC_KENAR_GENISLIK := 0.2     # İç kenar bandının genişliği (baloncuk yarıçapı oranı).
const KENAR_KALINLIK := 0.006      # Kenar çizgisinin kalınlığı (kısa kenar oranı).
const KENAR_NOKTA := 96
# Kenar dalgalanması: 2–3 sinüs bindirmesi. [çevredeki dalga sayısı, genlik (yarıçap oranı), hız (rad/sn)]
const DALGALAR := [[3.0, 0.008, 0.9], [5.0, 0.0045, -1.4], [8.0, 0.0025, 2.2]]
# Zaman motifi: eşmerkezli kesik halkalar. [yarıçap oranı, dönüş hızı (rad/sn), parça sayısı]
const HALKALAR := [[0.4, 0.35, 3], [0.62, -0.25, 4], [0.82, 0.18, 6]]
const HALKA_ALFA := 0.16
const HALKA_DOLULUK := 0.6         # Her parçanın kendi dilimini doldurma oranı (kalanı boşluk).
const YON_VURGU_ALFA := 0.35       # Kalkanın baktığı çeyrekte kenarın ek parlaklığı (kopya buradan çıkar).
const SON_SANIYE := 1.0            # Bitiş uyarısı bu kadar saniye kala başlar.
const YANIP_SONME_BAS := 3.0       # Yanıp sönme frekansı son saniyenin başında (Hz)...
const YANIP_SONME_SON := 11.0      # ...ve sonunda (Hz): hızlanarak.
const YANIP_SONME_TABAN := 0.2     # Yanıp sönmede kenar alfasının en düşük değeri.
const KOPYA_KALINLIK := 0.2        # Kopya kalkan kalınlığı (kalkan yarıçapı oranı; ana kalkanla aynı ölçek).
const KOPYA_BUYUME := 0.4          # Kopya yol boyunca kalınlıkça bu kadar büyür.
const KOPYA_IZ := [[0.035, 0.4], [0.07, 0.18]]  # Kısa iz: [kaç sn geriden, saydamlık katı]
const PATLAMA_KALINLIK := 2.5      # Patlama dalgasının kenar kalınlığı katı (başta).

var arena: Arena
var stil: String = KalkanCizim.VARSAYILAN:  # Kopya kalkanın skini (oyuncunun kalkanı).
	set(deger):
		stil = deger if KalkanCizim.gecerli_mi(deger) else KalkanCizim.VARSAYILAN
var canli := true  # false iken (duraklatma, oyun dışı) bütün animasyonlar donar.
var _ekran := Vector2.ZERO
var _evre: int = Evre.KAPALI
var _t := 0.0          # Evrenin içinde geçen süre (sn).
var _zaman := 0.0      # Dalgalanma ve dönen halkaların saati.
var _kalan := INF      # Ultinin kalan süresi (guncelle'den); son saniye yanıp sönmesi buna bağlı.
var _kopyalar: Array = []
var _kalkan_yon: int = Yon.YUKARI


func ayarla(arena_: Arena, ekran: Vector2) -> void:
	arena = arena_
	_ekran = ekran
	queue_redraw()


# Ulti başladı: küre çekirdekten büyür, örtü iner.
func ac() -> void:
	_evre = Evre.ACILIS
	_t = 0.0
	_kalan = INF
	_kopyalar = []
	queue_redraw()


# Ulti süresi doldu: baloncuk ekran kenarına kadar genişleyip saydamlaşır, örtü kalkar.
func kapat_patlama() -> void:
	if _evre == Evre.KAPALI:
		return
	_evre = Evre.PATLAMA
	_t = 0.0
	_kopyalar = []
	queue_redraw()


# Ölüm, devam, ekran değişimi: anında gizlenir.
func iptal() -> void:
	_evre = Evre.KAPALI
	_t = 0.0
	_kalan = INF
	_kopyalar = []
	queue_redraw()


# Ulti sürerken her kare: kalan süre, uçan kopyalar ({ "yon", "t" }) ve kalkanın yönü.
func guncelle(kalan: float, kopyalar: Array, kalkan_yon: int) -> void:
	_kalan = kalan
	_kopyalar = kopyalar.duplicate()
	_kalkan_yon = kalkan_yon
	queue_redraw()


func gorunur() -> bool:
	return _evre != Evre.KAPALI


func _process(delta: float) -> void:
	if _evre == Evre.KAPALI or not canli:
		return
	_t += delta
	_zaman += delta
	if _evre == Evre.ACILIS and _t >= ZamanBaloncugu.ACILIS_SURE:
		_evre = Evre.SURUYOR
		_t = 0.0
	elif _evre == Evre.PATLAMA and _t >= ZamanBaloncugu.BITIS_SURE:
		_evre = Evre.KAPALI
		_t = 0.0
	queue_redraw()


func _balon_r() -> float:
	return ZamanBaloncugu.balon_yaricapi(arena.kalkan_yaricapi) if arena != null else 0.0


# Patlamanın vardığı yarıçap: merkezden en uzak ekran köşesi (merkez ekranın ortasında: köşegenin yarısı).
func _patlama_hedefi() -> float:
	if arena == null:
		return 0.0
	var ekran: Vector2 = _ekran if _ekran != Vector2.ZERO else arena.merkez * 2.0
	var en: float = 0.0
	for kose: Vector2 in [Vector2.ZERO, Vector2(ekran.x, 0.0), Vector2(0.0, ekran.y), ekran]:
		en = maxf(en, kose.distance_to(arena.merkez))
	return en


func _acilis_orani() -> float:
	var p: float = clampf(_t / ZamanBaloncugu.ACILIS_SURE, 0.0, 1.0)
	return 1.0 - pow(1.0 - p, 3.0)  # Ease-out: hızlı açılır, yumuşak oturur.


func _patlama_orani() -> float:
	var p: float = clampf(_t / ZamanBaloncugu.BITIS_SURE, 0.0, 1.0)
	return 1.0 - (1.0 - p) * (1.0 - p)


# Baloncuğun o anki yarıçapı (dalgalanmasız).
func yaricap() -> float:
	match _evre:
		Evre.ACILIS:
			return _balon_r() * _acilis_orani()
		Evre.SURUYOR:
			return _balon_r()
		Evre.PATLAMA:
			return lerpf(_balon_r(), _patlama_hedefi(), _patlama_orani())
	return 0.0


# Baloncuğun genel saydamlığı: açılış ve süre boyunca 1, patlamada 0'a iner.
func alfa() -> float:
	match _evre:
		Evre.ACILIS, Evre.SURUYOR:
			return 1.0
		Evre.PATLAMA:
			return 1.0 - clampf(_t / ZamanBaloncugu.BITIS_SURE, 0.0, 1.0)
	return 0.0


func ortu_alfasi() -> float:
	match _evre:
		Evre.ACILIS:
			return ORTU_AZAMI * _acilis_orani()
		Evre.SURUYOR:
			return ORTU_AZAMI
		Evre.PATLAMA:
			return ORTU_AZAMI * alfa()
	return 0.0


# Kenar çizgisinin saydamlığı: son SON_SANIYE'de hızlanarak yanıp söner. Faz kalan süreden hesaplanır,
# böylece duraklatmada (kalan donunca) yanıp sönme de donar.
func kenar_alfasi() -> float:
	var a: float = alfa()
	if _evre == Evre.SURUYOR and _kalan < SON_SANIYE:
		var gecen: float = clampf(SON_SANIYE - _kalan, 0.0, SON_SANIYE)
		var faz: float = TAU * (YANIP_SONME_BAS * gecen
			+ (YANIP_SONME_SON - YANIP_SONME_BAS) * gecen * gecen / (2.0 * SON_SANIYE))
		a *= lerpf(YANIP_SONME_TABAN, 1.0, 0.5 + 0.5 * cos(faz))
	return a


func _draw() -> void:
	if arena == null or _evre == Evre.KAPALI:
		return
	var r: float = yaricap()
	var isima: float = Tema.efekt("isima")
	var renk: Color = Tema.renk("ulti_baloncuk")
	_ortu_ciz(r)
	if r <= 1.0:
		return
	var a: float = alfa()
	_dolgu_ciz(r, renk, a)
	if _evre != Evre.PATLAMA:
		_halkalari_ciz(r, renk, a)
	_kenar_ciz(r, renk, isima)
	for kopya: Dictionary in _kopyalar:
		_kopya_ciz(kopya)


# Baloncuğun dışı: merkezden en uzak köşeye kadar tek kalın halka (içi kararmaz).
func _ortu_ciz(r: float) -> void:
	var a: float = ortu_alfasi()
	if a <= 0.0:
		return
	var dis: float = _patlama_hedefi() + arena.kisa_kenar * 0.05
	if dis <= r:
		return
	var renk: Color = Tema.renk("ulti_ortu")
	renk.a = a
	draw_arc(arena.merkez, (r + dis) * 0.5, 0.0, TAU, KENAR_NOKTA, renk, dis - r)


# Yumuşak küre: soluk dolgu ve kenara doğru biraz daha dolu bir bant (toplam en fazla ORTU_AZAMI).
func _dolgu_ciz(r: float, renk: Color, a: float) -> void:
	var dolgu := renk
	dolgu.a = IC_DOLGU_ALFA * a
	draw_circle(arena.merkez, r, dolgu, true, -1.0, true)
	var bant := renk
	bant.a = IC_KENAR_ALFA * a / float(IC_KENAR_KATMAN)
	for i in IC_KENAR_KATMAN:
		var g: float = r * IC_KENAR_GENISLIK * float(IC_KENAR_KATMAN - i) / float(IC_KENAR_KATMAN)
		draw_arc(arena.merkez, r - g * 0.5, 0.0, TAU, KENAR_NOKTA, bant, g, true)


# Zaman motifi: içte soluk, yavaş ve sırayla ters dönen kesik halkalar.
func _halkalari_ciz(r: float, renk: Color, a: float) -> void:
	var c := renk
	c.a = HALKA_ALFA * a
	var kal: float = maxf(arena.kisa_kenar * KENAR_KALINLIK * 0.5, 1.0)
	for halka: Array in HALKALAR:
		var hr: float = r * float(halka[0])
		var parca: int = int(halka[2])
		var dilim: float = TAU / float(parca)
		var bas: float = _zaman * float(halka[1])
		for i in parca:
			var a0: float = bas + dilim * float(i)
			draw_arc(arena.merkez, hr, a0, a0 + dilim * HALKA_DOLULUK, 16, c, kal, true)


# Kenar: 2–3 sinüs bindirmesiyle yavaşça dalgalanan ince parlak çizgi; patlamada kalınlaşıp söner.
func _kenar_ciz(r: float, renk: Color, isima: float) -> void:
	var a: float = kenar_alfasi()
	if a <= 0.0:
		return
	var noktalar := PackedVector2Array()
	noktalar.resize(KENAR_NOKTA + 1)
	var genlik: float = minf(_balon_r() / r, 1.0)  # Dalga boyu mutlak kalır: patlamada büyüyüp yamulmaz.
	for i in KENAR_NOKTA + 1:
		var aci: float = TAU * float(i) / float(KENAR_NOKTA)
		var dr := 0.0
		for d: Array in DALGALAR:
			dr += float(d[1]) * sin(float(d[0]) * aci + _zaman * float(d[2]))
		noktalar[i] = arena.merkez + Vector2.from_angle(aci) * r * (1.0 + dr * genlik)
	var kal: float = maxf(arena.kisa_kenar * KENAR_KALINLIK, 1.2)
	if _evre == Evre.PATLAMA:
		kal *= lerpf(PATLAMA_KALINLIK, 1.0, _patlama_orani())
	var cizgi := renk
	cizgi.a = 0.9 * a
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * a * isima
		var haleler := PackedColorArray()
		haleler.resize(noktalar.size())
		haleler.fill(hale)
		Isima.serit(self, noktalar, haleler, kal * 4.0, true)
	draw_polyline(noktalar, cizgi, kal, true)
	if _evre != Evre.PATLAMA and _kalkan_yon != Yon.YOK:
		# Kalkanın baktığı çeyrek biraz daha parlak: kopya oradan çıkar.
		var vurgu := renk
		vurgu.a = YON_VURGU_ALFA * a
		var yarim: float = KalkanCizim.YAY_GENISLIGI * 0.5
		var orta: float = Yon.aci(_kalkan_yon)
		draw_arc(arena.merkez, r, orta - yarim, orta + yarim, 24, vurgu, kal * 2.0, true)


# Kopya kalkan: oyuncunun skininde, kalkan yarıçapından dışa ease-out ile gider, saydamlaşır, hafifçe
# büyür; arkasında iki soluk hayaletten kısa bir iz.
func _kopya_ciz(kopya: Dictionary) -> void:
	var t: float = float(kopya.get("t", 0.0))
	var yon: int = int(kopya.get("yon", _kalkan_yon))
	var kr: float = arena.kalkan_yaricapi
	for iz: Array in KOPYA_IZ:
		var ti: float = t - float(iz[0])
		if ti > 0.0:
			_kopya_parcasi_ciz(yon, ti, kr, float(iz[1]))
	_kopya_parcasi_ciz(yon, t, kr, 1.0)


func _kopya_parcasi_ciz(yon: int, t: float, kr: float, kat: float) -> void:
	var p: float = clampf(t / ZamanBaloncugu.KOPYA_SURE, 0.0, 1.0)
	var guc: float = ZamanBaloncugu.kopya_saydamligi(t) * kat
	if guc <= 0.01:
		return
	var kalinlik: float = kr * KOPYA_KALINLIK * (1.0 + KOPYA_BUYUME * p)
	KalkanCizim.ciz(self, stil, arena.merkez, ZamanBaloncugu.kopya_yaricapi(t, kr), Yon.aci(yon), kalinlik,
		0.0, _zaman, guc)

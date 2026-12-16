extends Node2D

# Kalbin önündeki 90 derecelik kalın yay. Çarpışma için yönü (yon) anında değişir; ekranda ise
# DONUS_SURESI içinde yumuşakça döner (gorunen_aci). Blokta kısa bir an parlar ve şişer.
# Çifte kalkan açıkken tam karşısında ikinci bir yay çizilir; kalan süreyle solup incelir.

const YAY_GENISLIGI := PI / 2.0
const KALINLIK_ORANI := 0.022
const NOKTA_SAYISI := 32
const DONUS_SURESI := 0.08     # Görünen dönüş (oynanışı etkilemez).
const PARLAMA_SURESI := 0.18   # Blok parlamasının sönme süresi.
const PARLAMA_SISME := 0.35    # Parlarken kalınlık bu oranda artar.
const KIL_PARLAMA_SURESI := 0.30  # Kıl payı ve seri basamağı renkli kalkan parlaması süresi (sn).
const GERI_TEPME_ORAN := 0.012    # Blokta çekirdeğe doğru itme mesafesi (kısa kenar oranı).
const GERI_TEPME_SURESI := 0.12   # Geri tepme çıkış + yaylanarak dönüş süresi (sn).

var arena: Arena
var skin: String = KalkanCizim.VARSAYILAN:
	set(deger):
		var gecerli: String = deger if KalkanCizim.gecerli_mi(deger) else KalkanCizim.VARSAYILAN
		if gecerli != skin:
			skin = gecerli
			queue_redraw()
var yon: int = Yon.YUKARI
var karsi_oran := 0.0  # 0 = karşı kalkan yok, 1 = tam
var gorunen_aci := Yon.aci(Yon.YUKARI)
var parlama := 0.0     # 1 = blok anı, 0 = söndü
var kil_parlama := 0.0  # 1 = kıl payı / seri basamağı parlaması, 0 = söndü
var _kil_parlama_renk := Color(0.0, 0.0, 0.0, 0.0)  # Boşsa Tema.renk("vurgu") kullanılır.

var _zaman: float = 0.0
var _donus_bas := gorunen_aci
var _donus_hedef := gorunen_aci
var _donus_gecen := DONUS_SURESI
var _tepme := 0.0           # 1 = blok anı, 0 = söndü (yalnız görüntü).
var _tepme_yonu: int = Yon.YOK


# Görünen açıdan hedef yöne gidilecek açı: en kısa yoldan; tam karşıya giderken saat yönünde
# (+180°). Dönüş yarıdayken gelen kaydırma bulunduğu açıdan devam eder.
static func hedef_aci(gorunen: float, hedef: float) -> float:
	var fark := wrapf(hedef - gorunen, -PI, PI)
	if absf(absf(fark) - PI) < 0.001:
		fark = PI
	return gorunen + fark


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


func cevir(y: int) -> void:
	if y == Yon.YOK or y == yon:
		return
	yon = y
	_donus_bas = gorunen_aci
	_donus_hedef = hedef_aci(gorunen_aci, Yon.aci(y))
	_donus_gecen = 0.0
	queue_redraw()


func sifirla() -> void:
	yon = Yon.YUKARI
	karsi_oran = 0.0
	parlama = 0.0
	kil_parlama = 0.0
	_kil_parlama_renk = Color(0.0, 0.0, 0.0, 0.0)
	gorunen_aci = Yon.aci(Yon.YUKARI)
	_donus_bas = gorunen_aci
	_donus_hedef = gorunen_aci
	_donus_gecen = DONUS_SURESI
	_tepme = 0.0
	_tepme_yonu = Yon.YOK
	queue_redraw()


func karsi_goster(oran: float) -> void:
	var yeni: float = maxf(oran, 0.0)
	if yeni == 0.0:
		if karsi_oran == 0.0:
			return
		karsi_oran = 0.0
		queue_redraw()
		return
	if is_equal_approx(yeni, karsi_oran):
		return
	karsi_oran = yeni
	queue_redraw()


func parla() -> void:
	parlama = 1.0
	queue_redraw()


# Blok anında kalkanı okun geldiği yönün tersine (çekirdeğe doğru) kısa iter; art arda bloklarda yeniden başlar.
func geri_tep(ok_yonu: int) -> void:
	_tepme = 1.0
	_tepme_yonu = ok_yonu
	queue_redraw()


# Kıl payı (varsayılan Tema.renk("vurgu")) veya seri basamağı (seri rengi) için renkli kalkan parlaması.
func kil_parla(renk: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	kil_parlama = 1.0
	_kil_parlama_renk = renk
	queue_redraw()


func _process(delta: float) -> void:
	_zaman += delta
	gorunum_ilerle(delta)
	if skin != KalkanCizim.VARSAYILAN and arena != null:
		queue_redraw()


# Dönüşü ve parlamayı ilerletir (oyun duraklasa da kısa animasyonlar biter).
func gorunum_ilerle(delta: float) -> void:
	var degisti := false
	if _donus_gecen < DONUS_SURESI:
		_donus_gecen = minf(_donus_gecen + delta, DONUS_SURESI)
		var x := _donus_gecen / DONUS_SURESI
		gorunen_aci = lerpf(_donus_bas, _donus_hedef, 1.0 - (1.0 - x) * (1.0 - x))
		if _donus_gecen >= DONUS_SURESI:
			gorunen_aci = wrapf(_donus_hedef, -PI, PI)  # Açı büyüyüp gitmesin.
			_donus_bas = gorunen_aci
			_donus_hedef = gorunen_aci
		degisti = true
	if parlama > 0.0:
		parlama = maxf(parlama - delta / PARLAMA_SURESI, 0.0)
		degisti = true
	if kil_parlama > 0.0:
		kil_parlama = maxf(kil_parlama - delta / KIL_PARLAMA_SURESI, 0.0)
		degisti = true
	if _tepme > 0.0:
		_tepme = maxf(_tepme - delta / GERI_TEPME_SURESI, 0.0)
		degisti = true
	if degisti:
		queue_redraw()


func _tepme_miktari() -> float:
	if _tepme <= 0.0 or arena == null:
		return 0.0
	var x := 1.0 - _tepme
	# İlk %30'da hızlı çıkış, kalan %70'te yumuşak dönüş.
	var m: float
	if x < 0.3:
		m = x / 0.3
	else:
		var t := (x - 0.3) / 0.7
		m = (1.0 - t) * (1.0 - t)
	return m * GERI_TEPME_ORAN * arena.kisa_kenar


func _draw() -> void:
	if arena == null:
		return
	var ana_merkez := arena.merkez
	var karsi_merkez := arena.merkez
	if _tepme > 0.0 and _tepme_yonu != Yon.YOK:
		var ofset := -Yon.vektor(_tepme_yonu) * _tepme_miktari()
		if _tepme_yonu == Yon.ters(yon) and karsi_oran > 0.0:
			karsi_merkez += ofset
		else:
			ana_merkez += ofset
	var kalinlik := arena.kisa_kenar * KALINLIK_ORANI * (1.0 + PARLAMA_SISME * maxf(parlama, kil_parlama))
	KalkanCizim.ciz(self, skin, ana_merkez, arena.kalkan_yaricapi, gorunen_aci, kalinlik, parlama, _zaman, 1.0)
	if kil_parlama > 0.0:
		var renk: Color = _kil_parlama_renk if _kil_parlama_renk.a > 0.0 else Tema.renk("vurgu")
		var bas := gorunen_aci - YAY_GENISLIGI * 0.5
		var son := gorunen_aci + YAY_GENISLIGI * 0.5
		var isima := Tema.efekt("isima")
		if isima > 0.0:
			var hale := renk
			hale.a = 0.65 * isima * kil_parlama
			Isima.yay(self, ana_merkez, arena.kalkan_yaricapi, bas, son, NOKTA_SAYISI, hale, kalinlik * 3.4)
		var ust := renk.lerp(Color.WHITE, 0.35 * kil_parlama)
		ust.a = clampf(kil_parlama * 0.92, 0.0, 1.0)
		draw_arc(ana_merkez, arena.kalkan_yaricapi, bas, son, NOKTA_SAYISI, ust, kalinlik * 1.15, true)
	if karsi_oran > 0.0:
		KalkanCizim.ciz(self, skin, karsi_merkez, arena.kalkan_yaricapi, gorunen_aci + PI,
			kalinlik * (0.5 + 0.5 * karsi_oran), parlama * 0.5, _zaman, 0.35 + 0.65 * karsi_oran)

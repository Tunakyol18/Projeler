extends Node2D

# Kalbi ve koruma halkasını çizer. Boyutlar Arena'dan, renkler Tema'dan gelir.

const KALP_NOKTA_SAYISI := 48
const UNLEM_ARA_ORANI := 0.045       # Kıskaç ünleminin kalkan üst çeperinden uzaklığı (kısa kenar oranı).
const UNLEM_BOY_ORANI := 0.075       # Ünlemin toplam yüksekliği.
const UNLEM_KALINLIK_ORANI := 0.017  # Ünlem çizgisi kalınlığı.
const KALP_PARLAMA_KATI := 2.4       # Kıskaç uyarısında kalp ardındaki parıltı yarıçapı (kalp yarıçapı katı).
const KALKAN_KALINLIK_ORANI := 0.022  # Savurma yayının kalınlığı / kısa kenar (oyunun kalkanıyla aynı).

var arena: Arena
var skin: String = CekirdekCizim.VARSAYILAN:
	set(deger):
		var gecerli: String = deger if CekirdekCizim.gecerli_mi(deger) else CekirdekCizim.VARSAYILAN
		if gecerli != skin:
			skin = gecerli
			queue_redraw()
var halka_stil: String = KalkanCizim.VARSAYILAN:  # Tam kalkan seçili kalkan skininin stilinde çizilir.
	set(deger):
		var gecerli: String = deger if KalkanCizim.gecerli_mi(deger) else KalkanCizim.VARSAYILAN
		if gecerli != halka_stil:
			halka_stil = gecerli
			queue_redraw()
var hiz_kademesi: int = 1:
	set(deger):
		var sinirli: int = clampi(deger, 1, 4)
		if sinirli != hiz_kademesi:
			hiz_kademesi = sinirli
var halka_var := false
var halka_gizli := false:  # Hayalet "HALKA" gösteriminde gerçek halka geçici olarak gizlenir.
	set(deger):
		if deger != halka_gizli:
			halka_gizli = deger
			queue_redraw()
var uyari := 0.0:  # Kıskaç uyarısı parlaklığı (0–1); ünlem ve kalp eşzamanlı parlar (PLAN.md §25).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, uyari):
			uyari = k
			queue_redraw()
var kalp_gorunur := true:  # Kaybetme canlandırması kalbi devralırken gizlenir.
	set(deger):
		if deger != kalp_gorunur:
			kalp_gorunur = deger
			queue_redraw()
var zafer_parilti := 0.0:  # 0→1: boss zaferinde merkezden büyüyüp sönen ışık.
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, zafer_parilti):
			zafer_parilti = k
			queue_redraw()
var _halka_belirme := 1.0   # 0→1: halka yeni kazanılınca büyüyerek belirir
var _kirilma := 1.0         # 0→1: halka kırılınca parçalara ayrılıp kaybolur (1 = efekt yok)
var _zaman := 0.0           # Nabız ve dönen ışık için geçen süre (yalnızca halka varken/kırılırken akar)
var _halka_tween: Tween
# Kalkan savurması yayları (PLAN.md §43): yönler ve ilerleme oranı; boşsa çizilmez.
var savurma_yonler: Array[int] = []
var savurma_oran := 0.0


func _process(delta: float) -> void:
	if kalp_gorunur or halka_var or _kirilma < 1.0 or zafer_parilti > 0.0 or not savurma_yonler.is_empty():
		_zaman += delta
		queue_redraw()


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# Savurmanın yaylarını günceller (boş yön listesi = savurma yok).
func savurma_ayarla(yonler_: Array, oran_: float) -> void:
	if yonler_.is_empty() and savurma_yonler.is_empty() and is_equal_approx(oran_, savurma_oran):
		return
	savurma_yonler.assign(yonler_)
	savurma_oran = oran_
	queue_redraw()


func halka_kazanildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = true
	_halka_belirme = 0.0
	_kirilma = 1.0
	_halka_tween = create_tween()
	_halka_tween.tween_method(_belirme_ayarla, 0.0, 1.0, HalkaCizim.BELIRME_SURESI).set_trans(Tween.TRANS_LINEAR)


func halka_kirildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	_kirilma = 0.0
	_halka_tween = create_tween()
	_halka_tween.tween_method(_kirilma_ayarla, 0.0, 1.0, HalkaCizim.KIRILMA_SURESI)


func halka_sifirla() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	_halka_belirme = 1.0
	_kirilma = 1.0
	zafer_parilti = 0.0
	queue_redraw()


# Boss zaferinde merkezden büyüyüp sönen ışık; ağır çekimde de gerçek hızda akar.
func zafer_patlamasi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	zafer_parilti = 0.0
	_halka_tween = create_tween()
	_halka_tween.set_ignore_time_scale(true)
	_halka_tween.tween_method(_zafer_parilti_ayarla, 0.0, 1.0, 0.6)


func _zafer_parilti_ayarla(deger: float) -> void:
	zafer_parilti = deger


func _belirme_ayarla(deger: float) -> void:
	_halka_belirme = deger
	queue_redraw()


func _kirilma_ayarla(deger: float) -> void:
	_kirilma = deger
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var isima := Tema.efekt("isima")
	if kalp_gorunur:
		CekirdekCizim.ciz(self, skin, arena.merkez, arena.kalp_yaricapi, _zaman, hiz_kademesi, uyari)
	if uyari > 0.0:
		_unlem_ciz(isima)
	if not halka_gizli:
		if halka_var:
			HalkaCizim.ciz(self, arena.merkez, arena.halka_yaricapi, _zaman, _halka_belirme, 0.0, halka_stil)
		elif _kirilma < 1.0:
			HalkaCizim.ciz(self, arena.merkez, arena.halka_yaricapi, _zaman, 1.0, _kirilma, halka_stil)
	if zafer_parilti > 0.0:
		var yaricap := arena.kisa_kenar * lerpf(0.15, 0.9, zafer_parilti)
		var renk := Tema.renk("vurgu")
		renk.a = 1.0 - zafer_parilti
		Isima.parilti(self, arena.merkez, yaricap, renk)
	if not savurma_yonler.is_empty():
		_savurma_ciz()


# Kalkan savurması: seçili kalkan stilinin yayı, kalkan yarıçapından arena kenarına kayar ve sona
# doğru saydamlaşıp incelir (oyunun kalkanıyla aynı stil).
func _savurma_ciz() -> void:
	var s := arena.kisa_kenar
	var oran := clampf(savurma_oran, 0.0, 1.0)
	var r := lerpf(arena.kalkan_yaricapi, arena.dogma_yaricapi, oran)
	var kalinlik := s * KALKAN_KALINLIK_ORANI * (1.0 - 0.25 * oran)
	var guc := 1.0 - 0.6 * oran
	for yon: int in savurma_yonler:
		KalkanCizim.ciz(self, halka_stil, arena.merkez, r, Yon.aci(yon), kalinlik, 0.0, _zaman, guc)


# Kıskaç uyarısı ünlemi: kalkanın hemen üstünde, yuvarlak uçlu gövde + altta nokta.
func _unlem_ciz(isima: float) -> void:
	var s := arena.kisa_kenar
	var boy := s * UNLEM_BOY_ORANI
	var kalinlik := s * UNLEM_KALINLIK_ORANI
	var r := kalinlik * 0.5
	var merkez_y := arena.merkez.y - (arena.kalkan_yaricapi + s * UNLEM_ARA_ORANI + boy * 0.5)
	var merkez := Vector2(arena.merkez.x, merkez_y)
	var renk := Tema.renk("vurgu")
	if isima > 0.0:
		var hale := renk
		hale.a = 0.6 * uyari * isima
		Isima.parilti(self, merkez, boy * 1.15, hale)
	renk.a = uyari
	var ust_y := merkez_y - boy * 0.5
	var govde_boy := boy * 0.65
	var cizgi_ust := ust_y + r
	var cizgi_alt := maxf(ust_y + govde_boy - r, cizgi_ust)
	# Saydamlıkta üst üste binmeyen tek parça yuvarlak uçlu kapsül çokgeni.
	var kapsul := PackedVector2Array()
	for i in range(0, 9):
		var a := PI + PI * float(i) / 8.0
		kapsul.append(Vector2(merkez.x + cos(a) * r, cizgi_ust + sin(a) * r))
	for i in range(0, 9):
		var a := PI * float(i) / 8.0
		kapsul.append(Vector2(merkez.x + cos(a) * r, cizgi_alt + sin(a) * r))
	draw_colored_polygon(kapsul, renk)
	var nokta_r := kalinlik * 0.65  # Çap = kalınlık × 1,3.
	var nokta_y := merkez_y + boy * 0.5 - nokta_r
	draw_circle(Vector2(merkez.x, nokta_y), nokta_r, renk, true, -1.0, true)


# Yumuşak uçlu, simetrik cam kalp silüeti (CekirdekCizim üzerinden).
static func kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	return CekirdekCizim.kalp_noktalari(merkez, yaricap)

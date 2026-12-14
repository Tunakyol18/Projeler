class_name IzgaraArkaPlan
extends Control

# Menü ve oyunun arkasındaki hafif ızgara + merkezden kenara radyal ışıma (renkler temadan).
# Oyun sırasında seri katmanına göre büyüyen halkalar, blok dalgaları ve çöküş efekti çizer.
# Parlama kapalıysa ışıma çizilmez, halkalar ve dalgalar yarı saydamlıkta kalır.

const IZGARA_ARALIK := 0.045       # Çizgi aralığı / kısa kenar.
const CIZGI_KALINLIK := 1.0
const ISIMA_YARICAP := 0.75        # Işıma yarıçapı / ekranın uzun kenarı.
const IZGARA_KATMAN_ARTISI := 0.15 # Katman başına ızgara saydamlık artışı.

const HALKA_ILK_YARICAP := 0.42    # İlk halkanın yarıçapı / kısa kenar.
const HALKA_ARALIK := 0.11         # Halkalar arası / kısa kenar.
const HALKA_KALINLIK := 0.004      # Kısa kenar oranı.
const HALKA_SALINIM := 0.012       # Nabız genliği / kısa kenar.
const HALKA_ALFA := 0.22           # Temel saydamlık.
const HALKA_GECIS := 0.6           # Katman değişince yeni halkanın belirme / çöküş süresi (sn).
const DALGA_HIZI := 1.1            # Blok dalgasının genişleme hızı (kısa kenar / sn).
const DALGA_OMUR := 0.7
const DALGA_ALFA := 0.35
const COKUS_SURESI := 0.5
const EN_COK_DALGA := 6
const EN_YUKSEK_KATMAN := 3

# Süreye bağlı ızgara kademeleri (uzun oyun madde 6). Kapatmak için false / 0.0 yap.
const IZGARA_KADEMELERI_ACIK := true
const IZGARA_ETKI_GUCU := 1.0
const KADEME_ESIKLERI: Array[float] = [100.0, 250.0, 500.0, 1000.0]
const KADEME_GECIS_SURESI := 2.0    # Kademe etkilerinin yavaş belirme/sönme süresi (sn).
const DALGALANMA_GENLIK := 0.0045   # Kademe 1+: sinüs kayma genliği / kısa kenar.
const DALGALANMA_HIZ := 0.9         # rad/sn (~7 sn periyot).
const DALGALANMA_FREKANS := 10.0    # Merkezden dışa dalga sıklığı / kısa kenar.
const DALGALANMA_PARCA := 12        # Çizgi başına segment sayısı (mobil akıcılık için).
const SURE_NABIZ_HIZ := 1.4         # Kademe 2+: yavaş nabız hızı (rad/sn, ~4.5 sn periyot).
const SURE_NABIZ_ARTIS := 0.25      # Kademe 2+: en çok parlaklık artışı.
const KAYMA_ARALIK := 6.0           # Kademe 3+: nadir hücre bloğu kayması arası (sn).
const KAYMA_SURE := 2.5             # Kademe 3+: yavaş kayıp yerine dönme süresi (sn).
const KAYMA_GENLIK := 0.014         # Kademe 3+: kayma mesafesi / kısa kenar.
const KAYMA_HUCRE := 3              # Kademe 3+: kayan hücre bloğu kenarı (hücre).
const KAYMA_ALFA := 0.22            # Kademe 3+: kayan bloğun düşük saydamlığı.
const RENK_KAYMA_HIZ := 0.25        # Kademe 4+: çok yavaş renk kayması (rad/sn, ~25 sn).
const RENK_KAYMA_ORAN := 0.35       # Kademe 4+: tema "izgara" ↔ "vurgu" en çok karışım.
const KALKAN_KORUMA_DIS := 1.8      # Kalkan yarıçapı × bu mesafeye kadar etki yumuşak açılır.
const YAVAS_CIZIM_ARALIK := 1.0 / 24.0  # Yavaş dalgalanma/renk kaymasında yeniden çizim aralığı (~24 Hz).

var nabiz := 0.0:  # 0–1; bölüm boss'unda ızgara nabız gibi atar (tasarım §7).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, nabiz):
			nabiz = k
			queue_redraw()

var canli := false:  # Oyun açıkken true: halkalar ve dalgalar her kare çizilir; menüde kapalı.
	set(deger):
		if deger != canli:
			canli = deger
			queue_redraw()

var katman := 0:  # 0..3; görünen halka sayısı katman + 1.
	set(deger):
		var k := clampi(deger, 0, EN_YUKSEK_KATMAN)
		if k != katman:
			katman = k
			queue_redraw()

var kademeler_acik: bool = IZGARA_KADEMELERI_ACIK
var etki_gucu: float = IZGARA_ETKI_GUCU
var sure_kademe: int = 0
var son_cizim_cagrisi: int = 0

var _isima_dokusu: GradientTexture2D
var _isima_ic_renk := Color.TRANSPARENT
var _isima_dis_renk := Color.TRANSPARENT
var _zaman := 0.0
var _merkez := Vector2.ZERO
var _merkez_ayarli := false
var _kalkan_yaricapi := 0.0
var _halka_gorunur: Array[float] = [1.0, 0.0, 0.0, 0.0]
var _dalgalar: Array[Dictionary] = []  # { yas, guc }
var _cokus_aktif := false
var _cokus_t := 0.0
var _cokus_gorunur: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _kademe_agirlik: Array[float] = [0.0, 0.0, 0.0, 0.0]  # Kademe 1..4 için yavaş 0..1 geçiş ağırlıkları.
var _kayma_bekleme := 2.0
var _kayma_t := 0.0
var _kayma_aktif := false
var _kayma_blok := Vector2i(2, 2)
var _kayma_yon := Vector2(1.0, 0.0)
var _kayma_rng := RandomNumberGenerator.new()
var _cizim_sayac := 0.0
var _duz_boyut := Vector2.ZERO
var _duz_noktalar := PackedVector2Array()
var _dalga_noktalar := PackedVector2Array()
var _kayma_noktalar := PackedVector2Array()


# Oyun saniyesini görsel kademeye (0..4) çevirir; başka görseller (çekirdek atışı vb.) de kullanabilir.
static func sure_kademesi(saniye: float) -> int:
	var k := 0
	for esik: float in KADEME_ESIKLERI:
		if saniye >= esik:
			k += 1
	return k


func sure_ayarla(saniye: float) -> void:
	var yeni: int = sure_kademesi(saniye)
	if yeni != sure_kademe:
		sure_kademe = yeni
		queue_redraw()


func etkin_guc() -> float:
	if not kademeler_acik or not canli or sure_kademe <= 0:
		return 0.0
	return clampf(etki_gucu, 0.0, 2.0)


func izgara_cizgi_rengi() -> Color:
	var cizgi := Tema.renk("izgara")
	var guc := etkin_guc()
	if guc > 0.0 and _kademe_agirlik[3] > 0.001:
		var hedef := Tema.renk("vurgu")
		var karisim := (0.5 + 0.5 * sin(_zaman * RENK_KAYMA_HIZ)) * RENK_KAYMA_ORAN * _kademe_agirlik[3] * minf(guc, 1.0)
		var temel_a := cizgi.a
		cizgi = cizgi.lerp(hedef, karisim)
		cizgi.a = temel_a
	if canli and katman > 0:
		cizgi.a = clampf(cizgi.a * (1.0 + IZGARA_KATMAN_ARTISI * float(katman)), 0.0, 1.0)
	if guc > 0.0 and _kademe_agirlik[1] > 0.001:
		var nabiz_carpan := 1.0 + SURE_NABIZ_ARTIS * _kademe_agirlik[1] * guc * (0.5 + 0.5 * sin(_zaman * SURE_NABIZ_HIZ))
		cizgi.a = clampf(cizgi.a * nabiz_carpan, 0.0, 1.0)
	if nabiz > 0.0:
		var carpan := 1.0 + 0.8 * nabiz * (0.5 + 0.5 * sin(_zaman * 6.0))
		cizgi.a = clampf(cizgi.a * carpan, 0.0, 1.0)
	return cizgi


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Tema.degisti.connect(queue_redraw)
	resized.connect(queue_redraw)
	set_process(true)


func ayarla(merkez: Vector2, kalkan_yaricapi: float = 0.0) -> void:
	_merkez = merkez
	_merkez_ayarli = true
	if kalkan_yaricapi > 0.0:
		_kalkan_yaricapi = kalkan_yaricapi
	queue_redraw()


func dalga_baslat(guc: float = 1.0) -> void:
	if _dalgalar.size() >= EN_COK_DALGA:
		_dalgalar.pop_front()
	_dalgalar.append({"yas": 0.0, "guc": guc})
	queue_redraw()


func cokus_baslat() -> void:
	_cokus_aktif = true
	_cokus_t = 0.0
	_cokus_gorunur = _halka_gorunur.duplicate()
	queue_redraw()


func sifirla() -> void:
	katman = 0
	sure_kademe = 0
	_cokus_aktif = false
	_cokus_t = 0.0
	_dalgalar.clear()
	_halka_gorunur = [1.0, 0.0, 0.0, 0.0]
	_kademe_agirlik = [0.0, 0.0, 0.0, 0.0]
	_kayma_aktif = false
	_kayma_t = 0.0
	_kayma_bekleme = 2.0
	_cizim_sayac = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	var aktif: bool = nabiz > 0.0 or canli or _cokus_aktif or not _dalgalar.is_empty()
	if not aktif:
		return
	_zaman += delta
	var hizli_cizim: bool = _cokus_aktif or not _dalgalar.is_empty() or nabiz > 0.0
	var k_adim := delta / KADEME_GECIS_SURESI
	var k_etkin := kademeler_acik and canli and etki_gucu > 0.0
	for i in _kademe_agirlik.size():
		var hedef := 1.0 if (k_etkin and sure_kademe >= i + 1) else 0.0
		_kademe_agirlik[i] = move_toward(_kademe_agirlik[i], hedef, k_adim)
	if k_etkin and _kademe_agirlik[2] > 0.01:
		if _kayma_aktif:
			_kayma_t += delta
			if _kayma_t >= KAYMA_SURE:
				_kayma_aktif = false
				_kayma_t = 0.0
				_kayma_bekleme = KAYMA_ARALIK
			else:
				hizli_cizim = true
		else:
			_kayma_bekleme -= delta
			if _kayma_bekleme <= 0.0:
				_kayma_sec()
				if _kayma_aktif:
					hizli_cizim = true
	else:
		_kayma_aktif = false
		_kayma_t = 0.0
	if _cokus_aktif:
		_cokus_t += delta
		if _cokus_t >= COKUS_SURESI:
			_cokus_aktif = false
			_cokus_t = 0.0
			katman = 0
			_halka_gorunur = [0.0, 0.0, 0.0, 0.0]
	else:
		var adim := delta / HALKA_GECIS
		for i in _halka_gorunur.size():
			var hedef := 1.0 if i <= katman else 0.0
			if not is_equal_approx(_halka_gorunur[i], hedef):
				hizli_cizim = true
			_halka_gorunur[i] = move_toward(_halka_gorunur[i], hedef, adim)
	for i in range(_dalgalar.size() - 1, -1, -1):
		var d: Dictionary = _dalgalar[i]
		d["yas"] = float(d["yas"]) + delta
		if float(d["yas"]) >= DALGA_OMUR:
			_dalgalar.remove_at(i)
	if not is_visible_in_tree():
		return
	if hizli_cizim:
		_cizim_sayac = 0.0
		queue_redraw()
	else:
		_cizim_sayac += delta
		if _cizim_sayac >= YAVAS_CIZIM_ARALIK:
			_cizim_sayac = fmod(_cizim_sayac, YAVAS_CIZIM_ARALIK)
			queue_redraw()


func _draw() -> void:
	var alan := Rect2(Vector2.ZERO, size)
	if alan.size.x <= 0.0 or alan.size.y <= 0.0:
		return
	son_cizim_cagrisi = 0
	var zemin := Tema.renk("arka_plan")
	draw_rect(alan, zemin)
	son_cizim_cagrisi += 1
	if Tema.parlama:
		var ic_renk := Tema.renk("arka_plan_ic")
		if _isima_dokusu == null:
			_isima_dokusu = GradientTexture2D.new()
			_isima_dokusu.fill = GradientTexture2D.FILL_RADIAL
			_isima_dokusu.fill_from = Vector2(0.5, 0.5)
			_isima_dokusu.fill_to = Vector2(0.5 + ISIMA_YARICAP, 0.5)
			_isima_dokusu.width = 128
			_isima_dokusu.height = 128
		if _isima_dokusu.gradient == null or _isima_ic_renk != ic_renk or _isima_dis_renk != zemin:
			var gradyan := Gradient.new()
			gradyan.set_color(0, ic_renk)
			gradyan.set_color(1, zemin)
			_isima_dokusu.gradient = gradyan
			_isima_ic_renk = ic_renk
			_isima_dis_renk = zemin
		draw_texture_rect(_isima_dokusu, alan, false)
		son_cizim_cagrisi += 1
	var kisa := minf(size.x, size.y)
	var aralik := maxf(kisa * IZGARA_ARALIK, 4.0)
	var cizgi := izgara_cizgi_rengi()
	var merkez := _merkez if _merkez_ayarli else size / 2.0
	var kalkan_r := _kalkan_yaricapi if _kalkan_yaricapi > 0.0 else kisa * Arena.KALKAN_ORANI
	var kademe_guc := etkin_guc()
	if kademe_guc > 0.0 and _kademe_agirlik[0] > 0.001:
		_dalgalanan_izgara_ciz(kisa, aralik, cizgi, merkez, kalkan_r, kademe_guc)
		if _kayma_aktif and _kademe_agirlik[2] > 0.001:
			_kayma_blogu_ciz(kisa, aralik, cizgi, merkez, kalkan_r, kademe_guc)
	else:
		_duz_izgara_ciz(aralik, cizgi)
	if not canli and not _cokus_aktif and _dalgalar.is_empty():
		return
	var parlama_carpani := 1.0 if Tema.parlama else 0.5
	var kalinlik := maxf(kisa * HALKA_KALINLIK, 1.0)
	if _cokus_aktif:
		var oran := clampf(_cokus_t / COKUS_SURESI, 0.0, 1.0)
		var kalan := 1.0 - oran
		var parlama_kalan := maxf(1.0 - oran * 2.0, 0.0)
		if parlama_kalan > 0.0:
			var uyari := Tema.renk("uyari")
			uyari.a = 0.22 * parlama_kalan * parlama_carpani
			draw_rect(alan, uyari)
			son_cizim_cagrisi += 1
		for i in _cokus_gorunur.size():
			var gor := _cokus_gorunur[i]
			if gor <= 0.001:
				continue
			var r := (HALKA_ILK_YARICAP + float(i) * HALKA_ARALIK) * kisa * kalan
			if r <= 1.0:
				continue
			var renk := Tema.renk("seri_%d" % (i + 1))
			renk.a = clampf(HALKA_ALFA * gor * kalan * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, renk, kalinlik, true)
			son_cizim_cagrisi += 1
	elif canli:
		for i in _halka_gorunur.size():
			var gor := _halka_gorunur[i]
			if gor <= 0.001:
				continue
			var r := (HALKA_ILK_YARICAP + float(i) * HALKA_ARALIK) * kisa \
				+ sin(_zaman * 3.0 + float(i)) * HALKA_SALINIM * kisa * float(katman)
			if r <= 1.0:
				continue
			var renk := Tema.renk("seri_%d" % (i + 1))
			var alfa := HALKA_ALFA * (0.75 + 0.25 * sin(_zaman * float(2 + katman) + float(i)))
			renk.a = clampf(alfa * gor * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, renk, kalinlik, true)
			son_cizim_cagrisi += 1
	if not _dalgalar.is_empty():
		var dalga_renk := Tema.renk("seri_%d" % (katman + 1))
		for d: Dictionary in _dalgalar:
			var yas := float(d["yas"])
			var guc := float(d["guc"])
			var kalan := clampf(1.0 - yas / DALGA_OMUR, 0.0, 1.0)
			if kalan <= 0.0:
				continue
			var r := kalkan_r + yas * DALGA_HIZI * kisa
			var c := dalga_renk
			c.a = clampf(DALGA_ALFA * guc * kalan * parlama_carpani, 0.0, 1.0)
			draw_arc(merkez, r, 0.0, TAU, 96, c, kalinlik * 1.5, true)
			son_cizim_cagrisi += 1


# Düz ızgara noktaları yalnızca ekran boyutu değişince hesaplanır; tek draw_multiline ile çizilir.
func _duz_izgara_ciz(aralik: float, cizgi: Color) -> void:
	if _duz_boyut != size:
		_duz_boyut = size
		var dikey_say := int(floor(size.x / aralik)) + 1
		var yatay_say := int(floor(size.y / aralik)) + 1
		_duz_noktalar.resize((dikey_say + yatay_say) * 2)
		var idx := 0
		for i in dikey_say:
			var x := float(i) * aralik
			_duz_noktalar[idx] = Vector2(x, 0.0)
			_duz_noktalar[idx + 1] = Vector2(x, size.y)
			idx += 2
		for j in yatay_say:
			var y := float(j) * aralik
			_duz_noktalar[idx] = Vector2(0.0, y)
			_duz_noktalar[idx + 1] = Vector2(size.x, y)
			idx += 2
	if not _duz_noktalar.is_empty():
		draw_multiline(_duz_noktalar, cizgi, CIZGI_KALINLIK)
		son_cizim_cagrisi += 1


func _kalkan_maskesi_kare(dx_m: float, dy_m: float, kalkan_r: float, kalkan_r2: float, inv_koruma: float) -> float:
	var d2 := dx_m * dx_m + dy_m * dy_m
	if d2 <= kalkan_r2:
		return 0.0
	var t := clampf((sqrt(d2) - kalkan_r) * inv_koruma, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


# Kademe 1+: tüm dalgalı çizgiler önceden ayrılmış tek dizide toplanıp tek draw_multiline ile çizilir.
func _dalgalanan_izgara_ciz(kisa: float, aralik: float, cizgi: Color, merkez: Vector2, kalkan_r: float, guc: float) -> void:
	var genlik := kisa * DALGALANMA_GENLIK * _kademe_agirlik[0] * guc
	var faz := _zaman * DALGALANMA_HIZ
	var frekans_orani := DALGALANMA_FREKANS / kisa
	var kalkan_r2 := kalkan_r * kalkan_r
	var kalkan_dis := kalkan_r * KALKAN_KORUMA_DIS
	var inv_koruma := 1.0 / maxf(kalkan_dis - kalkan_r, 0.001)
	var dikey_say := int(floor(size.x / aralik)) + 1
	var yatay_say := int(floor(size.y / aralik)) + 1
	var gereken := (dikey_say + yatay_say) * DALGALANMA_PARCA * 2
	if _dalga_noktalar.size() != gereken:
		_dalga_noktalar.resize(gereken)
	var y_adim := size.y / float(DALGALANMA_PARCA)
	var x_adim := size.x / float(DALGALANMA_PARCA)
	var mx := merkez.x
	var my := merkez.y
	var idx := 0
	for c in dikey_say:
		var x := float(c) * aralik
		var dx_m := x - mx
		var dx2 := dx_m * dx_m
		var onceki := Vector2.ZERO
		for i in DALGALANMA_PARCA + 1:
			var y := float(i) * y_adim
			var dy_m := y - my
			var d2 := dx2 + dy_m * dy_m
			var nokta: Vector2
			if d2 <= kalkan_r2:
				nokta = Vector2(x, y)
			else:
				var d := sqrt(d2)
				var t := clampf((d - kalkan_r) * inv_koruma, 0.0, 1.0)
				var maske := t * t * (3.0 - 2.0 * t)
				nokta = Vector2(x + sin(d * frekans_orani - faz) * genlik * maske, y)
			if i > 0:
				_dalga_noktalar[idx] = onceki
				_dalga_noktalar[idx + 1] = nokta
				idx += 2
			onceki = nokta
	for r in yatay_say:
		var y := float(r) * aralik
		var dy_m := y - my
		var dy2 := dy_m * dy_m
		var onceki := Vector2.ZERO
		for i in DALGALANMA_PARCA + 1:
			var x := float(i) * x_adim
			var dx_m := x - mx
			var d2 := dx_m * dx_m + dy2
			var nokta: Vector2
			if d2 <= kalkan_r2:
				nokta = Vector2(x, y)
			else:
				var d := sqrt(d2)
				var t := clampf((d - kalkan_r) * inv_koruma, 0.0, 1.0)
				var maske := t * t * (3.0 - 2.0 * t)
				nokta = Vector2(x, y + sin(d * frekans_orani - faz) * genlik * maske)
			if i > 0:
				_dalga_noktalar[idx] = onceki
				_dalga_noktalar[idx + 1] = nokta
				idx += 2
			onceki = nokta
	if idx > 0:
		draw_multiline(_dalga_noktalar, cizgi, CIZGI_KALINLIK)
		son_cizim_cagrisi += 1


# Kademe 3+: kalkan dışında nadir bir 3×3 hücre bloğu seçer (yavaş kayma için).
func _kayma_sec() -> void:
	var kisa := minf(size.x, size.y)
	if kisa <= 0.0:
		return
	var aralik := maxf(kisa * IZGARA_ARALIK, 4.0)
	var sutun := maxi(int(size.x / aralik) - KAYMA_HUCRE, 1)
	var satir := maxi(int(size.y / aralik) - KAYMA_HUCRE, 1)
	var merkez := _merkez if _merkez_ayarli else size / 2.0
	var kalkan_r := (_kalkan_yaricapi if _kalkan_yaricapi > 0.0 else kisa * Arena.KALKAN_ORANI) * KALKAN_KORUMA_DIS
	var kalkan_r2 := kalkan_r * kalkan_r
	for _deneme in 8:
		var bx := _kayma_rng.randi_range(0, sutun - 1)
		var by := _kayma_rng.randi_range(0, satir - 1)
		var b_merkez := Vector2((float(bx) + float(KAYMA_HUCRE) * 0.5) * aralik,
			(float(by) + float(KAYMA_HUCRE) * 0.5) * aralik)
		if b_merkez.distance_squared_to(merkez) >= kalkan_r2:
			_kayma_blok = Vector2i(bx, by)
			_kayma_yon = Vector2(1.0 if _kayma_rng.randi_range(0, 1) == 0 else -1.0, 0.0) \
				if _kayma_rng.randi_range(0, 1) == 0 else Vector2(0.0, 1.0 if _kayma_rng.randi_range(0, 1) == 0 else -1.0)
			_kayma_aktif = true
			_kayma_t = 0.0
			return
	_kayma_bekleme = KAYMA_ARALIK * 0.5


func _kayma_blogu_ciz(kisa: float, aralik: float, cizgi: Color, merkez: Vector2, kalkan_r: float, guc: float) -> void:
	var oran := clampf(_kayma_t / KAYMA_SURE, 0.0, 1.0)
	var zarf := sin(PI * oran) * _kademe_agirlik[2] * minf(guc, 1.0)
	if zarf <= 0.001:
		return
	var x0 := float(_kayma_blok.x) * aralik
	var y0 := float(_kayma_blok.y) * aralik
	var boy := float(KAYMA_HUCRE) * aralik
	var inv_koruma := 1.0 / maxf(kalkan_r * KALKAN_KORUMA_DIS - kalkan_r, 0.001)
	var maske := _kalkan_maskesi_kare(x0 + boy * 0.5 - merkez.x, y0 + boy * 0.5 - merkez.y, kalkan_r, kalkan_r * kalkan_r, inv_koruma)
	if maske <= 0.05:
		return
	var ofset := _kayma_yon * (kisa * KAYMA_GENLIK * zarf * maske)
	var renk := cizgi
	renk.a = clampf(KAYMA_ALFA * zarf * maske, 0.0, 1.0)
	var gereken := (KAYMA_HUCRE + 1) * 4
	if _kayma_noktalar.size() != gereken:
		_kayma_noktalar.resize(gereken)
	var idx := 0
	for i in KAYMA_HUCRE + 1:
		var d := float(i) * aralik
		_kayma_noktalar[idx] = Vector2(x0 + d, y0) + ofset
		_kayma_noktalar[idx + 1] = Vector2(x0 + d, y0 + boy) + ofset
		_kayma_noktalar[idx + 2] = Vector2(x0, y0 + d) + ofset
		_kayma_noktalar[idx + 3] = Vector2(x0 + boy, y0 + d) + ofset
		idx += 4
	draw_multiline(_kayma_noktalar, renk, CIZGI_KALINLIK)
	son_cizim_cagrisi += 1

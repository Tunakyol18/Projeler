class_name Isima

# Yumuşak ışıma (PLAN.md §15): kenarı keskin tek bir saydam katman yerine, merkezde parlak ve
# kenara doğru yavaşça sönen geçiş dokuları. Dokular kodla üretilir (PNG yok) ve bir kez kurulur.
# Rengi çizen verir (temadan); burası yalnızca biçimi çizer.

const DOKU_COZUNURLUGU := 64
const SONME := 3.2  # Gauss sönmesi: parlaklık = e^(-SONME × uzaklık²); kenarda sıfıra çekilir.
const DURAK_SAYISI := 12

static var _serit: GradientTexture2D
static var _parilti: GradientTexture2D
# Her segmentte yeniden dizi ayırmamak için paylaşılan sabit/tamponlar.
static var _serit_uv := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
static var _dortgen := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _dortgen_renk := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])


# 0 → 1 uzaklıkta Gauss sönmesi; uç değeri sıfır olacak biçimde kaydırılır.
static func _sonme(uzaklik: float) -> float:
	var uc := exp(-SONME)
	return clampf((exp(-SONME * uzaklik * uzaklik) - uc) / (1.0 - uc), 0.0, 1.0)


static func _gradyan(simetrik: bool) -> Gradient:
	var g := Gradient.new()
	var ofsetler := PackedFloat32Array()
	var renkler := PackedColorArray()
	for i in DURAK_SAYISI + 1:
		var x := float(i) / DURAK_SAYISI
		var uzaklik := absf(x - 0.5) * 2.0 if simetrik else x
		ofsetler.append(x)
		renkler.append(Color(1, 1, 1, _sonme(uzaklik)))
	g.offsets = ofsetler
	g.colors = renkler
	return g


# Şeridin enine kesiti: v = 0 ve 1 kenarlarda sönük, 0,5'te tam parlak.
static func serit_dokusu() -> GradientTexture2D:
	if _serit == null:
		_serit = GradientTexture2D.new()
		_serit.gradient = _gradyan(true)
		_serit.width = 4
		_serit.height = DOKU_COZUNURLUGU
		_serit.fill_from = Vector2(0, 0)
		_serit.fill_to = Vector2(0, 1)
	return _serit


static func parilti_dokusu() -> GradientTexture2D:
	if _parilti == null:
		_parilti = GradientTexture2D.new()
		_parilti.gradient = _gradyan(false)
		_parilti.width = DOKU_COZUNURLUGU
		_parilti.height = DOKU_COZUNURLUGU
		_parilti.fill = GradientTexture2D.FILL_RADIAL
		_parilti.fill_from = Vector2(0.5, 0.5)
		_parilti.fill_to = Vector2(1.0, 0.5)
	return _parilti


# Noktalar boyunca kalınlık genişliğinde şeridin iki kenarı; ara noktalarda iki komşu doğrultunun
# ortalaması alınır, böylece dörtgenler kenar paylaşır ve eklem yerinde üst üste binmez.
# kapali: son nokta ilkinin aynısı (halka); uçlar da birbirinin komşusu sayılır.
static func serit_kenarlari(noktalar: PackedVector2Array, kalinlik: float, kapali := false) -> Array:
	var sol := PackedVector2Array()
	var sag := PackedVector2Array()
	var n := noktalar.size()
	for i in n:
		var onceki := noktalar[maxi(i - 1, 0)]
		var sonraki := noktalar[mini(i + 1, n - 1)]
		if kapali and i == 0:
			onceki = noktalar[n - 2]
		if kapali and i == n - 1:
			sonraki = noktalar[1]
		var dogrultu := (sonraki - onceki).normalized()
		var dik := Vector2(-dogrultu.y, dogrultu.x) * kalinlik / 2.0
		sol.append(noktalar[i] + dik)
		sag.append(noktalar[i] - dik)
	return [sol, sag]


# Yumuşak kenarlı şerit; renkler her noktada (uca doğru solma gibi).
static func serit(ci: CanvasItem, noktalar: PackedVector2Array, renkler: PackedColorArray, kalinlik: float,
		kapali := false) -> void:
	if noktalar.size() < 2:
		return
	var kenarlar := serit_kenarlari(noktalar, kalinlik, kapali)
	var sol: PackedVector2Array = kenarlar[0]
	var sag: PackedVector2Array = kenarlar[1]
	var doku := serit_dokusu()
	for i in noktalar.size() - 1:
		_dortgen[0] = sol[i]
		_dortgen[1] = sol[i + 1]
		_dortgen[2] = sag[i + 1]
		_dortgen[3] = sag[i]
		_dortgen_renk[0] = renkler[i]
		_dortgen_renk[1] = renkler[i + 1]
		_dortgen_renk[2] = renkler[i + 1]
		_dortgen_renk[3] = renkler[i]
		ci.draw_primitive(_dortgen, _dortgen_renk, _serit_uv, doku)


static func cizgi(ci: CanvasItem, a: Vector2, b: Vector2, renk: Color, kalinlik: float) -> void:
	serit(ci, PackedVector2Array([a, b]), PackedColorArray([renk, renk]), kalinlik)


# Açık yayların uçları köşeli kesilmesin diye UC_SONME kadarlık kısmı yavaşça söner.
const UC_SONME := 0.25


static func yay(ci: CanvasItem, merkez: Vector2, yaricap: float, bas: float, son: float,
		nokta_sayisi: int, renk: Color, kalinlik: float) -> void:
	var kapali := absf(son - bas) >= TAU - 0.001
	var noktalar := PackedVector2Array()
	var renkler := PackedColorArray()
	for i in nokta_sayisi + 1:
		var t := float(i) / nokta_sayisi
		noktalar.append(merkez + Vector2.from_angle(lerpf(bas, son, t)) * yaricap)
		var c := renk
		if not kapali:
			c.a *= smoothstep(0.0, UC_SONME, t) * smoothstep(0.0, UC_SONME, 1.0 - t)
		renkler.append(c)
	serit(ci, noktalar, renkler, kalinlik, kapali)


# Yumuşak dairesel parıltı; yaricap: ışığın tamamen söndüğü uzaklık.
static func parilti(ci: CanvasItem, merkez: Vector2, yaricap: float, renk: Color) -> void:
	ci.draw_texture_rect(parilti_dokusu(), Rect2(merkez - Vector2.ONE * yaricap, Vector2.ONE * yaricap * 2.0), false, renk)

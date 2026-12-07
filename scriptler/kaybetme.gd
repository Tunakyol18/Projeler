class_name Kaybetme
extends Node2D

# Kaybetme canlandırması (PLAN.md §22): kalbe ok değince ekran sarsılır, kalp kısa süre
# titreyip ortadan zikzak bir çatlakla ikiye yarılır, yarımlar hafifçe ayrılıp ekranda kalır
# ve Ant melodisinin vuruşuyla atar. Renkler yalnızca Tema'dan gelir.

const SARSINTI_SURESI := 0.3
const SARSINTI_GENLIGI := 0.02    # Kısa kenar oranı; sönerek sıfıra iner.
const KIRILMA_ANI := 0.18         # Kalp bu ana kadar titrer, sonra ikiye çatlar.
const TITREME_ORANI := 0.006      # Kalbin titreme genliği (kısa kenar oranı).
const YARILMA_SURESI := 0.45      # Kırılmadan sonra yarımların ayrılma süresi.
const YARIM_ARALIK := 0.035       # Her yarımın yana kayması (kısa kenar oranı).
const YARIM_EGIM := 0.12          # Yarımların dışa dönmesi (radyan).
const CATLAK_GENLIGI := 0.12      # Zikzak çatlağın yatay genliği (kalp yarıçapı oranı).
const CATLAK_KIRIM := 4           # Zikzaktaki iç kırık sayısı.
const TOPLAM := KIRILMA_ANI + YARILMA_SURESI + 0.25
const ATIS_GENLIGI := 0.08        # Her vuruşta kalbin büyüme oranı.
const ATIS_SONUMU := 4.0

var calisiyor := false
var kalp_kirildi := false

var _t := 0.0
var _kalp := PackedVector2Array()
var _sol_yerel := PackedVector2Array()
var _sag_yerel := PackedVector2Array()
var _kalp_merkezi := Vector2.ZERO
var _kisa_kenar := 0.0
var _ekran_merkezi := Vector2.ZERO
var _sarsinti_yonu := Vector2.ZERO
var _titreme := Vector2.ZERO
var _atıyor := false
var _atis_suresi := 0.0
var _rng := RandomNumberGenerator.new()


func baslat(kalp_noktalari: PackedVector2Array, kalp_merkezi: Vector2, kisa_kenar: float, ekran_merkezi: Vector2) -> void:
	_kalp = kalp_noktalari
	_kalp_merkezi = kalp_merkezi
	_kisa_kenar = kisa_kenar
	_ekran_merkezi = ekran_merkezi
	_t = 0.0
	kalp_kirildi = false
	_atıyor = false
	_atis_suresi = 0.0
	_sol_yerel = PackedVector2Array()
	_sag_yerel = PackedVector2Array()
	_rng.randomize()
	_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
	calisiyor = true
	queue_redraw()


func durdur() -> void:
	calisiyor = false
	kalp_kirildi = false
	_atıyor = false
	_atis_suresi = 0.0
	_kalp = PackedVector2Array()
	_sol_yerel = PackedVector2Array()
	_sag_yerel = PackedVector2Array()
	queue_redraw()


func gorunur() -> bool:
	return kalp_kirildi and not _sol_yerel.is_empty()


func atmaya_basla() -> void:
	_atıyor = true
	_atis_suresi = 0.0
	queue_redraw()


func atis_olcegi() -> float:
	if not _atıyor:
		return 1.0
	var vurus := 60.0 / Muzik.KAYBETME_TEMPO
	var evre := fposmod(_atis_suresi, vurus) / vurus
	return 1.0 + ATIS_GENLIGI * exp(-evre * ATIS_SONUMU)


# Ekran dönünce kırık kalbi (veya titreyen kalbi) yeni arena merkezine ve boyuta taşır.
func yerlesim_guncelle(kalp_noktalari: PackedVector2Array, kalp_merkezi: Vector2, kisa_kenar: float) -> void:
	_kalp = kalp_noktalari
	_kalp_merkezi = kalp_merkezi
	_kisa_kenar = kisa_kenar
	if kalp_kirildi and not _kalp.is_empty():
		_yarimlari_kur()
	queue_redraw()


func ilerle(delta: float) -> void:
	if calisiyor:
		_t += delta
		_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
		_titreme = Vector2.from_angle(_rng.randf() * TAU) * TITREME_ORANI * _kisa_kenar
		if not kalp_kirildi and _t >= KIRILMA_ANI:
			kalp_kirildi = true
			_yarimlari_kur()
		if _t >= TOPLAM:
			calisiyor = false
		queue_redraw()
	elif gorunur() and _atıyor:
		_atis_suresi += delta
		queue_redraw()


# Sarsıntının genliği (kısa kenar oranı): başta en büyük, karesel sönerek SARSINTI_SURESI'nde 0.
static func genlik(t: float) -> float:
	if t >= SARSINTI_SURESI:
		return 0.0
	var kalan := 1.0 - t / SARSINTI_SURESI
	return SARSINTI_GENLIGI * kalan * kalan


# Görüntüye uygulanacak dönüşüm: yalnızca sarsıntı kayması (ezilme yok, ölçek her zaman 1).
func donusum() -> Transform2D:
	var kayma := _sarsinti_yonu * genlik(_t) * _kisa_kenar
	return Transform2D(0.0, Vector2.ONE, 0.0, kayma)


# Kalbi üst çentikten alt uca giden zikzak bir çatlakla iki çokgene böler.
# Döner: [sol_yarim, sag_yarim] (ikisi de çatlak noktalarını paylaşır).
static func kalbi_yar(noktalar: PackedVector2Array, merkez: Vector2, yaricap: float) -> Array:
	var n := noktalar.size()
	if n < 3:
		return [PackedVector2Array(), PackedVector2Array()]
	var mx := merkez.x
	var genis: Array[Vector2] = []
	var kesimler: Array[int] = []
	for i in n:
		var a := noktalar[i]
		var b := noktalar[(i + 1) % n]
		var da := a.x - mx
		var db := b.x - mx
		if absf(da) <= 1e-4:
			kesimler.append(genis.size())
			genis.append(Vector2(mx, a.y))
		else:
			genis.append(a)
			if (da < 0.0 and db > 1e-4) or (da > 0.0 and db < -1e-4):
				var t := -da / (db - da)
				kesimler.append(genis.size())
				genis.append(Vector2(mx, lerpf(a.y, b.y, t)))
	if kesimler.size() < 2:
		return [noktalar, PackedVector2Array()]
	# En üst ve en alt kesişimi seç.
	var ust_i := kesimler[0]
	var alt_i := kesimler[0]
	for idx in kesimler:
		if genis[idx].y < genis[ust_i].y:
			ust_i = idx
		if genis[idx].y > genis[alt_i].y:
			alt_i = idx
	var m := genis.size()
	var yay1: Array[Vector2] = []
	var j := ust_i
	while true:
		yay1.append(genis[j])
		if j == alt_i:
			break
		j = (j + 1) % m
	var yay2: Array[Vector2] = []
	j = ust_i
	while true:
		yay2.append(genis[j])
		if j == alt_i:
			break
		j = (j - 1 + m) % m
	var sol_yay: Array[Vector2] = yay1 if _ortalama_x(yay1) <= _ortalama_x(yay2) else yay2
	var sag_yay: Array[Vector2] = yay2 if sol_yay == yay1 else yay1

	var ust_y := genis[ust_i].y
	var alt_y := genis[alt_i].y
	var catlak: Array[Vector2] = []
	for k in CATLAK_KIRIM:
		var oran := lerpf(0.18, 0.70, float(k) / float(maxi(CATLAK_KIRIM - 1, 1)))
		var yon := 1.0 if k % 2 == 0 else -1.0
		var y := lerpf(ust_y, alt_y, oran)
		# Çatlak dış kenarı kesmesin: o yükseklikteki yarı genişlikle sınırla.
		var sinir := minf(_y_yarim_genisligi(sol_yay, mx, y), _y_yarim_genisligi(sag_yay, mx, y)) * 0.55
		var sapma := minf(CATLAK_GENLIGI * yaricap, sinir)
		catlak.append(Vector2(mx + yon * sapma, y))
	# Alt sivri uca merkez eksenden gir: dikey teğetli uçta dış kenarı kesmeyi önler.
	catlak.append(Vector2(mx, lerpf(ust_y, alt_y, 0.82)))

	var sol := PackedVector2Array(sol_yay)
	var sag := PackedVector2Array(sag_yay)
	for k in range(catlak.size() - 1, -1, -1):
		sol.append(catlak[k])
		sag.append(catlak[k])
	return [sol, sag]


static func _y_yarim_genisligi(yay: Array[Vector2], mx: float, y: float) -> float:
	var en_kucuk := INF
	for i in yay.size() - 1:
		var a := yay[i]
		var b := yay[i + 1]
		if (a.y <= y and b.y >= y) or (b.y <= y and a.y >= y):
			var dy := b.y - a.y
			var x := a.x if absf(dy) <= 1e-5 else lerpf(a.x, b.x, (y - a.y) / dy)
			en_kucuk = minf(en_kucuk, absf(x - mx))
	return 0.0 if is_inf(en_kucuk) else en_kucuk


static func _ortalama_x(liste: Array[Vector2]) -> float:
	var toplam := 0.0
	for p in liste:
		toplam += p.x
	return toplam / maxf(float(liste.size()), 1.0)


func _yarimlari_kur() -> void:
	var yaricap := _kisa_kenar * Arena.KALP_ORANI
	var yarimlar := kalbi_yar(_kalp, _kalp_merkezi, yaricap)
	_sol_yerel = _yerele_cevir(yarimlar[0])
	_sag_yerel = _yerele_cevir(yarimlar[1])


func _yerele_cevir(noktalar: PackedVector2Array) -> PackedVector2Array:
	var sonuc := PackedVector2Array()
	sonuc.resize(noktalar.size())
	for i in noktalar.size():
		sonuc[i] = noktalar[i] - _kalp_merkezi
	return sonuc


func _draw() -> void:
	if not calisiyor and not gorunur():
		return
	var kalp_rengi := Tema.renk("kalp")
	var isima := Tema.efekt("isima")
	if not kalp_kirildi:
		if _kalp.is_empty():
			return
		var titreyen := PackedVector2Array()
		for nokta in _kalp:
			titreyen.append(nokta + _titreme)
		if isima > 0.0:
			var hale := kalp_rengi
			hale.a = 0.45 * isima
			Isima.parilti(self, _kalp_merkezi + _titreme, _kisa_kenar * Arena.KALP_ORANI * 2.4, hale)
		draw_colored_polygon(titreyen, kalp_rengi)
		return
	var x := clampf((_t - KIRILMA_ANI) / YARILMA_SURESI, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - x, 3.0)
	var olcek := atis_olcegi()
	var kayma := YARIM_ARALIK * _kisa_kenar * e * olcek
	var egim := YARIM_EGIM * e
	if isima > 0.0:
		var hale := kalp_rengi
		hale.a = 0.45 * isima
		Isima.parilti(self, _kalp_merkezi, _kisa_kenar * Arena.KALP_ORANI * 2.6 * olcek, hale)
	draw_set_transform(_kalp_merkezi + Vector2(-kayma, 0.0), -egim, Vector2.ONE * olcek)
	draw_colored_polygon(_sol_yerel, kalp_rengi)
	draw_set_transform(_kalp_merkezi + Vector2(kayma, 0.0), egim, Vector2.ONE * olcek)
	draw_colored_polygon(_sag_yerel, kalp_rengi)
	draw_set_transform_matrix(Transform2D.IDENTITY)

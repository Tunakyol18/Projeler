class_name Kaybetme
extends Node2D

# Kaybetme canlandırması (PLAN.md §22): kalbe ok değince ekran sarsılır, kalp kısa süre
# titreyip ortadan zikzak bir çatlakla ikiye yarılır, yarımlar hafifçe ayrılıp ekranda kalır
# ve Ant melodisinin vuruşuyla atar. Renkler yalnızca Tema'dan gelir.

signal tamir_birlesti
signal tamir_bitti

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
const ATIS_GENLIGI := 0.08        # Her ağır atışta kalbin büyüme oranı.
const ATIS_BOLENI: float = 4.0    # 4 vuruşta 1 (ölçü başı, ~1,75–2,05 sn): sakin, ağır kalp atışı.
const ATIS_SONUMU: float = 2.6
const TAMIR_TITREME: float = 0.35
const TAMIR_BIRLESME: float = 0.38
const TAMIR_PARLAMA: float = 0.35
const TAMIR_BIRLESME_ANI: float = TAMIR_TITREME + TAMIR_BIRLESME
const TAMIR_TOPLAM: float = TAMIR_BIRLESME_ANI + TAMIR_PARLAMA
const TAMIR_SARSINTI_SURESI: float = 0.20
const TAMIR_SARSINTI_GENLIGI: float = 0.011
const TAMIR_TITREME_ORANI: float = 0.009
const PARCALANMA_SURESI: float = 1.15  # Yeşil Ruh: devam süresi bitince 6 piksel parçanın dağılma süresi.

var calisiyor := false
var kalp_kirildi := false
var parcalandi: bool = false
var tamir_calisiyor: bool = false
var skin: String = "kalp"
var hale_rengi: Color = Color(0.0, 0.0, 0.0, 0.0)

var _t := 0.0
var _tamir_t: float = 0.0
var _parcalanma_t: float = 0.0
var _anim_zaman: float = 0.0
var _tamir_birlesti_bildirildi: bool = false
var _kalp := PackedVector2Array()
var _kalp_yerel := PackedVector2Array()
var _sol_yerel := PackedVector2Array()
var _sag_yerel := PackedVector2Array()
var _kalp_merkezi := Vector2.ZERO
var _kisa_kenar := 0.0
var _ekran_merkezi := Vector2.ZERO
var _sarsinti_yonu := Vector2.ZERO
var _titreme := Vector2.ZERO
var _atıyor := false
var _atis_suresi := 0.0
var _atis_temposu: float = Muzik.KAYBETME_TEMPO
var _rng := RandomNumberGenerator.new()


func baslat(kalp_noktalari: PackedVector2Array, kalp_merkezi: Vector2, kisa_kenar: float,
		ekran_merkezi: Vector2, skin_: String = "kalp") -> void:
	_kalp = kalp_noktalari
	_kalp_merkezi = kalp_merkezi
	_kisa_kenar = kisa_kenar
	_ekran_merkezi = ekran_merkezi
	skin = skin_ if CekirdekCizim.gecerli_mi(skin_) else "kalp"
	_kalp_yerel = _yerele_cevir(_kalp)
	_t = 0.0
	_tamir_t = 0.0
	_parcalanma_t = 0.0
	_anim_zaman = 0.0
	_tamir_birlesti_bildirildi = false
	kalp_kirildi = false
	parcalandi = false
	tamir_calisiyor = false
	_atıyor = false
	_atis_suresi = 0.0
	hale_rengi = Color(0.0, 0.0, 0.0, 0.0)
	_sol_yerel = PackedVector2Array()
	_sag_yerel = PackedVector2Array()
	_rng.randomize()
	_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
	calisiyor = true
	queue_redraw()


func durdur() -> void:
	calisiyor = false
	kalp_kirildi = false
	parcalandi = false
	tamir_calisiyor = false
	_atıyor = false
	_atis_suresi = 0.0
	_tamir_t = 0.0
	_parcalanma_t = 0.0
	_tamir_birlesti_bildirildi = false
	hale_rengi = Color(0.0, 0.0, 0.0, 0.0)
	_kalp = PackedVector2Array()
	_kalp_yerel = PackedVector2Array()
	_sol_yerel = PackedVector2Array()
	_sag_yerel = PackedVector2Array()
	queue_redraw()


func gorunur() -> bool:
	return (kalp_kirildi and not _sol_yerel.is_empty()) or tamir_calisiyor


func atmaya_basla(tempo: float = Muzik.KAYBETME_TEMPO, renk: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	_atıyor = true
	_atis_suresi = 0.0
	_atis_temposu = tempo if tempo > 0.0 else Muzik.KAYBETME_TEMPO
	hale_rengi = renk
	queue_redraw()


# "Ama reddetti" kalp tamiri: kırık yarımlar titrer, hızlanarak merkezde birleşir ve parlar.
func tamir_baslat() -> void:
	if _kalp.is_empty():
		return
	calisiyor = false
	parcalandi = false
	_parcalanma_t = 0.0
	_atıyor = false
	_atis_suresi = 0.0
	hale_rengi = Color(0.0, 0.0, 0.0, 0.0)
	_tamir_t = 0.0
	_tamir_birlesti_bildirildi = false
	tamir_calisiyor = true
	if _sol_yerel.is_empty():
		_yarimlari_kur()
	if _kalp_yerel.is_empty():
		_kalp_yerel = _yerele_cevir(_kalp)
	_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
	queue_redraw()


# Tamir sırasında yarımların ayrılma oranı (1 = tam ayrık, 0 = birleşti).
func tamir_ayrilma() -> float:
	if not tamir_calisiyor:
		return 0.0
	if _tamir_t < TAMIR_TITREME:
		return 1.0
	if _tamir_t < TAMIR_BIRLESME_ANI:
		var p: float = clampf((_tamir_t - TAMIR_TITREME) / TAMIR_BIRLESME, 0.0, 1.0)
		return 1.0 - p * p * p
	return 0.0


static func atis_suresi(tempo: float) -> float:
	return 60.0 * ATIS_BOLENI / maxf(tempo, 1.0)


func atis_olcegi() -> float:
	if not _atıyor:
		return 1.0
	var vurus: float = atis_suresi(_atis_temposu)
	var evre: float = fposmod(_atis_suresi, vurus) / vurus
	return 1.0 + ATIS_GENLIGI * exp(-evre * ATIS_SONUMU)


# Ekran dönünce kırık kalbi (veya titreyen kalbi) yeni arena merkezine ve boyuta taşır.
func yerlesim_guncelle(kalp_noktalari: PackedVector2Array, kalp_merkezi: Vector2, kisa_kenar: float) -> void:
	_kalp = kalp_noktalari
	_kalp_merkezi = kalp_merkezi
	_kisa_kenar = kisa_kenar
	_kalp_yerel = _yerele_cevir(_kalp)
	if (kalp_kirildi or tamir_calisiyor) and not _kalp.is_empty():
		_yarimlari_kur()
	queue_redraw()


func parcalan() -> void:
	if skin != "ruh" or parcalandi or tamir_calisiyor:
		return
	parcalandi = true
	_parcalanma_t = 0.0
	Ses.ruh_parcalandi()
	queue_redraw()


func parcalanma_orani() -> float:
	if not parcalandi:
		return 0.0
	return clampf(_parcalanma_t / PARCALANMA_SURESI, 0.0, 1.0)


func ilerle(delta: float) -> void:
	if calisiyor or tamir_calisiyor or gorunur():
		_anim_zaman += delta
	if parcalandi and _parcalanma_t < PARCALANMA_SURESI:
		_parcalanma_t = minf(_parcalanma_t + delta, PARCALANMA_SURESI)
		queue_redraw()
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
	elif tamir_calisiyor:
		_tamir_t += delta
		_sarsinti_yonu = Vector2.from_angle(_rng.randf() * TAU)
		_titreme = Vector2.from_angle(_rng.randf() * TAU) * TAMIR_TITREME_ORANI * _kisa_kenar
		if not _tamir_birlesti_bildirildi and _tamir_t >= TAMIR_BIRLESME_ANI:
			_tamir_birlesti_bildirildi = true
			tamir_birlesti.emit()
		if _tamir_t >= TAMIR_TOPLAM:
			tamir_calisiyor = false
			kalp_kirildi = false
			tamir_bitti.emit()
		queue_redraw()
	elif gorunur() and _atıyor and not (parcalandi and _parcalanma_t >= PARCALANMA_SURESI):
		_atis_suresi += delta
		queue_redraw()
	elif gorunur() and skin != "kalp" and not (parcalandi and _parcalanma_t >= PARCALANMA_SURESI):
		queue_redraw()


# Sarsıntının genliği (kısa kenar oranı): başta en büyük, karesel sönerek SARSINTI_SURESI'nde 0.
static func genlik(t: float) -> float:
	if t >= SARSINTI_SURESI:
		return 0.0
	var kalan := 1.0 - t / SARSINTI_SURESI
	return SARSINTI_GENLIGI * kalan * kalan


# Görüntüye uygulanacak dönüşüm: yalnızca sarsıntı kayması (ezilme yok, ölçek her zaman 1).
func donusum() -> Transform2D:
	if calisiyor:
		var kayma := _sarsinti_yonu * genlik(_t) * _kisa_kenar
		return Transform2D(0.0, Vector2.ONE, 0.0, kayma)
	if tamir_calisiyor and _tamir_t >= TAMIR_BIRLESME_ANI:
		var dt_birlesme: float = _tamir_t - TAMIR_BIRLESME_ANI
		if dt_birlesme < TAMIR_SARSINTI_SURESI:
			var kalan: float = 1.0 - dt_birlesme / TAMIR_SARSINTI_SURESI
			var kayma: Vector2 = _sarsinti_yonu * (TAMIR_SARSINTI_GENLIGI * kalan * kalan) * _kisa_kenar
			return Transform2D(0.0, Vector2.ONE, 0.0, kayma)
	return Transform2D.IDENTITY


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
	var kalp_r: float = _kisa_kenar * Arena.KALP_ORANI
	if tamir_calisiyor:
		_tamir_ciz(kalp_rengi, isima)
		return
	if parcalandi and skin == "ruh":
		CekirdekCizim.parcalanma_ciz(self, skin, _kalp_merkezi, kalp_r, parcalanma_orani())
		return
	if skin != "kalp":
		var ilerleme: float
		if not calisiyor:
			ilerleme = 1.0
		elif skin == "ruh":
			# Azim önce tam hâlde titrer, KIRILMA_ANI'nda Undertale'deki gibi aniden ortadan çatlar.
			ilerleme = 0.0 if _t < KIRILMA_ANI else clampf((_t - KIRILMA_ANI) / YARILMA_SURESI, 0.0, 1.0)
		else:
			ilerleme = clampf(_t / (KIRILMA_ANI + YARILMA_SURESI), 0.0, 1.0)
		var sars: Vector2 = _titreme if (calisiyor and _t < KIRILMA_ANI) else Vector2.ZERO
		CekirdekCizim.olum_ciz(self, skin, _kalp_merkezi, kalp_r, ilerleme, _anim_zaman, atis_olcegi(), sars, hale_rengi)
		return
	if not kalp_kirildi:
		if _kalp.is_empty():
			return
		CekirdekCizim.ciz(self, "kalp", _kalp_merkezi + _titreme, kalp_r, _anim_zaman, 1, 0.12)
		return
	var x := clampf((_t - KIRILMA_ANI) / YARILMA_SURESI, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - x, 3.0)
	var olcek := atis_olcegi()
	var kayma := YARIM_ARALIK * _kisa_kenar * e * olcek
	var egim := YARIM_EGIM * e
	if isima > 0.0:
		var ozel_hale: bool = hale_rengi.a > 0.0
		var dis_hale: Color = hale_rengi if ozel_hale else kalp_rengi
		dis_hale.a = (0.55 if ozel_hale else 0.45) * isima
		var yaricap_kati: float = 3.6 if ozel_hale else 2.6
		Isima.parilti(self, _kalp_merkezi, kalp_r * yaricap_kati * olcek, dis_hale)
		if ozel_hale:
			var ic_hale: Color = kalp_rengi
			ic_hale.a = 0.30 * isima
			Isima.parilti(self, _kalp_merkezi, kalp_r * 2.0 * olcek, ic_hale)
	_kalp_yarimi_ciz(_sol_yerel, _kalp_merkezi + Vector2(-kayma, 0.0), -egim, olcek, kalp_rengi, kalp_r, true)
	_kalp_yarimi_ciz(_sag_yerel, _kalp_merkezi + Vector2(kayma, 0.0), egim, olcek, kalp_rengi, kalp_r, false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _kalp_yarimi_ciz(yerel: PackedVector2Array, konum: Vector2, egim: float, olcek: float,
		ana: Color, r: float, sol_mu: bool) -> void:
	if yerel.is_empty():
		return
	draw_set_transform(konum, egim, Vector2.ONE * olcek)
	draw_colored_polygon(yerel, ana)
	if sol_mu:
		draw_arc(Vector2(-0.42, -0.30) * r, 0.33 * r, PI * 1.05, PI * 1.52, 10,
			Color(1.0, 1.0, 1.0, 0.72), maxf(r * 0.11, 2.0), true)
		draw_circle(Vector2(-0.68, -0.02) * r, maxf(r * 0.055, 1.3), Color(1.0, 1.0, 1.0, 0.78))
	var kapali := yerel.duplicate()
	kapali.append(yerel[0])
	draw_polyline(kapali, Color(1.0, 0.86, 0.93, 0.52), maxf(r * 0.042, 1.3), true)


func _tamir_ciz(kalp_rengi: Color, isima: float) -> void:
	var kalp_r: float = _kisa_kenar * Arena.KALP_ORANI
	var ana: Color = CekirdekCizim.ana_renk(skin) if skin != "kalp" else kalp_rengi
	if _tamir_t < TAMIR_BIRLESME_ANI:
		var ayrilma: float = tamir_ayrilma()
		var titreme_katsayi: float = lerpf(0.25, 1.0, clampf(_tamir_t / TAMIR_TITREME, 0.0, 1.0)) if _tamir_t < TAMIR_TITREME else (1.0 - clampf((_tamir_t - TAMIR_TITREME) / TAMIR_BIRLESME, 0.0, 1.0)) * 0.45
		var enerji: float = clampf(_tamir_t / TAMIR_BIRLESME_ANI, 0.0, 1.0)
		if skin != "kalp":
			CekirdekCizim.tamir_ciz(self, skin, _kalp_merkezi, kalp_r, ayrilma, enerji, _anim_zaman, _titreme * titreme_katsayi)
			return
		var t_sol: Vector2 = _titreme * titreme_katsayi
		var t_sag: Vector2 = -_titreme * titreme_katsayi
		var kayma: float = YARIM_ARALIK * _kisa_kenar * ayrilma
		var egim: float = YARIM_EGIM * ayrilma
		if isima > 0.0:
			var cekirdek: Color = kalp_rengi.lerp(Color.WHITE, enerji * 0.75)
			cekirdek.a = lerpf(0.35, 0.85, enerji) * isima
			Isima.parilti(self, _kalp_merkezi, kalp_r * lerpf(2.2, 3.2, enerji), cekirdek)
		var yarim_renk: Color = kalp_rengi.lerp(Color.WHITE, enerji * 0.35)
		_kalp_yarimi_ciz(_sol_yerel, _kalp_merkezi + Vector2(-kayma, 0.0) + t_sol, -egim, 1.0, yarim_renk, kalp_r, true)
		_kalp_yarimi_ciz(_sag_yerel, _kalp_merkezi + Vector2(kayma, 0.0) + t_sag, egim, 1.0, yarim_renk, kalp_r, false)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var p: float = clampf((_tamir_t - TAMIR_BIRLESME_ANI) / TAMIR_PARLAMA, 0.0, 1.0)
	var e_out: float = 1.0 - pow(1.0 - p, 3.0)
	var olcek: float = 1.0 + 0.18 * (1.0 - e_out)
	var parlama_alfa: float = (1.0 - p) * (1.0 - p)
	var halka_r: float = kalp_r * lerpf(1.15, 3.8, e_out)
	var halka_renk: Color = Color.WHITE.lerp(ana, p * 0.7)
	halka_renk.a = parlama_alfa * 0.9
	if isima > 0.0:
		var flas: Color = Color.WHITE.lerp(ana, p * 0.6)
		flas.a = lerpf(0.95, 0.0, p) * isima
		Isima.parilti(self, _kalp_merkezi, kalp_r * lerpf(4.2, 2.4, e_out), flas)
		var yay_renk: Color = halka_renk
		yay_renk.a = parlama_alfa * 0.6 * isima
		Isima.yay(self, _kalp_merkezi, halka_r, 0.0, TAU, 48, yay_renk, maxf(_kisa_kenar * 0.018, 4.0))
	draw_arc(_kalp_merkezi, halka_r, 0.0, TAU, 48, halka_renk, maxf(_kisa_kenar * 0.004, 2.0), true)
	CekirdekCizim.ciz(self, skin, _kalp_merkezi, kalp_r, _anim_zaman, 1, (1.0 - p) * 0.6, olcek)

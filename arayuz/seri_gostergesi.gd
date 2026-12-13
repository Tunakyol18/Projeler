class_name SeriGostergesi
extends Control

# Sağdaki seri sayacı (PLAN.md §47): küçük "SERİ" başlığı ve altında büyük sayı (10, 20…). Sayı
# görünürken hiç durmaz: kalp gibi atar (seri büyüdükçe hızlanır), ışıması atışla nefes alır, çevresinden
# küçük ışıltılar yükselir. Yeni basamak yukarıdan büyük düşer, "bam" diye oturur: şok halkası, beyaz
# parlama, sarsıntı ve kıvılcım. Sıfırlanınca harfler aşağı dökülerek saydamlaşır, ışıltılar söner.
# Kıl payı yazısı aynı düşüşle sayının üstüne çarpar, sonra altına kayıp solar.
# Yazılar kutunun sağ kenarına yaslanır. Renkler temadan: sayaç "seri", kıl payı "vurgu".

const BASLIK_ORANI := 0.2          # "SERİ" yazı boyu / kutu boyu.
const YAZI_ORANI := 0.62           # Sayı yazı boyu / kutu boyu.
const SAYI_MERKEZ := 0.6           # Sayının dikey merkezi (kutu boyu oranı); başlık üstte.
const KIL_YAZI_ORANI := 0.42       # Kıl payı yazı boyu / kutu boyu.
const DUSUS_SURESI := 0.22
const DUSUS_YUKSEKLIK := 2.2       # Düşüşün başladığı yükseklik (kutu boyu oranı).
const DUSUS_OLCEK := 2.5           # Düşüşün başındaki büyüklük.
const CARPMA_SURESI := 0.5         # Çarpınca büyük çift atış süresi.
const CARPMA_GUCU := 0.42
const ATIS_ARALIGI := 0.95         # Sürekli kalp atışının periyodu (sn), 10x'te.
const ATIS_EN_KISA := 0.45         # Seri büyüdükçe atış bu kadar hızlanabilir.
const ATIS_HIZLANMA := 0.012       # Her basamak (10) başına periyot kısalması (sn).
const ATIS_GUCU := 0.07
const FLAS_SONME := 3.5            # Parlama sönme hızı (1/sn).
const SARSINTI_SURESI := 0.25
const SARSINTI_GENLIGI := 0.09     # Kutu boyu oranı.
const SOK_SURESI := 0.4            # Şok halkası süresi.
const SOK_YARICAP := 1.5           # Şok halkasının son yarıçapı (kutu boyu oranı).
const YAY_YARICAP := 0.56          # Basamaklar arası dolum yayının yarıçapı (kutu boyu oranı).
const YAY_KALINLIK := 0.045        # Dolum yayı kalınlığı (kutu boyu oranı).
const YAY_ALFA := 0.5              # Dolum yayı saydamlığı.
const PARCACIK_SAYISI := 28
const PARCACIK_YERCEKIMI := 4.0    # Kutu boyu / sn².
const ISILTI_ARALIGI := 0.16       # Sürekli ışıltı doğma aralığı (sn).
const ISILTI_OMUR := 0.9
const DAGILMA_SURESI := 0.8
const DAGILMA_YERCEKIMI := 7.0
const KIL_KAYMA_SURESI := 0.15
const KIL_DURUS := 0.7
const KIL_SOLMA := 0.3
const KIL_ALT := 0.35              # Kıl payı çarptıktan sonra bu kadar aşağı kayıp solar (kutu boyu oranı).
# Yazılar düz (italik değil) ama yere açılı iner: sırayla 30° sola, 30° sağa, 40° sola, 40° sağa (2026-12-13).
const INIS_ACILARI: Array[float] = [-30.0, 30.0, -40.0, 40.0]
const DUSUS_DONUS := 1.6           # Düşerken açının bu katından iner (son anda yerine oturur).

var deger := 0                 # Gösterilen basamak (0 = gizli).
var _ilerleme_sayi := 0        # Gerçek seri sayısı: bir sonraki 10'luk basamağa dolum yayı için.
var _sok_carpan := 1.0         # Katman eşiğinde (10/25/50) şok halkası 2x büyük çizilir.
var _katman_esigi := false     # Katman eşiğinde seri_basamak sesi çalmasın (katman_<k> zaten çalar).
var _sifirla_flas := 0.0       # Sıfırlanmada uyarı renginde kısa parlama (0..1).
var _seri_aci := 0.0             # Sayının (ve "SERİ" başlığının) iniş açısı, radyan.
var _kil_aci := 0.0
var _seri_sira := 0
var _kil_sira := 1                 # Kıl payı sayaçla aynı anda gelirse ters yöne eğilsin diye 1'den.
var kil_merkezi := Vector2(-200.0, 60.0)  # Kıl payı yazısının yeri (yerel; HUD sayacın simetriğine koyar).
var _sayi_dusus := -1.0        # 0..1 düşüyor; <0 yok.
var _kil_dusus := -1.0
var _kil_t := -1.0
var _carpma := -1.0            # Çarpmadan sonra geçen süre; <0 yok.
var _zaman := 0.0              # Sürekli atış saati.
var _flas := 0.0
var _sarsinti := 0.0
var _sok := -1.0               # Şok halkası zamanı; <0 yok.
var _isilti_sayac := 0.0
var _parcaciklar: Array = []   # {konum, hiz, boy, omur, azami, renk, yildiz}
var _harfler: Array = []       # Sıfırlanma: {harf, konum, hiz, aci, donus, omur}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


static func inis_acisi(sira: int) -> float:
	return deg_to_rad(INIS_ACILARI[posmod(sira, INIS_ACILARI.size())])


func basamak_goster(yeni: int, katman_esigi: bool = false) -> void:
	deger = yeni
	_katman_esigi = katman_esigi
	_sok_carpan = 2.0 if katman_esigi else 1.0
	_seri_aci = inis_acisi(_seri_sira)
	_seri_sira += 1
	_sayi_dusus = 0.0
	_baslat()


# Her blokta çağrılır: bir sonraki 10'luk basamağa kalan ilerlemeyi (sayi % 10) yayla gösterir.
func ilerleme_goster(sayi_: int) -> void:
	var k := maxi(sayi_, 0)
	if k != _ilerleme_sayi:
		_ilerleme_sayi = k
		queue_redraw()


# Basamak katı olmayan katman eşiğinde (ör. 25) iki kat büyük şok halkası patlatır.
func katman_soku() -> void:
	_sok_carpan = 2.0
	_sok = 0.0
	_flas = 1.0
	_baslat()


func kil_payi() -> void:
	_kil_aci = inis_acisi(_kil_sira)
	_kil_sira += 1
	_kil_dusus = 0.0
	_kil_t = -1.0
	_baslat()


func sifirla(animasyonlu: bool = true) -> void:
	if animasyonlu and deger > 0:
		_harfleri_dok()
		_sifirla_flas = 1.0
		for p: Dictionary in _parcaciklar:
			p["omur"] = float(p["omur"]) * 0.35
		_baslat()
	deger = 0
	_ilerleme_sayi = 0
	_katman_esigi = false
	_sok_carpan = 1.0
	_sayi_dusus = -1.0
	_carpma = -1.0
	_sok = -1.0
	queue_redraw()


func temizle() -> void:
	deger = 0
	_ilerleme_sayi = 0
	_katman_esigi = false
	_sok_carpan = 1.0
	_sifirla_flas = 0.0
	_sayi_dusus = -1.0
	_kil_dusus = -1.0
	_kil_t = -1.0
	_carpma = -1.0
	_sok = -1.0
	_flas = 0.0
	_sarsinti = 0.0
	_parcaciklar.clear()
	_harfler.clear()
	set_process(false)
	queue_redraw()


# Sayı görünürken atış ve ışıltılar hep sürer.
func animasyon_var() -> bool:
	return deger > 0 or _sayi_dusus >= 0.0 or _kil_dusus >= 0.0 or _kil_t >= 0.0 or _carpma >= 0.0 \
		or _sok >= 0.0 or _flas > 0.0 or _sifirla_flas > 0.0 or not _parcaciklar.is_empty() or not _harfler.is_empty()


func _baslat() -> void:
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	var h: float = maxf(size.y, 1.0)
	_zaman += delta
	if _sayi_dusus >= 0.0:
		_sayi_dusus += delta / DUSUS_SURESI
		if _sayi_dusus >= 1.0:
			_sayi_dusus = -1.0
			_carp(seri_rengi(), true, _sayi_merkezi())
	if _kil_dusus >= 0.0:
		_kil_dusus += delta / DUSUS_SURESI
		if _kil_dusus >= 1.0:
			_kil_dusus = -1.0
			_kil_t = 0.0
			_carp(Tema.renk("vurgu"), false, kil_merkezi)
	elif _kil_t >= 0.0:
		_kil_t += delta
		if _kil_t >= KIL_KAYMA_SURESI + KIL_DURUS + KIL_SOLMA:
			_kil_t = -1.0
	if _carpma >= 0.0:
		_carpma += delta
		if _carpma >= CARPMA_SURESI:
			_carpma = -1.0
	if _sok >= 0.0:
		_sok += delta
		if _sok >= SOK_SURESI:
			_sok = -1.0
	_flas = maxf(_flas - delta * FLAS_SONME, 0.0)
	_sifirla_flas = maxf(_sifirla_flas - delta * FLAS_SONME, 0.0)
	_sarsinti = maxf(_sarsinti - delta, 0.0)
	# Sürekli ışıltılar: sayı görünürken çevresinden yükselen küçük yıldızlar.
	if deger > 0 and _sayi_dusus < 0.0:
		_isilti_sayac += delta
		while _isilti_sayac >= ISILTI_ARALIGI:
			_isilti_sayac -= ISILTI_ARALIGI
			_isilti_uret()
	for i in range(_parcaciklar.size() - 1, -1, -1):
		var p: Dictionary = _parcaciklar[i]
		p["omur"] = float(p["omur"]) - delta
		if float(p["omur"]) <= 0.0:
			_parcaciklar.remove_at(i)
			continue
		var yercekimi: float = 0.0 if bool(p.get("yildiz", false)) else PARCACIK_YERCEKIMI * h
		p["hiz"] = Vector2(p["hiz"]) + Vector2(0.0, yercekimi * delta)
		p["konum"] = Vector2(p["konum"]) + Vector2(p["hiz"]) * delta
	for i in range(_harfler.size() - 1, -1, -1):
		var harf: Dictionary = _harfler[i]
		harf["omur"] = float(harf["omur"]) - delta
		if float(harf["omur"]) <= 0.0:
			_harfler.remove_at(i)
			continue
		harf["hiz"] = Vector2(harf["hiz"]) + Vector2(0.0, DAGILMA_YERCEKIMI * h * delta)
		harf["konum"] = Vector2(harf["konum"]) + Vector2(harf["hiz"]) * delta
		harf["aci"] = float(harf["aci"]) + float(harf["donus"]) * delta
	if not animasyon_var():
		set_process(false)
	queue_redraw()


# Çarpma anı: çift atış, parlama, kıvılcımlar; basamakta ayrıca şok halkası ve sarsıntı.
func _carp(renk: Color, buyuk: bool, merkez: Vector2) -> void:
	if buyuk:
		_carpma = 0.0
		_flas = 1.0
		_sok = 0.0
		_sarsinti = SARSINTI_SURESI
	var ses: Node = get_node_or_null("/root/Ses") if is_inside_tree() else null
	if ses != null and buyuk and not _katman_esigi:
		ses.seri_basamak(deger / 10)
	var h: float = maxf(size.y, 1.0)
	var adet: int = PARCACIK_SAYISI if buyuk else PARCACIK_SAYISI / 2
	for i in adet:
		var aci: float = _rng.randf_range(0.0, TAU)
		var omur: float = _rng.randf_range(0.35, 0.7)
		_parcaciklar.append({
			"konum": merkez + Vector2(_rng.randf_range(-0.4, 0.4), _rng.randf_range(-0.15, 0.15)) * h,
			"hiz": Vector2.from_angle(aci) * h * _rng.randf_range(1.8, 4.2) + Vector2(0.0, -h * 1.2),
			"boy": maxf(h * _rng.randf_range(0.035, 0.075), 2.0),
			"omur": omur,
			"azami": omur,
			"renk": renk.lerp(Color.WHITE, 0.5) if i % 3 == 0 else renk,
			"yildiz": i % 4 == 0,
		})


func _isilti_uret() -> void:
	var h: float = maxf(size.y, 1.0)
	var olcu: Vector2 = _olcu(_sayac_metni(), _sayac_boyu())
	var merkez: Vector2 = _sayi_merkezi()
	var renk: Color = seri_rengi()
	_parcaciklar.append({
		"konum": merkez + Vector2(_rng.randf_range(-0.55, 0.55) * olcu.x, _rng.randf_range(-0.25, 0.3) * h),
		"hiz": Vector2(_rng.randf_range(-0.1, 0.1), _rng.randf_range(-0.7, -0.35)) * h,
		"boy": maxf(h * _rng.randf_range(0.03, 0.06), 2.0),
		"omur": ISILTI_OMUR,
		"azami": ISILTI_OMUR,
		"renk": renk.lerp(Color.WHITE, _rng.randf_range(0.2, 0.7)),
		"yildiz": true,
	})


func _harfleri_dok() -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var boy: int = _sayac_boyu()
	var metin: String = _sayac_metni()
	var sol: float = (size.x - _olcu(metin, boy).x) * 0.5
	var h: float = maxf(size.y, 1.0)
	var harfler: Array = []
	var x := 0.0
	for i in metin.length():
		var harf: String = metin[i]
		var en: float = font.get_string_size(harf, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		harfler.append([harf, Vector2(sol + x + en * 0.5, h * SAYI_MERKEZ)])
		x += en
	# "SERİ" başlığı da dökülür.
	var baslik: String = tr("SERI")
	var bboy: int = _baslik_boyu()
	var bsol: float = (size.x - _olcu(baslik, bboy).x) * 0.5
	x = 0.0
	for i in baslik.length():
		var harf: String = baslik[i]
		var en: float = font.get_string_size(harf, HORIZONTAL_ALIGNMENT_LEFT, -1, bboy).x
		harfler.append([harf, Vector2(bsol + x + en * 0.5, h * BASLIK_ORANI * 0.6), bboy])
		x += en
	var orta: Vector2 = _sayi_merkezi()
	for parca: Array in harfler:
		_harfler.append({
			"harf": parca[0],
			"konum": orta + ((parca[1] as Vector2) - orta).rotated(_seri_aci),
			"boy": parca[2] if parca.size() > 2 else boy,
			"hiz": Vector2(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-1.2, -0.3)) * h,
			"aci": _seri_aci,
			"donus": _rng.randf_range(-3.0, 3.0),
			"omur": DAGILMA_SURESI,
		})


func _sayac_metni() -> String:
	return tr("SERI_SAYAC") % deger


func _sayac_boyu() -> int:
	return maxi(roundi(size.y * YAZI_ORANI), 8)


func _baslik_boyu() -> int:
	return maxi(roundi(size.y * BASLIK_ORANI), 8)


func _kil_boyu() -> int:
	return maxi(roundi(size.y * KIL_YAZI_ORANI), 8)


func _olcu(metin: String, boy: int) -> Vector2:
	return ArayuzStil.BASLIK_FONTU.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)


# Sayının merkezi (kutuda ortalı).
func _sayi_merkezi() -> Vector2:
	return Vector2(size.x * 0.5, size.y * SAYI_MERKEZ)


# Basamak büyüdükçe ısınan renk: 10 → seri_1, 20 → seri_2, 30 → seri_3, 40+ → seri_4 (temadan).
func seri_rengi() -> Color:
	return Tema.renk("seri_%d" % clampi(deger / 10, 1, 4))


# Sürekli kalp atışı (0..1): her periyotta büyük atış + küçük atış.
func _atis() -> float:
	var periyot: float = maxf(ATIS_ARALIGI - ATIS_HIZLANMA * float(deger / 10), ATIS_EN_KISA)
	var f: float = fmod(_zaman, periyot) / periyot
	if f < 0.16:
		return sin(PI * f / 0.16)
	if f >= 0.22 and f < 0.36:
		return 0.55 * sin(PI * (f - 0.22) / 0.14)
	return 0.0


func _carpma_olcegi() -> float:
	if _carpma < 0.0:
		return 0.0
	var f: float = _carpma / CARPMA_SURESI
	if f < 0.45:
		return sin(PI * f / 0.45)
	if f >= 0.55:
		return 0.55 * sin(PI * (f - 0.55) / 0.45)
	return 0.0


func _draw() -> void:
	var isima: float = Tema.efekt("isima")
	var h: float = maxf(size.y, 1.0)
	var seri_r: Color = seri_rengi()
	var golge: Color = Tema.renk("arka_plan")
	var sarsinti := Vector2.ZERO
	if _sarsinti > 0.0:
		var g: float = _sarsinti / SARSINTI_SURESI
		sarsinti = Vector2.from_angle(_rng.randf() * TAU) * h * SARSINTI_GENLIGI * g * g
	if _sok >= 0.0:
		var f: float = _sok / SOK_SURESI
		var r: Color = seri_r.lerp(Color.WHITE, 0.3)
		r.a = (1.0 - f) * 0.9
		var yari: float = h * SOK_YARICAP * _sok_carpan * (1.0 - (1.0 - f) * (1.0 - f))
		draw_arc(_sayi_merkezi(), yari, 0.0, TAU, 48, r, maxf(h * 0.06 * (1.0 - f), 1.5), true)
	if _sifirla_flas > 0.0:
		var u: Color = Tema.renk("uyari")
		u.a = _sifirla_flas * 0.75 * (1.0 if Tema.parlama else 0.5)
		Isima.parilti(self, _sayi_merkezi(), h * lerpf(0.7, 1.5, 1.0 - _sifirla_flas), u)
	if _ilerleme_sayi > 0:
		var yay_r: float = h * YAY_YARICAP
		var yay_kal: float = maxf(h * YAY_KALINLIK, 2.0)
		var iz_r: Color = seri_r
		iz_r.a = 0.14
		draw_arc(_sayi_merkezi(), yay_r, 0.0, TAU, 40, iz_r, yay_kal * 0.75, true)
		var kalan_adim: int = _ilerleme_sayi % 10
		if kalan_adim > 0:
			var dolum: float = float(kalan_adim) / 10.0
			var yay_renk: Color = seri_r
			yay_renk.a = YAY_ALFA
			draw_arc(_sayi_merkezi(), yay_r, -PI * 0.5, -PI * 0.5 + TAU * dolum, 40, yay_renk, yay_kal, true)
	if deger > 0:
		var metin: String = _sayac_metni()
		var boy: int = _sayac_boyu()
		var merkez: Vector2 = _sayi_merkezi() + sarsinti
		var atis: float = _atis()
		if isima > 0.0:
			# Sürekli nefes alan hale + çarpma flaşı.
			var hale: Color = seri_r
			hale.a = (0.22 + 0.2 * atis) * isima
			Isima.parilti(self, merkez, h * (0.75 + 0.12 * atis), hale)
			if _flas > 0.0:
				var fr: Color = Color.WHITE.lerp(seri_r, 1.0 - _flas)
				fr.a = _flas * 0.8 * isima
				Isima.parilti(self, merkez, h * lerpf(0.9, 2.0, 1.0 - _flas), fr)
		if _sayi_dusus >= 0.0:
			var p: float = _sayi_dusus * _sayi_dusus * _sayi_dusus
			var r: Color = seri_r.lerp(Color.WHITE, 0.4)
			r.a = lerpf(0.5, 1.0, p)
			_yazi_ciz(metin, boy, merkez + Vector2(0.0, lerpf(-h * DUSUS_YUKSEKLIK, 0.0, p)),
				lerpf(DUSUS_OLCEK, 1.0, p), r, golge, 0.0, _seri_aci * lerpf(DUSUS_DONUS, 1.0, p))
		else:
			var olcek: float = 1.0 + ATIS_GUCU * atis + CARPMA_GUCU * _carpma_olcegi()
			var renk: Color = seri_r.lerp(Color.WHITE, 0.55 * _flas + 0.12 * atis)
			_yazi_ciz(metin, boy, merkez, olcek, renk, golge, isima, _seri_aci)
		# Başlık: sayıyla birlikte aynı açıyla döner (sayının merkezi etrafında).
		var baslik: String = tr("SERI")
		var bboy: int = _baslik_boyu()
		var b_r: Color = seri_r.lerp(Color.WHITE, 0.25)
		b_r.a = 0.9
		var orta: Vector2 = _sayi_merkezi()
		var b_konum: Vector2 = orta + (Vector2(size.x * 0.5, h * BASLIK_ORANI * 0.6) - orta).rotated(_seri_aci)
		_yazi_ciz(baslik, bboy, b_konum + sarsinti * 0.5, 1.0, b_r, golge, isima * 0.6, _seri_aci)
	for harf: Dictionary in _harfler:
		var a: float = clampf(float(harf["omur"]) / DAGILMA_SURESI, 0.0, 1.0)
		var r: Color = seri_r
		r.a = a
		_yazi_ciz(String(harf["harf"]), int(harf["boy"]), harf["konum"], 1.0, r, Color(golge, a * 0.8), 0.0, float(harf["aci"]))
	for p: Dictionary in _parcaciklar:
		var a: float = clampf(float(p["omur"]) / maxf(float(p["azami"]), 0.01), 0.0, 1.0)
		var c: Color = p["renk"]
		c.a = a
		var pb: float = float(p["boy"])
		var konum: Vector2 = p["konum"]
		if isima > 0.0:
			Isima.parilti(self, konum, pb * 2.6, Color(c.r, c.g, c.b, a * 0.5 * isima))
		if bool(p.get("yildiz", false)):
			_yildiz_ciz(konum, pb, c)
		else:
			draw_rect(Rect2(konum - Vector2(pb, pb) * 0.5, Vector2(pb, pb)), c)
	_kil_payi_ciz(h, Tema.renk("vurgu"), golge, isima)


# Dört köşeli ışıltı yıldızı.
func _yildiz_ciz(merkez: Vector2, boy: float, renk: Color) -> void:
	var u: float = boy * 0.9
	var i: float = boy * 0.22
	draw_colored_polygon(PackedVector2Array([
		merkez + Vector2(0, -u), merkez + Vector2(i, -i), merkez + Vector2(u, 0), merkez + Vector2(i, i),
		merkez + Vector2(0, u), merkez + Vector2(-i, i), merkez + Vector2(-u, 0), merkez + Vector2(-i, -i),
	]), renk)


func _kil_payi_ciz(h: float, renk: Color, golge: Color, isima: float) -> void:
	if _kil_dusus < 0.0 and _kil_t < 0.0:
		return
	var metin: String = tr("KIL_PAYI")
	var boy: int = _kil_boyu()
	var merkez: Vector2 = kil_merkezi
	if _kil_dusus >= 0.0:
		var p: float = _kil_dusus * _kil_dusus * _kil_dusus
		var r: Color = renk.lerp(Color.WHITE, 0.4)
		r.a = lerpf(0.5, 1.0, p)
		_yazi_ciz(metin, boy, merkez + Vector2(0.0, lerpf(-h * DUSUS_YUKSEKLIK, 0.0, p)),
			lerpf(DUSUS_OLCEK, 1.0, p), r, golge, 0.0, _kil_aci * lerpf(DUSUS_DONUS, 1.0, p))
		return
	var kayma: float = clampf(_kil_t / KIL_KAYMA_SURESI, 0.0, 1.0)
	kayma = 1.0 - (1.0 - kayma) * (1.0 - kayma)
	var a: float = 1.0 - clampf((_kil_t - KIL_KAYMA_SURESI - KIL_DURUS) / KIL_SOLMA, 0.0, 1.0)
	var r: Color = renk
	r.a = a
	_yazi_ciz(metin, boy, merkez + Vector2(0.0, h * KIL_ALT * kayma), 1.0, r, Color(golge, a * 0.8), isima * a, _kil_aci)


# Yazıyı merkezine göre ölçekleyip (ve döndürüp) koyu kenar, ışıma ve ince neon kenarla çizer.
func _yazi_ciz(metin: String, boy: int, merkez: Vector2, olcek: float, renk: Color, golge: Color,
		isima: float, aci: float = 0.0) -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var yukselik: float = font.get_ascent(boy) - font.get_descent(boy)
	if isima > 0.0:
		Isima.parilti(self, merkez, maxf(olcu.x, yukselik) * 0.8 * olcek,
			Color(renk.r, renk.g, renk.b, 0.35 * isima * renk.a))
	draw_set_transform(merkez, aci, Vector2.ONE * olcek)
	var konum := Vector2(-olcu.x * 0.5, yukselik * 0.5)
	draw_string_outline(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy,
		maxi(roundi(boy * 0.18), 2), Color(golge, golge.a * 0.85))
	if isima > 0.0:
		# İnce renkli neon kenar: yazı ışık saçıyormuş gibi.
		var kenar: Color = renk
		kenar.a = 0.45 * isima * renk.a
		draw_string_outline(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy,
			maxi(roundi(boy * 0.08), 1), kenar)
	draw_string(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)
	draw_set_transform_matrix(Transform2D.IDENTITY)

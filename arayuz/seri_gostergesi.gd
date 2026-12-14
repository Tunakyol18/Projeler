class_name SeriGostergesi
extends Control

# Seri sayacı ve Kıl Payı yazısı (PLAN.md §47, yenileme 2026-12-14):
# İlk 10'a ulaşıldığında önce tek başına "SERİ!" hafif eğimli düşüşle belirip kaybolur, ardından
# yalnızca sayı (10, 20, 30…) düşüp yerine oturur. Sürekli etiket ve etrafındaki dolum dairesi yok.
# Her blokta mevcut sayı kısa bir parlama + küçük nabız verir; her 50'de bir renk (seri_1..seri_8)
# ve parlama gücü yükselir. Sıfırlanınca harfler aşağı dökülerek saydamlaşır.
# Kıl Payı yazısı sol üstte aynı hafif eğimli temiz stilde belirip solar.

const YAZI_ORANI := 0.72           # Sayı yazı boyu / kutu boyu.
const SERI_GIRIS_ORANI := 0.52     # İlk 10'daki tek başına "SERİ!" yazı boyu / kutu boyu.
const SAYI_MERKEZ := 0.52          # Sayının dikey merkezi (kutu boyu oranı).
const KIL_YAZI_ORANI := 0.42       # Kıl payı yazı boyu / kutu boyu.
const SERI_GIRIS_SURESI := 0.52    # İlk 10'da "SERİ!" yazısının görünme süresi (sn).
const DUSUS_SURESI := 0.18
const DUSUS_YUKSEKLIK := 1.4       # Düşüşün başladığı yükseklik (kutu boyu oranı).
const DUSUS_OLCEK := 1.7           # Düşüşün başındaki büyüklük.
const CARPMA_SURESI := 0.42        # Basamak çarpınca nabız süresi (sn).
const CARPMA_GUCU := 0.30
const BLOK_PARLAMA_SONME := 4.5    # Her bloktaki kısa parlamanın sönme hızı (1/sn).
const BLOK_NABIZ := 0.09           # Her blokta sayının küçük büyüme payı.
const ATIS_ARALIGI := 0.95         # Sürekli hafif nefes alma periyodu (sn).
const ATIS_EN_KISA := 0.48         # Seri büyüdükçe bu kadar hızlanabilir.
const ATIS_HIZLANMA := 0.008       # Her basamak (10) başına periyot kısalması (sn).
const ATIS_GUCU := 0.045
const FLAS_SONME := 3.5            # Basamak parlama sönme hızı (1/sn).
const SARSINTI_SURESI := 0.22
const SARSINTI_GENLIGI := 0.07     # Kutu boyu oranı.
const SOK_SURESI := 0.38           # Şok halkası süresi (sn).
const SOK_YARICAP := 1.3           # Şok halkasının son yarıçapı (kutu boyu oranı).
const PARCACIK_SAYISI := 16
const BLOK_PARCACIK_SAYISI := 3
const PARCACIK_YERCEKIMI := 3.6    # Kutu boyu / sn².
const DAGILMA_SURESI := 0.75
const DAGILMA_YERCEKIMI := 6.5
const KIL_KAYMA_SURESI := 0.15
const KIL_DURUS := 0.65
const KIL_SOLMA := 0.28
const KIL_ALT := 0.24              # Kıl payı çarptıktan sonra hafifçe aşağı kayıp solar (kutu boyu oranı).
const KADEME_ADIMI := 50           # Her 50 seride renk ve parlama kademesi yükselir.
const KADEME_SAYISI := 8           # seri_1 .. seri_8.
const PARLAMA_ARTIS := 0.15        # Her renk kademesinde parlama çarpanı artışı (1.0 → 2.05).
const RENK_GECIS_SOK := 1.5        # 50'lik renk geçişinde şok halkası çarpanı.
# Stabil, hafif eğimli iniş açıları (derece): ±7° / ±5°.
const INIS_ACILARI: Array[float] = [-7.0, 7.0, -5.0, 5.0]
const DUSUS_DONUS := 1.35          # Düşerken açının bu katından iner, yerine oturur.

var deger := 0                 # Gösterilen (veya giriş sonrası gösterilecek) basamak (0 = gizli).
var _ilerleme_sayi := 0        # Gerçek seri sayısı: her yeni blokta kısa parlama tetiklemek için.
var _sok_carpan := 1.0         # Katman eşiğinde 2x, 50'lik renk geçişinde 1.5x şok halkası.
var _katman_esigi := false     # Katman eşiğinde seri_basamak sesi çalmasın (katman_<k> zaten çalar).
var _sifirla_flas := 0.0       # Sıfırlanmada uyarı renginde kısa parlama (0..1).
var _seri_aci := 0.0           # Sayının iniş açısı (radyan).
var _kil_aci := 0.0
var _seri_sira := 0
var _kil_sira := 1             # Kıl payı sayaçla aynı anda gelirse ters yöne eğilsin diye 1'den.
var kil_merkezi := Vector2(-200.0, 60.0)  # Kıl payı yazısının yeri (yerel; HUD yerleştirir).
var _seri_giris := -1.0        # İlk 10'da tek başına "SERİ!" süresi; <0 yok.
var _bekleyen_basamak := 0     # "SERİ!" girişi bitince düşecek basamak.
var _sayi_dusus := -1.0        # 0..1 düşüyor; <0 yok.
var _blok_parlama := 0.0       # Her blokta 1 -> 0 kısa beyaz parlama + nabız.
var _kil_dusus := -1.0
var _kil_t := -1.0
var _carpma := -1.0            # Çarpmadan sonra geçen süre; <0 yok.
var _zaman := 0.0              # Sürekli nefes saati.
var _flas := 0.0
var _sarsinti := 0.0
var _sok := -1.0               # Şok halkası zamanı; <0 yok.
var _parcaciklar: Array = []   # {konum, hiz, boy, omur, azami, renk}
var _harfler: Array = []       # Sıfırlanma: {harf, konum, hiz, aci, donus, omur, boy}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


static func inis_acisi(sira: int) -> float:
	return deg_to_rad(INIS_ACILARI[posmod(sira, INIS_ACILARI.size())])


func seri_kademesi() -> int:
	return clampi(deger / KADEME_ADIMI + 1, 1, KADEME_SAYISI)


func parlama_carpani() -> float:
	return 1.0 + float(seri_kademesi() - 1) * PARLAMA_ARTIS


# Her 50'de bir ısınan 8 renk (temadan: seri_1 .. seri_8).
func seri_rengi() -> Color:
	return Tema.renk("seri_%d" % seri_kademesi())


func basamak_goster(yeni: int, katman_esigi: bool = false) -> void:
	var onceki_deger: int = deger
	var onceki_kademe: int = clampi(onceki_deger / KADEME_ADIMI + 1, 1, KADEME_SAYISI)
	deger = yeni
	_katman_esigi = katman_esigi
	var yeni_kademe: int = seri_kademesi()
	var renk_degisti: bool = onceki_deger > 0 and yeni_kademe > onceki_kademe
	_sok_carpan = 2.0 if katman_esigi else (RENK_GECIS_SOK if renk_degisti else 1.0)
	if onceki_deger == 0 and _seri_giris < 0.0:
		# İlk seri: önce tek başına "SERİ!" belirir, bitince sayı düşer.
		_seri_aci = inis_acisi(_seri_sira)
		_seri_sira += 1
		_seri_giris = 0.0
		_bekleyen_basamak = yeni
		_kivilcim_sac(_sayi_merkezi(), seri_rengi(), PARCACIK_SAYISI / 2)
		_baslat()
		return
	if _seri_giris >= 0.0:
		_bekleyen_basamak = yeni
		_baslat()
		return
	_basamak_dususu_baslat()


func _basamak_dususu_baslat() -> void:
	_seri_aci = inis_acisi(_seri_sira)
	_seri_sira += 1
	_sayi_dusus = 0.0
	_baslat()


# Her blokta çağrılır: seri görünürken her okta kısa parlama ve küçük kıvılcım tetikler.
func ilerleme_goster(sayi_: int) -> void:
	var k := maxi(sayi_, 0)
	var artti: bool = k > _ilerleme_sayi
	_ilerleme_sayi = k
	if artti and deger > 0 and _seri_giris < 0.0:
		_blok_parlama = 1.0
		_kivilcim_sac(_sayi_merkezi(), seri_rengi(), BLOK_PARCACIK_SAYISI)
		_baslat()
	else:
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
	if animasyonlu and deger > 0 and _seri_giris < 0.0:
		_harfleri_dok()
		_sifirla_flas = 1.0
		for p: Dictionary in _parcaciklar:
			p["omur"] = float(p["omur"]) * 0.35
		_baslat()
	deger = 0
	_ilerleme_sayi = 0
	_katman_esigi = false
	_sok_carpan = 1.0
	_seri_giris = -1.0
	_bekleyen_basamak = 0
	_sayi_dusus = -1.0
	_blok_parlama = 0.0
	_carpma = -1.0
	_sok = -1.0
	queue_redraw()


func temizle() -> void:
	deger = 0
	_ilerleme_sayi = 0
	_katman_esigi = false
	_sok_carpan = 1.0
	_sifirla_flas = 0.0
	_seri_giris = -1.0
	_bekleyen_basamak = 0
	_sayi_dusus = -1.0
	_blok_parlama = 0.0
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


func animasyon_var() -> bool:
	return deger > 0 or _seri_giris >= 0.0 or _sayi_dusus >= 0.0 or _blok_parlama > 0.0 \
		or _kil_dusus >= 0.0 or _kil_t >= 0.0 or _carpma >= 0.0 or _sok >= 0.0 \
		or _flas > 0.0 or _sifirla_flas > 0.0 or not _parcaciklar.is_empty() or not _harfler.is_empty()


func _baslat() -> void:
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	var h: float = maxf(size.y, 1.0)
	_zaman += delta
	if _seri_giris >= 0.0:
		_seri_giris += delta
		if _seri_giris >= SERI_GIRIS_SURESI:
			_seri_giris = -1.0
			var bekleyen: int = _bekleyen_basamak
			_bekleyen_basamak = 0
			if bekleyen > 0:
				deger = bekleyen
				_basamak_dususu_baslat()
	elif _sayi_dusus >= 0.0:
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
	_blok_parlama = maxf(_blok_parlama - delta * BLOK_PARLAMA_SONME, 0.0)
	_flas = maxf(_flas - delta * FLAS_SONME, 0.0)
	_sifirla_flas = maxf(_sifirla_flas - delta * FLAS_SONME, 0.0)
	_sarsinti = maxf(_sarsinti - delta, 0.0)
	for i in range(_parcaciklar.size() - 1, -1, -1):
		var p: Dictionary = _parcaciklar[i]
		p["omur"] = float(p["omur"]) - delta
		if float(p["omur"]) <= 0.0:
			_parcaciklar.remove_at(i)
			continue
		p["hiz"] = Vector2(p["hiz"]) + Vector2(0.0, PARCACIK_YERCEKIMI * h * delta)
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


func _carp(renk: Color, buyuk: bool, merkez: Vector2) -> void:
	if buyuk:
		_carpma = 0.0
		_flas = 1.0
		_sok = 0.0
		_sarsinti = SARSINTI_SURESI
	var ses: Node = get_node_or_null("/root/Ses") if is_inside_tree() else null
	if ses != null and buyuk and not _katman_esigi:
		ses.seri_basamak(deger / 10)
	_kivilcim_sac(merkez, renk, PARCACIK_SAYISI if buyuk else PARCACIK_SAYISI / 2)


func _kivilcim_sac(merkez: Vector2, renk: Color, adet: int) -> void:
	var h: float = maxf(size.y, 1.0)
	for i in adet:
		var aci: float = _rng.randf_range(0.0, TAU)
		var omur: float = _rng.randf_range(0.32, 0.62)
		_parcaciklar.append({
			"konum": merkez + Vector2(_rng.randf_range(-0.32, 0.32), _rng.randf_range(-0.14, 0.14)) * h,
			"hiz": Vector2.from_angle(aci) * h * _rng.randf_range(1.4, 3.2) + Vector2(0.0, -h * 0.9),
			"boy": maxf(h * _rng.randf_range(0.03, 0.06), 2.0),
			"omur": omur,
			"azami": omur,
			"renk": renk.lerp(Color.WHITE, 0.5) if i % 3 == 0 else renk,
		})


func _harfleri_dok() -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var boy: int = _sayac_boyu()
	var metin: String = _sayac_metni()
	var sol: float = (size.x - _olcu(metin, boy).x) * 0.5
	var h: float = maxf(size.y, 1.0)
	var orta: Vector2 = _sayi_merkezi()
	var x := 0.0
	for i in metin.length():
		var harf: String = metin[i]
		var en: float = font.get_string_size(harf, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		var p_konum := Vector2(sol + x + en * 0.5, h * SAYI_MERKEZ)
		_harfler.append({
			"harf": harf,
			"konum": orta + (p_konum - orta).rotated(_seri_aci),
			"boy": boy,
			"hiz": Vector2(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-1.1, -0.3)) * h,
			"aci": _seri_aci,
			"donus": _rng.randf_range(-2.5, 2.5),
			"omur": DAGILMA_SURESI,
		})
		x += en


func _sayac_metni() -> String:
	return tr("SERI_SAYAC") % deger


func _sayac_boyu() -> int:
	return maxi(roundi(size.y * YAZI_ORANI), 8)


func _giris_boyu() -> int:
	return maxi(roundi(size.y * SERI_GIRIS_ORANI), 8)


func _kil_boyu() -> int:
	return maxi(roundi(size.y * KIL_YAZI_ORANI), 8)


func _olcu(metin: String, boy: int) -> Vector2:
	return ArayuzStil.BASLIK_FONTU.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)


func _sayi_merkezi() -> Vector2:
	return Vector2(size.x * 0.5, size.y * SAYI_MERKEZ)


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
	var parlama_k: float = parlama_carpani()
	var golge: Color = Tema.renk("arka_plan")
	var sarsinti := Vector2.ZERO
	if _sarsinti > 0.0:
		var g: float = _sarsinti / SARSINTI_SURESI
		sarsinti = Vector2.from_angle(_rng.randf() * TAU) * h * SARSINTI_GENLIGI * g * g
	if _sok >= 0.0:
		var f: float = _sok / SOK_SURESI
		var r: Color = seri_r.lerp(Color.WHITE, 0.3)
		r.a = (1.0 - f) * 0.85
		var yari: float = h * SOK_YARICAP * _sok_carpan * (1.0 - (1.0 - f) * (1.0 - f))
		draw_arc(_sayi_merkezi(), yari, 0.0, TAU, 48, r, maxf(h * 0.05 * (1.0 - f), 1.5), true)
	if _sifirla_flas > 0.0:
		var u: Color = Tema.renk("uyari")
		u.a = _sifirla_flas * 0.7 * (1.0 if Tema.parlama else 0.45)
		Isima.parilti(self, _sayi_merkezi(), h * lerpf(0.65, 1.4, 1.0 - _sifirla_flas), u)
	if _seri_giris >= 0.0:
		_seri_giris_ciz(h, seri_r, golge, isima)
	elif deger > 0:
		var metin: String = _sayac_metni()
		var boy: int = _sayac_boyu()
		var merkez: Vector2 = _sayi_merkezi() + sarsinti
		var atis: float = _atis()
		var vurgu: float = maxf(_flas, _blok_parlama)
		if isima > 0.0:
			var hale: Color = seri_r.lerp(Color.WHITE, 0.35 * _blok_parlama)
			hale.a = minf((0.20 + 0.16 * atis + 0.32 * _blok_parlama) * parlama_k * isima, 0.9)
			Isima.parilti(self, merkez, h * (0.68 + 0.10 * atis + 0.20 * _blok_parlama) * minf(parlama_k, 1.65), hale)
			if _flas > 0.0:
				var fr: Color = Color.WHITE.lerp(seri_r, 1.0 - _flas)
				fr.a = minf(_flas * 0.75 * parlama_k * isima, 0.95)
				Isima.parilti(self, merkez, h * lerpf(0.8, 1.8, 1.0 - _flas), fr)
		if _sayi_dusus >= 0.0:
			var p: float = _sayi_dusus * _sayi_dusus * _sayi_dusus
			var r: Color = seri_r.lerp(Color.WHITE, 0.4)
			r.a = lerpf(0.55, 1.0, p)
			_yazi_ciz(metin, boy, merkez + Vector2(0.0, lerpf(-h * DUSUS_YUKSEKLIK, 0.0, p)),
				lerpf(DUSUS_OLCEK, 1.0, p), r, golge, isima * 0.6 * parlama_k, _seri_aci * lerpf(DUSUS_DONUS, 1.0, p))
		else:
			var olcek: float = 1.0 + ATIS_GUCU * atis + BLOK_NABIZ * _blok_parlama + CARPMA_GUCU * _carpma_olcegi()
			var renk: Color = seri_r.lerp(Color.WHITE, 0.6 * vurgu + 0.1 * atis)
			_yazi_ciz(metin, boy, merkez, olcek, renk, golge, isima * parlama_k, _seri_aci)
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
			Isima.parilti(self, konum, pb * 2.2, Color(c.r, c.g, c.b, a * 0.45 * isima))
		draw_circle(konum, pb * 0.5, c)
	_kil_payi_ciz(h, Tema.renk("vurgu"), golge, isima)


# İlk 10'da tek başına beliren "SERİ!" yazısı.
func _seri_giris_ciz(h: float, renk: Color, golge: Color, isima: float) -> void:
	var p: float = clampf(_seri_giris / SERI_GIRIS_SURESI, 0.0, 1.0)
	var alfa: float = (p / 0.15) if p < 0.15 else ((1.0 - (p - 0.72) / 0.28) if p > 0.72 else 1.0)
	var y_kayma: float = -h * 0.9 * (1.0 - pow(p / 0.25, 2.0)) if p < 0.25 else 0.0
	var olcek: float = lerpf(1.35, 1.0, p / 0.25) if p < 0.25 else (lerpf(1.0, 0.88, (p - 0.72) / 0.28) if p > 0.72 else 1.0)
	var c: Color = renk.lerp(Color.WHITE, 0.5 if p < 0.2 else 0.0)
	c.a = clampf(alfa, 0.0, 1.0)
	_yazi_ciz(tr("SERI") + "!", _giris_boyu(), _sayi_merkezi() + Vector2(0.0, y_kayma),
		olcek, c, Color(golge, c.a * 0.85), isima * c.a, _seri_aci)


func _kil_payi_ciz(h: float, renk: Color, golge: Color, isima: float) -> void:
	if _kil_dusus < 0.0 and _kil_t < 0.0:
		return
	var metin: String = tr("KIL_PAYI")
	var boy: int = _kil_boyu()
	var merkez: Vector2 = kil_merkezi
	if _kil_dusus >= 0.0:
		var p: float = _kil_dusus * _kil_dusus * _kil_dusus
		var r: Color = renk.lerp(Color.WHITE, 0.45)
		r.a = lerpf(0.55, 1.0, p)
		_yazi_ciz(metin, boy, merkez + Vector2(0.0, lerpf(-h * DUSUS_YUKSEKLIK * 0.75, 0.0, p)),
			lerpf(1.5, 1.0, p), r, golge, isima * 0.6, _kil_aci * lerpf(DUSUS_DONUS, 1.0, p))
		return
	var kayma: float = clampf(_kil_t / KIL_KAYMA_SURESI, 0.0, 1.0)
	kayma = 1.0 - (1.0 - kayma) * (1.0 - kayma)
	var a: float = 1.0 - clampf((_kil_t - KIL_KAYMA_SURESI - KIL_DURUS) / KIL_SOLMA, 0.0, 1.0)
	var r: Color = renk
	r.a = a
	_yazi_ciz(metin, boy, merkez + Vector2(0.0, h * KIL_ALT * kayma), 1.0, r, Color(golge, a * 0.8), isima * a, _kil_aci)


# Temiz neon yazı: tek ince okunurluk konturu + yumuşak ışıma (çift kalın çerçeve yok).
func _yazi_ciz(metin: String, boy: int, merkez: Vector2, olcek: float, renk: Color, golge: Color,
		isima: float, aci: float = 0.0) -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var yukselik: float = font.get_ascent(boy) - font.get_descent(boy)
	if isima > 0.0:
		Isima.parilti(self, merkez, maxf(olcu.x, yukselik) * 0.75 * olcek,
			Color(renk.r, renk.g, renk.b, minf(0.32 * isima * renk.a, 0.85)))
	draw_set_transform(merkez, aci, Vector2.ONE * olcek)
	var konum := Vector2(-olcu.x * 0.5, yukselik * 0.5)
	draw_string_outline(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy,
		maxi(roundi(boy * 0.08), 2), Color(golge, golge.a * 0.82))
	draw_string(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)
	draw_set_transform_matrix(Transform2D.IDENTITY)

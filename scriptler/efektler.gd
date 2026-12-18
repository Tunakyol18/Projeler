extends Node2D

# Kısa görsel efektler (PLAN.md §15 & §33). Blokta: 12 ok skinine özel parçalanma,
# 6 kalkan skinine özel darbe imzası ve 6 zıt (Nemesis) eşleşmeye özel birleşik tepki.
# Oynanışı etkilemez; kendi saatiyle akar, en fazla ~0,56 sn içinde tamamen biter.
# Renkler ve ışıma temadan, boyutlar kısa kenardan.

const PARCA_SAYISI: int = 3            # Klasik ok: baş + gövdenin iki yarısı.
const KIVILCIM_YAYILMA: float = 1.1    # Kıvılcımlar dış yönün ± bu kadar (radyan) içine saçılır.
const KIVILCIM_HIZ := [0.6, 1.4]       # Kısa kenar / sn.
const KIVILCIM_OMUR := [0.18, 0.32]
const KIVILCIM_KUYRUK: float = 0.035   # Çizgi uzunluğu = hız × bu süre.
const PARCA_YAYILMA: float = 0.9
const PARCA_HIZ := [0.25, 0.5]
const PARCA_OMUR: float = 0.38
const PARCA_DONUS: float = 14.0        # Parçaların en hızlı dönüşü (radyan / sn).
const SURTUNME: float = 4.0            # Hız her saniye e^-4 katına iner.
const BULUT_SURTUNME: float = 2.6
const YAPISAN_AZAMI: int = 2           # Kalkanda aynı anda en fazla bu kadar Mızrak yapışık görünür.
const YAPISAN_OMUR: float = 0.42       # Mızrak kalkana saplanıp solana kadar (sn).
const YAPISAN_DURMA: float = 0.50      # Ömrün bu kadarı tam görünür, kalanı şeffaflaşır.
const SAPLANMA_DERINLIK: float = 0.016 # Çarpışta kalkana gömülme (kısa kenar oranı); sonra kısmen geri çıkar.
const SAPLANMA_SARSINTI_ACI: float = 0.16   # Titreme: en çok bu kadar radyan (≈9°), hızla söner.
const SAPLANMA_PARLAMA: float = 0.14   # Çarpış parlaması ve şok halkası süresi (sn).
const KIL_HALKA_OMUR: float = 0.55     # Kıl payı merkez halkası ömrü (sn).
const KIL_HALKA_SON_ORAN: float = 0.26 * 1.6
const KIL_KIVILCIM_SAYISI: int = 28
const KIL_VINYET_OMUR: float = 0.35    # Kıl payı ekran kenarı vinyet süresi (sn).
const KIL_VINYET_KALINLIK: float = 0.03
const KIL_YAZI_OMUR: float = 0.50      # Çekirdek üstü küçük "Kıl payı!" kopyası süresi (sn).
const KIL_YAZI_BOY_ORANI: float = 0.042

const ZIT_TEPKILER: Dictionary = {
	"su:alev": "buhar",
	"sonik:kristal": "catlak",
	"glitch:reaktor": "kisadevre",
	"karadelik:nova": "supernova",
	"gunes:hilal": "tutulma",
	"diken:kalp": "sektirme",
}

var kivilcimlar: Array[Dictionary] = []  # { konum, hiz, yas, omur, renk, kalinlik }
var parcalar: Array[Dictionary] = []     # { konum, hiz, yas, omur, aci, donus, tur, renk, boy, en, boy_y }
var halkalar: Array[Dictionary] = []     # { konum, yas, omur, bas_r, son_r, bas_aci, son_aci, renk, hale_renk, kalinlik }
var bulutlar: Array[Dictionary] = []     # { konum, hiz, yas, omur, bas_r, son_r, renk, kenar_renk, alfa, koyu }
var arklar: Array[Dictionary] = []       # { konum, aci, uzunluk, yas, omur, renk, tohum }
var yapisanlar: Array[Dictionary] = []   # { konum, aci, rel, yaricap, yas, omur, renk }
var kalkan: Node2D = null                # Verilirse yapışan Mızrak kalkanın dönüşünü izler.
var tutulmalar: Array[Dictionary] = []   # { konum, yas, omur, azami_r, kenar_renk, hale_renk }

var _rng := RandomNumberGenerator.new()
var _kisa_kenar: float = 720.0
var _zaman: float = 0.0
var _vinyet_kalan: float = 0.0
var _vinyet_boyut: Vector2 = Vector2.ZERO
var _merkez_yazi_kalan: float = 0.0
var _merkez_yazi_konum: Vector2 = Vector2.ZERO


func _init() -> void:
	_rng.randomize()


static func zit_tepki(ok_skin: String, kalkan_skin: String) -> String:
	return String(ZIT_TEPKILER.get(ok_skin + ":" + kalkan_skin, ""))


# nokta: okun kalkana değdiği yer; aci: merkezden o noktaya doğru (dış yön).
# renk: çarpan okun tema renk anahtarı; ok hangi renkteyse o renkte kırılır.
func blok(nokta: Vector2, aci: float, adet: int, kisa_kenar: float, renk: String = "ok",
		ok_skin: String = "kalp", kalkan_skin: String = "kalp", yapisarak: bool = false) -> void:
	_kisa_kenar = kisa_kenar
	var olcek: float = clampf(float(maxi(adet, 2)) / 10.0, 0.5, 1.15)
	if yapisarak and ok_skin == "mizrak":
		_mizrak_yapis(nokta, aci, renk)  # Adaletin Mızrağı kırılmaz: kalkana yapışıp solar.
	else:
		_ok_parcalanmasi(nokta, aci, adet, kisa_kenar, renk, ok_skin, olcek)
	_kalkan_darbesi(nokta, aci, kisa_kenar, kalkan_skin, olcek)
	var tepki: String = zit_tepki(ok_skin, kalkan_skin)
	if tepki != "":
		_zit_tepkisi(nokta, aci, kisa_kenar, tepki, olcek)
	queue_redraw()


# Yalnız blok kıvılcımı (ok parçası yok): ör. tam kalkana yük oturduğunda (yetenekler §7.2).
func kivilcim(nokta: Vector2, aci: float, adet: int, kisa_kenar: float, renk: String = "vurgu") -> void:
	_kisa_kenar = kisa_kenar
	_kivilcim_sac(nokta, aci, adet, kisa_kenar, renk)
	queue_redraw()


func _kivilcim_sac(nokta: Vector2, aci: float, adet: int, kk: float, renk: String) -> void:
	for i in adet:
		kivilcimlar.append({
			"konum": nokta,
			"hiz": Vector2.from_angle(aci + _rng.randf_range(-KIVILCIM_YAYILMA, KIVILCIM_YAYILMA))
				* kk * _rng.randf_range(KIVILCIM_HIZ[0], KIVILCIM_HIZ[1]),
			"yas": 0.0,
			"omur": _rng.randf_range(KIVILCIM_OMUR[0], KIVILCIM_OMUR[1]),
			"renk": renk,
			"kalinlik": 1.0,
		})


# Mızrak blokta parçalanmaz: kalkanın üstünde kısa bir an durur, sonra şeffaflaşır (en çok YAPISAN_AZAMI tane).
func _mizrak_yapis(nokta: Vector2, aci: float, renk: String) -> void:
	while yapisanlar.size() >= YAPISAN_AZAMI:
		yapisanlar.remove_at(0)
	var kayit := {"konum": nokta, "aci": aci, "yas": 0.0, "omur": YAPISAN_OMUR, "renk": renk,
		"tohum": _rng.randf() * TAU}
	if kalkan != null and kalkan.get("arena") != null:
		var fark: Vector2 = nokta - kalkan.arena.merkez
		kayit["yaricap"] = fark.length()
		kayit["rel"] = fark.angle() - float(kalkan.gorunen_aci)
	yapisanlar.append(kayit)


func _adet(taban: int, olcek: float) -> int:
	return maxi(2, int(round(float(taban) * olcek)))


func _ok_parcalanmasi(nokta: Vector2, aci: float, adet: int, kk: float,
		renk: String, ok_skin: String, olcek: float) -> void:
	var dis := Vector2.from_angle(aci)
	match ok_skin:
		"su":
			var n: int = _adet(12, olcek)
			for i in n:
				var a: float = aci + _rng.randf_range(-1.25, 1.25)
				var sp: float = kk * _rng.randf_range(0.32, 0.95)
				parcalar.append({
					"konum": nokta + dis * kk * _rng.randf_range(0.0, 0.03),
					"hiz": Vector2.from_angle(a) * sp,
					"yas": 0.0,
					"omur": _rng.randf_range(0.24, 0.42),
					"aci": a,
					"donus": 0.0,
					"tur": "damla",
					"renk": renk,
					"boy": kk * _rng.randf_range(0.009, 0.018),
				})
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.28,
				"bas_r": kk * 0.012,
				"son_r": kk * 0.075,
				"bas_aci": aci - 1.15,
				"son_aci": aci + 1.15,
				"renk": renk,
				"hale_renk": renk,
				"kalinlik": 0.007,
			})
		"sonik":
			for k in 3:
				halkalar.append({
					"konum": nokta + dis * kk * (float(k) * 0.014),
					"yas": -float(k) * 0.035,
					"omur": 0.30,
					"bas_r": kk * 0.018,
					"son_r": kk * (0.095 + float(k) * 0.028),
					"bas_aci": aci - 0.95,
					"son_aci": aci + 0.95,
					"renk": "yazi" if k == 0 else renk,
					"hale_renk": renk,
					"kalinlik": 0.008 - float(k) * 0.0018,
				})
			for i in _adet(6, olcek):
				var a: float = aci + _rng.randf_range(-1.0, 1.0)
				kivilcimlar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.45, 0.9),
					"yas": 0.0,
					"omur": _rng.randf_range(0.16, 0.26),
					"renk": renk,
					"kalinlik": 1.0,
				})
		"glitch":
			for i in _adet(11, olcek):
				var a: float = aci + _rng.randf_range(-1.15, 1.15)
				var sp: float = kk * _rng.randf_range(0.28, 0.85)
				parcalar.append({
					"konum": nokta + Vector2(_rng.randf_range(-kk * 0.012, kk * 0.012), _rng.randf_range(-kk * 0.012, kk * 0.012)),
					"hiz": Vector2.from_angle(a) * sp,
					"yas": 0.0,
					"omur": _rng.randf_range(0.20, 0.36),
					"aci": 0.0,
					"donus": 0.0,
					"tur": "piksel",
					"renk": "yazi" if i % 4 == 0 else renk,
					"en": kk * _rng.randf_range(0.012, 0.028),
					"boy_y": kk * _rng.randf_range(0.009, 0.018),
				})
		"karadelik":
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.28,
				"bas_r": kk * 0.085,
				"son_r": kk * 0.006,
				"bas_aci": 0.0,
				"son_aci": TAU,
				"renk": renk,
				"hale_renk": "mavi_ok_parilti",
				"kalinlik": 0.007,
			})
			bulutlar.append({
				"konum": nokta,
				"hiz": Vector2.ZERO,
				"yas": 0.0,
				"omur": 0.26,
				"bas_r": kk * 0.042,
				"son_r": kk * 0.004,
				"renk": renk,
				"kenar_renk": renk,
				"alfa": 0.95,
				"koyu": true,
			})
			for i in _adet(10, olcek):
				var a: float = _rng.randf_range(0.0, TAU)
				var dist: float = kk * _rng.randf_range(0.055, 0.11)
				var bas_konum: Vector2 = nokta + Vector2.from_angle(a) * dist
				var hiz_vektoru: Vector2 = -Vector2.from_angle(a) * dist * 3.4 + Vector2.from_angle(a + PI * 0.5) * kk * 0.15
				parcalar.append({
					"konum": bas_konum,
					"hiz": hiz_vektoru,
					"yas": 0.0,
					"omur": _rng.randf_range(0.20, 0.30),
					"aci": a,
					"donus": 8.0,
					"tur": "bosluk",
					"renk": renk,
					"boy": kk * _rng.randf_range(0.006, 0.012),
					"koyu": i % 3 == 0,
				})
		"gunes":
			bulutlar.append({
				"konum": nokta,
				"hiz": Vector2.ZERO,
				"yas": 0.0,
				"omur": 0.18,
				"bas_r": kk * 0.028,
				"son_r": kk * 0.005,
				"renk": "yazi",
				"kenar_renk": "",
				"alfa": 0.90,
				"koyu": false,
			})
			for i in _adet(10, olcek):
				var a: float = aci + _rng.randf_range(-1.3, 1.3)
				kivilcimlar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.65, 1.35),
					"yas": 0.0,
					"omur": _rng.randf_range(0.18, 0.30),
					"renk": "yazi" if i % 3 == 0 else renk,
					"kalinlik": 1.35,
				})
		"diken":
			for i in _adet(6, olcek):
				var a: float = aci + _rng.randf_range(-1.05, 1.05)
				parcalar.append({
					"konum": nokta + dis * kk * _rng.randf_range(0.0, 0.04),
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.32, 0.72),
					"yas": 0.0,
					"omur": _rng.randf_range(0.28, 0.42),
					"aci": a,
					"donus": _rng.randf_range(-18.0, 18.0),
					"tur": "diken",
					"renk": renk,
					"boy": kk * _rng.randf_range(0.015, 0.026),
				})
			for i in _adet(7, olcek):
				var a: float = aci + _rng.randf_range(-1.1, 1.1)
				kivilcimlar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.55, 1.1),
					"yas": 0.0,
					"omur": _rng.randf_range(0.16, 0.28),
					"renk": renk,
					"kalinlik": 1.0,
				})
		"alev":
			for i in _adet(9, olcek):
				var a: float = aci + _rng.randf_range(-1.15, 1.15)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.30, 0.85) + Vector2(0.0, -kk * 0.14),
					"yas": 0.0,
					"omur": _rng.randf_range(0.26, 0.44),
					"aci": a,
					"donus": _rng.randf_range(-6.0, 6.0),
					"tur": "kor",
					"renk": "yazi" if i % 3 == 0 else renk,
					"boy": kk * _rng.randf_range(0.010, 0.019),
				})
		"kristal":
			for i in _adet(6, olcek):
				var a: float = aci + _rng.randf_range(-1.0, 1.0)
				parcalar.append({
					"konum": nokta + dis * kk * _rng.randf_range(0.0, 0.03),
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.30, 0.72),
					"yas": 0.0,
					"omur": _rng.randf_range(0.28, 0.42),
					"aci": _rng.randf_range(0.0, TAU),
					"donus": _rng.randf_range(-15.0, 15.0),
					"tur": "elmas",
					"renk": renk,
					"boy": kk * _rng.randf_range(0.014, 0.024),
				})
			for i in _adet(5, olcek):
				var a: float = aci + _rng.randf_range(-1.2, 1.2)
				kivilcimlar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.55, 1.05),
					"yas": 0.0,
					"omur": _rng.randf_range(0.16, 0.26),
					"renk": "yazi",
					"kalinlik": 0.9,
				})
		"reaktor":
			for k in 2:
				var sapma: float = -0.65 if k == 0 else 0.65
				arklar.append({
					"konum": nokta,
					"aci": aci + sapma + _rng.randf_range(-0.2, 0.2),
					"uzunluk": kk * _rng.randf_range(0.07, 0.11),
					"yas": 0.0,
					"omur": 0.20,
					"renk": renk,
					"tohum": _rng.randf_range(0.0, 20.0),
				})
			for i in _adet(4, olcek):
				var a: float = aci + _rng.randf_range(-0.9, 0.9)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.30, 0.65),
					"yas": 0.0,
					"omur": 0.32,
					"aci": a,
					"donus": _rng.randf_range(-14.0, 14.0),
					"tur": "cubuk",
					"renk": renk,
					"boy": kk * 0.019,
				})
		"nova":
			for i in _adet(7, olcek):
				var a: float = aci + _rng.randf_range(-1.25, 1.25)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.28, 0.78),
					"yas": 0.0,
					"omur": _rng.randf_range(0.26, 0.42),
					"aci": _rng.randf_range(0.0, PI),
					"donus": _rng.randf_range(-9.0, 9.0),
					"tur": "yildiz",
					"renk": "yazi" if i % 3 == 0 else renk,
					"boy": kk * _rng.randf_range(0.014, 0.025),
				})
		"hilal":
			for sgn: float in [-1.0, 1.0]:
				var a: float = aci + sgn * _rng.randf_range(0.35, 0.85)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.28, 0.54),
					"yas": 0.0,
					"omur": 0.38,
					"aci": aci + sgn * 0.6,
					"donus": sgn * _rng.randf_range(8.0, 13.0),
					"tur": "hilal",
					"renk": renk,
					"boy": kk * 0.022,
				})
			for i in _adet(6, olcek):
				var a: float = aci + _rng.randf_range(-1.15, 1.15)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.45, 0.95),
					"yas": 0.0,
					"omur": _rng.randf_range(0.20, 0.34),
					"aci": 0.0,
					"donus": 4.0,
					"tur": "yildiz",
					"renk": "mavi_ok_cekirdek",
					"boy": kk * _rng.randf_range(0.009, 0.015),
				})
		_:
			# Klasik ok (varsayılan + bilinmeyen adlar): mevcut 3 parça + adet kıvılcım.
			_kivilcim_sac(nokta, aci, adet, kk, renk)
			var yerler := [0.0, Ok.UZUNLUK_ORANI * 0.4, Ok.UZUNLUK_ORANI * 0.8]
			for i in PARCA_SAYISI:
				parcalar.append({
					"konum": nokta + dis * kk * yerler[i],
					"hiz": Vector2.from_angle(aci + _rng.randf_range(-PARCA_YAYILMA, PARCA_YAYILMA))
						* kk * _rng.randf_range(PARCA_HIZ[0], PARCA_HIZ[1]),
					"yas": 0.0,
					"omur": PARCA_OMUR,
					"aci": aci + PI,
					"donus": _rng.randf_range(-PARCA_DONUS, PARCA_DONUS),
					"tur": "bas" if i == 0 else "govde",
					"renk": renk,
				})


func _kalkan_darbesi(nokta: Vector2, aci: float, kk: float, kalkan_skin: String, olcek: float) -> void:
	match kalkan_skin:
		"alev":
			for i in _adet(5, olcek):
				var a: float = aci + _rng.randf_range(-1.35, 1.35)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.22, 0.58) + Vector2(0.0, -kk * 0.10),
					"yas": 0.0,
					"omur": _rng.randf_range(0.22, 0.36),
					"aci": a,
					"donus": 0.0,
					"tur": "kor",
					"renk": "siradaki_ok_3" if i % 2 == 0 else "siradaki_ok_2",
					"boy": kk * _rng.randf_range(0.008, 0.014),
				})
		"kristal":
			parcalar.append({
				"konum": nokta,
				"hiz": Vector2.ZERO,
				"yas": 0.0,
				"omur": 0.20,
				"aci": aci,
				"donus": 3.0,
				"tur": "yildiz",
				"renk": "mavi_ok_cekirdek",
				"boy": kk * 0.030,
			})
			for sgn: float in [-1.0, 1.0]:
				var a: float = aci + sgn * _rng.randf_range(0.75, 1.25)
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.26, 0.50),
					"yas": 0.0,
					"omur": 0.28,
					"aci": a,
					"donus": sgn * 11.0,
					"tur": "elmas",
					"renk": "su_ok",
					"boy": kk * 0.012,
				})
		"reaktor":
			for sgn: float in [-1.0, 1.0]:
				arklar.append({
					"konum": nokta,
					"aci": aci + sgn * 1.15,
					"uzunluk": kk * 0.068,
					"yas": 0.0,
					"omur": 0.18,
					"renk": "kalkan",
					"tohum": _rng.randf_range(0.0, 20.0),
				})
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.22,
				"bas_r": kk * 0.010,
				"son_r": kk * 0.055,
				"bas_aci": 0.0,
				"son_aci": TAU,
				"renk": "kalkan",
				"hale_renk": "mavi_ok",
				"kalinlik": 0.005,
			})
		"nova":
			parcalar.append({
				"konum": nokta,
				"hiz": Vector2.ZERO,
				"yas": 0.0,
				"omur": 0.24,
				"aci": 0.0,
				"donus": 4.5,
				"tur": "yildiz",
				"renk": "siradaki_ok_2",
				"boy": kk * 0.040,
			})
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.25,
				"bas_r": kk * 0.012,
				"son_r": kk * 0.064,
				"bas_aci": 0.0,
				"son_aci": TAU,
				"renk": "siradaki_ok_2",
				"hale_renk": "siradaki_ok_2",
				"kalinlik": 0.005,
			})
		"hilal":
			for sgn: float in [-1.0, 1.0]:
				var a: float = aci + sgn * 1.15
				parcalar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * 0.42,
					"yas": 0.0,
					"omur": 0.28,
					"aci": a,
					"donus": sgn * 6.0,
					"tur": "yildiz",
					"renk": "mavi_ok_parilti",
					"boy": kk * 0.015,
				})
		_:
			# Klasik cam: temiz ince neon darbe yayı.
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.18,
				"bas_r": kk * 0.008,
				"son_r": kk * 0.042,
				"bas_aci": aci - 0.9,
				"son_aci": aci + 0.9,
				"renk": "kalkan",
				"hale_renk": "kalkan",
				"kalinlik": 0.0045,
			})


func _zit_tepkisi(nokta: Vector2, aci: float, kk: float, tepki: String, olcek: float) -> void:
	match tepki:
		"buhar":
			# Su × Alev: büyüyüp süzülen beyaz buhar bulutçukları.
			for i in _adet(6, olcek):
				var a: float = aci + _rng.randf_range(-1.05, 1.05)
				var sp: float = kk * _rng.randf_range(0.14, 0.38)
				bulutlar.append({
					"konum": nokta + Vector2(_rng.randf_range(-kk * 0.01, kk * 0.01), _rng.randf_range(-kk * 0.01, kk * 0.01)),
					"hiz": Vector2.from_angle(a) * sp + Vector2(0.0, -kk * 0.16),
					"yas": 0.0,
					"omur": _rng.randf_range(0.38, 0.56),
					"bas_r": kk * _rng.randf_range(0.014, 0.022),
					"son_r": kk * _rng.randf_range(0.045, 0.072),
					"renk": "mavi_ok_cekirdek",
					"kenar_renk": "",
					"alfa": 0.42,
					"koyu": false,
				})
		"catlak":
			# Sonik × Kristal: ışınsal buz çatlak çizgileri + ekstra şok halkası.
			for i in 5:
				var a: float = aci + (-1.2 + float(i) * 0.6) + _rng.randf_range(-0.12, 0.12)
				arklar.append({
					"konum": nokta,
					"aci": a,
					"uzunluk": kk * _rng.randf_range(0.075, 0.12),
					"yas": 0.0,
					"omur": 0.30,
					"renk": "mavi_ok_cekirdek",
					"tohum": float(i) * 3.1 + 1.0,
				})
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.32,
				"bas_r": kk * 0.015,
				"son_r": kk * 0.105,
				"bas_aci": 0.0,
				"son_aci": TAU,
				"renk": "su_ok",
				"hale_renk": "mavi_ok",
				"kalinlik": 0.006,
			})
		"kisadevre":
			# Glitch × Reaktör: çapraz kısa devre arkları + kaymış tarama çizgileri.
			for i in 4:
				arklar.append({
					"konum": nokta,
					"aci": aci + _rng.randf_range(-1.3, 1.3),
					"uzunluk": kk * _rng.randf_range(0.09, 0.14),
					"yas": 0.0,
					"omur": 0.24,
					"renk": "mavi_ok_parilti" if i % 2 == 0 else "mavi_ok",
					"tohum": _rng.randf_range(0.0, 20.0),
				})
			for i in 4:
				parcalar.append({
					"konum": nokta + Vector2(_rng.randf_range(-kk * 0.035, kk * 0.035), _rng.randf_range(-kk * 0.032, kk * 0.032)),
					"hiz": Vector2(_rng.randf_range(-kk * 0.04, kk * 0.04), 0.0),
					"yas": 0.0,
					"omur": 0.22,
					"aci": 0.0,
					"donus": 0.0,
					"tur": "tarama",
					"renk": "yazi" if i % 2 == 0 else "mavi_ok_parilti",
					"en": kk * _rng.randf_range(0.06, 0.12),
					"boy_y": kk * 0.006,
				})
		"supernova":
			# Karadelik × Nova: karanlık çekim diski + altın-mor süpernova şoku.
			tutulmalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.36,
				"azami_r": kk * 0.072,
				"kenar_renk": "siradaki_ok_2",
				"hale_renk": "mavi_ok_parilti",
			})
			halkalar.append({
				"konum": nokta,
				"yas": -0.05,
				"omur": 0.30,
				"bas_r": kk * 0.015,
				"son_r": kk * 0.12,
				"bas_aci": 0.0,
				"son_aci": TAU,
				"renk": "siradaki_ok_2",
				"hale_renk": "mavi_ok_parilti",
				"kalinlik": 0.008,
			})
		"tutulma":
			# Güneş × Hilal: mini güneş tutulması (karanlık ay diski + altın korona).
			tutulmalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.42,
				"azami_r": kk * 0.064,
				"kenar_renk": "siradaki_ok_2",
				"hale_renk": "siradaki_ok_3",
			})
		"sektirme":
			# Diken × Klasik: kalkan yüzeyinden iki yana açılan yoğun sektirme kıvılcımları.
			halkalar.append({
				"konum": nokta,
				"yas": 0.0,
				"omur": 0.26,
				"bas_r": kk * 0.012,
				"son_r": kk * 0.09,
				"bas_aci": aci - 1.35,
				"son_aci": aci + 1.35,
				"renk": "yazi",
				"hale_renk": "kalkan",
				"kalinlik": 0.007,
			})
			for i in _adet(12, olcek):
				var sgn: float = 1.0 if i % 2 == 0 else -1.0
				var a: float = aci + sgn * _rng.randf_range(0.65, 1.45)
				kivilcimlar.append({
					"konum": nokta,
					"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(0.65, 1.35),
					"yas": 0.0,
					"omur": _rng.randf_range(0.20, 0.34),
					"renk": "yazi" if i % 3 == 0 else "su_ok",
					"kalinlik": 1.25,
				})


# Mavi ok kalple toplandığında merkezden dışa açılan büyülü halka ve kıvılcımlar.
func mavi_topla(merkez: Vector2, kisa_kenar: float) -> void:
	_kisa_kenar = kisa_kenar
	halkalar.append({
		"konum": merkez,
		"yas": 0.0,
		"omur": 0.48,
		"bas_r": kisa_kenar * 0.04,
		"son_r": kisa_kenar * 0.22,
		"bas_aci": 0.0,
		"son_aci": TAU,
		"renk": "mavi_ok",
		"hale_renk": "mavi_ok_parilti",
		"kalinlik": 0.011,
	})
	var renkler: Array[String] = ["mavi_ok", "mavi_ok_parilti", "mavi_ok_cekirdek"]
	for i in 14:
		var a: float = TAU * float(i) / 14.0 + _rng.randf_range(-0.18, 0.18)
		kivilcimlar.append({
			"konum": merkez,
			"hiz": Vector2.from_angle(a) * kisa_kenar * _rng.randf_range(0.45, 1.05),
			"yas": 0.0,
			"omur": _rng.randf_range(0.28, 0.48),
			"renk": renkler[i % renkler.size()],
			"kalinlik": 1.0,
		})
	queue_redraw()


# Kıl payı (PLAN.md §47, tatmin paketi §6): büyük halka, 28 kıvılcım, ekran kenarı vinyeti ve
# çekirdek üstünde küçük "Kıl payı!" yazısı.
func kil_payi(merkez: Vector2, kisa_kenar: float, ekran_boyutu: Vector2 = Vector2.ZERO) -> void:
	_kisa_kenar = kisa_kenar
	halkalar.append({
		"konum": merkez,
		"yas": 0.0,
		"omur": KIL_HALKA_OMUR,
		"bas_r": kisa_kenar * 0.05,
		"son_r": kisa_kenar * KIL_HALKA_SON_ORAN,
		"bas_aci": 0.0,
		"son_aci": TAU,
		"renk": "vurgu",
		"hale_renk": "kalkan",
		"kalinlik": 0.016,
	})
	var renkler: Array[String] = ["vurgu", "yazi", "kalkan"]
	for i in KIL_KIVILCIM_SAYISI:
		var a: float = TAU * float(i) / float(KIL_KIVILCIM_SAYISI) + _rng.randf_range(-0.15, 0.15)
		kivilcimlar.append({
			"konum": merkez,
			"hiz": Vector2.from_angle(a) * kisa_kenar * _rng.randf_range(0.55, 1.25),
			"yas": 0.0,
			"omur": _rng.randf_range(0.28, 0.50),
			"renk": renkler[i % renkler.size()],
			"kalinlik": 1.0,
		})
	_vinyet_kalan = KIL_VINYET_OMUR
	if ekran_boyutu.x > 0.0 and ekran_boyutu.y > 0.0:
		_vinyet_boyut = ekran_boyutu
	elif is_inside_tree():
		_vinyet_boyut = get_viewport_rect().size
	else:
		_vinyet_boyut = Vector2(kisa_kenar, kisa_kenar)
	_merkez_yazi_kalan = KIL_YAZI_OMUR
	_merkez_yazi_konum = merkez + Vector2(0.0, -kisa_kenar * (Arena.KALKAN_ORANI + 0.06))
	queue_redraw()


func _bos_mu() -> bool:
	return (kivilcimlar.is_empty() and parcalar.is_empty() and halkalar.is_empty()
		and bulutlar.is_empty() and arklar.is_empty() and tutulmalar.is_empty() and yapisanlar.is_empty()
		and _vinyet_kalan <= 0.0 and _merkez_yazi_kalan <= 0.0)


func temizle() -> void:
	if _bos_mu():
		return
	kivilcimlar.clear()
	parcalar.clear()
	halkalar.clear()
	bulutlar.clear()
	arklar.clear()
	tutulmalar.clear()
	yapisanlar.clear()
	_vinyet_kalan = 0.0
	_merkez_yazi_kalan = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if not _bos_mu():
		ilerle(delta)


func ilerle(delta: float) -> void:
	_zaman += delta
	var yavaslama: float = exp(-SURTUNME * delta)
	var bulut_yavaslama: float = exp(-BULUT_SURTUNME * delta)
	for liste: Array[Dictionary] in [kivilcimlar, parcalar]:
		for i in range(liste.size() - 1, -1, -1):
			var k: Dictionary = liste[i]
			k["yas"] = float(k["yas"]) + delta
			if float(k["yas"]) >= float(k["omur"]):
				liste.remove_at(i)
				continue
			k["konum"] = Vector2(k["konum"]) + Vector2(k["hiz"]) * delta
			k["hiz"] = Vector2(k["hiz"]) * yavaslama
			if k.has("aci") and k.has("donus"):
				k["aci"] = float(k["aci"]) + float(k["donus"]) * delta
	for i in range(bulutlar.size() - 1, -1, -1):
		var b: Dictionary = bulutlar[i]
		b["yas"] = float(b["yas"]) + delta
		if float(b["yas"]) >= float(b["omur"]):
			bulutlar.remove_at(i)
			continue
		b["konum"] = Vector2(b["konum"]) + Vector2(b["hiz"]) * delta
		b["hiz"] = Vector2(b["hiz"]) * bulut_yavaslama
	for liste: Array[Dictionary] in [halkalar, arklar, tutulmalar, yapisanlar]:
		for i in range(liste.size() - 1, -1, -1):
			var oge: Dictionary = liste[i]
			oge["yas"] = float(oge["yas"]) + delta
			if float(oge["yas"]) >= float(oge["omur"]):
				liste.remove_at(i)
	if _vinyet_kalan > 0.0:
		_vinyet_kalan = maxf(_vinyet_kalan - delta, 0.0)
	if _merkez_yazi_kalan > 0.0:
		_merkez_yazi_kalan = maxf(_merkez_yazi_kalan - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	var isima: float = Tema.efekt("isima")
	var kk: float = _kisa_kenar
	_vinyet_ciz(kk)
	_bulutlari_ciz(kk, isima)
	_tutulmalari_ciz(kk, isima)
	_halkalari_ciz(kk, isima)
	_arklari_ciz(kk, isima)
	_kivilcimlari_ciz(kk, isima)
	_parcalari_ciz(kk)
	_yapisanlari_ciz(kk, isima)
	_merkez_yazi_ciz(kk, isima)


func _vinyet_ciz(kk: float) -> void:
	if _vinyet_kalan <= 0.0 or _vinyet_boyut.x <= 0.0 or _vinyet_boyut.y <= 0.0:
		return
	var kalan: float = clampf(_vinyet_kalan / KIL_VINYET_OMUR, 0.0, 1.0)
	var kal: float = maxf(kk * KIL_VINYET_KALINLIK, 2.0)
	var w: float = _vinyet_boyut.x
	var h: float = _vinyet_boyut.y
	var c: Color = Tema.renk("vurgu")
	c.a = 0.48 * kalan * kalan * (1.0 if Tema.parlama else 0.5)
	# 4 kenar şeridi çakışmadan çizilir: köşelerde parlak çift alfa oluşmaz.
	draw_rect(Rect2(0.0, 0.0, w, kal), c)
	draw_rect(Rect2(0.0, h - kal, w, kal), c)
	draw_rect(Rect2(0.0, kal, kal, maxf(h - 2.0 * kal, 0.0)), c)
	draw_rect(Rect2(w - kal, kal, kal, maxf(h - 2.0 * kal, 0.0)), c)


func _merkez_yazi_ciz(kk: float, isima: float) -> void:
	if _merkez_yazi_kalan <= 0.0:
		return
	var p: float = 1.0 - clampf(_merkez_yazi_kalan / KIL_YAZI_OMUR, 0.0, 1.0)
	var a: float = clampf(1.0 - p * p, 0.0, 1.0)
	var boy: int = maxi(roundi(kk * KIL_YAZI_BOY_ORANI), 12)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var metin: String = tr("KIL_PAYI")
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var yukseklik: float = font.get_ascent(boy) - font.get_descent(boy)
	var merkez: Vector2 = _merkez_yazi_konum + Vector2(0.0, -kk * 0.03 * p)
	var renk: Color = Tema.renk("vurgu")
	renk.a = a
	var golge: Color = Tema.renk("arka_plan")
	golge.a = a * 0.85
	if isima > 0.0:
		Isima.parilti(self, merkez, maxf(olcu.x, yukseklik) * 0.7, Color(renk.r, renk.g, renk.b, 0.35 * isima * a))
	var konum := Vector2(merkez.x - olcu.x * 0.5, merkez.y + yukseklik * 0.5)
	draw_string_outline(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, maxi(roundi(boy * 0.18), 2), golge)
	draw_string(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)


func _bulutlari_ciz(kk: float, isima: float) -> void:
	for b in bulutlar:
		var p: float = clampf(float(b["yas"]) / float(b["omur"]), 0.0, 1.0)
		var e: float = 1.0 - (1.0 - p) * (1.0 - p)
		var kalan: float = 1.0 - p
		var r: float = maxf(lerpf(float(b["bas_r"]), float(b["son_r"]), e), 1.0)
		var c: Color = Color(0.02, 0.02, 0.06, float(b["alfa"]) * kalan) if bool(b.get("koyu", false)) else Tema.renk(String(b["renk"]))
		if not bool(b.get("koyu", false)):
			c.a = float(b["alfa"]) * kalan
		if isima > 0.0 and not bool(b.get("koyu", false)):
			var h := c
			h.a *= 0.45 * isima
			Isima.parilti(self, Vector2(b["konum"]), r * 1.45, h)
		draw_circle(Vector2(b["konum"]), r, c)
		var kenar_anahtar: String = String(b.get("kenar_renk", ""))
		if kenar_anahtar != "":
			var kc: Color = Tema.renk(kenar_anahtar)
			kc.a = kalan
			draw_arc(Vector2(b["konum"]), r, 0.0, TAU, 24, kc, maxf(kk * 0.0035, 1.3), true)


func _tutulmalari_ciz(kk: float, isima: float) -> void:
	for t in tutulmalar:
		var p: float = clampf(float(t["yas"]) / float(t["omur"]), 0.0, 1.0)
		var kalan: float = 1.0 - p
		var r: float = float(t["azami_r"]) * sin(minf(1.0, p * 2.2) * PI * 0.5)
		if r <= 1.0:
			continue
		var konum: Vector2 = Vector2(t["konum"])
		var kalinlik: float = maxf(kk * 0.008 * kalan, 1.4)
		if isima > 0.0:
			var hale: Color = Tema.renk(String(t["hale_renk"]))
			hale.a = 0.65 * isima * kalan
			Isima.yay(self, konum, r, 0.0, TAU, 36, hale, kalinlik * 4.2)
		var kenar: Color = Tema.renk(String(t["kenar_renk"]))
		kenar.a = kalan
		draw_arc(konum, r, 0.0, TAU, 36, kenar, kalinlik, true)
		draw_circle(konum, r * 0.82, Color(0.02, 0.02, 0.06, 0.92 * kalan))


func _halkalari_ciz(kk: float, isima: float) -> void:
	for h in halkalar:
		if float(h["yas"]) < 0.0:
			continue
		var p: float = clampf(float(h["yas"]) / float(h["omur"]), 0.0, 1.0)
		var e: float = 1.0 - (1.0 - p) * (1.0 - p)
		var kalan: float = 1.0 - p
		var r: float = maxf(lerpf(float(h["bas_r"]), float(h["son_r"]), e), 1.0)
		var bas_aci: float = float(h.get("bas_aci", 0.0))
		var son_aci: float = float(h.get("son_aci", TAU))
		var kal_orani: float = float(h.get("kalinlik", 0.011))
		var kalinlik: float = maxf(kk * kal_orani * kalan, 1.2)
		var nokta_sayisi: int = 40 if absf(son_aci - bas_aci) >= TAU - 0.1 else 20
		if isima > 0.0:
			var hale: Color = Tema.renk(String(h["hale_renk"]))
			hale.a = 0.5 * isima * kalan
			Isima.yay(self, Vector2(h["konum"]), r, bas_aci, son_aci, nokta_sayisi, hale, kalinlik * 4.2)
		var c: Color = Tema.renk(String(h["renk"]))
		c.a = kalan
		draw_arc(Vector2(h["konum"]), r, bas_aci, son_aci, nokta_sayisi, c, kalinlik, true)


func _arklari_ciz(kk: float, isima: float) -> void:
	for ar in arklar:
		var p: float = clampf(float(ar["yas"]) / float(ar["omur"]), 0.0, 1.0)
		var kalan: float = 1.0 - p
		var bas: Vector2 = Vector2(ar["konum"])
		var u_yon := Vector2.from_angle(float(ar["aci"]))
		var dik := Vector2(-u_yon.y, u_yon.x)
		var uz: float = float(ar["uzunluk"])
		var tohum: float = float(ar["tohum"])
		var pts := PackedVector2Array()
		var seg: int = 5
		pts.append(bas)
		for i in range(1, seg + 1):
			var u: float = float(i) / float(seg)
			var tit: float = 0.0 if i == seg else sin(tohum * 7.0 + float(i) * 3.9 + _zaman * 40.0) * kk * 0.012
			pts.append(bas + u_yon * (uz * u) + dik * tit)
		var c: Color = Tema.renk(String(ar["renk"]))
		var kalinlik: float = maxf(kk * 0.0045 * kalan, 1.2)
		if isima > 0.0:
			var h := c
			h.a = 0.55 * isima * kalan
			for i in pts.size() - 1:
				Isima.cizgi(self, pts[i], pts[i + 1], h, kalinlik * 3.8)
		c.a = kalan
		draw_polyline(pts, c, kalinlik, true)


func _kivilcimlari_ciz(kk: float, isima: float) -> void:
	for k in kivilcimlar:
		var kalan: float = 1.0 - float(k["yas"]) / float(k["omur"])
		var bas: Vector2 = Vector2(k["konum"])
		var son: Vector2 = bas - Vector2(k["hiz"]) * KIVILCIM_KUYRUK
		var renk: Color = Tema.renk(String(k["renk"]))
		var kal: float = float(k.get("kalinlik", 1.0))
		if isima > 0.0:
			var hale := renk
			hale.a = 0.6 * isima * kalan
			Isima.cizgi(self, bas, son, hale, kk * 0.022 * kal)
		renk.a = kalan
		draw_line(bas, son, renk, kk * 0.005 * kal, true)


func _parcalari_ciz(kk: float) -> void:
	var uc: float = kk * Ok.UC_ORANI
	for p in parcalar:
		var kalan: float = 1.0 - float(p["yas"]) / float(p["omur"])
		var renk: Color = Color(0.02, 0.02, 0.06, kalan) if bool(p.get("koyu", false)) else Tema.renk(String(p["renk"]))
		renk.a = kalan
		draw_set_transform(Vector2(p["konum"]), float(p["aci"]))
		var tur: String = String(p["tur"])
		var boy: float = float(p.get("boy", uc))
		match tur:
			"bas":
				draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(-uc * 1.4, -uc * 0.8), Vector2(-uc * 1.4, uc * 0.8)]), renk)
			"govde":
				var yari: float = kk * Ok.UZUNLUK_ORANI * 0.22
				draw_line(Vector2(-yari, 0.0), Vector2(yari, 0.0), renk, kk * Ok.KALINLIK_ORANI, true)
			"damla":
				var elips := PackedVector2Array()
				for i in 10:
					var a: float = TAU * float(i) / 10.0
					elips.append(Vector2(cos(a) * boy * 1.45, sin(a) * boy * 0.82))
				draw_colored_polygon(elips, renk)
				draw_circle(Vector2(boy * 0.3, -boy * 0.2), maxf(boy * 0.26, 1.0), Color(1.0, 1.0, 1.0, 0.72 * kalan))
			"piksel", "tarama":
				var en: float = float(p.get("en", boy))
				var by: float = float(p.get("boy_y", boy * 0.6))
				draw_rect(Rect2(Vector2(-en * 0.5, -by * 0.5), Vector2(en, by)), renk)
			"bosluk":
				draw_circle(Vector2.ZERO, maxf(boy * kalan, 1.2), renk)
			"diken":
				draw_colored_polygon(PackedVector2Array([
					Vector2(boy, 0.0), Vector2(-boy * 0.8, -boy * 0.36),
					Vector2(-boy * 0.38, 0.0), Vector2(-boy * 0.8, boy * 0.36),
				]), renk)
			"kor":
				var r_k: float = maxf(boy * (0.35 + 0.65 * kalan), 1.2)
				draw_colored_polygon(PackedVector2Array([
					Vector2(r_k * 1.35, 0.0), Vector2(0.0, -r_k * 0.68),
					Vector2(-r_k * 1.1, 0.0), Vector2(0.0, r_k * 0.68),
				]), renk)
			"elmas":
				var elmas := PackedVector2Array([
					Vector2(boy, 0.0), Vector2(0.0, -boy * 0.58),
					Vector2(-boy, 0.0), Vector2(0.0, boy * 0.58),
				])
				draw_colored_polygon(elmas, renk)
				var kenar := elmas.duplicate()
				kenar.append(elmas[0])
				draw_polyline(kenar, Color(1.0, 1.0, 1.0, 0.72 * kalan), maxf(kk * 0.0022, 1.1), true)
			"cubuk":
				draw_line(Vector2(-boy, 0.0), Vector2(boy, 0.0), renk, maxf(kk * 0.006, 2.0), true)
				draw_line(Vector2(-boy * 0.7, 0.0), Vector2(boy * 0.7, 0.0), Color(1.0, 1.0, 1.0, 0.75 * kalan), maxf(kk * 0.0024, 1.1), true)
			"yildiz":
				_yildiz_ciz(boy * (0.4 + 0.6 * kalan), renk)
			"hilal":
				draw_arc(Vector2.ZERO, boy, -0.9, 0.9, 12, renk, maxf(kk * 0.0055, 2.0), true)
			_:
				draw_circle(Vector2.ZERO, maxf(boy * 0.5, 1.5), renk)
	draw_set_transform(Vector2.ZERO, 0.0)


func _yapisanlari_ciz(kk: float, isima: float) -> void:
	for y in yapisanlar:
		var t: float = float(y["yas"])
		var oran: float = t / float(y["omur"])
		var alfa: float = 1.0 if oran < YAPISAN_DURMA else 1.0 - (oran - YAPISAN_DURMA) / (1.0 - YAPISAN_DURMA)
		var konum: Vector2 = Vector2(y["konum"])
		var aci: float = float(y["aci"])
		if y.has("rel") and kalkan != null and kalkan.get("arena") != null:
			aci = float(y["rel"]) + float(kalkan.gorunen_aci)
			konum = kalkan.arena.merkez + Vector2.from_angle(aci) * float(y["yaricap"])
		var dis := Vector2.from_angle(aci)
		var yan := dis.orthogonal()
		var tohum: float = float(y.get("tohum", 0.0))
		# Saplanma: hızla içeri gömülür, yaylanıp biraz geri çıkar; sonra yana titreyip sakinleşir.
		var gomulme: float = (t / 0.045) if t < 0.045 else (0.62 + 0.38 * exp(-(t - 0.045) * 14.0) * cos((t - 0.045) * 55.0))
		var sarsinti: float = sin(t * 62.0 + tohum) * exp(-t * 12.0)
		konum += -dis * kk * SAPLANMA_DERINLIK * clampf(gomulme, 0.0, 1.2) + yan * kk * 0.0045 * sarsinti
		var egim: float = SAPLANMA_SARSINTI_ACI * sarsinti
		var parlama: float = clampf(1.0 - t / SAPLANMA_PARLAMA, 0.0, 1.0)
		var renk: Color = Tema.renk(String(y["renk"])).lerp(Color.WHITE, parlama * 0.85)
		renk.a *= alfa
		# Çarpış anı: kalkanda şok halkası ve dışa fırlayan kıvılcım çizgileri.
		if parlama > 0.0:
			var halka_r: float = kk * (0.012 + 0.05 * (1.0 - parlama))
			var halka_renk := Color(1.0, 1.0, 1.0, 0.85 * parlama)
			draw_set_transform(Vector2.ZERO, 0.0)
			draw_arc(konum, halka_r, 0.0, TAU, 28, halka_renk, maxf(kk * 0.004 * parlama, 1.0), true)
			for i in 7:
				var sapma: float = (float(i) / 6.0 - 0.5) * 2.0 * 1.15
				var yon: Vector2 = Vector2.from_angle(aci + sapma)
				var bas: float = halka_r * 0.7
				var son: float = halka_r * (1.2 + 1.6 * (1.0 - parlama))
				draw_line(konum + yon * bas, konum + yon * son, Color(renk, 0.9 * parlama), maxf(kk * 0.0032, 1.0), true)
		draw_set_transform(konum, aci + PI + egim)
		OkCizim.ciz(self, "mizrak", kk * Ok.UZUNLUK_ORANI, kk * Ok.KALINLIK_ORANI, kk * Ok.UC_ORANI,
			renk, isima * alfa * (1.0 + parlama), _zaman)
	draw_set_transform(Vector2.ZERO, 0.0)


func _yildiz_ciz(r: float, renk: Color) -> void:
	if r <= 0.8:
		return
	var ic: float = r * 0.28
	var pts := PackedVector2Array([
		Vector2(r, 0.0), Vector2(ic, ic), Vector2(0.0, r), Vector2(-ic, ic),
		Vector2(-r, 0.0), Vector2(-ic, -ic), Vector2(0.0, -r), Vector2(ic, -ic),
	])
	draw_colored_polygon(pts, renk)

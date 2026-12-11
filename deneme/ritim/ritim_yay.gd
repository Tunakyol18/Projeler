class_name RitimYay
extends Node2D

# Ritim denemesi: osu!'daki küçülen halka gibi, sıradaki okun tarafında kalkana doğru kapanan bir yay.
# Yay kalkan çizgisine değdiği an = kalkanı o yöne çevirme anı (okun kalkana değdiği an).
# Göz dört tarafı değil merkezi izler: yalnız sıradaki iki hamle gösterilir.
# Oksuz mod (kullanıcı 2026-12-11): oklar refleksi yanlış ana çektiği için ritim modunda ok yok;
# oyunu yaylar oynatır. Yay kalkana değerken kalkan o yöne dönerse Mükemmel/İyi; erken dönüp
# bekleyen Erken; varışta o yöne bakmayan Iska.
#
# Uzun nota (A: düz tutma): `bitis` alanı dolu olan hamlede baş yargılandıktan sonra yay
# tutma durumuna geçer; oyuncu kalkanı o yönde *basılı tutar*. `bitis`e kadar tutulursa
# TUTTU, erken bırakır/başka yöne dönerse KOPTU. Yayın arkasında tutma süresini gösteren
# dolu bir kuyruk bandı çizilir.

const YAY_SURESI := 0.8          # Tempo bilinmezse yay bu kadar önce belirir (sn).
const YAY_VURUS := 2.0           # Yay tam bu kadar vuruş önce belirir: "bir, iki, çevir" (kullanıcı 2026-12-11).
const GOSTERILEN := 3            # Aynı anda gösterilen yay sayısı (sıradaki + sonrakiler, soluklaşarak).
const PARILTI_SURESI := 0.18     # İsabette kalkan çizgisindeki parlamanın süresi (sn).
const PARILTI_KALINLIK_ORANI := 0.022
const YAY_DIS_ORANI := 3.2       # Yayın başladığı yarıçap / kalkan yarıçapı.
const YAY_ACISI := deg_to_rad(70.0)
const YAY_KALINLIK_ORANI := 0.014   # Kısa kenar oranı.
const HEDEF_KALINLIK_ORANI := 0.005 # Kalkan çizgisindeki ince hedef yay.
const IKINCI_SEFFAFLIK := 0.35
const MUKEMMEL_PENCERE := 0.07   # ± sn
const IYI_PENCERE := 0.14        # ± sn
const YAZI_SURESI := 0.45        # Yargı yazısının ekranda kalma süresi (sn).
const YAZI_BOYU_ORANI := 0.045
const YAZI_YUKSEKLIK_ORANI := 0.22  # Yazının merkezden yukarı uzaklığı (kısa kenar oranı).
const KUYRUK_ALFA := 0.45        # Uzun notanın kuyruk bandı saydamlığı.
const KUYRUK_DILIMI := 20        # Kuyruk bandının yay üzerindeki nokta sayısı.
const TUTMA_PARILTI_KALINLIK_ORANI := 0.03  # Tutulurken kalkan çizgisindeki sürekli parlama.
const TUTMA_PARILTI_ALFA := 0.85

const YAZI_POP_SURESI := 0.12   # Mükemmel/Tuttu yazısının büyüyüp oturma süresi (sn).
const YAZI_POP_OLCEK := 1.5

signal yargi_verildi(sonuc: String, yon: int)  # Geri bildirim (efekt, ses, kombo) için.

const MUKEMMEL := "MÜKEMMEL"
const IYI := "İYİ"
const ERKEN := "ERKEN"
const GEC := "GEÇ"
const ISKA := "ISKA"
const TUTTU := "TUTTU"
const KOPTU := "KOPTU"

var sayilar := {MUKEMMEL: 0, IYI: 0, ERKEN: 0, GEC: 0, ISKA: 0, TUTTU: 0, KOPTU: 0}

var yaklasma := YAY_SURESI          # Bu şarkıda yayın kapanma süresi (sn): YAY_VURUS vuruş.
var _oyun: Node
var _saat: Callable
var _basili_getir := Callable()     # (yon) -> bool: o yönde girdi basılı mı (klavye/dokunma/fare).
var _oklar: Array[Dictionary] = []   # Yalnız "ok" olayları, varışa göre sıralı.
var _yargi_sira := 0                 # Henüz yargılanmamış ilk yay.
var _tutulan := -1                   # Tutulan uzun notanın indeksi (-1: tutma yok).
var _son_yon := -1
var _parilti_yon := -1
var _parilti_zamani := -100.0
var _yazi := ""
var _yazi_zamani := -100.0


func kur(oyun: Node, harita: Array[Dictionary], saat: Callable, bpm := 0.0,
		basili_getir := Callable()) -> void:
	yaklasma = YAY_VURUS * 60.0 / bpm if bpm > 0.0 else YAY_SURESI
	_oyun = oyun
	_saat = saat
	_basili_getir = basili_getir
	_oklar.clear()
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			_oklar.append(olay)
	z_index = 100


# Varışa kalan süreye göre yay yarıçapı: YAY_SURESI önce en dışta, varışta kalkanda.
static func yay_yaricapi(kalan: float, ic: float, dis: float, sure := YAY_SURESI) -> float:
	return lerpf(ic, dis, clampf(kalan / maxf(sure, 0.001), 0.0, 1.0))


# fark = dönüş anı − varış anı (eksi: erken).
static func yargi(fark: float) -> String:
	if absf(fark) <= MUKEMMEL_PENCERE:
		return MUKEMMEL
	if absf(fark) <= IYI_PENCERE:
		return IYI
	return ERKEN if fark < 0.0 else GEC


# Kalkan `yon`e döndü: sıradaki yay o yöndeyse ve pencere içindeyse hemen yargıla.
func donus(yon: int, simdi: float) -> void:
	if _tutulan >= 0:
		return  # Tutma sürerken yeni hamle yargılanmaz (sıradaki yay ancak tutma bitince gelir).
	if _yargi_sira >= _oklar.size():
		return
	var ok: Dictionary = _oklar[_yargi_sira]
	if int(ok["yon"]) != yon:
		return
	var fark := simdi - float(ok["zaman"])
	if absf(fark) <= IYI_PENCERE:
		_yargila(yargi(fark), simdi, yon)


# Penceresi kapanan yayları yargıla: o yöne bakıyorsa erken dönmüş demektir, bakmıyorsa ıska.
func ilerle(simdi: float, bakilan_yon: int) -> void:
	if _tutulan >= 0:
		return  # Tutma sürerken sıradaki yaylar yargılanabilir hâle gelmez.
	while _yargi_sira < _oklar.size() and float(_oklar[_yargi_sira]["zaman"]) + IYI_PENCERE < simdi:
		var ok: Dictionary = _oklar[_yargi_sira]
		_yargila(ERKEN if bakilan_yon == int(ok["yon"]) else ISKA, simdi, int(ok["yon"]))


# Uzun notanın tutulması: her karede çağrılır. `simdi < bitis - IYI_PENCERE` iken yön
# yanlışsa ya da girdi basılı değilse KOPTU; `bitis - IYI_PENCERE`ye kadar tutulduysa TUTTU.
func tut(simdi: float, bakilan_yon: int, basili: bool) -> void:
	if _tutulan < 0:
		return
	var ok: Dictionary = _oklar[_tutulan]
	var bitis := float(ok.get("bitis", 0.0))
	var dogru := bakilan_yon == int(ok["yon"]) and basili
	if simdi < bitis - IYI_PENCERE:
		if dogru:
			return
		_yazi = KOPTU
		_yazi_zamani = simdi
		sayilar[KOPTU] += 1
	elif dogru:
		_yazi = TUTTU
		_yazi_zamani = simdi
		_parilti_yon = int(ok["yon"])
		_parilti_zamani = simdi
		sayilar[TUTTU] += 1
	else:
		_yazi = KOPTU
		_yazi_zamani = simdi
		sayilar[KOPTU] += 1
	yargi_verildi.emit(_yazi, int(ok["yon"]))
	_tutulan = -1
	_yargi_sira += 1


func _yargila(sonuc: String, simdi: float, yon: int) -> void:
	sayilar[sonuc] += 1
	_yazi = sonuc
	_yazi_zamani = simdi
	if sonuc == MUKEMMEL or sonuc == IYI or sonuc == ERKEN:
		_parilti_yon = yon
		_parilti_zamani = simdi
	yargi_verildi.emit(sonuc, yon)
	# Uzun nota: baş MÜKEMMEL/İYİ/ERKEN ise tutma durumuna geçilir, yargı henüz bitmez.
	if sonuc != ISKA and float(_oklar[_yargi_sira].get("bitis", 0.0)) > 0.0:
		_tutulan = _yargi_sira
		return
	_yargi_sira += 1


# Tutulan uzun notanın yönü (-1: tutma yok).
func tutulan_yon() -> int:
	return int(_oklar[_tutulan]["yon"]) if _tutulan >= 0 and _tutulan < _oklar.size() else -1


func _process(_delta: float) -> void:
	if _oyun == null or not _oyun.is_node_ready() or _oyun.arena == null:
		return
	var simdi: float = _saat.call()
	var yon: int = _oyun.kalkan.yon
	if yon != _son_yon:
		_son_yon = yon
		donus(yon, simdi)
	ilerle(simdi, yon)
	var basili := false
	if _basili_getir.is_valid():
		basili = bool(_basili_getir.call(yon))
	tut(simdi, yon, basili)
	queue_redraw()


func _draw() -> void:
	if _oyun == null or _oyun.arena == null:
		return
	var arena: Arena = _oyun.arena
	var simdi: float = _saat.call()
	var ic := arena.kalkan_yaricapi
	var dis := ic * YAY_DIS_ORANI
	var kalin := arena.kisa_kenar * YAY_KALINLIK_ORANI
	for k in GOSTERILEN:
		var i := _yargi_sira + k
		if i >= _oklar.size():
			break
		var ok: Dictionary = _oklar[i]
		var kalan := float(ok["zaman"]) - simdi
		if kalan > yaklasma:
			break
		var aci := Yon.aci(int(ok["yon"]))
		var renk := Tema.renk("siradaki_ok_1") if k == 0 else Tema.renk("kalkan")
		if k > 0:
			renk.a = IKINCI_SEFFAFLIK / float(k)
		# Uzun nota: yayın arkasında tutma süresini gösteren dolu kuyruk bandı (halka dilimi).
		# İç kenar yayın şimdiki yarıçapı, dış kenar tutmanın biteceği anın yarıçapı.
		var bitis := float(ok.get("bitis", 0.0))
		if bitis > 0.0:
			var ic_kenar := maxf(yay_yaricapi(kalan, ic, dis, yaklasma), ic)
			var dis_kenar := yay_yaricapi(bitis - simdi, ic, dis, yaklasma)
			if dis_kenar > ic_kenar + 1.0:
				var kuyruk := renk
				kuyruk.a = KUYRUK_ALFA if k == 0 else IKINCI_SEFFAFLIK / float(k)
				draw_colored_polygon(
					_halka_dilimi(arena.merkez, ic_kenar, dis_kenar, aci, YAY_ACISI), kuyruk)
		if k == 0:
			# Kalkan çizgisinde ince hedef: yay buraya değince çevir.
			var hedef := Tema.renk("siradaki_ok_1")
			hedef.a = 0.5
			draw_arc(arena.merkez, ic, aci - YAY_ACISI * 0.5, aci + YAY_ACISI * 0.5, 24, hedef,
				arena.kisa_kenar * HEDEF_KALINLIK_ORANI, true)
		draw_arc(arena.merkez, yay_yaricapi(kalan, ic, dis, yaklasma), aci - YAY_ACISI * 0.5, aci + YAY_ACISI * 0.5,
			24, renk, kalin, true)
	var parilti := simdi - _parilti_zamani
	if _parilti_yon >= 0 and parilti >= 0.0 and parilti < PARILTI_SURESI:
		var p_renk := Tema.renk("vurgu")
		p_renk.a = 1.0 - parilti / PARILTI_SURESI
		var p_aci := Yon.aci(_parilti_yon)
		draw_arc(arena.merkez, ic, p_aci - YAY_ACISI * 0.5, p_aci + YAY_ACISI * 0.5, 24, p_renk,
			arena.kisa_kenar * PARILTI_KALINLIK_ORANI, true)
	# Tutulurken kalkan çizgisinde sürekli parlama: oyuncu "tutuyorum" geribildirimini görsün.
	if _tutulan >= 0 and _tutulan < _oklar.size():
		var tut_aci := Yon.aci(int(_oklar[_tutulan]["yon"]))
		var tut_renk := Tema.renk("vurgu")
		tut_renk.a = TUTMA_PARILTI_ALFA
		draw_arc(arena.merkez, ic, tut_aci - YAY_ACISI * 0.5, tut_aci + YAY_ACISI * 0.5, 24, tut_renk,
			arena.kisa_kenar * TUTMA_PARILTI_KALINLIK_ORANI, true)
	var gecen := simdi - _yazi_zamani
	if _yazi != "" and gecen >= 0.0 and gecen < YAZI_SURESI:
		var yazi_rengi := Tema.renk("vurgu") if _yazi == MUKEMMEL or _yazi == TUTTU else Tema.renk("yazi")
		if _yazi == ERKEN or _yazi == GEC or _yazi == ISKA or _yazi == KOPTU:
			yazi_rengi = Tema.renk("kalp")
		yazi_rengi.a = 1.0 - gecen / YAZI_SURESI
		var pop := 1.0
		if (_yazi == MUKEMMEL or _yazi == TUTTU) and gecen < YAZI_POP_SURESI:
			pop = lerpf(YAZI_POP_OLCEK, 1.0, gecen / YAZI_POP_SURESI)
		var boy := int(arena.kisa_kenar * YAZI_BOYU_ORANI * pop)
		var font := ThemeDB.fallback_font
		var genislik := font.get_string_size(_yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		var konum := arena.merkez + Vector2(-genislik * 0.5, -arena.kisa_kenar * YAZI_YUKSEKLIK_ORANI)
		draw_string(font, konum, _yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, yazi_rengi)


# Merkez çevresinde `ic`..`dis` yarıçapları arasında, `aci` çevresinde `yay_acisi` kadar
# dolu halka dilimi (kuyruk bandı).
static func _halka_dilimi(
	merkez: Vector2, ic: float, dis: float, aci: float, yay_acisi: float
) -> PackedVector2Array:
	var noktalar := PackedVector2Array()
	var a0 := aci - yay_acisi * 0.5
	var a1 := aci + yay_acisi * 0.5
	for i in KUYRUK_DILIMI + 1:
		var a := lerpf(a0, a1, float(i) / float(KUYRUK_DILIMI))
		noktalar.append(merkez + Vector2(cos(a), sin(a)) * dis)
	for i in KUYRUK_DILIMI + 1:
		var a := lerpf(a1, a0, float(i) / float(KUYRUK_DILIMI))
		noktalar.append(merkez + Vector2(cos(a), sin(a)) * ic)
	return noktalar

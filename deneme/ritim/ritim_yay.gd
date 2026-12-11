class_name RitimYay
extends Node2D

# Ritim denemesi: osu!'daki küçülen halka gibi, sıradaki okun tarafında kalkana doğru kapanan bir yay.
# Yay kalkan çizgisine değdiği an = kalkanı o yöne çevirme anı (okun kalkana değdiği an).
# Göz dört tarafı değil merkezi izler: yalnız sıradaki iki hamle gösterilir.
# Dönüş zamanı da ölçülür: kalkanın o yöne döndüğü an okun varışıyla karşılaştırılır
# (Mükemmel / İyi / Erken / Geç). Ok her durumda bloklanır; yalnız geri bildirim değişir.

const YAY_SURESI := 0.8          # Yay bu kadar önce belirir (sn).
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

const MUKEMMEL := "MÜKEMMEL"
const IYI := "İYİ"
const ERKEN := "ERKEN"
const GEC := "GEÇ"

var sayilar := {MUKEMMEL: 0, IYI: 0, ERKEN: 0, GEC: 0}

var _oyun: Node
var _saat: Callable
var _oklar: Array[Dictionary] = []   # Yalnız "ok" olayları, varışa göre sıralı.
var _cizim_sira := 0                 # Varışı geçmemiş ilk ok.
var _yargi_sira := 0                 # Henüz yargılanmamış ilk ok.
var _donus := {}                     # yön → kalkanın o yöne en son döndüğü an (şarkı saati).
var _son_yon := -1
var _yazi := ""
var _yazi_zamani := -100.0


func kur(oyun: Node, harita: Array[Dictionary], saat: Callable) -> void:
	_oyun = oyun
	_saat = saat
	_oklar.clear()
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			_oklar.append(olay)
	z_index = 100


# Varışa kalan süreye göre yay yarıçapı: YAY_SURESI önce en dışta, varışta kalkanda.
static func yay_yaricapi(kalan: float, ic: float, dis: float) -> float:
	return lerpf(ic, dis, clampf(kalan / YAY_SURESI, 0.0, 1.0))


# fark = dönüş anı − varış anı (eksi: erken).
static func yargi(fark: float) -> String:
	if absf(fark) <= MUKEMMEL_PENCERE:
		return MUKEMMEL
	if absf(fark) <= IYI_PENCERE:
		return IYI
	return ERKEN if fark < 0.0 else GEC


func _process(_delta: float) -> void:
	if _oyun == null or not _oyun.is_node_ready() or _oyun.arena == null:
		return
	var simdi: float = _saat.call()
	var yon: int = _oyun.kalkan.yon
	if yon != _son_yon:
		_donus[yon] = simdi
		_son_yon = yon
	while _cizim_sira < _oklar.size() and float(_oklar[_cizim_sira]["zaman"]) < simdi:
		_cizim_sira += 1
	# Geç dönüş de sayılsın diye yargı, varıştan IYI_PENCERE sonra verilir.
	while _yargi_sira < _oklar.size() and float(_oklar[_yargi_sira]["zaman"]) + IYI_PENCERE < simdi:
		var ok: Dictionary = _oklar[_yargi_sira]
		var hedef := int(ok["yon"])
		var sonuc := ERKEN
		if _donus.has(hedef):
			sonuc = yargi(float(_donus[hedef]) - float(ok["zaman"]))
		sayilar[sonuc] += 1
		_yazi = sonuc
		_yazi_zamani = simdi
		_yargi_sira += 1
	queue_redraw()


func _draw() -> void:
	if _oyun == null or _oyun.arena == null:
		return
	var arena: Arena = _oyun.arena
	var simdi: float = _saat.call()
	var ic := arena.kalkan_yaricapi
	var dis := ic * YAY_DIS_ORANI
	var kalin := arena.kisa_kenar * YAY_KALINLIK_ORANI
	for k in 2:
		var i := _cizim_sira + k
		if i >= _oklar.size():
			break
		var ok: Dictionary = _oklar[i]
		var kalan := float(ok["zaman"]) - simdi
		if kalan > YAY_SURESI:
			break
		var aci := Yon.aci(int(ok["yon"]))
		var renk := Tema.renk("siradaki_ok_1") if k == 0 else Tema.renk("kalkan")
		if k > 0:
			renk.a = IKINCI_SEFFAFLIK
		if k == 0:
			# Kalkan çizgisinde ince hedef: yay buraya değince çevir.
			var hedef := Tema.renk("siradaki_ok_1")
			hedef.a = 0.5
			draw_arc(arena.merkez, ic, aci - YAY_ACISI * 0.5, aci + YAY_ACISI * 0.5, 24, hedef,
				arena.kisa_kenar * HEDEF_KALINLIK_ORANI, true)
		draw_arc(arena.merkez, yay_yaricapi(kalan, ic, dis), aci - YAY_ACISI * 0.5, aci + YAY_ACISI * 0.5,
			24, renk, kalin, true)
	var gecen := simdi - _yazi_zamani
	if _yazi != "" and gecen >= 0.0 and gecen < YAZI_SURESI:
		var yazi_rengi := Tema.renk("vurgu") if _yazi == MUKEMMEL else Tema.renk("yazi")
		if _yazi == ERKEN or _yazi == GEC:
			yazi_rengi = Tema.renk("kalp")
		yazi_rengi.a = 1.0 - gecen / YAZI_SURESI
		var boy := int(arena.kisa_kenar * YAZI_BOYU_ORANI)
		var font := ThemeDB.fallback_font
		var genislik := font.get_string_size(_yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		var konum := arena.merkez + Vector2(-genislik * 0.5, -arena.kisa_kenar * YAZI_YUKSEKLIK_ORANI)
		draw_string(font, konum, _yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, yazi_rengi)

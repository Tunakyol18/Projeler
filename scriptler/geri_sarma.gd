class_name GeriSarma
extends Node2D

# Öğretici denemesinde kaçan oku geri sarar (PLAN.md §57 B): ok çekirdeğe değince ölüm/hasar yok;
# tüm ekrana hafif vurgu örtüsü ve kenarlarda VHS şeritleriyle oklar geldikleri yola doğru hızla
# geri akar, süre sonunda oklar temizlenir ve bitti sinyali yayılır. Tema autoload'una bağlı
# olduğundan testlerde sınıf adıyla değil load("res://scriptler/geri_sarma.gd") ile kullanılır.

signal bitti

const GERI_SARMA_SURESI := 0.7   # Geri sarma süresi (sn).
const SERIT_SAYISI := 4          # Ekran kenarlarındaki ince yatay VHS şeridi sayısı (3–4).
const SERIT_ALFA := 0.22         # VHS şeridi opaklığı (≤ 0,25).
const ORTU_ALFA := 0.16          # Tüm sahneyi kaplayan vurgu örtüsünün opaklığı.
const SERIT_KALINLIK_ORANI := 0.012  # Şerit yüksekliği (kısa kenar oranı).
const SERIT_SALINIM := 0.012     # Şeridin dikey salınımı (kısa kenar oranı).
const YAZI_ORANI := 0.09         # Ortadaki "Tekrar!" yazısının boyu (kısa kenar oranı).
const YAZI_GOLGE_ORANI := 0.16   # Yazının koyu çerçeve kalınlığı (yazı boyu oranı).
const EGRI_GUCU := 3.0           # Geri akış eğrisinin üssü (hızla dışa doğru).
const GIRIS_PAYI := 6.0          # Örtü/yazının açılış-kapanış süresi (ilerleme oranı cinsinden).

var aktif := false

var _arena: Arena
var _kayitlar: Array = []  # [[ok, başlangıç oranı], ...]
var _gecen := 0.0


# Okun başlangıç oranından ilerleme (0→1) boyunca geri sarma oranı; hızla doğma çemberine
# (oran 1) doğru geri fırlar, sona doğru yavaşlar.
static func geri_oran(baslangic_orani: float, ilerleme: float) -> float:
	var bas: float = clampf(baslangic_orani, 0.0, 1.0)
	var kalan: float = maxf(1.0 - clampf(ilerleme, 0.0, 1.0), 0.0)
	return bas + (1.0 - bas) * (1.0 - pow(kalan, EGRI_GUCU))


# Verilen okları o anki oranlarından başlayarak geri sarar. Ok listesi boş olabilir (yalnız efekt).
func baslat(arena_: Arena, oklar_: Array) -> void:
	_temizle_oklar()
	_arena = arena_
	_gecen = 0.0
	aktif = true
	for ok in oklar_:
		if is_instance_valid(ok) and not ok.is_queued_for_deletion():
			_kayitlar.append([ok, float(ok.oran)])
	visible = true
	queue_redraw()
	Ses.kirilma()


# Aktifken her karede çağrılır: okları geri akıtır, süre dolunca bitti sinyalini yayar.
func ilerle(delta: float) -> void:
	if not aktif:
		return
	_gecen += delta
	var ilerleme: float = clampf(_gecen / GERI_SARMA_SURESI, 0.0, 1.0)
	for kayit in _kayitlar:
		var ok = kayit[0]
		if not is_instance_valid(ok):
			continue
		ok.oran = geri_oran(float(kayit[1]), ilerleme)
		if _arena != null:
			ok.guncelle(_arena)
	queue_redraw()
	if ilerleme >= 1.0:
		_bitir()


# Sahne değişimi/temizlik: geri sarmayı sessizce durdurur, okları temizler (bitti yayılmaz).
func iptal() -> void:
	aktif = false
	_gecen = 0.0
	_temizle_oklar()
	_arena = null
	visible = false
	queue_redraw()


func tema_degisti() -> void:
	queue_redraw()


func _bitir() -> void:
	aktif = false
	_gecen = 0.0
	_temizle_oklar()
	_arena = null
	visible = false
	queue_redraw()
	bitti.emit()


func _temizle_oklar() -> void:
	for kayit in _kayitlar:
		var ok = kayit[0]
		if is_instance_valid(ok) and not ok.is_queued_for_deletion():
			ok.queue_free()
	_kayitlar.clear()


func _draw() -> void:
	if not aktif and _gecen <= 0.0:
		return
	var boyut := get_viewport_rect().size
	var kk := minf(boyut.x, boyut.y)
	if kk <= 0.0:
		return
	var ilerleme: float = clampf(_gecen / GERI_SARMA_SURESI, 0.0, 1.0)
	var zarf: float = clampf(minf(ilerleme * GIRIS_PAYI, (1.0 - ilerleme) * GIRIS_PAYI), 0.0, 1.0)
	if zarf <= 0.0:
		return
	var vurgu := Tema.renk("vurgu")
	var ortu := vurgu
	ortu.a = ORTU_ALFA * zarf
	draw_rect(Rect2(Vector2.ZERO, boyut), ortu)
	var serit_rengi := Tema.renk("yazi")
	serit_rengi.a = SERIT_ALFA * zarf
	var serit_kalinlik: float = maxf(kk * SERIT_KALINLIK_ORANI, 1.0)
	for i in SERIT_SAYISI:
		# Yarısı üst kenara, yarısı alt kenara yakın ince yatay şeritler.
		var ustte := i % 2 == 0
		var sira := float(i / 2) + 0.5
		var oran := (0.04 + 0.12 * sira) if ustte else (0.96 - 0.12 * sira)
		var y := boyut.y * oran + sin(_gecen * 9.0 + float(i) * 1.7) * kk * SERIT_SALINIM
		var x := boyut.x * (0.03 + 0.05 * float(i % 2))
		var genislik := boyut.x * (0.94 - 0.05 * float(i % 2))
		draw_rect(Rect2(x, y, genislik, serit_kalinlik), serit_rengi)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var boy: int = maxi(roundi(kk * YAZI_ORANI), 12)
	var metin: String = tr("GERI_SAR")
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var yazi := Tema.renk("yazi")
	yazi.a = 0.92 * zarf
	var golge := Tema.renk("arka_plan")
	golge.a = yazi.a * 0.85
	var konum := Vector2((boyut.x - olcu.x) * 0.5, boyut.y * 0.5 + font.get_ascent(boy) * 0.36)
	draw_string_outline(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy,
		maxi(roundi(boy * YAZI_GOLGE_ORANI), 2), golge)
	draw_string(font, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, yazi)

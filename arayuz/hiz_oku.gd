class_name HizOku
extends Control

# Skor kutusunun alt satırındaki hız oku (PLAN.md §19.5), 4 kademe:
#   1: yalnızca sarı ok, ışığı yavaşça yanıp söner; 2: arkasında uzayıp kısalan neon kuyruk;
#   3: kuyruk uzar, uçtan geriye sola akan beyaz rüzgâr çizgileri; 4: çok parlak, beyaz çekirdek,
#   daha çok ve daha hızlı rüzgâr. Ok ve kuyruğu birlikte çerçevede ortalanır; kademe değişince
#   yumuşakça kayar. Kademe atlayınca ok kısa bir an büyüyüp parlar. Çizim 60×24 birimlik kutuya
#   göre; görünen alan CERCEVE (taslak: build/ses_deneme/yerlesim2.html, hizOkuIc).

const CERCEVE := Rect2(-4, 2, 64, 20)
const UC := Vector2(52, 12)
const GOVDE := 18.0
const BAS := 5.0          # Ok başının ölçüsü (taslaktaki u).
const KALINLIK := 2.8
const KUYRUK_PARCA := 3.5
const KUYRUK := [0, 0, 4, 7, 7]     # Kademeye göre kuyruk parça sayısı (indeks = kademe).
# Rüzgâr çizgileri: [dikey kayma, boy, uçtan geri başlangıç].
const RUZGAR_3 := [[-6.0, 15.0, 2.0], [6.0, 17.0, 4.0], [0.0, 10.0, 26.0]]
const RUZGAR_4 := [[-7.0, 16.0, 0.0], [7.0, 18.0, 2.0], [-3.5, 26.0, 6.0], [3.5, 24.0, 8.0], [-10.0, 12.0, 10.0], [10.0, 11.0, 12.0]]
const YANIP_SONME := 1.2               # 1. kademede bir yanıp sönme (sn).
const YANIP_SONME_ALFA := [0.45, 0.85]
const KUYRUK_NABZI := [0.0, 0.0, 0.9, 0.7, 0.55]   # Kuyruğun bir uzayıp kısalması (sn), kademeye göre.
const KUYRUK_ORAN := [0.5, 1.0]                     # Nabızda kuyruk boyu, tam boyun oranı.
const AKIS_ARALIGI := 14.0                          # Rüzgâr çizgisi bu kadar sola akıp başa sarar (birim).
const AKIS_HIZI := [0.0, 0.0, 0.0, 26.0, 40.0]      # Birim/sn, kademeye göre.
const KAYMA_YUMUSAMA := 6.0                         # Ortalama kaymasının oturma hızı (1/sn).
const ATLAMA_SURESI := 0.25
const ATLAMA_BUYUME := 0.25            # Atlamanın ilk anında ok bu oranda büyük.
const ISIMA_KATMANI := 2.6
const EN_AZ := 1
const EN_COK := 4
# Ana oyunun hız kademesi sınırları (bölüm seviyelerinin hızlarıyla aynı).
const KADEME_SINIRLARI := [0.0, 40.0, 100.0, 160.0]

var kademe := EN_AZ
var _zaman := 0.0
var _yatay := yatay_kayma(EN_AZ)  # Şu anki ortalama kayması (birim); yatay_kayma(kademe)'ye yaklaşır.
var _atlama := 0.0   # 1 = atlama anı, 0 = söndü.
var _atlama_tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


# Ana oyunda geçen süreye göre kademe: bölüm seviyelerinin hızlarıyla aynı sınırlar.
static func kademe_bul(t: float) -> int:
	var sonuc := 0
	for sinir in KADEME_SINIRLARI:
		if t >= sinir:
			sonuc += 1
	return clampi(sonuc, EN_AZ, EN_COK)


# Ok ve (tam boy) kuyruğu çerçevenin yatay ortasına getiren kayma (birim).
static func yatay_kayma(kademe_: int) -> float:
	var sol: float = UC.x - GOVDE - KUYRUK[kademe_] * KUYRUK_PARCA
	return CERCEVE.position.x + CERCEVE.size.x / 2.0 - (sol + UC.x) / 2.0


# Kuyruk boyunun tam boya oranı: 2. kademeden itibaren uzayıp kısalır.
static func kuyruk_orani(kademe_: int, zaman: float) -> float:
	if kademe_ < 2:
		return 1.0
	var t := 0.5 + 0.5 * sin(zaman * TAU / KUYRUK_NABZI[kademe_])
	return lerpf(KUYRUK_ORAN[0], KUYRUK_ORAN[1], t)


# i. rüzgâr çizgisinin sola kayması (0 → AKIS_ARALIGI, sonra başa sarar); çizgiler farklı evrede.
static func ruzgar_kaymasi(kademe_: int, i: int, zaman: float) -> float:
	return fposmod(zaman * AKIS_HIZI[kademe_] + i * AKIS_ARALIGI * 0.37, AKIS_ARALIGI)


# yeni kademeye geçer; yükselişte ve sesli ise kademe sesi çalar ve ok bir an büyüyüp parlar.
func kademe_ayarla(yeni: int, sesli: bool) -> void:
	yeni = clampi(yeni, EN_AZ, EN_COK)
	if yeni == kademe:
		return
	var yukseldi := yeni > kademe
	kademe = yeni
	if yukseldi and sesli:
		Ses.an_cal("kademe")
		_atla()
	else:  # Sessiz geçişte (başlangıç, Tekrar) ok hemen yerine oturur.
		_yatay = yatay_kayma(kademe)
	queue_redraw()


func _atla() -> void:
	if not is_inside_tree():
		return
	if _atlama_tween:
		_atlama_tween.kill()
	_atlama = 1.0
	_atlama_tween = create_tween()
	_atlama_tween.tween_property(self, "_atlama", 0.0, ATLAMA_SURESI)


# Her kademede canlı (yanıp sönme, kuyruk nabzı, rüzgâr); görünmezken çizmez.
func _process(delta: float) -> void:
	_zaman += delta
	_yatay = lerpf(_yatay, yatay_kayma(kademe), 1.0 - exp(-KAYMA_YUMUSAMA * delta))
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var k := minf(size.x / CERCEVE.size.x, size.y / CERCEVE.size.y)
	var kayma := (size - CERCEVE.size * k) / 2.0 - CERCEVE.position * k
	var olcek := 1.0 + ATLAMA_BUYUME * _atlama
	# Birim → ekran: atlamada uç çevresinde büyür.
	var uc := UC + Vector2(_yatay, 0.0)
	var donustur := func(p: Vector2) -> Vector2: return kayma + (uc + (p - UC) * olcek) * k
	var isima := Tema.efekt("isima")
	var ok_rengi := Tema.renk("siradaki_ok")
	var alfa := 1.0
	if kademe == EN_AZ:
		var t := 0.5 + 0.5 * sin(_zaman * TAU / YANIP_SONME)
		alfa = lerpf(YANIP_SONME_ALFA[0], YANIP_SONME_ALFA[1], t)
	alfa = minf(alfa + _atlama, 1.0)
	_ruzgar_ciz(donustur, k * olcek)
	_kuyruk_ciz(donustur, ok_rengi, alfa, k * olcek)
	var guclu := kademe >= EN_COK or _atlama > 0.0
	_ok_ciz(donustur, ok_rengi, alfa, GOVDE, BAS, KALINLIK, k * olcek, isima * (1.6 if guclu else 1.0))
	if kademe >= EN_COK:  # Parlak beyaz çekirdek.
		var cekirdek := Tema.renk("ok")
		cekirdek.a = 0.8
		_ok_ciz(donustur, cekirdek, 1.0, 15.0, 2.6, 1.1, k * olcek, 0.0)


func _ruzgar_ciz(donustur: Callable, k: float) -> void:
	if kademe < 3:
		return
	var cizgiler: Array = RUZGAR_4 if kademe >= EN_COK else RUZGAR_3
	var renk := Tema.renk("ok")
	var alfa := 0.8 if kademe >= EN_COK else 0.6
	var kalinlik := (1.3 if kademe >= EN_COK else 1.1) * k
	for i in cizgiler.size():
		var c: Array = cizgiler[i]
		var akis := ruzgar_kaymasi(kademe, i, _zaman)
		renk.a = alfa * sin(PI * akis / AKIS_ARALIGI)  # Akışın başında belirir, sonunda söner.
		var x1: float = UC.x - 8.0 - c[2] - akis
		var y: float = UC.y + c[0]
		draw_line(donustur.call(Vector2(x1, y)), donustur.call(Vector2(x1 - c[1], y)), renk, kalinlik, true)


func _kuyruk_ciz(donustur: Callable, renk: Color, alfa: float, k: float) -> void:
	var parca_sayisi: int = KUYRUK[kademe]
	var kuyruk_x := UC.x - GOVDE
	var parca := KUYRUK_PARCA * kuyruk_orani(kademe, _zaman)
	for i in parca_sayisi:
		var oran := 1.0 - float(i) / parca_sayisi
		var c := renk
		c.a = 0.6 * oran * alfa
		var a := Vector2(kuyruk_x - i * parca, UC.y)
		var b := Vector2(kuyruk_x - (i + 1) * parca, UC.y)
		draw_line(donustur.call(a), donustur.call(b), c, KALINLIK * 0.95 * oran * k, true)


func _ok_ciz(donustur: Callable, renk: Color, alfa: float, govde: float, bas: float, kalinlik: float,
		k: float, isima: float) -> void:
	var c := renk
	c.a *= alfa
	var kuyruk: Vector2 = donustur.call(UC - Vector2(govde, 0))
	var boyun: Vector2 = donustur.call(UC - Vector2(bas, 0))
	var uc: Vector2 = donustur.call(UC)
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * isima * alfa
		Isima.cizgi(self, kuyruk, uc, hale, kalinlik * k * ISIMA_KATMANI)
		hale.a = 0.4 * isima * alfa
		Isima.parilti(self, donustur.call(UC - Vector2(bas * 0.7, 0)), bas * 2.4 * k, hale)
	draw_line(kuyruk, boyun, c, kalinlik * k, true)
	var taban := UC - Vector2(1.4 * bas, 0)
	draw_colored_polygon(PackedVector2Array([
		uc, donustur.call(taban + Vector2(0, 0.8 * bas)), donustur.call(taban - Vector2(0, 0.8 * bas)),
	]), c)

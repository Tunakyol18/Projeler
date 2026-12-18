class_name KademeGostergesi
extends Control

# Kademe göstergesi (spec 2026-12-18 §6.5, §7.4): bir sonraki zorluk kademesine kalan ilerleme (soldan dolan
# şerit) ve o kademede açılacak yeteneğin kilitli ikonu. 4. kademeden sonra "hepsi açık" sade hali: şerit
# dolu, üç ikon açık. Eşik geçilince ikonun kilidi iki parçaya ayrılıp düşer (kilit_kir, 0,4 sn).
# Çerçevesi skor kutusunun kardeşi gibi çizilir; renkler temadan, kalkan ikonu oyuncunun skininden.

const KADEME_EN_COK := Yetenekler.ULTI_KADEME  # Bundan sonra açılacak yetenek yok.
# Kademe → o kademede açılan yetenek (ikon ve ad).
const HEDEFLER := {Yetenekler.KALKAN_KADEME: "kalkan", Yetenekler.YUK_KADEME: "yuk", Yetenekler.ULTI_KADEME: "ulti"}
const ADLAR := {"kalkan": "YETENEK_KALKAN", "yuk": "YETENEK_YUK", "ulti": "YETENEK_ULTI"}

# --- Ölçüler (gösterge boyu oranı) ---
const PAY := 0.14                 # İç kenar boşluğu.
const IKON_ORANI := 0.3           # İkon yarıçapı.
const BASLIK_ORANI := 0.17        # Dikeyde "Sıradaki:" yazı boyu.
const YAZI_ORANI := 0.25          # Dikeyde yetenek adı yazı boyu (sığmazsa küçülür).
const YAZI_EN_AZ := 9
const SERIT_ORANI := 0.11         # Şerit kalınlığı.
const SERIT_ARA := 0.1            # Yazı ile şerit arası.
const KILIT_ORANI := 0.32         # Kilit boyu.
# İnce (yatay) göstergede yazı ile şerit yan yana sığmaz: boy / en bundan küçükse tek satır düzeni.
const INCE_ORAN := 0.22
const DOLGU_ALFA := 0.38          # Skor kutusuyla aynı çerçeve dili.
const CERCEVE_ALFA := 0.55
const KOSE := 0.16
const IZ_ALFA := 0.22
const KILITLI_IKON_GUC := 0.45
const KIRILMA_SURE := 0.4
const KIRILMA_BEKLEME := 0.35     # Kırıldıktan sonra açılan ikon bir an tam görünür, sonra sıradakine geçer.

var kademe := 1
var oran := 0.0                   # Bir sonraki kademeye ilerleme (0–1); 4+ kademede 1.
var canli := true                 # false iken (duraklatma) animasyon durur.

var _t := 0.0
var _kirilma_t := -1.0
var _kirilan := ""                # Kilidi kırılan yeteneğin ikonu (kırılma boyunca gösterilir).
static var _esikler := {}         # kademe → başlangıç skoru (Ilerleme.kademe_skoru önbelleği).


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(bildirim: int) -> void:
	if bildirim == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()  # Dil değişince yazılar yeni dilde (spec §8 satır 19).


static func _esik(k: int) -> int:
	if not _esikler.has(k):
		_esikler[k] = Ilerleme.kademe_skoru(k)
	return _esikler[k]


# zorluk_skoru: ana oyunda skor + başlangıç skoru (Ilerleme.esdeger_saniye girdisi).
func ayarla(zorluk_skoru: int) -> void:
	var k: int = HizOku.kademe_bul(Ilerleme.esdeger_saniye(zorluk_skoru))
	var o := 1.0
	if k < KADEME_EN_COK:
		var bas: int = _esik(k)
		var son: int = _esik(k + 1)
		o = clampf(float(zorluk_skoru - bas) / float(maxi(son - bas, 1)), 0.0, 1.0)
	if k != kademe or not is_equal_approx(o, oran):
		kademe = k
		oran = o
		queue_redraw()


# Eşik geçildi: şimdi açılan yeteneğin (kademe) kilidi kırılır.
func kilit_kir() -> void:
	_kirilan = String(HEDEFLER.get(kademe, ""))
	if _kirilan.is_empty():
		return
	_kirilma_t = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if not visible or not canli:
		return
	_t += delta
	if _kirilma_t >= 0.0:
		_kirilma_t += delta
		if _kirilma_t >= KIRILMA_SURE + KIRILMA_BEKLEME:
			_kirilma_t = -1.0
		queue_redraw()


func _draw() -> void:
	var h: float = size.y
	if h <= 1.0 or size.x <= 1.0:
		return
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("kilavuz")
	kutu.bg_color.a = DOLGU_ALFA
	kutu.border_color = Tema.renk("kalkan")
	kutu.border_color.a = CERCEVE_ALFA
	kutu.set_border_width_all(maxi(roundi(h * 0.012), 1))
	kutu.set_corner_radius_all(roundi(minf(h, size.x) * KOSE))
	kutu.anti_aliasing = true
	draw_style_box(kutu, Rect2(Vector2.ZERO, size))
	var pay: float = h * PAY
	var ince: bool = h / size.x < INCE_ORAN
	if _kirilma_t >= 0.0:
		_hedef_ciz(_kirilan, 1.0, pay, ince, minf(_kirilma_t / KIRILMA_SURE, 1.0))
	elif kademe >= KADEME_EN_COK:
		_hepsi_acik_ciz(pay, ince)
	else:
		_hedef_ciz(String(HEDEFLER[kademe + 1]), oran, pay, ince, -1.0)


# Sıradaki yetenek: solda kilitli ikon; sağda "Sıradaki: Ad" ve dolan şerit. kirilma >= 0 ise kilit kırılıyor.
func _hedef_ciz(hedef: String, o: float, pay: float, ince: bool, kirilma: float) -> void:
	var h: float = size.y
	var ikon_r: float = h * IKON_ORANI if not ince else (h - 2.0 * pay) * 0.5
	var ikon_m := Vector2(pay + ikon_r, h * 0.5)
	var guc: float = 1.0 if kirilma >= 0.0 else KILITLI_IKON_GUC
	_ikon_ciz(hedef, ikon_m, ikon_r, guc)
	var kilit_boy: float = ikon_r * 2.0 * KILIT_ORANI * (1.0 if not ince else 1.3)
	var kilit_m: Vector2 = ikon_m + Vector2(ikon_r * 0.8, ikon_r * 0.55)
	if kirilma < 0.0:
		KilitSimgesi.ciz(self, kilit_m, kilit_boy, Tema.renk("yetenek_kilit"))
	elif kirilma < 1.0:
		_kirik_kilit_ciz(kilit_m, kilit_boy, kirilma)
	var sol: float = ikon_m.x + ikon_r + pay * 1.1
	var en: float = maxf(size.x - sol - pay, 1.0)
	var serit_k: float = maxf(h * SERIT_ORANI, 2.0)
	var metin: String = tr("KADEME_SONRAKI") % tr(ADLAR[hedef])
	var font: Font = ArayuzStil.BASLIK_FONTU
	if ince:
		# Yatayda ince şerit: yazı üstte küçük, şerit altta; ikisi kutunun boyuna sığar.
		var boy := _sigan_boy(font, metin, en, h * 0.36)
		var yazi_y: float = pay * 0.6 + font.get_ascent(boy)
		draw_string(font, Vector2(sol, yazi_y), metin, HORIZONTAL_ALIGNMENT_LEFT, en, boy, _yazi_rengi())
		_serit_ciz(Rect2(sol, h - pay * 0.8 - serit_k, en, serit_k), o)
	else:
		# Dikeyde iki satır: küçük "Sıradaki:" (biçimin %s'ten önceki kısmı) ve altında yeteneğin adı.
		var baslik: String = tr("KADEME_SONRAKI").replace("%s", "").strip_edges()
		var ad: String = tr(ADLAR[hedef])
		var b_boy := _sigan_boy(font, baslik, en, h * BASLIK_ORANI)
		var a_boy := _sigan_boy(font, ad, en, h * YAZI_ORANI)
		var blok: float = font.get_height(b_boy) + font.get_height(a_boy) + h * SERIT_ARA + serit_k
		var ust: float = (h - blok) * 0.5
		var soluk := _yazi_rengi()
		soluk.a *= 0.7
		draw_string(font, Vector2(sol, ust + font.get_ascent(b_boy)), baslik, HORIZONTAL_ALIGNMENT_LEFT, en, b_boy, soluk)
		ust += font.get_height(b_boy)
		draw_string(font, Vector2(sol, ust + font.get_ascent(a_boy)), ad, HORIZONTAL_ALIGNMENT_LEFT, en, a_boy,
			_yazi_rengi())
		_serit_ciz(Rect2(sol, ust + font.get_height(a_boy) + h * SERIT_ARA, en, serit_k), o)


# 4. kademe ve sonrası: üç yetenek açık, şerit dolu.
func _hepsi_acik_ciz(pay: float, ince: bool) -> void:
	var h: float = size.y
	var serit_k: float = maxf(h * SERIT_ORANI, 2.0)
	var alan_alt: float = h - pay * (0.8 if ince else 1.0) - serit_k
	var ikon_r: float = minf((alan_alt - pay * (0.6 if ince else 1.0)) * 0.5, size.x / 10.0)
	if ince:
		ikon_r = (h - 2.0 * pay) * 0.5
	var ikon_y: float = h * 0.5 if ince else pay + ikon_r
	var sol: float = pay
	var en: float = size.x - 2.0 * pay
	var adlar := ["kalkan", "yuk", "ulti"]
	if ince:
		# Yatay: ikonlar solda yan yana, şerit sağda.
		for i in adlar.size():
			_ikon_ciz(adlar[i], Vector2(pay + ikon_r + i * ikon_r * 2.6, ikon_y), ikon_r, 1.0)
		var serit_sol: float = pay + ikon_r * 2.0 + 2.0 * ikon_r * 2.6 + pay
		_serit_ciz(Rect2(serit_sol, (h - serit_k) * 0.5, maxf(size.x - serit_sol - pay, 1.0), serit_k), 1.0)
		return
	for i in adlar.size():
		var x: float = sol + en * (float(i) + 0.5) / float(adlar.size())
		_ikon_ciz(adlar[i], Vector2(x, ikon_y), ikon_r, 1.0)
	_serit_ciz(Rect2(sol, alan_alt, en, serit_k), 1.0)


func _ikon_ciz(hedef: String, m: Vector2, r: float, guc: float) -> void:
	match hedef:
		"ulti":
			YetenekDugmesi.ulti_ikonu_ciz(self, m, r, Tema.renk("yetenek_hazir"), guc)
		"yuk":
			# Kalkan ve çevresinde dört yük noktası (düğmedeki KULLANIMDA görünümü).
			YetenekDugmesi.kalkan_ikonu_ciz(self, m, r * 0.62, _t, guc)
			var renk := Tema.renk("yetenek_hazir")
			renk.a *= guc
			for i in Yetenekler.AZAMI_YUK:
				draw_circle(m + Vector2.from_angle(-PI * 0.5 + i * PI * 0.5) * r * 0.9, maxf(r * 0.13, 1.2), renk,
					true, -1.0, true)
		_:
			YetenekDugmesi.kalkan_ikonu_ciz(self, m, r, _t, guc)


func _serit_ciz(alan: Rect2, o: float) -> void:
	var iz := Tema.renk("yetenek_kilit")
	iz.a *= IZ_ALFA
	var yuvarlak: float = alan.size.y * 0.5
	_kapsul(alan, iz, yuvarlak)
	if o > 0.001:
		_kapsul(Rect2(alan.position, Vector2(maxf(alan.size.x * o, alan.size.y), alan.size.y)),
			Tema.renk("kademe_serit"), yuvarlak)


func _kapsul(alan: Rect2, renk: Color, yaricap: float) -> void:
	var k := StyleBoxFlat.new()
	k.bg_color = renk
	k.set_corner_radius_all(roundi(yaricap))
	k.anti_aliasing = true
	draw_style_box(k, alan)


func _yazi_rengi() -> Color:
	var c := Tema.renk("yazi")
	c.a *= 0.85
	return c


# Yazı boyu: istenen boy, sığmazsa en'e sığana kadar küçülür.
func _sigan_boy(font: Font, metin: String, en: float, istenen: float) -> int:
	var boy := maxi(roundi(istenen), YAZI_EN_AZ)
	var genislik: float = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	if genislik > en and genislik > 0.0:
		boy = maxi(int(boy * en / genislik), YAZI_EN_AZ)
	return boy


# Kırılan kilit (§7.4): kilit halkası sola yukarı, gövdesi sağa aşağı ayrılıp döner ve solarak düşer.
func _kirik_kilit_ciz(m: Vector2, boy: float, p: float) -> void:
	var renk := Tema.renk("yetenek_kilit")
	renk.a *= 1.0 - p
	var dus: float = p * p * boy * 1.6
	var halka_m: Vector2 = m + Vector2(0.0, KilitSimgesi.HALKA_MERKEZ_Y * boy) + Vector2(-p * boy * 0.6, -p * boy * 0.4 + dus)
	draw_set_transform(halka_m, -p * 1.2, Vector2.ONE)
	draw_arc(Vector2.ZERO, KilitSimgesi.HALKA_YARICAP * boy, PI, TAU, 16, renk, KilitSimgesi.KALINLIK * boy, true)
	var govde_m: Vector2 = m + Vector2(p * boy * 0.5, dus)
	draw_set_transform(govde_m, p * 0.9, Vector2.ONE)
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = renk
	kutu.set_corner_radius_all(int(0.08 * boy))
	kutu.anti_aliasing = true
	draw_style_box(kutu, Rect2(KilitSimgesi.GOVDE.position * boy, KilitSimgesi.GOVDE.size * boy))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

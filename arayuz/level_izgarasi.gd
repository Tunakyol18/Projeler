class_name LevelIzgarasi
extends Control

# 20 kutuluk level ızgarası (yatayda 5x4, dikeyde 4x5; kısa kenara oranlı).
# Kilitli, açık, geçilmiş ve büyük ödüllü (5/10/15/20) kutular tema renkleriyle ayrışır.

const TOPLAM_KUTU := 20
const SUTUN_YATAY := 5
const SATIR_YATAY := 4
const SUTUN_DIKEY := 4
const SATIR_DIKEY := 5
const BOSLUK_ORANI := 0.022
const KOSE_ORANI := 0.16
const ODUL_ADIMI := 5  # 5, 10, 15, 20. leveller büyük ödüllü.

var _kutular: Array[Rect2] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func sutun_satir(ekran: Vector2) -> Vector2i:
	if ekran.x >= ekran.y:
		return Vector2i(SUTUN_YATAY, SATIR_YATAY)
	return Vector2i(SUTUN_DIKEY, SATIR_DIKEY)


func kutulari_hesapla(ekran: Vector2) -> void:
	_kutular.clear()
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var duzen := sutun_satir(ekran)
	var sutun: int = duzen.x
	var satir: int = duzen.y
	var s: float = minf(ekran.x, ekran.y)
	var bosluk: float = maxf(s * BOSLUK_ORANI, 6.0)
	var hucre_en: float = (size.x - bosluk * float(sutun - 1)) / float(sutun)
	var hucre_boy: float = (size.y - bosluk * float(satir - 1)) / float(satir)
	var kenar: float = maxf(minf(hucre_en, hucre_boy), 12.0)
	var toplam_en: float = kenar * float(sutun) + bosluk * float(sutun - 1)
	var toplam_boy: float = kenar * float(satir) + bosluk * float(satir - 1)
	var bas_x: float = (size.x - toplam_en) * 0.5
	var bas_y: float = (size.y - toplam_boy) * 0.5
	for i in TOPLAM_KUTU:
		var sx: int = i % sutun
		var sy: int = i / sutun
		var konum := Vector2(bas_x + float(sx) * (kenar + bosluk), bas_y + float(sy) * (kenar + bosluk))
		_kutular.append(Rect2(konum, Vector2(kenar, kenar)))
	queue_redraw()


func kutu_rect(i: int) -> Rect2:
	if i >= 0 and i < _kutular.size():
		return _kutular[i]
	return Rect2()


# Yerel koordinattaki kutu indeksini (0..19) döner; yoksa -1.
func kutu_bul(yerel_konum: Vector2) -> int:
	for i in _kutular.size():
		if _kutular[i].has_point(yerel_konum):
			return i
	return -1


static func odullu_mu(i: int) -> bool:
	return (i + 1) % ODUL_ADIMI == 0


func _draw() -> void:
	if _kutular.is_empty():
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var isima: float = Tema.efekt("isima")
	var mevcut_sayi: int = LevelTablolari.sayi()
	for i in _kutular.size():
		var r: Rect2 = _kutular[i]
		var var_mi: bool = i < mevcut_sayi
		var acik: bool = var_mi and Kayit.level_acik_mi(i)
		var gecildi: bool = var_mi and Kayit.level_gecildi_mi(i)
		var odullu: bool = odullu_mu(i)
		_kutu_ciz(r, i, acik, gecildi, odullu, font, isima)


func _kutu_ciz(r: Rect2, i: int, acik: bool, gecildi: bool, odullu: bool, font: Font, isima: float) -> void:
	var kenar: float = minf(r.size.x, r.size.y)
	var kutu := StyleBoxFlat.new()
	kutu.set_corner_radius_all(maxi(roundi(kenar * KOSE_ORANI), 4))
	kutu.anti_aliasing = true

	if gecildi:
		kutu.bg_color = Color(Tema.renk("kalkan"), 0.22)
		kutu.border_color = Color(Tema.renk("kalkan"), 0.9)
		kutu.set_border_width_all(maxi(roundi(kenar * 0.045), 2))
	elif acik:
		kutu.bg_color = Color(Tema.renk("dugme"), 0.16)
		kutu.border_color = Color(Tema.renk("vurgu" if odullu else "oyna"), 0.95)
		kutu.set_border_width_all(maxi(roundi(kenar * 0.055), 2))
	else:
		kutu.bg_color = Color(Tema.renk("arka_plan"), 0.55)
		kutu.border_color = Color(Tema.renk("kilavuz"), 0.65)
		kutu.set_border_width_all(maxi(roundi(kenar * 0.03), 1))

	if acik and not gecildi and isima > 0.0:
		var hale := StyleBoxFlat.new()
		hale.bg_color = Color(kutu.border_color, 0.14 * isima)
		hale.set_corner_radius_all(maxi(roundi(kenar * KOSE_ORANI), 4))
		draw_style_box(hale, r.grow(kenar * 0.06))

	draw_style_box(kutu, r)

	var merkez := r.get_center()
	var yazi_boy: int = maxi(roundi(kenar * 0.36), 12)
	var metin := str(i + 1)

	if acik:
		var yazi_renk: Color = Tema.renk("yazi")
		var olcu := font.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1, yazi_boy)
		var yazi_pos := Vector2(merkez.x - olcu.x * 0.5, merkez.y + olcu.y * 0.32)
		draw_string(font, yazi_pos, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_renk)
		if gecildi:
			_tik_ciz(Vector2(r.end.x - kenar * 0.22, r.end.y - kenar * 0.22), kenar * 0.18, Tema.renk("siradaki_ok_1"))
	else:
		var kilit_renk := Color(Tema.renk("yazi"), 0.42)
		KilitSimgesi.ciz(self, merkez - Vector2(0.0, kenar * 0.08), kenar * 0.34, kilit_renk)
		var kucuk_boy: int = maxi(roundi(kenar * 0.22), 10)
		var olcu := font.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1, kucuk_boy)
		var yazi_pos := Vector2(merkez.x - olcu.x * 0.5, r.end.y - kenar * 0.12)
		draw_string(font, yazi_pos, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, kucuk_boy, Color(Tema.renk("yazi"), 0.38))

	if odullu:
		var rozet_merkez := Vector2(r.end.x - kenar * 0.2, r.position.y + kenar * 0.2)
		var rozet_renk := Tema.renk("mavi_ok")
		if gecildi:
			rozet_renk.a = 0.45
		elif not acik:
			rozet_renk.a = 0.65
		_mavi_ok_rozeti_ciz(rozet_merkez, kenar * 0.13, rozet_renk)


func _tik_ciz(merkez: Vector2, boy: float, renk: Color) -> void:
	var p1 := merkez + Vector2(-boy * 0.55, 0.0)
	var p2 := merkez + Vector2(-boy * 0.1, boy * 0.45)
	var p3 := merkez + Vector2(boy * 0.65, -boy * 0.45)
	var kalinlik := maxf(boy * 0.28, 2.0)
	draw_line(p1, p2, renk, kalinlik, true)
	draw_line(p2, p3, renk, kalinlik, true)


func _mavi_ok_rozeti_ciz(merkez: Vector2, yaricap: float, renk: Color) -> void:
	var noktalar := PackedVector2Array([
		merkez + Vector2(0.0, -yaricap),
		merkez + Vector2(yaricap * 0.8, 0.0),
		merkez + Vector2(0.0, yaricap),
		merkez + Vector2(-yaricap * 0.8, 0.0),
	])
	draw_colored_polygon(noktalar, renk)

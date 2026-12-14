class_name EsyaCubugu
extends Control

# Oyun başında sahip olunan eşyaların düğmeleri (PLAN.md §43): dikeyde arena çemberinin ALTINDA yan
# yana, yatayda çemberin SAĞINDA alt alta. Düğmeler ham dokunuşla çalışır ve dokunuşu TÜKETİR:
# düğmeye dokunmak kalkanı döndürmez, çift dokunuş sayılmaz, savurma/ayna açmaz (UI KURALI 7).
# Düğmelerin altında pencerenin kalan süresini gösteren ince çubuk vardır.

signal esya_secildi(id: String)

const DUGME_EN := 0.34        # Hedef en (kısa kenar oranı); en az 0.30 olmalı (UI KURALI 2).
const DUGME_EN_ASGARI := 0.30
const DUGME_BOY := 0.11       # En az 0.11 (UI KURALI 2).
const DUGME_ARA := 0.018
const YAZI_ORANI := 0.032     # En az 0.028 (UI KURALI 2).
const IKON_ORANI := 0.9       # İkon boyu / yazı boyu (ArayuzStil.IKON_BOY_ORANI ile aynı).
const IKON_ARALIK := 0.35     # İkon ile ad arası / yazı boyu.
const YATAY_PAY := 0.6        # Kapsül iç yan payı / yazı boyu.
const STOK_ORANI := 0.8       # Stok yazısı / yazı boyu.
const CUBUK_BOY := 0.012      # Kalan süre çubuğunun kalınlığı / kısa kenar.
const CUBUK_ARA := 0.35       # Düğmelerle çubuk arası / yazı boyu.
const KENAR := 0.02           # Ekran ve çember kenarından pay / kısa kenar.
const BASILI_PARLAK := 1.18   # Basılınca düğmenin parlaklığı.

var _dugmeler: Dictionary = {}  # id -> Button
var _idler: Array[String] = []  # gösterilen sıra
var _ekran := Vector2.ZERO
var _guvenli := Rect2()
var _yazi_boy := 0
var _cubuk_kutu := Rect2()
var _oran := 0.0
var _parmak := -1
var _bas_id := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


# idler: sahip olunan başlangıç eşyaları (Esyalar.LISTE sırasıyla). ekran: HUD'un (güvenli alan
# içindeki) boyutu; guvenli: aynı uzayda güvenli alan dikdörtgeni.
func goster(idler: Array[String], ekran: Vector2, guvenli: Rect2) -> void:
	_ekran = ekran
	_guvenli = guvenli if guvenli.size.x > 0.0 and guvenli.size.y > 0.0 else Rect2(Vector2.ZERO, ekran)
	var yeni: Array[String] = []
	for id: String in idler:
		if Esyalar.bul(id).is_empty() or yeni.has(id):
			continue
		yeni.append(id)
	_idler = yeni
	if _idler.is_empty():
		gizle()
		return
	for id: String in _dugmeler:
		var eski: Button = _dugmeler[id]
		eski.visible = _idler.has(id)
	for id: String in _idler:
		if not _dugmeler.has(id):
			_dugme_olustur(id)
	position = Vector2.ZERO
	size = ekran
	_yerlesimi_uygula()
	visible = true
	for id: String in _idler:
		_dugmeler[id].queue_redraw()
	queue_redraw()


func gizle() -> void:
	visible = false
	_idler = []
	_cubuk_kutu = Rect2()
	_parmak = -1
	_bas_id = ""
	queue_redraw()


# Düğme (test ve oyun için); yoksa null.
func dugme(id: String) -> Button:
	return _dugmeler.get(id)


# Pencerenin kalan süresi (0..1): düğmelerin altındaki ince çubuğu doldurur.
func kalan_orani(oran: float) -> void:
	var k := clampf(oran, 0.0, 1.0)
	if is_equal_approx(k, _oran):
		return
	_oran = k
	queue_redraw()


func kalan_orani_degeri() -> float:
	return _oran


func yazi_boyu() -> int:
	return _yazi_boy


func ad_metni(id: String) -> String:
	return tr(Esyalar.ceviri_kisa(id))


# Adın çizileceği en (piksel): ikonun sağından stok yazısının soluna kadar.
func ad_alani(id: String) -> float:
	var d: Button = _dugmeler.get(id)
	if d == null or _yazi_boy <= 0:
		return 0.0
	var stok_en: float = ArayuzStil.BASLIK_FONTU.get_string_size(_stok_metni(id),
		HORIZONTAL_ALIGNMENT_LEFT, -1, _stok_boyu()).x
	var bas: float = _yazi_boy * YATAY_PAY + _yazi_boy * IKON_ORANI + _yazi_boy * IKON_ARALIK
	var son: float = d.size.x - _yazi_boy * YATAY_PAY - stok_en - _yazi_boy * 0.3
	return maxf(son - bas, 0.0)


func _dugme_olustur(id: String) -> void:
	var d := Button.new()
	d.name = "Esya_" + id
	d.focus_mode = Control.FOCUS_NONE
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.text = ""
	add_child(d)
	d.draw.connect(_dugme_ciz.bind(id))
	_dugmeler[id] = d


func _stok_boyu() -> int:
	return maxi(roundi(_yazi_boy * STOK_ORANI), 9)


func _stok_metni(id: String) -> String:
	return tr("ESYA_STOK") % Kayit.esya_sayisi(id)


# Düğmeleri ekrana ve arena çemberine göre yerleştirir (UI KURALI 2 ve 6).
func _yerlesimi_uygula() -> void:
	if _ekran.x <= 0.0 or _ekran.y <= 0.0 or _idler.is_empty():
		return
	var s: float = minf(_ekran.x, _ekran.y)
	var taban: float = Yerlesim.ui_taban(_ekran)
	_yazi_boy = maxi(roundi(YAZI_ORANI * taban), 12)
	var boy: float = maxf(DUGME_BOY * taban, float(_yazi_boy) * 2.0)
	var en: float = maxf(DUGME_EN * taban, DUGME_EN_ASGARI * taban)
	var ara: float = maxf(DUGME_ARA * taban, 4.0)
	var kenar: float = KENAR * s
	var merkez: Vector2 = _ekran / 2.0
	var yaricap: float = Arena.DOGMA_ORANI * s
	var daire := Rect2(merkez - Vector2(yaricap, yaricap), Vector2(yaricap, yaricap) * 2.0)
	var sayi := _idler.size()
	var yatay: bool = _ekran.x >= _ekran.y
	if not yatay:
		# Dikey: çemberin altında, ortalı, yan yana.
		var ust: float = maxf(daire.end.y + ara, _guvenli.position.y + kenar)
		var alt: float = _guvenli.end.y - kenar
		var genislik: float = _guvenli.size.x - kenar * 2.0
		en = minf(en, (genislik - ara * float(sayi - 1)) / float(sayi))
		boy = minf(boy, maxf(alt - ust, 1.0))
		var toplam_en: float = en * float(sayi) + ara * float(sayi - 1)
		var sol: float = _guvenli.position.x + (_guvenli.size.x - toplam_en) * 0.5
		for i in sayi:
			var d: Button = _dugmeler[_idler[i]]
			d.position = Vector2(sol + float(i) * (en + ara), ust)
			d.size = Vector2(en, boy)
		_cubuk_kutu = Rect2(sol, ust + boy + float(_yazi_boy) * CUBUK_ARA, toplam_en,
			maxf(CUBUK_BOY * s, 3.0))
	else:
		# Yatay: çemberin sağında, alt alta.
		var sol: float = daire.end.x + ara * 0.5
		var sag: float = _guvenli.end.x - kenar
		en = minf(en, maxf(sag - sol, DUGME_EN_ASGARI * taban))
		var toplam_boy: float = boy * float(sayi) + ara * float(sayi - 1)
		var ust_sinir: float = _guvenli.position.y + kenar
		var alt_sinir: float = maxf(_guvenli.end.y - kenar - toplam_boy, ust_sinir)
		var ust: float = clampf(merkez.y - toplam_boy * 0.5, ust_sinir, alt_sinir)
		for i in sayi:
			var d: Button = _dugmeler[_idler[i]]
			d.position = Vector2(sag - en, ust + float(i) * (boy + ara))
			d.size = Vector2(en, boy)
		_cubuk_kutu = Rect2(sag - en, ust + toplam_boy + float(_yazi_boy) * CUBUK_ARA, en,
			maxf(CUBUK_BOY * s, 3.0))
	for id: String in _idler:
		var d: Button = _dugmeler[id]
		ArayuzStil.vurgulu_buton(d, _yazi_boy)
		# Kapsülün iç yan payı yazı boyuna göre daraltılır: ad dar düğmeye sığsın.
		for durum in ["normal", "hover", "pressed", "hover_pressed"]:
			var kutu := d.get_theme_stylebox(durum)
			if kutu is StyleBoxFlat:
				kutu.content_margin_left = _yazi_boy * YATAY_PAY
				kutu.content_margin_right = _yazi_boy * YATAY_PAY


func _draw() -> void:
	if _cubuk_kutu.size.x <= 0.0 or _cubuk_kutu.size.y <= 0.0:
		return
	var arka: Color = Tema.renk("kilavuz")
	arka.a = 0.22
	draw_rect(_cubuk_kutu, arka, true)
	var dolu := _cubuk_kutu
	dolu.size.x *= clampf(_oran, 0.0, 1.0)
	var renk: Color = Tema.renk("vurgu")
	draw_rect(dolu, renk, true)


# Düğme yüzü: solda ikon, ortada kısa ad (tek satır), sağda stok.
func _dugme_ciz(id: String) -> void:
	var d: Button = _dugmeler.get(id)
	if d == null or _yazi_boy <= 0:
		return
	var boy: Vector2 = d.size
	if boy.x <= 8.0 or boy.y <= 8.0:
		return
	var tanim := Esyalar.bul(id)
	if tanim.is_empty():
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var renk: Color = Tema.renk("oyna_yazi")
	var fs := _yazi_boy
	var pay: float = fs * YATAY_PAY
	var ikon: float = fs * IKON_ORANI
	var cy: float = boy.y * 0.5
	IkonCizim.ciz(d, String(tanim["ikon"]), Vector2(pay + ikon * 0.5, cy), ikon, renk)
	var stok_boy := _stok_boyu()
	var stok_olcu: Vector2 = font.get_string_size(_stok_metni(id), HORIZONTAL_ALIGNMENT_LEFT, -1, stok_boy)
	var stok_renk := renk
	stok_renk.a = 0.85
	d.draw_string(font, Vector2(boy.x - pay - stok_olcu.x, cy + font.get_ascent(stok_boy) * 0.36),
		_stok_metni(id), HORIZONTAL_ALIGNMENT_LEFT, -1, stok_boy, stok_renk)
	var bas: float = pay + ikon + fs * IKON_ARALIK
	var son: float = boy.x - pay - stok_olcu.x - fs * 0.3
	d.draw_string(font, Vector2(bas, cy + font.get_ascent(fs) * 0.36), ad_metni(id),
		HORIZONTAL_ALIGNMENT_CENTER, maxf(son - bas, 1.0), fs, renk)


# Ham dokunuş: düğme içinde başlayan dokunuşun tamamı (bırakış ve sürükleme) tüketilir.
func _input(olay: InputEvent) -> void:
	if not visible:
		return
	if olay is InputEventScreenTouch:
		if olay.pressed:
			if _parmak != -1:
				return
			var id := _dugme_bul(olay.position)
			if id == "":
				return
			_parmak = olay.index
			_bas_id = id
			_basili_goster(id, true)
			_tuket()
		elif olay.index == _parmak:
			var birakilan := _dugme_bul(olay.position)
			var secilen := _bas_id
			_parmak = -1
			_bas_id = ""
			_basili_goster(secilen, false)
			_tuket()
			if secilen != "" and birakilan == secilen:
				esya_secildi.emit(secilen)
	elif olay is InputEventScreenDrag and olay.index == _parmak:
		_tuket()


func _tuket() -> void:
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _dugme_bul(konum: Vector2) -> String:
	for id: String in _idler:
		var d: Button = _dugmeler.get(id)
		if d != null and d.visible and d.get_global_rect().has_point(konum):
			return id
	return ""


func _basili_goster(id: String, basili: bool) -> void:
	var d: Button = _dugmeler.get(id)
	if d == null:
		return
	d.modulate = Color(BASILI_PARLAK, BASILI_PARLAK, BASILI_PARLAK) if basili else Color.WHITE
	d.queue_redraw()

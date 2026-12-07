class_name SkorKutusu
extends Control

# Sol üstteki skor kutusu (PLAN.md §19.5): yatay, üçe bölünmüş — üst satırda solda rekor (mavi),
# sağda skor (beyaz; kullanıcı, 2026-12-07), alt satırda hız oku. Bölümde üst satır tek parça:
# bölümün adı.
# İç düzen 100×34 birimlik kutuya göre (taslak: build/ses_deneme/yerlesim2.html).

const BIRIM_EN := 100.0
const KOSE := 6.0
const CERCEVE_ALFA := 0.55
const CERCEVE_KALINLIK := 1.1
const DOLGU_ALFA := 0.35
const AYRAC_ALFA := 0.3
const AYRAC_KALINLIK := 0.6
const YATAY_AYRAC := [Vector2(8, 19), Vector2(92, 19)]
const DIKEY_AYRAC := [Vector2(50, 4.5), Vector2(50, 15.5)]
const UST_SATIR_Y := 3.0
const UST_SATIR_BOY := 15.0
const YAZI_BOYU := 11.0         # Birim (kutu eni 100).
const BOLUM_YAZI_BOYU := 9.0
const OK_ALANI := Rect2(22, 20, 56, 13.5)
const PARLAMA_SURESI := 0.4
const PARLAMA_GUCU := 1.9       # Rekor geçilince rekor yazısının ilk parlaklığı.

var skor_etiketi := Label.new()
var rekor_etiketi := Label.new()
var bolum_etiketi := Label.new()
var hiz_oku := HizOku.new()  # Alt satırdaki hız oku; OK_ALANI'na yerleşir.
var bolumde := false

var _rekor_gecildi := false
var _parlama: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for etiket in [skor_etiketi, rekor_etiketi, bolum_etiketi]:
		etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
		etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		etiket.clip_text = true
		add_child(etiket)
	add_child(hiz_oku)
	skor_etiketi.text = "0"
	rekor_etiketi.text = "0"
	bolum_etiketi.visible = false


func _ready() -> void:
	resized.connect(_yerlestir)
	stil_uygula()
	_yerlestir()


# Skoru ve rekoru gösterir; gösterilen rekor skorla birlikte artar. Skor rekoru bu çağrıda ilk kez
# geçtiyse true döner (ve rekor yazısı bir kez parlar).
func skor_goster(skor: int, rekor: int) -> bool:
	if bolumde:
		bolumde = false
		_satir_gorunumu()
	skor_etiketi.text = str(skor)
	rekor_etiketi.text = str(gosterilen_rekor(skor, rekor))
	var gecti := not _rekor_gecildi and skor > rekor
	if gecti:
		_rekor_gecildi = true
		_parla()
	return gecti


func bolum_goster(ad: String) -> void:
	bolumde = true
	bolum_etiketi.text = ad
	_satir_gorunumu()


func sifirla() -> void:
	_rekor_gecildi = false
	if _parlama:
		_parlama.kill()
	rekor_etiketi.modulate = Color.WHITE


static func gosterilen_rekor(skor: int, rekor: int) -> int:
	return maxi(skor, rekor)


func stil_uygula() -> void:
	var k := _birim()
	ArayuzStil.yazi(skor_etiketi, maxi(int(YAZI_BOYU * k), 8), true, "yazi")
	ArayuzStil.yazi(rekor_etiketi, maxi(int(YAZI_BOYU * k), 8), true, "rekor")
	ArayuzStil.yazi(bolum_etiketi, maxi(int(BOLUM_YAZI_BOYU * k), 8), true, "yazi")
	hiz_oku.queue_redraw()
	queue_redraw()


func _satir_gorunumu() -> void:
	skor_etiketi.visible = not bolumde
	rekor_etiketi.visible = not bolumde
	bolum_etiketi.visible = bolumde
	queue_redraw()


func _parla() -> void:
	if not is_inside_tree():
		return
	if _parlama:
		_parlama.kill()
	rekor_etiketi.modulate = Color.WHITE * PARLAMA_GUCU
	rekor_etiketi.modulate.a = 1.0
	_parlama = create_tween()
	_parlama.tween_property(rekor_etiketi, "modulate", Color.WHITE, PARLAMA_SURESI)


func _birim() -> float:
	return size.x / BIRIM_EN if size.x > 0.0 else 1.0


func _yerlestir() -> void:
	var k := _birim()
	var y := UST_SATIR_Y * k
	var boy := UST_SATIR_BOY * k
	rekor_etiketi.position = Vector2(0.0, y)
	rekor_etiketi.size = Vector2(BIRIM_EN * k / 2.0, boy)
	skor_etiketi.position = Vector2(BIRIM_EN * k / 2.0, y)
	skor_etiketi.size = Vector2(BIRIM_EN * k / 2.0, boy)
	bolum_etiketi.position = Vector2(0.0, y)
	bolum_etiketi.size = Vector2(BIRIM_EN * k, boy)
	hiz_oku.position = OK_ALANI.position * k
	hiz_oku.size = OK_ALANI.size * k
	stil_uygula()


func _draw() -> void:
	var k := _birim()
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("kilavuz")
	kutu.bg_color.a = DOLGU_ALFA
	kutu.border_color = Tema.renk("kalkan")
	kutu.border_color.a = CERCEVE_ALFA
	kutu.set_border_width_all(maxi(int(round(CERCEVE_KALINLIK * k)), 1))
	kutu.set_corner_radius_all(int(KOSE * k))
	kutu.anti_aliasing = true
	draw_style_box(kutu, Rect2(Vector2.ZERO, size))
	var ayrac := Tema.renk("kalkan")
	ayrac.a = AYRAC_ALFA
	draw_line(YATAY_AYRAC[0] * k, YATAY_AYRAC[1] * k, ayrac, AYRAC_KALINLIK * k, true)
	if not bolumde:
		draw_line(DIKEY_AYRAC[0] * k, DIKEY_AYRAC[1] * k, ayrac, AYRAC_KALINLIK * k, true)

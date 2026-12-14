extends SceneTree

# Geliştirme aracı (PLAN.md §48 A): aday fontları oyunun örnek yazılarıyla yan yana çizer ve Türkçe
# harf desteğini denetler. Fontlar proje dışındaki bir klasörden çalışma anında yüklenir.
#   godot --path . --resolution 1600x1500 --script res://araclar/font_karsilastir.gd -- <font klasörü> <çıktı klasörü>

const TURKCE := "İıŞşĞğÇçÖöÜü"

# [görünen ad, dosya ("" = Godot varsayılanı, "res://" = projedeki), ağırlık (değişken fontlarda, 0 = yok)]
const GOSTERISLI := [
	["Exo 2 (seçilen)", "res://Fonts/baslik.tres", 0],
	["Russo One", "RussoOne-Regular.ttf", 0],
	["Chakra Petch Bold", "ChakraPetch-Bold.ttf", 0],
	["Exo 2 ExtraBold", "Exo2[wght].ttf", 800],
	["Audiowide", "Audiowide-Regular.ttf", 0],
	["Orbitron Black", "Orbitron[wght].ttf", 900],
	["Saira ExtraBold", "Saira[wdth,wght].ttf", 800],
	["Rajdhani Bold", "Rajdhani-Bold.ttf", 0],
	["Bungee", "Bungee-Regular.ttf", 0],
	["Black Ops One", "BlackOpsOne-Regular.ttf", 0],
	["Kanit Black Italic", "Kanit-BlackItalic.ttf", 0],
	["Titillium Web Black", "TitilliumWeb-Black.ttf", 0],
]
const OKUMA := [
	["Godot varsayılanı (şu anki)", "", 0],
	["Exo 2 Medium", "Exo2[wght].ttf", 500],
	["Saira Medium", "Saira[wdth,wght].ttf", 500],
	["Rajdhani SemiBold", "Rajdhani-SemiBold.ttf", 0],
	["Chakra Petch SemiBold", "ChakraPetch-SemiBold.ttf", 0],
	["Titillium Web SemiBold", "TitilliumWeb-SemiBold.ttf", 0],
	["Kanit Medium", "Kanit-Medium.ttf", 0],
]

var font_klasoru := ""
var cikti := ""
var kare := 0
var asama := 0
var kok: Control


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	font_klasoru = args[0]
	cikti = args[1]
	_kur(GOSTERISLI, true)


func _font(kayit: Array) -> Font:
	return font_yukle(font_klasoru, kayit[1], kayit[2])


# dosya "" = Godot varsayılanı, "res://..." = projedeki, aksi hâlde klasördeki ttf; agirlik > 0 değişken fontta wght.
static func font_yukle(font_klasoru: String, dosya: String, agirlik: int) -> Font:
	var taban: Font
	if dosya.is_empty():
		taban = ThemeDB.fallback_font
	elif dosya.begins_with("res://"):
		taban = load(dosya)
	else:
		var f := FontFile.new()
		if f.load_dynamic_font(font_klasoru.path_join(dosya)) != OK:
			return null
		taban = f
	if agirlik <= 0:
		return taban
	var v := FontVariation.new()
	v.base_font = taban
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): agirlik}
	return v


func _eksik_harfler(font: Font) -> String:
	var eksik := ""
	for i in TURKCE.length():
		if not font.has_char(TURKCE.unicode_at(i)):
			eksik += TURKCE[i]
	return eksik


func _etiket(metin: String, font: Font, boy: int, renk: Color, konum: Vector2, egim := false) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	if egim:
		# İç içe FontVariation ağırlığı kaybeder: değişken fontta aynı nesne kopyalanıp eğilir.
		var v: FontVariation = (font as FontVariation).duplicate() if font is FontVariation else FontVariation.new()
		if not (font is FontVariation):
			v.base_font = font
		v.spacing_glyph = roundi(boy * 0.08)
		v.variation_transform = Transform2D(Vector2(1.0, 0.18), Vector2(0.0, 1.0), Vector2.ZERO)
		ls.font = v
	else:
		ls.font = font
	ls.font_size = boy
	ls.font_color = renk
	l.label_settings = ls
	l.text = metin
	l.position = konum
	kok.add_child(l)
	return l


func _kur(liste: Array, gosterisli: bool) -> void:
	if kok != null:
		kok.queue_free()
	kok = Control.new()
	kok.size = root.get_visible_rect().size
	root.add_child(kok)
	var tema: Node = root.get_node("Tema")
	var zemin := ColorRect.new()
	zemin.color = tema.renk("arka_plan")
	zemin.size = Vector2(8000, 8000)
	kok.add_child(zemin)
	var y := 16.0
	var satir_h: float = (kok.size.y - 32.0) / float(liste.size())
	var etiket_fontu: Font = ThemeDB.fallback_font
	for kayit: Array in liste:
		var font := _font(kayit)
		var ad: String = kayit[0]
		if font == null:
			_etiket(ad + "  — YÜKLENEMEDİ", etiket_fontu, 18, tema.renk("kalp"), Vector2(16, y))
			y += satir_h
			continue
		var eksik := _eksik_harfler(font)
		var not_metni := ad + ("" if eksik.is_empty() else "   ✗ eksik: " + eksik)
		_etiket(not_metni, etiket_fontu, 16, tema.renk("kalp") if not eksik.is_empty() else Color(tema.renk("yazi"), 0.6), Vector2(16, y))
		var yy := y + 22.0
		if gosterisli:
			var b := int(satir_h * 0.5)
			var x := 16.0
			for parca: Array in [
				["Oyun Bitti", b, tema.renk("kalp"), true],
				["128", b, tema.renk("yazi"), false],
				["SERİ 20", int(b * 0.8), tema.renk("seri_2"), true],
				["Kıl Payı!", int(b * 0.7), tema.renk("vurgu"), false],
				["Tekrar  Menü", int(b * 0.6), tema.renk("yazi"), false],
				["İĞŞÇÖÜ", int(b * 0.6), tema.renk("rekor"), false],
			]:
				var l := _etiket(parca[0], font, parca[1], parca[2], Vector2(x, yy), parca[3])
				x += l.get_minimum_size().x + 34.0
		else:
			var b := int(satir_h * 0.3)
			_etiket("Çekirdek kırılır, irade kırılmaz. Ağır ışık söndü.", font, b, tema.renk("vurgu"), Vector2(16, yy))
			_etiket("Tek oyunda 40 seri yap — ödül 3 mavi ok. İğne, Şimşek, Gölge.", font, int(b * 0.85), tema.renk("yazi"), Vector2(16, yy + b * 1.35))
		y += satir_h


func _process(_d: float) -> bool:
	kare += 1
	if kare < 6:
		return false
	var resim := root.get_texture().get_image()
	resim.save_png("%s/%s.png" % [cikti, "gosterisli" if asama == 0 else "okuma"])
	asama += 1
	if asama == 1:
		_kur(OKUMA, false)
		kare = 0
		return false
	return true

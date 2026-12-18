class_name ParmakCizim
extends RefCounted

# Öğreticilerdeki el (PLAN.md §56.2): Google Material Symbols'ün tek renkli "touch_app" ikonu
# (rounded, fill 1; lisans: `gorseller/LISANS.md`). Doku bir kez beyaza çevrilip statik önbellekte
# tutulur; çizimde modulate ile tema rengi verilir. Parmak ucu verilen noktaya oturur, el hafif
# eğik durur. Renkler çağırandan (temadan) gelir.

const DOKU := preload("res://gorseller/el_touch_app.svg")
const UC_ORANI := Vector2(0.3646, 0.1875)  # İşaret parmağı ucunun doku içindeki yeri (doku boyutuna oran).
const DOKU_BOYU := 1.381       # Doku kenarının el boyuna oranı (parmak ucu–avuç altı = el boyu).
const EGIM := -0.22            # Elin dik duruştan eğimi (radyan).
const BASINC_KUCULME := 0.12   # Tam basınçta el bu oranda küçülür.
const BASINC_INME := 0.03      # Tam basınçta el uca doğru bu oranda (el boyu) iner.
const KONTUR_KAYMA := 0.025    # Kontur için dokunun 8 yönde kaydırma payı (el boyu oranı).

static var _beyaz: Texture2D


# uc: parmak ucunun yeri; boy: elin boyu (px); basinc 0–1; alfa 0–1. egim: elin dönüşü (radyan;
# varsayılan hafif eğik dik duruş, PI civarı yukarıdan aşağı işaret eden el).
static func ciz(ci: CanvasItem, uc: Vector2, boy: float, basinc: float, alfa: float,
		dolgu: Color, kontur: Color, egim: float = EGIM) -> void:
	if alfa <= 0.0 or boy <= 0.0:
		return
	var doku := _beyaz_doku()
	if doku == null:
		return
	var bas: float = clampf(basinc, 0.0, 1.0)
	var kenar := boy * DOKU_BOYU * (1.0 - BASINC_KUCULME * bas)
	# Basınçta el, parmağın baktığı yöne (uca doğru) biraz iner: dokunuş hissi.
	var inme: Vector2 = Vector2(0.0, -BASINC_INME * boy * bas).rotated(egim)
	ci.draw_set_transform(uc + inme, egim, Vector2.ONE)
	var kutu := Rect2(-UC_ORANI * kenar, Vector2(kenar, kenar))
	# Önce kontur: dokuyu 8 yönde kaydırarak koyu çerçeve.
	var k := kontur
	k.a *= alfa
	var kayma: float = boy * KONTUR_KAYMA
	for i in 8:
		var yon := Vector2.RIGHT.rotated(float(i) * TAU / 8.0)
		ci.draw_texture_rect(doku, Rect2(kutu.position + yon * kayma, kutu.size), false, k)
	# Sonra dolgu üstüne.
	var d := dolgu
	d.a *= alfa
	ci.draw_texture_rect(doku, kutu, false, d)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# İkon tek renkli siyah; RGB'sini beyaza çevirip alfasını maske olarak bırakırız, böylece
# modulate tema rengini verir. Bir kez üretilir, statik önbellekte tutulur.
static func _beyaz_doku() -> Texture2D:
	if _beyaz != null:
		return _beyaz
	var resim: Image = DOKU.get_image()
	if resim == null:
		return null
	resim = resim.duplicate() as Image
	resim.clear_mipmaps()
	resim.convert(Image.FORMAT_RGBA8)
	var veri: PackedByteArray = resim.get_data()
	for i in range(0, veri.size(), 4):
		veri[i] = 255
		veri[i + 1] = 255
		veri[i + 2] = 255
	var beyaz := Image.create_from_data(resim.get_width(), resim.get_height(), false,
		Image.FORMAT_RGBA8, veri)
	_beyaz = ImageTexture.create_from_image(beyaz)
	return _beyaz

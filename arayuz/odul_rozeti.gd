class_name OdulRozeti
extends Control

# Görev ödülü: "+N" yazısı ve sağında çizilmiş mavi ok ikonu (skin ödülünde yalnızca yazı).
# İçerik kendi alanının ortasına çizilir; Görevler düğmesinin, duraklatma panelinin ve bitiş
# ekranı kartının ortak parçası. Dokunmayı yutmaz.

const IKON_ORANI := 1.25   # İkon boyu / yazı boyu.
const ARALIK_ORANI := 0.18 # Yazı ile ikon arası / yazı boyu.

var yazi_boy: int = 16:
	set(deger):
		yazi_boy = maxi(deger, 6)
		update_minimum_size()
		queue_redraw()
var renk_anahtari: String = "mavi_ok_cekirdek":
	set(deger):
		renk_anahtari = deger
		queue_redraw()

var _metin: String = ""
var _ikon: bool = true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


# Görev tanımından ödülü alır (skin ödülünde ikon yok).
func ayarla(tanim: Dictionary) -> void:
	_ikon = String(tanim.get("skin", "")) == ""
	_metin = "+%d" % int(tanim.get("odul", 0)) if _ikon else tr("ODUL_SKIN")
	update_minimum_size()
	queue_redraw()


func metin() -> String:
	return _metin


func ikonlu() -> bool:
	return _ikon


func _yazi_en() -> float:
	return ArayuzStil.BASLIK_FONTU.get_string_size(_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x


func _ikon_boy() -> float:
	return float(yazi_boy) * IKON_ORANI if _ikon else 0.0


func _get_minimum_size() -> Vector2:
	var en: float = _yazi_en()
	if _ikon:
		en += float(yazi_boy) * ARALIK_ORANI + _ikon_boy()
	return Vector2(en, maxf(float(yazi_boy) * 1.2, _ikon_boy()))


func _draw() -> void:
	if _metin.is_empty():
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var toplam: float = _get_minimum_size().x
	var x: float = (size.x - toplam) * 0.5
	var taban_y: float = size.y * 0.5 + (font.get_ascent(yazi_boy) - font.get_descent(yazi_boy)) * 0.5
	draw_string(font, Vector2(x, taban_y), _metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk(renk_anahtari))
	if _ikon:
		var ikon_x: float = x + _yazi_en() + float(yazi_boy) * ARALIK_ORANI + _ikon_boy() * 0.5
		MaviOkCizim.ikon_ciz(self, Vector2(ikon_x, size.y * 0.5), _ikon_boy(), 0.0)

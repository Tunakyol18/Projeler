class_name IlerlemeCubugu
extends Control

# İnce ilerleme çubuğu (PLAN.md §41): iz Tema "kilavuz", dolu kısım Tema "dugme". Görevler ekranı ve
# duraklatma paneli aynı çizimi kullanır.

var oran: float = 0.0
var kademe_sayisi: int = 1  # >1 ise çubuk bu kadar parçaya bölünür (kademeli görev).
var biten: int = 0          # Dolu çizilen kademe sayısı; "oran" sıradaki parçayı doldurur.

const PARCA_BOSLUK := 0.035  # Parçalar arası boşluk / çubuk eni.
const KILITLI_ALFA := 0.28   # Henüz açılmamış kademelerin iz saydamlığı.


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var boy := size
	if boy.x <= 0.0 or boy.y <= 0.0:
		return
	if kademe_sayisi <= 1:
		_parca_ciz(Rect2(Vector2.ZERO, boy), oran, 0.65)
		return
	var bosluk: float = boy.x * PARCA_BOSLUK
	var parca_en: float = (boy.x - bosluk * float(kademe_sayisi - 1)) / float(kademe_sayisi)
	for i in kademe_sayisi:
		var alan := Rect2(Vector2(float(i) * (parca_en + bosluk), 0.0), Vector2(parca_en, boy.y))
		if i < biten:
			_parca_ciz(alan, 1.0, 0.65)
		elif i == biten:
			_parca_ciz(alan, oran, 0.65)
		else:
			_parca_ciz(alan, 0.0, KILITLI_ALFA)


func _parca_ciz(alan: Rect2, dolu: float, iz_alfa: float) -> void:
	var kose := int(minf(alan.size.y, alan.size.x) * 0.5)
	var iz := StyleBoxFlat.new()
	var iz_renk := Tema.renk("kilavuz")
	iz_renk.a = iz_alfa
	iz.bg_color = iz_renk
	iz.anti_aliasing = true
	iz.set_corner_radius_all(kose)
	draw_style_box(iz, alan)
	var en: float = alan.size.x * clampf(dolu, 0.0, 1.0)
	if en > 0.5:
		var dolgu := StyleBoxFlat.new()
		dolgu.bg_color = Tema.renk("dugme")
		dolgu.anti_aliasing = true
		dolgu.set_corner_radius_all(kose)
		draw_style_box(dolgu, Rect2(alan.position, Vector2(maxf(en, float(kose) * 2.0), alan.size.y)))

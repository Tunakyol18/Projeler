extends Label

# FPS göstergesi (PLAN.md §17.4): alt ortada, güvenli alan içinde ortalama kare hızı ve son
# 1 sn'deki en kötü kare süresi. Ayarlar'dan açılır (Kayit.fps_goster); menü, oyun ve
# duraklatmada aynı şekilde çalışır. Kare süresi gerçek saatten ölçülür (Engine.time_scale
# değişse de doğru kalır). Sol üst skorla, sağ üst duraklat butonuyla çakıştığı için alt orta.

const YENILEME_ARALIGI := 0.25  # sn; yazı bu aralıkla güncellenir (okunabilsin diye).
const YAZI_BOYUTU := 20
const KENAR_BOSLUGU := 6.0      # Güvenli alanın alt kenarından uzaklık (viewport birimi).

var olcer := KareOlcer.new()
var _son_usec := 0
var _sayac := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Ekranın alt kenarına yaslı, tam genişlikte; yazı ortada, yükseklik yukarı doğru büyür.
	anchor_left = 0.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	Tema.degisti.connect(_stil_uygula)
	_stil_uygula()
	guvenli_alan_uygula(0.0, 0.0, 0.0, 0.0)
	visible = Kayit.fps_goster


func _process(_delta: float) -> void:
	visible = Kayit.fps_goster
	var simdi := Time.get_ticks_usec()
	var gecen := (simdi - _son_usec) / 1000000.0
	var ilk_kare := _son_usec == 0
	_son_usec = simdi
	if not visible or ilk_kare:
		_sayac = YENILEME_ARALIGI  # Açılınca hemen yazsın.
		olcer = KareOlcer.new()    # Kapalıyken geçen süre ölçüme karışmasın.
		return
	olcer.ekle(gecen)
	_sayac += gecen
	if _sayac >= YENILEME_ARALIGI:
		_sayac = 0.0
		text = tr("FPS_GOSTERGE") % [roundi(olcer.ortalama_fps()), roundi(olcer.en_kotu_kare_ms())]


# Çentik/yuvarlak köşeden kaçınmak için güvenli alanın kenar boşlukları (viewport birimi).
func guvenli_alan_uygula(sol: float, _ust: float, sag: float, alt: float) -> void:
	offset_left = sol
	offset_right = -sag
	offset_bottom = -alt - KENAR_BOSLUGU
	offset_top = offset_bottom  # Yükseklik yazıdan gelir (yukarı büyür).


func _stil_uygula() -> void:
	ArayuzStil.yazi(self, YAZI_BOYUTU, true)

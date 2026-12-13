extends Control

# Rush E şarkı seçimi (özel dal `rush-e`): ana menünün üstünde, her şarkı için bir düğme + Geri.
# Renkler yalnızca Tema'dan; boyutlar kısa kenara göre.

signal sarki_secildi(ad: String)

var _kutu: VBoxContainer
var _perde: ColorRect


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_perde = ColorRect.new()
	_perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_perde)
	var kaydir := ScrollContainer.new()  # Şarkı sayısı arttıkça liste ekrana sığmayabilir: kaydırılır.
	kaydir.set_anchors_preset(Control.PRESET_FULL_RECT)
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(kaydir)
	_kutu = VBoxContainer.new()
	_kutu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydir.add_child(_kutu)


func goster(sarkilar: Array[String]) -> void:
	var kisa := minf(get_viewport_rect().size.x, get_viewport_rect().size.y)
	var renk := Tema.renk("arka_plan")
	renk.a = 0.94
	_perde.color = renk
	for c in _kutu.get_children():
		_kutu.remove_child(c)
		c.queue_free()
	_kutu.add_theme_constant_override("separation", int(kisa * 0.025))
	var boyut := int(clampf(kisa * 0.04, 16.0, 40.0))
	var ust := Control.new()
	ust.custom_minimum_size = Vector2(0.0, kisa * 0.05)
	_kutu.add_child(ust)
	for ad in sarkilar:
		var d := Button.new()
		d.text = RushE.sarki_adi(ad)
		d.focus_mode = Control.FOCUS_NONE
		d.custom_minimum_size = Vector2(kisa * 0.7, kisa * 0.1)
		d.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ArayuzStil.buton(d, boyut)
		d.pressed.connect(sarki_secildi.emit.bind(ad))
		_kutu.add_child(d)
	var geri := Button.new()
	geri.text = tr("GERI")
	geri.focus_mode = Control.FOCUS_NONE
	geri.custom_minimum_size = Vector2(kisa * 0.7, kisa * 0.09)
	geri.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ArayuzStil.buton(geri, boyut)
	geri.pressed.connect(gizle)
	_kutu.add_child(geri)
	visible = true


func gizle() -> void:
	visible = false

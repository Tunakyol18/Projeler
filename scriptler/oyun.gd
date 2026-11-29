extends Node2D

# Oyunun kök düğümü: arenayı ekran boyutuna göre kurar, girdiyi kalkana iletir.

const TUS_YONLERI := {
	KEY_UP: Yon.YUKARI, KEY_W: Yon.YUKARI,
	KEY_RIGHT: Yon.SAG, KEY_D: Yon.SAG,
	KEY_DOWN: Yon.ASAGI, KEY_S: Yon.ASAGI,
	KEY_LEFT: Yon.SOL, KEY_A: Yon.SOL,
}

var arena: Arena
var kaydirma: KaydirmaAlgilayici

@onready var arena_cizim: Node2D = $ArenaCizim
@onready var kalkan: Node2D = $Kalkan


func _ready() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	get_viewport().size_changed.connect(_ekran_degisti)
	_ekran_degisti()


func _ekran_degisti() -> void:
	var boyut := get_viewport_rect().size
	arena = Arena.new(boyut)
	var olcek := float(get_window().size.y) / boyut.y
	var esik := KaydirmaAlgilayici.esik_hesapla(DisplayServer.screen_get_dpi(), olcek, arena.kisa_kenar)
	kaydirma = KaydirmaAlgilayici.new(esik)
	arena_cizim.ayarla(arena)
	kalkan.ayarla(arena)


func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventScreenTouch:
		if olay.pressed:
			kaydirma.basla(olay.index, olay.position)
		else:
			kaydirma.bitir(olay.index)
	elif olay is InputEventScreenDrag:
		kalkan.cevir(kaydirma.hareket(olay.index, olay.position))
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		kalkan.cevir(TUS_YONLERI.get(olay.keycode, Yon.YOK))

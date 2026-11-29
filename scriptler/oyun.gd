extends Node2D

# Oyunun kök düğümü: arenayı ekran boyutuna göre kurar, girdiyi kalkana iletir,
# okları ilerletir ve çarpışmaları değerlendirir.

const TUS_YONLERI := {
	KEY_UP: Yon.YUKARI, KEY_W: Yon.YUKARI,
	KEY_RIGHT: Yon.SAG, KEY_D: Yon.SAG,
	KEY_DOWN: Yon.ASAGI, KEY_S: Yon.ASAGI,
	KEY_LEFT: Yon.SOL, KEY_A: Yon.SOL,
}

var arena: Arena
var kaydirma: KaydirmaAlgilayici

@onready var arena_cizim: Node2D = $ArenaCizim
@onready var uretici: Node2D = $OkUretici
@onready var oklar: Node2D = $Oklar
@onready var kalkan: Node2D = $Kalkan


func _ready() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	get_viewport().size_changed.connect(_ekran_degisti)
	_ekran_degisti()
	uretici.ok_dogdu.connect(_ok_dogdu)
	uretici.baslat()


func _ekran_degisti() -> void:
	var boyut := get_viewport_rect().size
	arena = Arena.new(boyut)
	var olcek := float(get_window().size.y) / boyut.y
	var esik := KaydirmaAlgilayici.esik_hesapla(DisplayServer.screen_get_dpi(), olcek, arena.kisa_kenar)
	kaydirma = KaydirmaAlgilayici.new(esik)
	arena_cizim.ayarla(arena)
	kalkan.ayarla(arena)
	uretici.arena = arena
	for ok in oklar.get_children():
		ok.guncelle(arena)


func _process(delta: float) -> void:
	uretici.ilerle(delta)
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		ok.ilerle(delta)
		match Carpisma.kontrol(ok.mesafe(arena), ok.yon, kalkan.yon, arena):
			Carpisma.Sonuc.BLOK:
				ok.queue_free()
			Carpisma.Sonuc.VURUS:
				ok.queue_free()
				arena_cizim.yanip_son()
			_:
				ok.guncelle(arena)


func _ok_dogdu(ok: Ok) -> void:
	oklar.add_child(ok)
	ok.guncelle(arena)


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

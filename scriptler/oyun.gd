extends Node2D

# Oyunun kök düğümü: arenayı ekran boyutuna göre kurar, girdiyi kalkana iletir,
# okları ilerletir ve çarpışmaları değerlendirir.

const TUS_YONLERI := {
	KEY_UP: Yon.YUKARI, KEY_W: Yon.YUKARI,
	KEY_RIGHT: Yon.SAG, KEY_D: Yon.SAG,
	KEY_DOWN: Yon.ASAGI, KEY_S: Yon.ASAGI,
	KEY_LEFT: Yon.SOL, KEY_A: Yon.SOL,
}

const BITIS_GECIKMESI := 0.5

var arena: Arena
var kaydirma: KaydirmaAlgilayici
var durum: int = Durum.MENU
var skor := 0

@onready var arena_cizim: Node2D = $ArenaCizim
@onready var uretici: Node2D = $OkUretici
@onready var oklar: Node2D = $Oklar
@onready var kalkan: Node2D = $Kalkan
@onready var hud: Control = $Arayuz/Hud
@onready var bitis_ekrani: Control = $Arayuz/BitisEkrani


func _ready() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	get_viewport().size_changed.connect(_ekran_degisti)
	_ekran_degisti()
	uretici.ok_dogdu.connect(_ok_dogdu)
	bitis_ekrani.tekrar_istendi.connect(oyunu_baslat)
	oyunu_baslat()


func durum_degistir(yeni: int) -> void:
	durum = yeni


func oyunu_baslat() -> void:
	_oklari_temizle()
	skor = 0
	hud.skor_goster(skor)
	kalkan.sifirla()
	bitis_ekrani.gizle()
	uretici.baslat()
	durum_degistir(Durum.OYUN)


func oyunu_bitir() -> void:
	durum_degistir(Durum.BITTI)
	uretici.durdur()
	_oklari_temizle()
	arena_cizim.yanip_son()
	var yeni_rekor: bool = Kayit.rekor_dene(skor)
	await get_tree().create_timer(BITIS_GECIKMESI).timeout
	if durum == Durum.BITTI:
		bitis_ekrani.goster(skor, Kayit.rekor, yeni_rekor)


func _oklari_temizle() -> void:
	for ok in oklar.get_children():
		ok.queue_free()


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
	if durum != Durum.OYUN:
		return
	uretici.ilerle(delta)
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		ok.ilerle(delta)
		match Carpisma.kontrol(ok.mesafe(arena), ok.yon, kalkan.yon, arena):
			Carpisma.Sonuc.BLOK:
				ok.queue_free()
				skor += 1
				hud.skor_goster(skor)
			Carpisma.Sonuc.VURUS:
				oyunu_bitir()
				return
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
		_yon_girdisi(kaydirma.hareket(olay.index, olay.position))
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		_yon_girdisi(TUS_YONLERI.get(olay.keycode, Yon.YOK))


func _yon_girdisi(yon: int) -> void:
	if durum == Durum.OYUN:
		kalkan.cevir(yon)

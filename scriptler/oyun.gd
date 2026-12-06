extends Node2D

# Oyunun kök düğümü: durumları (menü/oyun/duraklama/bitti) yönetir, arenayı ekran
# boyutuna göre kurar, girdiyi kalkana iletir, okları ilerletir ve çarpışmaları değerlendirir.
# Oyun mantığı yalnızca OYUN durumunda ilerler; bu yüzden duraklatma tek bir kontrolle olur.

const TUS_YONLERI := {
	KEY_UP: Yon.YUKARI, KEY_W: Yon.YUKARI,
	KEY_RIGHT: Yon.SAG, KEY_D: Yon.SAG,
	KEY_DOWN: Yon.ASAGI, KEY_S: Yon.ASAGI,
	KEY_LEFT: Yon.SOL, KEY_A: Yon.SOL,
}
const BITIS_GECIKMESI := 0.5
const GERI_SAYIM_ADIMI := 0.6
const GUVENLI_ALAN_KONTROL_ARALIGI := 0.5
const GERI_TUSU_TEKRAR_MS := 250

var arena: Arena
var kaydirma: KaydirmaAlgilayici
var durum: int = Durum.MENU
var skor := 0
var gecen_sure := 0.0  # Yalnızca OYUN durumunda artar; zorluk buna bağlı.
var cifte := CifteKalkan.new()
var _geri_sayim_no := 0  # Değişince süren geri sayım iptal olur.
var _son_guvenli_alan := Rect2()
var _son_ekran_boyutu := Vector2()
var _guvenli_alan_sayaci := 0.0
var _son_geri_tusu_ms := -100000

@onready var arena_cizim: Node2D = $ArenaCizim
@onready var uretici: Node2D = $OkUretici
@onready var oklar: Node2D = $Oklar
@onready var kalkan: Node2D = $Kalkan
@onready var hud: Control = $Arayuz/Hud
@onready var ana_menu: Control = $Arayuz/AnaMenu
@onready var pause_ekrani: Control = $Arayuz/PauseEkrani
@onready var bitis_ekrani: Control = $Arayuz/BitisEkrani


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	Tema.degisti.connect(_tema_degisti)
	get_viewport().size_changed.connect(_ekran_degisti)
	_ekran_degisti()
	uretici.ok_dogdu.connect(_ok_dogdu)
	uretici.saldiri_basladi.connect(func(ad: String): hud.saldiri_karti_goster(tr("SALDIRI_" + ad)))
	hud.duraklat_istendi.connect(duraklat)
	hud.cifte_kalkan_istendi.connect(cifte_kalkan_ac)
	pause_ekrani.devam_istendi.connect(devam_et)
	pause_ekrani.tekrar_istendi.connect(oyunu_baslat)
	pause_ekrani.menu_istendi.connect(ana_menuye_don)
	bitis_ekrani.tekrar_istendi.connect(oyunu_baslat)
	bitis_ekrani.menu_istendi.connect(ana_menuye_don)
	ana_menuye_don()


# --- Durum geçişleri ---

func durum_degistir(yeni: int) -> void:
	durum = yeni
	hud.visible = durum == Durum.OYUN or durum == Durum.DURAKLADI
	hud.duraklat_butonu_goster(durum == Durum.OYUN)


func ana_menuye_don() -> void:
	_yarim_kosuyu_kaydet()
	_geri_sayim_no += 1
	_sahneyi_temizle()
	pause_ekrani.gizle()
	bitis_ekrani.gizle()
	ana_menu.goster(Kayit.rekor)
	durum_degistir(Durum.MENU)


func oyunu_baslat() -> void:
	_yarim_kosuyu_kaydet()
	_geri_sayim_no += 1
	_sahneyi_temizle()
	skor = 0
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	hud.skor_goster(skor)
	ana_menu.gizle()
	pause_ekrani.gizle()
	bitis_ekrani.gizle()
	uretici.baslat()
	durum_degistir(Durum.OYUN)


func duraklat() -> void:
	if durum != Durum.OYUN and durum != Durum.DURAKLADI:
		return
	_geri_sayim_no += 1
	hud.geri_sayim_gizle()
	pause_ekrani.goster()
	durum_degistir(Durum.DURAKLADI)


func devam_et() -> void:
	pause_ekrani.gizle()
	_geri_sayim_no += 1
	var no := _geri_sayim_no
	for sayi in [3, 2, 1]:
		hud.geri_sayim_goster(sayi)
		await get_tree().create_timer(GERI_SAYIM_ADIMI).timeout
		if no != _geri_sayim_no:
			return
	hud.geri_sayim_gizle()
	durum_degistir(Durum.OYUN)


func oyunu_bitir() -> void:
	durum_degistir(Durum.BITTI)
	Ses.cal("olum")
	uretici.durdur()
	_oklari_temizle()
	arena_cizim.yanip_son()
	var yeni_rekor: bool = Kayit.rekor_dene(skor)
	await get_tree().create_timer(BITIS_GECIKMESI).timeout
	if durum == Durum.BITTI:
		bitis_ekrani.goster(skor, Kayit.rekor, yeni_rekor)


# Yarıda bırakılan koşunun (pause'dan Menü/Tekrar) skoru da rekora sayılır.
func _yarim_kosuyu_kaydet() -> void:
	if durum == Durum.OYUN or durum == Durum.DURAKLADI:
		Kayit.rekor_dene(skor)


func _sahneyi_temizle() -> void:
	uretici.durdur()
	_oklari_temizle()
	kalkan.sifirla()
	arena_cizim.halka_sifirla()
	hud.cifte_kalkan_hazir(false)
	hud.temizle()


func _oklari_temizle() -> void:
	for ok in oklar.get_children():
		ok.queue_free()


# --- Ekran ve sistem olayları ---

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
	_guvenli_alani_uygula(olcek)
	# Oyun sırasında (veya devam geri sayımında) ekran dönerse oyuncu hazırlıksız kalmasın.
	if durum == Durum.OYUN or durum == Durum.DURAKLADI:
		duraklat()


# Tüm çizimler renklerini Tema'dan çizim anında okur; yeniden çizdirmek yeterli.
func _tema_degisti() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	for dugum in [arena_cizim, kalkan, uretici]:
		dugum.queue_redraw()
	for ok in oklar.get_children():
		ok.queue_redraw()
	hud.stil_uygula()


func _guvenli_alani_uygula(olcek: float) -> void:
	if not OS.has_feature("mobile"):
		return
	_guvenli_alani_kontrol_et(
		Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.screen_get_size()), olcek
	)


# Yalnızca güvenli alan değiştiyse HUD'u yeniden yerleştirir. Yatay ↔ ters yatay dönüşte
# ekran boyutu değişmez (size_changed gelmez) ama çentik karşı kenara geçer; bu yüzden
# _process içinde düzenli aralıklarla da çağrılır.
func _guvenli_alani_kontrol_et(guvenli: Rect2, ekran: Vector2, olcek: float) -> void:
	if olcek <= 0.0 or (guvenli == _son_guvenli_alan and ekran == _son_ekran_boyutu):
		return
	_son_guvenli_alan = guvenli
	_son_ekran_boyutu = ekran
	hud.guvenli_alan_uygula(
		guvenli.position.x / olcek,
		guvenli.position.y / olcek,
		(ekran.x - guvenli.end.x) / olcek,
		(ekran.y - guvenli.end.y) / olcek
	)


func _notification(bildirim: int) -> void:
	match bildirim:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			if durum == Durum.OYUN or durum == Durum.DURAKLADI:
				duraklat()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android tek basışta ~20 ms arayla iki istek gönderiyor; ikincisini yok say.
			var simdi := Time.get_ticks_msec()
			if simdi - _son_geri_tusu_ms >= GERI_TUSU_TEKRAR_MS:
				_son_geri_tusu_ms = simdi
				_geri_tusu()


# Android geri tuşu: oyundayken duraklatır; pause ekranını kapatıp devam eder (geri sayım
# sırasındaysa yeniden duraklatır); Game Over'da menüye döner; menüde uygulamadan çıkar.
func _geri_tusu() -> void:
	match durum:
		Durum.OYUN:
			duraklat()
		Durum.DURAKLADI:
			if pause_ekrani.visible:
				devam_et()
			else:
				duraklat()
		Durum.BITTI:
			ana_menuye_don()
		Durum.MENU:
			get_tree().quit()


# --- Oyun döngüsü ---

func _process(delta: float) -> void:
	_guvenli_alan_sayaci += delta
	if _guvenli_alan_sayaci >= GUVENLI_ALAN_KONTROL_ARALIGI:
		_guvenli_alan_sayaci = 0.0
		_guvenli_alani_uygula(float(get_window().size.y) / get_viewport_rect().size.y)
	if durum != Durum.OYUN:
		return
	var onceki_sure := gecen_sure
	gecen_sure += delta
	if Zorluk.esik_gecildi_mi(onceki_sure, gecen_sure):
		hud.bildirim_goster(tr("DAHA_HIZLI"))
	cifte.ilerle(delta)
	_karsi_kalkani_guncelle()
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		ok.ilerle(delta)
		match Carpisma.kontrol(ok.mesafe(arena), ok.yon, kalkan.yon, arena, cifte.acik):
			Carpisma.Sonuc.BLOK:
				ok.queue_free()
				_blok_say()
			Carpisma.Sonuc.KARSI_BLOK:
				ok.queue_free()
				cifte.karsi_blok()
				_karsi_kalkani_guncelle()
				_blok_say()
			Carpisma.Sonuc.VURUS:
				ok.queue_free()
				if cifte.hakki_kullan():
					arena_cizim.halka_kirildi()
					hud.cifte_kalkan_hazir(false)
					Ses.cal("halka")
				else:
					oyunu_bitir()
					return
			_:
				ok.guncelle(arena)
	uretici.varis_suresi = Zorluk.varis_suresi(gecen_sure)
	uretici.ilerle(delta, gecen_sure)
	_siradaki_oku_isaretle()


func _blok_say() -> void:
	skor += 1
	hud.skor_goster(skor)
	if cifte.blok_kaydet():
		arena_cizim.halka_kazanildi()
		hud.cifte_kalkan_hazir(true)
		Ses.cal("halka_kazan")
	else:
		Ses.cal("blok")


# Hak varsa çifte kalkanı açar (buton veya Boşluk tuşu); yalnızca oyun sırasında.
func cifte_kalkan_ac() -> void:
	if durum != Durum.OYUN or not cifte.ac():
		return
	arena_cizim.halka_sifirla()
	hud.cifte_kalkan_hazir(false)
	_karsi_kalkani_guncelle()
	Ses.cal("cifte_ac")


func _karsi_kalkani_guncelle() -> void:
	kalkan.karsi_goster(cifte.kalan_sure / CifteKalkan.SURE if cifte.acik else 0.0)


# Kalbe ilk varacak ok sarı çizilir; oyuncu kalabalıkta hangisinin önce geleceğini görür.
func _siradaki_oku_isaretle() -> void:
	if oklar.get_child_count() == 0:
		return
	var yoldakiler: Array = []
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	var siradaki := Ok.siradaki(yoldakiler)
	for ok: Ok in yoldakiler:
		ok.siradaki_mi = ok == siradaki


func _ok_dogdu(ok: Ok) -> void:
	oklar.add_child(ok)
	ok.guncelle(arena)


# --- Girdi ---

func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventScreenTouch:
		if olay.pressed:
			kaydirma.basla(olay.index, olay.position)
		else:
			kaydirma.bitir(olay.index)
	elif olay is InputEventScreenDrag:
		_yon_girdisi(kaydirma.hareket(olay.index, olay.position))
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		if olay.keycode == KEY_ESCAPE:
			duraklat()
		elif olay.keycode == KEY_SPACE:
			cifte_kalkan_ac()
		else:
			_yon_girdisi(TUS_YONLERI.get(olay.keycode, Yon.YOK))


func _yon_girdisi(yon: int) -> void:
	if yon == Yon.YOK:
		return
	match durum:
		Durum.OYUN:
			kalkan.cevir(yon)
		Durum.MENU:
			oyunu_baslat()

extends Control

# Ana menü (PLAN.md §17.4, §17.9): yatayda sağ sütunda Rekor, Oyna (tek dolu vurgulu buton),
# Bölümler, Ayarlar ve kaydırma ipucu. Dikeyde eski düzen: arena tam ortada, Rekor üstte, ipucu
# arenanın altında, Bölümler ve Ayarlar sağ altta (aynı düğümler oraya taşınır). Dokunuşları
# yalnızca butonlar alır; kalan her yerde kaydırma oyunu başlatır.

signal oyna_istendi
signal kisayol_istendi
signal bolumler_istendi
signal ayarlar_istendi

const SUTUN_OPAKLIK := 0.86
const SUTUN_CIZGI := 2
const DIKEY_OLCU := 0.6  # Dikeyde yazı/buton ölçüsü / kısa kenar.
const KOSE_EN := 0.34    # Dikeyde sağ alt buton eni / kısa kenar.

@onready var sutun: PanelContainer = $Sutun
@onready var icerik: VBoxContainer = $Sutun/Icerik
@onready var rekor: Label = $Sutun/Icerik/Rekor
@onready var bosluk: Control = $Sutun/Icerik/Bosluk
@onready var oyna_butonu: Button = $Sutun/Icerik/OynaButonu
@onready var bolumler_butonu: Button = $Sutun/Icerik/BolumlerButonu
@onready var ayarlar_butonu: Button = $Sutun/Icerik/AyarlarButonu
@onready var ipucu: Label = $Sutun/Icerik/Ipucu
@onready var kisayol_butonu: Button = $KisayolButonu
@onready var dikey: Control = $Dikey
@onready var kose: VBoxContainer = $Dikey/Kose

var _nabiz: Tween
var _en_yuksek := 0
var _ekran := Vector2(1280, 800)
var _temel_sutun := Rect2()
var _yatay := true


func _ready() -> void:
	oyna_butonu.pressed.connect(oyna_istendi.emit)
	bolumler_butonu.pressed.connect(bolumler_istendi.emit)
	ayarlar_butonu.pressed.connect(ayarlar_istendi.emit)
	kisayol_butonu.visible = OS.is_debug_build()
	kisayol_butonu.pressed.connect(kisayol_istendi.emit)


func goster(en_yuksek: int) -> void:
	_en_yuksek = en_yuksek
	etkilesim(true)
	gecis_uygula(1.0, Vector2.ZERO)
	_stil_uygula()
	visible = true
	if _nabiz:
		_nabiz.kill()
	ipucu.modulate.a = 0.7
	_nabiz = create_tween().set_loops()
	_nabiz.tween_property(ipucu, "modulate:a", 0.25, 0.9)
	_nabiz.tween_property(ipucu, "modulate:a", 0.7, 0.9)


func gizle() -> void:
	visible = false
	etkilesim(true)
	gecis_uygula(1.0, Vector2.ZERO)
	if _nabiz:
		_nabiz.kill()


func etkilesim(acik: bool) -> void:
	for dugme in [oyna_butonu, bolumler_butonu, ayarlar_butonu, kisayol_butonu]:
		dugme.disabled = not acik


# Ekran boyutuna göre sütunu (yatay) ya da alt paneli (dikey) ve tüm boyutları hesaplar.
func yerlesimi_uygula(ekran: Vector2) -> void:
	_ekran = ekran
	var m := Yerlesim.menu(ekran)
	_temel_sutun = m["sutun"]
	_yatay = m["yatay"]
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	sutun.visible = _yatay
	dikey.visible = not _yatay
	if _yatay:
		var sira := [rekor, bosluk, oyna_butonu, bolumler_butonu, ayarlar_butonu, ipucu]
		for i in sira.size():
			_tasi(sira[i], icerik, i)
	else:
		_tasi(rekor, dikey, 0)
		_tasi(ipucu, dikey, 1)
		_tasi(bolumler_butonu, kose, 0)
		_tasi(ayarlar_butonu, kose, 1)
	var kisa := minf(ekran.x, ekran.y)
	var kisayol_boyut := Vector2(kisa * 0.26, kisa * 0.062)
	kisayol_butonu.size = kisayol_boyut
	var pay := kisa * 0.03
	kisayol_butonu.position = Vector2(pay, ekran.y - pay - kisayol_boyut.y) if _yatay else Vector2(pay, pay)
	_stil_uygula()
	if not _yatay:
		_dikey_yerlestir(ekran, kisa, pay)


# Dikey: Rekor üst ortada, ipucu arenanın hemen altında, buton kutusu sağ alt köşede.
func _dikey_yerlestir(ekran: Vector2, kisa: float, pay: float) -> void:
	var satir := Vector2(ekran.x, kisa * 0.08)
	rekor.size = satir
	rekor.position = Vector2(0.0, pay * 2.0)
	ipucu.size = satir
	ipucu.position = Vector2(0.0, ekran.y / 2.0 + kisa * Yerlesim.MENU_OLCEGI / 2.0 + pay)
	kose.size = kose.get_combined_minimum_size()
	kose.position = ekran - kose.size - Vector2(pay, pay)


# Düğümü (gerekirse) yeni ebeveynine taşır ve sırasını ayarlar; bağlantılar korunur.
func _tasi(dugum: Control, ebeveyn: Control, sira: int) -> void:
	if dugum.get_parent() != ebeveyn:
		dugum.reparent(ebeveyn, false)
	ebeveyn.move_child(dugum, sira)


func gecis_uygula(alfa: float, kayma: Vector2) -> void:
	sutun.modulate.a = alfa
	sutun.position = _temel_sutun.position + kayma
	dikey.modulate.a = alfa
	kisayol_butonu.modulate.a = alfa


func _stil_uygula() -> void:
	var kisa := maxf(minf(_ekran.x, _ekran.y), 200.0)
	# Dikeyde sütun yok; yazı/buton boyları kısa kenardan, sütundakine yakın ölçüyle hesaplanır.
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0) if _yatay else kisa * DIKEY_OLCU
	var rekor_boy := int(clampf(olcu * 0.052, 16.0, 28.0))
	var oyna_boy := int(clampf(olcu * 0.07, 20.0, 36.0))
	var dugme_boy := int(clampf(olcu * 0.055, 16.0, 28.0))
	var ipucu_boy := int(clampf(olcu * 0.038, 13.0, 20.0))

	_sutun_paneli_stili()
	icerik.add_theme_constant_override("separation", int(olcu * 0.032))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * 0.025)
	oyna_butonu.custom_minimum_size = Vector2(0.0, olcu * 0.145)
	var kose_en := 0.0 if _yatay else kisa * KOSE_EN
	bolumler_butonu.custom_minimum_size = Vector2(kose_en, olcu * 0.118)
	ayarlar_butonu.custom_minimum_size = Vector2(kose_en, olcu * 0.118)
	kose.add_theme_constant_override("separation", int(olcu * 0.032))

	ArayuzStil.yazi(rekor, rekor_boy)
	ArayuzStil.yazi(ipucu, ipucu_boy)
	ArayuzStil.vurgulu_buton(oyna_butonu, oyna_boy)
	ArayuzStil.buton(bolumler_butonu, dugme_boy)
	ArayuzStil.buton(ayarlar_butonu, dugme_boy)
	ArayuzStil.buton(kisayol_butonu, int(clampf(kisa * 0.025, 14.0, 22.0)))

	rekor.text = "%s: %d" % [tr("REKOR"), _en_yuksek]
	rekor.visible = _en_yuksek > 0
	oyna_butonu.text = tr("OYNA")
	bolumler_butonu.text = tr("BOLUMLER")
	ayarlar_butonu.text = tr("AYARLAR")
	ipucu.text = tr("BASLA_IPUCU")
	kisayol_butonu.text = tr("KISAYOL")


func _sutun_paneli_stili() -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(Tema.renk("arka_plan"), SUTUN_OPAKLIK)
	kutu.border_color = Tema.renk("kilavuz")
	kutu.border_width_left = SUTUN_CIZGI
	var yatay_bosluk := _temel_sutun.size.x * 0.11
	var dikey_bosluk := _temel_sutun.size.y * 0.06
	kutu.content_margin_left = yatay_bosluk
	kutu.content_margin_right = yatay_bosluk
	kutu.content_margin_top = dikey_bosluk
	kutu.content_margin_bottom = dikey_bosluk
	sutun.add_theme_stylebox_override("panel", kutu)

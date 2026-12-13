extends Control

# Ana menü (Proje 2): yatayda sağ sütunda neon Rekor + mavi ok rozeti, Oyna, Bölümler, Mağaza;
# dikeyde panel yok — arena biraz yukarıda, üstte Rekor + rozet, arenanın altında büyük Oyna,
# onun altında yan yana Bölümler ve Mağaza. Ayarlar iki yönde de sağ üst köşede küçük ikon tuşu.
# Ekranda herhangi bir yere kaydırma oyunu başlatmaya devam eder.

signal oyna_istendi
signal bolumler_istendi
signal magaza_istendi
signal ayarlar_istendi
signal gorevler_istendi
signal rush_e_istendi  # Özel dal `rush-e`: yalnız ses dosyaları üretilmişse görünür.

const SUTUN_OPAKLIK := 0.86
const SUTUN_CIZGI := 2
const DIKEY_OLCU := 0.6   # Dikeyde genel ölçü tabanı / kısa kenar.
const KOSE_EN := 0.64     # Dikeyde orta alt buton eni / kısa kenar.
const KOSE_BOY := 0.105   # Dikeyde Bölümler/Mağaza/Görevler boyu / kısa kenar.
const DIKEY_ARENA_TABANI := 0.5  # Dikeyde düğme bloğu en fazla arena merkezinin bu kadar yarıçap altına çıkar.
const OYNA_BOY_DIKEY := 0.14  # Dikeyde Oyna butonu boyu / kısa kenar (eni KOSE_EN).
const AYAR_TUS := 0.11    # Ayarlar ikon tuşu kenarı / kısa kenar.
const SUTUN_DOLULUK := 0.92  # Yatay sütun içeriği ekran yüksekliğinin en çok bu kadarını kaplar.

@onready var sutun: PanelContainer = $Sutun
@onready var icerik: VBoxContainer = $Sutun/Icerik
@onready var rekor: Label = $Sutun/Icerik/Rekor
@onready var bosluk: Control = $Sutun/Icerik/Bosluk
@onready var oyna_butonu: Button = $Sutun/Icerik/OynaButonu
@onready var bolumler_butonu: Button = $Sutun/Icerik/BolumlerButonu
@onready var ayarlar_butonu: Button = $Sutun/Icerik/AyarlarButonu
@onready var ipucu: Label = $Sutun/Icerik/Ipucu
@onready var dikey: Control = $Dikey
@onready var kose: VBoxContainer = $Dikey/Kose

var rekor_baslik: Label
var mavi_rozet: Control
var magaza_butonu: Button
var gorevler_butonu: Button
var rush_butonu: Button
var gorev_noktasi: Control  # Toplanacak ödül varsa düğmenin sağında pembe nokta (PLAN.md §41).
var magaza_noktasi: Control  # Alınabilecek skin varsa Mağaza düğmesinde pembe nokta (PLAN.md §44).
var _dikey_alt_satir: HBoxContainer

var _en_yuksek: int = 0
var _mavi_ok_sayisi: int = 0
var _mavi_rozet_goster: bool = false
var _ekran: Vector2 = Vector2(1280, 800)
var _temel_sutun: Rect2 = Rect2()
var _yatay: bool = true
var _anim_t: float = 0.0
var _guvenli_ust: float = 0.0
var _guvenli_alt: float = 0.0
var _guvenli_sag: float = 0.0
var _sutun_olcegi: float = 1.0  # Yatayda sütun içeriği ekrana sığmazsa < 1.
var _dugmeler_gizli: bool = false
var _sutun_filtre: int = Control.MOUSE_FILTER_STOP
var _dikey_filtre: int = Control.MOUSE_FILTER_PASS


func _ready() -> void:
	_sutun_filtre = sutun.mouse_filter
	_dikey_filtre = dikey.mouse_filter
	rekor_baslik = Label.new()
	rekor_baslik.name = "RekorBaslik"
	rekor_baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rekor_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icerik.add_child(rekor_baslik)
	rekor.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mavi_rozet = Control.new()
	mavi_rozet.name = "MaviOkRozet"
	mavi_rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mavi_rozet.visible = false
	mavi_rozet.draw.connect(_mavi_rozet_ciz)
	icerik.add_child(mavi_rozet)
	magaza_butonu = Button.new()
	magaza_butonu.name = "MagazaButonu"
	magaza_butonu.focus_mode = Control.FOCUS_NONE
	magaza_butonu.pressed.connect(magaza_istendi.emit)
	icerik.add_child(magaza_butonu)
	magaza_noktasi = Control.new()
	magaza_noktasi.name = "MagazaNoktasi"
	magaza_noktasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	magaza_noktasi.visible = false
	magaza_noktasi.draw.connect(_magaza_noktasi_ciz)
	magaza_butonu.add_child(magaza_noktasi)
	gorevler_butonu = Button.new()
	gorevler_butonu.name = "GorevlerButonu"
	gorevler_butonu.focus_mode = Control.FOCUS_NONE
	gorevler_butonu.pressed.connect(gorevler_istendi.emit)
	icerik.add_child(gorevler_butonu)
	gorev_noktasi = Control.new()
	gorev_noktasi.name = "GorevNoktasi"
	gorev_noktasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorev_noktasi.visible = false
	gorev_noktasi.draw.connect(_gorev_noktasi_ciz)
	gorevler_butonu.add_child(gorev_noktasi)
	rush_butonu = Button.new()
	rush_butonu.name = "RushEButonu"
	rush_butonu.focus_mode = Control.FOCUS_NONE
	rush_butonu.visible = _rush_gorunur()
	rush_butonu.pressed.connect(rush_e_istendi.emit)
	icerik.add_child(rush_butonu)
	_dikey_alt_satir = HBoxContainer.new()
	_dikey_alt_satir.name = "AltSatir"
	_dikey_alt_satir.alignment = BoxContainer.ALIGNMENT_CENTER
	kose.add_child(_dikey_alt_satir)
	ipucu.visible = false
	oyna_butonu.pressed.connect(oyna_istendi.emit)
	bolumler_butonu.pressed.connect(bolumler_istendi.emit)
	ayarlar_butonu.pressed.connect(ayarlar_istendi.emit)
	icerik.sort_children.connect(queue_redraw)
	set_process(false)


# BeatShield (Rush E) yalnız şarkı dosyaları varsa ve ayarlardaki beta anahtarı açıksa görünür.
func _rush_gorunur() -> bool:
	return Kayit.beatshield_beta and RushECalar.hazir_mi()


func rush_gorunurlugunu_yenile() -> void:
	rush_butonu.visible = _rush_gorunur()


func goster(en_yuksek: int, mavi_ok_sayisi: int = 0, mavi_rozet_goster: bool = false) -> void:
	_en_yuksek = en_yuksek
	_mavi_ok_sayisi = maxi(mavi_ok_sayisi, 0)
	_mavi_rozet_goster = mavi_rozet_goster
	etkilesim(true)
	rush_butonu.visible = _rush_gorunur()
	gecis_uygula(1.0, Vector2.ZERO)
	_stil_uygula()
	if not _yatay:
		_dikey_yerlestir(_ekran, Yerlesim.ui_taban(_ekran), Yerlesim.ui_taban(_ekran) * 0.03)
	visible = true
	set_process(_mavi_rozet_goster)
	queue_redraw()
	if mavi_rozet != null:
		mavi_rozet.queue_redraw()
	nokta_guncelle()


func gizle() -> void:
	visible = false
	set_process(false)
	etkilesim(true)
	gecis_uygula(1.0, Vector2.ZERO)


func guvenli_alan_uygula(_sol: float, ust: float, sag: float, alt: float) -> void:
	_guvenli_ust = ust
	_guvenli_alt = alt
	_guvenli_sag = sag
	if _ekran.x > 0.0 and _ekran.y > 0.0:
		var taban: float = Yerlesim.ui_taban(_ekran)
		_ayar_yerlestir(_ekran, taban, taban * 0.03)
		if not _yatay:
			_dikey_yerlestir(_ekran, taban, taban * 0.03)
		queue_redraw()


# Skinler/Ayarlar penceresi açıkken menü düğmeleri (yatay sütun ya da dikey düzen) altta görünmesin, dokunulmasın.
func dugmeleri_gizle(gizli: bool) -> void:
	_dugmeler_gizli = gizli
	sutun.visible = _yatay and not gizli
	dikey.visible = not _yatay and not gizli
	ayarlar_butonu.visible = not gizli
	queue_redraw()
	sutun.mouse_filter = Control.MOUSE_FILTER_IGNORE if gizli else _sutun_filtre
	dikey.mouse_filter = Control.MOUSE_FILTER_IGNORE if gizli else _dikey_filtre


func etkilesim(acik: bool) -> void:
	for dugme in [oyna_butonu, bolumler_butonu, magaza_butonu, gorevler_butonu, rush_butonu, ayarlar_butonu]:
		if dugme != null:
			dugme.disabled = not acik


# Toplanacak ödül varsa Görevler düğmesinde, alınabilecek skin varsa Mağaza düğmesinde pembe nokta
# (PLAN.md §41, §44). Mağaza noktası, mağaza görüldükten sonra bakiye artmadan sönük kalır.
func nokta_guncelle() -> void:
	if gorev_noktasi != null:
		var gorev_var: bool = Kayit.toplanacak_var()
		gorev_noktasi.visible = gorev_var
		if gorev_var:
			gorev_noktasi.queue_redraw()
	if magaza_noktasi != null:
		var magaza_var: bool = Kayit.alinabilir_var() and Kayit.mavi_ok > Kayit.magaza_gorulen_bakiye
		magaza_noktasi.visible = magaza_var
		if magaza_var:
			magaza_noktasi.queue_redraw()


func _gorev_noktasi_yerlestir(taban: float) -> void:
	_nokta_yerlestir(gorev_noktasi, gorevler_butonu, taban)


func _magaza_noktasi_yerlestir(taban: float) -> void:
	_nokta_yerlestir(magaza_noktasi, magaza_butonu, taban)


# Pembe nokta düğmenin sağ üst köşesine bağlanır: konteyner yerleşimi değişse de yerinde kalır.
func _nokta_yerlestir(nokta: Control, dugme: Button, taban: float) -> void:
	if nokta == null or dugme == null:
		return
	var boy := maxf(taban * 0.024, 10.0)
	var pay := maxf(taban * 0.010, 4.0)
	nokta.anchor_left = 1.0
	nokta.anchor_right = 1.0
	nokta.anchor_top = 0.0
	nokta.anchor_bottom = 0.0
	nokta.offset_left = -boy - pay
	nokta.offset_right = -pay
	nokta.offset_top = pay
	nokta.offset_bottom = pay + boy


func _gorev_noktasi_ciz() -> void:
	_nokta_ciz(gorev_noktasi)


func _magaza_noktasi_ciz() -> void:
	_nokta_ciz(magaza_noktasi)


func _nokta_ciz(nokta: Control) -> void:
	if nokta == null or not nokta.visible:
		return
	var boyut: Vector2 = nokta.size
	if boyut.x <= 0.0 or boyut.y <= 0.0:
		return
	var merkez := boyut * 0.5
	var yaricap: float = minf(boyut.x, boyut.y) * 0.32
	var renk: Color = Tema.renk("kalp")
	var isima: float = Tema.efekt("isima")
	if isima > 0.0:
		var hale := renk
		hale.a = 0.4 * isima
		Isima.parilti(nokta, merkez, yaricap * 3.0, hale)
	nokta.draw_circle(merkez, yaricap, renk, true, -1.0, true)


# Ekran boyutuna göre sütunu (yatay) ya da dikey düzeni ve tüm boyutları hesaplar.
func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_ekran = ekran
	var m := Yerlesim.menu(ekran)
	_temel_sutun = m["sutun"]
	_yatay = m["yatay"]
	sutun.position = _temel_sutun.position
	sutun.size = _temel_sutun.size
	sutun.visible = _yatay and not _dugmeler_gizli
	dikey.visible = not _yatay and not _dugmeler_gizli
	ipucu.visible = false
	if _yatay:
		_dikey_alt_satir.visible = false
		var sira: Array[Control] = [rekor_baslik, rekor, mavi_rozet, bosluk, oyna_butonu, bolumler_butonu,
			magaza_butonu, gorevler_butonu, rush_butonu]
		for i in sira.size():
			_tasi(sira[i], icerik, i)
	else:
		_dikey_alt_satir.visible = true
		_tasi(rekor_baslik, dikey, 0)
		_tasi(rekor, dikey, 1)
		_tasi(mavi_rozet, dikey, 2)
		_tasi(oyna_butonu, kose, 0)
		_tasi(_dikey_alt_satir, kose, 1)
		_tasi(bolumler_butonu, _dikey_alt_satir, 0)
		_tasi(magaza_butonu, _dikey_alt_satir, 1)
		_tasi(gorevler_butonu, kose, 2)
		_tasi(rush_butonu, kose, 3)
	_tasi(ayarlar_butonu, self, get_child_count())  # Ayarlar sütundan bağımsız, sağ üst köşede.
	var taban := Yerlesim.ui_taban(ekran)
	var pay := taban * 0.03
	_stil_uygula()
	_ayar_yerlestir(ekran, taban, pay)
	if not _yatay:
		_dikey_yerlestir(ekran, taban, pay)
	queue_redraw()


# Dikey: Rekor ve mavi ok rozeti orta üstte, Bölümler ve Ayarlar orta aşağıda.
func _dikey_yerlestir(ekran: Vector2, taban: float, pay: float) -> void:
	var menu_arena := Yerlesim.menu(ekran)
	var arena_yari: float = minf(ekran.x, ekran.y) * float(menu_arena["arena_olcek"]) * 0.5
	var arena_ust: float = float(menu_arena["arena_merkez"].y) - arena_yari
	var arena_alt: float = float(menu_arena["arena_merkez"].y) + arena_yari
	var ust_sinir: float = _guvenli_ust + pay
	var baslik_h: float = maxf(rekor_baslik.get_minimum_size().y, taban * 0.044) if _en_yuksek > 0 else 0.0
	var rekor_h: float = maxf(rekor.get_minimum_size().y, taban * 0.175) if _en_yuksek > 0 else 0.0
	var rozet_boy := _rozet_boyutu(taban)
	var rozet_h: float = rozet_boy.y if _mavi_rozet_goster else 0.0
	var ara_baslik: float = pay * 0.15 if _en_yuksek > 0 else 0.0
	var ara_rozet: float = pay * 0.55 if (_en_yuksek > 0 and _mavi_rozet_goster) else 0.0
	var toplam_ust: float = baslik_h + ara_baslik + rekor_h + ara_rozet + rozet_h
	# Yer dar ve fontun satır yüksekliği büyükse (Exo 2, §48 A) önce aralar daralır; blok arenaya taşmaz.
	var fazla: float = toplam_ust - ((arena_ust - pay * 0.2) - ust_sinir)
	if fazla > 0.0:
		var kisma: float = minf(fazla, ara_rozet * 0.7)
		ara_rozet -= kisma
		fazla -= kisma
		var kisma2: float = minf(fazla, ara_baslik)
		ara_baslik -= kisma2
		toplam_ust = baslik_h + ara_baslik + rekor_h + ara_rozet + rozet_h
	var ust_alan: float = maxf((arena_ust - pay * 0.4) - ust_sinir, toplam_ust)
	var ust_y: float = ust_sinir + maxf((ust_alan - toplam_ust) * 0.45, 0.0)
	if ust_y + toplam_ust > arena_ust - pay * 0.2:
		ust_y = maxf(ust_sinir, arena_ust - pay * 0.2 - toplam_ust)
	if _en_yuksek > 0:
		rekor_baslik.size = Vector2(ekran.x, baslik_h)
		rekor_baslik.position = Vector2(0.0, ust_y)
		rekor.size = Vector2(ekran.x, rekor_h)
		rekor.position = Vector2(0.0, ust_y + baslik_h + ara_baslik)
		ust_y = rekor.position.y + rekor.size.y + ara_rozet
	mavi_rozet.size = rozet_boy
	mavi_rozet.position = Vector2((ekran.x - rozet_boy.x) * 0.5, ust_y)

	kose.size = kose.get_combined_minimum_size()
	var alt_sinir: float = ekran.y - _guvenli_alt - pay * 2.5  # Alt kenardan biraz yukarıda dursun.
	var bos_alan: float = maxf(alt_sinir - (arena_alt + pay * 0.5), kose.size.y)
	var kose_y: float = minf(arena_alt + pay * 0.5 + (bos_alan - kose.size.y) * 0.5, alt_sinir - kose.size.y)
	# Yer yetmezse blok yukarı, arenanın alt yarısına kayar; çekirdek ve kalkanın üstüne çıkmaz.
	kose_y = maxf(kose_y, float(menu_arena["arena_merkez"].y) + arena_yari * DIKEY_ARENA_TABANI)
	kose.position = Vector2((ekran.x - kose.size.x) * 0.5, kose_y)


# Ayarlar ikon tuşu: ekranın sağ üst köşesi, güvenli alan ve pay içinde.
func _ayar_yerlestir(ekran: Vector2, taban: float, pay: float) -> void:
	var kenar := taban * AYAR_TUS
	ayarlar_butonu.size = Vector2(kenar, kenar)
	ayarlar_butonu.position = Vector2(ekran.x - _guvenli_sag - pay - kenar, _guvenli_ust + pay)


# Yatay sütunun tahmini yüksekliği ekranın SUTUN_DOLULUK'unu aşarsa tüm ölçüleri orantılı küçültür.
func _yatay_sutun_olcegi(taban: float, olcu: float) -> float:
	var tahmin := olcu * (0.135 + 3.0 * 0.105 + 6.0 * 0.020 + 0.018)
	if _en_yuksek > 0:
		tahmin += clampf(taban * 0.028, 16.0, 44.0) * 1.4 + clampf(taban * 0.11, 48.0, 160.0) * 1.35
		if _mavi_rozet_goster:
			tahmin += clampf(taban * 0.082, 42.0, 74.0)
	return clampf(_ekran.y * SUTUN_DOLULUK / maxf(tahmin, 1.0), 0.4, 1.0)


func _rozet_boyutu(taban: float) -> Vector2:
	if _yatay:
		return Vector2(clampf(taban * 0.26, 130.0, 240.0), clampf(taban * 0.082, 42.0, 74.0)) * _sutun_olcegi
	return Vector2(clampf(taban * 0.36, 170.0, 340.0), clampf(taban * 0.105, 56.0, 112.0))


# Düğümü (gerekirse) yeni ebeveynine taşır ve sırasını ayarlar; bağlantılar korunur.
func _tasi(dugum: Control, ebeveyn: Control, sira: int) -> void:
	if dugum == null or ebeveyn == null:
		return
	if dugum.get_parent() != ebeveyn:
		dugum.owner = null
		dugum.reparent(ebeveyn, false)
	ebeveyn.move_child(dugum, mini(sira, ebeveyn.get_child_count() - 1))


func gecis_uygula(alfa: float, kayma: Vector2) -> void:
	sutun.modulate.a = alfa
	sutun.position = _temel_sutun.position + kayma
	dikey.modulate.a = alfa
	ayarlar_butonu.modulate.a = alfa
	queue_redraw()


func _process(delta: float) -> void:
	if not visible or mavi_rozet == null or not mavi_rozet.visible:
		set_process(false)
		return
	_anim_t += delta
	mavi_rozet.queue_redraw()


func _stil_uygula() -> void:
	var taban := maxf(Yerlesim.ui_taban(_ekran), 200.0)
	# Dikeyde sütun yok; yazı/buton boyları ölçü tabanından, sütundakine yakın ölçüyle hesaplanır.
	var olcu := maxf(minf(_temel_sutun.size.x, _temel_sutun.size.y), 200.0) if _yatay else taban * DIKEY_OLCU
	_sutun_olcegi = _yatay_sutun_olcegi(taban, olcu) if _yatay else 1.0
	var f := _sutun_olcegi
	olcu *= f
	var rekor_baslik_boy: int = int(clampf(taban * (0.028 if _yatay else 0.042), 16.0, 44.0) * f)
	var rekor_boy: int = int(clampf(taban * (0.11 if _yatay else 0.175), 48.0, 160.0) * f)
	var oyna_boy := int(clampf(olcu * 0.07, 20.0, 36.0)) if _yatay else int(clampf(taban * 0.050, 22.0, 52.0))
	var dugme_boy: int = int(clampf(olcu * 0.055, 16.0, 28.0)) if _yatay else int(clampf(taban * 0.032, 14.0, 34.0))
	var alt_dugme_boy: int = dugme_boy

	_sutun_paneli_stili()
	icerik.add_theme_constant_override("separation", int(olcu * 0.020))
	bosluk.custom_minimum_size = Vector2(0.0, olcu * 0.018)
	var en_siniri: float = _ekran.x * Yerlesim.EN_SINIRI
	var kose_en := 0.0 if _yatay else minf(clampf(taban * KOSE_EN, 260.0, 560.0), en_siniri)
	# Dikeyde butonlar küçülmez: blok ekranın altına yaslanır, gerekirse arenanın alt yarısına taşar
	# (menüdeki arena yalnızca süs; kaydırınca butonlar kalkar).
	var dikey_oyna: float = clampf(taban * OYNA_BOY_DIKEY, 70.0, 150.0)
	var dikey_kose: float = clampf(taban * KOSE_BOY, 60.0, 120.0)
	var dikey_ara: int = int(taban * 0.026)
	oyna_butonu.custom_minimum_size = Vector2(kose_en, olcu * 0.135 if _yatay else dikey_oyna)
	var kose_boy: float = olcu * 0.105 if _yatay else dikey_kose
	var satir_ara: int = int(taban * 0.026)
	var yarim_en: float = 0.0 if _yatay else maxf((kose_en - float(satir_ara)) * 0.5, 120.0)
	bolumler_butonu.custom_minimum_size = Vector2(kose_en if _yatay else yarim_en, kose_boy)
	magaza_butonu.custom_minimum_size = Vector2(kose_en if _yatay else yarim_en, kose_boy)
	gorevler_butonu.custom_minimum_size = Vector2(kose_en if _yatay else kose_en, kose_boy)
	bolumler_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	magaza_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gorevler_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rush_butonu.custom_minimum_size = Vector2(kose_en, kose_boy)
	rush_butonu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dikey_alt_satir.add_theme_constant_override("separation", satir_ara)
	_dikey_alt_satir.custom_minimum_size = Vector2(kose_en, kose_boy)
	kose.add_theme_constant_override("separation", int(olcu * 0.032) if _yatay else dikey_ara)

	if rekor_baslik != null:
		var baslik_ls := LabelSettings.new()
		baslik_ls.font_size = rekor_baslik_boy
		baslik_ls.font_color = Tema.renk("rekor")
		baslik_ls.outline_size = 0
		baslik_ls.shadow_size = 0
		rekor_baslik.label_settings = baslik_ls
		rekor_baslik.text = tr("REKOR").to_upper()
		rekor_baslik.visible = _en_yuksek > 0

	var rekor_ls := LabelSettings.new()
	rekor_ls.font = ArayuzStil.BASLIK_FONTU
	rekor_ls.font_size = rekor_boy
	rekor_ls.font_color = Tema.renk("yazi")
	rekor_ls.outline_size = 0
	rekor_ls.shadow_size = 0
	rekor.label_settings = rekor_ls
	rekor.text = str(_en_yuksek)
	rekor.visible = _en_yuksek > 0

	if mavi_rozet != null:
		var rb := _rozet_boyutu(taban)
		mavi_rozet.custom_minimum_size = rb
		mavi_rozet.visible = _mavi_rozet_goster
		mavi_rozet.queue_redraw()

	ArayuzStil.vurgulu_buton(oyna_butonu, oyna_boy)
	ArayuzStil.buton(bolumler_butonu, dugme_boy)
	ArayuzStil.buton(magaza_butonu, alt_dugme_boy)
	ArayuzStil.buton(gorevler_butonu, alt_dugme_boy)
	ArayuzStil.buton(rush_butonu, alt_dugme_boy)

	oyna_butonu.text = tr("OYNA")
	bolumler_butonu.text = tr("BOLUMLER")
	magaza_butonu.text = tr("MAGAZA")
	gorevler_butonu.text = tr("GOREVLER")
	rush_butonu.text = tr("BEATSHIELD")
	ArayuzStil.ikon_ekle(oyna_butonu, "oyna")
	ArayuzStil.ikon_ekle(bolumler_butonu, "liste")
	ArayuzStil.ikon_ekle(magaza_butonu, "elmas")
	ArayuzStil.ikon_ekle(gorevler_butonu, "tik")
	_gorev_noktasi_yerlestir(taban)
	_magaza_noktasi_yerlestir(taban)
	ArayuzStil.ikon_tusu(ayarlar_butonu, "cark", taban * AYAR_TUS)
	ayarlar_butonu.tooltip_text = tr("AYARLAR")
	ipucu.visible = false
	queue_redraw()


func _draw() -> void:
	if not visible or _dugmeler_gizli or _en_yuksek <= 0 or not rekor.visible:
		return
	var isima: float = Tema.efekt("isima")
	if isima <= 0.0:
		return
	var alfa_kat: float = (sutun.modulate.a if _yatay else dikey.modulate.a) * isima
	if alfa_kat <= 0.01 or rekor.label_settings == null or rekor.size.x <= 1.0 or rekor.size.y <= 1.0:
		return
	var konum: Vector2 = (sutun.position + icerik.position + rekor.position) if _yatay else rekor.position
	var ls: LabelSettings = rekor.label_settings
	var font: Font = ls.font if ls.font != null else ArayuzStil.BASLIK_FONTU
	var boyut: int = ls.font_size
	var neon: Color = Tema.renk("rekor")
	var merkez: Vector2 = konum + rekor.size * 0.5
	Isima.parilti(self, merkez, maxf(float(boyut) * 1.45, 48.0), Color(neon.r, neon.g, neon.b, 0.22 * alfa_kat))
	var paragraf := TextParagraph.new()
	paragraf.alignment = HORIZONTAL_ALIGNMENT_CENTER
	paragraf.width = rekor.size.x
	paragraf.add_string(rekor.text, font, boyut)
	var metin_boy: Vector2 = paragraf.get_size()
	var temel: Vector2 = konum + Vector2(0.0, (rekor.size.y - metin_boy.y) * 0.5)
	var halkalar: Array[Dictionary] = [
		{ "r": maxf(float(boyut) * 0.032, 1.8), "n": 8, "faz": 0.0, "a": 0.16 },
		{ "r": maxf(float(boyut) * 0.075, 3.6), "n": 8, "faz": PI / 8.0, "a": 0.08 },
		{ "r": maxf(float(boyut) * 0.135, 6.2), "n": 12, "faz": 0.0, "a": 0.035 },
	]
	for h: Dictionary in halkalar:
		var r: float = float(h["r"])
		var n: int = int(h["n"])
		var faz: float = float(h["faz"])
		var c := Color(neon.r, neon.g, neon.b, clampf(float(h["a"]) * alfa_kat, 0.0, 1.0))
		for i in n:
			var aci: float = faz + TAU * float(i) / float(n)
			paragraf.draw(get_canvas_item(), temel + Vector2.from_angle(aci) * r, c)


func _mavi_rozet_ciz() -> void:
	if mavi_rozet == null or not mavi_rozet.visible:
		return
	var r_boy: Vector2 = mavi_rozet.size
	if r_boy.x <= 4.0 or r_boy.y <= 4.0:
		return
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var isima: float = Tema.efekt("isima")
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = maxi(roundi(r_boy.y * 0.52), 15)
	var metin: String = str(_mavi_ok_sayisi)
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = r_boy.y * 0.72
	var ara: float = maxf(r_boy.y * 0.22, 6.0)
	var ic_en: float = ikon_boy + ara + olcu.x
	var kapsul_en: float = clampf(ic_en + r_boy.y * 0.75, r_boy.y * 2.0, r_boy.x)
	var kapsul_x: float = (r_boy.x - kapsul_en) * 0.5
	var kapsul := Rect2(kapsul_x, 0.0, kapsul_en, r_boy.y)

	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(ana.r, ana.g, ana.b, 0.14)
	kutu.border_color = Color(ana.r, ana.g, ana.b, 0.65)
	kutu.set_border_width_all(2)
	kutu.set_corner_radius_all(int(r_boy.y * 0.5))
	if isima > 0.0:
		Isima.parilti(mavi_rozet, kapsul.get_center(), kapsul_en * 0.55, Color(parilti.r, parilti.g, parilti.b, 0.25 * isima))
	mavi_rozet.draw_style_box(kutu, kapsul)

	var bas_x: float = kapsul.position.x + (kapsul.size.x - ic_en) * 0.5
	var cy: float = r_boy.y * 0.5
	MaviOkCizim.ikon_ciz(mavi_rozet, Vector2(bas_x + ikon_boy * 0.5, cy), ikon_boy, _anim_t, 1.0)
	var baseline_y: float = cy + font.get_ascent(yazi_boy) * 0.36
	mavi_rozet.draw_string(font, Vector2(bas_x + ikon_boy + ara, baseline_y), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, cekirdek)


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

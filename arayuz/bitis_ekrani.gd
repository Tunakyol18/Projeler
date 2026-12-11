extends Control

# Panelsiz sinematik Oyun Bitti ve bölüm sonu ekranı (Seçenek C): kenar vinyeti, dev eğik
# başlık, yatay neon şerit, durum sözleri, yeni rekorda "BAM!" ezme animasyonu, sağ alt köşede
# ağlayan eski rekor ve nadir ücretsiz devam butonu.

signal tekrar_istendi
signal menu_istendi
signal devam_et_istendi
signal mavi_devam_istendi

const ACILIS_SURESI: float = 0.35
const BASLIK_EGIM: float = 0.18
const BASLIK_HARF_ARALIGI: float = 0.08
const SERIT_ACILIS_SURESI: float = 0.32
const BAM_BEKLEME: float = 0.24
const BAM_DUSUS_SURESI: float = 0.22
const BAM_SARSINTI_SURESI: float = 0.18
const BAM_FLAS_SURESI: float = 0.24
const BAM_PARCACIK_SAYISI: int = 18
const DAMLA_SAYISI: int = 5
const DAMLA_DONGU: float = 1.35
const KART_EN := 0.80  # Görev kartının en çok eni (kısa kenar oranı).

@onready var ust_kutu: VBoxContainer = $UstKutu
@onready var baslik: Label = $UstKutu/Baslik
@onready var skor_basligi: Label = $UstKutu/SkorBasligi
@onready var skor_satiri: BoxContainer = $UstKutu/SkorSatiri
@onready var skor_degeri: Label = $UstKutu/SkorSatiri/SkorDegeri
@onready var rekor: Label = $UstKutu/SkorSatiri/Rekor
@onready var yeni_rekor: Label = $UstKutu/YeniRekor
@onready var soz: Label = $UstKutu/Soz
@onready var butonlar: BoxContainer = $Butonlar
@onready var tekrar_butonu: Button = $Butonlar/Tekrar
@onready var menu_butonu: Button = $Butonlar/Menu

var _bolum_modu: bool = false
var _tur: String = "normal"
var _ucretsiz_devam: bool = false
var _mavi_devam_maliyet: int = 0
var _mavi_ok_stok: int = 0
var _aglayan_rekor: bool = false
var mavi_devam_butonu: Button
var _alt_satir: HBoxContainer
# Görev satırı (PLAN.md §41): "Sıradaki: <ad>", ilerleme çubuğu, "N kaldı", "+ödül".
var siradaki_kutu: PanelContainer     # Görev kartı.
var siradaki_baslik: Label            # "Sıradaki görev" küçük üst yazı.
var siradaki_etiket: Label            # Kademenin adı.
var siradaki_aciklama: Label
var siradaki_alt: HBoxContainer
var siradaki_cubuk: IlerlemeCubugu
var siradaki_kalan: Label
var siradaki_rozet: OdulRozeti
var basarim_etiket: Label  # Bölüm zaferinde yeni açılan başarımlar.
var _dugme_yazi_boyu: int = 20
var _eski_rekor: int = 0
var _ekran: Vector2 = Vector2(1280.0, 800.0)
var _ust_temel_konum: Vector2 = Vector2.ZERO
var _butonlar_alani: Rect2 = Rect2()
var _aglayan_alani: Rect2 = Rect2()
var _guvenli_sag: float = 0.0
var _guvenli_alt: float = 0.0

var _acilis_tween: Tween
var _serit_tween: Tween
var _bam_tween: Tween
var _soz_tween: Tween
var _serit_orani: float = 1.0
var _anim_t: float = 0.0
var _skor_yazi_boyu: int = 48

# "BAM!" yeni rekor ezme animasyonu durumu.
var _bam_aktif: bool = false
var _bam_dusuyor: bool = false
var _bam_carpti: bool = false
var _bam_ilerleme: float = 0.0
var _bam_hedef_skor: int = 0
var _bam_flas: float = 0.0
var _bam_sarsinti_sure: float = 0.0
var _bam_parcaciklar: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func durum_renk_anahtari(tur: String) -> String:
	match tur:
		"rekor":
			return "siradaki_ok_2"
		"yakin":
			return "siradaki_ok_3"
		"erken":
			return "kalkan"
		"tamam":
			return "siradaki_ok_1"
		_:
			return "kalp"


static func durum_rengi(tur: String) -> Color:
	return Tema.renk(durum_renk_anahtari(tur))


# Sağ alt köşede ağlayan eski rekor kutusu: güvenli alana saygılı ve butonlarla çakışmaz.
static func aglayan_alan(ekran: Vector2, butonlar_kutusu: Rect2,
		guvenli_sag: float = 0.0, guvenli_alt: float = 0.0) -> Rect2:
	var s: float = minf(ekran.x, ekran.y)
	var kenar: float = maxf(s * 0.032, 12.0)
	var pay: float = maxf(s * 0.016, 8.0)
	var en: float = clampf(s * 0.22, 96.0, 240.0)
	var boy: float = clampf(s * 0.13, 64.0, 148.0)
	var max_x: float = ekran.x - guvenli_sag - kenar
	var max_y: float = ekran.y - guvenli_alt - kenar
	var aday := Rect2(max_x - en, max_y - boy, en, boy)
	var yasak: Rect2 = butonlar_kutusu.grow(pay)
	if aday.intersects(yasak):
		# Önce butonların altına sığıyor mu kontrol et.
		var alt_y: float = butonlar_kutusu.end.y + pay
		if alt_y + boy <= ekran.y - guvenli_alt - kenar * 0.5:
			aday.position.y = alt_y
		else:
			# Sığmıyorsa butonların sağına yerleş, gerekirse eni daralt.
			var sag_x: float = butonlar_kutusu.end.x + pay
			var kalan_en: float = max_x - sag_x
			if kalan_en >= 48.0:
				aday.position.x = sag_x
				aday.size.x = minf(en, kalan_en)
			else:
				# Son çare: sol üst/alt boşluk veya butonların üstü-sağı.
				aday.position.y = maxf(kenar, butonlar_kutusu.position.y - pay - boy)
	aday.position.x = clampf(aday.position.x, kenar, maxf(kenar, max_x - aday.size.x))
	aday.position.y = clampf(aday.position.y, kenar, maxf(kenar, max_y - aday.size.y))
	return aday


func _ready() -> void:
	_rng.randomize()
	mavi_devam_butonu = Button.new()
	mavi_devam_butonu.name = "MaviDevam"
	mavi_devam_butonu.focus_mode = Control.FOCUS_NONE
	mavi_devam_butonu.visible = false
	mavi_devam_butonu.pressed.connect(mavi_devam_istendi.emit)
	mavi_devam_butonu.draw.connect(_mavi_buton_ciz)
	butonlar.add_child(mavi_devam_butonu)
	_alt_satir = HBoxContainer.new()
	_alt_satir.name = "AltSatir"
	_alt_satir.alignment = BoxContainer.ALIGNMENT_CENTER
	_alt_satir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alt_satir.visible = false
	butonlar.add_child(_alt_satir)
	tekrar_butonu.pressed.connect(_ana_buton_basildi)
	menu_butonu.pressed.connect(menu_istendi.emit)
	_gorev_satirlarini_kur()
	ust_kutu.sort_children.connect(queue_redraw)
	visible = false
	set_process(false)


func bam_aktif_mi() -> bool:
	return _bam_aktif


func aktif_tur() -> String:
	return _tur


func guvenli_alan_uygula(_sol: float, _ust: float, sag: float, alt: float) -> void:
	_guvenli_sag = sag
	_guvenli_alt = alt
	_aglayan_alani = aglayan_alan(_ekran, _butonlar_alani, _guvenli_sag, _guvenli_alt)
	if visible:
		queue_redraw()


# Görev kartı kodla kurulur (PLAN.md §41): skorun altında bu oyunda ilerleyebilecek görevlerden
# rastgele biri; üstte "Sıradaki görev" + kademe adı ve sağda ödül (mavi ok), altında açıklama ve
# kademeli çubuk + kalan. Bölüm zaferinde "Başarım açıldı" satırı.
func _gorev_satirlarini_kur() -> void:
	siradaki_kutu = PanelContainer.new()
	siradaki_kutu.name = "SiradakiGorev"
	siradaki_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siradaki_kutu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	siradaki_kutu.visible = false
	ust_kutu.add_child(siradaki_kutu)
	ust_kutu.move_child(siradaki_kutu, skor_satiri.get_index() + 1)

	var ic := VBoxContainer.new()
	ic.name = "Ic"
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siradaki_kutu.add_child(ic)
	var ust := HBoxContainer.new()
	ust.name = "Ust"
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(ust)
	var adlar := VBoxContainer.new()
	adlar.name = "Adlar"
	adlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	adlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adlar.add_theme_constant_override("separation", 0)
	ust.add_child(adlar)
	siradaki_baslik = Label.new()
	siradaki_baslik.name = "Baslik"
	siradaki_baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	adlar.add_child(siradaki_baslik)
	siradaki_etiket = Label.new()
	siradaki_etiket.name = "Etiket"
	siradaki_etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	adlar.add_child(siradaki_etiket)
	siradaki_rozet = OdulRozeti.new()
	siradaki_rozet.name = "Rozet"
	siradaki_rozet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ust.add_child(siradaki_rozet)

	siradaki_aciklama = Label.new()
	siradaki_aciklama.name = "Aciklama"
	siradaki_aciklama.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siradaki_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ic.add_child(siradaki_aciklama)

	siradaki_alt = HBoxContainer.new()
	siradaki_alt.name = "Alt"
	siradaki_alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(siradaki_alt)
	siradaki_cubuk = IlerlemeCubugu.new()
	siradaki_cubuk.name = "Cubuk"
	siradaki_cubuk.custom_minimum_size = Vector2(0.0, 6.0)
	siradaki_cubuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	siradaki_cubuk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	siradaki_alt.add_child(siradaki_cubuk)
	siradaki_kalan = Label.new()
	siradaki_kalan.name = "Kalan"
	siradaki_kalan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siradaki_alt.add_child(siradaki_kalan)

	basarim_etiket = Label.new()
	basarim_etiket.name = "BasarimAcildi"
	basarim_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	basarim_etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	basarim_etiket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	basarim_etiket.visible = false
	ust_kutu.add_child(basarim_etiket)


# Verilen görevi kartta gösterir; boş id kartı gizler.
func _siradaki_gorevi_goster(id: String) -> void:
	var tanim := Gorevler.bul(id)
	if id.is_empty() or tanim.is_empty():
		siradaki_kutu.visible = false
		return
	var simdiki: int = Gorevler.ilerleme(id, Kayit.gorev_sayaclari)
	var hedef: int = maxi(int(tanim["hedef"]), 1)
	var kademeler: Array[String] = Gorevler.grup_kademeleri(String(tanim["sayac"]))
	siradaki_baslik.text = tr("SIRADAKI_GOREV")
	siradaki_etiket.text = tr(Gorevler.ceviri_ad(id))
	siradaki_aciklama.text = tr(Gorevler.ceviri_aciklama(id))
	siradaki_cubuk.oran = float(simdiki) / float(hedef)
	siradaki_cubuk.kademe_sayisi = maxi(kademeler.size(), 1)
	siradaki_cubuk.biten = maxi(kademeler.find(id), 0)
	siradaki_kalan.text = tr("KALAN") % maxi(hedef - simdiki, 0)
	siradaki_rozet.ayarla(tanim)
	siradaki_kutu.visible = true


# Kart: üst kutunun enini aşmaz, kısa kenara göre en çok KART_EN; köşeli, kenarlı yarı saydam zemin.
func _siradaki_kart_yerlesimi(ust_en: float, s: float) -> void:
	var en: float = minf(ust_en, s * KART_EN)
	var kutu := StyleBoxFlat.new()
	var zemin := Tema.renk("arka_plan_ic")
	zemin.a = 0.72
	kutu.bg_color = zemin
	var kenar := Tema.renk("dugme")
	kenar.a = 0.55
	kutu.border_color = kenar
	kutu.set_border_width_all(maxi(1, roundi(s * 0.0025)))
	kutu.set_corner_radius_all(maxi(6, roundi(s * 0.022)))
	kutu.anti_aliasing = true
	kutu.content_margin_left = s * 0.024
	kutu.content_margin_right = s * 0.024
	kutu.content_margin_top = s * 0.012
	kutu.content_margin_bottom = s * 0.014
	siradaki_kutu.add_theme_stylebox_override("panel", kutu)
	siradaki_kutu.custom_minimum_size = Vector2(en, 0.0)
	var ic_en: float = maxf(en - s * 0.048, 0.0)
	siradaki_aciklama.custom_minimum_size = Vector2(ic_en, 0.0)
	siradaki_kutu.get_node("Ic").add_theme_constant_override("separation", int(s * 0.005))
	siradaki_kutu.get_node("Ic/Ust").add_theme_constant_override("separation", int(s * 0.020))
	siradaki_alt.add_theme_constant_override("separation", int(s * 0.014))
	siradaki_cubuk.custom_minimum_size = Vector2(0.0, maxf(s * 0.010, 4.0))


# Bölüm zaferinde yeni açılan başarımlar: her biri ayrı satırda (Patron da açıldıysa iki satır).
func _basarimlari_goster(basarimlar: Array[String]) -> void:
	var metinler: Array[String] = []
	for id: String in basarimlar:
		metinler.append("%s: %s" % [tr("BASARIM_ACILDI"), tr(Gorevler.ceviri_ad(id))])
	basarim_etiket.text = "\n".join(metinler)
	basarim_etiket.visible = not metinler.is_empty()


# secenekler: { "tur": String, "eski_rekor": int, "soz_metni": String,
#               "ucretsiz_devam": bool, "aglayan_rekor": bool, "siradaki_gorev": String }
# 3 parametreli eski çağrılarla tam geriye dönük uyumlu.
func goster(skor: int, en_yuksek: int, yeni_mi: bool, secenekler: Dictionary = {}) -> void:
	_animasyonlari_durdur()
	_bolum_modu = false
	_tur = String(secenekler.get("tur", "rekor" if yeni_mi else "normal"))
	_eski_rekor = int(secenekler.get("eski_rekor", 0 if yeni_mi else en_yuksek))
	_ucretsiz_devam = bool(secenekler.get("ucretsiz_devam", false))
	_mavi_devam_maliyet = 0 if _ucretsiz_devam else maxi(int(secenekler.get("mavi_devam_maliyet", 0)), 0)
	_mavi_ok_stok = maxi(int(secenekler.get("mavi_ok_stok", 0)), 0)
	_aglayan_rekor = bool(secenekler.get("aglayan_rekor", false)) and _eski_rekor > 0
	var soz_metni: String = String(secenekler.get("soz_metni", ""))

	baslik.text = _baslik_metni(_tur)
	skor_basligi.text = tr("SKOR")
	skor_basligi.visible = false
	yeni_rekor.visible = false

	_bam_aktif = yeni_mi and _eski_rekor > 0
	_bam_dusuyor = false
	_bam_carpti = not is_inside_tree()
	_bam_ilerleme = 0.0
	_bam_hedef_skor = skor
	_bam_flas = 0.0
	_bam_sarsinti_sure = 0.0
	_bam_parcaciklar.clear()

	if _bam_aktif:
		# Yeni rekorda sabit eski rekor satırı yok; yeni skor eskinin üstüne BAM! diye düşer.
		rekor.visible = false
		skor_degeri.text = str(_eski_rekor) if is_inside_tree() else str(skor)
	else:
		skor_degeri.text = str(skor)
		rekor.text = "%s %d" % [tr("REKOR"), en_yuksek]
		rekor.visible = not yeni_mi

	soz.text = soz_metni
	soz.visible = not soz_metni.is_empty()
	_siradaki_gorevi_goster(String(secenekler.get("siradaki_gorev", "")))
	basarim_etiket.visible = false
	tekrar_butonu.text = tr("DEVAM") if _ucretsiz_devam else tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	var ekran: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(ekran)
	_ac()


# Bölüm sonu: seviye 0 tabanlı; seviye == seviye_sayisi() boss demek. zafer true ise bölüm
# tamamlandı; devam_maliyet yalnızca kaybedişte mavi devam düğmesini açar. basarimlar doluysa
# açılan başarımlar yazılır (PLAN.md §41).
func bolum_goster(saldiri_metni: String, seviye: int, seviye_sayisi: int, zafer: bool,
		devam_maliyet: int, mavi_ok_stok: int, basarimlar: Array[String] = []) -> void:
	_animasyonlari_durdur()
	_bolum_modu = true
	_tur = "tamam" if zafer else "normal"
	_ucretsiz_devam = false
	_mavi_ok_stok = maxi(mavi_ok_stok, 0)
	# Yetersiz stokta düğme gizlenir (ana oyundaki davranışla aynı); tıklama yine de harcamaz.
	_mavi_devam_maliyet = 0 if zafer else (maxi(devam_maliyet, 0) if _mavi_ok_stok >= devam_maliyet else 0)
	_aglayan_rekor = false
	_eski_rekor = 0
	_bam_aktif = false
	_bam_dusuyor = false
	_bam_carpti = false
	_bam_parcaciklar.clear()

	baslik.text = saldiri_metni
	skor_basligi.text = tr("ULASILAN_SEVIYE")
	skor_basligi.visible = true
	skor_degeri.text = tr("BOSS") if seviye >= seviye_sayisi else "%d/%d" % [seviye + 1, seviye_sayisi]
	rekor.text = ""
	rekor.visible = false
	yeni_rekor.text = tr("ZAFER")
	yeni_rekor.visible = zafer
	soz.text = ""
	soz.visible = false
	siradaki_kutu.visible = false
	_basarimlari_goster(basarimlar)
	tekrar_butonu.text = tr("YENIDEN") if zafer else tr("BASTAN_BASLA")
	menu_butonu.text = tr("BOLUMLER")
	var ekran: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(ekran)
	_ac()


func yerlesimi_uygula(ekran: Vector2) -> void:
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
	_ekran = ekran
	var b: Dictionary = Yerlesim.bitis(ekran)
	var ust: Rect2 = b["ust"]
	var alt: Rect2 = b["butonlar"]
	var yatay: bool = b["yatay"]
	var dugme: Vector2 = b["dugme"]
	var aralik: float = b["aralik"]
	var yazi: Dictionary = b["yazi"]
	var s: float = Yerlesim.ui_taban(ekran)  # Ölçü tabanı: uzun telefonda yazı/aralıklar büyür.

	_ust_temel_konum = ust.position

	ust_kutu.position = _ust_temel_konum
	ust_kutu.size = ust.size
	ust_kutu.add_theme_constant_override("separation", int(s * (0.008 if yatay else 0.015)))

	skor_satiri.vertical = not yatay or _bolum_modu
	skor_satiri.add_theme_constant_override("separation", int(s * (0.05 if not skor_satiri.vertical else 0.012)))
	rekor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if _bolum_modu else TextServer.AUTOWRAP_OFF
	# İlk açılışta (henüz hiç sıralanmamışken) satır kaydırmalı etiketler 0 genişlikte
	# harf harf kırılıp üst kutuyu patlatmasın diye genişlik önceden verilir.
	soz.custom_minimum_size = Vector2(ust.size.x, 0.0)
	soz.size = Vector2(ust.size.x, 0.0)
	_siradaki_kart_yerlesimi(ust.size.x, s)
	basarim_etiket.custom_minimum_size = Vector2(ust.size.x, 0.0)
	rekor.custom_minimum_size = Vector2(ust.size.x, 0.0) if _bolum_modu else Vector2.ZERO
	if _bolum_modu:
		rekor.size = Vector2(ust.size.x, 0.0)

	var renk_anahtari: String = durum_renk_anahtari(_tur)
	var temel_skor_boy: int = int(yazi["skor"])
	if yatay and soz.visible:
		temel_skor_boy = maxi(int(float(temel_skor_boy) * 0.84), 28)
	var temel_baslik_boy: int = int(yazi["baslik"])
	var temel_kucuk_boy: int = int(yazi["kucuk"])
	var temel_soz_boy: int = maxi(int(float(temel_kucuk_boy) * 0.96), 14)
	var temel_ayirim: int = int(s * (0.008 if yatay else 0.015))
	var olcek: float = 1.0
	for _deneme in 2:
		ust_kutu.add_theme_constant_override("separation", maxi(int(float(temel_ayirim) * olcek), 2))
		_ust_yazi_stillerini_uygula(
			maxi(int(float(temel_baslik_boy) * olcek), 16),
			maxi(int(float(temel_skor_boy) * olcek), 22),
			maxi(int(float(temel_kucuk_boy) * olcek), 12),
			maxi(int(float(temel_soz_boy) * olcek), 12),
			renk_anahtari
		)
		var gereken: float = ust_kutu.get_combined_minimum_size().y
		if ust.size.y <= 0.0 or gereken <= ust.size.y:
			break
		olcek = clampf(olcek * (ust.size.y / gereken) * 0.95, 0.45, 0.98)
	ust_kutu.position = _ust_temel_konum
	ust_kutu.size = ust.size

	var dugme_yazi: int = maxi(int(float(yazi["kucuk"]) * 1.05), 16)
	_dugme_yazi_boyu = dugme_yazi
	var mavi_acik: bool = _mavi_devam_maliyet > 0 and not _ucretsiz_devam
	var etkin_alt: Rect2 = alt
	butonlar.vertical = not yatay
	butonlar.add_theme_constant_override("separation", int(aralik))
	if mavi_acik and mavi_devam_butonu != null:
		mavi_devam_butonu.visible = true
		mavi_devam_butonu.text = ""
		_mavi_buton_stili(dugme_yazi)
		ArayuzStil.buton(tekrar_butonu, dugme_yazi)
		ArayuzStil.buton(menu_butonu, dugme_yazi)
		if yatay:
			_alt_satir.visible = false
			_tasi(mavi_devam_butonu, butonlar, 0)
			_tasi(tekrar_butonu, butonlar, 1)
			_tasi(menu_butonu, butonlar, 2)
			var kenar_pay: float = Yerlesim.BITIS_KENAR * s
			var en3: float = minf(dugme.x, (ekran.x - kenar_pay * 2.0 - aralik * 2.0) / 3.0)
			var b3_en: float = en3 * 3.0 + aralik * 2.0
			etkin_alt = Rect2((ekran.x - b3_en) * 0.5, alt.position.y, b3_en, dugme.y)
			mavi_devam_butonu.custom_minimum_size = Vector2(en3, dugme.y)
			tekrar_butonu.custom_minimum_size = Vector2(en3, dugme.y)
			menu_butonu.custom_minimum_size = Vector2(en3, dugme.y)
		else:
			_alt_satir.visible = true
			_alt_satir.add_theme_constant_override("separation", int(aralik))
			_tasi(mavi_devam_butonu, butonlar, 0)
			_tasi(_alt_satir, butonlar, 1)
			_tasi(tekrar_butonu, _alt_satir, 0)
			_tasi(menu_butonu, _alt_satir, 1)
			var ikincil_en: float = maxf((dugme.x - aralik) * 0.5, 64.0)
			var ikincil_boy: float = dugme.y * 0.88
			mavi_devam_butonu.custom_minimum_size = dugme
			tekrar_butonu.custom_minimum_size = Vector2(ikincil_en, ikincil_boy)
			menu_butonu.custom_minimum_size = Vector2(ikincil_en, ikincil_boy)
	else:
		if mavi_devam_butonu != null:
			mavi_devam_butonu.visible = false
		if _alt_satir != null:
			_alt_satir.visible = false
		_tasi(tekrar_butonu, butonlar, 0)
		_tasi(menu_butonu, butonlar, 1)
		tekrar_butonu.custom_minimum_size = dugme
		menu_butonu.custom_minimum_size = dugme
		ArayuzStil.vurgulu_buton(tekrar_butonu, dugme_yazi)
		ArayuzStil.buton(menu_butonu, dugme_yazi)

	butonlar.position = etkin_alt.position
	butonlar.size = etkin_alt.size
	_butonlar_alani = etkin_alt
	_aglayan_alani = aglayan_alan(ekran, etkin_alt, _guvenli_sag, _guvenli_alt)
	if mavi_devam_butonu != null and mavi_devam_butonu.visible:
		mavi_devam_butonu.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_anim_t += delta
	var yeniden_ciz: bool = _aglayan_rekor or _bam_dusuyor or _mavi_devam_maliyet > 0 or (_soz_tween != null and _soz_tween.is_running()) or (_bam_tween != null and _bam_tween.is_running())
	if _bam_flas > 0.0:
		_bam_flas = maxf(0.0, _bam_flas - delta / BAM_FLAS_SURESI)
		yeniden_ciz = true
	if _bam_sarsinti_sure > 0.0:
		_bam_sarsinti_sure = maxf(0.0, _bam_sarsinti_sure - delta)
		var oran: float = _bam_sarsinti_sure / BAM_SARSINTI_SURESI
		var s: float = minf(_ekran.x, _ekran.y)
		var genlik: float = s * 0.011 * oran * oran
		ust_kutu.position = _ust_temel_konum + Vector2.from_angle(_rng.randf() * TAU) * genlik
		if _bam_sarsinti_sure <= 0.0:
			ust_kutu.position = _ust_temel_konum
		yeniden_ciz = true
	if not _bam_parcaciklar.is_empty():
		var yercekimi: float = minf(_ekran.x, _ekran.y) * 1.4
		for i in range(_bam_parcaciklar.size() - 1, -1, -1):
			var p: Dictionary = _bam_parcaciklar[i]
			p["omur"] = float(p["omur"]) - delta
			if float(p["omur"]) <= 0.0:
				_bam_parcaciklar.remove_at(i)
				continue
			var hiz: Vector2 = p["hiz"]
			hiz.y += yercekimi * delta
			p["hiz"] = hiz
			p["konum"] = Vector2(p["konum"]) + hiz * delta
		yeniden_ciz = true
	if yeniden_ciz:
		if mavi_devam_butonu != null and mavi_devam_butonu.visible:
			mavi_devam_butonu.queue_redraw()
		queue_redraw()


func _draw() -> void:
	if not visible or _ekran.x <= 0.0 or _ekran.y <= 0.0:
		return
	var s: float = minf(_ekran.x, _ekran.y)
	var isima: float = Tema.efekt("isima")
	var renk: Color = durum_rengi(_tur)
	_vinyet_ciz()
	_yazi_pariltisi_ciz(s, isima)
	_serit_ciz(s, renk, isima)
	if _bam_aktif:
		_bam_ciz(s, renk, isima)
	if _aglayan_rekor and _eski_rekor > 0:
		_aglayan_ciz(s)
	if _mavi_devam_maliyet > 0 and not _ucretsiz_devam:
		_mavi_stok_ciz(s)


func gizle() -> void:
	_animasyonlari_durdur()
	_bam_aktif = false
	_bam_dusuyor = false
	_bam_flas = 0.0
	_bam_sarsinti_sure = 0.0
	_bam_parcaciklar.clear()
	_aglayan_rekor = false
	_mavi_devam_maliyet = 0
	_mavi_ok_stok = 0
	if mavi_devam_butonu != null:
		mavi_devam_butonu.visible = false
	ust_kutu.position = _ust_temel_konum
	skor_degeri.scale = Vector2.ONE
	modulate.a = 1.0
	visible = false
	set_process(false)


func _ana_buton_basildi() -> void:
	if _ucretsiz_devam:
		devam_et_istendi.emit()
	else:
		tekrar_istendi.emit()


func _tasi(dugum: Control, ebeveyn: Control, sira: int) -> void:
	if dugum == null or ebeveyn == null:
		return
	if dugum.get_parent() != ebeveyn:
		dugum.owner = null
		dugum.reparent(ebeveyn, false)
	ebeveyn.move_child(dugum, mini(sira, ebeveyn.get_child_count() - 1))


static func mavi_buton_olcek(toplam_en: float, buton_eni: float) -> float:
	var azami: float = buton_eni * 0.88
	if toplam_en <= azami or toplam_en <= 0.0 or azami <= 0.0:
		return 1.0
	return clampf(azami / toplam_en, 0.55, 1.0)


func _mavi_buton_stili(yazi_boyu: int) -> void:
	if mavi_devam_butonu == null:
		return
	ArayuzStil.buton(mavi_devam_butonu, yazi_boyu)
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	# Diğer tuşlarla aynı kapsül: ArayuzStil._kutu köşe, kenar kalınlığı ve parlamayı verir.
	var normal: StyleBoxFlat = ArayuzStil._kutu(cekirdek, 1.0, yazi_boyu, ana.lerp(parilti, 0.35))
	var basili: StyleBoxFlat = ArayuzStil._kutu(cekirdek, 1.0, yazi_boyu, parilti.lerp(ana, 0.35))
	mavi_devam_butonu.add_theme_stylebox_override("normal", normal)
	mavi_devam_butonu.add_theme_stylebox_override("hover", normal)
	mavi_devam_butonu.add_theme_stylebox_override("pressed", basili)
	# Dokunmatikte basılı kalan tuşta hover_pressed devreye girer; orada da mavi kalsın.
	mavi_devam_butonu.add_theme_stylebox_override("hover_pressed", basili)
	mavi_devam_butonu.add_theme_font_override("font", ArayuzStil.BASLIK_FONTU)
	mavi_devam_butonu.add_theme_font_size_override("font_size", yazi_boyu)


func _mavi_buton_ciz() -> void:
	if mavi_devam_butonu == null or not mavi_devam_butonu.visible or _mavi_devam_maliyet <= 0:
		return
	var b_boy: Vector2 = mavi_devam_butonu.size
	if b_boy.x <= 4.0 or b_boy.y <= 4.0:
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = maxi(mini(_dugme_yazi_boyu, roundi(b_boy.y * 0.44)), 14)
	var sol_metin: String = tr("DEVAM")
	var sag_metin: String = "×%d" % _mavi_devam_maliyet
	var sol_olcu: Vector2 = font.get_string_size(sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var sag_olcu: Vector2 = font.get_string_size(sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = minf(b_boy.y * 0.56, float(yazi_boy) * 1.45)
	var ara: float = maxf(b_boy.y * 0.16, 6.0)
	var toplam_en: float = sol_olcu.x + ara + ikon_boy + ara * 0.45 + sag_olcu.x
	var olcek: float = mavi_buton_olcek(toplam_en, b_boy.x)
	if olcek < 1.0:
		yazi_boy = maxi(roundi(float(yazi_boy) * olcek), 11)
		sol_olcu = font.get_string_size(sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
		sag_olcu = font.get_string_size(sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
		ikon_boy *= olcek
		ara *= olcek
		toplam_en = sol_olcu.x + ara + ikon_boy + ara * 0.45 + sag_olcu.x
	var bas_x: float = (b_boy.x - toplam_en) * 0.5
	var cy: float = b_boy.y * 0.5
	var baseline_y: float = cy + font.get_ascent(yazi_boy) * 0.36
	var yazi_renk: Color = Tema.renk("yazi")
	mavi_devam_butonu.draw_string(font, Vector2(bas_x, baseline_y), sol_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_renk)
	var ikon_x: float = bas_x + sol_olcu.x + ara + ikon_boy * 0.5
	MaviOkCizim.ikon_ciz(mavi_devam_butonu, Vector2(ikon_x, cy), ikon_boy, _anim_t, 1.0)
	var sag_x: float = ikon_x + ikon_boy * 0.5 + ara * 0.45
	mavi_devam_butonu.draw_string(font, Vector2(sag_x, baseline_y), sag_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, Tema.renk("mavi_ok_cekirdek"))


func _mavi_stok_ciz(s: float) -> void:
	if _butonlar_alani.size.x <= 0.0:
		return
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = maxi(roundi(s * 0.032), 14)
	var metin: String = str(_mavi_ok_stok)
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = float(yazi_boy) * 1.35
	var ara: float = maxf(s * 0.01, 4.0)
	var toplam_en: float = ikon_boy + ara + olcu.x
	var cy: float = _butonlar_alani.position.y - maxf(s * 0.034, 18.0)
	var bas_x: float = _butonlar_alani.position.x + (_butonlar_alani.size.x - toplam_en) * 0.5
	MaviOkCizim.ikon_ciz(self, Vector2(bas_x + ikon_boy * 0.5, cy), ikon_boy, _anim_t, 0.92)
	var baseline_y: float = cy + font.get_ascent(yazi_boy) * 0.36
	var renk: Color = Tema.renk("mavi_ok_cekirdek")
	renk.a = 0.92
	draw_string(font, Vector2(bas_x + ikon_boy + ara, baseline_y), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, renk)


func _baslik_metni(tur: String) -> String:
	match tur:
		"rekor":
			return tr("YENI_REKOR")
		"yakin":
			return tr("KIL_PAYI")
		_:
			return tr("OYUN_BITTI")


func _baslik_stili_uygula(boyut: int, renk_anahtari: String) -> void:
	var yazi_tipi := FontVariation.new()
	yazi_tipi.base_font = ArayuzStil.BASLIK_FONTU
	yazi_tipi.spacing_glyph = roundi(float(boyut) * BASLIK_HARF_ARALIGI)
	yazi_tipi.variation_transform = Transform2D(Vector2(1.0, BASLIK_EGIM), Vector2(0.0, 1.0), Vector2.ZERO)
	_neon_etiket(baslik, yazi_tipi, boyut, Tema.renk(renk_anahtari))


func _ust_yazi_stillerini_uygula(baslik_boy: int, skor_boy: int, kucuk_boy: int,
		soz_boy: int, renk_anahtari: String) -> void:
	var durum_c: Color = Tema.renk(renk_anahtari)
	var yazi_c: Color = Tema.renk("yazi")
	var rekor_c: Color = Tema.renk("rekor")
	_baslik_stili_uygula(baslik_boy, renk_anahtari)
	_neon_etiket(skor_basligi, null, kucuk_boy, yazi_c)
	_skor_yazi_boyu = skor_boy
	var eski_gorunuyor: bool = _bam_aktif and not _bam_carpti
	_neon_etiket(skor_degeri, ArayuzStil.BASLIK_FONTU, skor_boy, rekor_c if eski_gorunuyor else yazi_c)
	_neon_etiket(rekor, null, kucuk_boy, rekor_c)
	_neon_etiket(yeni_rekor, ArayuzStil.BASLIK_FONTU, kucuk_boy, durum_c)
	_neon_etiket(soz, null, soz_boy, yazi_c)
	var kart_kucuk: int = maxi(int(float(kucuk_boy) * 0.66), 8)
	_neon_etiket(siradaki_baslik, null, kart_kucuk, rekor_c)
	_neon_etiket(siradaki_etiket, ArayuzStil.BASLIK_FONTU, maxi(int(float(kucuk_boy) * 0.88), 10), yazi_c)
	_neon_etiket(siradaki_aciklama, null, kart_kucuk, yazi_c)
	siradaki_aciklama.modulate.a = 0.78
	_neon_etiket(siradaki_kalan, null, kart_kucuk, rekor_c)
	siradaki_rozet.yazi_boy = maxi(int(float(kucuk_boy) * 0.9), 10)
	_neon_etiket(basarim_etiket, null, kucuk_boy, durum_c)
	if _soz_tween == null or not _soz_tween.is_running():
		soz.modulate = Color(1.0, 1.0, 1.0, 0.92)


# Etiketler keskin ve temiz kalır; yumuşak aynı-renkli neon parıltı _draw() içinde arkalarına çizilir.
func _neon_etiket(etiket: Label, font: Font, boyut: int, yazi_renk: Color) -> void:
	var ls := LabelSettings.new()
	if font != null:
		ls.font = font
	ls.font_size = boyut
	ls.font_color = yazi_renk
	ls.outline_size = 0
	ls.shadow_size = 0
	etiket.label_settings = ls


func _animasyonlari_durdur() -> void:
	if _acilis_tween:
		_acilis_tween.kill()
		_acilis_tween = null
	if _serit_tween:
		_serit_tween.kill()
		_serit_tween = null
	if _bam_tween:
		_bam_tween.kill()
		_bam_tween = null
	if _soz_tween:
		_soz_tween.kill()
		_soz_tween = null


func _ac() -> void:
	_animasyonlari_durdur()
	_anim_t = 0.0
	skor_degeri.scale = Vector2.ONE
	ust_kutu.position = _ust_temel_konum
	modulate.a = 0.0
	visible = true
	set_process(true)
	if is_inside_tree():
		_serit_orani = 0.0
		_acilis_tween = create_tween()
		_acilis_tween.tween_property(self, "modulate:a", 1.0, ACILIS_SURESI)
		_serit_tween = create_tween()
		_serit_tween.tween_method(_serit_orani_ayarla, 0.0, 1.0, SERIT_ACILIS_SURESI) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if soz.visible:
			soz.modulate.a = 0.0
			_soz_tween = create_tween()
			_soz_tween.tween_interval(0.16)
			_soz_tween.tween_property(soz, "modulate:a", 0.90, 0.28)
		if _bam_aktif:
			_bam_baslat()
	else:
		modulate.a = 1.0
		_serit_orani = 1.0
		set_process(false)
	queue_redraw()


func _serit_orani_ayarla(deger: float) -> void:
	_serit_orani = deger
	queue_redraw()


func _bam_baslat() -> void:
	_bam_dusuyor = false
	_bam_ilerleme = 0.0
	_bam_tween = create_tween()
	_bam_tween.tween_interval(BAM_BEKLEME)
	_bam_tween.tween_callback(func():
		_bam_dusuyor = true
		queue_redraw()
	)
	_bam_tween.tween_method(_bam_ilerleme_ayarla, 0.0, 1.0, BAM_DUSUS_SURESI) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_bam_tween.tween_callback(_bam_carp)


func _bam_ilerleme_ayarla(deger: float) -> void:
	_bam_ilerleme = deger
	queue_redraw()


func _bam_carp() -> void:
	_bam_dusuyor = false
	_bam_carpti = true
	_bam_ilerleme = 1.0
	skor_degeri.text = str(_bam_hedef_skor)
	_neon_etiket(skor_degeri, ArayuzStil.BASLIK_FONTU, _skor_yazi_boyu, Tema.renk("yazi"))
	skor_degeri.pivot_offset = skor_degeri.get_minimum_size() * 0.5
	skor_degeri.scale = Vector2.ONE * 1.20
	if is_inside_tree():
		_bam_tween = create_tween()
		_bam_tween.tween_property(skor_degeri, "scale", Vector2.ONE, 0.26) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bam_flas = 1.0
	_bam_sarsinti_sure = BAM_SARSINTI_SURESI
	_bam_parcacik_uret()
	queue_redraw()


func _bam_parcacik_uret() -> void:
	_bam_parcaciklar.clear()
	var s: float = minf(_ekran.x, _ekran.y)
	var merkez: Vector2 = _skor_merkezi()
	var durum_c: Color = durum_rengi(_tur)
	var eski_c: Color = Tema.renk("rekor")
	for i in BAM_PARCACIK_SAYISI:
		var yan: float = -1.0 if i % 2 == 0 else 1.0
		var aci: float = (-0.25 - _rng.randf() * 0.9) if yan > 0.0 else (PI + 0.25 + _rng.randf() * 0.9)
		var surat: float = s * _rng.randf_range(0.28, 0.72)
		var omur: float = _rng.randf_range(0.32, 0.58)
		_bam_parcaciklar.append({
			"konum": merkez + Vector2(_rng.randf_range(-s * 0.04, s * 0.04), _rng.randf_range(-s * 0.015, s * 0.02)),
			"hiz": Vector2.from_angle(aci) * surat,
			"boy": maxf(s * _rng.randf_range(0.005, 0.012), 3.0),
			"omur": omur,
			"azami": omur,
			"renk": eski_c if i % 3 == 0 else durum_c,
		})


func _skor_merkezi() -> Vector2:
	return ust_kutu.position + skor_satiri.position + skor_degeri.position + skor_degeri.size * 0.5


func _vinyet_ciz() -> void:
	var koyu: Color = Tema.renk("arka_plan").darkened(0.75)
	var seffaf := Color(koyu.r, koyu.g, koyu.b, 0.0)
	var ust_c := Color(koyu.r, koyu.g, koyu.b, 0.62)
	var alt_c := Color(koyu.r, koyu.g, koyu.b, 0.66)
	var yan_c := Color(koyu.r, koyu.g, koyu.b, 0.42)
	var w: float = _ekran.x
	var h: float = _ekran.y
	var ust_h: float = h * 0.28
	var alt_y: float = h * 0.70
	var yan_w: float = w * 0.22
	# Üst, alt, sol ve sağ kenar yumuşak vinyeti; ortadaki kırık kalp bölgesi açık kalır.
	draw_primitive(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, ust_h), Vector2(0, ust_h)]),
		PackedColorArray([ust_c, ust_c, seffaf, seffaf]), PackedVector2Array())
	draw_primitive(PackedVector2Array([Vector2(0, alt_y), Vector2(w, alt_y), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([seffaf, seffaf, alt_c, alt_c]), PackedVector2Array())
	draw_primitive(PackedVector2Array([Vector2(0, 0), Vector2(yan_w, 0), Vector2(yan_w, h), Vector2(0, h)]),
		PackedColorArray([yan_c, seffaf, seffaf, yan_c]), PackedVector2Array())
	draw_primitive(PackedVector2Array([Vector2(w - yan_w, 0), Vector2(w, 0), Vector2(w, h), Vector2(w - yan_w, h)]),
		PackedColorArray([seffaf, yan_c, yan_c, seffaf]), PackedVector2Array())


func _yazi_pariltisi_ciz(s: float, isima: float) -> void:
	if isima <= 0.0:
		return
	# Her görünür etiketin arkasına kendi yazı rengiyle birebir aynı renkte yumuşak Gauss neon halesi.
	_etiket_neonu_ciz(baslik, ust_kutu.position + baslik.position, isima, 1.15)
	_etiket_neonu_ciz(skor_basligi, ust_kutu.position + skor_basligi.position, isima, 0.70)
	_etiket_neonu_ciz(skor_degeri, ust_kutu.position + skor_satiri.position + skor_degeri.position, isima, 1.0)
	_etiket_neonu_ciz(rekor, ust_kutu.position + skor_satiri.position + rekor.position, isima, 0.75)
	_etiket_neonu_ciz(yeni_rekor, ust_kutu.position + yeni_rekor.position, isima, 0.90)
	_etiket_neonu_ciz(soz, ust_kutu.position + soz.position, isima, 0.80)

	# Başlık ve skor arkasında aynı renkte hafif ortam parıltısı.
	if baslik.visible and baslik.label_settings != null and baslik.size.y > 0.0:
		var bc: Color = baslik.label_settings.font_color
		var baslik_merkez := Vector2(ust_kutu.position.x + ust_kutu.size.x * 0.5,
			ust_kutu.position.y + baslik.position.y + baslik.size.y * 0.5)
		var baslik_en: float = minf(ust_kutu.size.x * 0.40, s * 0.42)
		var b_kenar := Color(bc.r, bc.g, bc.b, 0.0)
		var b_orta := Color(bc.r, bc.g, bc.b, 0.18 * isima)
		Isima.serit(self, PackedVector2Array([
			baslik_merkez + Vector2(-baslik_en, 0.0),
			baslik_merkez,
			baslik_merkez + Vector2(baslik_en, 0.0),
		]), PackedColorArray([b_kenar, b_orta, b_kenar]), maxf(baslik.size.y * 1.45, s * 0.08))
	if skor_degeri.visible and skor_degeri.label_settings != null and skor_degeri.size.y > 0.0:
		var sc: Color = skor_degeri.label_settings.font_color
		Isima.parilti(self, _skor_merkezi(), maxf(float(_skor_yazi_boyu) * 1.25, s * 0.12),
			Color(sc.r, sc.g, sc.b, 0.14 * isima))


# Etiketin tam yazı rengini kullanarak 3 halkalı yumuşak Gauss neon parıltısı çizer (sert kenar yok).
func _etiket_neonu_ciz(etiket: Label, konum: Vector2, isima: float, guc: float) -> void:
	if not etiket.visible or etiket.text.is_empty() or etiket.size.x <= 1.0 or etiket.size.y <= 1.0:
		return
	var ls: LabelSettings = etiket.label_settings
	if ls == null:
		return
	var alfa_katsayi: float = etiket.modulate.a * isima * guc
	if alfa_katsayi <= 0.01:
		return
	var font: Font = ls.font if ls.font != null else etiket.get_theme_default_font()
	var boyut: int = ls.font_size
	var renk: Color = ls.font_color
	var paragraf := TextParagraph.new()
	paragraf.alignment = etiket.horizontal_alignment
	paragraf.width = etiket.size.x
	if etiket.autowrap_mode != TextServer.AUTOWRAP_OFF:
		paragraf.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	else:
		paragraf.break_flags = TextServer.BREAK_MANDATORY
	paragraf.add_string(etiket.text, font, boyut)
	var metin_boy: Vector2 = paragraf.get_size()
	var y_ofset: float = 0.0
	if etiket.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		y_ofset = (etiket.size.y - metin_boy.y) * 0.5
	elif etiket.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
		y_ofset = etiket.size.y - metin_boy.y
	var temel: Vector2 = konum + Vector2(0.0, y_ofset)

	var olcekli: bool = not etiket.scale.is_equal_approx(Vector2.ONE)
	if olcekli:
		var pivot_nokta: Vector2 = konum + etiket.pivot_offset
		draw_set_transform(pivot_nokta, 0.0, etiket.scale)
		temel -= pivot_nokta

	var halkalar: Array[Dictionary] = [
		{ "r": maxf(float(boyut) * 0.032, 1.5), "n": 8, "faz": 0.0, "a": 0.13 },
		{ "r": maxf(float(boyut) * 0.075, 3.2), "n": 8, "faz": PI / 8.0, "a": 0.065 },
		{ "r": maxf(float(boyut) * 0.135, 5.5), "n": 12, "faz": 0.0, "a": 0.028 },
	]
	for h: Dictionary in halkalar:
		var r: float = float(h["r"])
		var n: int = int(h["n"])
		var faz: float = float(h["faz"])
		var c := Color(renk.r, renk.g, renk.b, clampf(float(h["a"]) * alfa_katsayi, 0.0, 1.0))
		for i in n:
			var aci: float = faz + TAU * float(i) / float(n)
			paragraf.draw(get_canvas_item(), temel + Vector2.from_angle(aci) * r, c)

	if olcekli:
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _serit_ciz(s: float, renk: Color, isima: float) -> void:
	if _serit_orani <= 0.01:
		return
	var yarim_en: float = minf(ust_kutu.size.x * 0.34, s * 0.36) * _serit_orani
	var merkez_x: float = ust_kutu.position.x + ust_kutu.size.x * 0.5
	var baslik_alt: float = ust_kutu.position.y + baslik.position.y + baslik.size.y
	var sonraki_ust: float = ust_kutu.position.y + (skor_basligi.position.y if skor_basligi.visible else skor_satiri.position.y)
	var y: float = (baslik_alt + sonraki_ust) * 0.5 if sonraki_ust > baslik_alt + 2.0 else baslik_alt + maxf(s * 0.008, 4.0)
	var kalinlik: float = maxf(s * 0.0034, 2.0)

	# İki ucu şeffafa eriyen, ortası parlak neon geçiş şeridi (linear-gradient(90deg, transparent, renk, transparent)).
	var duraklar: Array[float] = [-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0]
	var noktalar := PackedVector2Array()
	var dis_renkler := PackedColorArray()
	var ic_renkler := PackedColorArray()
	for u: float in duraklar:
		var f: float = pow(1.0 - absf(u), 1.65)
		noktalar.append(Vector2(merkez_x + yarim_en * u, y))
		dis_renkler.append(Color(renk.r, renk.g, renk.b, f * 0.52 * isima))
		var cekirdek: Color = renk.lerp(Color.WHITE, 0.42 * f)
		ic_renkler.append(Color(cekirdek.r, cekirdek.g, cekirdek.b, f * 0.96))
	if isima > 0.0:
		Isima.serit(self, noktalar, dis_renkler, kalinlik * 7.5)
	Isima.serit(self, noktalar, ic_renkler, kalinlik * 1.5)


func _bam_ciz(s: float, renk: Color, isima: float) -> void:
	var merkez: Vector2 = _skor_merkezi()
	if _bam_flas > 0.0 and isima > 0.0:
		var flas_r: Color = Color.WHITE.lerp(renk, 1.0 - _bam_flas)
		flas_r.a = _bam_flas * 0.75 * isima
		Isima.parilti(self, merkez, s * lerpf(0.14, 0.28, 1.0 - _bam_flas), flas_r)
	for p: Dictionary in _bam_parcaciklar:
		var alfa: float = clampf(float(p["omur"]) / maxf(float(p["azami"]), 0.01), 0.0, 1.0)
		var c: Color = p["renk"]
		c.a = alfa
		var boy: float = float(p["boy"])
		var konum: Vector2 = p["konum"]
		if isima > 0.0:
			var hc := Color(c.r, c.g, c.b, alfa * 0.45 * isima)
			Isima.parilti(self, konum, boy * 2.4, hc)
		draw_rect(Rect2(konum - Vector2(boy, boy) * 0.5, Vector2(boy, boy)), c)
	if _bam_dusuyor:
		var metin: String = str(_bam_hedef_skor)
		var font: Font = ArayuzStil.BASLIK_FONTU
		var boy: int = _skor_yazi_boyu
		var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
		var yukselik: float = font.get_ascent(boy) - font.get_descent(boy)
		var ofset_y: float = lerpf(-s * 0.24, 0.0, _bam_ilerleme)
		var olcek: float = lerpf(2.1, 1.0, _bam_ilerleme)
		var yazi_renk: Color = renk.lerp(Color.WHITE, 0.45)
		yazi_renk.a = lerpf(0.75, 1.0, _bam_ilerleme)
		draw_set_transform(merkez + Vector2(0.0, ofset_y), 0.0, Vector2.ONE * olcek)
		draw_string(font, Vector2(-olcu.x * 0.5, yukselik * 0.5), metin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, boy, yazi_renk)
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _aglayan_ciz(s: float) -> void:
	var alan: Rect2 = _aglayan_alani
	if alan.size.x <= 0.0 or alan.size.y <= 0.0:
		return
	var merkez: Vector2 = alan.get_center()
	var titreme := Vector2(sin(_anim_t * 31.0), cos(_anim_t * 23.0)) * maxf(s * 0.0022, 1.2)
	var metin: String = str(_eski_rekor)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var boy: int = clampi(int(alan.size.y * 0.42), 18, 44)
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	if olcu.x > alan.size.x * 0.78 and olcu.x > 0.0:
		boy = maxi(int(float(boy) * (alan.size.x * 0.78) / olcu.x), 14)
		olcu = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy)
	var yukselik: float = font.get_ascent(boy) - font.get_descent(boy)
	var damla_rengi: Color = Tema.renk("rekor")
	var sayi_rengi: Color = Tema.renk("yazi").lerp(damla_rengi, 0.28)
	sayi_rengi.a = 0.62
	var yazi_merkez := Vector2(merkez.x, alan.position.y + alan.size.y * 0.36) + titreme

	# Köşede büzülmüş, hafif eğik ve titreyen eski rekor sayısı.
	draw_set_transform(yazi_merkez, -0.09 + sin(_anim_t * 14.0) * 0.03, Vector2.ONE)
	draw_string(font, Vector2(-olcu.x * 0.5, yukselik * 0.5), metin,
		HORIZONTAL_ALIGNMENT_LEFT, -1, boy, sayi_rengi)
	draw_set_transform_matrix(Transform2D.IDENTITY)

	# Sayının iki yanından dökülen mavi gözyaşı damlacıkları.
	var damla_r: float = clampf(s * 0.0055, 2.8, 5.5)
	var dusus_mesafesi: float = maxf(alan.size.y * 0.54, 24.0)
	for i in DAMLA_SAYISI:
		var evre: float = fposmod(_anim_t / DAMLA_DONGU + float(i) / float(DAMLA_SAYISI), 1.0)
		var taraf: float = -1.0 if i % 2 == 0 else 1.0
		var bas_x: float = yazi_merkez.x + taraf * (olcu.x * 0.36 + float(i % 2) * damla_r * 0.6)
		var bas_y: float = yazi_merkez.y + yukselik * 0.25
		var y: float = bas_y + dusus_mesafesi * evre * evre
		var x: float = bas_x + taraf * sin(evre * PI) * damla_r * 1.4
		var alfa: float = sin(evre * PI) * 0.92
		var c := Color(damla_rengi.r, damla_rengi.g, damla_rengi.b, alfa)
		var r: float = damla_r * lerpf(0.75, 1.05, sin(evre * PI))
		# Damla gövdesi + sivri üst ucu.
		draw_circle(Vector2(x, y), r, c)
		var uc := PackedVector2Array([
			Vector2(x - r * 0.85, y - r * 0.15),
			Vector2(x + r * 0.85, y - r * 0.15),
			Vector2(x, y - r * 2.1),
		])
		draw_colored_polygon(uc, c)

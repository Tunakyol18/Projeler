extends Control

# Panelsiz sinematik Oyun Bitti ve bölüm sonu ekranı (Seçenek C): kenar vinyeti, dev eğik
# başlık, yatay neon şerit, durum sözleri, yeni rekorda "BAM!" ezme animasyonu, sağ alt köşede
# ağlayan eski rekor ve nadir ücretsiz devam butonu.

signal tekrar_istendi
signal menu_istendi
signal devam_et_istendi
signal mavi_devam_istendi
signal devam_suresi_bitti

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
const SOZ_BUYUTME: float = 1.3   # Söz yazısı temel küçük yazının bu katı (2026-12-14: 1.6 büyüktü).
const SOZ_EN_KUCUK_BOY: int = 12 # Sözün küçülebileceği en küçük punto.
const SOZ_KENAR_ORANI: float = 0.14  # Söz koyu kenar kalınlığı / punto.
const SOZ_EN_KUCUK_KENAR: int = 2
const SOZ_AGIRLIK: int = 700     # Söz kalın Exo 2 ile yazılır (okuma fontunun kalını).
const SOZ_PARLAMA_ARALIGI: float = 2.8  # sn: söz şeridinin üstünden ışık geçişi arası.
const SOZ_PARLAMA_SURESI: float = 0.9
const SOZ_SATIR_SINIRI: int = 2  # Söz en fazla bu kadar satır.
const BUYUME_EN_COK: float = 1.2       # Yer varsa ölüm ekranı yazılarının büyüyebileceği en çok oran.
const YIGIN_DIKEY_KONUM: float = 0.35  # Boş alanda yığının yeri: 0 en üst, 1 alt hizalı.
const BASLIK_EN_AZ_OLCEK: float = 0.8  # Sığdırma küçültmesinde başlığın inebileceği en küçük oran.
const REKOR_YAZI_ORANI: float = 0.36 # Rekor sayısı / skor yazısı boyu (skorun altında, 2026-12-13).
const REKOR_IKON_ORANI: float = 1.35 # Kupa ikonu / rekor yazısı boyu.
# Mavi Devam halkası (PLAN.md §47): tuşun çevresinde üst ortadan azalan ince halka; bitince tuş söner.
const STOK_BOY_ORANI: float = 0.062  # Üstteki mavi ok kapsülü yüksekliği / kısa kenar.
const CUBUK_ARA_ORANI: float = 0.03  # Ödül çubuğu ile düğmeler arası / kısa kenar.
const MAVI_DEVAM_SURESI: float = 5.0
const MAVI_HALKA_KALINLIK: float = 0.045  # Tuş boyu oranı (en az 2 piksel).
const MAVI_HALKA_PAY: float = 0.09        # Halkanın tuş kenarından dışarı payı (tuş boyu oranı).
const MAVI_SONUK_ALFA: float = 0.75     # Sönen tuş: rengi belli, ama soluk (zemin ayrıca koyulaşır).
const MAVI_SONUK_KOYULUK: float = 0.55  # Sönen tuş zemininin arka plana karışma oranı.
const MAVI_HALKA_RENKLERI: Array[String] = ["siradaki_ok_1", "siradaki_ok_2", "siradaki_ok_3", "siradaki_ok_4"]

@onready var ust_kutu: Control = $UstKutu
@onready var baslik: Label = $UstKutu/Baslik
@onready var skor_basligi: Label = $UstKutu/SkorBasligi
@onready var skor_satiri: Control = $UstKutu/SkorSatiri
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
# Rekor sayısının solundaki kupa ikonu (kodla çizilir; yeni rekorda gizlenir).
var rekor_ikon: Control
# Sol üstteki "Görev Tamam" kuyruğu: bu koşuda biten görevler/başarımlar (2026-12-12).
var gorev_kuyrugu: GorevKuyrugu
var odul_cubugu: OdulCubugu  # Mavi ok çubuğu (PLAN.md §44); yalnızca ana oyunda görünür.
var _dugme_yazi_boyu: int = 20
var _eski_rekor: int = 0
var _ekran: Vector2 = Vector2(1280.0, 800.0)
var _ust_temel_konum: Vector2 = Vector2.ZERO
var _butonlar_alani: Rect2 = Rect2()
var _aglayan_alani: Rect2 = Rect2()
var _guvenli_sol: float = 0.0
var _guvenli_ust: float = 0.0
var _guvenli_sag: float = 0.0
var _guvenli_alt: float = 0.0

var _acilis_tween: Tween
var _serit_tween: Tween
var _bam_tween: Tween
var _soz_tween: Tween
var _serit_orani: float = 1.0
var _anim_t: float = 0.0
var _mavi_kalan: float = 0.0  # Mavi Devam için kalan süre; 0 = söndü.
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
var _kuruldu: bool = false  # _ready bir kez kurar (testler ağaca ekleyip elle çağırır).
var _yerlesim_tekrar: bool = false  # Asgari boyut tazelenince yerleşim yeniden uygulanıyor mu.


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
	if _kuruldu:
		return
	_kuruldu = true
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
	_ekstra_ogeleri_kur()
	visible = false
	set_process(false)


func bam_aktif_mi() -> bool:
	return _bam_aktif


func aktif_tur() -> String:
	return _tur


func guvenli_alan_uygula(sol: float, ust: float, sag: float, alt: float) -> void:
	_guvenli_sol = sol
	_guvenli_ust = ust
	_guvenli_sag = sag
	_guvenli_alt = alt
	_aglayan_alani = aglayan_alan(_ekran, _butonlar_alani, _guvenli_sag, _guvenli_alt)
	if visible:
		queue_redraw()


# Kodla kurulan öğeler: rekorun solundaki kupa ikonu, mavi ok çubuğu ve bölüm zaferindeki başarım
# satırı. Üst kutu artık kapsayıcı değil, yerleşimi `_ust_sirala` yapar (2026-12-12).
func _ekstra_ogeleri_kur() -> void:
	rekor_ikon = Control.new()
	rekor_ikon.name = "RekorIkon"
	rekor_ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rekor_ikon.visible = false
	rekor_ikon.draw.connect(_rekor_ikon_ciz)
	skor_satiri.add_child(rekor_ikon)

	odul_cubugu = OdulCubugu.new()
	odul_cubugu.name = "OdulCubugu"
	odul_cubugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	odul_cubugu.visible = false
	add_child(odul_cubugu)  # Düğmelerin hemen üstünde durur (2026-12-13), üst yığından ayrı.

	gorev_kuyrugu = GorevKuyrugu.new()
	gorev_kuyrugu.name = "GorevKuyrugu"
	gorev_kuyrugu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gorev_kuyrugu)

	# Asgari boyut önbelleği bir kare gecikir (yazı boyu küçülünce boyut kırpılır): tazelenince
	# yerleşim bir kez daha uygulanır. Ekran döndürmede çakışma kalmaz.
	for dugum: Control in [baslik, skor_degeri, rekor, soz, yeni_rekor]:
		if dugum != null and not dugum.minimum_size_changed.is_connected(_asgari_degisti):
			dugum.minimum_size_changed.connect(_asgari_degisti)


# Bir öğenin asgari boyutu tazelendi: yerleşimi yeniden uygula (kare içinde bir kez).
func _asgari_degisti() -> void:
	if not visible or _yerlesim_tekrar or _ekran.x <= 0.0 or _ekran.y <= 0.0:
		return
	_yerlesim_tekrar = true
	yerlesimi_uygula(_ekran)
	_yerlesim_tekrar = false


# Kupa silueti: rekor sayısının solunda, rekor yazısıyla aynı boyda.
func _rekor_ikon_ciz() -> void:
	if rekor_ikon == null or not rekor_ikon.visible:
		return
	var boy: float = minf(rekor_ikon.size.x, rekor_ikon.size.y)
	if boy <= 2.0:
		return
	IkonCizim.ciz(rekor_ikon, "kupa", rekor_ikon.size * 0.5, boy, Tema.renk("rekor"))


# Bölüm zaferinde/ölümde açılan başarımları ve bu koşuda biten görevleri sol üstteki kuyruğa verir
# (2026-12-12). Kuyruk dokunmayı yutmaz, düğmeleri engellemez.
func _kuyrugu_baslat(idler: Array, s: float) -> void:
	if gorev_kuyrugu == null:
		return
	var liste: Array[String] = []
	for id in idler:
		liste.append(String(id))
	gorev_kuyrugu.baslat(liste, s)
	if gorev_kuyrugu.visible:
		_kuyrugu_yerlestir(get_viewport_rect().size if is_inside_tree() else _ekran, s)


# Yatayda sol üst köşe; dikeyde kırık kalbin sağındaki boşluk, kalp hizasında (2026-12-13: sol üstte
# durunca üst yığını aşağı itip küçültüyordu, ölüm ekranı her seferinde başka görünüyordu).
func _kuyrugu_yerlestir(ekran: Vector2, s: float) -> void:
	var kenar: float = Yerlesim.BITIS_KENAR * s
	var dikey: bool = ekran.y > ekran.x
	gorev_kuyrugu.sagdan = dikey
	if dikey:
		var en: float = s * GorevKuyrugu.KUTU_EN_ORANI
		var yukseklik: float = GorevKuyrugu.kaplanan_yukseklik(s)
		gorev_kuyrugu.position = Vector2(ekran.x - _guvenli_sag - kenar - en, ekran.y * 0.5 - yukseklik * 0.5)
	else:
		gorev_kuyrugu.position = Vector2(_guvenli_sol + kenar, _guvenli_ust + kenar)


# secenekler: { "tur": String, "eski_rekor": int, "soz_metni": String,
#               "ucretsiz_devam": bool, "aglayan_rekor": bool, "biten_gorevler": Array }
# 3 parametreli eski çağrılarla tam geriye dönük uyumlu.
func goster(skor: int, en_yuksek: int, yeni_mi: bool, secenekler: Dictionary = {}) -> void:
	_animasyonlari_durdur()
	_bolum_modu = false
	_tur = String(secenekler.get("tur", "rekor" if yeni_mi else "normal"))
	# İlk oyunda da (eski rekor 0) puan aldıysan ekran "Yeni rekor!" der (2026-12-13). Müzik ve söz
	# seçimi Muzik.bitis_turu'ndaki ilk koşu kuralını korur; yalnız başlık ve renk rekor olur.
	if yeni_mi and skor > 0 and (_tur == "normal" or _tur == "erken"):
		_tur = "rekor"
	_eski_rekor = int(secenekler.get("eski_rekor", 0 if yeni_mi else en_yuksek))
	_ucretsiz_devam = bool(secenekler.get("ucretsiz_devam", false))
	_mavi_devam_maliyet = 0 if _ucretsiz_devam else maxi(int(secenekler.get("mavi_devam_maliyet", 0)), 0)
	_mavi_ok_stok = maxi(int(secenekler.get("mavi_ok_stok", Kayit.mavi_ok)), 0)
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
		# Yeni rekorda sabit eski rekor öğesi yok; yeni skor eskinin üstüne BAM! diye düşer.
		rekor.visible = false
		rekor_ikon.visible = false
		skor_degeri.text = str(_eski_rekor) if is_inside_tree() else str(skor)
	else:
		skor_degeri.text = str(skor)
		rekor.text = str(en_yuksek)
		rekor.visible = not yeni_mi
		rekor_ikon.visible = rekor.visible

	soz.text = soz_metni
	soz.visible = not soz_metni.is_empty()
	if _ucretsiz_devam:
		tekrar_butonu.text = tr("DEVAM")
	else:
		tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	_mavi_halkasini_baslat()
	# Biten görevler artık yalnız oyun içinde bildirilir; ölüm ekranında kuyruk yok (2026-12-13).
	if gorev_kuyrugu != null:
		gorev_kuyrugu.sifirla()
	var ekran: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(ekran)
	# Ödül çubuğu: veri varsa açılış (ve BAM) bittikten sonra tık tık dolar (PLAN.md §44).
	var cubuk_verisi: Dictionary = secenekler.get("cubuk", {})
	if odul_cubugu != null and not cubuk_verisi.is_empty():
		var gecikme: float = ACILIS_SURESI
		if _bam_aktif:
			gecikme += BAM_BEKLEME + BAM_DUSUS_SURESI
		odul_cubugu.baslat(cubuk_verisi, int(secenekler.get("bakiye_once", 0)), gecikme)
	elif odul_cubugu != null:
		odul_cubugu.durdur()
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
	rekor_ikon.visible = false
	yeni_rekor.text = tr("ZAFER")
	yeni_rekor.visible = zafer
	soz.text = ""
	soz.visible = false
	tekrar_butonu.text = tr("YENIDEN") if zafer else tr("BASTAN_BASLA")
	menu_butonu.text = tr("BOLUMLER")
	_mavi_halkasini_baslat()
	if odul_cubugu != null:
		odul_cubugu.durdur()  # Bölümlerde çubuk yok (PLAN.md §44).
	var ekran: Vector2 = get_viewport_rect().size if is_inside_tree() else _ekran
	yerlesimi_uygula(ekran)
	# Açılan başarımlar aynı kuyrukla gösterilir (basarim_etiket kalktı, 2026-12-12).
	_kuyrugu_baslat(basarimlar, Yerlesim.ui_taban(ekran))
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
	if gorev_kuyrugu != null:
		_kuyrugu_yerlestir(ekran, s)
		gorev_kuyrugu.size = Vector2(maxf(ekran.x - _guvenli_sol - _guvenli_sag, 1.0),
			maxf(ekran.y - _guvenli_ust - _guvenli_alt, 1.0))

	rekor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if _bolum_modu else TextServer.AUTOWRAP_OFF
	# Söz: en çok iki satır, kaydırmalı; genişliği yığın yerleşimi verir.
	soz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if soz.visible:
		soz.max_lines_visible = SOZ_SATIR_SINIRI

	var renk_anahtari: String = durum_renk_anahtari(_tur)
	var temel_skor_boy: int = int(yazi["skor"])
	if yatay and soz.visible:
		temel_skor_boy = maxi(int(float(temel_skor_boy) * 0.84), 28)
	var temel_baslik_boy: int = int(yazi["baslik"])
	var temel_kucuk_boy: int = int(yazi["kucuk"])
	# Söz eskisinden belirgin büyük (2026-12-12): ~1,4 katı.
	var temel_soz_boy: int = maxi(int(float(temel_kucuk_boy) * 0.96 * SOZ_BUYUTME), 16)
	var temel_ayirim: int = int(s * (0.008 if yatay else 0.015))
	# Üst ortadaki mavi ok kapsülüne yer bırakılır (2026-12-13).
	var stok_pay: float = _stok_alani(s).size.y + s * 0.02 if _stok_gosterilmeli() else 0.0
	# Yer varsa yazılar biraz büyür (2026-12-13: alan boş kalıyordu); sığmazsa döngü küçültür.
	var olcek: float = BUYUME_EN_COK
	var soz_tavan: int = _soz_en_buyuk_boy(ust.size.x,
		maxi(int(float(temel_soz_boy) * BUYUME_EN_COK), SOZ_EN_KUCUK_BOY)) if soz.visible else SOZ_EN_KUCUK_BOY
	for deneme in 5:
		# Başlık öncelikli: diğerleri küçülürken o en çok BASLIK_EN_AZ_OLCEK'e iner (dikey tablette okunur kalır).
		_ust_yazi_stillerini_uygula(
			maxi(int(float(temel_baslik_boy) * maxf(olcek, BASLIK_EN_AZ_OLCEK)), 16),
			maxi(int(float(temel_skor_boy) * olcek), 22),
			maxi(int(float(temel_kucuk_boy) * olcek), 12),
			mini(maxi(int(float(temel_soz_boy) * olcek), SOZ_EN_KUCUK_BOY), soz_tavan),
			renk_anahtari
		)
		_skor_satiri_sirala(ust.size.x, s)
		var gereken: float = _ust_sirala(ust, maxi(int(float(temel_ayirim) * olcek), 2))
		var kullanilir: float = maxf(ust.size.y - stok_pay, ust.size.y * 0.35)
		if ust.size.y <= 0.0 or gereken <= kullanilir + 0.5:
			break
		olcek = clampf(olcek * (kullanilir / gereken) * 0.95, 0.35, olcek * 0.98)
	# Sığdıysa yığın boş alanın ortasının biraz üstüne kayar (alt hizalı kalmaz).
	_ust_sirala(ust, maxi(int(float(temel_ayirim) * olcek), 2), stok_pay)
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
			# Uzun yazılı tuş ("Tekrar · 2. kademe") yazısı kadar genişler; satır ortada kalır (§47).
			var mavi_en: float = maxf(en3, _mavi_icerik_eni(dugme_yazi, dugme.y))
			var tekrar_en: float = maxf(en3, _dugme_ihtiyaci(tekrar_butonu))
			var menu_en: float = maxf(en3, _dugme_ihtiyaci(menu_butonu))
			var b3_en: float = mavi_en + tekrar_en + menu_en + aralik * 2.0
			etkin_alt = Rect2((ekran.x - b3_en) * 0.5, alt.position.y, b3_en, dugme.y)
			mavi_devam_butonu.custom_minimum_size = Vector2(mavi_en, dugme.y)
			tekrar_butonu.custom_minimum_size = Vector2(tekrar_en, dugme.y)
			menu_butonu.custom_minimum_size = Vector2(menu_en, dugme.y)
		else:
			_alt_satir.visible = true
			_alt_satir.add_theme_constant_override("separation", int(aralik))
			_tasi(mavi_devam_butonu, butonlar, 0)
			_tasi(_alt_satir, butonlar, 1)
			_tasi(tekrar_butonu, _alt_satir, 0)
			_tasi(menu_butonu, _alt_satir, 1)
			var ikincil_en: float = maxf((dugme.x - aralik) * 0.5, 64.0)
			var ikincil_boy: float = dugme.y * 0.88
			# Uzun Tekrar yazısı ("Tekrar · 2. kademe") payını önce Menü'den alır; yine sığmazsa tüm blok
			# (mavi tuş dahil) yazılar kadar genişler ve ekranın ortasında kalır (§47: sağa kayıyordu).
			var tekrar_ihtiyac: float = _dugme_ihtiyaci(tekrar_butonu)
			var menu_ihtiyac: float = _dugme_ihtiyaci(menu_butonu)
			var kenar_pay: float = Yerlesim.BITIS_KENAR * s
			var satir_en: float = minf(maxf(dugme.x, tekrar_ihtiyac + aralik + menu_ihtiyac), ekran.x - kenar_pay * 2.0)
			var tekrar_en: float = maxf(ikincil_en, tekrar_ihtiyac)
			var menu_en: float = maxf(satir_en - aralik - tekrar_en, menu_ihtiyac)
			tekrar_en = maxf(satir_en - aralik - menu_en, 64.0)
			mavi_devam_butonu.custom_minimum_size = Vector2(satir_en, dugme.y)
			tekrar_butonu.custom_minimum_size = Vector2(tekrar_en, ikincil_boy)
			menu_butonu.custom_minimum_size = Vector2(menu_en, ikincil_boy)
			etkin_alt = Rect2((ekran.x - satir_en) * 0.5, alt.position.y, satir_en, alt.size.y)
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

	if yatay and odul_cubugu != null and _stok_gosterilmeli() and not _bolum_modu:
		# Yatayda çubuk kırık çekirdeğe binmesin: düğmeler ekranın altına iner, çubuk onların üstünde.
		var alt_sinir: float = ekran.y - _guvenli_alt - Yerlesim.BITIS_KENAR * s - etkin_alt.size.y
		etkin_alt.position.y = maxf(etkin_alt.position.y, alt_sinir)
	butonlar.position = etkin_alt.position
	butonlar.size = etkin_alt.size
	_butonlar_alani = etkin_alt
	if odul_cubugu != null:
		# Ödül çubuğu düğme bloğunun hemen üstünde, onunla aynı enle.
		var cubuk_boy: float = s * OdulCubugu.YUKSEKLIK_ORANI * (0.8 if yatay else 1.0)
		odul_cubugu.istenen_boy = cubuk_boy
		odul_cubugu.position = Vector2(etkin_alt.position.x,
			etkin_alt.position.y - s * CUBUK_ARA_ORANI - cubuk_boy)
		odul_cubugu.size = Vector2(etkin_alt.size.x, cubuk_boy)
	_aglayan_alani = aglayan_alan(ekran, etkin_alt, _guvenli_sag, _guvenli_alt)
	# Çubuk dolunca kopan mavi ok alt stok sayacına uçar: hedef global olarak verilir.
	if odul_cubugu != null:
		odul_cubugu.bakiye_hedefi = get_global_transform() * _stok_alani(s).get_center()
	if mavi_devam_butonu != null and mavi_devam_butonu.visible:
		mavi_devam_butonu.queue_redraw()
	queue_redraw()


# Tuşun yazısının tek satırda sığması için gereken en (stil payları dahil).
func _dugme_ihtiyaci(dugme: Button) -> float:
	var font: Font = dugme.get_theme_font("font")
	var boy: int = dugme.get_theme_font_size("font_size")
	var stil: StyleBox = dugme.get_theme_stylebox("normal")
	var pay: float = stil.get_minimum_size().x if stil != null else 0.0
	return font.get_string_size(dugme.text, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x + pay


# Mavi Devam tuşunun çizilen içeriği ("Devam" + ikon + "×N") için gereken en.
func _mavi_icerik_eni(yazi_boy: int, boy: float) -> float:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var ara: float = maxf(boy * 0.16, 6.0)
	var ikon: float = minf(boy * 0.56, float(yazi_boy) * 1.45)
	return font.get_string_size(tr("DEVAM"), HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x \
		+ font.get_string_size("×%d" % _mavi_devam_maliyet, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x \
		+ ikon + ara * 3.45


# Ağaçta kare işlemeden de doğru sonuç veren asgari boyut. `get_combined_minimum_size()` önbelleği
# bir sonraki karede tazelenir; yerleşim aynı karede kesinleşmesi gerektiği için doğrudan hesaplanır.
func _asgari(dugum: Control) -> Vector2:
	if dugum is OdulCubugu:
		return Vector2(0.0, (dugum as OdulCubugu).istenen_boy)
	var asgari: Vector2 = dugum.get_minimum_size()
	return Vector2(maxf(asgari.x, dugum.custom_minimum_size.x),
		maxf(asgari.y, dugum.custom_minimum_size.y))


# Üst kutudaki öğeleri tek sütunda, alt hizalı dizer (başlık → skor satırı → söz → mavi ok çubuğu →
# başarımlar). Kapsayıcı yerine elle yerleştirme: yerleşim aynı karede kesinleşir ve test edilebilir.
# Dönen değer yığının toplam yüksekliğidir (üst alana sığıyor mu diye bakılır).
func _ust_sirala(ust: Rect2, ayirim: int, ust_pay: float = -1.0) -> float:
	var ogeler: Array[Control] = [baslik, skor_basligi, skor_satiri, yeni_rekor, soz]
	var gorunenler: Array[Control] = []
	for o: Control in ogeler:
		if o == null or not o.visible:
			continue
		# Kaydırmalı söz etiketi yüksekliğini enine göre hesaplar: önce genişlik verilir.
		o.size.x = ust.size.x
		gorunenler.append(o)
	var toplam: float = float(ayirim) * float(maxi(gorunenler.size() - 1, 0))
	# Sözün şeridi (çizgi + ışık) için üstünde ek boşluk.
	var soz_payi: float = float(ayirim) * 1.5 if soz in gorunenler and gorunenler[0] != soz else 0.0
	toplam += soz_payi
	for o: Control in gorunenler:
		toplam += _asgari(o).y
	# Yığın üst kutunun içinde alt hizalı durur (konumlar üst kutuya göre yereldir). ust_pay verilirse
	# (son yerleşim) üst paydan sonraki boş alanda ortanın biraz üstüne konur.
	var y: float = ust.size.y - toplam
	if ust_pay >= 0.0:
		var bos: float = ust.size.y - ust_pay - toplam
		if bos > 0.0:
			y = ust_pay + bos * YIGIN_DIKEY_KONUM
	for o: Control in gorunenler:
		var h: float = _asgari(o).y
		if o == soz:
			y += soz_payi
		o.position = Vector2(0.0, y)
		o.size = Vector2(ust.size.x, h)
		y += h + float(ayirim)
	return toplam


# Skor satırı: yatayda "skor" + sağında kupa ikonu ve rekor sayısı ortalanır; bölümde alt alta.
# Çocukların yerleri de burada verilir (satır bir kapsayıcı değildir).
func _skor_satiri_sirala(ust_en: float, s: float) -> void:
	var orta_ara: float = maxf(ust_en * 0.02, 6.0)
	var ikon_ara: float = maxf(s * 0.008, 2.0)
	var ikon_var: bool = rekor_ikon != null and rekor_ikon.visible
	var sira: Array = []  # [Control, kendinden önceki boşluk]
	if skor_degeri.visible:
		sira.append([skor_degeri, 0.0])
	if _bolum_modu:
		var y: float = 0.0
		var toplam_h: float = 0.0
		for i in sira.size():
			var o: Control = sira[i][0]
			toplam_h += _asgari(o).y
		for i in sira.size():
			var o: Control = sira[i][0]
			var olcu: Vector2 = _asgari(o)
			o.position = Vector2((ust_en - olcu.x) * 0.5, y)
			o.size = olcu
			y += olcu.y + ikon_ara
		skor_satiri.custom_minimum_size = Vector2(ust_en, maxf(toplam_h, 1.0))
		skor_satiri.size = skor_satiri.custom_minimum_size
		return
	# Skor tam ortada; altında daha küçük kupa + rekor satırı ortalı (2026-12-13).
	var h: float = 0.0
	if skor_degeri.visible:
		var so: Vector2 = _asgari(skor_degeri)
		skor_degeri.position = Vector2((ust_en - so.x) * 0.5, 0.0)
		skor_degeri.size = so
		h = so.y
	var alt_sira: Array = []
	if ikon_var:
		alt_sira.append([rekor_ikon, 0.0])
	if rekor.visible:
		alt_sira.append([rekor, ikon_ara if ikon_var else 0.0])
	if not alt_sira.is_empty():
		var toplam_en: float = 0.0
		var satir_h: float = 0.0
		for parca: Array in alt_sira:
			var olcu: Vector2 = _asgari(parca[0])
			toplam_en += float(parca[1]) + olcu.x
			satir_h = maxf(satir_h, olcu.y)
		var y0: float = h
		var x: float = (ust_en - toplam_en) * 0.5
		for parca: Array in alt_sira:
			var o: Control = parca[0]
			x += float(parca[1])
			var olcu: Vector2 = _asgari(o)
			o.position = Vector2(x, y0 + (satir_h - olcu.y) * 0.5)
			o.size = olcu
			x += olcu.x
		h = y0 + satir_h
	skor_satiri.custom_minimum_size = Vector2(ust_en, maxf(h, 1.0))
	skor_satiri.size = skor_satiri.custom_minimum_size


func _process(delta: float) -> void:
	if not visible:
		return
	_anim_t += delta
	if _mavi_kalan > 0.0 and _mavi_devam_maliyet > 0 and mavi_devam_butonu != null and mavi_devam_butonu.visible:
		_mavi_kalan = maxf(_mavi_kalan - delta, 0.0)
		if _mavi_kalan <= 0.0:
			_mavi_sondur()
	var cubuk_aksiyor: bool = odul_cubugu != null and odul_cubugu.visible and not odul_cubugu.bitti
	var yeniden_ciz: bool = _aglayan_rekor or _bam_dusuyor or _mavi_devam_maliyet > 0 or cubuk_aksiyor or (_soz_tween != null and _soz_tween.is_running()) or soz.visible or (_bam_tween != null and _bam_tween.is_running())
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
	if _stok_gosterilmeli():
		_mavi_stok_ciz(s)


func gizle() -> void:
	_animasyonlari_durdur()
	if odul_cubugu != null:
		odul_cubugu.durdur()
	if gorev_kuyrugu != null:
		gorev_kuyrugu.sifirla()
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


# Düğme dışında bir yere dokunmak ödül çubuğu animasyonunu atlar; düğmeler hep basılabilir kalır.
func _input(olay: InputEvent) -> void:
	if not visible or odul_cubugu == null:
		return
	var yer := Vector2.ZERO
	if olay is InputEventScreenTouch and olay.pressed:
		yer = olay.position
	elif olay is InputEventMouseButton and olay.pressed and olay.button_index == MOUSE_BUTTON_LEFT:
		yer = olay.position
	else:
		return
	for dugme in [tekrar_butonu, menu_butonu, mavi_devam_butonu]:
		if dugme != null and dugme.visible and dugme.get_global_rect().has_point(yer):
			return
	odul_cubugu.atla()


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
	# Süre bitince tuş söner ama mavi rengi belli kalır (PLAN.md §47).
	var arka: Color = Tema.renk("arka_plan")
	var sonuk: StyleBoxFlat = ArayuzStil._kutu(cekirdek.lerp(arka, MAVI_SONUK_KOYULUK), 1.0, yazi_boyu,
		ana.lerp(parilti, 0.35).lerp(arka, MAVI_SONUK_KOYULUK))
	sonuk.shadow_size = 0
	mavi_devam_butonu.add_theme_stylebox_override("disabled", sonuk)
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
	_mavi_halka_ciz(b_boy)


func _mavi_halkasini_baslat() -> void:
	_mavi_kalan = MAVI_DEVAM_SURESI
	if mavi_devam_butonu != null:
		mavi_devam_butonu.disabled = false
		mavi_devam_butonu.modulate.a = 1.0


# Süre bitti: tuş söner ve basılamaz.
func _mavi_sondur() -> void:
	_mavi_kalan = 0.0
	if mavi_devam_butonu != null:
		mavi_devam_butonu.disabled = true
		mavi_devam_butonu.modulate.a = MAVI_SONUK_ALFA
		mavi_devam_butonu.queue_redraw()
	devam_suresi_bitti.emit()


func mavi_kalan_oran() -> float:
	return clampf(_mavi_kalan / MAVI_DEVAM_SURESI, 0.0, 1.0)


# Kalan süreye göre renk: yeşil → sarı → turuncu → kırmızı (tema kademe renkleri).
static func mavi_halka_rengi(oran: float) -> Color:
	var f: float = (1.0 - clampf(oran, 0.0, 1.0)) * float(MAVI_HALKA_RENKLERI.size() - 1)
	var i: int = mini(int(f), MAVI_HALKA_RENKLERI.size() - 2)
	return Tema.renk(MAVI_HALKA_RENKLERI[i]).lerp(Tema.renk(MAVI_HALKA_RENKLERI[i + 1]), f - float(i))


# Kapsülün çevresinde, üst ortadan saat yönünde kalan oran kadar ince çizgi. Kalan kısım üst ortada biter:
# süre azaldıkça uç saat yönünün tersine geri çekilir.
func _mavi_halka_ciz(b_boy: Vector2) -> void:
	var oran: float = mavi_kalan_oran()
	if oran <= 0.0:
		return
	var pay: float = b_boy.y * MAVI_HALKA_PAY
	var w: float = b_boy.x + pay * 2.0
	var h: float = b_boy.y + pay * 2.0
	var r: float = h * 0.5
	var duz: float = maxf(w - h, 0.0)
	var cevre: float = duz * 2.0 + TAU * r
	var hedef: float = cevre * oran
	var noktalar := PackedVector2Array()
	var adim: float = maxf(cevre / 160.0, 1.0)
	var d := 0.0
	while true:
		noktalar.append(_kapsul_noktasi(d, -pay, w, h, r, duz))
		if d >= hedef:
			break
		d = minf(d + adim, hedef)
	if noktalar.size() < 2:
		return
	var kalin: float = maxf(b_boy.y * MAVI_HALKA_KALINLIK, 2.0)
	mavi_devam_butonu.draw_polyline(noktalar, mavi_halka_rengi(oran), kalin, true)


# Kapsül çevresinde üst ortadan saat yönünde d uzaklıktaki nokta (sol üst köşe = (k, k)).
static func _kapsul_noktasi(d: float, k: float, w: float, h: float, r: float, duz: float) -> Vector2:
	var yari: float = duz * 0.5
	var yay: float = PI * r
	if d < yari:
		return Vector2(k + w * 0.5 + d, k)
	d -= yari
	if d < yay:
		var a: float = -PI * 0.5 + d / r
		return Vector2(k + r + duz, k + r) + Vector2.from_angle(a) * r
	d -= yay
	if d < duz:
		return Vector2(k + r + duz - d, k + h)
	d -= duz
	if d < yay:
		var a2: float = PI * 0.5 + d / r
		return Vector2(k + r, k + r) + Vector2.from_angle(a2) * r
	d -= yay
	return Vector2(k + r + minf(d, yari), k)


func _mavi_stok_ciz(s: float) -> void:
	var alan: Rect2 = _stok_alani(s)
	if alan.size.x <= 4.0:
		return
	# Menüdeki rozetle aynı dil: ince kenarlı yarı saydam kapsül, içinde ikon + sayı (2026-12-13).
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var isima: float = Tema.efekt("isima")
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(ana.r, ana.g, ana.b, 0.14)
	kutu.border_color = Color(ana.r, ana.g, ana.b, 0.65)
	kutu.set_border_width_all(2)
	kutu.set_corner_radius_all(int(alan.size.y * 0.5))
	if isima > 0.0:
		Isima.parilti(self, alan.get_center(), alan.size.x * 0.55, Color(parilti.r, parilti.g, parilti.b, 0.2 * isima))
	draw_style_box(kutu, alan)
	var o: Dictionary = _stok_olcu(s)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = int(o["yazi"])
	var ikon_boy: float = float(o["ikon"])
	var ara: float = float(o["ara"])
	var ic_en: float = float(o["ic_en"])
	var cy: float = alan.get_center().y
	var bas_x: float = alan.position.x + (alan.size.x - ic_en) * 0.5
	MaviOkCizim.ikon_ciz(self, Vector2(bas_x + ikon_boy * 0.5, cy), ikon_boy, _anim_t, 1.0)
	var x: float = bas_x + ikon_boy + ara
	var metin: String = str(_stok_degeri())
	var renk: Color = Tema.renk("mavi_ok_cekirdek")
	var zibrit: float = odul_cubugu.zibrit_degeri() if odul_cubugu != null else 0.0
	if zibrit > 0.0:
		# Mavi ok her varışta sayacı zıplatır (çubuktaki ZIBRIT_SONME ile söner).
		var metin_en: float = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
		var olcek: float = 1.0 + 0.35 * zibrit
		draw_set_transform(Vector2(x + metin_en * 0.5, cy), 0.0, Vector2(olcek, olcek))
		draw_string(font, Vector2(-metin_en * 0.5, font.get_ascent(yazi_boy) * 0.36), metin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, renk)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		draw_string(font, Vector2(x, cy + font.get_ascent(yazi_boy) * 0.36), metin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, renk)


func _stok_olcu(s: float) -> Dictionary:
	var h: float = maxf(s * STOK_BOY_ORANI, 26.0)
	var yazi_boy: int = maxi(roundi(h * 0.52), 13)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var en_metin: String = str(maxi(_stok_degeri(), _mavi_ok_stok))
	var metin_en: float = maxf(font.get_string_size(en_metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x,
		float(yazi_boy) * 0.6)
	var ikon_boy: float = h * 0.72
	var ara: float = maxf(h * 0.22, 5.0)
	var ic_en: float = ikon_boy + ara + metin_en
	return {"h": h, "yazi": yazi_boy, "ikon": ikon_boy, "ara": ara, "ic_en": ic_en,
		"en": maxf(ic_en + h * 0.75, h * 2.0)}


# Mavi ok kapsülünün alanı (yerel): üst alanın en üstünde, yatayda ortada. Çizim ve uçan okun hedefi
# aynı yerden hesaplanır; en, animasyon sonundaki değere göre ayrılır (sayaç büyürken kaymaz).
func _stok_alani(s: float) -> Rect2:
	var o: Dictionary = _stok_olcu(s)
	var en: float = float(o["en"])
	return Rect2(Vector2((_ekran.x - en) * 0.5, _ust_temel_konum.y), Vector2(en, float(o["h"])))


# Stok sayacı: ana oyunda hep görünür (mavi ok bakiyesi tek yerde burada yazar); bölümde yalnızca
# mavi okla devam açıkken.
func _stok_gosterilmeli() -> bool:
	if _bolum_modu:
		return _mavi_devam_maliyet > 0 and not _ucretsiz_devam
	return true


# Sayaçtaki değer: çubuk animasyonu sırasında gösterilen (tık tık artan) bakiye.
func _stok_degeri() -> int:
	if odul_cubugu != null and odul_cubugu.visible:
		return odul_cubugu.gosterilen_bakiye()
	return _mavi_ok_stok


func _baslik_metni(tur: String) -> String:
	match tur:
		"rekor":
			return tr("YENI_REKOR")
		"yakin":
			return tr("KIL_PAYI")
		_:
			return tr("OYUN_BITTI")


func _baslik_stili_uygula(boyut: int, renk_anahtari: String) -> void:
	var yazi_tipi := ArayuzStil.baslik_varyasyonu()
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
	# Rekor: "Rekor" kelimesi yok; solda kupa ikonu, sağda sayı (skor yazısının yarısı kadar).
	var rekor_boy: int = maxi(int(float(skor_boy) * REKOR_YAZI_ORANI), 12)
	_neon_etiket(rekor, ArayuzStil.BASLIK_FONTU, rekor_boy, rekor_c)
	if rekor_ikon != null:
		var ikon_boy: float = float(rekor_boy) * REKOR_IKON_ORANI
		rekor_ikon.custom_minimum_size = Vector2(ikon_boy, ikon_boy)
		rekor_ikon.queue_redraw()
	_neon_etiket(yeni_rekor, ArayuzStil.BASLIK_FONTU, kucuk_boy, durum_c)
	_neon_etiket(soz, _soz_fontu(), soz_boy, Tema.renk("vurgu"))
	# Koyu ince kenar: söz zemin ışığının üstünde keskin okunur.
	soz.label_settings.outline_size = _soz_kenar_boyu(soz_boy)
	soz.label_settings.outline_color = Color(Tema.renk("arka_plan"), 0.9)
	if _soz_tween == null or not _soz_tween.is_running():
		soz.modulate = Color(1.0, 1.0, 1.0, 0.92)


func _soz_kenar_boyu(soz_boy: int) -> int:
	return maxi(roundi(float(soz_boy) * SOZ_KENAR_ORANI), SOZ_EN_KUCUK_KENAR)


# Verilen puntoyla sözün kenar payı dahil en uzun kelimesi ene, tamamı SOZ_SATIR_SINIRI satıra
# gerçek kelime kaydırmasıyla sığıyor mu?
func _soz_sigar_mi(font: Font, metin: String, en: float, boy: int) -> bool:
	var etkin_en: float = maxf(en - float(_soz_kenar_boyu(boy)) * 2.0, 1.0)
	for kelime in metin.split(" ", false):
		if font.get_string_size(kelime, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > etkin_en:
			return false
	var paragraf := TextParagraph.new()
	paragraf.alignment = HORIZONTAL_ALIGNMENT_CENTER
	paragraf.width = etkin_en
	paragraf.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	paragraf.add_string(metin, font, boy)
	return paragraf.get_line_count() <= SOZ_SATIR_SINIRI


# Söz genişliğe sığsın (2026-12-14): tahmin yerine gerçek kelime kaydırma ölçümüyle
# aday boydan aşağı ikili arama yaparak SOZ_SATIR_SINIRI satıra sığan en büyük puntoyu bulur.
func _soz_en_buyuk_boy(en: float, aday_boy: int = 160) -> int:
	if soz.text.is_empty() or en <= 0.0:
		return aday_boy
	var ust_sinir: int = maxi(aday_boy, SOZ_EN_KUCUK_BOY)
	var font: Font = _soz_fontu()
	if _soz_sigar_mi(font, soz.text, en, ust_sinir):
		return ust_sinir
	var alt: int = SOZ_EN_KUCUK_BOY
	var ust: int = ust_sinir - 1
	var en_iyi: int = SOZ_EN_KUCUK_BOY
	while alt <= ust:
		var orta: int = (alt + ust) / 2
		if _soz_sigar_mi(font, soz.text, en, orta):
			en_iyi = orta
			alt = orta + 1
		else:
			ust = orta - 1
	return en_iyi


func _soz_fontu() -> Font:
	var govde: Font = get_theme_default_font()
	if govde is FontVariation:
		var v: FontVariation = (govde as FontVariation).duplicate()
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): SOZ_AGIRLIK}
		return v
	return govde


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
	# 2026-12-13: yazıların arkasındaki kopya haleler telefonda (web) bulanık duruyordu; yazılar keskin,
	# yalnız başlık şeridi ve skorun arkasında yumuşak ortam ışığı kalır.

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
	_soz_seridi_ciz(s, isima)
	if skor_degeri.visible and skor_degeri.label_settings != null and skor_degeri.size.y > 0.0:
		var sc: Color = skor_degeri.label_settings.font_color
		Isima.parilti(self, _skor_merkezi(), maxf(float(_skor_yazi_boyu) * 1.25, s * 0.12),
			Color(sc.r, sc.g, sc.b, 0.14 * isima))


# Söz şeridi (2026-12-13): yazının arkasında uçlara doğru sönen ince bir pankart — üst/alt çizgi, uçlarda
# elmas süs, hafif zemin ve birkaç saniyede bir soldan sağa geçen ışık. Bulanık hale yok, yazı keskin.
func _soz_seridi_ciz(s: float, isima: float) -> void:
	if not soz.visible or soz.text.is_empty() or soz.label_settings == null or soz.size.y <= 0.0:
		return
	var ls: LabelSettings = soz.label_settings
	var a: float = soz.modulate.a
	if a <= 0.01:
		return
	var renk: Color = ls.font_color
	var yazi_en: float = minf(ls.font.get_string_size(soz.text, HORIZONTAL_ALIGNMENT_LEFT, -1, ls.font_size).x,
		soz.size.x)
	var merkez: Vector2 = ust_kutu.position + soz.position + soz.size * 0.5
	var pay: float = maxf(float(ls.font_size) * 1.2, s * 0.04)
	var yari_en: float = minf(yazi_en * 0.5 + pay, ust_kutu.size.x * 0.5)
	var yari_boy: float = soz.size.y * 0.5 + float(ls.font_size) * 0.18
	var kenar := Color(renk, 0.0)
	var orta := Color(renk, 0.13 * a)
	# Zemin: ortası hafif dolu, uçlara doğru sönen bant.
	var sol := merkez.x - yari_en
	var sag := merkez.x + yari_en
	var ust := merkez.y - yari_boy
	var alt := merkez.y + yari_boy
	draw_polygon(PackedVector2Array([Vector2(sol, ust), Vector2(merkez.x, ust), Vector2(merkez.x, alt), Vector2(sol, alt)]),
		PackedColorArray([kenar, orta, orta, kenar]))
	draw_polygon(PackedVector2Array([Vector2(merkez.x, ust), Vector2(sag, ust), Vector2(sag, alt), Vector2(merkez.x, alt)]),
		PackedColorArray([orta, kenar, kenar, orta]))
	# Üst ve alt ince çizgi (ortada parlak).
	var cizgi := Color(renk, 0.85 * a)
	var kalin: float = maxf(s * 0.0035, 1.5)
	for y: float in [ust, alt]:
		draw_polyline_colors(PackedVector2Array([Vector2(sol, y), Vector2(merkez.x, y), Vector2(sag, y)]),
			PackedColorArray([kenar, cizgi, kenar]), kalin, true)
	# Uçlarda küçük elmaslar.
	var e: float = maxf(float(ls.font_size) * 0.22, 3.0)
	for x: float in [sol + pay * 0.35, sag - pay * 0.35]:
		var c := Vector2(x, merkez.y)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -e), c + Vector2(e * 0.7, 0), c + Vector2(0, e),
			c + Vector2(-e * 0.7, 0)]), Color(renk, 0.75 * a))
	# Geçen ışık: eğik parlak bant soldan sağa süzülür.
	var t: float = fmod(_anim_t, SOZ_PARLAMA_ARALIGI)
	if t < SOZ_PARLAMA_SURESI and isima > 0.0:
		var f: float = t / SOZ_PARLAMA_SURESI
		var bx: float = lerpf(sol - pay, sag + pay, f)
		var bant: float = pay * 0.9
		var egim: float = yari_boy * 0.8
		var isik := Color(Color.WHITE, 0.28 * a * isima * sin(f * PI))
		var bos := Color(Color.WHITE, 0.0)
		draw_polygon(PackedVector2Array([
			Vector2(bx - bant + egim, ust), Vector2(bx + egim, ust), Vector2(bx - egim, alt), Vector2(bx - bant - egim, alt),
		]), PackedColorArray([bos, isik, isik, bos]))
		draw_polygon(PackedVector2Array([
			Vector2(bx + egim, ust), Vector2(bx + bant + egim, ust), Vector2(bx + bant - egim, alt), Vector2(bx - egim, alt),
		]), PackedColorArray([isik, bos, bos, isik]))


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

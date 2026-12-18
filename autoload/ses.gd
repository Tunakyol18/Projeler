extends Node

# Müzikal kalkan (PLAN.md §18): her blok sıralı melodinin bir notasını çalar, altta akoru taşıyan
# yumuşak bir pad çalar, ayna/hak/ölüm anları o anki akordan gelir. Sesler araclar/ses_uret.py ile
# önceden üretilmiştir (sesler/<stil>/<ad>.ogg); burada yalnızca çalınır.
# - Notalar ve anlar NOTA_HAVUZU oynatıcılı havuzda çalar (yankı kuyrukları uzun); havuz dolunca
#   en eski kesilir. Pad iki ayrı oynatıcıda çapraz geçer, havuzdan etkilenmez.
# - Ayarlar: açık/kapalı ve düzey pad dahil her şeye uygulanır; stil (Fiziksel / Neon); arka tını
#   (pad) ayrıca kapatılabilir. Menüde pad ve demo notaları MENU_PAD_DB kadar kısık.
# - cal(ad): akordan bağımsız anlar (TEKLER: buton tıkı, bölüm sonu, menüden oyuna geçiş).
# - Hız kademesi (PLAN.md §21): pad aynı akorun kademe döngüsüne (pad_<akor>_<k>) çapraz geçer; yeni
#   döngü eskisinin çalma konumundan başlar, atışlar kaymaz. Menüde kademe 1.

signal calindi(ad: String)  # Çalınan her dosyanın kısa adı (ör. "nota_64", "pad_f").

const NOTA_HAVUZU := 24
const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC_DUCK: StringName = &"MusicDuck"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_UI: StringName = &"UI"
const UI_RANDOMIZER_ADLARI: Array[String] = ["tik_ana", "tik_ikincil", "kaydirici"]
const PAD_GECIS := 1.2      # Akor/stil değişiminde eski pad'in sönmesi (sn).
const PAD_ACILIS := 1.5     # Yeni pad'in açılması (sn).
const KATMAN_GECIS := 0.8   # Aynı çekirdekte kademe katmanı açılış/kapanış süresi (sn).
const CEKIRDEK_BPM := 120.0
const OLUM_SONMESI := 0.9   # Ölümde pad'in sönmesi (sn).
const KAYBETME_ACILIS := 1.0   # Bitiş ekranı Ant melodisinin açılması (sn).
const KAYBETME_SONMESI := 0.6  # Bitişten ayrılırken Ant'ın sönmesi (sn).
const MENU_PAD_DB := -22.0  # Menüde ve bölüm tamamlanınca pad çok kısık (PLAN.md §25).
const ARKA_KAZANC_DB := 6.0  # Arka tını (pad) kazancı (tüm çekirdekler eşit loudness'ta kalibre).
const CEKIRDEK_ARKA_DUZELTME_DB: Dictionary = {}  # Paket 2: tüm çekirdekler eşit kalibre, ek yama yok.
const SINIRLAYICI_ESIK_DB := -1.0  # Master kanalında kırpma önleyici tavan (dB).
const MENU_NOTA_DB := -8.0  # Menü demosu notaları ayrı sabitle kısık.
const MENU_GECISI := 1.0    # Menü ↔ oyun pad düzeyi geçişi (sn).
const SESSIZ_DB := -80.0
const TEKLER: Array[String] = ["tik", "bolum_sonu", "gecis"]
const EN_YUKSEK_KADEME := 4
# Ödül çubuğu tıkı: her dolum sınırında bir öncekinden tiz (mevcut nota dosyaları, 1. kademe).
const CUBUK_NOTALARI: Array[int] = [57, 59, 60, 62, 64, 67, 69]
# Seçili çekirdeğin ses dünyası: anlar, bitiş müzikleri ve tekler bu stil klasöründen çalar.
const CEKIRDEK_STILLERI: Dictionary = {
	"kristal": "fiziksel", "hilal": "fiziksel", "alev": "fiziksel",
	"kalp": "neon", "ruh": "neon", "reaktor": "neon", "nova": "neon",
}
const MAGAZA_CEKIRDEK_DB := -4.0  # Skinler çekirdek sekmesinde müzik net dinlenir.
const MAGAZA_OK_DB := -10.0       # Skinler ok/kalkan sekmesinde müzik nazik eşlik eder.
const KATMAN_KLASORU := "res://sesler/katman/"
const BAS_DB := -3.0              # Bas katmanı (ok notasına göre).
const ARMONI_DB := -7.0           # Armoni katmanı.
const PARILTI_DB := -6.0
const KIRILMA_SUSMA_DB := -12.0   # Kırılmada pad bu kadar kısılır…
const KIRILMA_SUSMA_SURE := 0.8   # …ve bu sürede eski düzeyine döner.
const KIL_PAYI_SUSMA_DB := -10.0  # Kıl payı ağır çekiminde pad "nefes tutma" kısılması.
const KIL_PAYI_SUSMA_SURE := 0.51 # Donma (0.06) + ağır çekim (0.45) boyunca geri açılır.
# Yetenek sesleri (spec §6.8; araclar/yetenek_sesleri.py üretir). Akorlular an_cal gibi
# sesler/<stil>/<an>_<akor>.ogg'dan, tekler (ritimden bağımsız) sesler/yetenek/<ad>.ogg'dan çalar.
const YETENEK_AKORLU: Array[String] = ["kalkan_hak", "yuk_1", "yuk_2", "yuk_3", "yuk_4", "ulti_hazir"]
const YETENEK_TEKLER: Array[String] = ["kalkan_tak", "ulti_ac", "kopya", "ulti_bitis"]
const YETENEK_KLASORU := "res://sesler/yetenek/"
# Ulti boyunca müzik (pad ve bitiş melodileri) MusicDuck bus'ındaki alçak geçirenle boğuklaşır.
const ULTI_FILTRE_KESIM_HZ := 650.0   # Ulti sürerken kesim frekansı.
const ULTI_FILTRE_ACIK_HZ := 20000.0  # Filtre açılırken başladığı / kapanırken döndüğü kesim (duyulmaz).
const ULTI_FILTRE_GIRIS := 0.25       # Kesimin inme süresi (sn).
const ULTI_FILTRE_CIKIS := 0.4        # Kesimin geri açılma süresi (sn); sonra efekt kapanır.

var acik := true
var duzey := 1.0
var muzik_duzeyi: float = 1.0
var efekt_duzeyi: float = 1.0
var stil := "fiziksel"  # Seçili çekirdekten türer (cekirdek_stili).
var cekirdek: String = CekirdekCizim.VARSAYILAN
var ok_skin: String = OkCizim.VARSAYILAN
var arka_tini := true
var kademe := 1
var seri_katman := 0
var muzik := Muzik.new()

var _notalar: Array[AudioStreamPlayer] = []
var _en_eski := 0
var _pad: Array[AudioStreamPlayer] = []
var _pad_zarf: Array[float] = [0.0, 0.0]
var _pad_cekirdek: Array[String] = ["", ""]  # Her pad oynatıcısında çalan çekirdek adı (çapraz geçişte kendi düzeltmesi sürsün).
var _pad_tweenleri: Array[Tween] = [null, null]
var _pad_katman_tweenleri: Array[Tween] = [null, null]
var _pad_syncler: Dictionary = {}  # klasör adı -> AudioStreamSynchronized (4 dikey katman)
var _pad_etkin := 0          # O an çalan (ya da açılan) pad oynatıcısı.
var _pad_dosya := ""         # Etkin pad'in dosyası.
var _pad_istendi := false    # Ses kapatılıp açılınca pad geri gelsin mi?
var _pad_seviye := 1.0       # O anki menü/oyun seviyesi (geçiş sırasında arada).
var _hedef_seviye := 1.0     # Menüde db_to_linear(MENU_PAD_DB), oyunda 1.
var _menude := false
var _magaza_acik := false
var _magaza_sekme := "cekirdek"
var _nota_seviye := 1.0      # Menüde db_to_linear(MENU_NOTA_DB), oyunda 1.
var _seviye_tweeni: Tween
var _pad_kisilma := 1.0      # Kırılma / kıl payı sırasında geçici pad kısılması (menüyle çakışmaz).
var _kisilma_tween: Tween
var _son_dosya := ""
var _son_nota_db := 0.0
var _son_ui_db := 0.0
var _akislar := {}
var _ui_oynatici: AudioStreamPlayer
var _ui_randomizerlar: Dictionary = {}
var _kaybetme: AudioStreamPlayer
var _kaybetme_zarf := 0.0
var _kaybetme_tween: Tween
var _kaybetme_dosya := ""
var _kaybetme_turu: String = "normal"
var _kaybetme_istendi := false
var _ulti_filtre_acik := false
var _ulti_filtre_tween: Tween


# Oynatıcılar _init'te kurulur: mantık (melodi, akor, pad durumu, calindi) ağaçta olmadan da çalışır
# ve test edilebilir; gerçek çalma (play) yalnızca ağaçtayken olur.
func _init() -> void:
	for i in NOTA_HAVUZU:
		var oynatici := AudioStreamPlayer.new()
		oynatici.bus = BUS_SFX
		add_child(oynatici)
		_notalar.append(oynatici)
	for i in 2:
		var oynatici := AudioStreamPlayer.new()
		oynatici.bus = BUS_MUSIC
		oynatici.volume_db = SESSIZ_DB
		add_child(oynatici)
		_pad.append(oynatici)
	_kaybetme = AudioStreamPlayer.new()
	_kaybetme.bus = BUS_MUSIC
	_kaybetme.volume_db = SESSIZ_DB
	add_child(_kaybetme)
	_ui_oynatici = AudioStreamPlayer.new()
	_ui_oynatici.bus = BUS_UI
	_ui_oynatici.max_polyphony = 4
	add_child(_ui_oynatici)


func _ready() -> void:
	var kayit := get_node_or_null("/root/Kayit") if is_inside_tree() else null
	if kayit != null:
		acik = kayit.ses_acik
		duzey = kayit.ses_duzeyi
		arka_tini = kayit.arka_tini
		muzik_duzeyi = kayit.muzik_duzeyi if "muzik_duzeyi" in kayit else (duzey if arka_tini else 0.0)
		efekt_duzeyi = kayit.efekt_duzeyi if "efekt_duzeyi" in kayit else duzey
		if CekirdekCizim.gecerli_mi(kayit.skin):
			cekirdek = kayit.skin
		if OkCizim.gecerli_mi(kayit.ok_skin):
			ok_skin = kayit.ok_skin
	stil = cekirdek_stili(cekirdek)
	_sinirlayici_kur()
	_bus_durumlarini_uygula()


# Master bus'ta kırpma önleyici yoksa ekler; kazanç artınca ses patlamaz.
func _sinirlayici_kur() -> void:
	for i in AudioServer.get_bus_effect_count(0):
		var etki := AudioServer.get_bus_effect(0, i)
		if etki is AudioEffectHardLimiter or etki is AudioEffectLimiter:
			return
	var sinirlayici := AudioEffectHardLimiter.new()
	sinirlayici.ceiling_db = SINIRLAYICI_ESIK_DB
	AudioServer.add_bus_effect(0, sinirlayici)


# --- Melodi ve anlar ---

func blok() -> void:
	if not acik:
		return
	var midi: int = muzik.blok_notasi()
	var taban_db: float = linear_to_db(_nota_seviye)
	_cal_yol(ok_nota_yolu(ok_skin, midi, kademe), ok_nota_adi(ok_skin, midi, kademe), taban_db)
	if _menude or seri_katman <= 0:
		return
	var bas_ad := "bas_%d" % muzik.bas_notasi()
	_cal_yol(KATMAN_KLASORU + bas_ad + ".ogg", bas_ad, taban_db + BAS_DB)
	if seri_katman >= 2:
		var harm: int = Muzik.armoni_notasi(midi)
		_cal_yol(ok_nota_yolu(ok_skin, harm, kademe), ok_nota_adi(ok_skin, harm, kademe), taban_db + ARMONI_DB)
	if seri_katman >= 3:
		_cal_yol(KATMAN_KLASORU + "parilti.ogg", "parilti", taban_db + PARILTI_DB)


# Seri katmanı değişimi (tatmin paketi §5.3): yükselişte katman açılış motifi çalar.
func seri_katmani(k: int) -> void:
	var hedef: int = clampi(k, 0, 3)
	var onceki: int = seri_katman
	seri_katman = hedef
	muzik.katman = hedef
	if hedef > onceki:
		_katman_cal("katman_%d" % hedef)


# Seri kırılması: kaset durması sesi + pad kısılıp geri gelir + katman sıfırlanır.
func seri_kirildi() -> void:
	kirilma()
	_pad_kis(KIRILMA_SUSMA_DB, KIRILMA_SUSMA_SURE)
	seri_katmani(0)


# Öğretici geri sarması: mevcut kaset durması sesi (yeni dosya üretmeden).
func kirilma() -> void:
	_katman_cal("kirilma")


# Azim (ruh) çekirdeği: ok değince çatlama sesi, devam edilmeyip parçalanırken ikinci kırılma sesi.
const RUH_KLASORU := "res://sesler/cekirdek/ruh/"


func ruh_catladi() -> void:
	_cal_yol(RUH_KLASORU + "kirilma.ogg", "ruh_kirilma", linear_to_db(_nota_seviye))


func ruh_parcalandi() -> void:
	_cal_yol(RUH_KLASORU + "parcalanma.ogg", "ruh_parcalanma", linear_to_db(_nota_seviye))


func _katman_cal(ad: String, ek_db: float = 0.0) -> void:
	_cal_yol(KATMAN_KLASORU + ad + ".ogg", ad, linear_to_db(_nota_seviye) + ek_db)


# Skinler mağazasında bir okun sesini dinletir; seçili oku değiştirmez, menü kısıklığına takılmaz.
func ok_onizle(skin_adi: String, midi: int = 64, kademe_: int = 1) -> void:
	if not acik or not OkCizim.gecerli_mi(skin_adi):
		return
	var k: int = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	_cal_yol(ok_nota_yolu(skin_adi, midi, k), ok_nota_adi(skin_adi, midi, k), 0.0)


# Ödül çubuğu tıkı: bitiş ekranında çubuk dolarken sırayla yükselen kısa nota (seçili okun sesiyle).
func cubuk_tiki(adim: int) -> void:
	var midi: int = CUBUK_NOTALARI[clampi(adim, 0, CUBUK_NOTALARI.size() - 1)]
	_cal_yol(ok_nota_yolu(ok_skin, midi, 1), ok_nota_adi(ok_skin, midi, 1), linear_to_db(_nota_seviye))


# Görevlerden ok toplama sesleri (2026-12-13): blok notalarından ayrı, parlak "ödül" ailesi
# (araclar/topla_sesleri.py üretir). Varışlar La minör pentatonik yükselir, son varış La majör akor.
const TOPLA_KLASORU := "res://sesler/arayuz/"
const TOPLA_VARIS_SAYISI := 8


static func topla_adi(varis: int) -> String:
	return "topla_%d" % clampi(varis, 1, TOPLA_VARIS_SAYISI)


# i. ok varışı (1'den başlar; 8'den sonrası en tiz notada kalır).
func topla_sesi(varis: int) -> void:
	_arayuz_cal(topla_adi(varis))


func topla_son() -> void:
	_arayuz_cal("topla_son")


func topla_patla() -> void:
	_arayuz_cal("topla_patla")


func topla_firlat() -> void:
	_arayuz_cal("topla_firlat")


# Seri sayacı (tatmin paketi §7): kalkan motifinin son iki notası (Si→Do) + 60 Hz bum.
# 1..5 yükselir, sonra 3-4-5 döner (seri_notasi). Katman eşiklerinde üst üste binmesin diye
# SeriGostergesi katman eşiğinde bu çağrıyı atlar (yerine seri_katmani() katman_<k>.ogg çalar).
func seri_basamak(basamak_no: int) -> void:
	if basamak_no <= 0:
		return
	_katman_cal("seri_basamak_%d" % seri_notasi(basamak_no))


# Seri notası: 1–5. basamak yükselir, sonra orta perdede (3-4-5) döner; tiz notalara çıkıp incelmez
# (2026-12-13: uzun seride ses çok inceliyordu).
const SERI_NOTA_TAVANI := 5


static func seri_notasi(basamak_no: int) -> int:
	if basamak_no <= SERI_NOTA_TAVANI:
		return maxi(basamak_no, 1)
	return 3 + (basamak_no - SERI_NOTA_TAVANI - 1) % 3


func kil_payi() -> void:
	_katman_cal("kil_payi")
	_pad_kis(KIL_PAYI_SUSMA_DB, KIL_PAYI_SUSMA_SURE)


func _arayuz_cal(ad: String) -> void:
	ui_cal(ad)


# Arayüz sesleri (UI bus, MENU_NOTA_DB kısıklığından etkilenmez; tık/kaydırıcı hafif varyasyonlu).
func ui_cal(ad: String) -> void:
	if not acik or _ui_oynatici == null:
		return
	var yol := TOPLA_KLASORU + ad + ".ogg"
	var akis := _ui_akisi(ad, yol)
	if akis == null:
		return
	_ui_oynatici.stream = akis
	_ui_oynatici.volume_db = 0.0
	_son_ui_db = 0.0
	if is_inside_tree():
		_ui_oynatici.play()
	_son_dosya = yol
	calindi.emit(ad)


func _ui_akisi(ad: String, yol: String) -> AudioStream:
	if ad in UI_RANDOMIZER_ADLARI:
		if not _ui_randomizerlar.has(ad):
			var temel := _akis(yol)
			if temel == null:
				return null
			var rnd := AudioStreamRandomizer.new()
			rnd.add_stream(-1, temel)
			rnd.random_pitch_semitones = 0.35
			rnd.random_volume_offset_db = 0.8
			_ui_randomizerlar[ad] = rnd
		return _ui_randomizerlar[ad]
	return _akis(yol)


func cekirdek_sec(yeni: String) -> void:
	if not CekirdekCizim.gecerli_mi(yeni) or yeni == cekirdek:
		return
	cekirdek = yeni
	stil = cekirdek_stili(yeni)
	if _pad_istendi:
		pad_baslat()
	if _kaybetme_istendi:
		kaybetme_baslat(_kaybetme_turu)


func ok_skin_sec(yeni: String) -> void:
	if OkCizim.gecerli_mi(yeni):
		ok_skin = yeni


# Skinler ekranı açıkken pad net dinlensin; kapanınca menü düzeyine döner.
func magaza_modu(etkin: bool, sekme: String = "cekirdek") -> void:
	_magaza_acik = etkin
	_magaza_sekme = sekme
	_seviye_uygula()


# an: "ayna_ac", "ayna_kir", "hak", "olum" — o anki akorla.
func an_cal(an: String) -> void:
	_cal("%s_%s" % [an, muzik.akor_adi()])


# Yetenek sesi (YETENEK_AKORLU o anki akorla, YETENEK_TEKLER tek dosya); bilinmeyen anahtar sessiz geçer.
func yetenek_cal(anahtar: String) -> void:
	if anahtar in YETENEK_AKORLU:
		an_cal(anahtar)
	elif anahtar in YETENEK_TEKLER:
		_cal_yol(YETENEK_KLASORU + anahtar + ".ogg", anahtar, linear_to_db(_nota_seviye))


# Ulti müzik filtresi: açılınca kesim ULTI_FILTRE_KESIM_HZ'e iner, kapanınca geri açılıp efekt kapanır.
# Kapatma her zaman güvenlidir (kosu_basladi ve menu_modu(true) da çağırır, filtre takılı kalmaz).
func ulti_filtre(etkin: bool) -> void:
	var bus: int = AudioServer.get_bus_index(BUS_MUSIC_DUCK)
	if bus == -1:
		_ulti_filtre_acik = etkin
		return
	var sira := ulti_filtre_sirasi()
	if etkin == _ulti_filtre_acik and (etkin or not AudioServer.is_bus_effect_enabled(bus, sira)):
		return
	_ulti_filtre_acik = etkin
	var filtre := AudioServer.get_bus_effect(bus, sira) as AudioEffectLowPassFilter
	if _ulti_filtre_tween:
		_ulti_filtre_tween.kill()
		_ulti_filtre_tween = null
	var hedef: float = ULTI_FILTRE_KESIM_HZ if etkin else ULTI_FILTRE_ACIK_HZ
	if etkin and not AudioServer.is_bus_effect_enabled(bus, sira):
		filtre.cutoff_hz = ULTI_FILTRE_ACIK_HZ
		AudioServer.set_bus_effect_enabled(bus, sira, true)
	if not is_inside_tree():
		filtre.cutoff_hz = hedef
		AudioServer.set_bus_effect_enabled(bus, sira, etkin)
		return
	# Kesim logaritmik ilerler: kulak oktavları eşit duyar.
	var bas: float = filtre.cutoff_hz
	_ulti_filtre_tween = create_tween()
	_ulti_filtre_tween.tween_method(func(oran: float): filtre.cutoff_hz = bas * pow(hedef / bas, oran),
		0.0, 1.0, ULTI_FILTRE_GIRIS if etkin else ULTI_FILTRE_CIKIS)
	if not etkin:
		_ulti_filtre_tween.tween_callback(func(): AudioServer.set_bus_effect_enabled(bus, sira, false))


func ulti_filtre_acik() -> bool:
	return _ulti_filtre_acik


# MusicDuck'taki ulti alçak geçireninin sırası; yoksa kapalı olarak eklenir (testlerde çok Ses örneği olur).
func ulti_filtre_sirasi() -> int:
	var bus: int = AudioServer.get_bus_index(BUS_MUSIC_DUCK)
	if bus == -1:
		return -1
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectLowPassFilter:
			return i
	var filtre := AudioEffectLowPassFilter.new()
	filtre.cutoff_hz = ULTI_FILTRE_ACIK_HZ
	AudioServer.add_bus_effect(bus, filtre)
	var sira: int = AudioServer.get_bus_effect_count(bus) - 1
	AudioServer.set_bus_effect_enabled(bus, sira, false)
	return sira


# Yeni koşu / bölüm: melodi ve akor baştan, pad tam düzeyde ve verilen hız kademesinde.
func kosu_basladi(kademe_ := 1) -> void:
	muzik.sifirla()
	seri_katman = 0
	_pad_kisilma_sifirla()
	ulti_filtre(false)
	kademe = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	menu_modu(false)
	pad_baslat()


func saldiri_degisti() -> void:
	muzik.akor_ilerlet()  # Anlar yeni akordan çalar; çekirdek müziği kesintisiz sürer.


# Hız kademesi değişti: çalan pad yeni kademeye geçer; pad susukken yalnızca hatırlanır.
func hiz_kademesi(yeni: int) -> void:
	yeni = clampi(yeni, 1, EN_YUKSEK_KADEME)
	if yeni == kademe:
		return
	kademe = yeni
	if pad_caliyor():
		pad_baslat()


func _cal(ad: String) -> void:
	_cal_yol(dosya_yolu(stil, ad), ad, linear_to_db(_nota_seviye))


func _cal_yol(yol: String, ad: String, temel_db: float) -> void:
	if not acik or _notalar.is_empty():
		return
	var akis := _akis(yol)
	if akis == null:
		return
	var caliyor: Array[bool] = []
	for oynatici in _notalar:
		caliyor.append(oynatici.playing)
	var secilen := oynatici_sec(caliyor, _en_eski)
	if caliyor[secilen]:
		_en_eski = (_en_eski + 1) % _notalar.size()
	var oynatici := _notalar[secilen]
	oynatici.stream = akis
	oynatici.volume_db = maxf(temel_db, SESSIZ_DB)
	_son_nota_db = oynatici.volume_db
	if is_inside_tree():
		oynatici.play()
	_son_dosya = yol
	calindi.emit(ad)


# --- Pad ---

# Çekirdek arka plan müziği: 4 dikey katman tek AudioStreamSynchronized içinde sıfır kaymayla döner.
# Aynı çekirdekte kademe değişince oynatıcı kesilmez, yalnızca katman hacimleri tween'lenir;
# çekirdek değişince iki oynatıcı arasında çapraz geçiş yapılır.
func pad_baslat() -> void:
	_pad_istendi = true
	if not acik or not arka_tini or _pad.is_empty():
		return
	var ad := "%s_arka_%d" % [cekirdek, kademe]
	var yol := cekirdek_arka_yolu(cekirdek, kademe)
	if yol.is_empty():
		_pad_kes()
		return
	if yol == _pad_dosya:
		return
	var sync := _pad_sync_olustur(cekirdek)
	if sync == null:
		return
	var kaynak_klasoru: String = yol.get_base_dir() + "/"
	# Aynı çekirdek zaten etkin oynatıcıdaysa: oynatıcıyı kesmeden yalnızca katman hacimlerini güncelle.
	if _pad_dosya != "" and _pad_dosya.begins_with(kaynak_klasoru) and _pad[_pad_etkin].stream == sync:
		_pad_dosya = yol
		_pad_katmanlari_uygula(_pad_etkin, sync, kademe, KATMAN_GECIS)
		calindi.emit(ad)
		return
	if _pad_dosya != "" or _pad[_pad_etkin].playing:  # Çalan ya da sönmekte olan: öbür oynatıcıya geç.
		if _pad_dosya != "":
			_pad_zarf_tweeni(_pad_etkin, 0.0, PAD_GECIS)
		_pad_etkin = 1 - _pad_etkin
	_pad_dosya = yol
	_pad_cekirdek[_pad_etkin] = cekirdek
	_pad_katmanlari_uygula(_pad_etkin, sync, kademe, 0.0)
	var oynatici := _pad[_pad_etkin]
	oynatici.stream = sync
	_pad_zarf[_pad_etkin] = 0.0
	_pad_sesi_guncelle()
	if is_inside_tree():
		oynatici.play()
	_pad_zarf_tweeni(_pad_etkin, 1.0, PAD_ACILIS)
	calindi.emit(ad)


func pad_sync_akisi() -> AudioStreamSynchronized:
	if _pad.is_empty():
		return null
	return _pad[_pad_etkin].stream as AudioStreamSynchronized


func _pad_sync_olustur(cekirdek_adi: String) -> AudioStreamSynchronized:
	var ilk_yol := cekirdek_arka_yolu(cekirdek_adi, 1)
	var klasor := ilk_yol.get_base_dir()
	if _pad_syncler.has(klasor):
		return _pad_syncler[klasor]
	var sync := AudioStreamSynchronized.new()
	sync.stream_count = EN_YUKSEK_KADEME
	var yuklenen := 0
	for i in EN_YUKSEK_KADEME:
		var a := _akis(cekirdek_arka_yolu(cekirdek_adi, i + 1))
		if a == null:
			continue
		if a is AudioStreamOggVorbis:
			a.loop = true
			a.bpm = CEKIRDEK_BPM
			a.bar_beats = 4
		sync.set_sync_stream(i, a)
		sync.set_sync_stream_volume(i, 0.0 if i == 0 else SESSIZ_DB)
		yuklenen += 1
	if yuklenen == 0:
		return null
	_pad_syncler[klasor] = sync
	return sync


func _pad_katmanlari_uygula(oynatici_idx: int, sync: AudioStreamSynchronized, hedef_kademe: int, sure: float) -> void:
	if _pad_katman_tweenleri[oynatici_idx]:
		_pad_katman_tweenleri[oynatici_idx].kill()
		_pad_katman_tweenleri[oynatici_idx] = null
	if not is_inside_tree() or sure <= 0.0:
		for i in EN_YUKSEK_KADEME:
			sync.set_sync_stream_volume(i, 0.0 if i < hedef_kademe else SESSIZ_DB)
		return
	var tw: Tween = null
	for i in EN_YUKSEK_KADEME:
		var bas: float = sync.get_sync_stream_volume(i)
		var hedef: float = 0.0 if i < hedef_kademe else SESSIZ_DB
		if absf(bas - hedef) < 0.05:
			sync.set_sync_stream_volume(i, hedef)
			continue
		if tw == null:
			tw = create_tween().set_parallel(true)
		tw.tween_method(func(v: float): sync.set_sync_stream_volume(i, v), bas, hedef, sure)
	_pad_katman_tweenleri[oynatici_idx] = tw


func pad_sustur(sure: float) -> void:
	_pad_istendi = false
	_pad_dosya = ""
	for i in _pad.size():
		if sure <= 0.0:
			_pad_durdur(i)
		elif _pad[i].playing:
			_pad_zarf_tweeni(i, 0.0, sure)


# Bir pad etkin mi (açılıyor ya da çalıyor; sönmekte olan sayılmaz).
func pad_caliyor() -> bool:
	return _pad_dosya != ""


# Menüde pad MENU_PAD_DB kadar kısık; oyuna geçince MENU_GECISI sn'de tam düzeye çıkar.
func menu_modu(menude: bool) -> void:
	if menude:
		hiz_kademesi(1)  # Menü ve bitiş ekranında sakin pad.
		seri_katman = 0
		muzik.katman = 0
		_pad_kisilma_sifirla()
		ulti_filtre(false)
	_menude = menude
	_nota_seviye = db_to_linear(MENU_NOTA_DB) if menude else 1.0
	_seviye_uygula()


func _hedef_pad_seviyesi() -> float:
	if _magaza_acik:
		return db_to_linear(MAGAZA_CEKIRDEK_DB if _magaza_sekme == "cekirdek" else MAGAZA_OK_DB)
	return db_to_linear(MENU_PAD_DB) if _menude else 1.0


func _seviye_uygula() -> void:
	var hedef := _hedef_pad_seviyesi()
	_hedef_seviye = hedef
	if _seviye_tweeni:
		_seviye_tweeni.kill()
	if not is_inside_tree() or not _pad[_pad_etkin].playing:
		_pad_seviye = hedef
		_pad_sesi_guncelle()
		return
	_seviye_tweeni = create_tween()
	_seviye_tweeni.tween_method(func(v: float):
		_pad_seviye = v
		_pad_sesi_guncelle(), _pad_seviye, hedef, MENU_GECISI)


# Menü/oyun seviyesinin hedefi (geçiş sürerken de).
func pad_seviyesi() -> float:
	return _hedef_seviye


func pad_dosyasi() -> String:
	return _pad_dosya


func _pad_zarf_tweeni(i: int, hedef: float, sure: float) -> void:
	if _pad_tweenleri[i]:
		_pad_tweenleri[i].kill()
	if not is_inside_tree():
		_pad_zarf[i] = hedef
		if hedef <= 0.0:
			_pad_durdur(i)
		return
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_pad_zarf[i] = v
		_pad_sesi_guncelle(), _pad_zarf[i], hedef, sure)
	if hedef <= 0.0:
		tw.tween_callback(_pad_durdur.bind(i))
	_pad_tweenleri[i] = tw


func _pad_durdur(i: int) -> void:
	if _pad_tweenleri[i]:
		_pad_tweenleri[i].kill()
		_pad_tweenleri[i] = null
	_pad_zarf[i] = 0.0
	_pad_cekirdek[i] = ""
	_pad[i].stop()
	_pad_sesi_guncelle()


# Pad'i geçici olarak db kadar kısar, sure sn içinde 1.0'a döndürür (menü düzeyiyle çakışmaz).
func _pad_kis(db: float, sure: float) -> void:
	if _kisilma_tween:
		_kisilma_tween.kill()
		_kisilma_tween = null
	_pad_kisilma = db_to_linear(db)
	_pad_sesi_guncelle()
	if not is_inside_tree() or sure <= 0.0:
		_pad_kisilma = 1.0
		_pad_sesi_guncelle()
		return
	_kisilma_tween = create_tween()
	_kisilma_tween.tween_method(func(v: float):
		_pad_kisilma = v
		_pad_sesi_guncelle(), _pad_kisilma, 1.0, sure)


func _pad_kisilma_sifirla() -> void:
	if _kisilma_tween:
		_kisilma_tween.kill()
		_kisilma_tween = null
	_pad_kisilma = 1.0
	_music_duck_guncelle()


# MusicDuck bus'ı: menü/mağaza seviyesi × geçici kısılma (oyuncunun Music kaydırıcısına dokunmaz).
func _music_duck_guncelle() -> void:
	var idx: int = AudioServer.get_bus_index(BUS_MUSIC_DUCK)
	if idx == -1:
		return
	var carpan: float = clampf(_pad_seviye * _pad_kisilma, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, carpan <= 0.0001)
	if carpan > 0.0001:
		AudioServer.set_bus_volume_db(idx, maxf(linear_to_db(carpan), SESSIZ_DB))


# Pad oynatıcısı düzeyi: çapraz geçiş zarfı × (arka kazanç + çekirdek düzeltmesi).
# Menü/kısılma MusicDuck bus'ında, oyuncu müzik düzeyi Music bus'ında uygulanır.
func _pad_sesi_guncelle() -> void:
	_music_duck_guncelle()
	for i in _pad.size():
		var cekirdek_adi: String = _pad_cekirdek[i] if _pad_cekirdek[i] != "" else cekirdek
		var kazanc_db: float = ARKA_KAZANC_DB + float(CEKIRDEK_ARKA_DUZELTME_DB.get(cekirdek_adi, 0.0))
		var dogrusal := _pad_zarf[i] * db_to_linear(kazanc_db)
		_pad[i].volume_db = maxf(linear_to_db(dogrusal), SESSIZ_DB) if dogrusal > 0.0 else SESSIZ_DB


# --- Bitiş melodileri (Ant, Taç, Kıl Payı, Ufak Takılma) ---

func kaybetme_baslat(tur: String = "normal") -> void:
	_kaybetme_turu = tur
	_kaybetme_istendi = true
	if not acik or _kaybetme == null:
		return
	var ad: String = bitis_dosya_adi(_kaybetme_turu)
	var yol: String = dosya_yolu(stil, ad)
	if yol == _kaybetme_dosya:
		return
	var akis := _akis(yol)
	if akis == null:
		return
	if akis is AudioStreamOggVorbis:
		akis.loop = true
	var ayni_tur: bool = _kaybetme_dosya.ends_with("/" + ad + ".ogg")
	var stil_gecisi: bool = ayni_tur and _kaybetme.playing
	var konum := _kaybetme.get_playback_position() if stil_gecisi else 0.0
	_kaybetme_dosya = yol
	_kaybetme.stream = akis
	if not stil_gecisi:
		_kaybetme_zarf = 0.0
	_kaybetme_sesi_guncelle()
	if is_inside_tree():
		_kaybetme.play(fmod(konum, akis.get_length()) if akis.get_length() > 0.0 else 0.0)
	if not stil_gecisi or _kaybetme_zarf < 1.0:
		_kaybetme_zarf_tweeni(1.0, KAYBETME_ACILIS)
	calindi.emit(ad)


func kaybetme_sustur(sure := KAYBETME_SONMESI) -> void:
	_kaybetme_istendi = false
	_kaybetme_dosya = ""
	if sure <= 0.0 or not _kaybetme.playing:
		_kaybetme_durdur()
	else:
		_kaybetme_zarf_tweeni(0.0, sure)


func kaybetme_caliyor() -> bool:
	return _kaybetme_dosya != ""


func _kaybetme_zarf_tweeni(hedef: float, sure: float) -> void:
	if _kaybetme_tween:
		_kaybetme_tween.kill()
	if not is_inside_tree():
		_kaybetme_zarf = hedef
		if hedef <= 0.0:
			_kaybetme_durdur()
		return
	_kaybetme_tween = create_tween()
	_kaybetme_tween.tween_method(func(v: float):
		_kaybetme_zarf = v
		_kaybetme_sesi_guncelle(), _kaybetme_zarf, hedef, sure)
	if hedef <= 0.0:
		_kaybetme_tween.tween_callback(_kaybetme_durdur)


func _kaybetme_durdur() -> void:
	if _kaybetme_tween:
		_kaybetme_tween.kill()
		_kaybetme_tween = null
	_kaybetme_zarf = 0.0
	if _kaybetme != null:
		_kaybetme.stop()
	_kaybetme_sesi_guncelle()


func _kaybetme_kes() -> void:
	var istendi := _kaybetme_istendi
	kaybetme_sustur(0.0)
	_kaybetme_istendi = istendi


func _kaybetme_sesi_guncelle() -> void:
	if _kaybetme == null:
		return
	if _kaybetme_zarf <= 0.0001:
		_kaybetme.volume_db = SESSIZ_DB
	else:
		_kaybetme.volume_db = maxf(linear_to_db(_kaybetme_zarf), SESSIZ_DB)


# --- Ayarlar ve Bus Yönetimi ---

func bus_duzeyi_uygula(bus_adi: StringName, deger01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_adi)
	if idx == -1:
		push_error("Ses bus'ı bulunamadı: %s" % String(bus_adi))
		return
	var g: float = clampf(deger01, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, g <= 0.0)
	if g > 0.0:
		AudioServer.set_bus_volume_linear(idx, g * g)


func _bus_durumlarini_uygula() -> void:
	var master_idx: int = AudioServer.get_bus_index(BUS_MASTER)
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, not acik)
	bus_duzeyi_uygula(BUS_MUSIC, muzik_duzeyi if arka_tini else 0.0)
	bus_duzeyi_uygula(BUS_SFX, efekt_duzeyi)
	bus_duzeyi_uygula(BUS_UI, efekt_duzeyi)
	_music_duck_guncelle()


func muzik_duzeyi_ayarla(yeni: float) -> void:
	muzik_duzeyi = clampf(yeni, 0.0, 1.0)
	bus_duzeyi_uygula(BUS_MUSIC, muzik_duzeyi if arka_tini else 0.0)


func efekt_duzeyi_ayarla(yeni: float) -> void:
	efekt_duzeyi = clampf(yeni, 0.0, 1.0)
	bus_duzeyi_uygula(BUS_SFX, efekt_duzeyi)
	bus_duzeyi_uygula(BUS_UI, efekt_duzeyi)


func acik_ayarla(yeni: bool) -> void:
	acik = yeni
	var master_idx: int = AudioServer.get_bus_index(BUS_MASTER)
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, not acik)
	if not acik:
		for oynatici in _notalar:
			oynatici.stop()
		_pad_kes()
		_kaybetme_kes()
	else:
		if _pad_istendi:
			pad_baslat()
		if _kaybetme_istendi:
			kaybetme_baslat(_kaybetme_turu)


func arka_tini_ayarla(yeni: bool) -> void:
	arka_tini = yeni
	bus_duzeyi_uygula(BUS_MUSIC, muzik_duzeyi if arka_tini else 0.0)
	if not arka_tini:
		_pad_kes()
	elif _pad_istendi:
		pad_baslat()


# Pad'i hemen susturur ama istenmiş olduğunu unutmaz (ayar geri açılınca döner).
func _pad_kes() -> void:
	var istendi := _pad_istendi
	pad_sustur(0.0)
	_pad_istendi = istendi


func duzey_ayarla(yeni: float) -> void:
	duzey = clampf(yeni, 0.0, 1.0)
	muzik_duzeyi_ayarla(duzey)
	efekt_duzeyi_ayarla(duzey)
	_pad_sesi_guncelle()
	_kaybetme_sesi_guncelle()


# --- Yer tutucu ve yardımcılar ---

func cal(ad: String) -> void:
	if ad in TEKLER:
		_cal(ad)


func son_dosya() -> String:
	return _son_dosya


func son_nota_db() -> float:
	return _son_nota_db


func son_ui_db() -> float:
	return _son_ui_db


func nota_oynatici_sayisi() -> int:
	return _notalar.size()


func _akis(yol: String) -> AudioStream:
	if not _akislar.has(yol):
		_akislar[yol] = load(yol) if ResourceLoader.exists(yol) else null
	return _akislar[yol]


# Çekirdeğin arka plan döngüsü: kademe 1..4 aynı bestenin birebir hizalı katmanlarıdır.
static func cekirdek_arka_yolu(cekirdek_adi: String, kademe_: int) -> String:
	# Kendi müzik klasörü olan çekirdek (ör. İnci, PLAN.md §45) onu kullanır; yoksa ses kaynağınınkini.
	# Ses kaynağı boş string ise (ör. Yeşil Ruh) arka plan müziği yoktur.
	var klasor: String = cekirdek_adi
	if not ResourceLoader.exists("res://sesler/cekirdek/%s/arka_1.ogg" % cekirdek_adi):
		klasor = cekirdek_ses_kaynagi(cekirdek_adi)
		if klasor.is_empty():
			return ""
	return "res://sesler/cekirdek/%s/arka_%d.ogg" % [klasor, clampi(kademe_, 1, EN_YUKSEK_KADEME)]


static func cekirdek_stili(cekirdek_adi: String) -> String:
	return String(CEKIRDEK_STILLERI.get(cekirdek_ses_kaynagi(cekirdek_adi), "fiziksel"))


# Yeni skinlerin ses kaynağı: eşlenmişse o adın ses dünyası (ok/çekirdek), değilse kendisi.
static func ok_ses_kaynagi(ad: String) -> String:
	return String(OkCizim.SES_KAYNAGI.get(ad, ad))


static func cekirdek_ses_kaynagi(ad: String) -> String:
	return String(CekirdekCizim.SES_KAYNAGI.get(ad, ad))


# Standart ok (kalp) Neon notalarını kullanır; diğer oklar sesler/oklar/<ok>/ altındadır.
static func ok_nota_yolu(skin_adi: String, midi: int, kademe_: int) -> String:
	var kaynak: String = ok_ses_kaynagi(skin_adi)
	var k: int = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	if kaynak == "kalp":
		return dosya_yolu("neon", nota_adi(midi, k))
	return "res://sesler/oklar/%s/nota_%d_%d.ogg" % [kaynak, midi, k]


# calindi sinyalinde yayılan kısa ad: kaynak "kalp" ise nota_<midi>, değilse ok_<kaynak>_<midi>_<kademe>.
static func ok_nota_adi(skin_adi: String, midi: int, kademe_: int) -> String:
	var kaynak: String = ok_ses_kaynagi(skin_adi)
	var k: int = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	return nota_adi(midi, k) if kaynak == "kalp" else "ok_%s_%d_%d" % [kaynak, midi, k]


# 1. kademe bugünkü pad_<akor>; 2–4 pad_<akor>_<kademe> (PLAN.md §21).
static func pad_adi(akor: String, kademe_: int) -> String:
	var k := clampi(kademe_, 1, EN_YUKSEK_KADEME)
	return "pad_" + akor if k == 1 else "pad_%s_%d" % [akor, k]


# 1. kademe bugünkü nota_<midi>; 2–4 nota_<midi>_<kademe>.
static func nota_adi(midi: int, kademe_: int) -> String:
	var k: int = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	return "nota_%d" % midi if k == 1 else "nota_%d_%d" % [midi, k]


static func bitis_dosya_adi(tur: String) -> String:
	match tur:
		"rekor":
			return "bitis_rekor"
		"yakin":
			return "bitis_yakin"
		"erken":
			return "bitis_erken"
		_:
			return "kaybetme_dongusu"


static func dosya_yolu(stil_: String, ad: String) -> String:
	return "res://sesler/%s/%s.ogg" % [stil_, ad]


# Sesin kendi hacmi + ayardaki düzey. Düzey algıya uygun olsun diye karesiyle uygulanır.
static func hacim_hesapla(hacim_db: float, duzey_: float) -> float:
	if duzey_ <= 0.001:
		return SESSIZ_DB
	return maxf(hacim_db + linear_to_db(duzey_ * duzey_), SESSIZ_DB)


# rastgele 0 → 1 iken perde temel × (1 − oynama) → temel × (1 + oynama).
static func perde_sec(temel: float, oynama: float, rastgele: float) -> float:
	return temel * (1.0 + oynama * (2.0 * rastgele - 1.0))


# İlk boştaki oynatıcı; hepsi çalıyorsa en eskisi.
static func oynatici_sec(caliyor: Array, en_eski: int) -> int:
	for i in caliyor.size():
		if not caliyor[i]:
			return i
	return en_eski

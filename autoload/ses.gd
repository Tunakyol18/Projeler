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

const STILLER: Array[String] = ["fiziksel", "neon"]
const NOTA_HAVUZU := 16
const PAD_GECIS := 1.2      # Akor/stil değişiminde eski pad'in sönmesi (sn).
const PAD_ACILIS := 1.5     # Yeni pad'in açılması (sn).
const OLUM_SONMESI := 0.9   # Ölümde pad'in sönmesi (sn).
const KAYBETME_ACILIS := 1.0   # Bitiş ekranı Ant melodisinin açılması (sn).
const KAYBETME_SONMESI := 0.6  # Bitişten ayrılırken Ant'ın sönmesi (sn).
const MENU_PAD_DB := -22.0  # Menüde ve bölüm tamamlanınca pad çok kısık (PLAN.md §25).
const MENU_NOTA_DB := -8.0  # Menü demosu notaları ayrı sabitle kısık.
const MENU_GECISI := 1.0    # Menü ↔ oyun pad düzeyi geçişi (sn).
const SESSIZ_DB := -80.0
const TEKLER: Array[String] = ["tik", "bolum_sonu", "gecis"]
const EN_YUKSEK_KADEME := 4

var acik := true
var duzey := 1.0
var stil := "neon"
var arka_tini := true
var kademe := 1
var muzik := Muzik.new()

var _notalar: Array[AudioStreamPlayer] = []
var _en_eski := 0
var _pad: Array[AudioStreamPlayer] = []
var _pad_zarf: Array[float] = [0.0, 0.0]
var _pad_tweenleri: Array[Tween] = [null, null]
var _pad_etkin := 0          # O an çalan (ya da açılan) pad oynatıcısı.
var _pad_dosya := ""         # Etkin pad'in dosyası.
var _pad_istendi := false    # Ses kapatılıp açılınca pad geri gelsin mi?
var _pad_seviye := 1.0       # O anki menü/oyun seviyesi (geçiş sırasında arada).
var _hedef_seviye := 1.0     # Menüde db_to_linear(MENU_PAD_DB), oyunda 1.
var _nota_seviye := 1.0      # Menüde db_to_linear(MENU_NOTA_DB), oyunda 1.
var _seviye_tweeni: Tween
var _son_dosya := ""
var _son_nota_db := 0.0
var _akislar := {}
var _kaybetme: AudioStreamPlayer
var _kaybetme_zarf := 0.0
var _kaybetme_tween: Tween
var _kaybetme_dosya := ""
var _kaybetme_turu: String = "normal"
var _kaybetme_istendi := false


# Oynatıcılar _init'te kurulur: mantık (melodi, akor, pad durumu, calindi) ağaçta olmadan da çalışır
# ve test edilebilir; gerçek çalma (play) yalnızca ağaçtayken olur.
func _init() -> void:
	for i in NOTA_HAVUZU:
		var oynatici := AudioStreamPlayer.new()
		add_child(oynatici)
		_notalar.append(oynatici)
	for i in 2:
		var oynatici := AudioStreamPlayer.new()
		oynatici.volume_db = SESSIZ_DB
		add_child(oynatici)
		_pad.append(oynatici)
	_kaybetme = AudioStreamPlayer.new()
	_kaybetme.volume_db = SESSIZ_DB
	add_child(_kaybetme)


func _ready() -> void:
	var kayit := get_node_or_null("/root/Kayit")
	if kayit != null:
		acik = kayit.ses_acik
		duzey = kayit.ses_duzeyi
		stil = kayit.ses_stili
		arka_tini = kayit.arka_tini


# --- Melodi ve anlar ---

func blok() -> void:
	if acik:
		_cal(nota_adi(muzik.blok_notasi(), kademe))


# an: "ayna_ac", "ayna_kir", "hak", "olum" — o anki akorla.
func an_cal(an: String) -> void:
	_cal("%s_%s" % [an, muzik.akor_adi()])


# Yeni koşu / bölüm: melodi ve akor baştan, pad tam düzeyde ve verilen hız kademesinde.
func kosu_basladi(kademe_ := 1) -> void:
	muzik.sifirla()
	kademe = clampi(kademe_, 1, EN_YUKSEK_KADEME)
	menu_modu(false)
	pad_baslat()


func saldiri_degisti() -> void:
	muzik.akor_ilerlet()
	pad_baslat()


# Hız kademesi değişti: çalan pad yeni kademeye geçer; pad susukken yalnızca hatırlanır.
func hiz_kademesi(yeni: int) -> void:
	yeni = clampi(yeni, 1, EN_YUKSEK_KADEME)
	if yeni == kademe:
		return
	kademe = yeni
	if pad_caliyor():
		pad_baslat()


func _cal(ad: String) -> void:
	if not acik or _notalar.is_empty():
		return
	var yol := dosya_yolu(stil, ad)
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
	oynatici.volume_db = hacim_hesapla(linear_to_db(_nota_seviye), duzey)
	_son_nota_db = oynatici.volume_db
	if is_inside_tree():
		oynatici.play()
	_son_dosya = yol
	calindi.emit(ad)


# --- Pad ---

# O anki akorun pad'ini açar; aynı pad zaten çalıyorsa dokunmaz, başka pad çalıyorsa çapraz geçer.
func pad_baslat() -> void:
	_pad_istendi = true
	if not acik or not arka_tini or _pad.is_empty():
		return
	var ad := pad_adi(muzik.akor_adi(), kademe)
	var yol := dosya_yolu(stil, ad)
	if yol == _pad_dosya:
		return
	var akis := _akis(yol)
	if akis == null:
		return
	if akis is AudioStreamOggVorbis:
		akis.loop = true
	var konum := 0.0  # Yeni döngü eskisinin konumundan: kademe geçişinde atışlar kaymaz (8 sn'lik döngüler).
	if _pad_dosya != "" and _pad[_pad_etkin].playing:
		konum = _pad[_pad_etkin].get_playback_position()
	if _pad_dosya != "" or _pad[_pad_etkin].playing:  # Çalan ya da sönmekte olan: öbür oynatıcıya geç.
		if _pad_dosya != "":
			_pad_zarf_tweeni(_pad_etkin, 0.0, PAD_GECIS)
		_pad_etkin = 1 - _pad_etkin
	_pad_dosya = yol
	var oynatici := _pad[_pad_etkin]
	oynatici.stream = akis
	_pad_zarf[_pad_etkin] = 0.0
	_pad_sesi_guncelle()
	if is_inside_tree():
		oynatici.play(fmod(konum, akis.get_length()) if akis.get_length() > 0.0 else 0.0)
	_pad_zarf_tweeni(_pad_etkin, 1.0, PAD_ACILIS)
	calindi.emit(ad)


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
	var hedef := db_to_linear(MENU_PAD_DB) if menude else 1.0
	_hedef_seviye = hedef
	_nota_seviye = db_to_linear(MENU_NOTA_DB) if menude else 1.0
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
	_pad[i].stop()
	_pad_sesi_guncelle()


# Pad düzeyi = zarf × menü seviyesi × ayardaki düzey (karesi, hacim_hesapla ile aynı algı).
func _pad_sesi_guncelle() -> void:
	for i in _pad.size():
		var dogrusal := _pad_zarf[i] * _pad_seviye * duzey * duzey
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
		_kaybetme.volume_db = hacim_hesapla(linear_to_db(_kaybetme_zarf), duzey)


# --- Ayarlar ---

func acik_ayarla(yeni: bool) -> void:
	acik = yeni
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
	_pad_sesi_guncelle()
	_kaybetme_sesi_guncelle()


# Stil değişince çalan pad ve bitiş melodisi hemen yeni tınıya geçer (melodi sırası bozulmaz).
func stil_sec(yeni: String) -> void:
	if not yeni in STILLER or yeni == stil:
		return
	stil = yeni
	if _pad_istendi:
		pad_baslat()
	if _kaybetme_istendi:
		kaybetme_baslat(_kaybetme_turu)


# --- Yer tutucu ve yardımcılar ---

func cal(ad: String) -> void:
	if ad in TEKLER:
		_cal(ad)


func son_dosya() -> String:
	return _son_dosya


func son_nota_db() -> float:
	return _son_nota_db


func nota_oynatici_sayisi() -> int:
	return _notalar.size()


func _akis(yol: String) -> AudioStream:
	if not _akislar.has(yol):
		_akislar[yol] = load(yol) if ResourceLoader.exists(yol) else null
	return _akislar[yol]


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

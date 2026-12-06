extends Node

# Ses efektleri. Konumsal olmayan küçük bir oynatıcı havuzu kullanır; böylece art arda
# gelen sesler birbirini kesmez. Hepsi doluysa en eski çalan kesilir.
# Ayarlar (PLAN.md §16): açık/kapalı, düzey (0–1) ve ok sesi Kayit'tan okunur.

const HAVUZ_BOYUTU := 8  # Her ok doğarken fiyuv çalar; art arda gelenler blok sesini kesmesin.

# Ayrı halka sesi dosyası yok: blok sesi farklı perdelerle kullanılıyor.
# İsteğe bağlı alanlar: "hacim_db" (0 = tam ses, eksi = kısık), "oynama" (perde her çalışta
# ± bu oranda rastgele değişir; art arda çalan ses tekdüze duyulmasın).
# fiyuv sesleri araclar/ses_uret.py ile kodla üretilir (kullanıcı tablette dinleyip seçti);
# ok sesi ayarlardan seçilir (OK_SESLERI), Girdap'ınki sabit.
const SESLER := {
	"blok": { "dosya": "res://sesler/blok.wav", "perde": 1.0 },
	"olum": { "dosya": "res://sesler/olum.wav", "perde": 1.0 },
	"halka": { "dosya": "res://sesler/blok.wav", "perde": 0.6 },
	"halka_kazan": { "dosya": "res://sesler/blok.wav", "perde": 1.5 },
	"tik": { "dosya": "res://sesler/tik.wav", "perde": 1.0 },
	"cifte_ac": { "dosya": "res://sesler/blok.wav", "perde": 1.25 },
	"duyuru_a": { "dosya": "res://sesler/tik.wav", "perde": 0.8 },
	"duyuru_b": { "dosya": "res://sesler/tik.wav", "perde": 1.6 },
	"fiyuv_ruzgar": { "dosya": "res://sesler/fiyuv_ruzgar.wav", "perde": 1.0, "hacim_db": -8.0, "oynama": 0.12 },
	"fiyuv_savurma": { "dosya": "res://sesler/fiyuv_savurma.wav", "perde": 1.0, "hacim_db": -8.0, "oynama": 0.12 },
	"fiyuv_girdap": { "dosya": "res://sesler/fiyuv_girdap.wav", "perde": 1.0, "hacim_db": -7.0, "oynama": 0.08 },
}

const OK_SESLERI := ["ruzgar", "savurma"]
const SESSIZ_DB := -80.0

var acik := true
var duzey := 1.0
var ok_sesi := "ruzgar"

var _oynaticilar: Array[AudioStreamPlayer] = []
var _akislar := {}
var _en_eski := 0


func _ready() -> void:
	var kayit := get_node_or_null("/root/Kayit")
	if kayit != null:
		acik = kayit.ses_acik
		duzey = kayit.ses_duzeyi
		ok_sesi = kayit.ok_sesi
	for i in HAVUZ_BOYUTU:
		var oynatici := AudioStreamPlayer.new()
		add_child(oynatici)
		_oynaticilar.append(oynatici)
	for ad in SESLER:
		_akislar[ad] = load(SESLER[ad]["dosya"])


func cal(ad: String) -> void:
	if not acik or not _akislar.has(ad) or _oynaticilar.is_empty():
		return
	var caliyor: Array[bool] = []
	for oynatici in _oynaticilar:
		caliyor.append(oynatici.playing)
	var secilen := oynatici_sec(caliyor, _en_eski)
	if caliyor[secilen]:
		_en_eski = (_en_eski + 1) % _oynaticilar.size()
	var oynatici := _oynaticilar[secilen]
	oynatici.stream = _akislar[ad]
	var tanim: Dictionary = SESLER[ad]
	oynatici.pitch_scale = perde_sec(tanim["perde"], tanim.get("oynama", 0.0), randf())
	oynatici.volume_db = hacim_hesapla(tanim.get("hacim_db", 0.0), duzey)
	oynatici.play()


# Ok doğarken çalacak ses (ayarlarda seçilen).
func ok_sesi_adi() -> String:
	return "fiyuv_" + ok_sesi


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

extends Node

# Ses efektleri. Kullanıcı kararı (2026-12-06): tüm ses dosyaları kaldırıldı; sesler daha
# profesyonel bir çözümle yeniden yapılacak. Oyundaki Ses.cal("...") çağrıları ve ayarlar
# (açık/kapalı, düzey, ok sesi; PLAN.md §16) yer tutucu olarak kalır: SESLER boşken hiçbir şey
# çalmaz. Yeni ses eklemek için SESLER'e { "dosya", "perde", (isteğe bağlı) "hacim_db",
# "oynama" } satırı yazmak yeter. Oynatıcı havuzu art arda gelen seslerin birbirini kesmemesi için.

const HAVUZ_BOYUTU := 8
const SESLER := {}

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

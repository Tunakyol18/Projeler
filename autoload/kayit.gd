extends Node

# Kalıcı veriler: rekor skor ve ayarlar (tema, ses). Dosya bozuk veya yoksa varsayılanlar
# kullanılır.

const VARSAYILAN_TEMA := "neon"
const VARSAYILAN_OK_SESI := "ruzgar"
const OK_SESLERI := ["ruzgar", "savurma"]  # Ses.OK_SESLERI ile aynı.

var dosya_yolu := "user://ayarlar.cfg"
var rekor: int = 0
var tema: String = VARSAYILAN_TEMA
var ses_acik := true
var ses_duzeyi := 1.0  # 0–1
var ok_sesi: String = VARSAYILAN_OK_SESI
var fps_goster := false  # FPS sayacı (PLAN.md §17.4).
var parlama := true      # Işıma efekti açık/kapalı (PLAN.md §17.4).


func _ready() -> void:
	yukle()


func yukle() -> void:
	rekor = 0
	tema = VARSAYILAN_TEMA
	ses_acik = true
	ses_duzeyi = 1.0
	ok_sesi = VARSAYILAN_OK_SESI
	fps_goster = false
	parlama = true
	var dosya := ConfigFile.new()
	if dosya.load(dosya_yolu) != OK:
		return
	var okunan_rekor = dosya.get_value("oyun", "rekor", 0)
	if typeof(okunan_rekor) == TYPE_INT and okunan_rekor >= 0:
		rekor = okunan_rekor
	var okunan_tema = dosya.get_value("ayarlar", "tema", VARSAYILAN_TEMA)
	if typeof(okunan_tema) == TYPE_STRING:
		tema = okunan_tema
	var okunan_acik = dosya.get_value("ayarlar", "ses_acik", true)
	if typeof(okunan_acik) == TYPE_BOOL:
		ses_acik = okunan_acik
	var okunan_duzey = dosya.get_value("ayarlar", "ses_duzeyi", 1.0)
	if typeof(okunan_duzey) in [TYPE_FLOAT, TYPE_INT] and okunan_duzey >= 0.0 and okunan_duzey <= 1.0:
		ses_duzeyi = float(okunan_duzey)
	var okunan_ok = dosya.get_value("ayarlar", "ok_sesi", VARSAYILAN_OK_SESI)
	if okunan_ok in OK_SESLERI:
		ok_sesi = okunan_ok
	var okunan_fps = dosya.get_value("ayarlar", "fps_goster", false)
	if typeof(okunan_fps) == TYPE_BOOL:
		fps_goster = okunan_fps
	var okunan_parlama = dosya.get_value("ayarlar", "parlama", true)
	if typeof(okunan_parlama) == TYPE_BOOL:
		parlama = okunan_parlama


func kaydet() -> void:
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", rekor)
	dosya.set_value("ayarlar", "tema", tema)
	dosya.set_value("ayarlar", "ses_acik", ses_acik)
	dosya.set_value("ayarlar", "ses_duzeyi", ses_duzeyi)
	dosya.set_value("ayarlar", "ok_sesi", ok_sesi)
	dosya.set_value("ayarlar", "fps_goster", fps_goster)
	dosya.set_value("ayarlar", "parlama", parlama)
	dosya.save(dosya_yolu)


# Skor rekoru geçerse kaydeder ve true döner.
func rekor_dene(skor: int) -> bool:
	if skor <= rekor:
		return false
	rekor = skor
	kaydet()
	return true

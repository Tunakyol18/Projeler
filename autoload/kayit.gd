extends Node

# Kalıcı veriler: rekor skor ve seçili tema. Dosya bozuk veya yoksa varsayılanlar kullanılır.

const VARSAYILAN_TEMA := "neon"

var dosya_yolu := "user://ayarlar.cfg"
var rekor: int = 0
var tema: String = VARSAYILAN_TEMA


func _ready() -> void:
	yukle()


func yukle() -> void:
	rekor = 0
	tema = VARSAYILAN_TEMA
	var dosya := ConfigFile.new()
	if dosya.load(dosya_yolu) != OK:
		return
	var okunan_rekor = dosya.get_value("oyun", "rekor", 0)
	if typeof(okunan_rekor) == TYPE_INT and okunan_rekor >= 0:
		rekor = okunan_rekor
	var okunan_tema = dosya.get_value("ayarlar", "tema", VARSAYILAN_TEMA)
	if typeof(okunan_tema) == TYPE_STRING:
		tema = okunan_tema


func kaydet() -> void:
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", rekor)
	dosya.set_value("ayarlar", "tema", tema)
	dosya.save(dosya_yolu)


# Skor rekoru geçerse kaydeder ve true döner.
func rekor_dene(skor: int) -> bool:
	if skor <= rekor:
		return false
	rekor = skor
	kaydet()
	return true

extends Node

# Tüm renkler buradan gelir. Temalar TEMALAR'da; yeni tema = tüm anahtarları dolduran sözlük
# (test_tema denetler). Seçili tema Kayit.tema'da saklanır.

signal degisti

# Neon: tam taban tema (öteki temalar yalnızca farklı anahtarları ezer).
const RENKLER := {
	"arka_plan": "#0f1024",
	"arka_plan_ic": "#1a2160",
	"kilavuz": "#2a2d5a",
	"izgara": "#5DE0E61a",
	"kalp": "#FF4D8D",
	"kalkan": "#5DE0E6",
	"ok": "#FFFFFF",
	"siradaki_ok": "#FFD166",
	"siradaki_ok_1": "#8CF29E",
	"siradaki_ok_2": "#FFD166",
	"siradaki_ok_3": "#FF8C24",
	"siradaki_ok_4": "#FF3B3B",
	"su_ok": "#7CE0FF",
	"uyari": "#5DE0E6",
	"halka": "#5DE0E6",
	"dugme": "#5DE0E6",
	"yazi": "#FFFFFF",
	"vurgu": "#FFD166",
	"rekor": "#4DA3FF",
	"oyna": "#5ff6ff",
	"oyna_koyu": "#17bfd0",
	"oyna_yazi": "#0f1024",
	"mavi_ok": "#38B6FF",
	"mavi_ok_parilti": "#7C4DFF",
	"mavi_ok_cekirdek": "#D6F5FF",
	# Seri sayacı (PLAN.md §47): basamak büyüdükçe ısınan 4 renk (10, 20, 30, 40+).
	"seri_1": "#FFD166", "seri_2": "#FF8C24", "seri_3": "#FF3B6B", "seri_4": "#FF4DF0",
}

const SIRA: Array[String] = ["neon", "synthwave", "zumrut", "kehribar"]
const VARSAYILAN_TEMA := "neon"

# Neon'dan farklı anahtarlar.
const _FARKLAR := {
	"synthwave": {
		"arka_plan": "#0d0618", "arka_plan_ic": "#2a0f44", "kilavuz": "#3a1f5c", "izgara": "#c86bff1f",
		"kalkan": "#c86bff", "uyari": "#c86bff", "halka": "#c86bff", "dugme": "#c86bff",
		"kalp": "#ff3d6e", "ok": "#f4e8ff", "yazi": "#f4e8ff", "rekor": "#ff9b3d",
		"oyna": "#ff5fa8", "oyna_koyu": "#d6337f", "oyna_yazi": "#FFFFFF",
		"seri_1": "#5ff6ff", "seri_2": "#ffd166", "seri_3": "#ff9b3d", "seri_4": "#ff3d6e",
	},
	"zumrut": {
		"arka_plan": "#03110f", "arka_plan_ic": "#08332c", "kilavuz": "#0f3d34", "izgara": "#3dffb01a",
		"kalkan": "#3dffb0", "uyari": "#3dffb0", "halka": "#3dffb0", "dugme": "#3dffb0",
		"kalp": "#ff4f5e", "ok": "#eafff7", "yazi": "#eafff7", "rekor": "#e8ff5a",
		"oyna": "#e8ff5a", "oyna_koyu": "#b5d12a", "oyna_yazi": "#03110f",
		"seri_1": "#e8ff5a", "seri_2": "#FFD166", "seri_3": "#ff9b3d", "seri_4": "#ff4f5e",
	},
	"kehribar": {
		"arka_plan": "#05070f", "arka_plan_ic": "#141c33", "kilavuz": "#1f2a4a", "izgara": "#4d8bff1a",
		"kalkan": "#4d8bff", "uyari": "#4d8bff", "halka": "#4d8bff", "dugme": "#4d8bff",
		"kalp": "#ff3d5a", "ok": "#e8eeff", "yazi": "#e8eeff", "rekor": "#ffb43d",
		"oyna": "#ffb43d", "oyna_koyu": "#e88a12", "oyna_yazi": "#05070f",
		"seri_1": "#7CE0FF", "seri_2": "#ffd166", "seri_3": "#ffb43d", "seri_4": "#ff3d5a",
	},
}

# Tema adı → tam renk sözlüğü (renk metinleri).
var TEMALAR: Dictionary = _temalari_kur()
var secili: String = VARSAYILAN_TEMA

# Görünüm (efekt) ayarları (PLAN.md §15).
#   isima: parıltı katmanının gücü (0 = ışıma yok, keskin).
#   iz: okun arkasında görünen izin uzunluğu, kısa kenar oranı cinsinden.
#   kivilcim: blokta saçılan kıvılcım sayısı.
const EFEKTLER := { "isima": 1.0, "iz": 0.11, "kivilcim": 10 }

var parlama := true


func _ready() -> void:
	# Kayıtlı parlamayı uygula (Kayit autoload'u Tema'dan önce yüklenir).
	var kayit := _kayit()
	if kayit != null:
		parlama = kayit.parlama
		if TEMALAR.has(kayit.tema):
			secili = kayit.tema


static func _temalari_kur() -> Dictionary:
	var sonuc := {"neon": RENKLER.duplicate()}
	for ad in _FARKLAR:
		var tam: Dictionary = RENKLER.duplicate()
		tam.merge(_FARKLAR[ad], true)
		sonuc[ad] = tam
	return sonuc


func renk(anahtar: String) -> Color:
	return Color(TEMALAR[secili][anahtar])


func renk_temadan(tema: String, anahtar: String) -> Color:
	return Color(TEMALAR[tema if TEMALAR.has(tema) else VARSAYILAN_TEMA][anahtar])


# Bilinmeyen ad yok sayılır; geçerliyse kaydeder ve değişimi duyurur.
func sec(ad: String) -> void:
	if not TEMALAR.has(ad):
		return
	secili = ad
	var kayit := _kayit()
	if kayit != null:
		kayit.tema = ad
		kayit.kaydet()
	degisti.emit()


func efekt(anahtar: String) -> float:
	if anahtar == "isima" and not parlama:
		return 0.0
	return float(EFEKTLER[anahtar])


func parlama_ayarla(acik: bool) -> void:
	parlama = acik
	var kayit := _kayit()
	if kayit != null:
		kayit.parlama = acik
		kayit.kaydet()
	degisti.emit()


func _kayit() -> Node:
	if is_inside_tree():
		return get_node_or_null("/root/Kayit")
	var dongu := Engine.get_main_loop()
	return dongu.root.get_node_or_null("Kayit") if dongu is SceneTree else null

extends Node

# Tüm renkler buradan gelir. Yeni tema eklemek için TEMALAR'a ve SIRA'ya bir giriş eklemek yeter.

signal degisti

const SIRA := ["neon", "siyah_beyaz"]

const TEMALAR := {
	"neon": {
		"arka_plan": "#0f1024",
		"kilavuz": "#2a2d5a",
		"kalp": "#FF4D8D",
		"kalkan": "#5DE0E6",
		"ok": "#FFFFFF",
		"siradaki_ok": "#FFD166",
		"uyari": "#5DE0E6",
		"halka": "#5DE0E6",
		"yazi": "#FFFFFF",
		"vurgu": "#FFD166",
	},
	"siyah_beyaz": {
		"arka_plan": "#000000",
		"kilavuz": "#333333",
		"kalp": "#E8252B",
		"kalkan": "#FFFFFF",
		"ok": "#FFFFFF",
		"siradaki_ok": "#FFD60A",
		"uyari": "#FFFFFF",
		"halka": "#FFFFFF",
		"yazi": "#FFFFFF",
		"vurgu": "#E8252B",
	},
}

# Görünüm (efekt) ayarları, temaya göre (PLAN.md §15). Animasyonlar iki temada aynıdır;
# farkı bu sayılar belirler.
#   isima: parıltı katmanının gücü (0 = ışıma yok, keskin).
#   iz: okun arkasında görünen izin uzunluğu, kısa kenar oranı cinsinden.
#   kivilcim: blokta saçılan kıvılcım sayısı.
const EFEKTLER := {
	"neon": { "isima": 1.0, "iz": 0.11, "kivilcim": 10 },
	"siyah_beyaz": { "isima": 0.0, "iz": 0.10, "kivilcim": 4 },
}

var aktif: String = SIRA[0]


func _ready() -> void:
	# Kayıtlı temayı uygula (Kayit autoload'u Tema'dan önce yüklenir).
	var kayit := get_node_or_null("/root/Kayit")
	if kayit != null and TEMALAR.has(kayit.tema):
		aktif = kayit.tema


func renk(anahtar: String) -> Color:
	return Color(TEMALAR[aktif][anahtar])


func efekt(anahtar: String) -> float:
	return float(EFEKTLER[aktif][anahtar])


func sec(ad: String) -> void:
	if not TEMALAR.has(ad) or ad == aktif:
		return
	aktif = ad
	degisti.emit()


func sonraki() -> void:
	aktif = SIRA[(SIRA.find(aktif) + 1) % SIRA.size()]
	degisti.emit()

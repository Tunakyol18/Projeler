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

var aktif: String = SIRA[0]


func _ready() -> void:
	# Kayıtlı temayı uygula (Kayit autoload'u Tema'dan önce yüklenir).
	var kayit := get_node_or_null("/root/Kayit")
	if kayit != null and TEMALAR.has(kayit.tema):
		aktif = kayit.tema


func renk(anahtar: String) -> Color:
	return Color(TEMALAR[aktif][anahtar])


func sonraki() -> void:
	aktif = SIRA[(SIRA.find(aktif) + 1) % SIRA.size()]
	degisti.emit()

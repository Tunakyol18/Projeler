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
		"siradaki_ok_1": "#8CF29E",
		"siradaki_ok_2": "#FFD166",
		"siradaki_ok_3": "#FF8C24",
		"siradaki_ok_4": "#FF3B3B",
		"su_ok": "#7CE0FF",
		"uyari": "#5DE0E6",
		"halka": "#5DE0E6",
		"yazi": "#FFFFFF",
		"vurgu": "#FFD166",
		"rekor": "#4DA3FF",
		"mavi_ok": "#38B6FF",
		"mavi_ok_parilti": "#7C4DFF",
		"mavi_ok_cekirdek": "#D6F5FF",
	},
	"siyah_beyaz": {
		"arka_plan": "#000000",
		"kilavuz": "#333333",
		"kalp": "#E8252B",
		"kalkan": "#FFFFFF",
		"ok": "#FFFFFF",
		"siradaki_ok": "#FFD60A",
		"siradaki_ok_1": "#8CF29E",
		"siradaki_ok_2": "#FFD60A",
		"siradaki_ok_3": "#FF8C24",
		"siradaki_ok_4": "#FF3B3B",
		"su_ok": "#7CE0FF",
		"uyari": "#FFFFFF",
		"halka": "#FFFFFF",
		"yazi": "#FFFFFF",
		"vurgu": "#E8252B",
		"rekor": "#9A9A9A",  # Bu temada mavi yok (PLAN.md §19.6).
		"mavi_ok": "#38B6FF",
		"mavi_ok_parilti": "#7C4DFF",
		"mavi_ok_cekirdek": "#D6F5FF",
	},
}

# Görünüm (efekt) ayarları, temaya göre (PLAN.md §15). Animasyonlar iki temada aynıdır;
# farkı bu sayılar belirler.
#   isima: parıltı katmanının gücü (0 = ışıma yok, keskin).
#   iz: okun arkasında görünen izin uzunluğu, kısa kenar oranı cinsinden.
#   kivilcim: blokta saçılan kıvılcım sayısı.
const EFEKTLER := {
	"neon": { "isima": 1.0, "iz": 0.11, "kivilcim": 10 },
	"siyah_beyaz": { "isima": 0.8, "iz": 0.10, "kivilcim": 4 },
}

var aktif: String = SIRA[0]
var parlama := true


func _ready() -> void:
	# Kayıtlı temayı ve parlamayı uygula (Kayit autoload'u Tema'dan önce yüklenir).
	var kayit := _kayit()
	if kayit != null:
		if TEMALAR.has(kayit.tema):
			aktif = kayit.tema
		parlama = kayit.parlama


func renk(anahtar: String) -> Color:
	return Color(TEMALAR[aktif][anahtar])


func efekt(anahtar: String) -> float:
	if anahtar == "isima" and not parlama:
		return 0.0
	return float(EFEKTLER[aktif][anahtar])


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


func sec(ad: String) -> void:
	if not TEMALAR.has(ad) or ad == aktif:
		return
	aktif = ad
	degisti.emit()


func sonraki() -> void:
	aktif = SIRA[(SIRA.find(aktif) + 1) % SIRA.size()]
	degisti.emit()

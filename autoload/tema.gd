extends Node

# Tüm renkler buradan gelir (tek tema: Neon).

signal degisti

const RENKLER := {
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
}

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


func renk(anahtar: String) -> Color:
	return Color(RENKLER[anahtar])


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

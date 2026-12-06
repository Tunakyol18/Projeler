extends SceneTree

# Uygulama ikonunu (res://ikon.svg) Logo.isaret() geometrisi ve neon tema renklerinden üretir.
# Çalıştırma: godot --headless --path . --script res://araclar/ikon_uret.gd

const CIKTI := "res://ikon.svg"
const BOYUT := 432.0


func _initialize() -> void:
	var metin := svg_metni(BOYUT)
	var dosya := FileAccess.open(CIKTI, FileAccess.WRITE)
	if dosya == null:
		push_error("İkon yazılamadı: " + CIKTI)
		quit(1)
		return
	dosya.store_string(metin)
	dosya.close()
	print("IKON URETILDI: %s (%d bayt)" % [CIKTI, metin.length()])
	quit(0)


static func svg_metni(k := BOYUT) -> String:
	var logo_betik: Script = load("res://scriptler/logo.gd")
	var tema_betik: Script = load("res://autoload/tema.gd")
	var neon: Dictionary = tema_betik.TEMALAR["neon"]
	var s: Dictionary = logo_betik.isaret(k)
	var yay: Array = s["yay"]
	var merkez: Vector2 = yay[0]
	var yaricap: float = yay[1]
	var bas_aci: float = yay[2]
	var son_aci: float = yay[3]
	var kalinlik: float = yay[4]
	var b := merkez + Vector2.from_angle(bas_aci) * yaricap
	var son := merkez + Vector2.from_angle(son_aci) * yaricap
	var buyuk_yay := 1 if absf(son_aci - bas_aci) > PI else 0
	var yon := 1 if son_aci > bas_aci else 0

	var satirlar: Array[String] = [
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %.1f %.1f">' % [int(k), int(k), k, k],
		'  <rect width="%.1f" height="%.1f" fill="%s"/>' % [k, k, neon["arka_plan"]],
		'  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["kalp"]), neon["kalp"]],
		'  <path d="M %.2f %.2f A %.2f %.2f 0 %d %d %.2f %.2f" fill="none" stroke="%s" stroke-width="%.2f" stroke-linecap="round"/>' % [
			b.x, b.y, yaricap, yaricap, buyuk_yay, yon, son.x, son.y, neon["kalkan"], kalinlik
		],
	]
	var ok_kalinlik: float = k * logo_betik.OK_KALINLIK_ORANI
	for parca in s["ok_parcalari"]:
		var pa: Vector2 = parca[0]
		var pb: Vector2 = parca[1]
		satirlar.append('  <line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.2f" stroke-linecap="round"/>' % [
			pa.x, pa.y, pb.x, pb.y, neon["ok"], ok_kalinlik
		])
	satirlar.append('  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["uc"]), neon["ok"]])
	var kiv_kalinlik: float = k * logo_betik.KIVILCIM_KALINLIK_ORANI
	for kiv in s["kivilcimlar"]:
		var ka: Vector2 = kiv[0]
		var kb: Vector2 = kiv[1]
		satirlar.append('  <line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.2f" stroke-linecap="round"/>' % [
			ka.x, ka.y, kb.x, kb.y, neon["siradaki_ok"], kiv_kalinlik
		])
	satirlar.append('</svg>')
	return "\n".join(satirlar) + "\n"


static func _noktalar_metni(noktalar: PackedVector2Array) -> String:
	var parcalar: Array[String] = []
	for p in noktalar:
		parcalar.append("%.2f,%.2f" % [p.x, p.y])
	return " ".join(parcalar)

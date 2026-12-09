extends SceneTree

# Uygulama ikonunu (res://ikon.svg) Logo.isaret() geometrisi ve neon tema renklerinden üretir.
# ThorVG (Godot/Android/iOS rasterlayıcı) ve tarayıcılarla %100 uyumlu saf vektör + gradyan SVG.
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


static func svg_metni(k: float = BOYUT) -> String:
	var logo_betik: Script = load("res://scriptler/logo.gd")
	var tema_betik: Script = load("res://autoload/tema.gd")
	var neon: Dictionary = tema_betik.TEMALAR["neon"]
	var s: Dictionary = logo_betik.isaret(k)
	var kalinlik: float = float(s["kalinlik"])
	var kalkan_pts: String = _noktalar_metni(s["kalkan"])
	var yansima_pts: String = _noktalar_metni(s["cam_yansima"])
	var kalp_pts: String = _noktalar_metni(s["kalp"])
	var yildiz_pts: String = _noktalar_metni(s["tepe_yildiz"])
	var merkez: Vector2 = Vector2(s["merkez"])
	var parlama: Array = s["kalp_parlama"]
	var p_m: Vector2 = Vector2(parlama[0])
	var p_rx: float = float(parlama[1])
	var p_ry: float = float(parlama[2])
	var nokta: Array = s["kalp_nokta"]
	var n_m: Vector2 = Vector2(nokta[0])
	var n_r: float = float(nokta[1])

	var satirlar: Array[String] = [
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %.1f %.1f">' % [int(k), int(k), k, k],
		'  <defs>',
		'    <radialGradient id="bg" cx="50%" cy="38%" r="72%">',
		'      <stop offset="0%" stop-color="#1d204d"/>',
		'      <stop offset="100%%" stop-color="%s"/>' % neon["arka_plan"],
		'    </radialGradient>',
		'    <linearGradient id="kalkan_kenar" x1="0%" y1="0%" x2="100%" y2="100%">',
		'      <stop offset="0%%" stop-color="%s"/>' % neon["kalkan"],
		'      <stop offset="100%%" stop-color="%s"/>' % neon["mavi_ok"],
		'    </linearGradient>',
		'    <linearGradient id="cam_dolgu" x1="0%" y1="0%" x2="80%" y2="100%">',
		'      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.16"/>',
		'      <stop offset="52%%" stop-color="%s" stop-opacity="0.06"/>' % neon["kalkan"],
		'      <stop offset="100%" stop-color="#000000" stop-opacity="0.22"/>',
		'    </linearGradient>',
		'    <radialGradient id="kalp_hale" cx="50%" cy="50%" r="50%">',
		'      <stop offset="0%%" stop-color="%s" stop-opacity="0.46"/>' % neon["kalp"],
		'      <stop offset="100%%" stop-color="%s" stop-opacity="0.0"/>' % neon["kalp"],
		'    </radialGradient>',
		'    <radialGradient id="kalp_cam" cx="38%" cy="32%" r="72%">',
		'      <stop offset="0%" stop-color="#FFA3C7"/>',
		'      <stop offset="52%%" stop-color="%s"/>' % neon["kalp"],
		'      <stop offset="100%" stop-color="#B0154E"/>',
		'    </radialGradient>',
		'  </defs>',
		'  <rect width="%.1f" height="%.1f" fill="url(#bg)"/>' % [k, k],
		'  <polygon points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" opacity="0.12"/>' % [kalkan_pts, neon["kalkan"], kalinlik * 2.6],
		'  <polygon points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" opacity="0.24"/>' % [kalkan_pts, neon["kalkan"], kalinlik * 1.7],
		'  <polygon points="%s" fill="url(#cam_dolgu)" stroke="url(#kalkan_kenar)" stroke-width="%.2f" stroke-linejoin="round"/>' % [kalkan_pts, kalinlik],
		'  <polygon points="%s" fill="#FFFFFF" opacity="0.07"/>' % yansima_pts,
		'  <circle cx="%.2f" cy="%.2f" r="%.2f" fill="url(#kalp_hale)"/>' % [merkez.x, merkez.y, k * 0.27],
		'  <polygon points="%s" fill="url(#kalp_cam)" stroke="#FFFFFF" stroke-opacity="0.46" stroke-width="%.2f" stroke-linejoin="round"/>' % [kalp_pts, kalinlik * 0.22],
		'  <ellipse cx="%.2f" cy="%.2f" rx="%.2f" ry="%.2f" transform="rotate(-32 %.2f %.2f)" fill="#FFFFFF" opacity="0.65"/>' % [p_m.x, p_m.y, p_rx, p_ry, p_m.x, p_m.y],
		'  <circle cx="%.2f" cy="%.2f" r="%.2f" fill="#FFFFFF" opacity="0.88"/>' % [n_m.x, n_m.y, n_r],
		'  <polygon points="%s" fill="%s" opacity="0.96"/>' % [yildiz_pts, neon["ok"]],
		'</svg>',
	]
	return "\n".join(satirlar) + "\n"


static func _noktalar_metni(noktalar: PackedVector2Array) -> String:
	var parcalar: Array[String] = []
	for p in noktalar:
		parcalar.append("%.2f,%.2f" % [p.x, p.y])
	return " ".join(parcalar)

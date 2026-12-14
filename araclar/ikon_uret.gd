extends SceneTree

# Uygulama ikonunu (res://ikon.svg) Logo.isaret() geometrisi ve neon tema renklerinden üretir
# (A2 — Arena Izgarası & Sekme). ThorVG (Godot/Android) ve tarayıcılarla %100 uyumlu saf vektör SVG.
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
	var neon: Dictionary = tema_betik.RENKLER
	var s: Dictionary = logo_betik.isaret(k)

	var kristal_ana: Color = Color(neon["mavi_ok"])
	var kristal_koyu_hex: String = "#" + kristal_ana.darkened(0.45).to_html(false)
	var adim: float = float(s["izgara_adim"])
	var sekme_k: float = float(s["sekme_kalinlik"])
	var su: PackedVector2Array = s["sekme_ust"]
	var sa: PackedVector2Array = s["sekme_alt"]

	var satirlar: Array[String] = [
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %.1f %.1f">' % [int(k), int(k), k, k],
		'  <defs>',
		'    <radialGradient id="bg" cx="38%" cy="50%" r="70%">',
		'      <stop offset="0%%" stop-color="%s"/>' % neon["arka_plan_ic"],
		'      <stop offset="100%%" stop-color="%s"/>' % neon["arka_plan"],
		'    </radialGradient>',
		'  </defs>',
		'  <rect width="%.1f" height="%.1f" fill="url(#bg)"/>' % [k, k],
	]

	# İnce arena ızgarası
	var p: float = adim
	while p < k - 0.5:
		satirlar.append('  <line x1="%.2f" y1="0" x2="%.2f" y2="%.1f" stroke="%s" stroke-width="2" opacity="0.09"/>' % [p, p, k, neon["kalkan"]])
		satirlar.append('  <line x1="0" y1="%.2f" x2="%.1f" y2="%.2f" stroke="%s" stroke-width="2" opacity="0.09"/>' % [p, k, p, neon["kalkan"]])
		p += adim

	# Fasetli Ruh Kristali
	satirlar.append('  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["kristal"]), neon["mavi_ok"]])
	satirlar.append('  <polygon points="%s" fill="%s" opacity="0.55"/>' % [_noktalar_metni(s["kristal_parlak"]), neon["mavi_ok_cekirdek"]])
	satirlar.append('  <polygon points="%s" fill="%s" opacity="0.65"/>' % [_noktalar_metni(s["kristal_koyu"]), kristal_koyu_hex])
	satirlar.append('  <polygon points="%s" fill="%s" opacity="0.35"/>' % [_noktalar_metni(s["kristal_orta"]), kristal_koyu_hex])
	satirlar.append('  <polygon points="%s" fill="%s" opacity="0.72"/>' % [_noktalar_metni(s["kristal_ic"]), neon["mavi_ok_cekirdek"]])

	# İncelen oyun kalkanı yayı + iç ışık şeridi
	satirlar.append('  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["kalkan"]), neon["kalkan"]])
	satirlar.append('  <polygon points="%s" fill="%s" opacity="0.72"/>' % [_noktalar_metni(s["kalkan_ic"]), neon["ok"]])

	# İki keskin geometrik sekme çizgisi
	satirlar.append('  <line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.2f" stroke-linecap="round"/>' % [su[0].x, su[0].y, su[1].x, su[1].y, neon["ok"], sekme_k])
	satirlar.append('  <line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.2f" stroke-linecap="round"/>' % [sa[0].x, sa[0].y, sa[1].x, sa[1].y, neon["ok"], sekme_k])

	# Kırılan ok (sıradaki ok altın vurgusu)
	satirlar.append('  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["ok_govde"]), neon["siradaki_ok"]])
	satirlar.append('  <polygon points="%s" fill="%s"/>' % [_noktalar_metni(s["ok_bas"]), neon["siradaki_ok"]])
	satirlar.append('</svg>')
	return "\n".join(satirlar) + "\n"


static func _noktalar_metni(noktalar: PackedVector2Array) -> String:
	var parcalar: Array[String] = []
	for p in noktalar:
		parcalar.append("%.2f,%.2f" % [p.x, p.y])
	return " ".join(parcalar)

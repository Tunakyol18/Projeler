class_name IkonCizim

# Menü tuşlarının ve eşya kartlarının kodla çizilen ikonları (PNG yok). Hepsi `boy` kenarlı bir
# kutuya sığar.

const VARLIKLAR: Array[String] = ["oyna", "liste", "elmas", "cark", "tik", "hizli", "mavi_sans", "savurma", "kupa"]
const CARK_DIS_SAYISI := 8
const CIZGI_ORANI := 0.12   # Çizgi kalınlığı / boy.
const YAZI_FONTU := preload("res://Fonts/ArchivoBlack-Regular.ttf")


# `hedef` çizim aşamasında (örn. bir `draw` sinyalinde) olmalıdır. Bilinmeyen ad hiçbir şey çizmez.
static func ciz(hedef: CanvasItem, ad: String, merkez: Vector2, boy: float, renk: Color) -> void:
	var yari := boy * 0.5
	var kalin := maxf(1.5, boy * CIZGI_ORANI)
	match ad:
		"oyna":
			hedef.draw_colored_polygon(PackedVector2Array([
				merkez + Vector2(-yari * 0.7, -yari),
				merkez + Vector2(yari, 0.0),
				merkez + Vector2(-yari * 0.7, yari),
			]), renk)
		"liste":
			for i in 3:
				var y := merkez.y + (i - 1) * boy * 0.34
				hedef.draw_line(Vector2(merkez.x - yari, y), Vector2(merkez.x + yari, y), renk, kalin, true)
		"elmas":
			hedef.draw_colored_polygon(PackedVector2Array([
				merkez + Vector2(0.0, -yari),
				merkez + Vector2(yari * 0.8, 0.0),
				merkez + Vector2(0.0, yari),
				merkez + Vector2(-yari * 0.8, 0.0),
			]), renk)
		"cark":
			var halka_yaricap := yari * 0.62
			hedef.draw_arc(merkez, halka_yaricap, 0.0, TAU, 32, renk, kalin, true)
			for i in CARK_DIS_SAYISI:
				var yon := Vector2.RIGHT.rotated(TAU * i / CARK_DIS_SAYISI)
				hedef.draw_line(merkez + yon * halka_yaricap, merkez + yon * yari, renk, kalin * 1.4, true)
		"tik":
			hedef.draw_polyline(PackedVector2Array([
				merkez + Vector2(-yari * 0.85, 0.08 * boy),
				merkez + Vector2(-yari * 0.2, yari * 0.72),
				merkez + Vector2(yari, -yari * 0.75),
			]), renk, kalin * 1.25, true)
		"hizli":
			# İleri bakan çift ok: "hızlı başlangıç" (eşya).
			for i in 2:
				var x := merkez.x + (float(i) * 0.44 - 0.22) * boy
				hedef.draw_polyline(PackedVector2Array([
					Vector2(x - yari * 0.28, merkez.y - yari * 0.62),
					Vector2(x + yari * 0.28, merkez.y),
					Vector2(x - yari * 0.28, merkez.y + yari * 0.62),
				]), renk, kalin, true)
		"mavi_sans":
			# Mavi ok ikonu + sağ altta küçük "×2": "mavi ok şansı ×2" (eşya).
			MaviOkCizim.ikon_ciz(hedef, merkez - Vector2(yari * 0.1, yari * 0.16), boy * 0.8, 0.0, 1.0)
			var x2_boy := maxi(roundi(boy * 0.34), 8)
			hedef.draw_string(YAZI_FONTU, Vector2(merkez.x - yari * 0.5, merkez.y + yari * 0.92),
				"×2", HORIZONTAL_ALIGNMENT_RIGHT, yari * 1.5, x2_boy, renk)
		"savurma":
			# Dışa açılan üç kalkan yayı: "kalkan savurması" (eşya).
			var yay_yaricap := yari * 0.5
			for i in 3:
				var a := -PI * 0.5 + TAU * float(i) / 3.0
				hedef.draw_arc(merkez, yay_yaricap, a - 0.62, a + 0.62, 16, renk, kalin, true)
				var uc := merkez + Vector2.from_angle(a) * (yay_yaricap + kalin * 0.4)
				hedef.draw_line(uc, uc + Vector2.from_angle(a) * yari * 0.24, renk, kalin * 0.85, true)
		"kupa":
			# Kupa silueti (bitiş ekranındaki rekor sayısının solunda): kase, iki kulp, sap ve taban.
			var kase_ust: float = merkez.y - yari * 0.72
			var kase_alt: float = merkez.y + yari * 0.05
			var kase_en: float = yari * 0.58
			hedef.draw_colored_polygon(PackedVector2Array([
				Vector2(merkez.x - kase_en, kase_ust),
				Vector2(merkez.x + kase_en, kase_ust),
				Vector2(merkez.x + kase_en * 0.62, kase_alt),
				Vector2(merkez.x - kase_en * 0.62, kase_alt),
			]), renk)
			var kulp_r: float = yari * 0.26
			hedef.draw_arc(Vector2(merkez.x - kase_en + kalin * 0.2, kase_ust + kulp_r * 0.8),
				kulp_r, PI * 0.45, PI * 1.55, 12, renk, kalin, true)
			hedef.draw_arc(Vector2(merkez.x + kase_en - kalin * 0.2, kase_ust + kulp_r * 0.8),
				kulp_r, -PI * 0.55, PI * 0.55, 12, renk, kalin, true)
			hedef.draw_line(Vector2(merkez.x, kase_alt), Vector2(merkez.x, merkez.y + yari * 0.42),
				renk, kalin * 1.1, true)
			hedef.draw_line(Vector2(merkez.x - yari * 0.44, merkez.y + yari * 0.5),
				Vector2(merkez.x + yari * 0.44, merkez.y + yari * 0.5), renk, kalin * 1.3, true)

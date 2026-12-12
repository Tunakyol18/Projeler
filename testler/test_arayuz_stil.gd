extends TestTemel

# Kapsül tuş stili ve kodla çizilen ikonlar (Proje 2, Görev 3).


func _tema() -> Node:
	var dongu := Engine.get_main_loop()
	return dongu.root.get_node_or_null("Tema") if dongu is SceneTree else null


func test_buton_kapsul() -> void:
	var tema := _tema()
	if tema == null:
		dogrula(false, "Tema autoload'u yok")
		return
	var eski_parlama: bool = tema.parlama
	tema.parlama = true
	var dugme := Button.new()
	dugme.size = Vector2(400, 120)
	ArayuzStil.buton(dugme, 40)
	var normal: StyleBoxFlat = dugme.get_theme_stylebox("normal")
	dogrula(normal.corner_radius_top_left >= dugme.size.y / 2.0, "köşe yarıçapı tuş boyunun yarısından küçük")
	dogrula(normal.border_color == tema.renk("dugme"), "kenar rengi 'dugme' olmalı")
	# Gölge kutunun altına çizilir: dolgu yarı saydam olursa parlama içeriden görünüp tuş dolu görünür.
	dogrula(is_equal_approx(normal.bg_color.a, 1.0), "iç dolgu opak olmalı, alfa %s" % normal.bg_color.a)
	var beklenen: Color = tema.renk("arka_plan").lerp(tema.renk("dugme"), ArayuzStil.KAPSUL_DOLGU)
	dogrula(normal.bg_color.is_equal_approx(beklenen),
		"dolgu, arka plan ile 'dugme' karışımı olmalı: %s ~ %s" % [normal.bg_color, beklenen])
	dogrula(normal.shadow_size > 0, "parlama açıkken gölge boyu > 0 olmalı")
	dogrula(is_equal_approx(normal.shadow_color.a, 0.6), "parlama alfa 0.6 olmalı")
	tema.parlama = false
	ArayuzStil.buton(dugme, 40)
	var kapali: StyleBoxFlat = dugme.get_theme_stylebox("normal")
	dogrula(kapali.shadow_size == 0, "parlama kapalıyken shadow_size 0 olmalı")
	tema.parlama = eski_parlama
	dugme.free()


func test_vurgulu_renkler() -> void:
	var tema := _tema()
	if tema == null:
		dogrula(false, "Tema autoload'u yok")
		return
	var dugme := Button.new()
	ArayuzStil.vurgulu_buton(dugme, 40)
	dogrula(dugme.get_theme_color("font_color") == tema.renk("oyna_yazi"), "yazı rengi oyna_yazi olmalı")
	var normal: StyleBoxFlat = dugme.get_theme_stylebox("normal")
	dogrula(normal.bg_color == tema.renk("oyna") and normal.border_color == tema.renk("oyna"), "dolgu ve kenar 'oyna' olmalı")
	dugme.free()


func test_secenek_secili_dolgulu() -> void:
	var tema := _tema()
	if tema == null:
		dogrula(false, "Tema autoload'u yok")
		return
	var dugme := Button.new()
	ArayuzStil.secenek(dugme, 40)
	var secili: StyleBoxFlat = dugme.get_theme_stylebox("pressed")
	var normal: StyleBoxFlat = dugme.get_theme_stylebox("normal")
	dogrula(secili.bg_color == tema.renk("dugme"), "seçili seçenek 'dugme' dolgulu olmalı")
	dogrula(is_equal_approx(normal.bg_color.a, 1.0), "seçili olmayan seçenek de opak dolgulu olmalı")
	dogrula(absf(normal.bg_color.get_luminance() - secili.bg_color.get_luminance()) > 0.2,
		"seçili ve seçili olmayan seçenek parlaklıkça ayrışmalı")
	dugme.free()


func test_ikon_ekle_ve_tusu() -> void:
	var dugme := Button.new()
	dugme.text = "X"
	ArayuzStil.buton(dugme, 40)
	var onceki: float = dugme.get_theme_stylebox("normal").content_margin_left
	ArayuzStil.ikon_ekle(dugme, "oyna")
	dogrula(dugme.get_theme_stylebox("normal").content_margin_left > onceki, "ikon payı kadar sol boşluk artmalı")
	ArayuzStil.buton(dugme, 40)  # Yeniden stil uygulanınca pay korunmalı.
	dogrula(dugme.get_theme_stylebox("normal").content_margin_left > onceki, "yeniden stilde ikon payı korunmalı")
	dugme.free()
	var kare := Button.new()
	ArayuzStil.ikon_tusu(kare, "cark", 100.0)
	dogrula(kare.custom_minimum_size == Vector2(100, 100), "ikon tuşu kare olmalı")
	var kutu: StyleBoxFlat = kare.get_theme_stylebox("normal")
	dogrula(kutu.corner_radius_top_left == 28, "köşe yarıçapı kenar×0.28 olmalı, %d" % kutu.corner_radius_top_left)
	dogrula(kare.text == "", "ikon tuşunda yazı olmamalı")
	kare.free()


func test_ikon_bilinmeyen() -> void:
	# Bilinmeyen ad çizim dışında da hata vermez (hiçbir şey çizmez).
	var kontrol := Control.new()
	IkonCizim.ciz(kontrol, "yok", Vector2(50, 50), 40.0, Color.WHITE)
	dogrula(IkonCizim.VARLIKLAR == ["oyna", "liste", "elmas", "cark", "tik", "hizli", "mavi_sans", "savurma", "kupa"], "bilinen ikon listesi beklenen gibi olmalı")
	kontrol.free()


# Bilinen ikonlar çizim aşamasında hatasız çizilir (NOTIFICATION_DRAW elle gönderilir).
func test_ikonlar_cizilir() -> void:
	var dongu := Engine.get_main_loop()
	if not dongu is SceneTree:
		return
	var kontrol := Control.new()
	kontrol.size = Vector2(100, 100)
	var adlar := ["oyna", "liste", "elmas", "cark", "kupa", "yok"]
	kontrol.draw.connect(func():
		for ad in adlar:
			IkonCizim.ciz(kontrol, ad, Vector2(50, 50), 40.0, Color.WHITE))
	dongu.root.add_child(kontrol)
	kontrol.notification(CanvasItem.NOTIFICATION_DRAW)
	kontrol.queue_free()

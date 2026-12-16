class_name ArayuzStil

# Arayüz öğelerine ortak, sade görünüm verir. Renkler Tema'dan gelir.

# Değişken: geliştirme araçları (araclar/olum_goruntu.gd) aday fontu çalışma anında takabilir.
static var BASLIK_FONTU: Font = preload("res://Fonts/baslik.tres")  # Exo 2, ağırlık 800 (§48 A).


# Başlık fontundan eğilip aralanabilen kopya. Font değişken (FontVariation, ağırlıklı) ise kopyası döner:
# iç içe FontVariation ağırlığı düşürüyordu (§48 A).
static func baslik_varyasyonu() -> FontVariation:
	if BASLIK_FONTU is FontVariation:
		return (BASLIK_FONTU as FontVariation).duplicate()
	var v := FontVariation.new()
	v.base_font = BASLIK_FONTU
	return v
const CARPI := "✓"  # Tamamlanmış görev/ödül işareti (görevler ekranı ve ödül çubuğu ortak kullanır).
const TEPKI_SURESI := 0.16
const TEPKI_OLCEK := 1.05
const TEPKI_PARLAMA := 1.22
const SUTUN_CIZGI := 2
const KAYMA_SURESI := 0.22
const PENCERE_KOSE := 0.035  # Pencere köşe yarıçapı / pencerenin kısa kenarı.
const PENCERE_KARARTMA := 0.6  # Ayarlar penceresinin arkasındaki karartma.
# Kapsül tuş oranları (hepsi yazı boyuna göre; sabit piksel yok).
const KAPSUL_KOSE := 999
const KAPSUL_DOLGU := 0.08      # Normal halde iç ışıma (kenar renginin alfası).
const KAPSUL_PARLAMA := 0.45    # Dış parlama boyu / yazı boyu.
const KAPSUL_KENAR := 0.07      # Kenar kalınlığı / yazı boyu (en az 2 px).
const KAPSUL_YATAY_PAY := 1.1
const KAPSUL_DIKEY_PAY := 0.45
const IKON_BOY_ORANI := 0.9     # İkon boyu / yazı boyu.
const IKON_ARALIK := 0.45       # İkon ile yazı arası / ikon boyu.
const IKON_TUSU_KOSE := 0.28    # İkon tuşu köşe yarıçapı / kenar.
const IKON_TUSU_IKON := 0.5     # İkon boyu / tuş kenarı.
const IKON_TUSU_YAZI := 0.3     # İkon tuşunda kenar kalınlığı/parlama için sanal yazı boyu / kenar.


static func yazi(etiket: Label, boyut: int, kalin := false, renk_anahtari := "yazi") -> void:
	etiket.add_theme_font_size_override("font_size", boyut)
	etiket.add_theme_color_override("font_color", Tema.renk(renk_anahtari))
	if kalin:
		etiket.add_theme_font_override("font", BASLIK_FONTU)


static func buton(dugme: Button, boyut: int) -> void:
	var yazi_rengi := Tema.renk("yazi")
	var vurgu := Tema.renk("dugme")
	dugme.add_theme_font_size_override("font_size", boyut)
	dugme.add_theme_font_override("font", BASLIK_FONTU)
	dugme.set_meta("stil_boyut", boyut)
	for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		dugme.add_theme_color_override(durum, yazi_rengi)
	dugme.add_theme_stylebox_override("normal", _kutu(vurgu, KAPSUL_DOLGU, boyut))
	dugme.add_theme_stylebox_override("hover", _kutu(vurgu, 0.16, boyut))
	dugme.add_theme_stylebox_override("pressed", _kutu(vurgu, 0.3, boyut))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(vurgu, 0.3, boyut))  # Seçili seçenek (dokunmatikte hover takılı kalır).
	dugme.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_ikon_payi_uygula(dugme)
	# Tıklama sesi ve dokunma tepkisi bir kez bağlanır (stil her gösterimde yeniden uygulanabilir).
	if not dugme.has_meta("tik_ses"):
		dugme.set_meta("tik_ses", "tik_ikincil")
	if not dugme.has_meta("tik_bagli"):
		dugme.set_meta("tik_bagli", true)
		dugme.pressed.connect(func(): Ses.ui_cal(String(dugme.get_meta("tik_ses", "tik_ikincil"))))
	tepki(dugme)


# Basınca kısa parlama + %5 büyüme tepkisi (PLAN.md §17.4).
static func tepki(buton: Button) -> void:
	if buton.has_meta("tepki_bagli"):
		return
	buton.set_meta("tepki_bagli", true)
	buton.button_down.connect(func(): _tepki_oynat(buton))


static func _tepki_oynat(buton: Button) -> void:
	if not is_instance_valid(buton) or not buton.is_inside_tree():
		return
	buton.pivot_offset = buton.size * 0.5
	if buton.has_meta("tepki_tween"):
		var eski: Variant = buton.get_meta("tepki_tween")
		if eski is Tween and eski.is_valid():
			eski.kill()
	buton.scale = Vector2.ONE * TEPKI_OLCEK
	buton.modulate = Color(TEPKI_PARLAMA, TEPKI_PARLAMA, TEPKI_PARLAMA, 1.0)
	var tw := buton.create_tween().set_parallel()
	tw.tween_property(buton, "scale", Vector2.ONE, TEPKI_SURESI).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(buton, "modulate", Color.WHITE, TEPKI_SURESI).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	buton.set_meta("tepki_tween", tw)


# Tüm C düzeni ekranlarının ortak sütun/panel görünümü (renkler Tema'dan, kenar boşlukları orantılı).
static func sutun_stili(panel: PanelContainer, yatay: bool, boyut: Vector2, opaklik := 0.90,
		yatay_pay := 0.08, dikey_pay := 0.045) -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(Tema.renk("arka_plan"), opaklik)
	kutu.border_color = Tema.renk("kilavuz")
	kutu.border_width_left = SUTUN_CIZGI if yatay else 0
	kutu.border_width_top = 0 if yatay else SUTUN_CIZGI
	kutu.content_margin_left = boyut.x * yatay_pay
	kutu.content_margin_right = boyut.x * yatay_pay
	kutu.content_margin_top = boyut.y * dikey_pay
	kutu.content_margin_bottom = boyut.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)


# Ortada açılan pencere (PLAN.md §17.9): dört kenarı çizgili, köşeleri yuvarlak, opak.
static func pencere_stili(panel: PanelContainer, boyut: Vector2, yatay_pay := 0.06, dikey_pay := 0.05) -> void:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("arka_plan")
	kutu.border_color = Tema.renk("kilavuz")
	kutu.set_border_width_all(SUTUN_CIZGI)
	kutu.set_corner_radius_all(int(minf(boyut.x, boyut.y) * PENCERE_KOSE))
	kutu.content_margin_left = boyut.x * yatay_pay
	kutu.content_margin_right = boyut.x * yatay_pay
	kutu.content_margin_top = boyut.y * dikey_pay
	kutu.content_margin_bottom = boyut.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)


# Tam ekran sayfa: opak, çizgisiz; içerik kısa kenara göre sınırlı enle ortalanır.
static func sayfa_stili(panel: PanelContainer, ekran: Vector2, en_orani: float, dikey_pay := 0.05) -> float:
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Tema.renk("arka_plan")
	var icerik_en := minf(ekran.x * 0.92, minf(ekran.x, ekran.y) * en_orani)
	kutu.content_margin_left = (ekran.x - icerik_en) / 2.0
	kutu.content_margin_right = (ekran.x - icerik_en) / 2.0
	kutu.content_margin_top = ekran.y * dikey_pay
	kutu.content_margin_bottom = ekran.y * dikey_pay
	panel.add_theme_stylebox_override("panel", kutu)
	return icerik_en


# Sütun/panel açılırken dış kenardan içeri yumuşakça kayar ve belirir.
static func sutun_kaydir(panel: Control, temel: Vector2, yatay: bool) -> void:
	if not panel.is_inside_tree():
		panel.position = temel
		panel.modulate.a = 1.0
		return
	if panel.has_meta("kayma_tween"):
		var eski: Variant = panel.get_meta("kayma_tween")
		if eski is Tween and eski.is_valid():
			eski.kill()
	var bas := temel + (Vector2(panel.size.x * 0.22, 0.0) if yatay else Vector2(0.0, panel.size.y * 0.22))
	panel.position = bas
	panel.modulate.a = 0.0
	var tw := panel.create_tween().set_parallel()
	tw.tween_property(panel, "position", temel, KAYMA_SURESI).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, KAYMA_SURESI).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	panel.set_meta("kayma_tween", tw)


# Vurgulu dolu buton (ana menüde Oyna): normalde de vurgu rengiyle dolu, yazı koyu.
static func vurgulu_buton(dugme: Button, boyut: int) -> void:
	dugme.set_meta("tik_ses", "tik_ana")
	buton(dugme, boyut)
	var ust := Tema.renk("oyna")
	var koyu := Tema.renk("oyna_koyu")
	var yazi_rengi := Tema.renk("oyna_yazi")
	for durum in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		dugme.add_theme_color_override(durum, yazi_rengi)
	dugme.add_theme_stylebox_override("normal", _kutu(ust, 1.0, boyut, ust))
	dugme.add_theme_stylebox_override("hover", _kutu(ust, 0.9, boyut, ust))
	dugme.add_theme_stylebox_override("pressed", _kutu(koyu, 1.0, boyut, ust))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(koyu, 1.0, boyut, ust))
	_ikon_payi_uygula(dugme)


# Seçenek butonu (ayarlar): seçiliyken 'dugme' renginde dolu kapsül, yazı arka plan renginde.
static func secenek(dugme: Button, boyut: int) -> void:
	buton(dugme, boyut)
	var vurgu := Tema.renk("dugme")
	var koyu := Tema.renk("arka_plan")
	dugme.add_theme_stylebox_override("pressed", _kutu(vurgu, 1.0, boyut))
	dugme.add_theme_stylebox_override("hover_pressed", _kutu(vurgu, 1.0, boyut))
	dugme.add_theme_color_override("font_pressed_color", koyu)
	dugme.add_theme_color_override("font_hover_pressed_color", koyu)
	_ikon_payi_uygula(dugme)


# Tuşun soluna ikon çizer (bir kez bağlanır); yazı ikon payı kadar sağa kayar.
static func ikon_ekle(dugme: Button, ikon: String) -> void:
	dugme.set_meta("ikon_adi", ikon)
	if not dugme.has_meta("ikon_cizim_bagli"):
		dugme.set_meta("ikon_cizim_bagli", true)
		dugme.draw.connect(func(): _ikon_ciz(dugme))
	_ikon_payi_uygula(dugme)
	dugme.queue_redraw()


# Yazısız kare ikon tuşu (örn. Ayarlar çarkı): köşe yarıçapı kenar×IKON_TUSU_KOSE, ortada ikon.
static func ikon_tusu(dugme: Button, ikon: String, kenar: float) -> void:
	dugme.text = ""
	dugme.custom_minimum_size = Vector2(kenar, kenar)
	dugme.size = Vector2(kenar, kenar)
	dugme.set_meta("ikon_adi", ikon)
	dugme.set_meta("ikon_tusu", true)
	var vurgu := Tema.renk("dugme")
	var boyut := int(kenar * IKON_TUSU_YAZI)
	dugme.set_meta("stil_boyut", boyut)
	var durumlar := {"normal": KAPSUL_DOLGU, "hover": 0.16, "pressed": 0.3, "hover_pressed": 0.3}
	for durum in durumlar:
		var kutu := _kutu(vurgu, durumlar[durum], boyut)
		kutu.set_corner_radius_all(int(kenar * IKON_TUSU_KOSE))
		kutu.content_margin_left = 0
		kutu.content_margin_right = 0
		kutu.content_margin_top = 0
		kutu.content_margin_bottom = 0
		dugme.add_theme_stylebox_override(durum, kutu)
	dugme.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if not dugme.has_meta("tik_bagli"):
		dugme.set_meta("tik_bagli", true)
		dugme.pressed.connect(func(): Ses.cal("tik"))
	tepki(dugme)
	if not dugme.has_meta("ikon_cizim_bagli"):
		dugme.set_meta("ikon_cizim_bagli", true)
		dugme.draw.connect(func(): _ikon_ciz(dugme))
	dugme.queue_redraw()


static func _ikon_boy(dugme: Button) -> float:
	if dugme.has_meta("ikon_tusu"):
		return minf(dugme.size.x, dugme.size.y) * IKON_TUSU_IKON
	return float(dugme.get_theme_font_size("font_size")) * IKON_BOY_ORANI


# İkonlu tuşta sol iç boşluğu taban değer + ikon payı yapar (tekrar çağrılırsa aynı sonuç).
static func _ikon_payi_uygula(dugme: Button) -> void:
	if not dugme.has_meta("ikon_adi") or dugme.has_meta("ikon_tusu") or not dugme.has_meta("stil_boyut"):
		return
	var boyut: int = dugme.get_meta("stil_boyut")
	var pay := float(boyut) * IKON_BOY_ORANI * (1.0 + IKON_ARALIK)
	for durum in ["normal", "hover", "pressed", "hover_pressed"]:
		var kutu := dugme.get_theme_stylebox(durum)
		if kutu is StyleBoxFlat:
			kutu.content_margin_left = float(boyut) * KAPSUL_YATAY_PAY + pay


static func _ikon_ciz(dugme: Button) -> void:
	if not dugme.has_meta("ikon_adi"):
		return
	var ad: String = dugme.get_meta("ikon_adi")
	var renk := dugme.get_theme_color("font_color")
	var boy := _ikon_boy(dugme)
	if dugme.has_meta("ikon_tusu"):
		IkonCizim.ciz(dugme, ad, dugme.size * 0.5, boy, Tema.renk("dugme"))
		return
	# Yazının solunda: yazı, ikon payından sonraki alanda ortalı.
	var font := dugme.get_theme_font("font")
	var yazi_en := font.get_string_size(dugme.text, HORIZONTAL_ALIGNMENT_LEFT, -1, dugme.get_theme_font_size("font_size")).x
	var kutu := dugme.get_theme_stylebox("normal")
	var sol := kutu.content_margin_left
	var sag := kutu.content_margin_right
	var yazi_merkez_x := (sol + dugme.size.x - sag) * 0.5
	var ikon_x := yazi_merkez_x - yazi_en * 0.5 - boy * IKON_ARALIK - boy * 0.5
	IkonCizim.ciz(dugme, ad, Vector2(ikon_x, dugme.size.y * 0.5), boy, renk)


static func _kutu(kenar_rengi: Color, dolgu_opakligi: float, boyut: int, dolgu_rengi := Color(0, 0, 0, -1)) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	var dolgu := kenar_rengi if dolgu_rengi.a < 0.0 else dolgu_rengi
	# Gölge kutunun ALTINA çizilir; dolgu yarı saydam olursa parlama içeriden görünüp tuş dolu görünür.
	# Bu yüzden açık ton doğrudan arka planla karıştırılıp opak boyanır; görünüm aynı kalır, parlama
	# içeriden sızmaz (sahada Ayarlar'da seçili/seçili olmayan tuşlar ayırt edilemiyordu).
	if dolgu_opakligi < 1.0:
		kutu.bg_color = Tema.renk("arka_plan").lerp(dolgu, dolgu_opakligi)
	else:
		kutu.bg_color = Color(dolgu, 1.0)
	kutu.border_color = kenar_rengi
	kutu.set_border_width_all(maxi(2, int(boyut * KAPSUL_KENAR)))
	kutu.set_corner_radius_all(KAPSUL_KOSE)  # Büyük değer: Godot kenarın yarısına kısar → kapsül.
	kutu.content_margin_left = boyut * KAPSUL_YATAY_PAY
	kutu.content_margin_right = boyut * KAPSUL_YATAY_PAY
	kutu.content_margin_top = boyut * KAPSUL_DIKEY_PAY
	kutu.content_margin_bottom = boyut * KAPSUL_DIKEY_PAY
	if Tema.parlama:
		kutu.shadow_color = Color(kenar_rengi, 0.6)
		kutu.shadow_size = int(boyut * KAPSUL_PARLAMA)
	return kutu

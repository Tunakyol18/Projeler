extends TestTemel

# "Görev Tamam" kuyruğu (2026-12-12): bitiş ekranının sol üst köşesinde kutucuklar sırayla belirir,
# en fazla ikisi görünür; üstteki KALMA sonunda yukarı kayıp söner, alttaki üst yuvaya kayar, sıradaki
# aşağıdan gelir. Zaman `_process(delta)` ile elle ilerletilir.

const BETIK := "res://arayuz/gorev_kuyrugu.gd"


func _kuyruk() -> Control:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Görev kuyruğu yok: " + BETIK)
		return null
	var k: Control = load(BETIK).new()
	k._ready()
	return k


# Zamanı küçük adımlarla ilerletir (kare işlemez; kuyruk elle beslener).
func _ilerlet(k: Control, sure: float) -> void:
	var adim := 0.05
	var gecen := 0.0
	while gecen < sure:
		var d: float = minf(adim, sure - gecen)
		k._process(d)
		gecen += d


# 3 id: başta iki kutu görünür; KALMA + KAYMA sonrası ilki gitmiş, ikincisi üstte, üçüncüsü altta.
func test_kuyruk_sirayla_akar() -> void:
	var k := _kuyruk()
	if k == null:
		return
	if not k.has_method("baslat"):
		dogrula(false, "GorevKuyrugu.baslat yok")
		k.free()
		return
	dogrula(k.GORUNEN_EN_FAZLA == 2, "aynı anda en fazla 2 kutu görünmeli")
	var idler: Array[String] = ["GOREV_SKOR_1", "GOREV_ADIM_1", "GOREV_KOSU_1"]
	k.baslat(idler, 1000.0)
	dogrula(k.aktif(), "kuyruk başlatılınca etkin olmalı")
	dogrula(k.gorunen_kutu_sayisi() == 0, "başlangıç gecikmesi dolmadan kutu görünmemeli")
	# Gecikme + giriş animasyonları: iki kutu görünür.
	_ilerlet(k, k.BASLAMA_GECIKMESI + 0.7)
	dogrula(k.gorunen_kutu_sayisi() == 2, "başta iki kutu görünmeli, %d" % k.gorunen_kutu_sayisi())
	dogrula(k.baslik_metni(0) == tr("GOREV_TAMAM"), "üst yazı 'Görev Tamam' olmalı, '%s'" % k.baslik_metni(0))
	dogrula(k.id_metni(0) == tr(Gorevler.ceviri_ad(idler[0])),
		"ilk kutu ilk görevin adını yazmalı, '%s'" % k.id_metni(0))
	dogrula(k.id_metni(1) == tr(Gorevler.ceviri_ad(idler[1])),
		"ikinci kutu ikinci görevin adını yazmalı, '%s'" % k.id_metni(1))
	# KALMA + KAYMA sonrası: ilk kutu gider, ikincisi üste, üçüncüsü alta gelir.
	_ilerlet(k, k.KALMA + k.KAYMA + 0.06)
	dogrula(k.gorunen_kutu_sayisi() == 2, "yerine yeni kutu gelmeli, %d" % k.gorunen_kutu_sayisi())
	dogrula(k.kutu_id(0) == idler[1], "ikinci kutu üst yuvaya kaymalı, '%s'" % k.kutu_id(0))
	dogrula(k.kutu_id(1) == idler[2], "üçüncü kutu alt yuvaya gelmeli, '%s'" % k.kutu_id(1))
	dogrula(k.kutu_y(0) < k.kutu_y(1), "üstteki kutunun y'si küçük olmalı: %.1f vs %.1f" % [k.kutu_y(0), k.kutu_y(1)])
	# Liste bitince son kutular da çıkar: ekran temiz kalır.
	_ilerlet(k, 6.0)
	dogrula(k.gorunen_kutu_sayisi() == 0, "sonunda hiç kutu kalmamalı, %d" % k.gorunen_kutu_sayisi())
	dogrula(not k.aktif(), "kuyruk bitince etkin olmamalı")
	k.free()


# Boş liste: hiç kutu yok, kuyruk etkin değil.
func test_bos_listede_kutu_yok() -> void:
	var k := _kuyruk()
	if k == null or not k.has_method("baslat"):
		if k != null:
			k.free()
		return
	var bos: Array[String] = []
	k.baslat(bos, 1000.0)
	_ilerlet(k, 3.0)
	dogrula(k.gorunen_kutu_sayisi() == 0, "boş listede kutu olmamalı, %d" % k.gorunen_kutu_sayisi())
	dogrula(not k.aktif(), "boş listede kuyruk etkin olmamalı")
	k.free()


# Başarım id'si "Başarım Açıldı", görev id'si "Görev Tamam" başlığı alır.
func test_basarim_basligi() -> void:
	var k := _kuyruk()
	if k == null or not k.has_method("baslat"):
		if k != null:
			k.free()
		return
	var idler: Array[String] = ["BASARIM_YAGMUR"]
	k.baslat(idler, 1000.0)
	_ilerlet(k, k.BASLAMA_GECIKMESI + 0.7)
	dogrula(k.gorunen_kutu_sayisi() == 1, "tek kutu görünmeli, %d" % k.gorunen_kutu_sayisi())
	dogrula(k.baslik_metni(0) == tr("BASARIM_TAMAM"),
		"başarımda üst yazı 'Başarım Açıldı' olmalı, '%s'" % k.baslik_metni(0))
	dogrula(k.id_metni(0) == tr(Gorevler.ceviri_ad("BASARIM_YAGMUR")), "başarımın adı yazılmalı")
	k.free()


# Sığdırma (2026-12-13): uzun yazı önce küçülür (en çok %75), yine sığmazsa "…" ile kırpılır.
func test_sigdir() -> void:
	var font: Font = ArayuzStil.BASLIK_FONTU
	var kisa: Dictionary = GorevKuyrugu.sigdir("Kısa", font, 30, 500.0)
	dogrula(kisa["metin"] == "Kısa" and int(kisa["boy"]) == 30, "sığan yazı değişmemeli")
	var uzun := "Isterse Ordu Gelsin Achievement Unlocked Uzun Bir Ad"
	var en := 160.0
	var s: Dictionary = GorevKuyrugu.sigdir(uzun, font, 30, en)
	var olcu: float = font.get_string_size(String(s["metin"]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(s["boy"])).x
	dogrula(olcu <= en, "sığdırılan yazı ene sığmalı (%.1f > %.1f)" % [olcu, en])
	dogrula(int(s["boy"]) >= 20, "yazı %%65'ten fazla küçülmemeli (%d)" % int(s["boy"]))
	dogrula(String(s["metin"]).ends_with("…"), "sığmayan yazı … ile bitmeli: " + String(s["metin"]))


# En uzun adlı görevlerle iki kutu yatay ve dikey ekranda taşmaz, birbirine binmez.
func test_uzun_adlar_tasmaz() -> void:
	for kisa: float in [1000.0, 720.0]:
		var k := _kuyruk()
		if k == null:
			return
		var idler: Array[String] = ["BASARIM_KUSATMA", "GOREV_SKOR_1"]
		k.baslat(idler, kisa)
		_ilerlet(k, 1.5)
		dogrula(k.gorunen_kutu_sayisi() == 2, "iki kutu görünmeli")
		var kutular: Array[Rect2] = []
		for c in k.get_children():
			var panel := c as Control
			kutular.append(Rect2(Vector2(0.0, panel.position.y), panel.size))
			dogrula(panel.size.x <= kisa * 0.31, "kutu küçük olmalı (%.1f)" % panel.size.x)
			var metin: Control = panel.get_node("Metin")
			for etiket: Label in [metin.get_node("Baslik"), metin.get_node("Ad")]:
				var boy: int = etiket.get_theme_font_size("font_size")
				var w: float = ArayuzStil.BASLIK_FONTU.get_string_size(etiket.text, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
				dogrula(w <= metin.size.x + 0.5, "%s taşmamalı (%.1f > %.1f)" % [etiket.text, w, metin.size.x])
		if kutular.size() == 2:
			dogrula(not kutular[0].intersects(kutular[1]), "kutular birbirine binmemeli")
		k.free()

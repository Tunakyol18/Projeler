extends TestTemel

# Yerlesim (PLAN.md §17.4, §17.9): yatayda sağ sütun, dikeyde eski düzen (arena tam ortada,
# panel yok), ortada açılan pencere ve geçiş eğrisi.

const YOL := "res://scriptler/yerlesim.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL)


func test_yatay_yerlesim() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	var m: Dictionary = y.menu(ekran)
	var sutun: Rect2 = m["sutun"]
	var merkez: Vector2 = m["arena_merkez"]
	var olcek: float = m["arena_olcek"]
	dogrula(Rect2(Vector2.ZERO, ekran).encloses(sutun), "yatay sütun ekranın içinde olmalı: %s" % sutun)
	dogrula(is_equal_approx(sutun.end.x, ekran.x) and sutun.position.x > 0.0, "yatay sütun sağ kenarda olmalı")
	dogrula(not sutun.has_point(merkez), "arena merkezi sütunun dışında olmalı")
	dogrula(merkez.x < sutun.position.x, "arena merkezi sütunun solunda olmalı")
	var kisa := minf(ekran.x, ekran.y)
	dogrula(olcek > 0.0 and olcek <= y.MENU_OLCEGI + 0.001, "ölçek MENU_OLCEGI'ni aşmamalı")
	dogrula(olcek * kisa <= sutun.position.x and olcek * kisa <= ekran.y, "arena kalan alana sığmalı")


# Dikeyde panel yok: arena ekranın tam ortasında, menü ölçeğinde (PLAN.md §17.9).
func test_dikey_yerlesim_arena_tam_ortada() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(800, 1280)
	var m: Dictionary = y.menu(ekran)
	var panel: Rect2 = m["sutun"]
	dogrula(not m["yatay"], "800x1280 dikey sayılmalı")
	dogrula(panel.get_area() == 0.0, "dikeyde sütun/panel olmamalı: %s" % panel)
	var beklenen := ekran / 2.0 - Vector2(0.0, y.MENU_YUKARI * minf(ekran.x, ekran.y))
	dogrula(m["arena_merkez"].is_equal_approx(beklenen), "dikeyde arena MENU_YUKARI kadar yukarıda olmalı: %s" % m["arena_merkez"])
	dogrula(is_equal_approx(m["arena_olcek"], y.MENU_OLCEGI), "dikeyde arena menü ölçeğinde olmalı")


func test_menu_dikey_arena_yukarida() -> void:
	var y = _betik()
	if y == null:
		return
	dogrula(y.menu(Vector2(720, 1600))["arena_merkez"].y < 800.0, "720x1600 menüde arena ekran ortasından yukarıda olmalı")
	dogrula(is_equal_approx(y.MENU_YUKARI, 0.08), "MENU_YUKARI 0.08 olmalı")
	# Yatayda arena yukarı kaymaz (sütunun solundaki alanın merkezinde kalır).
	var yatay: Dictionary = y.menu(Vector2(1280, 800))
	dogrula(is_equal_approx(yatay["arena_merkez"].y, 400.0), "yatayda arena dikey ortada kalmalı")


func test_gecis_sonunda_merkez() -> void:
	var y = _betik()
	if y == null:
		return
	dogrula(y.gecis(1.0, Vector2(720, 1600))["merkez"] == Vector2(360, 800), "geçiş sonunda arena ekran merkezinde olmalı")
	dogrula(y.gecis(0.0, Vector2(720, 1600))["merkez"].y < 800.0, "geçiş başında arena yukarıda olmalı")


# Çok dar, çok geniş ve kareye yakın ekranlarda arena ile sütun/panel üst üste binmemeli.
func test_uc_ekran_oranlarinda_cakisma_yok() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(500, 1200), Vector2(800, 760), Vector2(760, 800), Vector2(2400, 800)]:
		var m: Dictionary = y.menu(ekran)
		var sutun: Rect2 = m["sutun"]
		var merkez: Vector2 = m["arena_merkez"]
		# Arenanın görsel sınırı doğma çemberidir; uzun telefonda ölçek büyüyünce enine taşabilir
		# (oklar ekran kenarından girer), bu yüzden dikeyde sığması denetlenir.
		var yaricap: float = m["arena_olcek"] * minf(ekran.x, ekran.y) * Arena.DOGMA_ORANI
		var arena_kutusu := Rect2(merkez - Vector2.ONE * yaricap, Vector2.ONE * yaricap * 2.0)
		dogrula(not sutun.intersects(arena_kutusu), "%s ekranda arena ile sütun çakışmamalı" % ekran)
		dogrula(arena_kutusu.position.y >= -0.5 and arena_kutusu.end.y <= ekran.y + 0.5,
			"%s ekranda arena dikeyde içinde kalmalı: %s" % [ekran, arena_kutusu])


# Menü demosu oyun boyutunda (Task 9): dikeyde 1.0, yatayda sığma sınırıyla 1.0'a kadar.
func test_menu_demosu_oyun_boyutunda() -> void:
	var y = _betik()
	if y == null:
		return
	dogrula(is_equal_approx(y.MENU_OLCEGI, 1.0), "MENU_OLCEGI 1.0 olmalı, %s" % y.MENU_OLCEGI)
	var dikey: Dictionary = y.menu(Vector2(540, 1200))
	dogrula(dikey["arena_olcek"] >= 1.0, "dikey menü ölçeği oyun boyutundan küçük olmamalı, %s" % dikey["arena_olcek"])
	dogrula(is_equal_approx(y.menu(Vector2(720, 1080))["arena_olcek"], 1.0), "tablet dikeyde menü ölçeği 1.0 olmalı")
	var gd0: Dictionary = y.gecis(0.0, Vector2(540, 1200))
	dogrula(is_equal_approx(gd0["olcek"], dikey["arena_olcek"]), "dikey geçiş p=0 ölçeği menü ölçeği olmalı, %s" % gd0["olcek"])
	var tablet: Dictionary = y.menu(Vector2(1280, 800))
	dogrula(absf(tablet["arena_olcek"] - 0.893) < 0.001, "yatay tablet ölçeği ~0.893 olmalı, %s" % tablet["arena_olcek"])


func test_gecis_uclari_ve_yonu() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	var m: Dictionary = y.menu(ekran)
	var g0: Dictionary = y.gecis(0.0, ekran)
	var g5: Dictionary = y.gecis(0.5, ekran)
	var g1: Dictionary = y.gecis(1.0, ekran)
	dogrula(is_equal_approx(g0["olcek"], m["arena_olcek"]), "p=0 ölçek menü ölçeği olmalı")
	dogrula(g0["merkez"].is_equal_approx(m["arena_merkez"]), "p=0 merkez menü merkezi olmalı")
	dogrula(is_equal_approx(g0["sutun_alfa"], 1.0), "p=0 sütun tam görünür olmalı")
	dogrula(is_equal_approx(g1["olcek"], 1.0), "p=1 ölçek 1 olmalı")
	dogrula(g1["merkez"].is_equal_approx(ekran / 2.0), "p=1 merkez ekran ortası olmalı")
	dogrula(is_equal_approx(g1["sutun_alfa"], 0.0), "p=1 sütun alfası 0 olmalı")
	dogrula(g0["olcek"] < g5["olcek"] and g5["olcek"] < g1["olcek"], "ölçek p ile artmalı")
	dogrula(g0["sutun_alfa"] > g5["sutun_alfa"] and g5["sutun_alfa"] > g1["sutun_alfa"], "sütun alfası p ile azalmalı")
	# Kübik yavaşlayan eğri: p=0.5'te yolun 1 - 0.5^3 = 0.875'i alınmış olmalı.
	dogrula(is_equal_approx(g5["sutun_alfa"], 0.125), "kübik eğride p=0.5 alfa 0.125 olmalı, %s" % g5["sutun_alfa"])
	dogrula(g1["sutun_kayma"].x > 0.0, "yatayda sütun sağa kaymalı")
	var gd1: Dictionary = y.gecis(1.0, Vector2(800, 1280))
	dogrula(gd1["sutun_kayma"] == Vector2.ZERO, "dikeyde kayacak panel yok")
	dogrula(gd1["merkez"].is_equal_approx(Vector2(400, 640)) and is_equal_approx(gd1["olcek"], 1.0), "dikeyde de tam ekrana büyümeli")


func test_dunya_donusumu() -> void:
	var y = _betik()
	if y == null:
		return
	var ekran := Vector2(1280, 800)
	dogrula(y.dunya_donusumu(ekran, ekran / 2.0, 1.0) == Transform2D.IDENTITY, "tam ekran dönüşümü birim olmalı")
	var m: Dictionary = y.menu(ekran)
	var t: Transform2D = y.dunya_donusumu(ekran, m["arena_merkez"], m["arena_olcek"])
	dogrula((t * (ekran / 2.0)).is_equal_approx(m["arena_merkez"]), "ekran ortası arena merkezine taşınmalı")
	dogrula(is_equal_approx(t.get_scale().x, m["arena_olcek"]), "dönüşüm ölçeği arena ölçeği olmalı")


# Ayarlar (ve dikeyde duraklat/bitiş) ekranın ortasında açılan pencere (PLAN.md §17.9).
func test_pencere_ortada_ve_ekranda() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(1280, 800), Vector2(800, 1280), Vector2(720, 720), Vector2(2400, 1080), Vector2(500, 1200)]:
		var p: Rect2 = y.pencere(ekran)
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(p), "%s ekranda pencere ekranın içinde olmalı: %s" % [ekran, p])
		dogrula(p.get_center().is_equal_approx(ekran / 2.0), "%s ekranda pencere ortada olmalı" % ekran)
		dogrula(p.size.x < ekran.x or p.size.y < ekran.y, "%s ekranda pencere tam ekran olmamalı" % ekran)
		dogrula(minf(p.size.x, p.size.y) >= minf(ekran.x, ekran.y) * 0.6, "%s ekranda pencere çok küçük olmamalı" % ekran)
	var kucuk: Rect2 = y.pencere(Vector2(800, 1280), 0.8, 0.9)
	dogrula(kucuk.size.x < y.pencere(Vector2(800, 1280)).size.x, "oran küçülünce pencere de küçülmeli")


# Oyun ekranı göstergeleri (PLAN.md §19.5): skor kutusu sol üstte, duraklat sağ üstte;
# ölçüler kısa kenara göre. Sol alttaki yetenek ikonları kalktı (bkz. §43).
func test_hud_kutu_sol_ustte() -> void:
	var y = _betik()
	if y == null:
		return
	var h: Dictionary = y.hud(Vector2(1280, 800))
	var s := 800.0
	var kutu: Rect2 = h["kutu"]
	var duraklat: Rect2 = h["duraklat"]
	dogrula(kutu.position.is_equal_approx(Vector2(0.045 * s, 0.045 * s)), "kutu sol üstte olmalı: %s" % kutu)
	dogrula(is_equal_approx(kutu.size.x, 0.42 * s), "kutu eni 0,42·S olmalı: %s" % kutu.size.x)
	dogrula(is_equal_approx(kutu.size.y, kutu.size.x * 0.30), "kutu boyu en × 0,30 olmalı: %s" % kutu.size.y)
	dogrula(is_equal_approx(duraklat.end.x, 1280.0 - 0.045 * s), "duraklat sağ kenarda olmalı: %s" % duraklat)
	dogrula(is_equal_approx(duraklat.position.y, kutu.position.y), "duraklat kutuyla aynı üst hizada olmalı")
	dogrula(h["ad_y"] > kutu.end.y, "saldırı adı kutunun altında olmalı")
	dogrula(h["telefon"] == false, "16:10 telefon sayılmamalı")
	dogrula(not h.has("yetenek"), "sol alttaki yetenek alanı Yerlesim.hud'dan kalkmalı")


# Telefonda (uzun kenar / kısa kenar > 1,8) kutu biraz aşağıda.
func test_hud_telefon_paylari() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(2400, 1080), Vector2(1080, 2400)]:
		var s := 1080.0
		var h: Dictionary = y.hud(ekran)
		dogrula(h["telefon"] == true, "%s telefon sayılmalı" % ekran)
		dogrula(is_equal_approx(h["kutu"].position.y, (0.045 + 0.05) * s), "%s kutu payla aşağıda olmalı: %s" % [ekran, h["kutu"]])


# Göstergeler okların doğduğu çemberin (merkez, 0,45·S) içine binmez.
func test_hud_dogma_cemberine_binmez() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(1280, 800), Vector2(800, 1280), Vector2(2400, 1080), Vector2(1080, 2400)]:
		var h: Dictionary = y.hud(ekran)
		var merkez: Vector2 = ekran / 2.0
		var sinir := 0.45 * minf(ekran.x, ekran.y)
		for ad in ["kutu"]:
			var r: Rect2 = h[ad]
			var en_yakin := Vector2(clampf(merkez.x, r.position.x, r.end.x), clampf(merkez.y, r.position.y, r.end.y))
			dogrula(en_yakin.distance_to(merkez) > sinir, "%s ekranda %s doğma çemberine biniyor: %s" % [ekran, ad, r])


# Panelsiz bitiş yerleşimi (PLAN.md §22): başlık+skor kalbin üstünde, butonlar altında.
func test_bitis_kalbin_cevresinde() -> void:
	var y = _betik()
	if y == null:
		return
	if not y.has_method("bitis"):
		dogrula(false, "Yerlesim.bitis() yok")
		return
	for ekran in [Vector2(1280, 800), Vector2(540, 1200)]:
		var m := Arena.new(ekran)
		var b: Dictionary = y.bitis(ekran)
		var ust: Rect2 = b["ust"]
		var butonlar: Rect2 = b["butonlar"]
		dogrula(ust.end.y <= m.merkez.y - m.kalp_yaricapi, "%s üst kutu kalbin üstünde olmalı: %s" % [ekran, ust])
		dogrula(butonlar.position.y >= m.merkez.y + m.kalp_yaricapi, "%s butonlar kalbin altında olmalı: %s" % [ekran, butonlar])
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(ust), "%s üst kutu ekranın içinde olmalı: %s" % [ekran, ust])
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(butonlar), "%s butonlar ekranın içinde olmalı: %s" % [ekran, butonlar])
		dogrula(b["yatay"] == (ekran.x >= ekran.y), "%s yatay bayrağı yanlış" % ekran)


# Uzun ekran ölçeklemesi (PLAN.md §35): 1.6 ve altı değişmez, 2.1 ve üstü en büyük, arada artar.
func test_ui_olcek_uzun_ekran() -> void:
	var y = _betik()
	if y == null or not y.has_method("ui_olcek"):
		dogrula(false, "Yerlesim.ui_olcek() yok")
		return
	dogrula(is_equal_approx(y.ui_olcek(Vector2(720, 1080)), 1.0), "1.5 oran (tablet) ölçek 1.0 olmalı")
	dogrula(is_equal_approx(y.ui_olcek(Vector2(1280, 960)), 1.0), "1.333 yatay ölçek 1.0 olmalı")
	dogrula(is_equal_approx(y.ui_olcek(Vector2(780, 1688)), y.TELEFON_OLCEK_EN_COK), "2.17 oran en büyük ölçeği almalı")
	dogrula(is_equal_approx(y.ui_olcek(Vector2(720, 1600)), y.TELEFON_OLCEK_EN_COK), "2.22 oran en büyük ölçeği almalı")
	var onceki := 1.0
	for oran in [1.7, 1.8, 1.9, 2.0]:
		var f: float = y.ui_olcek(Vector2(500.0 * oran, 500.0))
		dogrula(f >= onceki - 0.0001, "%s oranda ölçek artmalı (%s < %s)" % [oran, f, onceki])
		dogrula(f <= y.TELEFON_OLCEK_EN_COK + 0.0001, "%s oranda ölçek en büyüğü aşmamalı" % oran)
		onceki = f
	dogrula(onceki > 1.0, "2.0 oranda ölçek 1'den büyük olmalı")
	dogrula(is_equal_approx(y.ui_taban(Vector2(720, 1080)), 720.0), "tablette ölçü tabanı kısa kenar olmalı")
	dogrula(is_equal_approx(y.ui_taban(Vector2(780, 1688)), 780.0 * y.TELEFON_OLCEK_EN_COK), "telefonda taban büyümeli")


func test_tablet_mi_sinirlari() -> void:
	var y = _betik()
	if y == null:
		return
	if not y.has_method("tablet_mi"):
		dogrula(false, "Yerlesim.tablet_mi() yok")
		return
	dogrula(y.tablet_mi(Vector2(1080, 2400), 420) == false, "1080x2400 @420dpi telefon olmalı")
	dogrula(y.tablet_mi(Vector2(750, 1334), 326) == false, "750x1334 @326dpi küçük telefon olmalı")
	dogrula(y.tablet_mi(Vector2(1488, 2266), 326) == true, "iPad mini @326dpi tablet olmalı")
	dogrula(y.tablet_mi(Vector2(1600, 2560), 249) == true, "Poco Pad @249dpi tablet olmalı")
	dogrula(y.tablet_mi(Vector2(1080, 2400), 0) == false, "dpi=0 yedek: 20:9 oran telefon olmalı")
	dogrula(y.tablet_mi(Vector2(1600, 2560), 0) == true, "dpi=0 yedek: 16:10 oran tablet olmalı")


func test_hud_saldiri_ad_alani() -> void:
	var y = _betik()
	if y == null:
		return
	var dikey: Dictionary = y.hud(Vector2(1080, 2400))
	if not dikey.has("ad_ustte") or not dikey.has("ad_alani"):
		dogrula(false, "Yerlesim.hud() içinde ad_ustte / ad_alani yok")
		return
	dogrula(dikey["ad_ustte"] == true, "dikey telefonda saldırı adı üst boşlukta olmalı")
	var alan: Rect2 = dikey["ad_alani"]
	var ust_sinir: float = maxf(dikey["kutu"].end.y, dikey["duraklat"].end.y)
	var arena_ust: float = 2400.0 * 0.5 - Arena.DOGMA_ORANI * 1080.0
	dogrula(alan.position.y >= ust_sinir - 0.1 and alan.end.y <= arena_ust + 0.1,
		"üst alan kutu ile arena arasında olmalı: %s" % alan)
	var yatay: Dictionary = y.hud(Vector2(1280, 800))
	dogrula(yatay["ad_ustte"] == false, "yatay ekranda saldırı adı sol tarafta olmalı")
	var kare_dikey: Dictionary = y.hud(Vector2(760, 800))
	dogrula(kare_dikey["ad_ustte"] == false, "dar üst boşluklu dikey ekranda sol moda düşmeli")


# Seri sayacı ve Kıl Payı (PLAN.md §47, yenileme 2026-12-14): ekranda, skor kutusuna, duraklata ve ok
# yollarına binmez. Seri dikeyde çemberin üst-sağında, yatayda sağ orta hizadadır; Kıl Payı sol üsttedir.
func test_hud_seri_sayaci_yeri() -> void:
	var y = _betik()
	if y == null:
		return
	for ekran in [Vector2(1280, 800), Vector2(800, 1280), Vector2(2400, 1080), Vector2(1080, 2400), Vector2(720, 1600), Vector2(540, 1200)]:
		var h: Dictionary = y.hud(ekran)
		var seri: Rect2 = h["seri"]
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(seri), "%s: seri ekran dışında, %s" % [ekran, seri])
		dogrula(not seri.intersects(h["kutu"]), "%s: seri skor kutusuna biniyor" % ekran)
		dogrula(not seri.intersects(h["duraklat"]), "%s: seri duraklata biniyor" % ekran)
		var kil: Rect2 = h["kil_payi"]
		dogrula(Rect2(Vector2.ZERO, ekran).encloses(kil), "%s: kıl payı ekran dışında, %s" % [ekran, kil])
		dogrula(not kil.intersects(h["kutu"]), "%s: kıl payı skor kutusuna biniyor" % ekran)
		dogrula(kil.get_center().x < ekran.x * 0.5, "%s: kıl payı sol yarıda olmalı" % ekran)
		dogrula(seri.get_center().x > ekran.x * 0.5, "%s: seri sağ yarıda olmalı" % ekran)
		# Oklar yalnız dört yönden gelir: sayaç dikey ve yatay ok yollarına binmemeli.
		var merkez: Vector2 = ekran / 2.0
		var s: float = minf(ekran.x, ekran.y)
		var yol: float = 0.1 * s
		var dogma: float = Arena.DOGMA_ORANI * s
		dogrula(seri.position.x > merkez.x + yol or seri.end.y < merkez.y - dogma, "%s: seri dikey ok yoluna biniyor" % ekran)
		dogrula(seri.end.y < merkez.y - yol or seri.position.x > merkez.x + dogma, "%s: seri yatay ok yoluna biniyor" % ekran)
		if ekran.x >= ekran.y:
			dogrula(absf(seri.get_center().y - ekran.y * 0.53) < s * 0.08,
				"%s: yatayda seri orta hizada olmalı, y=%.1f" % [ekran, seri.get_center().y])
		else:
			dogrula(seri.get_center().y < merkez.y - dogma,
				"%s: dikeyde seri doğma çemberinin üstünde olmalı" % ekran)

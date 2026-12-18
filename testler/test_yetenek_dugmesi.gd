extends TestTemel

# Yetenek düğmeleri ve kademe göstergesi (spec 2026-12-18 §6.5): durumlar, dairesel isabet, yerleşim.

const DUGME := "res://arayuz/yetenek_dugmesi.gd"
const YERLESIM := "res://scriptler/yerlesim.gd"


func _dugme() -> Control:
	var d = ornek_olustur(DUGME)
	if d == null:
		return null
	d.position = Vector2(100, 200)
	d.size = Vector2(120, 120)
	return d


func _yerlesim() -> Script:
	if not ResourceLoader.exists(YERLESIM):
		dogrula(false, "Script bulunamadı: " + YERLESIM)
		return null
	var y: Script = load(YERLESIM)
	if not y.has_method("yetenek_dugmeleri") or not y.has_method("kademe_gostergesi"):
		dogrula(false, "Yerlesim.yetenek_dugmeleri / kademe_gostergesi yok")
		return null
	return y


func test_durum_gecisleri() -> void:
	var d = _dugme()
	if d == null:
		return
	d.durum_ayarla(d.Durum.GIZLI, 0.0)
	dogrula(d.visible == false, "GIZLI düğme görünmemeli")
	d.durum_ayarla(d.Durum.DOLUYOR, 0.4)
	dogrula(d.visible == true, "DOLUYOR düğme görünmeli")
	dogrula(d.mouse_filter == Control.MOUSE_FILTER_IGNORE, "düğme dokunuşu yutmamalı (IGNORE)")
	d.free()


func test_icinde_mi_dairesel() -> void:
	var d = _dugme()
	if d == null:
		return
	d.durum_ayarla(d.Durum.HAZIR, 1.0)
	var merkez: Vector2 = d.position + d.size * 0.5
	dogrula(d.icinde_mi(merkez), "düğme merkezi içinde sayılmalı")
	dogrula(not d.icinde_mi(d.position + Vector2(2, 2)), "kare köşesi dairenin dışında sayılmalı")
	dogrula(not d.icinde_mi(merkez + Vector2(d.size.x, 0)), "düğmenin yanı dışarıda sayılmalı")
	d.free()


# Dokunma hedefi küçük ekranda bile GEC_ASGARI_BOY çapına denk.
func test_icinde_mi_asgari_hedef() -> void:
	var d = ornek_olustur(DUGME)
	if d == null:
		return
	d.position = Vector2(0, 0)
	d.size = Vector2(20, 20)
	d.durum_ayarla(d.Durum.HAZIR, 1.0)
	dogrula(d.icinde_mi(Vector2(10, 10) + Vector2(20, 0)), "küçük düğmede dokunma hedefi en az 44 px çap olmalı")
	d.free()


func test_yerlesim_dikey_telefon() -> void:
	var y = _yerlesim()
	if y == null:
		return
	var ekran := Vector2(1080, 2340)
	var guvenli := Rect2(Vector2.ZERO, ekran)
	var arena_alt := ekran.y * 0.5 + Arena.DOGMA_ORANI * 1080.0
	var r: Dictionary = y.yetenek_dugmeleri(ekran, guvenli, arena_alt)
	var kalkan: Rect2 = r["kalkan"]
	var ulti: Rect2 = r["ulti"]
	for ad in ["kalkan", "ulti"]:
		var k: Rect2 = r[ad]
		dogrula(k.position.y >= arena_alt, "%s arena altının altında olmalı: %s" % [ad, k])
		dogrula(guvenli.encloses(k), "%s güvenli alanın içinde olmalı: %s" % [ad, k])
	dogrula(kalkan.get_center().x < ekran.x * 0.5 and ulti.get_center().x > ekran.x * 0.5,
		"kalkan solda, ulti sağda olmalı")
	dogrula(absf(absf(kalkan.get_center().x - ekran.x * 0.5) - absf(ulti.get_center().x - ekran.x * 0.5)) <= 1.0,
		"düğmeler merkeze göre simetrik olmalı: %s / %s" % [kalkan, ulti])
	dogrula(not kalkan.intersects(ulti), "düğmeler çakışmamalı")
	dogrula(absf(kalkan.size.x - y.DUGME_CAP * 1080.0) < 1.0, "çap kısa kenarın DUGME_CAP'i olmalı: %s" % kalkan.size)


# Alt boşluk (hareket çubuğu) Geç'i tamamen yükseltir; düğme pop/ışımasıyla birlikte Geç'in üstünde kalır.
func test_yerlesim_dikey_gec_ustunde() -> void:
	var y = _yerlesim()
	if y == null:
		return
	for durum_: Array in [[Vector2(720, 1440), 0.0], [Vector2(720, 1440), 48.0], [Vector2(720, 1280), 0.0],
			[Vector2(720, 1280), 48.0], [Vector2(1080, 2340), 72.0]]:
		var ekran: Vector2 = durum_[0]
		var guvenli := Rect2(0.0, 0.0, ekran.x, ekran.y - float(durum_[1]))
		var arena_alt := ekran.y * 0.5 + Arena.DOGMA_ORANI * ekran.x
		var gec: Rect2 = y.alt_dugme(guvenli.size)
		var r: Dictionary = y.yetenek_dugmeleri(ekran, guvenli, arena_alt)
		for ad in ["kalkan", "ulti"]:
			var k: Rect2 = r[ad]
			var tasma: float = k.get_center().y + y.DUGME_TASMA * k.size.x * 0.5
			dogrula(not k.intersects(gec) and tasma < gec.position.y,
				"%s %s (alt %d) Geç'e binmemeli: taşma %.0f, Geç üstü %.0f" % [ekran, ad, durum_[1], tasma, gec.position.y])
			dogrula(guvenli.encloses(k), "%s %s güvenli alanda olmalı: %s" % [ekran, ad, k])


func test_yerlesim_yatay_tablet() -> void:
	var y = _yerlesim()
	if y == null:
		return
	var ekran := Vector2(2560, 1600)
	var guvenli := Rect2(Vector2.ZERO, ekran)
	var arena_alt := ekran.y * 0.5 + Arena.DOGMA_ORANI * 1600.0
	var r: Dictionary = y.yetenek_dugmeleri(ekran, guvenli, arena_alt)
	var kalkan: Rect2 = r["kalkan"]
	var ulti: Rect2 = r["ulti"]
	dogrula(kalkan.end.x <= ekran.x * 0.5, "kalkan sol yarıda olmalı: %s" % kalkan)
	dogrula(ulti.position.x >= ekran.x * 0.5, "ulti sağ yarıda olmalı: %s" % ulti)
	for ad in ["kalkan", "ulti"]:
		var k: Rect2 = r[ad]
		dogrula(k.position.y >= ekran.y * 0.5, "%s alt yarıda olmalı: %s" % [ad, k])
		dogrula(guvenli.encloses(k), "%s güvenli alanın içinde olmalı: %s" % [ad, k])
		# Arena (doğma çemberi) ile çakışmaz.
		var merkez := ekran * 0.5
		dogrula(k.get_center().distance_to(merkez) > Arena.DOGMA_ORANI * 1600.0 + k.size.x * 0.5,
			"%s doğma çemberine binmemeli: %s" % [ad, k])


func test_yerlesim_centikli() -> void:
	var y = _yerlesim()
	if y == null:
		return
	for ekran: Vector2 in [Vector2(1080, 2340), Vector2(2560, 1600)]:
		var guvenli := Rect2(0, 100, ekran.x, ekran.y - 200)
		var arena_alt := ekran.y * 0.5 + Arena.DOGMA_ORANI * minf(ekran.x, ekran.y)
		var r: Dictionary = y.yetenek_dugmeleri(ekran, guvenli, arena_alt)
		for ad in ["kalkan", "ulti"]:
			dogrula(guvenli.encloses(r[ad]), "%s çentikli ekranda %s güvenli alanın içinde olmalı: %s" % [ekran, ad, r[ad]])


func test_kademe_gostergesi_skorun_saginda() -> void:
	var y = _yerlesim()
	if y == null:
		return
	var ekran := Vector2(1080, 2340)
	var h: Dictionary = y.hud(ekran)
	var kutu: Rect2 = h["kutu"]
	var duraklat: Rect2 = h["duraklat"]
	var g: Rect2 = y.kademe_gostergesi(ekran, kutu, duraklat)
	dogrula(g.position.x >= kutu.end.x and g.end.x <= duraklat.position.x,
		"gösterge skor kutusu ile duraklat arasında olmalı: %s (kutu %s, duraklat %s)" % [g, kutu, duraklat])
	dogrula(g.size.x > 0.0 and g.size.y > 0.0, "gösterge boş olmamalı: %s" % g)
	dogrula(absf(g.get_center().y - kutu.get_center().y) <= 0.1 * 1080.0,
		"gösterge skor kutusuyla aynı dikey hizada olmalı: %s / %s" % [g, kutu])


# Yatayda gösterge skor kutusunun altına küçük olarak gelir.
func test_kademe_gostergesi_yatayda_kutunun_altinda() -> void:
	var y = _yerlesim()
	if y == null:
		return
	var ekran := Vector2(2560, 1600)
	var h: Dictionary = y.hud(ekran)
	var kutu: Rect2 = h["kutu"]
	var g: Rect2 = y.kademe_gostergesi(ekran, kutu, h["duraklat"])
	dogrula(g.position.y >= kutu.end.y and absf(g.position.x - kutu.position.x) < 1.0,
		"yatayda gösterge kutunun altında olmalı: %s / %s" % [g, kutu])
	dogrula(g.size.y < kutu.size.y, "yatayda gösterge kutudan küçük olmalı")


# Yetenek modunda (ana oyun) üst alan dengeli: dikey telefonda kılpayı ve seri aynı satırda, merkeze
# simetrik; üst blok–satır ve satır–arena boşlukları eşit. Yatayda kılpayı, ad ve göstergeler çakışmaz.
func test_yetenek_modunda_ust_alan_dengeli() -> void:
	var y = _yerlesim()
	if y == null:
		return
	for ekran: Vector2 in [Vector2(1080, 2340), Vector2(720, 1600), Vector2(1080, 2400)]:
		var h: Dictionary = y.hud(ekran, true)
		var s := minf(ekran.x, ekran.y)
		var seri: Rect2 = h["seri"]
		var kil: Rect2 = h["kil_payi"]
		var g: Rect2 = h["kademe"]
		dogrula(absf(seri.get_center().y - kil.get_center().y) < 1.0, "%s: kılpayı ve seri aynı satırda olmalı" % ekran)
		dogrula(absf((seri.get_center().x - ekran.x * 0.5) - (ekran.x * 0.5 - kil.get_center().x)) < 1.0,
			"%s: kılpayı ve seri merkeze simetrik olmalı" % ekran)
		var ust_blok: float = maxf(maxf(h["kutu"].end.y, h["duraklat"].end.y), g.end.y)
		var arena_ust: float = ekran.y * 0.5 - Arena.DOGMA_ORANI * s
		var bosluk_ust: float = seri.position.y - ust_blok
		var bosluk_alt: float = arena_ust - seri.end.y
		dogrula(bosluk_ust > 0.0 and absf(bosluk_ust - bosluk_alt) < 1.0,
			"%s: üst blok–satır ve satır–arena boşlukları eşit olmalı (%.1f / %.1f)" % [ekran, bosluk_ust, bosluk_alt])
		var ad: Rect2 = h["ad_alani"]
		dogrula(ad.end.y <= seri.position.y + 0.5 and ad.position.y >= ust_blok - 0.5,
			"%s: saldırı adı üst blok ile seri satırı arasında olmalı: %s" % [ekran, ad])
	var yatay: Dictionary = y.hud(Vector2(2560, 1600), true)
	var gy: Rect2 = yatay["kademe"]
	dogrula(yatay["kil_payi"].position.y >= gy.end.y, "yatayda kılpayı göstergenin altında olmalı")
	dogrula(float(yatay["ad_y"]) > gy.end.y, "yatayda saldırı adı göstergenin altında olmalı")
	dogrula(float(yatay["kutu_alti"]) >= gy.end.y, "yatayda kutu altı göstergenin altından başlamalı")
	# Yetenek modu kapalıyken düzen bugünkü gibi kalır (Bölüm ve Level değişmez).
	for ekran: Vector2 in [Vector2(1080, 2340), Vector2(2560, 1600)]:
		var eski: Dictionary = y.hud(ekran)
		dogrula(not eski.has("kademe"), "%s: yetenek modu kapalıyken kademe alanı olmamalı" % ekran)


# Yük geri bildirimi (2026-12-19): yük artınca nokta pop yapar; 4 yükte HAZIR görünümü (patlatmaya hazır).
func test_yuk_pop_ve_hazir() -> void:
	var d = _dugme()
	if d == null:
		return
	d.tur = "kalkan"
	d.durum_ayarla(d.Durum.KULLANIMDA, 1.0, 1)
	dogrula(d._yuk_pop_t < 0.0, "ilk ayarda pop olmamalı")
	d.durum_ayarla(d.Durum.KULLANIMDA, 1.0, 2)
	dogrula(d._yuk_pop_t >= 0.0, "yük artınca pop başlamalı")
	d.durum_ayarla(d.Durum.HAZIR, 1.0, 4)
	dogrula(d.yuk == 4 and d._hazir_t >= 0.0, "4 yükte HAZIR ve pop/dalga başlamalı")
	d.free()


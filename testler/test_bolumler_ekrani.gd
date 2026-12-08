extends TestTemel

# Bölümler ekranı (PLAN.md §20): saldırı dizisinin kartları ve odak sınırları.

const YOL := "res://arayuz/bolumler_ekrani.gd"


func test_kart_adlari() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	var beklenen: Array = Saldirilar.SIRA.duplicate()
	beklenen.append_array(["YAKINDA", "YAKINDA", "YAKINDA"])
	dogrula(b.kart_adlari() == beklenen, "kartlar sıra + 3 'Pek yakında' olmalı, %s" % [b.kart_adlari()])


func test_odak_sinirla() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	dogrula(b.odak_sinirla(-1, 10) == 0, "ilk kartın solu yok")
	dogrula(b.odak_sinirla(10, 10) == 9, "son kartın sağı yok")
	dogrula(b.odak_sinirla(4, 10) == 4, "aradaki odak aynen")


func test_lastikli_kayma() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("lastikli_kayma"):
		dogrula(false, "lastikli_kayma() yok")
		return
	dogrula(is_equal_approx(b.lastikli_kayma(2.4, 10), 2.4), "aralıktaki kayma aynen kalmalı")
	dogrula(is_equal_approx(b.lastikli_kayma(-1.0, 10), -0.35), "sol uçta taşan kısım 0,35 ile esnemeli")
	dogrula(is_equal_approx(b.lastikli_kayma(10.0, 10), 9.35), "sağ uçta taşan kısım 0,35 ile esnemeli")


func test_yavas_birakma_en_yakina() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("birakma_hedefi"):
		dogrula(false, "birakma_hedefi() yok")
		return
	dogrula(b.birakma_hedefi(1.4, 0.5, 10) == 1, "1,4 yavaş bırakış → 1")
	dogrula(b.birakma_hedefi(1.6, -0.5, 10) == 2, "1,6 yavaş bırakış → 2")
	dogrula(b.birakma_hedefi(0.0, 0.0, 10) == 0, "0,0 durarak bırakış → 0")


func test_fiske_kart_atlatir() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	if not b.has_method("birakma_hedefi"):
		dogrula(false, "birakma_hedefi() yok")
		return
	dogrula(b.birakma_hedefi(1.0, -1.3, 10) == 2, "sola fiske (-1,3) 1 kart atlatmalı → 2")
	dogrula(b.birakma_hedefi(1.0, -3.7, 10) == 4, "sola fiske (-3,7) 3 kart atlatmalı → 4")
	dogrula(b.birakma_hedefi(1.0, -20.0, 10) == 5, "sert fiske en çok 4 kart atlatmalı → 5")
	dogrula(b.birakma_hedefi(1.3, -1.3, 10) == 2, "yarı yoldan sola fiske: önce 1'e taban, +1 → 2")
	dogrula(b.birakma_hedefi(3.0, 2.5, 10) == 1, "sağa fiske (2,5) 2 kart geri gitmeli → 1")
	dogrula(b.birakma_hedefi(8.5, -9.0, 10) == 9, "uçta fiske son karta kırpılmalı → 9")


func _ekran_kur() -> Control:
	var sahne: PackedScene = load("res://arayuz/bolumler_ekrani.tscn")
	var e: Control = sahne.instantiate()
	e.sutun = e.get_node("Sutun")
	e._ready()
	return e


func _ekran_temizle(e: Control) -> void:
	e.free()


func test_butonlar_sag_altta_ve_menu_sabit() -> void:
	var e := _ekran_kur()
	for ekran in [Vector2(1080, 2400), Vector2(1280, 800)]:
		e.sayfa_acik = false
		e.yerlesimi_uygula(ekran)
		var menu_dizi_pos: Vector2 = e.ana_menu_butonu.position
		dogrula(menu_dizi_pos.x > ekran.x * 0.5 and menu_dizi_pos.y > ekran.y * 0.5,
			"%s ekranda Menü sağ altta olmalı: %s" % [ekran, menu_dizi_pos])
		e.sayfa_acik = true
		e.sayfa_adi = "FIRTINA"
		e.yerlesimi_uygula(ekran)
		var menu_r: Rect2 = e.ana_menu_butonu.get_rect()
		var geri_r: Rect2 = e.geri_butonu.get_rect()
		dogrula(menu_r.position.is_equal_approx(menu_dizi_pos),
			"%s ekranda Menü Dizi↔Sayfa geçişinde sabit kalmalı" % ekran)
		dogrula(geri_r.end.y < menu_r.position.y and is_equal_approx(geri_r.end.x, menu_r.end.x),
			"%s ekranda Geri, Menü'nün üstünde ve sağ hizalı olmalı: %s / %s" % [ekran, geri_r, menu_r])
		for k in 4:
			var k_r: Rect2 = e.kademe_butonu(k).get_rect()
			dogrula(not k_r.intersects(menu_r) and not k_r.intersects(geri_r),
				"%s ekranda %d. kademe sağ alt butonlarla çakışmamalı" % [ekran, k + 1])
	_ekran_temizle(e)


func test_guvenli_alan_sag_alt_butonu_iceride_tutar() -> void:
	var e := _ekran_kur()
	if not e.has_method("guvenli_alan_uygula"):
		dogrula(false, "BolumlerEkrani.guvenli_alan_uygula() yok")
		_ekran_temizle(e)
		return
	var ekran := Vector2(1080, 2400)
	e.yerlesimi_uygula(ekran)
	e.guvenli_alan_uygula(0.0, 60.0, 40.0, 80.0)
	var menu_r: Rect2 = e.ana_menu_butonu.get_rect()
	dogrula(menu_r.end.x <= ekran.x - 40.0 + 0.1, "Menü sağ güvenli alanın içinde olmalı: %s" % menu_r)
	dogrula(menu_r.end.y <= ekran.y - 80.0 + 0.1, "Menü alt güvenli alanın içinde olmalı: %s" % menu_r)
	var orta_menu: Vector2 = menu_r.get_center()
	dogrula(e._buton_icinde_mi(orta_menu), "Menü üzerindeki nokta buton içinde sayılmalı")
	dogrula(not e._buton_icinde_mi(Vector2(20.0, 20.0)), "sol üst köşe buton içinde sayılmamalı")
	_ekran_temizle(e)


func test_sayfa_ipucu_ve_kademeler_butonlarla_cakismaz() -> void:
	var e := _ekran_kur()
	var senaryolar: Array = [
		[Vector2(1024, 768), Vector4(0, 0, 0, 0)],
		[Vector2(800, 760), Vector4(0, 0, 0, 0)],
		[Vector2(760, 800), Vector4(0, 0, 0, 0)],
		[Vector2(1280, 800), Vector4(0, 0, 80, 40)],
		[Vector2(1080, 2400), Vector4(0, 60, 0, 80)],
	]
	for s_item in senaryolar:
		var ekran: Vector2 = s_item[0]
		var g: Vector4 = s_item[1]
		e.guvenli_alan_uygula(g.x, g.y, g.z, g.w)
		e.sayfa_acik = true
		e.sayfa_adi = "KUSATMA"
		e.yerlesimi_uygula(ekran)
		var menu_r: Rect2 = e.ana_menu_butonu.get_rect()
		var geri_r: Rect2 = e.geri_butonu.get_rect()
		for k in 4:
			var k_r: Rect2 = e.kademe_butonu(k).get_rect()
			dogrula(not k_r.intersects(menu_r) and not k_r.intersects(geri_r),
				"%s ekranda %d. kademe sağ alt butonlarla çakışmamalı: %s / %s" % [ekran, k + 1, k_r, geri_r])
		if e._ipucu.visible:
			var ipucu_r: Rect2 = e._ipucu.get_rect()
			dogrula(not ipucu_r.intersects(menu_r) and not ipucu_r.intersects(geri_r),
				"%s ekranda ipucu sağ alt butonlarla çakışmamalı: %s / %s" % [ekran, ipucu_r, geri_r])
	_ekran_temizle(e)

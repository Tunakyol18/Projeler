extends TestTemel

# SaldiriDuyurusu: dikey ekranda üst boşlukta ışımalı başlık + neon çizgiler, yatayda sol kayan yazı.

const YOL := "res://arayuz/saldiri_duyurusu.gd"


func test_dikey_ve_yatay_mod_secimi() -> void:
	var d = ornek_olustur(YOL)
	if d == null:
		return
	var dikey := Vector2(1080, 2400)
	d.yerlesimi_uygula(dikey, Yerlesim.hud(dikey))
	dogrula(d.ustte_mod == true, "dikey telefonda ustte_mod true olmalı")
	var yatay := Vector2(1280, 800)
	d.yerlesimi_uygula(yatay, Yerlesim.hud(yatay))
	dogrula(d.ustte_mod == false, "yatay ekranda ustte_mod false olmalı")
	d.free()


func test_goster_ve_gizle() -> void:
	var d = ornek_olustur(YOL)
	if d == null:
		return
	var dikey := Vector2(1080, 2400)
	d.yerlesimi_uygula(dikey, Yerlesim.hud(dikey))
	d.goster("Fırtına")
	dogrula(d.visible and d.etiket.visible, "goster sonrası görünür olmalı")
	dogrula(d.etiket.text == "Fırtına", "etiket metni 'Fırtına' olmalı")
	d.gizle()
	dogrula(not d.visible and not d.etiket.visible, "gizle sonrası gizlenmeli")
	d.free()


func test_ust_uste_goster_metni_gunceller() -> void:
	var d = ornek_olustur(YOL)
	if d == null:
		return
	var yatay := Vector2(1280, 800)
	d.yerlesimi_uygula(yatay, Yerlesim.hud(yatay))
	d.goster("Bir")
	d.goster("İki")
	dogrula(d.visible and d.etiket.text == "İki", "arka arkaya çağrıda ikinci metin görünmeli")
	d.free()


func test_mod_degisince_aktif_duyuru_temizlenir() -> void:
	var d = ornek_olustur(YOL)
	if d == null:
		return
	var yatay := Vector2(1280, 800)
	d.yerlesimi_uygula(yatay, Yerlesim.hud(yatay))
	d.goster("Fırtına")
	dogrula(d.visible and not d.ustte_mod, "yatayda duyuru görünür olmalı")
	var dikey := Vector2(1080, 2400)
	d.yerlesimi_uygula(dikey, Yerlesim.hud(dikey))
	dogrula(d.ustte_mod and not d.visible and not d.etiket.visible,
		"mod değişince aktif duyuru temizlenmeli (eski tween yeni düzene taşmamalı)")
	d.free()

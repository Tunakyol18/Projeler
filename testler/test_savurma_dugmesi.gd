extends TestTemel

# Kalkan savurması yetenek düğmesi (2026-12-13): dolum halkası, hazır olma, dokunma alanı, çizim.


func test_hazir_dolum_ve_kullanilabilirlik() -> void:
	var d := SavurmaDugmesi.new()
	d._ready()
	dogrula(not d.visible, "düğme başta gizli olmalı")
	d.durum_ayarla(1.0, true)
	dogrula(d.hazir(), "dolu ve kullanılabilir düğme hazır olmalı")
	d.durum_ayarla(0.99, true)
	dogrula(not d.hazir(), "dolmamış düğme hazır olmamalı")
	d.durum_ayarla(1.0, false)
	dogrula(not d.hazir(), "Kıskaç'ta (kullanılamaz) hazır olmamalı")
	d.durum_ayarla(5.0, true)
	dogrula(is_equal_approx(d.dolum_orani, 1.0), "dolum 1'e kırpılmalı")
	d.free()


func test_dokunma_alani() -> void:
	var d := SavurmaDugmesi.new()
	d._ready()
	d.yerlestir(Vector2(60.0, 700.0), 40.0)
	d.visible = true
	dogrula(d.icinde_mi(Vector2(60.0, 700.0)), "merkez düğmenin içinde olmalı")
	dogrula(d.icinde_mi(Vector2(95.0, 700.0)), "kenar düğmenin içinde olmalı")
	dogrula(not d.icinde_mi(Vector2(200.0, 700.0)), "uzak nokta düğme dışında olmalı")
	d.visible = false
	dogrula(not d.icinde_mi(Vector2(60.0, 700.0)), "gizli düğme dokunuş almamalı")
	d.free()


func test_cizim_hata_vermez() -> void:
	var dongu := Engine.get_main_loop()
	if not dongu is SceneTree:
		return
	var d := SavurmaDugmesi.new()
	d.size = Vector2(400, 400)
	dongu.root.add_child(d)
	d.visible = true
	d.yerlestir(Vector2(100.0, 300.0), 40.0)
	for oran: float in [0.0, 0.4, 1.0]:
		d.durum_ayarla(oran, oran > 0.5)
		d.titre()
		d._process(0.1)
		d.notification(CanvasItem.NOTIFICATION_DRAW)
	d.queue_free()

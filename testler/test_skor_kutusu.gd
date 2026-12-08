extends TestTemel

# SkorKutusu (PLAN.md §19.5): gösterilen rekor ve "rekor geçildi" anı.

const YOL := "res://arayuz/skor_kutusu.gd"


func test_gosterilen_rekor() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var k = load(YOL)
	dogrula(k.gosterilen_rekor(5, 10) == 10, "skor rekordan küçükken rekor gösterilmeli")
	dogrula(k.gosterilen_rekor(12, 10) == 12, "skor rekoru geçince skor gösterilmeli")
	dogrula(k.gosterilen_rekor(0, 0) == 0, "ikisi de 0 iken 0")


func test_rekor_gecildi_bir_kez() -> void:
	var k = ornek_olustur(YOL)
	if k == null:
		return
	dogrula(k.skor_goster(3, 5) == false, "rekor geçilmeden false")
	dogrula(k.skor_goster(6, 5) == true, "rekor ilk geçildiğinde true")
	dogrula(k.skor_goster(7, 5) == false, "rekor ikinci kez geçilmiş sayılmamalı")
	k.sifirla()
	dogrula(k.skor_goster(6, 5) == true, "sıfırlanınca rekor yeniden geçilebilmeli")
	k.free()


func test_rekor_sifirken_gecilmis_sayilmaz() -> void:
	var k = ornek_olustur(YOL)
	if k == null:
		return
	dogrula(k.skor_goster(0, 0) == false, "skor 0, rekor 0: geçilmiş sayılmamalı")
	dogrula(k.skor_goster(1, 0) == true, "ilk blokta rekor 0'ı geçmeli")
	k.free()


# Kullanıcı (2026-12-07): rekor solda, skor sağda.
func test_rekor_solda_skor_sagda() -> void:
	var k = ornek_olustur(YOL)
	if k == null:
		return
	k.size = Vector2(200, 68)
	k._yerlestir()
	dogrula(k.rekor_etiketi.position.x < k.skor_etiketi.position.x, "rekor solda, skor sağda olmalı")
	k.free()


# Bölümde kutuda bölüm adı yok, rekor ve skor yerinde "–" (PLAN.md §20).
func test_bolumde_tire() -> void:
	var k = ornek_olustur(YOL)
	if k == null:
		return
	k.bolumde_goster()
	dogrula(k.bolumde and k.rekor_etiketi.text == "–" and k.skor_etiketi.text == "–", "bölümde iki \"–\"")
	dogrula(k.rekor_etiketi.visible and k.skor_etiketi.visible, "iki etiket de görünür")
	k.skor_goster(3, 5)
	dogrula(not k.bolumde and k.rekor_etiketi.text == "5" and k.skor_etiketi.text == "3", "ana oyunda sayılar geri gelmeli")
	k.free()


func test_hiz_oku_gizli_ve_islemsiz() -> void:
	var k = ornek_olustur(YOL)
	if k == null:
		return
	k.size = Vector2(240, 72)
	k._yerlestir()
	dogrula(not k.hiz_oku.visible, "hız oku ekrandan gizli olmalı")
	dogrula(not k.hiz_oku.is_processing(), "gizli hız oku _process çalıştırmamalı")
	dogrula(k.skor_etiketi.size.y >= k.size.y * 0.7, "skor yazısı kutunun yüksekliğini doldurmalı")
	dogrula(k.rekor_etiketi.size.y >= k.size.y * 0.7, "rekor yazısı kutunun yüksekliğini doldurmalı")
	k.free()

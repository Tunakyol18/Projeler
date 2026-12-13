extends TestTemel

# Seri göstergesi (PLAN.md §47): basamak, kıl payı, sıfırlama ve temizleme durumları.

const BETIK := "res://arayuz/seri_gostergesi.gd"


func _gosterge() -> Control:
	var g = ornek_olustur(BETIK)
	if g != null:
		g.size = Vector2(260, 120)
	return g


func test_basamak_ve_sifirlama() -> void:
	var g = _gosterge()
	if g == null:
		return
	dogrula(g.deger == 0 and not g.animasyon_var(), "başta gizli ve sessiz olmalı")
	g.basamak_goster(10)
	dogrula(g.deger == 10 and g.animasyon_var(), "basamak düşüşü başlamalı")
	g._process(0.23)
	dogrula(not g._parcaciklar.is_empty() or g._carpma >= 0.0, "çarpınca nabız/kıvılcım olmalı")
	g.sifirla(true)
	dogrula(g.deger == 0, "sıfırlanınca değer 0 olmalı")
	dogrula(g._harfler.size() == (g.tr("SERI_SAYAC") % 10).length() + g.tr("SERI").length(), "her harf dökülmeli, %d" % g._harfler.size())
	for i in 20:
		g._process(0.1)
	dogrula(not g.animasyon_var(), "sıfırlandıktan sonra animasyonlar bitmeli")
	g.free()


func test_gorunmezken_sifirlama_animasyonsuz() -> void:
	var g = _gosterge()
	if g == null:
		return
	g.sifirla(true)
	dogrula(g._harfler.is_empty(), "gösterilen sayı yokken harf dökülmemeli")
	g.free()


func test_kil_payi_ve_temizle() -> void:
	var g = _gosterge()
	if g == null:
		return
	g.kil_payi()
	dogrula(g.animasyon_var(), "kıl payı düşüşü başlamalı")
	g._process(0.25)
	dogrula(g._kil_t >= 0.0, "düşüş bitince kıl payı yazısı durmalı")
	g.temizle()
	dogrula(not g.animasyon_var() and g.deger == 0, "temizle her şeyi kapatmalı")
	g.free()


func test_ilerleme_goster_ve_katman_esigi() -> void:
	var g = _gosterge()
	if g == null:
		return
	if not g.has_method("ilerleme_goster"):
		dogrula(false, "SeriGostergesi.ilerleme_goster() yok")
		g.free()
		return
	g.ilerleme_goster(4)
	dogrula(g._ilerleme_sayi == 4 and g.deger == 0, "ilk 10'dan önce ilerleme 4 olmalı")
	g.basamak_goster(10, true)
	dogrula(is_equal_approx(g._sok_carpan, 2.0), "katman eşiğinde şok halkası 2x olmalı")
	g._process(0.25)
	g.sifirla(true)
	dogrula(g._ilerleme_sayi == 0, "sıfırlanınca ilerleme 0 olmalı")
	dogrula(g._sifirla_flas > 0.5, "sıfırlanınca uyarı parlaması başlamalı")
	for i in 15:
		g._process(0.1)
	dogrula(g._sifirla_flas == 0.0, "uyarı parlaması sönmeli")
	g.free()

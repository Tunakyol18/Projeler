extends TestTemel

# Seri göstergesi (PLAN.md §47, yenileme 2026-12-14): ilk 10'da tek başına "SERİ!" → 10,
# her blokta parlama, 50'de bir 8 kademeli renk ve parlama, hafif eğimli düşüş, kıl payı, sıfırlama.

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
	dogrula(g.deger == 10 and g.animasyon_var(), "ilk basamakta animasyon başlamalı")
	dogrula(g._seri_giris >= 0.0, "ilk 10'da önce tek başına SERİ! girişi başlamalı")
	g._process(0.55)
	dogrula(g._seri_giris < 0.0 and g._sayi_dusus >= 0.0, "giriş bitince 10 düşüşü başlamalı")
	g._process(0.25)
	dogrula(not g._parcaciklar.is_empty() or g._carpma >= 0.0, "çarpınca nabız/kıvılcım olmalı")
	g.sifirla(true)
	dogrula(g.deger == 0, "sıfırlanınca değer 0 olmalı")
	dogrula(g._harfler.size() == (g.tr("SERI_SAYAC") % 10).length(), "sürekli SERİ başlığı olmadan sadece sayının harfleri dökülmeli, %d" % g._harfler.size())
	for i in 20:
		g._process(0.1)
	dogrula(not g.animasyon_var(), "sıfırlandıktan sonra animasyonlar bitmeli")
	g.free()


func test_giris_sirasinda_hizli_basamak_ve_sifirlama() -> void:
	var g = _gosterge()
	if g == null:
		return
	g.basamak_goster(10)
	g.basamak_goster(20)
	dogrula(g._seri_giris >= 0.0 and g.deger == 20, "giriş sürerken gelen 20 bekletilmeli")
	g._process(0.55)
	dogrula(g._sayi_dusus >= 0.0 and g.deger == 20, "giriş bitince en güncel basamak (20) düşmeli")
	g.temizle()
	g.basamak_goster(10)
	g.sifirla(true)
	dogrula(g._seri_giris < 0.0 and g.deger == 0, "giriş sırasında sıfırlanınca giriş iptal olmalı")
	g._process(0.6)
	dogrula(g.deger == 0 and g._sayi_dusus < 0.0, "iptal edilen girişten sonra hayalet 10 düşmemeli")
	g.free()


func test_her_blokta_parlama() -> void:
	var g = _gosterge()
	if g == null:
		return
	g.basamak_goster(10)
	g._process(0.55)
	g._process(0.25)
	g.ilerleme_goster(11)
	dogrula(g._blok_parlama > 0.5, "seri aktifken her yeni blokta sayı parlamalı")
	g._process(0.5)
	dogrula(is_equal_approx(g._blok_parlama, 0.0), "blok parlaması kısa sürede sönmeli")
	g.free()


func test_sekiz_kademe_ve_elli_renk_gecisi() -> void:
	var g = _gosterge()
	if g == null:
		return
	var beklenen := {10: 1, 40: 1, 50: 2, 90: 2, 100: 3, 150: 4, 200: 5, 250: 6, 300: 7, 350: 8, 500: 8}
	for sayi: int in beklenen:
		g.deger = sayi
		dogrula(g.seri_kademesi() == beklenen[sayi], "%d için kademe %d olmalı, %d geldi" % [sayi, beklenen[sayi], g.seri_kademesi()])
	g.deger = 10
	var p1: float = g.parlama_carpani()
	g.deger = 350
	var p8: float = g.parlama_carpani()
	dogrula(p8 > p1 * 1.8, "350+ parlaması (%.2f) 10'dan (%.2f) belirgin yüksek olmalı" % [p8, p1])
	for sira in 4:
		dogrula(absf(g.inis_acisi(sira)) <= deg_to_rad(10.0) + 1e-4, "iniş açısı hafif (±10° içi) olmalı")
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
	g.ilerleme_goster(4)
	dogrula(g._ilerleme_sayi == 4 and g.deger == 0, "ilk 10'dan önce ilerleme 4 olmalı")
	g.basamak_goster(10, true)
	dogrula(is_equal_approx(g._sok_carpan, 2.0), "katman eşiğinde şok halkası 2x olmalı")
	g._process(0.55)
	g._process(0.25)
	g.sifirla(true)
	dogrula(g._ilerleme_sayi == 0, "sıfırlanınca ilerleme 0 olmalı")
	dogrula(g._sifirla_flas > 0.5, "sıfırlanınca uyarı parlaması başlamalı")
	for i in 15:
		g._process(0.1)
	dogrula(g._sifirla_flas == 0.0, "uyarı parlaması sönmeli")
	g.free()

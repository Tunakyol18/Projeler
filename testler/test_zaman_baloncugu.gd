extends TestTemel

# Zaman Baloncuğu (ulti) saf mantığı: yavaşlatma eğrisi, kopya kalkanlar, temizleme kuralı (spec §6.4).

const BETIK := "res://scriptler/zaman_baloncugu.gd"
const ADIM := 1.0 / 60.0
const EN_HIZLI_SURE := 0.65  # Saldırı tablolarındaki en küçük ok süre çarpanı (Ping-Pong).


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_yavaslatma_disarida_1() -> void:
	var Z = _betik()
	if Z == null:
		return
	dogrula(is_equal_approx(Z.yavaslatma(120.0, 100.0), 1.0), "baloncuk dışında çarpan 1 olmalı")
	dogrula(is_equal_approx(Z.yavaslatma(100.0, 100.0), 1.0), "tam kenarda çarpan 1 olmalı")


func test_yavaslatma_icerde_yavas() -> void:
	var Z = _betik()
	if Z == null:
		return
	dogrula(is_equal_approx(Z.yavaslatma(50.0, 100.0), Z.ULTI_YAVAS), "baloncuğun içinde çarpan ULTI_YAVAS olmalı")
	dogrula(is_equal_approx(Z.yavaslatma(0.0, 100.0), Z.ULTI_YAVAS), "merkezde çarpan ULTI_YAVAS olmalı")


func test_yavaslatma_bantta_arada() -> void:
	var Z = _betik()
	if Z == null:
		return
	var orta: float = Z.yavaslatma(87.5, 100.0)
	dogrula(orta > Z.ULTI_YAVAS and orta < 1.0, "geçiş bandında çarpan ULTI_YAVAS ile 1 arasında olmalı, %.3f" % orta)
	var onceki: float = Z.yavaslatma(0.0, 100.0)
	for i in range(1, 131):
		var simdi: float = Z.yavaslatma(float(i), 100.0)
		dogrula(simdi >= onceki, "çarpan mesafeyle azalmamalı (%d)" % i)
		onceki = simdi


func test_kopya_araligi() -> void:
	var b = ornek_olustur(BETIK)
	if b == null:
		return
	dogrula(b.kopya_gonder(Yon.YUKARI) == true, "ilk kopya gitmeli")
	dogrula(b.kopya_gonder(Yon.SAG) == false, "aralık dolmadan ikinci kopya gitmemeli")
	b.ilerle(0.16)
	dogrula(b.kopya_gonder(Yon.SAG) == true, "aralık dolunca kopya yine gitmeli")


func test_kopya_omru() -> void:
	var b = ornek_olustur(BETIK)
	if b == null:
		return
	b.kopya_gonder(Yon.YUKARI)
	dogrula(b.kopyalar.size() == 1, "gönderilen kopya listede olmalı")
	b.ilerle(b.KOPYA_SURE + 0.01)
	dogrula(b.kopyalar.is_empty(), "KOPYA_SURE dolunca kopya silinmeli")


func test_kopya_yaricapi_ve_saydamligi() -> void:
	var Z = _betik()
	if Z == null:
		return
	dogrula(is_equal_approx(Z.kopya_yaricapi(0.0, 50.0), 50.0), "kopya kalkan yarıçapından başlamalı")
	dogrula(is_equal_approx(Z.kopya_yaricapi(Z.KOPYA_SURE, 50.0), Z.KOPYA_MENZIL * 50.0), "kopya menzile varmalı")
	var yarim: float = Z.kopya_yaricapi(Z.KOPYA_SURE * 0.5, 50.0)
	dogrula(yarim > lerpf(50.0, Z.KOPYA_MENZIL * 50.0, 0.5), "kopya ease-out ile açılmalı (yarı sürede yolun yarısından ileride)")
	dogrula(is_equal_approx(Z.kopya_saydamligi(0.0), 1.0), "kopya tam görünür başlamalı")
	dogrula(is_equal_approx(Z.kopya_saydamligi(Z.KOPYA_SURE), 0.0), "kopya sonunda saydam olmalı")


func test_temizler_ceyrek() -> void:
	var Z = _betik()
	if Z == null:
		return
	var merkez := Vector2.ZERO
	dogrula(Z.temizler_mi(Vector2(0, -50), merkez, Yon.YUKARI, 60.0), "yukarı çeyreğindeki yakın ok temizlenmeli")
	dogrula(not Z.temizler_mi(Vector2(50, 0), merkez, Yon.YUKARI, 60.0), "sağ çeyreğindeki ok temizlenmemeli")
	dogrula(not Z.temizler_mi(Vector2(0, -70), merkez, Yon.YUKARI, 60.0), "kopya yarıçapının dışındaki ok temizlenmemeli")


func test_sifirla() -> void:
	var b = ornek_olustur(BETIK)
	if b == null:
		return
	b.kopya_gonder(Yon.YUKARI)
	b.sifirla()
	dogrula(b.kopyalar.is_empty(), "sıfırlayınca kopya kalmamalı")
	dogrula(b.kopya_gonder(Yon.SAG), "sıfırlayınca bekleme de sıfırlanmalı")


# Review Focus 2 / spec §6.4 "Hissedilen yavaşlık": en hızlı kademede baloncuk kenarına takılan ok,
# 5 sn'lik ulti boyunca çekirdeğe (kalkan yarıçapına) varmamalı ama hareketi sezilmeli. Okun gerçek
# ilerleme formülü (Ok.ilerle / Ok.mesafe) oyundaki sırayla kullanılır: mesafe ilerlemeden önce.
func test_hicbir_ok_ulti_bitmeden_varmaz() -> void:
	var Z = _betik()
	if Z == null:
		return
	if not ResourceLoader.exists("res://scriptler/ok.gd"):
		dogrula(false, "ok betiği bulunamadı")
		return
	var eski_asiri: float = Zorluk.asiri
	Zorluk.asiri = 0.0
	for boyut in [Vector2(1280, 800), Vector2(1080, 2340)]:
		var arena := Arena.new(boyut)
		var balon_r: float = Z.balon_yaricapi(arena.kalkan_yaricapi)
		# En hızlı ok: en yüksek kademede Ping-Pong'un sure 0,65 adımı (saldırı tablolarındaki en küçük sure).
		for varis in [Zorluk.varis_suresi(500.0) * EN_HIZLI_SURE, Zorluk.varis_suresi(500.0), Zorluk.varis_suresi(0.0)]:
			var ok = load("res://scriptler/ok.gd").new()
			ok.varis_suresi = varis
			ok.oran = balon_r / arena.dogma_yaricapi
			var gecen := 0.0
			while gecen < Yetenekler.ULTI_SURE - ADIM * 0.5:
				var m: float = ok.mesafe(arena)
				ok.ilerle(ADIM * Z.yavaslatma(m, balon_r))
				gecen += ADIM
			var son: float = ok.mesafe(arena)
			var yol_yuzde: float = (balon_r - son) / balon_r * 100.0
			print("         [olcum] varis %.2f sn, ekran %s: 5 sn'de baloncuk yarıçapının %%%.1f'i, son hız %.2f px/sn (kısa kenar %d)" % [
				varis, boyut, yol_yuzde,
				arena.dogma_yaricapi / varis * Z.yavaslatma(son, balon_r), int(arena.kisa_kenar)])
			dogrula(son > arena.kalkan_yaricapi, "varış %.2f: ok 5 sn'de kalkan yarıçapına varmamalı (%.1f <= %.1f)" % [varis, son, arena.kalkan_yaricapi])
			dogrula(yol_yuzde > 10.0, "varış %.2f: ok baloncuk yarıçapının %%10'undan fazla ilerlemeli (%%%.1f)" % [varis, yol_yuzde])
			dogrula(yol_yuzde < 45.0, "varış %.2f: ok baloncuk yarıçapının %%45'inden az ilerlemeli, durmuş kadar yavaş (%%%.1f)" % [varis, yol_yuzde])
			ok.free()
	Zorluk.asiri = eski_asiri

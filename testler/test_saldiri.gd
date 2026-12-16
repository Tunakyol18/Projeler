extends TestTemel

const SALDIRI := "res://scriptler/saldiri.gd"
const SALDIRILAR := "res://scriptler/saldirilar.gd"


func _betik(yol: String) -> Script:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol)


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	return rng


func _tanim(ad: String) -> Dictionary:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return {}
	for tanim in liste.LISTE:
		if tanim["ad"] == ad:
			return tanim
	dogrula(false, "Saldırı tanımı yok: " + ad)
	return {}


func _yonler(ad: String, a: int, saat_yonu: bool) -> Array:
	var s = _betik(SALDIRI)
	var tanim := _tanim(ad)
	if s == null or tanim.is_empty():
		return []
	return s.ac(tanim, a, saat_yonu, _rng()).map(func(adim): return adim["yon"])


# Kıskaç (kullanıcı, 2026-12-06): yalnızca ayna kalkanı hakkı varken gelir; yalnızca karşılıklı,
# aynı anda varan ok çiftlerinden (ısırık) oluşur; ayna kalkanı bitince biter.
func test_kiskac_isiriklari() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KISKAC")
	if s == null or tanim.is_empty():
		return
	dogrula(tanim.get("isirik", false), "Kıskaç ısırıklı saldırı olmalı")
	dogrula(tanim.get("ayna_sart", false), "Kıskaç ayna kalkanı hakkı şartlı olmalı")
	dogrula(not tanim.get("cifte_kalkan", false), "Kıskaç'ta kademe hakkı yerine her tekrarda hak verilir")
	var adimlar: Array = s.ac(tanim, Yon.SAG, true, _rng())
	dogrula(adimlar.size() >= 6, "ayna kalkanı 6 bloğa kadar dayanır; Kıskaç en az 6 ısırık sunmalı, %d" % adimlar.size())
	for adim in adimlar:
		dogrula(adim.get("isirik", false), "her adım ısırık olmalı")
		dogrula(adim.get("karsi", -1) == (adim["yon"] + 2) % 4, "ısırığın eşi karşıdan gelmeli")


# Ayna şartlı saldırı (Kıskaç) yalnızca ayna kalkanı hakkı varken havuzdadır.
func test_kiskac_yalniz_ayna_hakkiyla() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	for t in [75.0, 125.0, 200.0]:
		var haksiz: Array = s.havuz(t).map(func(tanim): return tanim["ad"])
		var hakli: Array = s.havuz(t, true).map(func(tanim): return tanim["ad"])
		dogrula(not haksiz.has("KISKAC"), "%.0f. sn: hak yokken Kıskaç havuzda olmamalı" % t)
		dogrula(hakli.has("KISKAC"), "%.0f. sn: hak varken Kıskaç havuzda olmalı" % t)
	var rng := _rng()
	var gelen := 0
	for i in 400:
		dogrula(s.sec(200.0, "", rng)["ad"] != "KISKAC", "hak yokken Kıskaç seçilmemeli")
		if s.sec(200.0, "", rng, true)["ad"] == "KISKAC":
			gelen += 1
	dogrula(gelen > 20, "hak varken Kıskaç kendi şansıyla gelmeli (%d/400)" % gelen)


# Diğer saldırılar ısırıklı değil.
func test_isirik_yalniz_kiskacta() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	for tanim in Saldirilar.LISTE:
		if tanim["ad"] == "KISKAC":
			continue
		for adim in s.ac(tanim, Yon.YUKARI, true, _rng()):
			dogrula(not adim.get("isirik", false), "%s ısırıklı olmamalı" % tanim["ad"])


func _yol_betigi() -> Script:
	return load("res://scriptler/ok_yolu.gd") if ResourceLoader.exists("res://scriptler/ok_yolu.gd") else null


func test_yagmur_acili() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("YAGMUR")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	var adimlar: Array = s.ac(tanim, Yon.SOL, true, _rng())
	dogrula(adimlar.size() == 9, "Yağmur 9 ok olmalı, %d geldi" % adimlar.size())
	var sapmalar := {}
	for adim in adimlar:
		dogrula(adim["yon"] == Yon.SOL, "Yağmur okları hep soldan vurmalı")
		dogrula(adim.get("yol", -1) == y.ACILI, "Yağmur okları açılı yoldan gelmeli")
		dogrula(absf(adim.get("sapma", 99.0)) <= y.ACILI_AZAMI + 0.0001, "Yağmur sapması ±30° içinde olmalı, %s" % adim.get("sapma"))
		sapmalar[snappedf(adim.get("sapma", 0.0), 0.001)] = true
	dogrula(sapmalar.size() >= 2, "Yağmur okları farklı açılardan gelmeli")


func test_girdap_sarmal() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("GIRDAP")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	var saat: Array = s.ac(tanim, Yon.YUKARI, true, _rng())
	var yonler := saat.map(func(adim): return adim["yon"])
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL, Yon.YUKARI, Yon.SAG]
	dogrula(yonler == beklenen, "Girdap (üst, saat yönü) %s olmalı, %s geldi" % [beklenen, yonler])
	for adim in saat:
		dogrula(adim.get("yol", -1) == y.SARMAL, "Girdap okları sarmal olmalı")
		dogrula(is_equal_approx(adim.get("sure", -1.0), 1.5), "Girdap okları 1,5 kat yavaş olmalı, %s geldi" % adim.get("sure"))
		dogrula(is_equal_approx(adim.get("sapma", 0.0), -PI), "saat yönünde sapma -PI olmalı")
	for adim in s.ac(tanim, Yon.YUKARI, false, _rng()):
		dogrula(is_equal_approx(adim.get("sapma", 0.0), PI), "saat yönü tersinde sapma PI olmalı")


# Kullanıcı kararı (2026-12-06): Çifte Girdap sevilmedi, oyundan çıkarıldı. Eski Aldatmaca da
# çıkarıldı; yerine yavaş ok + sollayan hızlı oklar olan yeni Aldatmaca geldi.
func test_cikarilan_saldirilar_yok() -> void:
	var adlar := Saldirilar.LISTE.map(func(tanim): return tanim["ad"])
	dogrula(not adlar.has("CIFTE_GIRDAP"), "Çifte Girdap listede olmamalı")


# Yeni Aldatmaca (tablet sonrası, 2026-12-06): iki tur. Her turda çok yavaş bir ok (sarı onda),
# o yolun dörtte birindeyken normal hızda 3 ok; ikinci yavaş ok, ilki kalbe vardığında yolun
# dörtte birinde olacak anda çıkar.
func test_aldatmaca_iki_tur() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("ALDATMACA")
	if s == null or tanim.is_empty():
		return
	var adimlar: Array = s.ac(tanim, Yon.SAG, true, _rng())
	dogrula(adimlar.size() == 8, "Aldatmaca 2 x (1 yavaş + 3 hızlı) = 8 ok olmalı, %d geldi" % adimlar.size())
	if adimlar.size() != 8:
		return
	for i in 8:
		var adim: Dictionary = adimlar[i]
		var yavas := i == 0 or i == 4
		dogrula(adim.get("aldatmaca", false), "Aldatmaca'nın her oku aldatmaca grubunda olmalı")
		dogrula(adim.get("yalanci", false) == yavas, "yalnızca yavaş oklar (0 ve 4) yalancı olmalı (adım %d)" % i)
		if yavas:
			dogrula(adim["sure"] >= 3.0, "yavaş ok en az 3 kat yavaş olmalı, %s geldi" % adim["sure"])
		else:
			dogrula(is_equal_approx(adim["sure"], 1.0), "hızlı oklar normal hızda olmalı, %s geldi" % adim["sure"])
	dogrula(adimlar[1].get("capa") == [0, 0.25], "ilk hızlı ok 1. yavaş ok yolun 1/4'ündeyken çıkmalı, %s" % [adimlar[1].get("capa")])
	dogrula(adimlar[4].get("capa") == [0, 0.75], "2. yavaş ok, 1. yavaş ok yolun 3/4'ündeyken çıkmalı, %s" % [adimlar[4].get("capa")])
	dogrula(adimlar[5].get("capa") == [4, 0.25], "2. turun hızlıları 2. yavaş ok yolun 1/4'ündeyken çıkmalı, %s" % [adimlar[5].get("capa")])
	dogrula(adimlar[2].get("capa") == null, "çapası yazılmamış adımda capa null olmalı")


# Sarı yalnızca Aldatmaca'da yalan söyler.
func test_yalanci_yalniz_aldatmacada() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	for tanim in Saldirilar.LISTE:
		if tanim["ad"] == "ALDATMACA":
			continue
		for adim in s.ac(tanim, Yon.YUKARI, true, _rng()):
			dogrula(not adim.get("yalanci", false), "%s'ta yalancı ok olmamalı" % tanim["ad"])
			dogrula(not adim.get("aldatmaca", false), "%s okları aldatmaca grubunda olmamalı" % tanim["ad"])


func test_sahte_isik_yok() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	for tanim in Saldirilar.LISTE:
		dogrula(not tanim.has("isik"), "%s tanımında ışık alanı kalmamalı" % tanim["ad"])
		for adim in s.ac(tanim, Yon.SAG, true, _rng()):
			dogrula(not adim.has("sahte"), "%s adımında sahte ışık alanı kalmamalı" % tanim["ad"])


func test_pingpong_eksen_ve_adet() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("PINGPONG")
	if s == null or tanim.is_empty():
		return
	var iki_taraf_goruldu := false
	var adetler := {}
	for tohum in 50:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		var adimlar: Array = s.ac(tanim, Yon.SAG, true, rng)
		adetler[adimlar.size()] = true
		dogrula(adimlar.size() >= 3 and adimlar.size() <= 5, "Ping-Pong 3–5 ok olmalı, %d geldi" % adimlar.size())
		var yonler := {}
		for adim in adimlar:
			dogrula(adim["yon"] == Yon.SAG or adim["yon"] == Yon.SOL, "Ping-Pong yalnızca seçilen eksenden gelmeli, %s geldi" % adim["yon"])
			yonler[adim["yon"]] = true
		if yonler.size() == 2:
			iki_taraf_goruldu = true
	dogrula(iki_taraf_goruldu, "Ping-Pong eksenin iki tarafını da kullanmalı")
	dogrula(adetler.size() >= 3, "Ping-Pong ok sayısı değişmeli, %s" % [adetler.keys()])


# Duyurudan sonra sıra bilindiği için Ping-Pong hızlı gelir: oklar ~1,5 kat hızlı (süre 0,65),
# bekleme çarpanı 0,45'ten 0,25'e iner.
func test_pingpong_duyurudan_sonra_hizli() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("PINGPONG")
	if s == null or tanim.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	var adimlar: Array = []
	for tohum in 50:  # 5 adımlı bir açılım bul.
		rng.seed = tohum
		adimlar = s.ac(tanim, Yon.SAG, true, rng)
		if adimlar.size() == 5:
			break
	dogrula(adimlar.size() == 5, "5 adımlı Ping-Pong açılımı bulunamadı")
	if adimlar.size() != 5:
		return
	for adim in adimlar:
		dogrula(is_equal_approx(adim["sure"], 0.65), "Ping-Pong okları ~1,5 kat hızlı (süre 0,65) olmalı, %s geldi" % adim["sure"])
	dogrula(is_equal_approx(adimlar[0]["carpan"], 0.45), "Ping-Pong ilk bekleme çarpanı 0,45 olmalı, %s geldi" % adimlar[0]["carpan"])
	dogrula(is_equal_approx(adimlar[4]["carpan"], 0.25), "Ping-Pong son bekleme çarpanı 0,25 olmalı, %s geldi" % adimlar[4]["carpan"])
	for i in range(1, 5):
		dogrula(adimlar[i]["carpan"] <= adimlar[i - 1]["carpan"] + 0.0001, "Ping-Pong giderek hızlanmalı")


func test_duz_varsayilan() -> void:
	var s = _betik(SALDIRI)
	var y = _yol_betigi()
	var tanim := _tanim("KUSATMA")
	if s == null or tanim.is_empty():
		return
	if y == null:
		dogrula(false, "OkYolu yok")
		return
	# Yol yazılmamış saldırıda her ok aynı kenardan, 0 ile ±10° arası rastgele açıyla gelir
	# (kullanıcı, 2026-12-06: oran sınırı yok, hepsi açılı).
	dogrula(is_equal_approx(y.ACILI_HAFIF, deg_to_rad(10.0)), "hafif açı sınırı 10° olmalı")
	var sapmalar := []
	for tohum in 60:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		for adim in s.ac(tanim, Yon.YUKARI, true, rng):
			dogrula(adim.get("yol", -1) == y.ACILI, "yol yazılmamış saldırıda her ok açılı olmalı")
			var sapma: float = adim.get("sapma", 99.0)
			dogrula(absf(sapma) <= y.ACILI_HAFIF + 0.0001, "açı ±10° içinde olmalı, %s" % sapma)
			sapmalar.append(sapma)
	var kucuk := sapmalar.filter(func(a): return absf(a) < deg_to_rad(2.0)).size()
	var eksi := sapmalar.filter(func(a): return a < 0.0).size()
	dogrula(kucuk > 0, "0°'ye yakın açılar da gelmeli (alt sınır yok)")
	dogrula(eksi > sapmalar.size() * 0.3 and eksi < sapmalar.size() * 0.7, "iki yana da eğik gelmeli")


# Kullanıcı (2026-12-06): Fırtına karışık taraflardan Yağmur'umsu sağanaklar: her sağanakta 2, 3
# ya da 4 ok aynı taraftan hızlı hızlı gelir; taraf her sağanakta değişir; biraz uzun saldırı.
func test_firtina_saganaklari() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("FIRTINA")
	if s == null or tanim.is_empty():
		return
	var gorulen_boyutlar := {}
	for tohum in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		var adimlar: Array = s.ac(tanim, Yon.YUKARI, true, rng)
		var saganaklar := []  # Her biri: aynı yönden ardışık adımlar
		for adim in adimlar:
			dogrula(adim["yon"] in Yon.HEPSI, "geçersiz yön: %s" % adim["yon"])
			dogrula(adim["yol"] == OkYolu.ACILI, "Fırtına okları Yağmur gibi açılı gelmeli")
			if saganaklar.is_empty() or saganaklar[-1][0]["yon"] != adim["yon"]:
				saganaklar.append([])
			saganaklar[-1].append(adim)
		dogrula(saganaklar.size() == 6, "Fırtına 6 sağanak olmalı, %d geldi" % saganaklar.size())
		dogrula(adimlar.size() >= 12, "Fırtına biraz uzun olmalı (en az 12 ok), %d" % adimlar.size())
		for k in saganaklar.size():
			var saganak: Array = saganaklar[k]
			gorulen_boyutlar[saganak.size()] = true
			dogrula(saganak.size() >= 2 and saganak.size() <= 4, "sağanak 2–4 ok olmalı, %d" % saganak.size())
			for n in saganak.size() - 1:
				dogrula(saganak[n]["carpan"] < saganak[-1]["carpan"] or k == saganaklar.size() - 1,
					"sağanak içi oklar sağanaklar arasından sık gelmeli")
	dogrula(gorulen_boyutlar.keys().size() == 3, "2, 3 ve 4 okluk sağanakların hepsi görülmeli, %s" % [gorulen_boyutlar.keys()])


func test_bekleme_sinirlari() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	dogrula(is_equal_approx(s.bekleme(0.4, 0.4, Yon.SAG, Yon.SOL), 0.25), "yön değişirken en az 0.25 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.4, 0.4, Yon.SAG, Yon.SAG), 0.16), "aynı yönde 0.4×0.4 = 0.16 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.1, 0.4, Yon.SAG, Yon.SAG), 0.12), "aynı yönde en az 0.12 olmalı")
	dogrula(is_equal_approx(s.bekleme(0.7, 1.1, Yon.SAG, Yon.SOL), 0.77), "0.7×1.1 = 0.77 olmalı")


func test_havuz_kademeleri() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var adlar := func(t: float) -> Array:
		var sonuc := []
		for tanim in s.havuz(t):
			sonuc.append(tanim["ad"])
		sonuc.sort()
		return sonuc
	# 0. sn ve 10. sn (ilk saldırı) havuzu: Yağmur ve Fırtına.
	dogrula(adlar.call(0.0) == ["FIRTINA", "YAGMUR"], "0. sn havuzu Yağmur ve Fırtına olmalı, %s geldi" % [adlar.call(0.0)])
	dogrula(adlar.call(10.0) == ["FIRTINA", "YAGMUR"], "10. sn havuzu Yağmur ve Fırtına olmalı, %s geldi" % [adlar.call(10.0)])
	dogrula(adlar.call(25.0).size() == 3, "25. sn havuzu 3 saldırı olmalı (+Ping-Pong)")
	dogrula(adlar.call(50.0).size() == 4, "50. sn havuzu 4 saldırı olmalı (+Aldatmaca)")
	# Kıskaç 75. saniyeden önce (hak olsa bile) gelmez.
	dogrula(not s.havuz(74.9, true).any(func(tanim): return tanim["ad"] == "KISKAC"), "74,9. sn'de Kıskaç havuzda olmamalı")
	dogrula(s.havuz(75.0, true).size() == 5, "75. sn havuzu (haklı) 5 saldırı olmalı (+Kıskaç)")
	dogrula(s.havuz(125.0, true).size() == 7, "125. sn havuzu (haklı) 7 saldırı olmalı (+Girdap, Kuşatma)")
	dogrula(s.havuz(200.0, true).size() == 8, "200. sn havuzu (haklı) 8 saldırı olmalı (+Bumerang)")


func test_agirliklar_tanimli() -> void:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return
	for tanim in liste.LISTE:
		dogrula(tanim.has("agirlik"), "%s saldırısının ağırlığı yok" % tanim["ad"])
		dogrula(tanim.get("agirlik", 0.0) > 0.0, "%s saldırısının ağırlığı pozitif olmalı" % tanim["ad"])


# 10.000 çekilişlik simülasyonda her kademede oranlar beklenene yakın olmalı.
func test_secim_agirliga_uyar() -> void:
	var s = _betik(SALDIRI)
	var liste = _betik(SALDIRILAR)
	if s == null or liste == null:
		return
	var rng := _rng()
	for satir: Dictionary in liste.AGIRLIK_KADEMELERI:
		var t: float = float(satir["den"])
		var oranlar: Dictionary = satir["agirlik"]
		# 1) Bağımsız 10.000 çekiliş: doğrudan tablo yüzdelerine yakınsar.
		var bagimsiz := {}
		for i in 10000:
			var ad: String = s.sec(t, "", rng, true)["ad"]
			bagimsiz[ad] = bagimsiz.get(ad, 0) + 1
		for ad: String in oranlar:
			var beklenen: float = float(oranlar[ad]) / 100.0
			var gozlenen: float = float(bagimsiz.get(ad, 0)) / 10000.0
			dogrula(absf(gozlenen - beklenen) < 0.025,
				"t=%.0f bağımsız %s: beklenen %.2f, gözlenen %.3f" % [t, ad, beklenen, gozlenen])
		# 2) Tekrar yasaklı zincirli 10.000 çekiliş: geniş toleransla oranlar tutarlı, tekrar yok.
		var zincir := {}
		var onceki := ""
		for i in 10000:
			var ad: String = s.sec(t, onceki, rng, true)["ad"]
			if oranlar.size() > 1:
				dogrula(ad != onceki, "t=%.0f tekrar yasağı bozuldu: %s" % [t, ad])
			onceki = ad
			zincir[ad] = zincir.get(ad, 0) + 1
		if oranlar.size() >= 3:
			for ad: String in oranlar:
				var beklenen: float = float(oranlar[ad]) / 100.0
				var gozlenen: float = float(zincir.get(ad, 0)) / 10000.0
				dogrula(absf(gozlenen - beklenen) < 0.08,
					"t=%.0f zincirli %s: beklenen ~%.2f, gözlenen %.3f" % [t, ad, beklenen, gozlenen])


func test_agirlik_kademeleri_toplam_100_ve_giris_tutarli() -> void:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return
	var onceki_den := -1.0
	var ilk_gorulen := {}
	for satir: Dictionary in liste.AGIRLIK_KADEMELERI:
		var den: float = float(satir["den"])
		dogrula(den > onceki_den, "kademe zamanları artan olmalı: %.1f <= %.1f" % [den, onceki_den])
		onceki_den = den
		var oranlar: Dictionary = satir["agirlik"]
		var toplam := 0
		for ad: String in oranlar:
			dogrula(not liste.bul(ad).is_empty(), "kademede bilinmeyen saldırı: %s" % ad)
			var w: int = int(oranlar[ad])
			dogrula(w > 0, "kademe %.0f %s ağırlığı pozitif olmalı" % [den, ad])
			toplam += w
			if not ilk_gorulen.has(ad):
				ilk_gorulen[ad] = den
		dogrula(toplam == 100, "kademe %.0f ağırlık toplamı 100 olmalı, %d geldi" % [den, toplam])
	for tanim in liste.LISTE:
		var ad: String = tanim["ad"]
		dogrula(ilk_gorulen.has(ad), "%s hiçbir kademede yer almıyor" % ad)
		dogrula(is_equal_approx(float(tanim["giris"]), float(ilk_gorulen.get(ad, -1.0))),
			"%s giris (%.1f) tablodaki ilk kademeyle (%.1f) eşleşmeli" % [ad, float(tanim["giris"]), float(ilk_gorulen.get(ad, -1.0))])
	# Basamaklı kontrol: ara değer yumuşatması yok (24.9 → 0.0 kademesi, 25.0 → 25.0 kademesi).
	dogrula(liste.kademe_agirliklari(24.9) == liste.AGIRLIK_KADEMELERI[0]["agirlik"], "24,9. sn 0. sn kademesinde olmalı")
	dogrula(liste.kademe_agirliklari(25.0) == liste.AGIRLIK_KADEMELERI[1]["agirlik"], "25,0. sn 25. sn kademesinde olmalı")


func test_art_arda_ayni_saldiri_yok() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var rng := _rng()
	var onceki := ""
	for i in 200:
		var secilen: Dictionary = s.sec(200.0, onceki, rng)
		dogrula(secilen["ad"] != onceki, "%d. seçimde aynı saldırı art arda geldi: %s" % [i, onceki])
		onceki = secilen["ad"]


func test_gec_oyunda_adil() -> void:
	var s = _betik(SALDIRI)
	var liste = _betik(SALDIRILAR)
	if s == null or liste == null:
		return
	var aralik := Zorluk.aralik(600.0)
	for tanim in liste.LISTE:
		for a in Yon.HEPSI:
			for saat_yonu in [true, false]:
				var adimlar: Array = s.ac(tanim, a, saat_yonu, _rng())
				for i in adimlar.size() - 1:
					var once: Dictionary = adimlar[i]
					var sonra: Dictionary = adimlar[i + 1]
					var bekleme: float = s.bekleme(once["carpan"], aralik, once["yon"], sonra["yon"])
					var sinir := 0.12 if once["yon"] == sonra["yon"] else 0.25
					dogrula(bekleme >= sinir - 0.0001, "%s adım %d: %.3f < %.2f" % [tanim["ad"], i, bekleme, sinir])


func test_sure_varsayilan_1() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KISKAC")
	if s == null or tanim.is_empty():
		return
	for adim in s.ac(tanim, Yon.SAG, true, _rng()):
		dogrula(adim.get("sure", -1.0) == 1.0, "süre çarpanı yazılmamış adımda 1.0 olmalı, %s geldi" % adim.get("sure"))


func test_gereken_gecikme() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	var tek := [{ "an": 5.0, "yon": Yon.SAG }]
	dogrula(is_equal_approx(s.gereken_gecikme(5.1, Yon.SOL, tek), 0.15), "farklı yönde 5.25'e itilmeli (0.15)")
	dogrula(is_equal_approx(s.gereken_gecikme(5.05, Yon.SAG, tek), 0.07), "aynı yönde 5.12'ye itilmeli (0.07)")
	dogrula(is_equal_approx(s.gereken_gecikme(6.0, Yon.SOL, tek), 0.0), "uzak varışta erteleme olmamalı")
	var zincir := [{ "an": 5.0, "yon": Yon.SAG }, { "an": 5.25, "yon": Yon.ASAGI }]
	dogrula(is_equal_approx(s.gereken_gecikme(5.1, Yon.SOL, zincir), 0.4), "iki okun da arkasına (5.5) itilmeli (0.4)")


# Kullanıcı (2026-12-06): Kuşatma üç halde zorlaşır. Önce 1,5 kat yavaş ve az ok; sonra 2 kat yavaş
# ve daha çok ok; en son daha da yavaş ama daha sık. Hal oyun saniyesine göre seçilir.
func test_kusatma_halleri() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KUSATMA")
	if s == null or tanim.is_empty():
		return
	if not s.has_method("hal"):
		dogrula(false, "Saldiri.hal yok")
		return
	var anlar := [40.0, 100.0, 160.0]
	var onceki := { "adet": 0, "sure": 0.0, "yoldaki": 0.0 }
	for i in anlar.size():
		var t: float = anlar[i]
		var adimlar: Array = s.hal(tanim, t)["adimlar"]
		var sure: float = adimlar[0][2]
		var bekleme: float = maxf(adimlar[0][1] * Zorluk.aralik(t), s.ASGARI_FARKLI_YON)
		var yoldaki: float = Zorluk.varis_suresi(t) * sure * Arena.KALP_YOL_ORANI / bekleme
		for adim in adimlar:
			dogrula(is_equal_approx(adim[2], sure), "%.0f. sn: halin bütün okları aynı yavaşlıkta olmalı" % t)
		if i == 0:
			dogrula(is_equal_approx(sure, 1.5), "ilk hal 1,5 kat yavaş olmalı, %.2f" % sure)
		elif i == 1:
			dogrula(is_equal_approx(sure, 2.0), "ikinci hal 2 kat yavaş olmalı, %.2f" % sure)
		dogrula(adimlar.size() > onceki["adet"], "%.0f. sn: ok sayısı artmalı (%d)" % [t, adimlar.size()])
		dogrula(sure > onceki["sure"], "%.0f. sn: oklar daha yavaş olmalı (%.2f)" % [t, sure])
		dogrula(yoldaki > onceki["yoldaki"], "%.0f. sn: aynı anda yoldaki ok artmalı (%.1f)" % [t, yoldaki])
		onceki = { "adet": adimlar.size(), "sure": sure, "yoldaki": yoldaki }
	dogrula(s.hal(tanim, 99.0)["adimlar"].size() == s.hal(tanim, 40.0)["adimlar"].size(), "99. sn'de hâlâ ilk hal")
	dogrula(s.hal(_tanim("GIRDAP"), 200.0) == _tanim("GIRDAP"), "halsiz saldırı değişmemeli")


# Bölümler dizisinin zorluk sırası (PLAN.md §20): her saldırı bir kez.
func test_sira_her_saldiriyi_bir_kez_icerir() -> void:
	var liste = _betik(SALDIRILAR)
	if liste == null:
		return
	dogrula(liste.SIRA == ["YAGMUR", "FIRTINA", "PINGPONG", "GIRDAP", "ALDATMACA", "KISKAC", "KUSATMA", "BUMERANG"],
		"sıra kullanıcının verdiği gibi olmalı, %s" % [liste.get("SIRA")])
	for tanim in liste.LISTE:
		dogrula(liste.SIRA.count(tanim["ad"]) == 1, "%s sırada bir kez olmalı" % tanim["ad"])


# PLAN.md §25: Kuşatma'nın ilk iki haline ikişer ok (5→7, 8→10, 12 aynı).
func test_kusatma_ok_sayilari() -> void:
	var tanim := _tanim("KUSATMA")
	if tanim.is_empty():
		return
	var haller: Array = tanim.get("haller", [])
	dogrula(tanim["adimlar"].size() == 7, "Kuşatma temel hal 7 ok olmalı, %d" % tanim["adimlar"].size())
	dogrula(haller.size() >= 2 and haller[0]["adimlar"].size() == 10,
		"Kuşatma 100. sn hali 10 ok olmalı, %d" % (haller[0]["adimlar"].size() if haller.size() >= 1 else -1))
	dogrula(haller.size() >= 2 and haller[1]["adimlar"].size() == 12,
		"Kuşatma 160. sn hali 12 ok olmalı, %d" % (haller[1]["adimlar"].size() if haller.size() >= 2 else -1))


func test_yagmur_agirligi_kademeyle_azalir() -> void:
	var s = _betik(SALDIRI)
	var liste = _betik(SALDIRILAR)
	var tanim := _tanim("YAGMUR")
	if s == null or liste == null or tanim.is_empty():
		return
	dogrula(tanim.get("haller", []).is_empty(), "Yağmur'un eski ağırlık halleri kaldırılmış olmalı")
	var w0: float = liste.agirlik("YAGMUR", 0.0)
	var w1: float = liste.agirlik("YAGMUR", 25.0)
	var w2: float = liste.agirlik("YAGMUR", 50.0)
	var w3: float = liste.agirlik("YAGMUR", 75.0)
	var w4: float = liste.agirlik("YAGMUR", 125.0)
	var w5: float = liste.agirlik("YAGMUR", 200.0)
	dogrula(w0 > w1 and w1 > w2 and w2 > w3 and w3 > w4 and w4 > w5 and w5 > 0.0,
		"Yağmur ağırlığı kademeyle azalmalı (%.0f>%.0f>%.0f>%.0f>%.0f>%.0f)" % [w0, w1, w2, w3, w4, w5])
	# 200. sn'de Yağmur (%1), Girdap'tan (%17) çok daha seyrek seçilmeli.
	var rng := _rng()
	var yagmur := 0
	var girdap := 0
	var onceki := ""
	for i in 6000:
		var secilen: Dictionary = s.sec(200.0, onceki, rng, true)
		onceki = secilen["ad"]
		if onceki == "YAGMUR":
			yagmur += 1
		elif onceki == "GIRDAP":
			girdap += 1
	dogrula(yagmur < girdap * 0.25,
		"200. sn'de Yağmur Girdap'tan çok daha seyrek seçilmeli (yagmur=%d, girdap=%d)" % [yagmur, girdap])


func test_pingpong_asla_tek_taraftan_gelmez() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("PINGPONG")
	if s == null or tanim.is_empty():
		return
	for tohum in 200:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		var a_tarafi: int = tohum % 4
		var adimlar: Array = s.ac(tanim, a_tarafi, true, rng)
		var yonler := {}
		for adim: Dictionary in adimlar:
			yonler[adim["yon"]] = true
			var beklenen_ses: String = "ping" if adim["yon"] == a_tarafi else "pong"
			dogrula(adim.get("pingpong_ses", "") == beklenen_ses,
				"Ping-Pong adımı duyuruyla aynı ses anahtarını (%s) taşımalı, '%s' geldi" % [beklenen_ses, adim.get("pingpong_ses", "")])
		dogrula(yonler.size() == 2,
			"Ping-Pong tohum %d'de asla tek taraftan gelmemeli (yonler=%s)" % [tohum, yonler.keys()])


func test_kiskac_tam_90_derece_dik() -> void:
	var s = _betik(SALDIRI)
	var tanim := _tanim("KISKAC")
	if s == null or tanim.is_empty():
		return
	for tohum in 50:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		for adim: Dictionary in s.ac(tanim, tohum % 4, tohum % 2 == 0, rng):
			dogrula(int(adim["yol"]) == OkYolu.DUZ,
				"Kıskaç okları düz (90°) eksenden gelmeli, yol=%s" % adim["yol"])
			dogrula(is_equal_approx(float(adim["sapma"]), 0.0),
				"Kıskaç oklarında açı sapması 0.0 olmalı, sapma=%.4f" % float(adim["sapma"]))


# 2026-12-14 (Uzun oyun madde 4): 500. sn öncesi Ping-Pong, Girdap ve Aldatmaca bugünkü gibi kalır.
func test_500_oncesi_uc_saldiri_degismez() -> void:
	var s = _betik(SALDIRI)
	if s == null:
		return
	if not s.has_method("varyant"):
		dogrula(false, "Saldiri.varyant() yok")
		return
	for ad: String in ["PINGPONG", "GIRDAP", "ALDATMACA"]:
		var temel := _tanim(ad)
		var sonuc: Dictionary = s.varyant(s.hal(temel, 499.0), 499.0, _rng())
		dogrula(sonuc == temel, "499. sn'de %s değişmemeli" % ad)


# 500. sn sonrası Ping-Pong 4 kenardan gelir; duyuru ışıkları ve ping/pong sesleri tutarlıdır.
func test_500_sonrasi_pingpong_dort_kenar_ve_duyuru() -> void:
	var s = _betik(SALDIRI)
	var temel := _tanim("PINGPONG")
	if s == null or temel.is_empty():
		return
	if not s.has_method("varyant"):
		dogrula(false, "Saldiri.varyant() yok")
		return
	var gorulen := {}
	for tohum in 60:
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + tohum
		var tanim: Dictionary = s.varyant(s.hal(temel, 500.0), 500.0, rng)
		var adimlar: Array = s.ac(tanim, Yon.SAG, true, rng)
		for adim: Dictionary in adimlar:
			gorulen[adim["yon"]] = true
			var beklenen_ses: String = "ping" if adim["yon"] == Yon.SAG else "pong"
			dogrula(adim.get("pingpong_ses", "") == beklenen_ses,
				"500+ Ping-Pong ses anahtarı tutarlı olmalı: %s vs %s" % [beklenen_ses, adim.get("pingpong_ses", "")])
	dogrula(gorulen.size() == 4, "500+ Ping-Pong 4 kenarı da kullanmalı, %s" % [gorulen.keys()])
	# SaldiriAkisi üzerinden duyuru olayları da 4 kenarı göstermeli.
	var akis_betik = _betik("res://scriptler/saldiri_akisi.gd")
	var duyuru_yonler := {}
	for tohum in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = 300 + tohum
		var akis = akis_betik.new(rng)
		akis.saldiri_kur(temel, 500.0)
		for _i in 120:
			for o in akis.ilerle(0.05, 500.0):
				if o["tur"] == "duyuru":
					duyuru_yonler[o["yon"]] = true
			if akis.asama == akis.Asama.SALDIRI:
				break
	dogrula(duyuru_yonler.size() == 4, "500+ Ping-Pong duyuru ışıkları 4 kenarda da yanmalı, %s" % [duyuru_yonler.keys()])


# 500. sn sonrası Girdap çeşitlenir (adım sayısı değişir) ama tek saldırı boyunca dönüş yönü değişmez.
func test_500_sonrasi_girdap_yon_degistirmez_ve_cesitlenir() -> void:
	var s = _betik(SALDIRI)
	var temel := _tanim("GIRDAP")
	if s == null or temel.is_empty():
		return
	if not s.has_method("varyant"):
		dogrula(false, "Saldiri.varyant() yok")
		return
	var adetler := {}
	for tohum in 40:
		var rng := RandomNumberGenerator.new()
		rng.seed = 200 + tohum
		var tanim: Dictionary = s.varyant(s.hal(temel, 500.0), 500.0, rng)
		var saat_yonu: bool = tohum % 2 == 0
		var adimlar: Array = s.ac(tanim, tohum % 4, saat_yonu, rng)
		adetler[adimlar.size()] = true
		dogrula(adimlar.size() >= 7, "500+ Girdap en az 7 adım olmalı, %d" % adimlar.size())
		var beklenen_fark: int = 1 if saat_yonu else 3
		for i in adimlar.size() - 1:
			var fark: int = posmod(int(adimlar[i + 1]["yon"]) - int(adimlar[i]["yon"]), 4)
			dogrula(fark == beklenen_fark,
				"500+ Girdap tohum %d adım %d: ardışık yön farkı hep %d olmalı, %d geldi" % [tohum, i, beklenen_fark, fark])
	dogrula(adetler.size() >= 3, "500+ Girdap adım sayısı çeşitlenmeli, %s" % [adetler.keys()])


# 500. sn sonrası Aldatmaca her gelişte çeşitlenir; her varyantta yavaş ok(lar) ve sollayan hızlı oklar var.
func test_500_sonrasi_aldatmaca_cesitli_ve_sollamali() -> void:
	var s = _betik(SALDIRI)
	var temel := _tanim("ALDATMACA")
	if s == null or temel.is_empty():
		return
	if not s.has_method("varyant"):
		dogrula(false, "Saldiri.varyant() yok")
		return
	var imzalar := {}
	for tohum in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = 400 + tohum
		var tanim: Dictionary = s.varyant(s.hal(temel, 500.0), 500.0, rng)
		var adimlar: Array = s.ac(tanim, Yon.YUKARI, true, rng)
		var yavas_indeksler := []
		var sollayan_sayisi := 0
		var imza := ""
		for i in adimlar.size():
			var a: Dictionary = adimlar[i]
			imza += "%d:%.2f," % [int(a["yon"]), float(a["sure"])]
			if float(a["sure"]) > 1.0:
				yavas_indeksler.append(i)
				dogrula(a.get("yalanci", false), "500+ Aldatmaca yavaş ok yalancı olmalı")
			elif a.get("capa") != null and yavas_indeksler.has(int(a["capa"][0])):
				sollayan_sayisi += 1
		imzalar[imza] = true
		dogrula(yavas_indeksler.size() >= 2, "500+ Aldatmaca en az 2 yavaş ok içermeli, %d" % yavas_indeksler.size())
		dogrula(sollayan_sayisi >= yavas_indeksler.size(),
			"500+ Aldatmaca her yavaş oku sollayan hızlı ok olmalı (%d/%d)" % [sollayan_sayisi, yavas_indeksler.size()])
	dogrula(imzalar.size() >= 5, "500+ Aldatmaca farklı tohumlarda farklı adımlar üretmeli, %d varyant" % imzalar.size())

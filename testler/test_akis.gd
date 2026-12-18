extends TestTemel

const BETIK := "res://scriptler/saldiri_akisi.gd"
const ADIM := 0.05


func _akis() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	return load(BETIK).new(rng)


func _adim_sayisi(ad: String) -> int:
	for tanim in load("res://scriptler/saldirilar.gd").LISTE:
		if tanim["ad"] == ad:
			return tanim.get("adimlar", []).size()  # Sağanaklı saldırıda adım sayısı rastgele.
	return -1


func _say(olaylar: Array, tur: String) -> int:
	return olaylar.filter(func(o): return o["tur"] == tur).size()


func test_ilk_10_saniye_serbest() -> void:
	var akis = _akis()
	if akis == null:
		return
	var t := 0.0
	var uyari := 0
	while t < 9.9:
		var olaylar: Array = akis.ilerle(ADIM, t)
		dogrula(_say(olaylar, "kart") == 0, "%.2f. sn'de kart gelmemeli" % t)
		uyari += _say(olaylar, "uyari")
		t += ADIM
	dogrula(uyari >= 5, "ilk 10 sn'de en az 5 tekli ok olmalı, %d geldi" % uyari)


func test_kart_sonra_saldiri() -> void:
	var akis = _akis()
	if akis == null:
		return
	var t := 0.0
	var kart_t := -1.0
	while kart_t < 0.0 and t < 20.0:
		if _say(akis.ilerle(ADIM, t), "kart") > 0:
			kart_t = t
		t += ADIM
	dogrula(kart_t >= 9.9 and kart_t <= 10.15, "ilk kart ~10. sn'de gelmeli, %.2f'de geldi" % kart_t)
	var kart_sonu: float = t + akis.KART_SURESI - ADIM * 1.5
	while t < kart_sonu:
		dogrula(_say(akis.ilerle(ADIM, t), "uyari") == 0, "kart sırasında yeni uyarı olmamalı (%.2f)" % t)
		t += ADIM
	var beklenen := _adim_sayisi(akis.aktif_ad)
	var uyari := 0
	var guvenlik := 0
	while akis.asama != akis.Asama.SERBEST and guvenlik < 1000:
		var olaylar: Array = akis.ilerle(ADIM, t)
		dogrula(_say(olaylar, "kart") == 0, "saldırı sürerken yeni kart gelmemeli")
		uyari += _say(olaylar, "uyari")
		t += ADIM
		guvenlik += 1
	var tanim: Dictionary = load("res://scriptler/saldirilar.gd").bul(akis.aktif_ad)
	if tanim.has("saganak"):  # Fırtına (2026-12-13'ten beri ilk saldırı olabilir): ok sayısı rastgele.
		var sg: Dictionary = tanim["saganak"]
		dogrula(uyari >= int(sg["sayi"]) * int(sg["boyut"][0]) and uyari <= int(sg["sayi"]) * int(sg["boyut"][1]),
			"%s saldırısı sağanak aralığında ok üretmeli, %d üretti" % [akis.aktif_ad, uyari])
	else:
		dogrula(uyari == beklenen, "%s saldırısı %d ok üretmeli, %d üretti" % [akis.aktif_ad, beklenen, uyari])


func test_saldiridan_sonra_serbest() -> void:
	var akis = _akis()
	if akis == null:
		return
	var t := 0.0
	var gordu_saldiri := false
	while t < 40.0:
		akis.ilerle(ADIM, t)
		if akis.asama == akis.Asama.SALDIRI:
			gordu_saldiri = true
			dogrula(akis.kalan_adim() > 0, "SALDIRI aşamasında kalan adım 0 olmamalı")
		elif gordu_saldiri:
			dogrula(akis.asama == akis.Asama.SERBEST, "saldırı bitince SERBEST'e dönmeli")
			return
		t += ADIM
	dogrula(false, "40 sn içinde bir saldırı tamamlanmalıydı")


func test_serbest_suresi() -> void:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var s = load(BETIK)
	dogrula(is_equal_approx(s.serbest_suresi(0.0), 8.0), "0. sn'de serbest süre 8 olmalı")
	dogrula(is_equal_approx(s.serbest_suresi(180.0), 3.0), "180. sn'de serbest süre 3 olmalı")
	dogrula(is_equal_approx(s.serbest_suresi(600.0), 3.0), "600. sn'de serbest süre 3 olmalı")
	var onceki: float = s.serbest_suresi(0.0)
	for saniye in range(1, 301):
		var simdi: float = s.serbest_suresi(saniye)
		dogrula(simdi <= onceki, "serbest süre %d. sn'de arttı" % saniye)
		onceki = simdi


func test_ilerlemeden_durum_degismez() -> void:
	var akis = _akis()
	if akis == null:
		return
	var t := 0.0
	while not (akis.asama == akis.Asama.SALDIRI and akis.kalan_adim() >= 2) and t < 40.0:
		akis.ilerle(ADIM, t)
		t += ADIM
	var asama: int = akis.asama
	var ad: String = akis.aktif_ad
	var kalan: int = akis.kalan_adim()
	# 2 sn boyunca ilerle() çağrılmıyor (oyun duraklamış).
	dogrula(akis.asama == asama and akis.aktif_ad == ad and akis.kalan_adim() == kalan, "ilerlemeden durum değişmemeli")
	dogrula(_say(akis.ilerle(ADIM, t), "uyari") <= 1, "devamdaki ilk kare en fazla 1 uyarı üretmeli")


# Farklı hızlı oklar dahil, kalbe varış sırasına göre hiçbir iki ok sınır altında yakın gelmemeli.
func test_varislar_adil() -> void:
	var akis = _akis()
	if akis == null:
		return
	var varislar := []
	var saat := 0.0
	while saat < 400.0:
		for olay in akis.ilerle(ADIM, saat):
			if olay["tur"] == "uyari":
				var an: float = saat + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(saat) * olay.get("sure", 1.0) * Arena.KALP_YOL_ORANI
				varislar.append({ "an": an, "yon": olay["yon"] })
		saat += ADIM
	varislar.sort_custom(func(a, b): return a["an"] < b["an"])
	var ihlal := 0
	for i in varislar.size() - 1:
		var once: Dictionary = varislar[i]
		var sonra: Dictionary = varislar[i + 1]
		var sinir := 0.12 if once["yon"] == sonra["yon"] else 0.25
		if sonra["an"] - once["an"] < sinir - 0.001:
			ihlal += 1
			if ihlal <= 3:
				dogrula(false, "%.2f ve %.2f varışları çok yakın (%.3f < %.2f)" % [once["an"], sonra["an"], sonra["an"] - once["an"], sinir])
	dogrula(ihlal == 0, "toplam %d adillik ihlali" % ihlal)



func test_kalan_varis() -> void:
	var akis = _akis()
	if akis == null:
		return
	dogrula(akis.kalan_varis() == 0.0, "yeni akışta yolda ok yok, kalan varış 0 olmalı")
	var t := 0.0
	while t < 5.0:
		if _say(akis.ilerle(ADIM, t), "uyari") > 0:
			dogrula(akis.kalan_varis() > 0.0, "ok doğunca kalan varış 0'dan büyük olmalı")
			return
		t += ADIM
	dogrula(false, "ilk 5 sn'de ok gelmeliydi")

func _tanim(ad: String) -> Dictionary:
	for tanim in load("res://scriptler/saldirilar.gd").LISTE:
		if tanim["ad"] == ad:
			return tanim
	dogrula(false, "Saldırı tanımı yok: " + ad)
	return {}


# Saldırıyı doğrudan kurar ve serbest bölüme dönene kadar ilerletir; olayları akış saatiyle döner.
func _saldiriyi_oynat(akis: Object, ad: String, t: float) -> Array:
	if not akis.has_method("saldiri_kur"):
		dogrula(false, "SaldiriAkisi.saldiri_kur yok")
		return []
	var kart: Array = akis.saldiri_kur(_tanim(ad), t)
	dogrula(_say(kart, "kart") == 1, "saldiri_kur bir kart olayı dönmeli")
	var kayit := []
	var saat := 0.0
	var guvenlik := 0
	while akis.asama != akis.Asama.SERBEST and guvenlik < 2000:
		for olay in akis.ilerle(ADIM, t):
			var kopya: Dictionary = olay.duplicate()
			kopya["saat"] = saat
			kayit.append(kopya)
		saat += ADIM
		guvenlik += 1
	return kayit


func test_duyuru_sirasi_oklarla_ayni() -> void:
	var akis = _akis()
	if akis == null:
		return
	var kayit := _saldiriyi_oynat(akis, "PINGPONG", 50.0)
	var duyurular := kayit.filter(func(o): return o["tur"] == "duyuru")
	var uyarilar := kayit.filter(func(o): return o["tur"] == "uyari")
	var n := duyurular.size()
	dogrula(n >= 3 and n <= 5, "Ping-Pong 3–5 duyuru yapmalı, %d geldi" % n)
	dogrula(uyarilar.size() == n, "duyuru sayısı kadar ok gelmeli (%d duyuru, %d ok)" % [n, uyarilar.size()])
	if n == 0 or uyarilar.size() != n:
		return
	dogrula(duyurular[0]["saat"] >= akis.KART_SURESI - ADIM * 1.5, "duyuru isim kartından sonra başlamalı")
	for i in range(1, n):
		var ara: float = duyurular[i]["saat"] - duyurular[i - 1]["saat"]
		dogrula(absf(ara - 0.4) <= 0.06, "duyuru ışıkları 0,4 sn arayla yanmalı, %.2f geldi" % ara)
	var son_duyuru: float = duyurular[n - 1]["saat"]
	dogrula(uyarilar[0]["saat"] >= son_duyuru + 0.6 - 0.06, "oklar son duyurudan ≥0,6 sn sonra başlamalı (%.2f / %.2f)" % [uyarilar[0]["saat"], son_duyuru])
	var duyuru_yonleri := duyurular.map(func(o): return o["yon"])
	var ok_yonleri := uyarilar.map(func(o): return o["yon"])
	dogrula(duyuru_yonleri == ok_yonleri, "oklar duyurudaki sırayla gelmeli: %s / %s" % [duyuru_yonleri, ok_yonleri])
	# "a" bayrağı (ses perdesi) bir tarafta hep true, karşısında hep false olmalı.
	var a_yonleri := {}
	for o in duyurular:
		dogrula(o.has("a"), "duyuru olayı A tarafı bayrağı taşımalı")
		a_yonleri[o["yon"]] = o.get("a")
	for yon in a_yonleri:
		if a_yonleri.has(Yon.ters(yon)):
			dogrula(a_yonleri[yon] != a_yonleri[Yon.ters(yon)], "eksenin iki tarafı farklı seslerle duyurulmalı")
	for o in duyurular:
		dogrula(o.get("a") == a_yonleri[o["yon"]], "aynı taraf hep aynı sesle duyurulmalı")



# Aldatmaca zinciri: hızlılar yavaş ok yolun 1/4'ündeyken çıkar, 2. yavaş ok hızlılardan sonra ve
# 1. yavaş ok kalbe vardığında yolun 1/4'ünde olacak anda çıkar; o an 2. turun hızlıları başlar.
# Her turun hızlıları kendi yavaş okundan önce varır. Her hızda.
func test_aldatmaca_zinciri() -> void:
	for t in [0.0, 60.0, 120.0, 180.0, 400.0]:
		for tohum in 6:
			var rng := RandomNumberGenerator.new()
			rng.seed = tohum
			var akis = load(BETIK).new(rng)
			var u := _saldiriyi_oynat(akis, "ALDATMACA", t).filter(func(o): return o["tur"] == "uyari")
			dogrula(u.size() == 8, "Aldatmaca 8 ok olmalı, %d geldi" % u.size())
			if u.size() != 8:
				return
			for o in u:
				dogrula(o.get("aldatmaca", false), "Aldatmaca uyarıları aldatmaca grubunda olmalı")
			var yol := func(o: Dictionary) -> float:
				return Zorluk.varis_suresi(t) * o["sure"] * Arena.KALP_YOL_ORANI
			var varis := func(o: Dictionary) -> float:
				return o["saat"] + SaldiriAkisi.UYARI_SURESI + yol.call(o)
			var yakin := func(a: float, b: float) -> bool:
				return absf(a - b) <= ADIM * 1.5
			var ys1: Dictionary = u[0]
			var ys2: Dictionary = u[4]
			dogrula(ys1.get("yalanci", false) and ys2.get("yalanci", false), "0. ve 4. oklar yalancı olmalı")
			dogrula(yakin.call(u[1]["saat"], ys1["saat"] + 0.25 * yol.call(ys1)),
				"%.0f. sn: hızlılar 1. yavaş ok yolun 1/4'ündeyken çıkmalı" % t)
			dogrula(yakin.call(ys2["saat"], ys1["saat"] + 0.75 * yol.call(ys1)),
				"%.0f. sn: 2. yavaş ok, 1. yavaş ok varırken yolun 1/4'ünde olmalı" % t)
			dogrula(u[3]["saat"] < ys2["saat"], "%.0f. sn: 2. yavaş ok 1. turun hızlılarından sonra çıkmalı" % t)
			dogrula(yakin.call(u[5]["saat"], ys2["saat"] + 0.25 * yol.call(ys2)),
				"%.0f. sn: 2. turun hızlıları 2. yavaş ok yolun 1/4'ündeyken çıkmalı" % t)
			for i in [1, 2, 3]:
				dogrula(varis.call(u[i]) <= varis.call(ys1) - 0.25 + 0.001,
					"%.0f. sn: 1. turun %d. hızlısı 1. yavaş oktan önce varmalı" % [t, i])
			for i in [5, 6, 7]:
				dogrula(varis.call(u[i]) <= varis.call(ys2) - 0.25 + 0.001,
					"%.0f. sn: 2. turun %d. hızlısı 2. yavaş oktan önce varmalı" % [t, i])


# Serbest oklar da aynı kenardan 0 ile ±10° arası rastgele açıyla gelir.
func test_serbest_oklar_acili() -> void:
	var sayi := 0
	for tohum in 6:
		var rng := RandomNumberGenerator.new()
		rng.seed = tohum
		var akis = load(BETIK).new(rng)
		var t := 0.0
		while t < 9.9:
			for olay in akis.ilerle(ADIM, t):
				if olay["tur"] != "uyari":
					continue
				sayi += 1
				dogrula(not olay.get("aldatmaca", false), "serbest ok aldatmaca grubunda olmamalı")
				dogrula(olay["yol"] == OkYolu.ACILI, "serbest ok açılı gelmeli")
				dogrula(absf(olay["sapma"]) <= OkYolu.ACILI_HAFIF + 0.0001, "serbest ok ±10° içinde olmalı")
			t += ADIM
	dogrula(sayi > 0, "serbest ok gelmeli")


# Kıskaç'ı oynatır (isteğe bağlı ayna durumuyla); aynı karede doğan uyarıları çift olarak döner:
# [{ "saat", "yonler": [a, b], "varislar": [va, vb] }, ...]. Tek başına doğan ok hatadır.
func _kiskac_ciftleri(t: float, ayna: Object = null, tohum := 3) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	var akis = load(BETIK).new(rng)
	if ayna != null:
		if not akis.has_method("ayna_bagla"):
			dogrula(false, "SaldiriAkisi.ayna_bagla yok")
			return []
		akis.ayna_bagla(ayna)
	var uyarilar := _saldiriyi_oynat(akis, "KISKAC", t).filter(func(o): return o["tur"] == "uyari")
	var ciftler := []
	var i := 0
	while i < uyarilar.size():
		var a: Dictionary = uyarilar[i]
		var b: Dictionary = uyarilar[i + 1] if i + 1 < uyarilar.size() else {}
		if b.is_empty() or b["saat"] != a["saat"]:
			dogrula(false, "ısırığın iki oku aynı anda doğmalı (%.2f)" % a["saat"])
			return ciftler
		var varis := func(o: Dictionary) -> float:
			return o["saat"] + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(t) * o["sure"] * Arena.KALP_YOL_ORANI
		ciftler.append({
			"saat": a["saat"], "yonler": [a["yon"], b["yon"]], "varislar": [varis.call(a), varis.call(b)],
			"yollar": [a["yol"], b["yol"]], "sapmalar": [a["sapma"], b["sapma"]],
		})
		i += 2
	return ciftler


func _karsilikli_ayni_anda(ciftler: Array) -> void:
	for cift in ciftler:
		dogrula((cift["yonler"][0] + 2) % 4 == cift["yonler"][1], "ısırık karşılıklı olmalı, %s" % [cift["yonler"]])
		dogrula(absf(cift["varislar"][0] - cift["varislar"][1]) < 0.001, "ısırığın iki oku aynı anda varmalı")
		# Açı = vuruş açısı + sapma; aynı sapma karşı taraftan tam 180° karşı, aynı doğru üzerinde.
		dogrula(cift["yollar"][0] == cift["yollar"][1] and is_equal_approx(cift["sapmalar"][0], cift["sapmalar"][1]),
			"ısırığın okları tam simetrik (180°) gelmeli, sapmalar %s" % [cift["sapmalar"]])


# Kullanıcı (2026-12-06): Kıskaç kartından sonra oyuncuya aynayı açması için yarım saniye pay.
# İlk ısırık kart bittikten 0,5 sn sonra gelir; diğer saldırılar kart biter bitmez başlar.
func test_kiskac_kart_sonrasi_pay() -> void:
	var ayna := CifteKalkan.new()
	ayna.acik = true
	ayna.kalan_sure = 30.0
	ayna.kalan_blok = 6
	var ciftler := _kiskac_ciftleri(60.0, ayna)
	dogrula(not ciftler.is_empty(), "Kıskaç ısırık göndermeli")
	if not ciftler.is_empty():
		var beklenen: float = SaldiriAkisi.KART_SURESI + 0.5
		dogrula(absf(ciftler[0]["saat"] - beklenen) <= ADIM * 1.5,
			"ilk ısırık kart sonrası 0,5 sn payla (%.2f) gelmeli, %.2f geldi" % [beklenen, ciftler[0]["saat"]])
	var yagmur := _saldiriyi_oynat(_akis(), "YAGMUR", 60.0).filter(func(o): return o["tur"] == "uyari")
	dogrula(not yagmur.is_empty() and yagmur[0]["saat"] <= SaldiriAkisi.KART_SURESI + ADIM * 1.5,
		"diğer saldırılar kart biter bitmez başlamalı")


# Ayna kalkanı bağlı değilse (yalnızca testler) Kıskaç hiç ok göndermeden biter.
func test_kiskac_aynasiz_ok_yok() -> void:
	dogrula(_kiskac_ciftleri(0.0).is_empty(), "ayna kalkanı bağlı değilken Kıskaç ok göndermemeli")


# Kıskaç'ı gerçek ayna gibi işleyen bir aynayla oynatır: ayna süresi akar, çift kalkana değince
# ayna açıksa bloklar (karsi_blok), kapalıysa korunmasız sayılır ve açılmamış hak onu yutar
# (sonrakiler ölüm).
# acma_ani >= 0 ise ayna o anda açılır (ac). kisa_sure > 0 ise açılınca süresi bu olur.
func _kiskac_ayna_benzet(t: float, ayna: CifteKalkan, acma_ani := -1.0, kisa_sure := 0.0, tohum := 11) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	var akis = load(BETIK).new(rng)
	akis.ayna_bagla(ayna)
	akis.saldiri_kur(_tanim("KISKAC"), t)
	var kalkana := Zorluk.varis_suresi(t) * (1.0 - Arena.KALKAN_VARIS_ORANI)
	var bloklar := []  # Çiftlerin kalkana değme anları
	var sonuc := { "cift": 0, "korunmasiz": 0, "bitti": false }
	var saat := 0.0
	var guvenlik := 0
	while (akis.asama != akis.Asama.SERBEST or not bloklar.is_empty()) and guvenlik < 2000:
		guvenlik += 1
		if acma_ani >= 0.0 and saat >= acma_ani and ayna.ac():
			acma_ani = -1.0
			if kisa_sure > 0.0:
				ayna.kalan_sure = kisa_sure
		var saldirida: bool = akis.asama != akis.Asama.SERBEST
		var olaylar: Array = akis.ilerle(ADIM, t)
		if saldirida and _say(olaylar, "uyari") > 0:
			sonuc["cift"] += 1
			bloklar.append(saat + SaldiriAkisi.UYARI_SURESI + kalkana)
		saat += ADIM
		ayna.ilerle(ADIM)
		for an in bloklar.duplicate():
			if an <= saat:
				bloklar.erase(an)
				if ayna.acik:
					ayna.karsi_blok()
				else:
					sonuc["korunmasiz"] += 1
					ayna.hakki_kullan()  # Kalbe değen oku açılmamış hak yutar (bir kez).
	sonuc["bitti"] = akis.asama == akis.Asama.SERBEST
	return sonuc


# Kullanıcı (2026-12-06): Kıskaç'ta aynayı kullanmazsan ölürsün. Açılmayan aynada ısırıklar
# beklemeden ardı ardına gelir; hepsi korunmasız.
func test_kiskac_ayna_acilmazsa_isiriklar_surer() -> void:
	var ayna := CifteKalkan.new()
	ayna.hak_var = true
	var sonuc := _kiskac_ayna_benzet(60.0, ayna)
	var adim: int = _tanim("KISKAC")["adimlar"].size()
	dogrula(sonuc["cift"] == adim, "aynasız Kıskaç'ın %d ısırığı da gelmeli, %d geldi" % [adim, sonuc["cift"]])
	dogrula(sonuc["korunmasiz"] == adim, "açılmayan aynada her ısırık korunmasız olmalı, %d" % sonuc["korunmasiz"])


# Açık ve yeten ayna: ısırıklar ardı ardına, hepsi karşılıklı; aralarında adillik korunur.
func test_kiskac_acik_aynada_karsilikli() -> void:
	var ayna := CifteKalkan.new()
	ayna.acik = true
	ayna.kalan_sure = 30.0
	ayna.kalan_blok = 6
	for t in [0.0, 180.0]:
		var ciftler := _kiskac_ciftleri(t, ayna)
		dogrula(ciftler.size() >= 6, "%.0f. sn: açık aynada en az 6 ısırık gelmeli, %d" % [t, ciftler.size()])
		_karsilikli_ayni_anda(ciftler)
		for k in range(1, ciftler.size()):
			var ayni_eksen: bool = ciftler[k]["yonler"].has(ciftler[k - 1]["yonler"][0])
			var ara: float = ciftler[k]["varislar"][0] - ciftler[k - 1]["varislar"][0]
			dogrula(ara >= (0.12 if ayni_eksen else 0.25) - 0.001, "%.0f. sn: ısırıklar arası adil olmalı, %.3f" % [t, ara])


# Kartta açılan ayna 6 bloğunun hepsini kullanır: tam 6 ısırık gelir, hepsi bloklanır, ayna dolunca
# Kıskaç biter (yedinci çift kapanmış aynaya gelmez).
func test_kiskac_aynanin_tum_bloklarini_kullanir() -> void:
	for t in [0.0, 60.0, 120.0, 180.0]:
		var ayna := CifteKalkan.new()
		ayna.hak_var = true
		var sonuc := _kiskac_ayna_benzet(t, ayna, 0.0)
		dogrula(sonuc["cift"] == CifteKalkan.AZAMI_BLOK, "%.0f. sn: ayna %d ısırık karşılamalı, %d geldi" % [t, CifteKalkan.AZAMI_BLOK, sonuc["cift"]])
		dogrula(sonuc["korunmasiz"] == 0, "%.0f. sn: kapanmış aynaya %d çift geldi" % [t, sonuc["korunmasiz"]])
		dogrula(sonuc["bitti"], "%.0f. sn: ayna dolunca Kıskaç bitmeli" % t)


# Aynanın süresi dolunca (bloğu kalsa da) Kıskaç biter; süresine yetmeyen çift gönderilmez.
func test_kiskac_ayna_suresi_bitince_biter() -> void:
	var ayna := CifteKalkan.new()
	ayna.hak_var = true
	var sonuc := _kiskac_ayna_benzet(60.0, ayna, 0.0, 3.0)
	dogrula(sonuc["cift"] >= 1 and sonuc["cift"] < CifteKalkan.AZAMI_BLOK, "kısa aynada birkaç ısırık gelmeli, %d" % sonuc["cift"])
	dogrula(sonuc["korunmasiz"] == 0, "süresi yetmeyen çift gönderilmemeli, %d korunmasız" % sonuc["korunmasiz"])
	dogrula(sonuc["bitti"], "ayna bitince Kıskaç bitmeli")


# Ayna bitmek üzere ama yeni hak var: oyuncu eskisi kapanınca yenisini açabilsin diye Kıskaç bekler.
func test_kiskac_eski_ayna_kapanirken_bekler() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var akis = load(BETIK).new(rng)
	var ayna := CifteKalkan.new()
	ayna.acik = true
	ayna.kalan_sure = 0.5
	ayna.kalan_blok = 6
	ayna.hak_var = true
	akis.ayna_bagla(ayna)
	akis.saldiri_kur(_tanim("KISKAC"), 60.0)
	var uyari := 0
	for i in 60:
		uyari += _say(akis.ilerle(ADIM, 60.0), "uyari")
	dogrula(uyari == 0 and akis.asama == akis.Asama.SALDIRI, "eski ayna kapanırken ısırık gelmemeli ama saldırı sürmeli")
	ayna.acik = false
	ayna.kalan_sure = 0.0
	for i in 10:
		uyari += _say(akis.ilerle(ADIM, 60.0), "uyari")
	dogrula(uyari == 2, "ayna kapanınca hakla ilk ısırık gelmeli, %d ok" % uyari)


# Ana oyunda Kıskaç her zaman seçilebilir: ayna hakkı artık ön koşul değil (2026-12-12 tasarımı).
func test_kiskac_haksiz_secilebilir() -> void:
	for hak in [false, true]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 9
		var akis = load(BETIK).new(rng)
		var ayna := CifteKalkan.new()
		ayna.hak_var = hak
		akis.ayna_bagla(ayna)
		var kiskac := 0
		var saat := 0.0
		while saat < 400.0:
			for olay in akis.ilerle(ADIM, saat):
				if olay["tur"] == "kart" and olay["ad"] == "KISKAC":
					kiskac += 1
			saat += ADIM
		dogrula(kiskac > 0, "hak %s iken de Kıskaç seçilebilmeli, %d kez geldi" % [hak, kiskac])


# Kıskaç kartı ayna hakkını verir; saldırı bitince kullanılmamış hak silinir (2026-12-12 tasarımı).
func test_akis_kiskac_ayna_hakki() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var akis = load(BETIK).new(rng)
	var ayna := CifteKalkan.new()
	akis.ayna_bagla(ayna)
	akis.saldiri_kur(_tanim("KISKAC"), 60.0)
	dogrula(ayna.hak_var, "Kıskaç kartı açılınca ayna hakkı verilmeli")
	var guvenlik := 0
	while akis.asama != akis.Asama.SERBEST and guvenlik < 2000:
		akis.ilerle(ADIM, 60.0)
		guvenlik += 1
	dogrula(akis.asama == akis.Asama.SERBEST, "Kıskaç bitmeli, aşama %d" % akis.asama)
	dogrula(not ayna.hak_var, "Kıskaç bitince kullanılmamış ayna hakkı silinmeli")


# Kıskaç bitip başka bir saldırı seçildiğinde de kullanılmamış ayna hakkı silinir.
func test_baska_saldirida_kiskac_hakki_silinir() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var akis = load(BETIK).new(rng)
	var ayna := CifteKalkan.new()
	akis.ayna_bagla(ayna)
	akis.saldiri_kur(_tanim("KISKAC"), 60.0)
	dogrula(ayna.hak_var, "Kıskaç kartında hak verilmeli")
	akis.saldiri_kur(_tanim("YAGMUR"), 60.0)
	dogrula(not ayna.hak_var, "Kıskaç'tan çıkınca ayna hakkı silinmeli")


# Saldırı bittikten sonra serbest oklar aksa da saldırının kendi son ok varışı sıfırlanır (PLAN.md §23).
func test_saldiri_kalan_varis_serbest_oklari_beklemez() -> void:
	var akis = _akis()
	if akis == null:
		return
	if not akis.has_method("saldiri_kalan_varis"):
		dogrula(false, "SaldiriAkisi.saldiri_kalan_varis() yok")
		return
	akis.saldiri_kur(Saldirilar.bul("YAGMUR"), 0.0)
	var t := 0.0
	# Saldırı tamamlanıp SERBEST'e dönene kadar ilerlet.
	while akis.asama != akis.Asama.SERBEST and t < 20.0:
		akis.ilerle(ADIM, t)
		t += ADIM
	dogrula(akis.asama == akis.Asama.SERBEST, "Yağmur SERBEST'e dönmeli")
	dogrula(akis.saldiri_kalan_varis() > 0.0, "saldırının son oku henüz varmamış olmalı")
	# Serbest oklar doğmaya devam ederken saldırının kendi varışının sıfırlandığını gör.
	var serbest_ok := 0
	var bitti_serbestte := false
	for i in 120:
		var olaylar: Array = akis.ilerle(ADIM, t)
		serbest_ok += _say(olaylar, "uyari")
		t += ADIM
		if serbest_ok >= 1 and akis.kalan_varis() > 0.0 and akis.saldiri_kalan_varis() <= 0.0:
			bitti_serbestte = true
			break
	dogrula(bitti_serbestte, "serbest oklar yoldayken saldiri_kalan_varis() 0 olmalı (serbest_ok=%d)" % serbest_ok)


func test_ogretici_bekle_yoldaki_ok_bitene_dek_kart_vermez() -> void:
	var akis = _akis()
	if akis == null:
		return
	if akis.get("ogretici_bekle") == null:
		dogrula(false, "SaldiriAkisi.ogretici_bekle alanı yok")
		return
	akis.ogretici_bekle = func(_ad: String) -> bool: return true
	var t := 0.0
	# Serbest bölüm bitene kadar ilerlet (sonunda yolda en az bir ok olsun).
	while t < SaldiriAkisi.ILK_SERBEST - ADIM:
		akis.ilerle(ADIM, t)
		t += ADIM
	dogrula(akis.kalan_varis() > 0.0, "serbest bölüm sonunda yolda en az bir ok olmalı")
	var beklemede_kart := 0
	var beklemede_uyari := 0
	var kart_geldi := false
	var kart_gelince_kalan := -1.0
	for i in 200:
		var once_kalan: float = akis.kalan_varis()
		var olaylar: Array = akis.ilerle(ADIM, t)
		t += ADIM
		var kartlar := olaylar.filter(func(o): return o["tur"] == "kart")
		if not kartlar.is_empty():
			kart_geldi = true
			kart_gelince_kalan = once_kalan
			break
		if t >= SaldiriAkisi.ILK_SERBEST + ADIM:
			beklemede_uyari += _say(olaylar, "uyari")
			beklemede_kart += kartlar.size()
	dogrula(kart_geldi, "yoldaki oklar bitince kart gelmeli")
	dogrula(beklemede_uyari == 0, "bekleme boyunca yeni serbest ok doğmamalı, %d doğdu" % beklemede_uyari)
	dogrula(beklemede_kart == 0, "bekleme boyunca erken kart gelmemeli")
	dogrula(is_equal_approx(kart_gelince_kalan, 0.0), "kart yalnızca kalan_varis() 0 olunca gelmeli, %.3f idi" % kart_gelince_kalan)


func test_ogretici_bekle_yoksa_hemen_kart() -> void:
	var akis = _akis()
	if akis == null:
		return
	var t := 0.0
	var kart_ani := -1.0
	while t < SaldiriAkisi.ILK_SERBEST + 0.5:
		for olay in akis.ilerle(ADIM, t):
			if olay["tur"] == "kart":
				kart_ani = t
		t += ADIM
		if kart_ani >= 0.0:
			break
	dogrula(kart_ani >= 0.0 and kart_ani <= SaldiriAkisi.ILK_SERBEST + ADIM * 2.0,
		"ogretici_bekle yokken kart serbest süre biter bitmez gelmeli, %.2f" % kart_ani)


func test_ogretici_bekle_false_ise_beklemez() -> void:
	var akis = _akis()
	if akis == null:
		return
	if akis.get("ogretici_bekle") == null:
		dogrula(false, "SaldiriAkisi.ogretici_bekle alanı yok")
		return
	akis.ogretici_bekle = func(_ad: String) -> bool: return false
	var t := 0.0
	var kart_ani := -1.0
	while t < SaldiriAkisi.ILK_SERBEST + 0.5:
		for olay in akis.ilerle(ADIM, t):
			if olay["tur"] == "kart":
				kart_ani = t
		t += ADIM
		if kart_ani >= 0.0:
			break
	dogrula(kart_ani >= 0.0 and kart_ani <= SaldiriAkisi.ILK_SERBEST + ADIM * 2.0,
		"ogretici_bekle false dönerse hemen kart gelmeli, %.2f" % kart_ani)


func test_beklenen_saldiri_degismez() -> void:
	var akis = _akis()
	if akis == null:
		return
	if akis.get("ogretici_bekle") == null:
		dogrula(false, "SaldiriAkisi.ogretici_bekle alanı yok")
		return
	var sorulanlar: Array[String] = []
	akis.ogretici_bekle = func(ad: String) -> bool:
		sorulanlar.append(ad)
		return true
	var t := 0.0
	var kart_adi := ""
	for i in 400:
		for olay in akis.ilerle(ADIM, t):
			if olay["tur"] == "kart":
				kart_adi = olay["ad"]
		t += ADIM
		if kart_adi != "":
			break
	dogrula(sorulanlar.size() >= 2, "bekleme boyunca ogretici_bekle birden çok kez sorulmalı, %d" % sorulanlar.size())
	dogrula(kart_adi != "", "bekleme sonunda kart gelmeli")
	for ad in sorulanlar:
		dogrula(ad == kart_adi, "bekleme sırasında seçilen saldırı değişmemeli (%s != %s)" % [ad, kart_adi])


# Ulti nefesi (spec §6.4): uretim_durdu iken akış ok/kart üretmez, saati yine akar.
func test_uretim_durdu_ok_uretmez() -> void:
	var akis = _akis()
	if akis == null:
		return
	akis.uretim_durdu = true
	var t := 0.0
	var olay := 0
	while t < 10.0:
		olay += akis.ilerle(ADIM, t).size()
		t += ADIM
	dogrula(olay == 0, "üretim durmuşken hiç olay gelmemeli, %d geldi" % olay)
	akis.uretim_durdu = false
	var sonra := 0
	var t2 := 0.0
	while t2 < 10.0:
		sonra += akis.ilerle(ADIM, t + t2).size()
		t2 += ADIM
	dogrula(sonra > 0, "üretim yeniden açılınca olaylar gelmeli")

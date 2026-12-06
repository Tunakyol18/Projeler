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
			return tanim["adimlar"].size()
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

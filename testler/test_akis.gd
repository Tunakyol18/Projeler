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

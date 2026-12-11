extends TestTemel

# Görev 1: Saldırı akışına bölüm kancaları. Bölüm motorunun ihtiyaç duyduğu isteğe bağlı
# alanlar (kenar, duyuru_araligi, duyuru_serbest) ve SaldiriAkisi'nin zorunlu tanım / sabit
# serbest süre kancaları. Ana sonsuz oyunun varsayılan davranışı değişmemeli.

const BETIK := "res://scriptler/saldiri_akisi.gd"
const SALDIRI := "res://scriptler/saldiri.gd"
const ADIM := 0.05


func _rng(tohum: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	return rng


func _tanim(ad: String) -> Dictionary:
	return Saldirilar.bul(ad)


func _say(olaylar: Array, tur: String) -> int:
	return olaylar.filter(func(o): return o["tur"] == tur).size()


# "kenar": "dort" her adımda dört kenardan birini seçer; yazılmazsa bugünkü eksen davranışı
# (A tarafı ya da karşısı) sürer.
func test_kenar_dort_dort_yonu_kullanir() -> void:
	var s = load(SALDIRI)
	if s == null:
		dogrula(false, "Script bulunamadı: " + SALDIRI)
		return
	var dort_tanim: Dictionary = _tanim("PINGPONG").merged({"kenar": "dort", "adet": [5, 5]}, true)
	var rng := _rng(3)
	var gorulen := {}
	for i in 200:
		for adim in s.ac(dort_tanim, 0, true, rng):
			gorulen[adim["yon"]] = true
	dogrula(gorulen.size() == 4, "kenar=dort dört yönü de kullanmalı, görülen: %s" % [gorulen.keys()])
	for yon in [0, 1, 2, 3]:
		dogrula(gorulen.has(yon), "kenar=dort %d yönünü üretmeli" % yon)
	var eksen_tanim: Dictionary = _tanim("PINGPONG").merged({"adet": [5, 5]}, true)
	var rng2 := _rng(3)
	var eksen := {}
	for i in 200:
		for adim in s.ac(eksen_tanim, 0, true, rng2):
			eksen[adim["yon"]] = true
	dogrula(not eksen.has(1) and not eksen.has(3), "kenar yokken yalnızca eksen (0/2) gelmeli, görülen: %s" % [eksen.keys()])


# "duyuru_araligi" Ping-Pong ışıkları arasındaki süreyi değiştirir.
func test_duyuru_araligi() -> void:
	var akis = load(BETIK).new(_rng(1))
	if akis == null:
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var tanim: Dictionary = _tanim("PINGPONG").merged(
		{"kenar": "eksen", "adet": [4, 4], "duyuru_araligi": 0.28}, true)
	akis.saldiri_kur(tanim, 0.0)
	var anlar := []
	var t := 0.0
	for i in 400:
		var olaylar: Array = akis.ilerle(0.01, 0.0)
		for o in olaylar:
			if o["tur"] == "duyuru":
				anlar.append(t)
		t += 0.01
		if anlar.size() >= 4:
			break
	dogrula(anlar.size() == 4, "4 duyuru ışığı gelmeli, %d geldi" % anlar.size())
	for i in range(1, anlar.size()):
		var ara: float = anlar[i] - anlar[i - 1]
		dogrula(absf(ara - 0.28) <= 0.02, "duyuru ışıkları 0,28 sn arayla yanmalı, %.2f geldi" % ara)


# "duyuru_serbest": duyuru sürerken normal tekli oklar da gelir; kapalıyken duyuruda hiç ok yok.
func test_duyuru_serbest_tekli_ok_dogurur() -> void:
	for serbest in [true, false]:
		var akis = load(BETIK).new(_rng(5))
		if akis == null:
			dogrula(false, "Script bulunamadı: " + BETIK)
			return
		var tanim: Dictionary = _tanim("PINGPONG").merged({"kenar": "eksen", "adet": [6, 6]}, true)
		if serbest:
			tanim["duyuru_serbest"] = true
		akis.saldiri_kur(tanim, 0.0)
		var t := 0.0
		var duyuru := 0
		var uyari := 0
		for i in 600:
			var olaylar: Array = akis.ilerle(ADIM, 0.0)
			if akis.asama == akis.Asama.DUYURU:
				uyari += _say(olaylar, "uyari")
				duyuru += _say(olaylar, "duyuru")
			t += ADIM
			if duyuru > 0 and akis.asama != akis.Asama.DUYURU:
				break
		dogrula(duyuru > 0, "duyuru ışıkları gelmeli (serbest=%s)" % serbest)
		if serbest:
			dogrula(uyari >= 1, "duyuru_serbest açıkken duyuruda en az 1 tekli ok gelmeli, %d geldi" % uyari)
		else:
			dogrula(uyari == 0, "duyuru_serbest kapalıyken duyuruda ok gelmemeli, %d geldi" % uyari)


# duyuru_serbest ile gelen tekli oklar da adillik kuralına uyar (varış çakışması olmaz).
func test_duyuru_serbest_adil() -> void:
	var akis = load(BETIK).new(_rng(9))
	if akis == null:
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	var tanim: Dictionary = _tanim("PINGPONG").merged(
		{"kenar": "dort", "adet": [6, 6], "duyuru_serbest": true}, true)
	akis.saldiri_kur(tanim, 0.0)
	var varislar := []
	var duyuruda_uyari := 0
	var t := 0.0
	for i in 1000:
		var olaylar: Array = akis.ilerle(ADIM, 0.0)
		for o in olaylar:
			if o["tur"] != "uyari":
				continue
			if akis.asama == akis.Asama.DUYURU:
				duyuruda_uyari += 1
			var varis: float = t + SaldiriAkisi.UYARI_SURESI \
				+ Zorluk.varis_suresi(0.0) * o["sure"] * Arena.KALP_YOL_ORANI
			var gecikme: float = Saldiri.gereken_gecikme(varis, o["yon"], varislar)
			dogrula(gecikme <= 0.000001, "duyurudaki tekli ok adil olmalı (%.3f sn çakışma)" % gecikme)
			varislar.append({"an": varis, "yon": o["yon"]})
		t += ADIM
		if t > 2.0 and akis.asama == akis.Asama.SERBEST:
			break
	dogrula(duyuruda_uyari >= 1, "duyuru sürerken tekli ok gelmeli, %d geldi" % duyuruda_uyari)
	dogrula(varislar.size() >= 2, "duyuru_serbest akışında oklar gelmeli, %d geldi" % varislar.size())


# zorunlu_tanim boş değilse serbest bölüm sonunda Saldiri.sec yerine o kurulur.
func test_zorunlu_tanim_secilir() -> void:
	var akis = load(BETIK).new(_rng(4))
	if akis == null:
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	akis.zorunlu_tanim = _tanim("PINGPONG")
	akis.serbest_baslat(1.0)
	var t := 0.0
	var kartlar := 0
	while t < 30.0:
		for o in akis.ilerle(ADIM, t):
			if o["tur"] == "kart":
				kartlar += 1
				dogrula(o["ad"] == "PINGPONG", "zorunlu tanım PINGPONG olmalı, %s geldi" % o["ad"])
		t += ADIM
	dogrula(kartlar >= 2, "30 sn içinde en az 2 kart gelmeli, %d geldi" % kartlar)


# serbest_sabit >= 0 ise saldırı bitince serbest süre ona eşitlenir.
func test_serbest_sabit() -> void:
	var akis = load(BETIK).new(_rng(2))
	if akis == null:
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	akis.zorunlu_tanim = _tanim("PINGPONG")
	akis.serbest_sabit = 2.0
	akis.serbest_baslat(2.0)
	var t := 0.0
	var kart_anlari := []
	while t < 40.0 and kart_anlari.size() < 2:
		for o in akis.ilerle(ADIM, t):
			if o["tur"] == "kart":
				kart_anlari.append(t)
		t += ADIM
	dogrula(kart_anlari.size() == 2, "40 sn içinde 2 kart gelmeli, %d geldi" % kart_anlari.size())
	if kart_anlari.size() == 2:
		var ara: float = kart_anlari[1] - kart_anlari[0]
		dogrula(ara < 9.0, "saldırı sonrası serbest boşluk 2,0 sn olmalı; kartlar arası %.2f sn" % ara)


# Yeni alanlara hiç dokunulmayan akış ile varsayılanları açıkça atanan akış birebir aynı olmalı.
func test_varsayilanlar_ana_oyunu_degistirmez() -> void:
	var a = load(BETIK).new(_rng(7))
	var b = load(BETIK).new(_rng(7))
	if a == null or b == null:
		dogrula(false, "Script bulunamadı: " + BETIK)
		return
	b.zorunlu_tanim = {}
	b.serbest_sabit = -1.0
	var olaylar_a := []
	var olaylar_b := []
	var t := 0.0
	while t < 120.0:
		olaylar_a.append_array(a.ilerle(ADIM, t))
		olaylar_b.append_array(b.ilerle(ADIM, t))
		t += ADIM
	dogrula(olaylar_a.size() == olaylar_b.size(), "olay sayısı aynı olmalı (%d / %d)" % [olaylar_a.size(), olaylar_b.size()])
	for i in mini(olaylar_a.size(), olaylar_b.size()):
		dogrula(str(olaylar_a[i]) == str(olaylar_b[i]),
			"%d. olay aynı olmalı: %s / %s" % [i, olaylar_a[i], olaylar_b[i]])

class_name Saldiri

# Saldırı tanımlarını somut ok yönlerine açar, oklar arasındaki bekleme süresini adillik
# sınırıyla hesaplar ve havuzdan saldırı seçer. Düğümden bağımsızdır (testli).

const ASGARI_FARKLI_YON := 0.25
const ASGARI_AYNI_YON := 0.12
const ASGARI_MAVI_BOSLUK: float = 0.35


# Saldırının t. saniyedeki hali: "haller"den t'ye ulaşılmış en sonuncusu tanımın üstüne yazılır.
static func hal(tanim: Dictionary, t: float) -> Dictionary:
	var sonuc := tanim
	for h in tanim.get("haller", []):
		if t >= h["den"]:
			sonuc = tanim.merged(h, true)
	return sonuc


# 500. sn sonrasında sonsuz modda her saldırı gelişinde yeni varyant üretir (bölüm üreticilerini
# kullanır; bölüm modunda cesitli_den silindiği için davranış değişmez).
static func varyant(tanim: Dictionary, t: float, rng: RandomNumberGenerator) -> Dictionary:
	if not tanim.has("cesitli_den") or t < float(tanim["cesitli_den"]):
		return tanim
	match String(tanim.get("ad", "")):
		"PINGPONG":
			var p: Dictionary = Saldirilar.PINGPONG_500
			var ek: Dictionary = BolumTablolari._pingpong(String(p["kenar"]), int(p["adet"][0]), int(p["adet"][1]), float(p["duyuru"]))
			return tanim.merged(ek, true)
		"GIRDAP":
			var g: Dictionary = Saldirilar.GIRDAP_500
			var sayi: int = rng.randi_range(int(g["adet"][0]), int(g["adet"][1]))
			var ara: float = snappedf(rng.randf_range(float(g["ara"][0]), float(g["ara"][1])), 0.01)
			var sure: float = snappedf(rng.randf_range(float(g["sure"][0]), float(g["sure"][1])), 0.05)
			# Yalnızca tek yönlü ("sag") desen üretilir; saat_yonu ac() içinde saldırı boyunca sabit döner.
			return tanim.merged(BolumTablolari._girdap(sayi, ara, sure, "sag"), true)
		"ALDATMACA":
			var a: Dictionary = Saldirilar.ALDATMACA_500
			var tur: int = rng.randi_range(int(a["tur"][0]), int(a["tur"][1]))
			var hizli: int = rng.randi_range(int(a["hizli"][0]), int(a["hizli"][1]))
			var ara: float = snappedf(rng.randf_range(float(a["ara"][0]), float(a["ara"][1])), 0.01)
			var yavas: float = snappedf(rng.randf_range(float(a["yavas"][0]), float(a["yavas"][1])), 0.05)
			return tanim.merged(BolumTablolari._aldatmaca(tur, hizli, ara, yavas, rng), true)
		"BUMERANG":
			var bm: Dictionary = Saldirilar.BUMERANG_500
			var hizli_sayi: int = rng.randi_range(int(bm["hizli"][0]), int(bm["hizli"][1]))
			return tanim.merged({ "bumerang_kalip": { "hizli_sayi": hizli_sayi, "saat_yonu_sabit": false } }, true)
	return tanim


# Göreli yönleri A tarafı ve dönüş yönüne göre gerçek yönlere çevirir.
# Yon değerleri saat yönünde sıralı olduğundan (üst, sağ, alt, sol) "bir sonraki" = +1.
static func ac(tanim: Dictionary, a_tarafi: int, saat_yonu: bool, rng: RandomNumberGenerator) -> Array:
	if tanim.has("bumerang_kalip"):
		return _bumerang_adimlari(tanim["bumerang_kalip"], a_tarafi, saat_yonu, bool(tanim.get("yalanci_sari", true)))
	var sonuc := []
	var adimlar: Array = _saganaklar(tanim["saganak"], rng) if tanim.has("saganak") else tanim["adimlar"]
	if tanim.has("adet"):
		adimlar = adimlar.slice(0, rng.randi_range(tanim["adet"][0], tanim["adet"][1]))
	var yalanci_sari: bool = tanim.get("yalanci_sari", false)
	var isirik: bool = tanim.get("isirik", false)
	var bumerang: bool = bool(tanim.get("bumerang", false)) and not isirik
	var duyuru: bool = tanim.get("duyuru", false)
	# Bölüm tabloları "kenar": "dort" ile her adımı dört kenardan rastgele seçtirir; göreli
	# yön yok sayılır. Alan yoksa ya da "eksen" ise bugünkü davranış sürer.
	var dort_kenar: bool = String(tanim.get("kenar", "eksen")) == "dort"
	for i in adimlar.size():
		var adim: Array = adimlar[i]
		var goreli: int = adim[0]
		var yon: int
		if dort_kenar:
			yon = rng.randi_range(0, 3)
		elif goreli == Saldirilar.RASTGELE:
			yon = rng.randi_range(0, 3)
		elif goreli == Saldirilar.EKSEN:
			yon = (a_tarafi + 2 * rng.randi_range(0, 1)) % 4
		else:
			var kayma := goreli if saat_yonu else (4 - goreli) % 4
			yon = (a_tarafi + kayma) % 4
		var sure := float(adim[2]) if adim.size() > 2 else 1.0
		var yol_sapma := _yol_ve_sapma(tanim.get("yol", OkYolu.DUZ), saat_yonu, rng, isirik)
		sonuc.append({
			"yon": yon, "carpan": float(adim[1]), "sure": sure, "yol": yol_sapma[0],
			"sapma": yol_sapma[1], "yalanci": yalanci_sari and (sure > 1.0 or bumerang), "aldatmaca": yalanci_sari,
			"capa": adim[3] if adim.size() > 3 else null, "isirik": isirik, "bumerang": bumerang,
		})
		if isirik:  # Eş ok karşıdan, tam 90° dik eksende karşılıklı.
			sonuc[-1]["karsi"] = (yon + 2) % 4
	if duyuru and sonuc.size() >= 2:
		var ilk_yon: int = sonuc[0]["yon"]
		var hepsi_ayni: bool = true
		for adim_soz: Dictionary in sonuc:
			if adim_soz["yon"] != ilk_yon:
				hepsi_ayni = false
				break
		if hepsi_ayni:
			var degisecek: int = rng.randi_range(0, sonuc.size() - 1)
			sonuc[degisecek]["yon"] = (ilk_yon + 2) % 4
	if duyuru:
		for adim_soz: Dictionary in sonuc:
			adim_soz["pingpong_ses"] = "ping" if adim_soz["yon"] == a_tarafi else "pong"
	return sonuc


# Sağanaklı saldırının adımları: her sağanak bir öncekinden farklı rastgele bir taraftan
# boyut[0]–boyut[1] ok; sağanak içi "ici", sağanağın son okundan sonra "arasi" bekleme çarpanı.
static func _saganaklar(saganak: Dictionary, rng: RandomNumberGenerator) -> Array:
	var adimlar := []
	var onceki := -1
	for i in saganak["sayi"]:
		var taraf := rng.randi_range(0, 3)
		while taraf == onceki:
			taraf = rng.randi_range(0, 3)
		onceki = taraf
		var boyut := rng.randi_range(saganak["boyut"][0], saganak["boyut"][1])
		for n in boyut:
			adimlar.append([taraf, saganak["arasi"] if n == boyut - 1 else saganak["ici"]])
	return adimlar


# Bumerang saldırısı: 1. turda 4 kenardan rüzgarlı bumerang, 2. turda sırayla her kenardan
# bumerangı sollayan hızlı düz oklar. 250–500'de saat yönü sabit ve 2 hızlı ok; 500+'da yön ve adet rastgele.
static func _bumerang_adimlari(kalip: Dictionary, a_tarafi: int, saat_yonu: bool, yalanci_sari: bool) -> Array:
	var yon_saat: bool = true if bool(kalip.get("saat_yonu_sabit", false)) else saat_yonu
	var hizli_sayi: int = int(kalip.get("hizli_sayi", 2))
	var sonuc: Array = []
	var kenarlar: Array[int] = []
	for i in 4:
		var kayma: int = i if yon_saat else (4 - i) % 4
		kenarlar.append((a_tarafi + kayma) % 4)
	for i in 4:
		sonuc.append({
			"yon": kenarlar[i], "carpan": Bumerang.TUR1_ARA_CARPAN, "sure": 1.0,
			"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": yalanci_sari, "aldatmaca": yalanci_sari,
			"capa": null, "isirik": false, "bumerang": true, "bumerang_sira": i,
		})
	for i in 4:
		for k in hizli_sayi:
			sonuc.append({
				"yon": kenarlar[i], "carpan": Bumerang.HIZLI_ARA_CARPAN, "sure": Bumerang.HIZLI_SURE_CARPANI,
				"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false, "aldatmaca": yalanci_sari,
				"capa": null, "isirik": false, "bumerang": false, "bumerang_hizli": [i, k],
			})
	return sonuc


# Yolu yazılmamış ok 0 ile ±ACILI_HAFIF arası rastgele açıyla gelir: aynı kenardan, farklı
# doğrultudan. [yol, sapma] döner. Serbest oklar da bunu kullanır.
static func hafif_acili(rng: RandomNumberGenerator) -> Array:
	return [OkYolu.ACILI, rng.randf_range(-OkYolu.ACILI_HAFIF, OkYolu.ACILI_HAFIF)]


static func _yol_ve_sapma(yol: int, saat_yonu: bool, rng: RandomNumberGenerator, tam_duz: bool = false) -> Array:
	if tam_duz:
		return [OkYolu.DUZ, 0.0]
	if yol == OkYolu.DUZ:
		return hafif_acili(rng)
	return [yol, _sapma(yol, saat_yonu, rng)]


# Açılı ok her seferinde rastgele bir açıdan; sarmal ok saldırının dönüş yönünde yarım tur
# (ekranda y aşağı olduğundan artan açı saat yönüdür: -PI → 0).
static func _sapma(yol: int, saat_yonu: bool, rng: RandomNumberGenerator) -> float:
	match yol:
		OkYolu.ACILI:
			return rng.randf_range(-OkYolu.ACILI_AZAMI, OkYolu.ACILI_AZAMI)
		OkYolu.SARMAL:
			return -PI if saat_yonu else PI
	return 0.0


# Yeni okun kalbe varışı, yoldaki okların varışlarından biriyle sınır altında yakınsa
# varışı ileri iterek (hiç geri çekmeden) çakışma kalmayana kadar tekrarlar; toplam
# gereken ertelemeyi döner. varislar: [{ "an": float, "yon": int }, ...]
static func gereken_gecikme(varis: float, yon: int, varislar: Array, mavi: bool = false) -> float:
	var yeni := varis
	var degisti := true
	while degisti:
		degisti = false
		for v in varislar:
			var sinir: float = ASGARI_MAVI_BOSLUK if (mavi or bool(v.get("mavi", false))) else (ASGARI_AYNI_YON if v["yon"] == yon else ASGARI_FARKLI_YON)
			if absf(yeni - v["an"]) < sinir - 0.000001:
				yeni = v["an"] + sinir
				degisti = true
	return yeni - varis


static func bekleme(carpan: float, aralik: float, onceki_yon: int, yeni_yon: int) -> float:
	var sinir := ASGARI_AYNI_YON if onceki_yon == yeni_yon else ASGARI_FARKLI_YON
	return maxf(carpan * aralik, sinir)


# t. saniyede gelebilecek saldırılar. Ayna şartlı olanlar (Kıskaç) yalnızca ayna kalkanı hakkı
# varken.
static func havuz(t: float, ayna_var := false) -> Array:
	return Saldirilar.LISTE.filter(func(tanim):
		return tanim["giris"] <= t and (ayna_var or not tanim.get("ayna_sart", false)))


# Havuzdan ağırlığına göre rastgele bir saldırı; birden fazla aday varsa bir öncekiyle
# aynısını seçmez.
static func sec(t: float, onceki_ad: String, rng: RandomNumberGenerator, ayna_var := false) -> Dictionary:
	var adaylar := havuz(t, ayna_var)
	if adaylar.size() > 1:
		adaylar = adaylar.filter(func(tanim): return tanim["ad"] != onceki_ad)
	var toplam := 0.0
	for tanim in adaylar:
		toplam += float(hal(tanim, t).get("agirlik", 1.0))
	var cekilis := rng.randf() * toplam
	for tanim in adaylar:
		cekilis -= float(hal(tanim, t).get("agirlik", 1.0))
		if cekilis < 0.0:
			return tanim
	return adaylar[-1]

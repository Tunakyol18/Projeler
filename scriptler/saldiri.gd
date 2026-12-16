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
			return tanim.merged({ "bumerang_figur_sayisi": Saldirilar.BUMERANG_500["figur"] }, true)
	return tanim


# Göreli yönleri A tarafı ve dönüş yönüne göre gerçek yönlere çevirir.
# Yon değerleri saat yönünde sıralı olduğundan (üst, sağ, alt, sol) "bir sonraki" = +1.
static func ac(tanim: Dictionary, a_tarafi: int, saat_yonu: bool, rng: RandomNumberGenerator) -> Array:
	if tanim.has("bumerang_figur_sayisi") or tanim.has("bumerang_sira"):
		return _bumerang_figurler(tanim, a_tarafi, saat_yonu, rng)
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


# Bumerang figürleri (A Çağrı/cevap, B Örgü, C Yankı). 250–500: 2–3 figür; 500+: 3–4 figür.
# Bölüm tablosu isteğe bağlı "bumerang_sira", "bumerang_figurler" ve "bumerang_aralik_carpani" verebilir.
static func _bumerang_figurler(tanim: Dictionary, a_tarafi: int, saat_yonu: bool, rng: RandomNumberGenerator) -> Array:
	var sabit_sira: Array = tanim.get("bumerang_sira", [])
	var figurler: Array[String] = []
	for f in tanim.get("bumerang_figurler", ["A", "B", "C"]):
		figurler.append(String(f))
	if figurler.is_empty():
		figurler = ["A", "B", "C"]
	var aralik_carpani: float = clampf(float(tanim.get("bumerang_aralik_carpani", 1.0)), 0.7, 1.5)
	var adet: int = sabit_sira.size() if not sabit_sira.is_empty() else rng.randi_range(
		int(tanim["bumerang_figur_sayisi"][0]), int(tanim["bumerang_figur_sayisi"][1]))
	var sonuc: Array = []
	var onceki_figur := ""
	var son_bumerang_indis := -1
	for f_no in adet:
		var fig: String
		if not sabit_sira.is_empty():
			fig = String(sabit_sira[f_no])
		else:
			var secenekler: Array[String] = figurler.filter(func(f: String) -> bool: return f != onceki_figur)
			if secenekler.is_empty():
				secenekler = figurler
			fig = secenekler[rng.randi_range(0, secenekler.size() - 1)]
		onceki_figur = fig
		var bas_kenar: int = a_tarafi if f_no == 0 else rng.randi_range(0, 3)
		var yon_saat: bool = saat_yonu if f_no == 0 else (rng.randi_range(0, 1) == 0)
		var y0: int = bas_kenar
		var y1: int = (bas_kenar + (1 if yon_saat else 3)) % 4
		var y2: int = (bas_kenar + 2) % 4
		var y3: int = (bas_kenar + (3 if yon_saat else 1)) % 4
		var taban: int = sonuc.size()
		# Hibrit (2026-12-15): yeni figür, önceki figürün son bumerangı hâlâ gidip gelirken başlar.
		var bas_zaman: Dictionary = {} if son_bumerang_indis < 0 else {
			"tur": "orta", "ref": son_bumerang_indis,
		}
		match fig:
			"A":  # Çağrı/cevap: y0(B) → y1(düz) → y2(B) → y0 döner → y3(düz) → y2 döner (iç içe).
				sonuc.append(_bumerang_adimi(y0, true, fig, f_no, bas_zaman))
				sonuc.append(_bumerang_adimi(y1, false, fig, f_no, { "tur": "orta", "ref": taban }))
				sonuc.append(_bumerang_adimi(y2, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.HIBRIT_ARASI * aralik_carpani }))
				sonuc.append(_bumerang_adimi(y3, false, fig, f_no, { "tur": "orta", "ref": taban + 2 }))
				son_bumerang_indis = taban + 2
			"B":  # Örgü: y0, y2, y1, y3 bumerangları art arda; dönüşler aynı sırayla iç içe.
				sonuc.append(_bumerang_adimi(y0, true, fig, f_no, bas_zaman))
				sonuc.append(_bumerang_adimi(y2, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.ORGU_ARASI * aralik_carpani }))
				sonuc.append(_bumerang_adimi(y1, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.ORGU_ARASI * aralik_carpani }))
				sonuc.append(_bumerang_adimi(y3, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.ORGU_ARASI * aralik_carpani }))
				son_bumerang_indis = taban + 3
			"C":  # Yankı: y0(B), y0(B); onlar yoldayken yan kenar y1(B), y1(B).
				sonuc.append(_bumerang_adimi(y0, true, fig, f_no, bas_zaman))
				sonuc.append(_bumerang_adimi(y0, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.YANKI_ARASI * aralik_carpani }))
				sonuc.append(_bumerang_adimi(y1, true, fig, f_no, { "tur": "orta", "ref": taban }))
				sonuc.append(_bumerang_adimi(y1, true, fig, f_no, { "tur": "aralik", "sure": Bumerang.YANKI_ARASI * aralik_carpani }))
				son_bumerang_indis = taban + 3
	return sonuc


static func _bumerang_adimi(yon: int, bumerang_mi: bool, fig: String, figur_no: int, zaman: Dictionary) -> Dictionary:
	return {
		"yon": yon, "carpan": Bumerang.FIGUR_CARPAN, "sure": 1.0,
		"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false, "aldatmaca": false,
		"capa": null, "isirik": false, "bumerang": bumerang_mi,
		"figur": fig, "figur_no": figur_no, "bumerang_zaman": zaman,
	}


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


# t. saniyede gelebilecek saldırılar (Saldirilar.AGIRLIK_KADEMELERI'nden okunur).
# Ağırlığı olmayan/0 olan saldırı havuzda yoktur; ayna şartlı olanlar (Kıskaç) yalnızca hak varken.
static func havuz(t: float, ayna_var := false) -> Array:
	var oranlar: Dictionary = Saldirilar.kademe_agirliklari(t)
	return Saldirilar.LISTE.filter(func(tanim):
		return float(oranlar.get(tanim["ad"], 0.0)) > 0.0 and (ayna_var or not tanim.get("ayna_sart", false)))


# Havuzdan ağırlığına göre rastgele bir saldırı; birden fazla aday varsa bir öncekiyle
# aynısını seçmez.
static func sec(t: float, onceki_ad: String, rng: RandomNumberGenerator, ayna_var := false) -> Dictionary:
	var adaylar := havuz(t, ayna_var)
	if adaylar.size() > 1:
		adaylar = adaylar.filter(func(tanim): return tanim["ad"] != onceki_ad)
	var oranlar: Dictionary = Saldirilar.kademe_agirliklari(t)
	var toplam := 0.0
	for tanim in adaylar:
		toplam += float(oranlar.get(tanim["ad"], 0.0))
	var cekilis := rng.randf() * toplam
	for tanim in adaylar:
		cekilis -= float(oranlar.get(tanim["ad"], 0.0))
		if cekilis < 0.0:
			return tanim
	return adaylar[-1]

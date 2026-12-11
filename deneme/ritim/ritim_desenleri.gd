class_name RitimDesenleri
extends RefCounted

# Saldırı başına cümle desenleri: seçilmiş ok yuvalarını (zaman + güç + cümle no)
# yönlü oklara çevirir. Karar vermez, yalnızca deseni üretir; tekrarlar ve adillik
# RitimKoreografi'de. Tüm sayılar burada ya da RitimKoreografi'nin const bloğunda.
#
# Dönen sözlük: { "oklar": [{t, yon, yol, sapma, isirik, cift, yalanci, aldatmaca,
# pingpong_ses, varis_carpani}], "duyurular": [{t, yon, a}], "ayna": [t] }

const YON_SAYISI := 4
const FIRTINA_GRUP_EN_COK := 4
const YAGMUR_SAPMA_ORANI := 0.5   # OkYolu.ACILI_AZAMI'nin yarısı
const SARMAL_SAPMA := 0.1745      # ~10° (Girdap'ın yolu)
const GUCLU_VURGU := 0.7          # Kıskaç: ölçü başında bu güçte ısırık


static func desen(saldiri: String, slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	match saldiri:
		"YAGMUR":
			return _yagmur(slotlar, baglam)
		"FIRTINA":
			return _firtina(slotlar, baglam)
		"PINGPONG":
			return _pingpong(slotlar, baglam)
		"GIRDAP":
			return _girdap(slotlar, baglam)
		"ALDATMACA":
			return _aldatmaca(slotlar, baglam)
		"KISKAC":
			return _kiskac(slotlar, baglam)
		"KUSATMA":
			return _kusatma(slotlar, baglam)
	return {"oklar": [], "duyurular": [], "ayna": []}


static func _ok(t: float, yon: int) -> Dictionary:
	return {
		"t": t,
		"yon": posmod(yon, YON_SAYISI),
		"yol": OkYolu.DUZ,
		"sapma": 0.0,
		"isirik": false,
		"cift": -1,
		"yalanci": false,
		"aldatmaca": false,
		"pingpong_ses": "",
		"varis_carpani": 1.0,
	}


# Yağmur: cümle boyunca tek yön, her cümlede saat yönünde bir sonraki; sapma sabit.
static func _yagmur(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var rng: RandomNumberGenerator = baglam["rng"]
	var yon_bas := int(baglam["yon_bas"])
	var son_cumle := -999
	var adim := 0
	var yon := yon_bas
	var sapma := 0.0
	for s in slotlar:
		var cumle := int(s["cumle"])
		if cumle != son_cumle:
			son_cumle = cumle
			yon = posmod(yon_bas + adim, YON_SAYISI)
			adim += 1
			sapma = OkYolu.ACILI_AZAMI * YAGMUR_SAPMA_ORANI
			if rng.randi_range(0, 1) == 0:
				sapma = -sapma
		var ok := _ok(float(s["t"]), yon)
		ok["yol"] = OkYolu.ACILI
		ok["sapma"] = sapma
		oklar.append(ok)
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Fırtına: 2–4 oklu gruplar; sınırlar en büyük zaman boşlukları; her grup başka yön.
static func _firtina(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var yon_bas := int(baglam["yon_bas"])
	var grup_no := 0
	for cumle_grup in _cumle_gruplari(slotlar):
		for buyuk in _cumle_gruplari_bol(cumle_grup):
			for parca in _dortluklere_bol(buyuk):
				var yon := posmod(yon_bas + grup_no, YON_SAYISI)
				for s in parca:
					oklar.append(_ok(float(s["t"]), yon))
				grup_no += 1
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Ping-Pong: cümlenin ilk yarısında ışıklar (A/B dönüşümlü), ikinci yarısında aynı
# sırayla oklar. Işık ve ok sayısı eşit; tek kalan yuva kullanılmaz.
static func _pingpong(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var duyurular: Array[Dictionary] = []
	var yon_bas := int(baglam["yon_bas"])
	var cumleler := _cumle_gruplari(slotlar)
	for grup_ham in cumleler:
		var grup: Array = grup_ham
		var n := grup.size()
		var yarim := n / 2
		if yarim <= 0:
			continue
		var cumle := int(grup[0]["cumle"])
		for i in yarim:
			var a: bool = i % 2 == 0
			var yon := posmod(yon_bas + cumle + (0 if a else 2), YON_SAYISI)
			duyurular.append({"t": float(grup[i]["t"]), "yon": yon, "a": a})
			var ok := _ok(float(grup[yarim + i]["t"]), yon)
			ok["pingpong_ses"] = "ping" if a else "pong"
			oklar.append(ok)
	return {"oklar": oklar, "duyurular": duyurular, "ayna": []}


# Girdap: her okta saat yönünde bir tur, sarmal yolla.
static func _girdap(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var yon_bas := int(baglam["yon_bas"])
	var k := 0
	for s in slotlar:
		var ok := _ok(float(s["t"]), yon_bas + k)
		ok["yol"] = OkYolu.SARMAL
		ok["sapma"] = SARMAL_SAPMA if k % 2 == 0 else -SARMAL_SAPMA
		oklar.append(ok)
		k += 1
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Kuşatma: dört yön sırayla, uçuş ×1,5 (çarpan RitimKoreografi'de uygulanır).
static func _kusatma(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var yon_bas := int(baglam["yon_bas"])
	var k := 0
	for s in slotlar:
		var ok := _ok(float(s["t"]), yon_bas + k)
		ok["varis_carpani"] = RitimKoreografi.KUSATMA_VARIS
		oklar.append(ok)
		k += 1
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Aldatmaca: her ölçüde ölçünün son vuruşuna yavaş (uçuş ×3,2) yalancı ok;
# arada hızlı beyaz oklar (aldatmaca) ondan önce varır.
static func _aldatmaca(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var bas := float(baglam["bolum_bas"])
	var bit := float(baglam["bolum_bit"])
	var olcu := float(baglam["olcu_suresi"])
	var vurus := float(baglam["vurus_suresi"])
	var yon_bas := int(baglam["yon_bas"])
	var izgara: PackedFloat64Array = baglam.get("izgara", PackedFloat64Array())
	# Ölçüler gerçek ölçü başlarından; yoksa sabit adımdan.
	var baslangiclar: Array[float] = [bas]
	for d in baglam.get("olcu_baslari", []):
		var x := float(d)
		if x > bas + 0.1 and x < bit - 0.1:
			baslangiclar.append(x)
	baslangiclar.sort()
	var olcu_no := 0
	if baslangiclar.size() <= 1:
		var m := bas
		while m < bit - 0.01 and olcu > 0.01:
			_aldatmaca_olcusu(oklar, slotlar, m, minf(m + olcu, bit), vurus, yon_bas, olcu_no, izgara)
			m += olcu
			olcu_no += 1
	else:
		for i in baslangiclar.size():
			var m := baslangiclar[i]
			var sonraki := bit if i + 1 >= baslangiclar.size() else baslangiclar[i + 1]
			_aldatmaca_olcusu(oklar, slotlar, m, sonraki, vurus, yon_bas, olcu_no, izgara)
			olcu_no += 1
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Bir ölçünün son vuruşuna yavaş yalancı oku, öncesine hızlı okları koyar.
static func _aldatmaca_olcusu(
	oklar: Array[Dictionary], slotlar: Array[Dictionary], m: float, sonraki: float, vurus: float,
	yon_bas: int, olcu_no: int, izgara: PackedFloat64Array
) -> void:
	var son := sonraki - vurus
	if not izgara.is_empty():
		# Ölçü sonu vuruşu ızgaraya otursun (bölüm sınırı tam vuruş olmayabilir).
		son = RitimKoreografi._en_yakin(izgara, son)
	if son <= m + 0.1:
		return
	var k := 0
	for s in slotlar:
		var t := float(s["t"])
		if t < m - 0.001 or t >= son - 0.05:
			continue
		if absf(t - son) < RitimKoreografi.ASGARI_BOSLUK:
			continue
		var ok := _ok(t, yon_bas + olcu_no + 1 + k)
		ok["aldatmaca"] = true
		oklar.append(ok)
		k += 1
	var yavas := _ok(son, yon_bas + olcu_no)
	yavas["yalanci"] = true
	yavas["aldatmaca"] = true
	yavas["varis_carpani"] = RitimKoreografi.ALDATMACA_VARIS
	oklar.append(yavas)


# Kıskaç: ölçü başı + güçlü yuvada zıt yönden ısırık çifti; ilk ısırık 1 ölçü sonra;
# ayna süresinde en çok AZAMI_BLOK ısırık, sonra yeni ayna hakkı + 1 ölçü boşluk.
static func _kiskac(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var ayna: Array[float] = []
	var bas := float(baglam["bolum_bas"])
	var olcu := float(baglam["olcu_suresi"])
	var yon_bas := int(baglam["yon_bas"])
	ayna.append(bas)
	var son_ayna := bas
	var isirik_sayisi := 0
	var cift := 0
	var k := 0
	var onceki_yon := -1
	var onceki_zaman := -1000.0
	var esik := GUCLU_VURGU
	var en_iyi := 0.0
	var ikinci := 0.0
	for s in slotlar:
		if bool(s["olcu"]):
			var g := float(s["guc"])
			if g > en_iyi:
				ikinci = en_iyi
				en_iyi = g
			elif g > ikinci:
				ikinci = g
	if en_iyi < GUCLU_VURGU and ikinci > 0.0:
		# Ölçü başları 0,7'ye ulaşmıyorsa (vurgu ölçeği düşük şarkı) en güçlü iki ölçü
		# başını yeterli say: Kıskaç adı boş kalmasın. (uygulayıcı)
		esik = maxf(0.5, ikinci)
	# İlk ısırık bölüm başından en az bir ölçü sonra: gerçek ölçü başını kullan.
	var ilk_bite := bas + olcu
	for d in baglam.get("olcu_baslari", []):
		var x := float(d)
		if x >= bas + 0.75 * olcu:
			ilk_bite = x
			break
	for s in slotlar:
		var t := float(s["t"])
		var guclu := bool(s["olcu"]) and float(s["guc"]) >= esik - 0.0001
		var yon := posmod(yon_bas + k, YON_SAYISI)
		k += 1
		if guclu and t >= ilk_bite - 0.001:
			var asildi := t - son_ayna >= CifteKalkan.SURE - 0.001 \
				or isirik_sayisi >= CifteKalkan.AZAMI_BLOK
			if asildi:
				if t - son_ayna >= olcu - 0.001:
					son_ayna = t
					ayna.append(t)
					isirik_sayisi = 0
					continue
			if onceki_yon >= 0 and t - onceki_zaman < RitimKoreografi.TERS_BOSLUK:
				yon = posmod(onceki_yon + 1, YON_SAYISI)
			var a := _ok(t, yon)
			a["isirik"] = true
			a["cift"] = cift
			var b := _ok(t, Yon.ters(yon))
			b["isirik"] = true
			b["cift"] = cift
			oklar.append(a)
			oklar.append(b)
			cift += 1
			isirik_sayisi += 1
			onceki_yon = int(b["yon"])
			onceki_zaman = t
		else:
			if onceki_yon >= 0 and t - onceki_zaman < RitimKoreografi.TERS_BOSLUK \
				and yon == Yon.ters(onceki_yon):
				yon = posmod(onceki_yon + 1, YON_SAYISI)
			oklar.append(_ok(t, yon))
			onceki_yon = yon
			onceki_zaman = t
	return {"oklar": oklar, "duyurular": [], "ayna": ayna}


# Cümleye göre gruplar (slotlar zaten zamana göre sıralı).
static func _cumle_gruplari(slotlar: Array[Dictionary]) -> Array:
	var gruplar := []
	var grup: Array = []
	var son := -999
	for s in slotlar:
		var c := int(s["cumle"])
		if c != son and not grup.is_empty():
			gruplar.append(grup)
			grup = []
		son = c
		grup.append(s)
	if not grup.is_empty():
		gruplar.append(grup)
	return gruplar


# Bir cümledeki slotları en büyük boşluklardan 2–4 oklu gruplara böler.
static func _cumle_gruplari_bol(grup: Array) -> Array:
	var n := grup.size()
	if n <= FIRTINA_GRUP_EN_COK:
		return [grup]
	var istenen := maxi(1, int(round(float(n) / 3.0)))
	var sinir_sayisi := mini(istenen - 1, n - 1)
	var bosluklar: Array[Dictionary] = []
	for i in range(1, n):
		bosluklar.append({"i": i, "bosluk": float(grup[i]["t"]) - float(grup[i - 1]["t"])})
	bosluklar.sort_custom(_bosluk_sirala)
	var sinirlar: Array[int] = []
	for i in mini(sinir_sayisi, bosluklar.size()):
		sinirlar.append(int(bosluklar[i]["i"]))
	sinirlar.sort()
	var sonuc := []
	var bas := 0
	for sinir in sinirlar:
		if sinir > bas:
			sonuc.append(grup.slice(bas, sinir))
		bas = sinir
	if bas < n:
		sonuc.append(grup.slice(bas, n))
	return sonuc


static func _dortluklere_bol(grup: Array) -> Array:
	if grup.size() <= FIRTINA_GRUP_EN_COK:
		return [grup]
	var sonuc := []
	var i := 0
	while i < grup.size():
		sonuc.append(grup.slice(i, mini(i + FIRTINA_GRUP_EN_COK, grup.size())))
		i += FIRTINA_GRUP_EN_COK
	return sonuc


static func _bosluk_sirala(a: Dictionary, b: Dictionary) -> bool:
	if is_equal_approx(float(a["bosluk"]), float(b["bosluk"])):
		return int(a["i"]) < int(b["i"])
	return float(a["bosluk"]) > float(b["bosluk"])

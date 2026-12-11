class_name RitimDesenleri
extends RefCounted

# Saldırı başına cümle desenleri: seçilmiş ok yuvalarını (zaman + güç + cümle no)
# yönlü oklara çevirir. Karar vermez, yalnızca deseni üretir; tekrarlar ve adillik
# RitimKoreografi'de. Tüm sayılar burada ya da RitimKoreografi'nin const bloğunda.
#
# Dönen sözlük: { "oklar": [{t, yon, yol, sapma, isirik, cift, yalanci, aldatmaca,
# pingpong_ses, varis_carpani}], "duyurular": [{t, yon, a}], "ayna": [t] }

const YON_SAYISI := 4
const YAGMUR_SAPMA_ORANI := 0.5   # OkYolu.ACILI_AZAMI'nin yarısı
const SARMAL_SAPMA := 0.1745      # ~10° (Girdap'ın yolu)
const GUCLU_VURGU := 0.7          # Kıskaç: ölçü başında bu güçte ısırık
const SALVO_ESIK := 0.7           # Bu güçteki perkusif vurgu salvo başlatır.
const SALVO_PENCERE := 0.6        # Salvo: başlangıçtan bu kadar sn içindeki slotlar.
const SALVO_OK := 3               # Salvoda en çok ok.
const ZINCIR_ADIM := 4            # Zincirde kaç okta bir komşu yöne (90°) kayar.


static func desen(saldiri: String, slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	match saldiri:
		"RITIM":
			return _ritim(slotlar, baglam)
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


# Ritim (ritim modunun tek deseni): yön müziğin yapısını izler. Yeni ölçüde komşu yöne geçilir,
# ölçü içinde güçlü perkusif vurguda (SALVO_ESIK) bir adım daha dönülür; her yeni cümlede dönüş
# yönü tersine çevrilir (ileri-geri, dans gibi). Aynı ölçüdeki vuruşlar aynı yönde kalır.
static func _ritim(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var olculer: Array[float] = []
	for d in baglam.get("olcu_baslari", []):
		olculer.append(float(d))
	var yon := int(baglam["yon_bas"])
	var donus := 1
	var son_olcu := -999
	var son_cumle := -999
	var ilk := true
	for s in slotlar:
		var t := float(s["t"])
		var cumle := int(s["cumle"])
		var olcu := olculer.bsearch(t + 0.02) - 1
		var guclu := str(s.get("tur", "")) == "perkusif" and float(s.get("guc", 0.0)) >= SALVO_ESIK
		if cumle != son_cumle:
			if not ilk:
				donus = -donus
			son_cumle = cumle
		if not ilk and (olcu != son_olcu or guclu):
			yon = posmod(yon + donus, YON_SAYISI)
		son_olcu = olcu
		ilk = false
		oklar.append(_ok(t, yon))
	return {"oklar": oklar, "duyurular": [], "ayna": []}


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


# Fırtına: güçlü vuruşlar salvo (90° dönen 2–3 ok), aralar zincir (4 okta bir 90°).
static func _firtina(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var yonler := karisim_yonleri(slotlar, int(baglam["yon_bas"]))
	for i in slotlar.size():
		oklar.append(_ok(float(slotlar[i]["t"]), int(yonler[i])))
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Slotlara (zamana göre sıralı) salvo/zincir karışımı yön atar.
# Salvo: güçlü perkusif vurgu + SALVO_PENCERE içindeki en çok 2 slot; her ok 90° döner,
# salvodan salvoya dönüş yönü değişir. Zincir: kalanlar; ZINCIR_ADIM okta bir 90° kayar.
static func karisim_yonleri(slotlar: Array[Dictionary], baslangic_yon: int) -> Array[int]:
	var yonler: Array[int] = []
	yonler.resize(slotlar.size())
	var yon := posmod(baslangic_yon, YON_SAYISI)
	var salvo_donus := 1
	var zincir := 0
	var i := 0
	while i < slotlar.size():
		var salvo := str(slotlar[i].get("tur", "")) == "perkusif" \
			and float(slotlar[i].get("guc", 0.0)) >= SALVO_ESIK
		if salvo:
			var adet := 1
			while adet < SALVO_OK and i + adet < slotlar.size() \
				and float(slotlar[i + adet]["t"]) - float(slotlar[i]["t"]) <= SALVO_PENCERE + 0.0001:
				adet += 1
			for k in adet:
				yonler[i + k] = posmod(yon + salvo_donus * k, YON_SAYISI)
			yon = yonler[i + adet - 1]
			salvo_donus = -salvo_donus
			zincir = 0
			i += adet
			continue
		if zincir > 0 and zincir % ZINCIR_ADIM == 0:
			yon = posmod(yon + 1, YON_SAYISI)
		yonler[i] = yon
		zincir += 1
		i += 1
	return yonler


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


# Aldatmaca: iki ölçüde bir (cümle başına bir) ölçü sonuna yavaş (uçuş ×3,2) yalancı ok;
# arada hızlı beyaz oklar (aldatmaca) ondan önce varır.
static func _aldatmaca(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var bas := float(baglam["bolum_bas"])
	var bit := float(baglam["bolum_bit"])
	var olcu := float(baglam["olcu_suresi"])
	var vurus := float(baglam["vurus_suresi"])
	var yon_bas := int(baglam["yon_bas"])
	var izgara: PackedFloat64Array = baglam.get("izgara", PackedFloat64Array())
	# Ölçüler gerçek ölçü başlarından; yoksa sabit adımdan. Yalancı yalnız 2 ölçüde bir.
	var baslangiclar: Array[float] = [bas]
	for d in baglam.get("olcu_baslari", []):
		var x := float(d)
		if x > bas + 0.1 and x < bit - 0.1:
			baslangiclar.append(x)
	baslangiclar.sort()
	var cumle_no := 0
	if baslangiclar.size() <= 1:
		var m := bas
		while m < bit - 0.01 and olcu > 0.01:
			_aldatmaca_cumlesi(oklar, slotlar, m, minf(m + 2.0 * olcu, bit), vurus, yon_bas, cumle_no, izgara)
			m += 2.0 * olcu
			cumle_no += 1
	else:
		var i := 0
		while i < baslangiclar.size():
			var m := baslangiclar[i]
			var sonraki := bit if i + 1 >= baslangiclar.size() else baslangiclar[i + 1]
			if i + 2 < baslangiclar.size():
				sonraki = baslangiclar[i + 2]
			_aldatmaca_cumlesi(oklar, slotlar, m, sonraki, vurus, yon_bas, cumle_no, izgara)
			cumle_no += 1
			i += 2
	return {"oklar": oklar, "duyurular": [], "ayna": []}


# Bir cümlenin (iki ölçü) son vuruşuna yavaş yalancı oku, öncesine hızlı okları koyar.
static func _aldatmaca_cumlesi(
	oklar: Array[Dictionary], slotlar: Array[Dictionary], m: float, sonraki: float, vurus: float,
	yon_bas: int, cumle_no: int, izgara: PackedFloat64Array
) -> void:
	var son := sonraki - vurus
	if not izgara.is_empty():
		# Cümle sonu vuruşu ızgaraya otursun (bölüm sınırı tam vuruş olmayabilir).
		son = RitimKoreografi._en_yakin(izgara, son)
	if son <= m + 0.1:
		return
	var k := 0
	for s in slotlar:
		var t := float(s["t"])
		if t < m - 0.001 or t >= son - 0.05:
			continue
		var yon := posmod(yon_bas + cumle_no + 1 + k, YON_SAYISI)
		# Yalancı okla aramızdaki boşluk yön çiftine göre yeterli mi?
		if son - t < RitimKoreografi.gereken_bosluk(yon, posmod(yon_bas + cumle_no, YON_SAYISI)) - 0.0001:
			continue
		var ok := _ok(t, yon)
		ok["aldatmaca"] = true
		oklar.append(ok)
		k += 1
	var yavas := _ok(son, yon_bas + cumle_no)
	yavas["yalanci"] = true
	yavas["aldatmaca"] = true
	yavas["varis_carpani"] = RitimKoreografi.ALDATMACA_VARIS
	oklar.append(yavas)


# Kıskaç: ölçü başı + güçlü yuvada zıt yönden ısırık çifti; ilk ısırık 1 ölçü sonra;
# ayna süresinde en çok AZAMI_BLOK ısırık, sonra yeni ayna hakkı + 1 ölçü boşluk.
# Isırık olmayan tekil oklar salvo/zincir karışımıyla yön alır (1b-2).
static func _kiskac(slotlar: Array[Dictionary], baglam: Dictionary) -> Dictionary:
	var oklar: Array[Dictionary] = []
	var ayna: Array[float] = []
	var bas := float(baglam["bolum_bas"])
	var olcu := float(baglam["olcu_suresi"])
	var yon_bas := int(baglam["yon_bas"])
	ayna.append(bas)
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
	# 1) Isırık yuvaları yalnız zamana bağlı: önce onları belirle.
	var isirik_mi: Array[bool] = []
	var tekil: Array[Dictionary] = []
	var son_ayna := bas
	var isirik_sayisi := 0
	for s in slotlar:
		var t := float(s["t"])
		var guclu := bool(s["olcu"]) and float(s["guc"]) >= esik - 0.0001
		var bite := guclu and t >= ilk_bite - 0.001
		if bite:
			var asildi := t - son_ayna >= CifteKalkan.SURE - 0.001 \
				or isirik_sayisi >= CifteKalkan.AZAMI_BLOK
			if asildi and t - son_ayna >= olcu - 0.001:
				# Yeni ayna hakkı + bir ölçü ısırık molası; slot tek ok olarak kalır (yoğunluk).
				son_ayna = t
				ayna.append(t)
				isirik_sayisi = 0
				bite = false
			else:
				isirik_sayisi += 1
		isirik_mi.append(bite)
		if not bite:
			tekil.append(s)
	# 2) Tekil oklar: salvo/zincir karışımı. Isırık çiftleri kendi aynasını kurar.
	var yonler := karisim_yonleri(tekil, yon_bas)
	var j := 0
	var cift := 0
	var k := 0
	var onceki_yon := -1
	var onceki_zaman := -1000.0
	for i in slotlar.size():
		var t := float(slotlar[i]["t"])
		if isirik_mi[i]:
			var yon := posmod(yon_bas + k, YON_SAYISI)
			# Çiftin iki okunu yön sırasına göre yaz: harita sıralaması (aynı anda yön
			# sırası) adillik denetimiyle aynı sırayı görsün. İlk ok öncekiyle ölçülür.
			var ilk_yon := mini(yon, Yon.ters(yon))
			var son_yon := maxi(yon, Yon.ters(yon))
			if onceki_yon >= 0 and t - onceki_zaman < RitimKoreografi.TERS_BOSLUK - 0.0001 \
				and ilk_yon == Yon.ters(onceki_yon):
				yon = posmod(onceki_yon + 1, YON_SAYISI)
				ilk_yon = mini(yon, Yon.ters(yon))
				son_yon = maxi(yon, Yon.ters(yon))
			var a := _ok(t, ilk_yon)
			a["isirik"] = true
			a["cift"] = cift
			var b := _ok(t, son_yon)
			b["isirik"] = true
			b["cift"] = cift
			oklar.append(a)
			oklar.append(b)
			cift += 1
			onceki_yon = son_yon
			onceki_zaman = t
		else:
			var yon := int(yonler[j])
			j += 1
			if onceki_yon >= 0 and t - onceki_zaman < RitimKoreografi.TERS_BOSLUK - 0.0001 \
				and yon == Yon.ters(onceki_yon):
				yon = posmod(onceki_yon + 1, YON_SAYISI)
			oklar.append(_ok(t, yon))
			onceki_yon = yon
			onceki_zaman = t
		k += 1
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

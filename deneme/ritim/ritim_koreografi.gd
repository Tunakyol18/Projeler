class_name RitimKoreografi
extends RefCounted

# `analiz.json`dan şarkıya özel, rastgele olmayan ok haritası üretir.
# Zincir: bölüm → saldırı (küme enerjisi) → cümle (2 ölçü) → ok yuvaları (vurgular)
# → saldırı deseni (RitimDesenleri) → tekrar (aynı küme aynı desen) → uzun notalar.
# Aynı analiz + aynı zorluk = birebir aynı harita: tek sabit tohumlu RNG.
# Tüm motor sayıları buradaki const bloğunda.
#
# Uzun notalar (A: düz tutma): analizin `uzunlar`ından gelen ses bölgeleri oka dönüşür;
# ok olayına `bitis` (tutmanın bittiği an) yazılır. Normal hamlede `bitis` = 0,0.

# Kullanıcı (2026-12-11, dokunma kontrolüyle): eski ORTA fazla zor → ZOR oldu, eski ZOR → UZMAN.
# Yeni ORTA: kolayın bir tık üstü (vuruşlar + çok güçlü davul ara notaları) ve kıvrık tutmalar.
const KOLAY := 0
const ORTA := 1
const ZOR := 2
const UZMAN := 3

const ZORLUK_CARPANI: Array[float] = [0.5, 0.6, 0.75, 1.0]  # Ok yoğunluğu (kolay/orta/zor/uzman).
const VARIS_ZORLUK: Array[float] = [1.2, 1.1, 1.0, 0.85]    # Varış süresi çarpanı.
const VARIS_BASLANGIC := 1.1                            # Düşük enerjide uçuş (sn).
const VARIS_TABAN := 0.6                                # Yüksek enerjide uçuş (sn).
const TABAN_OK_CUMLE := 24.0                            # 2 ölçülük (8 vuruş) cümlede en çok ok (enerji 1, zor).
const MELODIK_AGIRLIK := 0.6                            # Melodik vurgunun aday gücü çarpanı.
# Kullanıcı (2026-12-11): refleks kulaktan gelir. KOLAY yalnız vuruşlarda (dörtlük; yoğunluk = vuruş × enerji etkisi),
# ORTA vuruşlar + çok güçlü davuldaki ara notalar (az), ZOR vuruşlar + güçlü davuldaki ara notalar, UZMAN tüm vurgular.
const ARA_ESIK: Array[float] = [INF, 0.85, 0.6, 0.0]    # Vuruş dışı ara nota için en az perkusif güç (zorluk sırasıyla).
const ORTA_VURUS_ARTISI := 1.15                         # ORTA: kolayın vuruş başına yoğunluğunun bu katı.
const VURUS_ADAY_GUCU := 0.3                            # KOLAY/ORTA/ZOR: vurgusu olmayan vuruşun aday gücü.
const ENERJI_ALT := 0.35                                # Enerji 0 iken bile yoğunluğun bu kadarı kalır:
                                                        # orta zorlukta nakarat ~1,7 ok/vuruş, kıta ~1 ok/vuruş.
const AYNI_YON_BOSLUK := 0.15                           # Aynı yöne ardışık varışlar arası en az (sn).
const KOMSU_BOSLUK := 0.22                              # Komşu (90°) yönler arası en az (sn).
const TERS_BOSLUK := 0.35                               # Ters yön (180°) için en az (sn).
const ASGARI_BOLUM := 1.0                               # Bundan kısa bölüm haritaya girmez.
const SALDIRI_ESIK_YUKSEK := 0.9                        # Küme enerjisi / en yüksek küme.
const SALDIRI_ESIK_ORTA := 0.5
# Kıskaç şimdilik yok (kullanıcı 2026-12-11: ritimde aynayı kullanmaya fırsat olmuyor).
const SALDIRI_YUKSEK: Array[String] = ["FIRTINA", "GIRDAP", "FIRTINA"]
const SALDIRI_ORTA: Array[String] = ["FIRTINA", "PINGPONG"]
const ALDATMACA_VARIS := 3.2                            # Yalancı okun uçuş çarpanı.
const KUSATMA_VARIS := 1.5                              # Kuşatma oklarının uçuş çarpanı.
const GUCLU_AN_GUC := 0.85                              # Ölçü başında bu güçte ters yön.
const BUYUK_BOSLUK := 2.5                               # Yağmurda bundan büyük boşluk ızgaradan doldurulur (sn).
# Uzun notalar (A): cümle başına en çok bir tane; en güçlü ve yeterince uzun olan.
const UZUN_EN_KISA_VURUS: Array[float] = [3.0, 2.0, 2.0, 2.0]  # Kolay/orta/zor/uzman: en kısa uzun nota (vuruş).
const UZUN_EN_AZ_GUC := 0.3                              # Bundan zayıf uzun nota haritaya girmez.
const UZUN_YAKINLIK_VURUS := 0.5                         # Uzunun başına bu kadar (vuruş) yakın hamle uzun olur.
# Kıvrık tutma (B: açılı sürükleme): bazı uzun notaların kuyruğu çekirdeğin çevresinde döner.
const KIVRIM_EN_KISA_VURUS := 2.5   # Bundan kısa uzun nota düz tutulur (vuruş).
const KIVRIM_180_VURUS := 4.0       # UZMAN'da bundan uzun olan uzun nota 180° döner (vuruş).


static func olustur(analiz: RitimAnalizi, zorluk: int) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	if analiz == null or analiz.bolumler.is_empty() or analiz.vuruslar.is_empty():
		return sonuc
	zorluk = clampi(zorluk, KOLAY, UZMAN)

	var rng := RandomNumberGenerator.new()
	# Tek sabit tohum: aynı süre + aynı vuruş sayısı aynı haritayı verir.
	rng.seed = int(round(analiz.sure * 1000.0)) * 1000003 + analiz.vuruslar.size()

	var saldirilar := _saldiri_ata(analiz, zorluk)
	var olcu := _olcu_suresi(analiz)
	var vurus := _vurus_suresi(analiz)
	var kume_ilk := {}
	var yon_bas := 0

	for i in analiz.bolumler.size():
		var bolum: Dictionary = analiz.bolumler[i]
		var bas := float(bolum["bas"])
		var bit := float(bolum["bit"])
		if bit - bas < ASGARI_BOLUM:
			continue
		var saldiri := saldirilar[i]
		var etiket := str(bolum["etiket"])
		var ozel := etiket == "intro" or etiket == "outro"
		var kume := int(bolum["kume"])
		var desen: Dictionary
		if not ozel and kume_ilk.has(kume):
			var kaynak: Dictionary = kume_ilk[kume]
			desen = _kopyala(kaynak["desen"], float(kaynak["bas"]), float(kaynak["bit"]), bas, bit, analiz)
		else:
			var slotlar := _yuvalari_sec(analiz, bas, bit, saldiri, zorluk, olcu, vurus)
			var baglam := {
				"rng": rng,
				"yon_bas": yon_bas,
				"olcu_suresi": olcu,
				"vurus_suresi": vurus,
				"bolum_bas": bas,
				"bolum_bit": bit,
				"saldiri": saldiri,
				"izgara": analiz.alt_izgara(4),
				"olcu_baslari": analiz.olcu_baslari,
			}
			desen = RitimDesenleri.desen(saldiri, slotlar, baglam)
			if not ozel:
				kume_ilk[kume] = {"desen": desen, "bas": bas, "bit": bit}
			yon_bas = posmod(yon_bas + 1, 4)
		_ekle_bolum(sonuc, i, bas, bit, saldiri, desen, analiz, zorluk)

	# Uzun notalar desen kurulduktan sonra yerleştirilir: hangi hamlenin uzun olacağı
	# komşu hamlelere (yarım vuruş) ve cümleye bağlı. Sıralama sonrası düzeltmeler
	# (güçlü an, tekrar, adillik) uzun notaları da görür.
	_uzun_notalari_yerlestir(sonuc, analiz, zorluk, saldirilar, olcu, vurus)
	sonuc.sort_custom(_olay_sirala)
	_guclu_anlar(sonuc, analiz)
	_tekrarlari_esitle(sonuc, analiz)
	# Adillik tekrar eşitlemesinden SONRA: kopyalanan ilk ok, hedef bölümün önceki okuna
	# göre sıkışıyorsa yönü düzeltilir (oynanabilirlik > birebir ilk ok).
	_adillik_duzelt(sonuc)
	_pingpong_isiklarini_esitle(sonuc)
	# Kıvrım/bitiş yönü alanları tüm düzeltmelerden sonra yazılır (yön değişmiş olabilir).
	_bitis_yonlerini_yaz(sonuc)
	sonuc.sort_custom(_olay_sirala)
	return sonuc


# --- Bölüm → saldırı ---

static func _saldiri_ata(analiz: RitimAnalizi, zorluk: int) -> Array[String]:
	var n := analiz.bolumler.size()
	var sonuc: Array[String] = []
	sonuc.resize(n)
	var kume_enerji := {}
	var kume_agirlik := {}
	for i in n:
		var bolum: Dictionary = analiz.bolumler[i]
		var etiket := str(bolum["etiket"])
		if etiket == "intro" or etiket == "outro":
			continue
		var kume := int(bolum["kume"])
		var bas := float(bolum["bas"])
		var bit := float(bolum["bit"])
		var agirlik := maxf(bit - bas, 0.001)
		kume_enerji[kume] = float(kume_enerji.get(kume, 0.0)) + analiz.enerji_ort(bas, bit) * agirlik
		kume_agirlik[kume] = float(kume_agirlik.get(kume, 0.0)) + agirlik

	var liste: Array[Dictionary] = []
	for k in kume_enerji:
		liste.append({
			"kume": int(k),
			"e": float(kume_enerji[k]) / maxf(float(kume_agirlik[k]), 0.001),
		})
	liste.sort_custom(_enerji_sirala)

	var en_yuksek := 0.0
	if not liste.is_empty():
		en_yuksek = float(liste[0]["e"])
	var yuksek: Array[int] = []
	var orta: Array[int] = []
	var dusuk: Array[int] = []
	for x in liste:
		var oran := 0.0 if en_yuksek <= 0.0 else float(x["e"]) / en_yuksek
		if oran >= SALDIRI_ESIK_YUKSEK:
			yuksek.append(int(x["kume"]))
		elif oran >= SALDIRI_ESIK_ORTA:
			orta.append(int(x["kume"]))
		else:
			dusuk.append(int(x["kume"]))

	var atak := {}
	for j in yuksek.size():
		var ad: String = SALDIRI_YUKSEK[j] if j < SALDIRI_YUKSEK.size() else SALDIRI_ORTA[j % SALDIRI_ORTA.size()]
		# Aldatmaca az kullanılsın: yalnız üçüncü yüksek küme ve yalnız UZMAN'da.
		if j == 2 and zorluk == UZMAN:
			ad = "ALDATMACA"
		atak[yuksek[j]] = ad
	for j in orta.size():
		atak[orta[j]] = SALDIRI_ORTA[j % SALDIRI_ORTA.size()]
	for k in dusuk:
		atak[k] = "YAGMUR"

	for i in n:
		var bolum: Dictionary = analiz.bolumler[i]
		var etiket := str(bolum["etiket"])
		var ad := "YAGMUR"
		if etiket == "outro":
			ad = "KUSATMA"
		elif etiket != "intro":
			ad = str(atak.get(int(bolum["kume"]), "YAGMUR"))
		sonuc[i] = ad
	return sonuc


# --- Cümleler ve ok yuvaları ---

static func _cumleler(analiz: RitimAnalizi, bas: float, bit: float, olcu: float) -> Array[Dictionary]:
	var adim := maxf(2.0 * olcu, 0.1)
	# Cümle sınırları gerçek ölçü başlarına yaslanır; ölçü başı yoksa 8 vuruşluk adım.
	var olcu_noktalari: Array[float] = []
	for d in analiz.olcu_baslari:
		var x := float(d)
		if x >= bas - 0.02 and x < bit - 0.001:
			olcu_noktalari.append(x)
	var sinirlar: Array[float] = [bas]
	var t := bas + adim
	while t < bit - 0.25 * adim:
		var sinir := t
		if olcu_noktalari.size() >= 2:
			var en := t
			var en_mesafe := 1e9
			for d in olcu_noktalari:
				var f := absf(d - t)
				if f < en_mesafe:
					en_mesafe = f
					en = d
			if en_mesafe <= 0.5 * olcu and en > sinirlar[sinirlar.size() - 1] + 0.1:
				sinir = en
		sinirlar.append(sinir)
		t = sinir + adim
	if sinirlar.size() > 1 and bit - sinirlar[sinirlar.size() - 1] < 0.5 * adim:
		sinirlar.remove_at(sinirlar.size() - 1)
	sinirlar.append(bit)
	var sonuc: Array[Dictionary] = []
	for i in range(sinirlar.size() - 1):
		sonuc.append({"bas": sinirlar[i], "bit": sinirlar[i + 1]})
	return sonuc


static func _yuvalari_sec(
	analiz: RitimAnalizi, bas: float, bit: float, saldiri: String, zorluk: int, olcu: float, _vurus: float
) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	var enerji := clampf(analiz.enerji_ort(bas, bit), 0.02, 1.0)
	var cumleler := _cumleler(analiz, bas, bit, olcu)
	var tam_izgara := analiz.alt_izgara(4)
	for ci in cumleler.size():
		var cumle: Dictionary = cumleler[ci]
		var c_bas := float(cumle["bas"])
		var c_bit := float(cumle["bit"])
		var oran := maxf((c_bit - c_bas) / maxf(2.0 * olcu, 0.001), 0.25)
		var etki := ENERJI_ALT + (1.0 - ENERJI_ALT) * enerji
		var adet := int(round(TABAN_OK_CUMLE * etki * ZORLUK_CARPANI[zorluk] * oran))
		if zorluk == KOLAY:
			adet = int(round(float(_vurus_sayisi(analiz, c_bas, c_bit)) * etki))
		elif zorluk == ORTA:
			adet = int(round(float(_vurus_sayisi(analiz, c_bas, c_bit)) * minf(etki * ORTA_VURUS_ARTISI, 1.0)))
		# Yağmur sakin ama ölü değil: cümlede en az iki damla. Diğer saldırılarda taban 1.
		adet = maxi(adet, 2 if saldiri == "YAGMUR" else 1)
		if saldiri == "PINGPONG":
			# Ping-Pong'ta yuvaların yarısı ışık olur; ok yoğunluğu hedefi için iki kat yuva.
			adet *= 2
		var adaylar := _zorluga_gore(_adaylar(analiz, c_bas, c_bit, tam_izgara), analiz, c_bas, c_bit, zorluk)
		if adaylar.size() < adet:
			# Vurgular yetmiyorsa ızgara vuruşlarıyla tamamla (düşük güç: yalnız boşluğu doldurur).
			for t in analiz.izgara():
				if _aralikta(t, c_bas, c_bit):
					_ekle_aday(adaylar, t, 0.15, false, "izgara")
		adaylar.sort_custom(_aday_sirala)
		var secilen := 0
		for aday in adaylar:
			if secilen >= adet:
				break
			var t := float(aday["t"])
			if not _mesafe_uygun(sonuc, t):
				continue
			sonuc.append({
				"t": t,
				"guc": float(aday["guc"]),
				"olcu": bool(aday["olcu"]),
				"cumle": ci,
				"tur": str(aday["tur"]),
			})
			secilen += 1
	sonuc.sort_custom(_slot_sirala)
	if saldiri == "YAGMUR":
		_buyuk_bosluklari_doldur(sonuc, bas, bit, analiz.izgara() if zorluk != UZMAN else tam_izgara)
	return sonuc


# KOLAY: yalnız vuruşlar. ORTA/ZOR: vuruşlar + `ARA_ESIK` üstü perkusif ara notalar. UZMAN: dokunulmaz.
# Vurgusu olmayan vuruşlar da düşük güçle aday olur (tempo hiç kopmasın).
static func _zorluga_gore(
	adaylar: Array[Dictionary], analiz: RitimAnalizi, bas: float, bit: float, zorluk: int
) -> Array[Dictionary]:
	if zorluk == UZMAN:
		return adaylar
	var vuruslar := analiz.izgara()
	var sonuc: Array[Dictionary] = []
	for aday in adaylar:
		var t := float(aday["t"])
		var vurusta := absf(_en_yakin(vuruslar, t) - t) <= 0.001
		if vurusta or (str(aday["tur"]) == "perkusif" and float(aday["guc"]) >= ARA_ESIK[zorluk]):
			sonuc.append(aday)
	for t in vuruslar:
		if _aralikta(t, bas, bit):
			_ekle_aday(sonuc, t, VURUS_ADAY_GUCU, false, "izgara")
	return sonuc


static func _vurus_sayisi(analiz: RitimAnalizi, bas: float, bit: float) -> int:
	var n := 0
	for t in analiz.izgara():
		if _aralikta(t, bas, bit):
			n += 1
	return n


# Yağmurda uzun ölü boşluk bırakma: iki seçili yuva arası BUYUK_BOSLUK'tan büyükse
# araya ızgara noktası ekler (intro gibi seyrek bölümlerde 5+ sn sessizlik olmasın).
static func _buyuk_bosluklari_doldur(
	slotlar: Array[Dictionary], bas: float, bit: float, izgara: PackedFloat64Array
) -> void:
	if slotlar.is_empty() or izgara.is_empty():
		return
	for _tur in 8:
		var eklendi := false
		for i in range(1, slotlar.size()):
			var a: Dictionary = slotlar[i - 1]
			var b: Dictionary = slotlar[i]
			if float(b["t"]) - float(a["t"]) <= BUYUK_BOSLUK:
				continue
			var orta := _en_yakin(izgara, (float(a["t"]) + float(b["t"])) * 0.5)
			if orta < bas - 0.001 or orta > bit + 0.001:
				continue
			if not _mesafe_uygun(slotlar, orta):
				continue
			slotlar.append({"t": orta, "guc": 0.2, "olcu": false, "cumle": int(a["cumle"]), "tur": "izgara"})
			eklendi = true
			break
		if not eklendi:
			break
		slotlar.sort_custom(_slot_sirala)


static func _adaylar(
	analiz: RitimAnalizi, bas: float, bit: float, izgara: PackedFloat64Array
) -> Array[Dictionary]:
	var adaylar: Array[Dictionary] = []
	var vurgu_var := false
	for v in analiz.vurgular:
		if not _aralikta(float(v["t"]), bas, bit):
			continue
		var tur := str(v["tur"])
		if tur != "perkusif" and tur != "melodik":
			continue
		var guc := float(v["guc"])
		# Melodik/vokal vurgular da ok alır, perkusife göre daha hafif ağırlıkla.
		if tur == "melodik":
			guc *= MELODIK_AGIRLIK
		_ekle_aday(adaylar, _en_yakin(izgara, float(v["t"])), guc, false, tur)
		vurgu_var = true
	if not vurgu_var:
		for t in analiz.izgara():
			if _aralikta(t, bas, bit):
				_ekle_aday(adaylar, t, 0.4, false, "izgara")
	# Ölçü başları her zaman aday (güçleri varsa vurgudan).
	for d in analiz.olcu_baslari:
		if not _aralikta(d, bas, bit):
			continue
		var guc := 0.5
		for v in analiz.vurgular:
			if absf(float(v["t"]) - d) <= 0.001:
				guc = maxf(guc, float(v["guc"]))
		_ekle_aday(adaylar, _en_yakin(izgara, d), guc, true, "izgara")
	return adaylar


static func _ekle_aday(adaylar: Array[Dictionary], t: float, guc: float, olcu: bool, tur: String) -> void:
	for aday in adaylar:
		if absf(float(aday["t"]) - t) <= 0.001:
			# Aynı noktada birden çok aday varsa güçlüsü kalır; türü de o belirler.
			if guc > float(aday["guc"]) + 0.0001:
				aday["guc"] = guc
				aday["tur"] = tur
			aday["olcu"] = bool(aday["olcu"]) or olcu
			return
	adaylar.append({"t": t, "guc": guc, "olcu": olcu, "tur": tur})


static func _mesafe_uygun(slotlar: Array[Dictionary], t: float) -> bool:
	for s in slotlar:
		if absf(float(s["t"]) - t) < KOMSU_BOSLUK - 0.0001:  # Her ok bir dönüş: en az komşu boşluğu.
			return false
	return true


# İki yön arasında gereken en az boşluk: aynı yön / komşu (90°) / ters (180°).
static func gereken_bosluk(yon: int, onceki_yon: int) -> float:
	if yon == onceki_yon:
		return AYNI_YON_BOSLUK
	if yon == Yon.ters(onceki_yon):
		return TERS_BOSLUK
	return KOMSU_BOSLUK


# Adillik boşluğu için "önceki hamlenin zamanı": uzun notada tutma bitene kadar hamle
# yoktur, bu yüzden boşluk `bitis`ten ölçülür.
static func _onceki_zaman(onceki: Dictionary) -> float:
	var bitis := float(onceki.get("bitis", 0.0))
	if bitis > 0.0:
		return bitis
	return float(onceki["zaman"])


# Kıvrık notada kuyruğun `t` anındaki açısı (radyan). Tutma başlamadan önce yön açısı,
# bittikten sonra `yon + kivrim`; arası yumuşak (smoothstep) geçiş.
static func yol_acisi(ok: Dictionary, t: float) -> float:
	var bas := float(ok["zaman"])
	var bitis := float(ok.get("bitis", 0.0))
	var aci := Yon.aci(int(ok["yon"]))
	var kivrim := float(ok.get("kivrim", 0.0))
	if absf(kivrim) <= 0.0001 or bitis <= bas + 0.001:
		return aci
	if t <= bas:
		return aci
	if t >= bitis:
		return aci + kivrim
	return aci + kivrim * smoothstep(0.0, 1.0, (t - bas) / (bitis - bas))


# Okun bitiş yönü: `yon`dan `kivrim / 90°` adım döndürülmüşü (Yon sırası saat yönü).
static func _ok_bitis_yon(ok: Dictionary) -> int:
	return _bitis_yon(int(ok["yon"]), float(ok.get("kivrim", 0.0)))


static func _bitis_yon(yon: int, kivrim: float) -> int:
	return posmod(yon + int(round(kivrim / (PI * 0.5))), 4)


# Uzunluğa, zorluğa ve perde eğimine göre kıvrım (radyan). `egim 0` ise yön şarkıdaki
# kıvrık notanın sırasına göre dönüşümlü (+, −, +…): deterministik.
static func _kivrim_hesapla(zorluk: int, uzunluk_vurus: float, egim: int, sira: int) -> float:
	if zorluk == KOLAY or uzunluk_vurus < KIVRIM_EN_KISA_VURUS - 0.0001:
		return 0.0
	var buyukluk := PI * 0.5
	if zorluk == UZMAN and uzunluk_vurus >= KIVRIM_180_VURUS - 0.0001:
		buyukluk = PI
	var isaret := egim
	if isaret == 0:
		isaret = 1 if sira % 2 == 0 else -1
	return buyukluk * float(isaret)


# --- Tekrar: aynı kümenin sonraki bölümü ilk bölümün haritasını göreli kopyalar ---

static func _kopyala(
	kaynak: Dictionary, kaynak_bas: float, kaynak_bit: float, yeni_bas: float, yeni_bit: float,
	analiz: RitimAnalizi
) -> Dictionary:
	var sonuc := {"oklar": [], "duyurular": [], "ayna": []}
	var uzunluk := kaynak_bit - kaynak_bas
	if uzunluk <= 0.05:
		return sonuc
	var noktalar := _noktalar(analiz, yeni_bas, yeni_bit)
	var dongu := 0
	var kaydir := 0.0
	while yeni_bas + kaydir < yeni_bit - 0.05 and dongu < 128:
		for ham in kaynak["oklar"]:
			var ok: Dictionary = ham
			var t := float(ok["t"]) - kaynak_bas + kaydir + yeni_bas
			if t < yeni_bas - 0.001 or t >= yeni_bit - 0.001:
				continue
			t = _en_yakin(noktalar, t)
			if t < yeni_bas - 0.001 or t >= yeni_bit - 0.001:
				continue
			var kopya: Dictionary = ok.duplicate()
			kopya["t"] = t
			sonuc["oklar"].append(kopya)
		for ham in kaynak["duyurular"]:
			var d: Dictionary = ham
			var t := float(d["t"]) - kaynak_bas + kaydir + yeni_bas
			if t < yeni_bas - 0.001 or t >= yeni_bit - 0.001:
				continue
			t = _en_yakin(noktalar, t)
			if t < yeni_bas - 0.001 or t >= yeni_bit - 0.001:
				continue
			var kopya: Dictionary = d.duplicate()
			kopya["t"] = t
			sonuc["duyurular"].append(kopya)
		for ham in kaynak["ayna"]:
			var t := float(ham) - kaynak_bas + kaydir + yeni_bas
			if t < yeni_bas - 0.001 or t >= yeni_bit - 0.001:
				continue
			t = _en_yakin(noktalar, t)
			if t >= yeni_bas - 0.001 and t < yeni_bit - 0.001:
				sonuc["ayna"].append(t)
		kaydir += uzunluk
		dongu += 1
	return sonuc


# Kopyalanan zamanlar ¼ ızgaranın en yakın noktasına oturtulur (ızgara boşlukları
# tamamlanmış olduğundan her zaman bir nokta vardır).
static func _noktalar(analiz: RitimAnalizi, bas: float, bit: float) -> PackedFloat64Array:
	var sonuc := PackedFloat64Array()
	for t in analiz.alt_izgara(4):
		if t >= bas - 0.001 and t <= bit + 0.001:
			sonuc.append(t)
	return sonuc


static func _en_yakin(noktalar: PackedFloat64Array, t: float) -> float:
	if noktalar.is_empty():
		return t
	var i := noktalar.bsearch(t)
	var en := noktalar[clampi(i, 0, noktalar.size() - 1)]
	if i > 0:
		var onceki := noktalar[i - 1]
		if absf(onceki - t) < absf(en - t):
			en = onceki
	return en


# --- Olayları yaz ve düzelt ---

static func _ekle_bolum(
	sonuc: Array[Dictionary], no: int, bas: float, bit: float, saldiri: String,
	desen: Dictionary, analiz: RitimAnalizi, zorluk: int
) -> void:
	sonuc.append({"tur": "bolum", "zaman": bas, "bolum": no, "saldiri": saldiri})
	var enerji := clampf(analiz.enerji_ort(bas, bit), 0.0, 1.0)
	var varis := lerpf(VARIS_BASLANGIC, VARIS_TABAN, enerji) * VARIS_ZORLUK[zorluk]
	for ham in desen["oklar"]:
		var ok: Dictionary = ham
		var t := float(ok["t"])
		if t < bas - 0.001 or t > bit + 0.001:
			continue
		var o: Dictionary = ok.duplicate()
		o["tur"] = "ok"
		o["zaman"] = t
		o.erase("t")
		o["varis"] = varis * float(o.get("varis_carpani", 1.0))
		o.erase("varis_carpani")
		o["bolum"] = no
		o["saldiri"] = saldiri
		o["pingpong_ses"] = str(o.get("pingpong_ses", ""))
		o["bitis"] = 0.0
		o["kivrim"] = 0.0
		o["bitis_yon"] = int(o["yon"])
		if bool(o.get("isirik", false)) and int(o.get("cift", -1)) >= 0:
			# Çift numarası tüm haritada tekil olsun (Ok._esini_isaretle eşleşmesi).
			o["cift"] = no * 1000 + int(o["cift"])
		sonuc.append(o)
	for ham in desen["duyurular"]:
		var d: Dictionary = ham
		var t := float(d["t"])
		if t < bas - 0.001 or t >= bit - 0.001:
			continue
		sonuc.append({"tur": "duyuru", "zaman": t, "yon": int(d["yon"]), "a": bool(d["a"]), "bolum": no})
	for ham in desen["ayna"]:
		var t := float(ham)
		if t < bas - 0.001 or t >= bit - 0.001:
			continue
		sonuc.append({"tur": "ayna_hakki", "zaman": t, "bolum": no})


# Güçlü an (ölçü başı + güç ≥ 0,85): yön önceki okun tersi; ters yön boşluğu yoksa komşu.
# Kıskaç kendi çiftlerini kurar, burada değiştirilmez.
static func _guclu_anlar(sonuc: Array[Dictionary], analiz: RitimAnalizi) -> void:
	var onceki: Dictionary = {}
	var bolum := -1
	for olay in sonuc:
		if str(olay.get("tur", "")) != "ok":
			continue
		if int(olay["bolum"]) != bolum:
			bolum = int(olay["bolum"])
			onceki = {}
		if not onceki.is_empty() and str(olay["saldiri"]) != "KISKAC" \
			and str(olay["saldiri"]) != "PINGPONG":
			var t := float(olay["zaman"])
			if _olcu_basi(analiz, t) and _guc(analiz, t) >= GUCLU_AN_GUC:
				var dt := t - float(onceki["zaman"])
				if dt >= TERS_BOSLUK - 0.0001:
					olay["yon"] = Yon.ters(int(onceki["yon"]))
				else:
					olay["yon"] = posmod(int(onceki["yon"]) + 1, 4)
		onceki = olay


static func _adillik_duzelt(sonuc: Array[Dictionary]) -> void:
	var oklar: Array[Dictionary] = []
	for olay in sonuc:
		if str(olay.get("tur", "")) == "ok":
			oklar.append(olay)
	var onceki: Dictionary = {}
	for ok in oklar:
		if onceki.is_empty():
			onceki = ok
			continue
		var ayni_cift := bool(ok["isirik"]) and bool(onceki["isirik"]) \
			and int(ok["cift"]) == int(onceki["cift"])
		if ayni_cift:
			# Çiftin iki okunun arası boşluk değil; sonraki ok çiftin ikincisine göre ölçülür.
			onceki = ok
			continue
		# Kıvrık notada "önceki yön" tutmanın bittiği yöndür; boşluk da `bitis`ten ölçülür
		# (A'daki `_onceki_zaman` mantığının yön eşi).
		var o_yon := _ok_bitis_yon(onceki)
		var dt := float(ok["zaman"]) - _onceki_zaman(onceki)
		var gereken := gereken_bosluk(int(ok["yon"]), o_yon)
		# Her ok bir dönüş (kullanıcı 2026-12-11): ritim hissi kalkanı vuruşta çevirmekten gelir,
		# aynı yönden ardışık ok hareket yaptırmaz. Aynı yön ya da boşluk yetmiyorsa komşuya, sonra
		# terse çevir; hiçbiri olmuyorsa oku sil.
		if int(ok["yon"]) == o_yon or dt < gereken - 0.0001:
			if bool(ok["isirik"]):
				ok["_sil"] = true
				for diger in oklar:
					if bool(diger["isirik"]) and int(diger["cift"]) == int(ok["cift"]):
						diger["_sil"] = true
				continue
			var bulundu := false
			# Komşu seçimi: önceki dönüşle aynı yöne devam (saat/ters saat), ilk okta saat yönü.
			var adim := int(onceki.get("_adim", 1))
			for yon in [int(ok["yon"]), posmod(o_yon + adim, 4), posmod(o_yon - adim, 4), Yon.ters(o_yon)]:
				if int(yon) == o_yon:
					continue
				if dt >= gereken_bosluk(int(yon), o_yon) - 0.0001:
					ok["yon"] = int(yon)
					bulundu = true
					break
			if not bulundu:
				ok["_sil"] = true
				continue
		ok["_adim"] = 1 if posmod(int(ok["yon"]) - o_yon, 4) != 3 else -1
		onceki = ok
	var temiz: Array[Dictionary] = []
	for olay in sonuc:
		if bool(olay.get("_sil", false)):
			continue
		olay.erase("_sil")
		olay.erase("_adim")
		temiz.append(olay)
	sonuc.clear()
	sonuc.append_array(temiz)


# Ping-Pong'ta ışık, okun geleceği yönü önceden gösterir: adillik ya da tekrar
# düzeltmesi yönü değiştirdiyse ışığı okla eşitle (oyuncu ışığa güvenmeli).
static func _pingpong_isiklarini_esitle(sonuc: Array[Dictionary]) -> void:
	var bolum := -1
	var isiklar: Array[Dictionary] = []
	var oklar: Array[Dictionary] = []
	for olay in sonuc:
		var tur := str(olay.get("tur", ""))
		if tur == "bolum":
			_isiklari_esitle(isiklar, oklar)
			bolum = int(olay["bolum"]) if str(olay["saldiri"]) == "PINGPONG" else -1
			isiklar = []
			oklar = []
			continue
		if bolum < 0 or int(olay.get("bolum", -1)) != bolum:
			continue
		if tur == "duyuru":
			isiklar.append(olay)
		elif tur == "ok":
			oklar.append(olay)
	_isiklari_esitle(isiklar, oklar)


static func _isiklari_esitle(isiklar: Array[Dictionary], oklar: Array[Dictionary]) -> void:
	for i in mini(isiklar.size(), oklar.size()):
		isiklar[i]["yon"] = int(oklar[i]["yon"])


static func _tekrarlari_esitle(sonuc: Array[Dictionary], analiz: RitimAnalizi) -> void:
	# Aynı kümenin ilk bölümünün (düzeltmelerden sonraki) yön/alan listesini sonraki
	# bölümlere göreli zamana göre kopyala: tekrar garantisi düzeltme sırasına bağlı kalmasın.
	var kumeler := {}
	for i in analiz.bolumler.size():
		var etiket := str(analiz.bolumler[i]["etiket"])
		if etiket == "intro" or etiket == "outro":
			continue
		var kume := int(analiz.bolumler[i]["kume"])
		if not kumeler.has(kume):
			kumeler[kume] = []
		kumeler[kume].append(i)
	for kume in kumeler:
		var bolumler: Array = kumeler[kume]
		if bolumler.size() < 2:
			continue
		var kaynak_no := int(bolumler[0])
		var kaynak := _bolum_oklari(sonuc, kaynak_no)
		if kaynak.is_empty():
			continue
		var isirik_var := false
		for ok in kaynak:
			if bool(ok.get("isirik", false)):
				isirik_var = true
				break
		if isirik_var:
			continue  # Kıskaç çiftlerinin sırası kopyada zaten birebir; çift eşleşmesini bozma.
		var kaynak_bas := float(analiz.bolumler[kaynak_no]["bas"])
		for j in range(1, bolumler.size()):
			var hedef_no := int(bolumler[j])
			var hedef_bas := float(analiz.bolumler[hedef_no]["bas"])
			for ok in _bolum_oklari(sonuc, hedef_no):
				var goreli := float(ok["zaman"]) - hedef_bas
				var en: Dictionary = {}
				var en_fark := 0.12
				for kaynak_ok in kaynak:
					var fark := absf((float(kaynak_ok["zaman"]) - kaynak_bas) - goreli)
					if fark <= en_fark:
						en_fark = fark
						en = kaynak_ok
				if en.is_empty():
					continue
				for alan in ["yon", "yol", "sapma", "isirik", "yalanci", "aldatmaca", "pingpong_ses", "kivrim"]:
					ok[alan] = en[alan]


static func _bolum_oklari(sonuc: Array[Dictionary], bolum: int) -> Array[Dictionary]:
	var sonuc_oklar: Array[Dictionary] = []
	for olay in sonuc:
		if str(olay.get("tur", "")) == "ok" and int(olay.get("bolum", -1)) == bolum:
			sonuc_oklar.append(olay)
	return sonuc_oklar


# Tüm düzeltmelerden sonra ok olaylarına `kivrim` ve `bitis_yon` alanlarını yazar
# (düz notada 0 ve `yon`; yön düzeltmeleri bitiş yönünü de değiştirmiş olabilir).
static func _bitis_yonlerini_yaz(sonuc: Array[Dictionary]) -> void:
	for olay in sonuc:
		if str(olay.get("tur", "")) != "ok":
			continue
		olay["kivrim"] = float(olay.get("kivrim", 0.0))
		olay["bitis_yon"] = _ok_bitis_yon(olay)


# --- Uzun notalar (A: düz tutma) ---

# Analizin `uzunlar`ını haritaya yerleştirir. Her cümlede (2 ölçü) en çok bir uzun nota:
# o cümlede başlayan, zorluğa göre yeterince uzun ve `UZUN_EN_AZ_GUC`tan güçlü olanların
# en güçlüsü. Aynı kümenin sonraki bölümleri ilk bölümün uzunlarını göreli kopyalar
# (tekrar garantisi). Ping-Pong bölümlerinde uzun nota yoktur (ışık–ok eşleşmesi bozulmasın).
static func _uzun_notalari_yerlestir(
	sonuc: Array[Dictionary], analiz: RitimAnalizi, zorluk: int, saldirilar: Array[String],
	olcu: float, vurus: float
) -> void:
	if analiz.uzunlar.is_empty() or vurus <= 0.0:
		return
	var kume_ilk := {}
	# `egim 0` dönüşümü tüm şarkı boyunca sürer (bölüm başına sıfırlanırsa her bölümün tek kıvrığı hep + olur).
	var kivrim_sira := [0]
	for i in analiz.bolumler.size():
		var bolum: Dictionary = analiz.bolumler[i]
		var bas := float(bolum["bas"])
		var bit := float(bolum["bit"])
		if bit - bas < ASGARI_BOLUM:
			continue
		if i < saldirilar.size() and saldirilar[i] == "PINGPONG":
			continue
		var etiket := str(bolum["etiket"])
		var ozel := etiket == "intro" or etiket == "outro"
		var kume := int(bolum["kume"])
		var uzunlar: Array[Dictionary] = []
		if not ozel and kume_ilk.has(kume):
			var kaynak: Array = kume_ilk[kume]["uzunlar"]
			var kaynak_bas := float(kume_ilk[kume]["bas"])
			for u in kaynak:
				var yeni_bas := bas + (float(u["bas"]) - kaynak_bas)
				var yeni_bit := bas + (float(u["bit"]) - kaynak_bas)
				if yeni_bas >= bas - 0.001 and yeni_bit <= bit + 0.001:
					# Kıvrım da göreli kopyalanır: aynı küme aynı desen (kıvrımlar dahil).
					uzunlar.append({
						"bas": yeni_bas,
						"bit": yeni_bit,
						"kivrim": float(u.get("kivrim", 0.0)),
					})
		else:
			uzunlar = _cumle_uzunlari(analiz, bas, bit, zorluk, olcu, vurus, kivrim_sira)
			if not ozel:
				kume_ilk[kume] = {"bas": bas, "uzunlar": uzunlar}
		for u in uzunlar:
			_uzun_uygula(sonuc, i, float(u["bas"]), float(u["bit"]), vurus, float(u.get("kivrim", 0.0)))


# Her cümle için en güçlü uygun uzun notayı seçer (cümle başına en çok bir tane).
static func _cumle_uzunlari(
	analiz: RitimAnalizi, bas: float, bit: float, zorluk: int, olcu: float, vurus: float,
	kivrim_sira: Array = [0]
) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for cumle in _cumleler(analiz, bas, bit, olcu):
		var c_bas := float(cumle["bas"])
		var c_bit := float(cumle["bit"])
		var en_iyi: Dictionary = {}
		for u in analiz.uzunlar:
			var u_bas := float(u["bas"])
			if u_bas < c_bas - 0.001 or u_bas >= c_bit - 0.001:
				continue
			if float(u["guc"]) < UZUN_EN_AZ_GUC:
				continue
			if (float(u["bit"]) - u_bas) / vurus < UZUN_EN_KISA_VURUS[zorluk] - 0.0001:
				continue
			if en_iyi.is_empty() or float(u["guc"]) > float(en_iyi["guc"]) + 0.0001:
				en_iyi = {
					"bas": u_bas,
					"bit": float(u["bit"]),
					"guc": float(u["guc"]),
					"egim": int(u.get("egim", 0)),
				}
		if not en_iyi.is_empty():
			var uzunluk_vurus := (float(en_iyi["bit"]) - float(en_iyi["bas"])) / vurus
			var kivrim := _kivrim_hesapla(zorluk, uzunluk_vurus, int(en_iyi["egim"]), int(kivrim_sira[0]))
			if absf(kivrim) > 0.0001:
				kivrim_sira[0] += 1
			en_iyi["kivrim"] = kivrim
			sonuc.append(en_iyi)
	return sonuc


# Uzunun başına en yakın hamleyi (yarım vuruş içinde) uzun nota yapar; yoksa `bas`a yeni
# hamle ekler. Tutma aralığındaki diğer hamleler silinir; süre boyunca oyuncu basılı tutar.
# `kivrim` sıfırdan farklıysa tutma sırasında yol kıvrılır (B: açılı sürükleme).
# Yalancı (Aldatmaca) oklar uzun olmaz, aralıkta kalırlarsa silinir.
static func _uzun_uygula(
	sonuc: Array[Dictionary], bolum: int, bas: float, bit: float, vurus: float, kivrim := 0.0
) -> void:
	if bit <= bas + 0.001:
		return
	var oklar := _bolum_oklari(sonuc, bolum)
	if oklar.is_empty():
		return
	var yakinlik := UZUN_YAKINLIK_VURUS * vurus
	var aday_i := -1
	var en_yakin := yakinlik + 0.001
	for i in oklar.size():
		var ok: Dictionary = oklar[i]
		if bool(ok.get("yalanci", false)):
			continue
		var fark := absf(float(ok["zaman"]) - bas)
		if fark <= en_yakin:
			en_yakin = fark
			aday_i = i
	if aday_i < 0:
		var ornek: Dictionary = oklar[0]
		var yon := 0
		for ok in oklar:
			if float(ok["zaman"]) < bas - 0.001:
				yon = posmod(int(ok["yon"]) + 1, 4)
		var yeni := {
			"tur": "ok",
			"zaman": bas,
			"varis": float(ornek.get("varis", 0.8)),
			"yon": yon,
			"yol": OkYolu.DUZ,
			"sapma": 0.0,
			"isirik": false,
			"cift": -1,
			"yalanci": false,
			"aldatmaca": false,
			"pingpong_ses": "",
			"bolum": bolum,
			"saldiri": str(ornek.get("saldiri", "YAGMUR")),
			"bitis": 0.0,
			"kivrim": 0.0,
			"bitis_yon": yon,
		}
		sonuc.append(yeni)
		oklar.append(yeni)
		aday_i = oklar.size() - 1
	var aday: Dictionary = oklar[aday_i]
	aday["zaman"] = bas
	aday["bitis"] = bit
	aday["kivrim"] = kivrim
	for i in oklar.size():
		if i == aday_i:
			continue
		var t := float(oklar[i]["zaman"])
		if t > bas + 0.001 and t < bit - 0.001:
			# Tutma aralığındaki hamleler silinir.
			oklar[i]["_sil"] = true
		elif t <= bas - 0.001 and t > bas - KOMSU_BOSLUK:
			# Uzun notanın hemen önündeki çok yakın hamle silinir: aksi hâlde adillik
			# düzeltmesi uzun notayı siler (oynanabilirlik > yoğunluk). Uzun zaten +yarım
			# vuruş içindeki hamleyi kendine çevirir.
			oklar[i]["_sil"] = true
	_silinenleri_temizle(sonuc)


static func _silinenleri_temizle(sonuc: Array[Dictionary]) -> void:
	var temiz: Array[Dictionary] = []
	for olay in sonuc:
		if bool(olay.get("_sil", false)):
			continue
		temiz.append(olay)
	sonuc.clear()
	sonuc.append_array(temiz)


static func _olay_sirala(a: Dictionary, b: Dictionary) -> bool:
	var ta := float(a["zaman"])
	var tb := float(b["zaman"])
	if absf(ta - tb) > 1e-9:
		return ta < tb
	var oa := _tur_sirasi(str(a["tur"]))
	var ob := _tur_sirasi(str(b["tur"]))
	if oa != ob:
		return oa < ob
	# Aynı anda iki ok (Kıskaç çifti): yön sırası sabit olsun, tekrar birebir kalsın.
	if oa == 3:
		return int(a.get("yon", 0)) < int(b.get("yon", 0))
	return false


static func _tur_sirasi(tur: String) -> int:
	match tur:
		"bolum":
			return 0
		"ayna_hakki":
			return 1
		"duyuru":
			return 2
		"ok":
			return 3
	return 4


# --- Küçük yardımcılar ---

static func _olcu_basi(analiz: RitimAnalizi, t: float) -> bool:
	for d in analiz.olcu_baslari:
		if absf(float(d) - t) <= 0.001:
			return true
	return false


static func _guc(analiz: RitimAnalizi, t: float) -> float:
	var g := 0.0
	for v in analiz.vurgular:
		if absf(float(v["t"]) - t) <= 0.045:
			g = maxf(g, float(v["guc"]))
	return g


static func _olcu_suresi(analiz: RitimAnalizi) -> float:
	var araliklar := PackedFloat64Array()
	for i in range(1, analiz.olcu_baslari.size()):
		var f := analiz.olcu_baslari[i] - analiz.olcu_baslari[i - 1]
		if f > 0.05:
			araliklar.append(f)
	if not araliklar.is_empty():
		return _medyan(araliklar)
	if analiz.bpm > 0.0:
		return 4.0 * 60.0 / analiz.bpm
	return 2.0


static func _vurus_suresi(analiz: RitimAnalizi) -> float:
	var araliklar := PackedFloat64Array()
	for i in range(1, analiz.vuruslar.size()):
		var f := analiz.vuruslar[i] - analiz.vuruslar[i - 1]
		if f > 0.02:
			araliklar.append(f)
	if not araliklar.is_empty():
		return _medyan(araliklar)
	if analiz.bpm > 0.0:
		return 60.0 / analiz.bpm
	return 0.5


static func _medyan(degerler: PackedFloat64Array) -> float:
	var kopya := degerler.duplicate()
	kopya.sort()
	var n := kopya.size()
	if n == 0:
		return 0.0
	if n % 2 == 1:
		return kopya[n / 2]
	return 0.5 * (kopya[n / 2 - 1] + kopya[n / 2])


static func _aralikta(t: float, bas: float, bit: float) -> bool:
	return t >= bas - 0.001 and t < bit - 0.001


static func _enerji_sirala(a: Dictionary, b: Dictionary) -> bool:
	if is_equal_approx(float(a["e"]), float(b["e"])):
		return int(a["kume"]) < int(b["kume"])
	return float(a["e"]) > float(b["e"])


static func _aday_sirala(a: Dictionary, b: Dictionary) -> bool:
	var pa := float(a["guc"]) + (0.4 if bool(a["olcu"]) else 0.0)
	var pb := float(b["guc"]) + (0.4 if bool(b["olcu"]) else 0.0)
	if is_equal_approx(pa, pb):
		return float(a["t"]) < float(b["t"])
	return pa > pb


static func _slot_sirala(a: Dictionary, b: Dictionary) -> bool:
	return float(a["t"]) < float(b["t"])

extends TestTemel

# Ritim koreografi motoru testleri (deneme/ritim/):
#   godot --headless --path . --script res://testler/calistir.gd -- test_koreografi
# Analiz sözlükten kurulur; sentetik: 120 BPM, 4/4, intro/verse/chorus/verse/chorus/outro,
# iki nakarat aynı kümede.

const SURE := 64.0
const VURUS := 0.5      # 120 BPM
const OLCU := 2.0       # 4/4


# --- ortak yardımcılar ---

func _enerji_dizisi(sure: float, sabit: float) -> Array:
	var d := []
	var n := int(round(sure / 0.1))
	for i in n:
		d.append(sabit)
	return d


# Verilen enerji eğrisiyle 0,1 sn adımlı dizi.
func _enerji_egrisi(sure: float) -> Array:
	var d := []
	var n := int(round(sure / 0.1))
	for i in n:
		var t := float(i) * 0.1
		var e := 0.15
		if t >= 16.0 and t < 32.0:
			e = 0.9
		elif t >= 40.0 and t < 56.0:
			e = 0.85
		elif t >= 8.0 and t < 16.0:
			e = 0.5
		elif t >= 32.0 and t < 40.0:
			e = 0.55
		elif t >= 56.0:
			e = 0.2
		d.append(e)
	return d


# Tam analiz: 120 BPM, dörtte bir vuruşlar (0,5 sn), iki ölçülük cümleler.
func _analiz_sozlugu() -> Dictionary:
	var vuruslar := []
	var olcu_baslari := []
	for i in int(SURE / VURUS):
		var t := float(i) * VURUS
		vuruslar.append(t)
		if i % 4 == 0:
			olcu_baslari.append(t)
	var vurgular := []
	for i in int(SURE / VURUS):
		var t := float(i) * VURUS
		# vuruşta güçlü perkusif, çeyrek sonra hafif melodik (hepsi ¼ ızgarada)
		vurgular.append({"t": t, "guc": 0.5 if i % 4 else 0.95, "tur": "perkusif"})
		vurgular.append({"t": t + 0.25, "guc": 0.3, "tur": "melodik"})
	return {
		"surum": 2,
		"sure": SURE,
		"bpm": 120.0,
		"vuruslar": vuruslar,
		"olcu_baslari": olcu_baslari,
		"vurgular": vurgular,
		"bolumler": [
			{"bas": 0.0, "bit": 8.0, "etiket": "intro", "kume": 0},
			{"bas": 8.0, "bit": 16.0, "etiket": "verse", "kume": 1},
			{"bas": 16.0, "bit": 32.0, "etiket": "chorus", "kume": 2},
			{"bas": 32.0, "bit": 40.0, "etiket": "verse", "kume": 3},
			{"bas": 40.0, "bit": 56.0, "etiket": "chorus", "kume": 2},
			{"bas": 56.0, "bit": 64.0, "etiket": "outro", "kume": 4},
		],
		"enerji": {"adim": 0.1, "degerler": _enerji_egrisi(SURE)},
		"kaynak": {"vurus": "test", "bolum": "test", "vurgu": "test"},
	}


func _basit_veri(vuruslar: Array, sure: float) -> Dictionary:
	return {
		"surum": 2,
		"sure": sure,
		"bpm": 120.0,
		"vuruslar": vuruslar,
		"olcu_baslari": [0.0],
		"vurgular": [],
		"bolumler": [{"bas": 0.0, "bit": sure, "etiket": "verse", "kume": 0}],
		"enerji": {"adim": 0.1, "degerler": _enerji_dizisi(sure, 0.5)},
		"kaynak": {"vurus": "test", "bolum": "test", "vurgu": "test"},
	}


func _analiz() -> RitimAnalizi:
	return RitimAnalizi.sozlukten(_analiz_sozlugu())


# --- Görev 2: analiz okuyucu ---

func test_analiz_v2_okunur() -> void:
	var a := _analiz()
	dogrula(a != null, "v2 analiz okunmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	dogrula(is_equal_approx(a.sure, SURE), "süre okunmalı (%.1f)" % a.sure)
	dogrula(is_equal_approx(a.bpm, 120.0), "BPM okunmalı (%.1f)" % a.bpm)
	dogrula(a.vuruslar.size() == 128, "128 vuruş okunmalı (%d)" % a.vuruslar.size())
	dogrula(a.olcu_baslari.size() == 32, "32 ölçü başı okunmalı (%d)" % a.olcu_baslari.size())
	dogrula(a.bolumler.size() == 6, "6 bölüm okunmalı (%d)" % a.bolumler.size())
	dogrula(a.vurgular.size() == 256, "256 vurgu okunmalı (%d)" % a.vurgular.size())
	dogrula(is_equal_approx(a.enerji_adim, 0.1), "enerji adımı okunmalı")
	dogrula(a.enerji.size() == 640, "enerji örnekleri okunmalı (%d)" % a.enerji.size())
	if a.bolumler.size() == 6:
		dogrula(int(a.bolumler[2]["kume"]) == int(a.bolumler[4]["kume"]), "iki nakarat aynı kümede olmalı")
		dogrula(str(a.bolumler[0]["etiket"]) == "intro", "ilk bölüm intro olmalı")
	var enerji := a.enerji_ort(16.0, 32.0)
	dogrula(absf(enerji - 0.9) <= 0.02, "nakarat enerjisi 0,9 olmalı (%.2f)" % enerji)


func test_analiz_bos_veri_null() -> void:
	var a := RitimAnalizi.sozlukten({})
	dogrula(a == null, "boş sözlük null dönmeli")
	dogrula(RitimAnalizi.son_hata != "", "hata metni yazılmalı")


func test_analiz_bozuk_null() -> void:
	dogrula(RitimAnalizi.yukle("res://build/ritim/olmayan_dosya.json") == null, "olmayan dosya null dönmeli")
	dogrula(RitimAnalizi.son_hata != "", "olmayan dosyada hata metni olmalı")
	var yol := "res://build/ritim/tmp/bozuk_analiz.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/ritim/tmp"))
	var dosya := FileAccess.open(yol, FileAccess.WRITE)
	if dosya == null:
		dogrula(false, "geçici dosya yazılamadı")
		return
	dosya.store_string("{ bozuk json")
	dosya.close()
	dogrula(RitimAnalizi.yukle(yol) == null, "bozuk JSON null dönmeli")
	dogrula(RitimAnalizi.son_hata != "", "bozuk JSON'da hata metni olmalı")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(yol))


func test_izgara_bosluk_tamamlanir() -> void:
	var vuruslar := [0.0, 0.5, 1.0, 1.5, 2.0, 5.0, 5.5]
	var a := RitimAnalizi.sozlukten(_basit_veri(vuruslar, 6.0))
	dogrula(a != null, "analiz kurulmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	var izgara := a.izgara()
	var beklenen := [0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 5.5]
	dogrula(izgara.size() == beklenen.size(), "boşluk doldurulmalı (%d nokta, beklenen %d)" % [izgara.size(), beklenen.size()])
	for i in mini(izgara.size(), beklenen.size()):
		dogrula(absf(izgara[i] - float(beklenen[i])) <= 1e-6, "%d. nokta %.3f olmalı (%.3f)" % [i, beklenen[i], izgara[i]])


func test_alt_izgara_ceyrek() -> void:
	var a := RitimAnalizi.sozlukten(_basit_veri([0.0, 0.5, 1.0], 1.5))
	dogrula(a != null, "analiz kurulmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	var alt := a.alt_izgara(4)
	dogrula(alt.size() == 9, "çeyrek ızgara 9 nokta olmalı (%d)" % alt.size())
	if alt.size() != 9:
		return
	for i in 9:
		dogrula(absf(alt[i] - 0.125 * float(i)) <= 1e-6, "%d. çeyrek nokta %.3f olmalı (%.3f)" % [i, 0.125 * i, alt[i]])


# --- Görev 3: koreografi motoru ---

func _harita(zorluk: int) -> Array[Dictionary]:
	var a := _analiz()
	if a == null:
		return []
	return RitimKoreografi.olustur(a, zorluk)


func _bolum_oklari(harita: Array[Dictionary], bolum: int) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for olay in harita:
		if str(olay.get("tur", "")) == "ok" and int(olay.get("bolum", -1)) == bolum:
			sonuc.append(olay)
	return sonuc


func _saldiri_bul(harita: Array[Dictionary], ad: String) -> int:
	for olay in harita:
		if str(olay.get("tur", "")) == "bolum" and str(olay.get("saldiri", "")) == ad:
			return int(olay["bolum"])
	return -1


func _olay_esit(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for anahtar in a:
		if not b.has(anahtar):
			return false
		var x = a[anahtar]
		var y = b[anahtar]
		if typeof(x) == TYPE_FLOAT or typeof(y) == TYPE_FLOAT:
			if absf(float(x) - float(y)) > 1e-6:
				return false
		elif typeof(x) != typeof(y) or x != y:
			return false
	return true


func test_koreografi_deterministik() -> void:
	var a := _harita(RitimKoreografi.ZOR)
	var b := _harita(RitimKoreografi.ZOR)
	dogrula(a.size() > 0, "harita boş olmamalı")
	dogrula(a.size() == b.size(), "iki çağrı aynı sayıda olay vermeli (%d / %d)" % [a.size(), b.size()])
	for i in mini(a.size(), b.size()):
		dogrula(_olay_esit(a[i], b[i]), "%d. olay iki çağrıda aynı olmalı (%s)" % [i, a[i].get("tur", "?")])


func test_ayni_kume_ayni_desen() -> void:
	var harita := _harita(RitimKoreografi.ZOR)
	var bir := _bolum_oklari(harita, 2)  # ilk nakarat (küme 2)
	var iki := _bolum_oklari(harita, 4)  # ikinci nakarat (küme 2)
	dogrula(bir.size() > 0 and iki.size() > 0, "iki nakaratta da ok olmalı (%d / %d)" % [bir.size(), iki.size()])
	var n := mini(bir.size(), iki.size())
	var bas1 := float(_analiz().bolumler[2]["bas"])
	var bas2 := float(_analiz().bolumler[4]["bas"])
	for i in n:
		var goreli1 := float(bir[i]["zaman"]) - bas1
		var goreli2 := float(iki[i]["zaman"]) - bas2
		dogrula(absf(goreli1 - goreli2) <= 0.001, "%d. ok göreli zamanda aynı olmalı (%.3f / %.3f)" % [i, goreli1, goreli2])
		dogrula(int(bir[i]["yon"]) == int(iki[i]["yon"]), "%d. ok yönü aynı olmalı" % i)
		dogrula(str(bir[i]["saldiri"]) == str(iki[i]["saldiri"]), "%d. saldırı aynı olmalı" % i)
		dogrula(bool(bir[i]["isirik"]) == bool(iki[i]["isirik"]), "%d. ısırık aynı olmalı" % i)


func test_oklar_izgarada() -> void:
	var a := _analiz()
	var harita := RitimKoreografi.olustur(a, RitimKoreografi.ZOR)
	var alt := a.alt_izgara(4)
	dogrula(not harita.is_empty(), "harita boş olmamalı")
	for olay in harita:
		if str(olay.get("tur", "")) != "ok":
			continue
		var en := 1e9
		for nokta in alt:
			en = minf(en, absf(float(olay["zaman"]) - nokta))
		dogrula(en <= 0.001, "ok %.3f ızgarada değil (en yakın %.4f)" % [float(olay["zaman"]), en])


func test_adillik_bosluklari() -> void:
	var harita := _harita(RitimKoreografi.ZOR)
	var oklar: Array[Dictionary] = []
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			oklar.append(olay)
	dogrula(oklar.size() > 2, "adillik için yeterli ok olmalı (%d)" % oklar.size())
	for i in range(1, oklar.size()):
		var onceki := oklar[i - 1]
		var simdiki := oklar[i]
		var ayni_cift := bool(onceki["isirik"]) and bool(simdiki["isirik"]) \
			and int(onceki["cift"]) == int(simdiki["cift"])
		if ayni_cift:
			continue
		var dt := float(simdiki["zaman"]) - float(onceki["zaman"])
		var ayni := int(simdiki["yon"]) == int(onceki["yon"])
		var ters := int(simdiki["yon"]) == Yon.ters(int(onceki["yon"]))
		var gereken := RitimKoreografi.TERS_BOSLUK
		if ayni:
			gereken = RitimKoreografi.AYNI_YON_BOSLUK
		elif not ters:
			gereken = RitimKoreografi.KOMSU_BOSLUK
		dogrula(dt >= gereken - 0.0001, "%d. ok çok yakın (%.3f < %.2f)" % [i, dt, gereken])


# Kullanıcı (2026-12-11): Kıskaç şimdilik ritim modunda yok (aynayı kullanmaya fırsat olmuyor).
func test_kiskac_yok() -> void:
	for zorluk in [RitimKoreografi.KOLAY, RitimKoreografi.ZOR, RitimKoreografi.UZMAN]:
		for olay in _harita(zorluk):
			dogrula(str(olay.get("saldiri", "")) != "KISKAC", "Kıskaç gelmemeli (zorluk %d)" % zorluk)
			dogrula(str(olay.get("tur", "")) != "ayna_hakki", "ayna hakkı olmamalı (zorluk %d)" % zorluk)
			dogrula(not bool(olay.get("isirik", false)), "ısırık olmamalı (zorluk %d)" % zorluk)


# Kullanıcı (2026-12-11): ritim hissi kalkanı vuruşta ÇEVİRMEKTEN gelir; aynı yönden ardışık ok
# hareket yaptırmaz. Her ok bir öncekinden farklı yönden gelir.
func test_her_ok_bir_donus() -> void:
	for zorluk in [RitimKoreografi.KOLAY, RitimKoreografi.ZOR, RitimKoreografi.UZMAN]:
		var onceki: Dictionary = {}
		for olay in _harita(zorluk):
			if str(olay.get("tur", "")) != "ok":
				continue
			if not onceki.is_empty():
				dogrula(int(olay["yon"]) != int(onceki["yon"]),
					"%.3f sn: ok önceki okla aynı yönden (%d, zorluk %d)" % [float(olay["zaman"]), int(olay["yon"]), zorluk])
			onceki = olay


func test_pingpong_isik_sirasi_ok_sirasi() -> void:
	var harita := _harita(RitimKoreografi.ZOR)
	var bolum := _saldiri_bul(harita, "PINGPONG")
	dogrula(bolum >= 0, "PINGPONG bölümü olmalı")
	if bolum < 0:
		return
	var isiklar: Array[int] = []
	var oklar: Array[int] = []
	for olay in harita:
		if int(olay.get("bolum", -1)) != bolum:
			continue
		if str(olay.get("tur", "")) == "duyuru":
			isiklar.append(int(olay["yon"]))
		elif str(olay.get("tur", "")) == "ok":
			oklar.append(int(olay["yon"]))
	dogrula(not oklar.is_empty(), "PINGPONG bölümünde ok olmalı")
	dogrula(isiklar.size() == oklar.size(), "ışık ve ok sayısı eşit olmalı (%d / %d)" % [isiklar.size(), oklar.size()])
	for i in mini(isiklar.size(), oklar.size()):
		dogrula(isiklar[i] == oklar[i], "%d. ışık yönü okla aynı olmalı" % i)


func test_enerji_hizi() -> void:
	var harita := _harita(RitimKoreografi.ZOR)
	var nakarat := _bolum_oklari(harita, 2)
	var giris := _bolum_oklari(harita, 0)
	dogrula(not nakarat.is_empty() and not giris.is_empty(), "iki bölümde de ok olmalı")
	if nakarat.is_empty() or giris.is_empty():
		return
	dogrula(float(nakarat[0]["varis"]) < float(giris[0]["varis"]),
		"yüksek enerjili bölümün varışı kısa olmalı (%.2f / %.2f)" % [float(nakarat[0]["varis"]), float(giris[0]["varis"])])


# 1b-2: oklar hızlansın. Orta zorlukta normal okun uçuşu 0,6–1,1 sn arasında kalmalı;
# Aldatmaca ve Kuşatma kendi çarpanlarını taşır, bu testte sayılmaz.
func test_varis_araligi() -> void:
	var harita := _harita(RitimKoreografi.ZOR)
	dogrula(not harita.is_empty(), "harita boş olmamalı")
	for olay in harita:
		if str(olay.get("tur", "")) != "ok":
			continue
		var saldiri := str(olay.get("saldiri", ""))
		if saldiri == "ALDATMACA" or saldiri == "KUSATMA":
			continue
		var varis := float(olay["varis"])
		dogrula(varis >= 0.6 - 0.0001 and varis <= 1.1 + 0.0001,
			"ok uçuşu 0,6–1,1 sn olmalı (%.3f, saldırı %s)" % [varis, saldiri])


# --- 1b-2: salvo / zincir karışımı ---

func _slot(t: float, guc: float, tur: String, olcu := false) -> Dictionary:
	return {"t": t, "guc": guc, "tur": tur, "olcu": olcu, "cumle": 0}


# Güçlü perkusif + 0,2 sn arayla iki yuva salvo olur: her ok 90° döner.
# Sonrasındaki hafif diziler zincirdir: ilk dört ok aynı yönde akar.
func test_karisim_salvo_ve_zincir() -> void:
	var slotlar: Array[Dictionary] = [
		_slot(0.0, 0.95, "perkusif", true),
		_slot(0.2, 0.5, "perkusif"),
		_slot(0.4, 0.3, "melodik"),
		_slot(1.0, 0.3, "melodik"),
		_slot(1.5, 0.3, "melodik"),
		_slot(2.0, 0.3, "melodik"),
		_slot(2.5, 0.3, "melodik"),
		_slot(3.0, 0.3, "melodik"),
		_slot(3.5, 0.3, "melodik"),
	]
	var yonler: Array[int] = RitimDesenleri.karisim_yonleri(slotlar, 0)
	dogrula(yonler.size() == slotlar.size(), "her slot için yön dönmeli (%d/%d)" % [yonler.size(), slotlar.size()])
	if yonler.size() != slotlar.size():
		return
	var donus := posmod(yonler[1] - yonler[0], 4)
	dogrula(donus == 1 or donus == 3, "salvo 90° dönmeli (ilk fark %d)" % donus)
	for k in range(1, 3):
		dogrula(posmod(yonler[k] - yonler[k - 1], 4) == donus, "%d. salvo oku 90° dönmeli" % k)
	for k in range(3, 7):
		dogrula(yonler[k] == yonler[3], "%d. zincir oku ilk dörtle aynı yönde olmalı (%d / %d)" % [k, yonler[k], yonler[3]])


# Sentetik haritada Fırtına bölümünde 0,6 sn içinde üç ayrı yönden ok gelmeli.
func test_firtina_salvo_var() -> void:
	var harita := _harita(RitimKoreografi.UZMAN)
	var bolum := _saldiri_bul(harita, "FIRTINA")
	dogrula(bolum >= 0, "FIRTINA bölümü olmalı")
	if bolum < 0:
		return
	var oklar := _bolum_oklari(harita, bolum)
	dogrula(oklar.size() >= 3, "FIRTINA'da yeterli ok olmalı (%d)" % oklar.size())
	var bulundu := false
	for i in oklar.size():
		var yonler := {}
		for j in range(i, oklar.size()):
			if float(oklar[j]["zaman"]) - float(oklar[i]["zaman"]) > 0.6 + 0.0001:
				break
			yonler[int(oklar[j]["yon"])] = true
		if yonler.size() >= 3:
			bulundu = true
			break
	dogrula(bulundu, "FIRTINA'da 0,6 sn içinde 3 farklı yönden ok olmalı")


# Üç yüksek enerjili küme: Aldatmaca en çok ZOR'da, yalnız üçüncü kümede.
func _uc_yuksek_kume_sozlugu() -> Dictionary:
	var veri := _analiz_sozlugu()
	veri["bolumler"] = [
		{"bas": 0.0, "bit": 8.0, "etiket": "intro", "kume": 0},
		{"bas": 8.0, "bit": 16.0, "etiket": "chorus", "kume": 1},
		{"bas": 16.0, "bit": 32.0, "etiket": "chorus", "kume": 2},
		{"bas": 32.0, "bit": 48.0, "etiket": "chorus", "kume": 3},
		{"bas": 48.0, "bit": 64.0, "etiket": "chorus", "kume": 4},
	]
	var d := []
	for i in int(SURE / 0.1):
		d.append(0.15 if float(i) * 0.1 < 8.0 else 0.9)
	veri["enerji"] = {"adim": 0.1, "degerler": d}
	return veri


func test_aldatmaca_yalniz_zorda() -> void:
	var a := RitimAnalizi.sozlukten(_uc_yuksek_kume_sozlugu())
	dogrula(a != null, "üç kümeli analiz kurulmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	for zorluk in [RitimKoreografi.KOLAY, RitimKoreografi.ZOR]:
		var harita := RitimKoreografi.olustur(a, zorluk)
		for olay in harita:
			if str(olay.get("tur", "")) == "bolum":
				dogrula(str(olay.get("saldiri", "")) != "ALDATMACA",
					"%d zorlukta Aldatmaca bölümü olmamalı" % zorluk)
		# Üçüncü yüksek küme ZOR dışında Fırtına'ya düşer.
		var ucuncu := _saldiri_bul_bolum(harita, 3)
		dogrula(ucuncu == "FIRTINA", "%d zorlukta 3. küme FIRTINA olmalı (%s)" % [zorluk, ucuncu])
	var zor := RitimKoreografi.olustur(a, RitimKoreografi.UZMAN)
	var kumeler := {}
	for olay in zor:
		if str(olay.get("tur", "")) == "bolum" and str(olay.get("saldiri", "")) == "ALDATMACA":
			kumeler[int(a.bolumler[int(olay["bolum"])]["kume"])] = true
	dogrula(kumeler.size() == 1, "ZOR'da tam bir Aldatmaca kümesi olmalı (%d)" % kumeler.size())
	dogrula(kumeler.has(3), "Aldatmaca üçüncü yüksek kümede olmalı")


func _saldiri_bul_bolum(harita: Array[Dictionary], bolum: int) -> String:
	for olay in harita:
		if str(olay.get("tur", "")) == "bolum" and int(olay.get("bolum", -1)) == bolum:
			return str(olay.get("saldiri", ""))
	return ""


func _ok_sayisi(harita: Array[Dictionary]) -> int:
	var sayi := 0
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			sayi += 1
	return sayi


func test_zorluk_yogunluk() -> void:
	var kolay := _ok_sayisi(_harita(RitimKoreografi.KOLAY))
	var orta := _ok_sayisi(_harita(RitimKoreografi.ZOR))
	var zor := _ok_sayisi(_harita(RitimKoreografi.UZMAN))
	dogrula(kolay < orta, "KOLAY (%d) < ORTA (%d) olmalı" % [kolay, orta])
	dogrula(orta < zor, "ORTA (%d) < ZOR (%d) olmalı" % [orta, zor])


func test_bos_analiz_bos_harita() -> void:
	var a := RitimAnalizi.sozlukten(_basit_veri([], 10.0))
	dogrula(a != null, "boş analiz kurulmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	var harita := RitimKoreografi.olustur(a, RitimKoreografi.ZOR)
	dogrula(harita.is_empty(), "boş analiz boş harita vermeli (%d olay)" % harita.size())


# Kullanıcı ilk denemede "yavaş" dedi: orta zorlukta nakarat yaklaşık her vuruşa, kıta iki
# vuruşa bir ok almalı (Kıskaç çiftinin iki oku tek varış sayılır).
func _varis_sayisi(harita: Array[Dictionary], bolum: int) -> int:
	var anlar := {}
	for o in _bolum_oklari(harita, bolum):
		anlar[snappedf(float(o["zaman"]), 0.001)] = true
	return anlar.size()


func test_yogunluk_muzige_yetisir() -> void:
	var orta := _harita(RitimKoreografi.ZOR)
	var nakarat := _varis_sayisi(orta, 2)  # 16–32 sn, 32 vuruş, enerji 0,9
	var kita := _varis_sayisi(orta, 1)     # 8–16 sn, 16 vuruş, enerji 0,5
	dogrula(nakarat >= 30, "orta nakaratta vuruş başına ~1 varış olmalı (32 vuruşta %d)" % nakarat)
	# Kıta Ping-Pong: yuvaların yarısı ışık, yarısı ok (iki vuruşta bir ok).
	dogrula(kita >= 8, "orta kıtada iki vuruşta bir varış olmalı (16 vuruşta %d)" % kita)
	var kolay := _varis_sayisi(_harita(RitimKoreografi.KOLAY), 2)
	dogrula(kolay >= 28, "kolay nakaratta vuruş başına ~1 varış olmalı (32 vuruşta %d)" % kolay)
	# ZOR: sentetik ızgarada vuruş başına iki aday var (vuruş + sekizlik); hepsi dolmalı.
	var zor := _varis_sayisi(_harita(RitimKoreografi.UZMAN), 2)
	dogrula(zor >= 64, "zor nakaratta vuruş başına 2 varış olmalı (32 vuruşta %d)" % zor)


# 1b-2: perkusif varken eskiden yalnız perkusifler aday oluyordu; melodik/vokal
# vurgular hiç ok almıyordu. Artık melodik vurgular da aday (gücü ağırlıklı).
func test_melodik_vurgu_da_ok_alir() -> void:
	var harita := _harita(RitimKoreografi.UZMAN)
	var nakarat := _bolum_oklari(harita, 2)  # 16–32 sn nakarat
	dogrula(nakarat.size() > 0, "nakaratta ok olmalı")
	if nakarat.is_empty():
		return
	var melodik := {}
	for v in _analiz_sozlugu()["vurgular"]:
		if str(v["tur"]) == "melodik":
			melodik[snappedf(float(v["t"]), 0.001)] = true
	var sayi := 0
	for ok in nakarat:
		if melodik.has(snappedf(float(ok["zaman"]), 0.001)):
			sayi += 1
	var oran := float(sayi) / float(nakarat.size())
	dogrula(oran >= 0.3, "seçilen slotların en az %%30'u melodik vurgu olmalı (%.2f, %d/%d)" % [oran, sayi, nakarat.size()])


# Kullanıcı (2026-12-11): kolayda bile "erken" birikiyordu; refleks kulaktan gelir. Kolay yalnız
# vuruşlarda (dörtlük), orta vuruşlar + yalnız güçlü davuldaki ara notalar.
func test_kolay_yalniz_vuruslarda() -> void:
	var a := _analiz()
	var vuruslar := a.izgara()
	for olay in RitimKoreografi.olustur(a, RitimKoreografi.KOLAY):
		if str(olay.get("tur", "")) != "ok":
			continue
		var t := float(olay["zaman"])
		var i := vuruslar.bsearch(t)
		var en := 1e9
		for k in [i - 1, i]:
			if k >= 0 and k < vuruslar.size():
				en = minf(en, absf(vuruslar[k] - t))
		dogrula(en <= 0.001, "kolayda ok vuruşta olmalı (%.3f sn, en yakın vuruşa %.3f)" % [t, en])


func test_orta_ara_notalar_yalniz_guclu_davulda() -> void:
	for z in [RitimKoreografi.ORTA, RitimKoreografi.ZOR]:
		_ara_notalar_esikte(z)


# Zorluk 2026-12-11'de kaydı: yeni ORTA kolay ile eski orta (şimdi ZOR) arasında.
func test_yeni_orta_kolay_ile_zor_arasinda() -> void:
	var kolay := _ok_sayisi(_harita(RitimKoreografi.KOLAY))
	var orta := _ok_sayisi(_harita(RitimKoreografi.ORTA))
	var zor := _ok_sayisi(_harita(RitimKoreografi.ZOR))
	dogrula(kolay <= orta and orta < zor, "KOLAY (%d) ≤ ORTA (%d) < ZOR (%d) olmalı" % [kolay, orta, zor])


func _ara_notalar_esikte(zorluk: int) -> void:
	var a := _analiz()
	var vuruslar := a.izgara()
	for olay in RitimKoreografi.olustur(a, zorluk):
		if str(olay.get("tur", "")) != "ok":
			continue
		var t := float(olay["zaman"])
		var vurusta := false
		for v in vuruslar:
			if absf(v - t) <= 0.001:
				vurusta = true
				break
		if vurusta:
			continue
		var guclu_davul := false
		for v in a.vurgular:
			if absf(float(v["t"]) - t) <= 0.001 and str(v["tur"]) == "perkusif" \
				and float(v["guc"]) >= RitimKoreografi.ARA_ESIK[zorluk]:
				guclu_davul = true
		dogrula(guclu_davul, "ortada ara nota yalnız güçlü davulda olmalı (%.3f sn)" % t)


# --- Uzun notalar (A: düz tutma) ---

# Sentetik analize `uzunlar` ekleyen yardımcı (sürüm 3).
func _uzun_analizi(uzunlar: Array) -> Dictionary:
	var veri := _analiz_sozlugu()
	veri["surum"] = 3
	veri["uzunlar"] = uzunlar
	return veri


func _uzun_harita(uzunlar: Array, zorluk: int) -> Array[Dictionary]:
	var a := RitimAnalizi.sozlukten(_uzun_analizi(uzunlar))
	dogrula(a != null, "v3 analiz okunmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return []
	return RitimKoreografi.olustur(a, zorluk)


func _uzun_sayisi(harita: Array[Dictionary]) -> int:
	var sayi := 0
	for olay in harita:
		if str(olay.get("tur", "")) == "ok" and float(olay.get("bitis", 0.0)) > 0.0:
			sayi += 1
	return sayi


# Verilen zaman aralığında başlayan uzun nota sayısı (tekrar kopyası hariç tutulur).
func _uzun_sayisi_aralik(harita: Array[Dictionary], bas: float, bit: float) -> int:
	var sayi := 0
	for olay in harita:
		if str(olay.get("tur", "")) != "ok" or float(olay.get("bitis", 0.0)) <= 0.0:
			continue
		var t := float(olay["zaman"])
		if t >= bas - 0.001 and t < bit - 0.001:
			sayi += 1
	return sayi


func _bolum_uzunu(harita: Array[Dictionary], bolum: int) -> Dictionary:
	for olay in harita:
		if str(olay.get("tur", "")) == "ok" and int(olay.get("bolum", -1)) == bolum \
			and float(olay.get("bitis", 0.0)) > 0.0:
			return olay
	return {}


func test_analiz_v3_uzunlar_okunur() -> void:
	var a := RitimAnalizi.sozlukten(_uzun_analizi([{"bas": 18.0, "bit": 20.0, "guc": 0.8}]))
	dogrula(a != null, "v3 analiz okunmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	dogrula(a.uzunlar.size() == 1, "bir uzun okunmalı (%d)" % a.uzunlar.size())
	if a.uzunlar.is_empty():
		return
	dogrula(is_equal_approx(float(a.uzunlar[0]["bas"]), 18.0), "uzun bas okunmalı (%.3f)" % float(a.uzunlar[0]["bas"]))
	dogrula(is_equal_approx(float(a.uzunlar[0]["bit"]), 20.0), "uzun bit okunmalı (%.3f)" % float(a.uzunlar[0]["bit"]))
	dogrula(is_equal_approx(float(a.uzunlar[0]["guc"]), 0.8), "uzun guc okunmalı (%.3f)" % float(a.uzunlar[0]["guc"]))
	# Sürüm 1/2 dosyalarında uzunlar boştur (eski analizler de açılabilsin).
	var v2 := RitimAnalizi.sozlukten(_analiz_sozlugu())
	dogrula(v2 != null, "v2 analiz okunmalı: " + RitimAnalizi.son_hata)
	if v2 != null:
		dogrula(v2.uzunlar.is_empty(), "v2 analizde uzunlar boş olmalı (%d)" % v2.uzunlar.size())


func test_uzun_nota_haritada() -> void:
	var harita := _uzun_harita([{"bas": 18.0, "bit": 20.0, "guc": 0.8}], RitimKoreografi.ZOR)
	dogrula(not harita.is_empty(), "harita boş olmamalı")
	# Tüm ok olaylarında `bitis` alanı bulunur (normal hamlede 0,0).
	var bitis_alani := true
	for olay in harita:
		if str(olay.get("tur", "")) == "ok" and not olay.has("bitis"):
			bitis_alani = false
	dogrula(bitis_alani, "her ok olayında bitis alanı olmalı")
	dogrula(_uzun_sayisi_aralik(harita, 18.0, 20.0) == 1,
		"uzun aralığında tam bir uzun nota olmalı (%d)" % _uzun_sayisi_aralik(harita, 18.0, 20.0))
	var uzun := _bolum_uzunu(harita, 2)
	if uzun.is_empty():
		return
	dogrula(absf(float(uzun["zaman"]) - 18.0) <= 0.001, "uzun nota 18,0'da başlamalı (%.3f)" % float(uzun["zaman"]))
	dogrula(absf(float(uzun["bitis"]) - 20.0) <= 0.001, "uzun nota 20,0'da bitmeli (%.3f)" % float(uzun["bitis"]))
	for olay in harita:
		if str(olay.get("tur", "")) != "ok":
			continue
		var t := float(olay["zaman"])
		if t > 18.0 + 0.001 and t < 20.22:
			dogrula(false, "uzun nota sırasında başka hamle olmamalı (%.3f sn)" % t)


func test_uzun_nota_kolayda_kisa_atlanir() -> void:
	# 2 vuruşluk uzun: KOLAY'da en az 3 vuruş istenir, ORTA'da en az 2.
	var uzunlar := [{"bas": 18.0, "bit": 19.0, "guc": 0.8}]
	var kolay := _uzun_harita(uzunlar, RitimKoreografi.KOLAY)
	dogrula(_uzun_sayisi_aralik(kolay, 18.0, 19.0) == 0,
		"KOLAY'da 2 vuruşluk uzun atlanmalı (%d)" % _uzun_sayisi_aralik(kolay, 18.0, 19.0))
	var orta := _uzun_harita(uzunlar, RitimKoreografi.ZOR)
	dogrula(_uzun_sayisi_aralik(orta, 18.0, 19.0) == 1,
		"ORTA'da 2 vuruşluk uzun olmalı (%d)" % _uzun_sayisi_aralik(orta, 18.0, 19.0))


func test_uzun_sonrasi_bosluk() -> void:
	var harita := _uzun_harita([{"bas": 18.0, "bit": 20.0, "guc": 0.8}], RitimKoreografi.ZOR)
	var uzun := _bolum_uzunu(harita, 2)
	dogrula(not uzun.is_empty(), "uzun nota bulunmalı")
	if uzun.is_empty():
		return
	var bitis := float(uzun["bitis"])
	var sonraki: Dictionary = {}
	for olay in harita:
		if str(olay.get("tur", "")) != "ok":
			continue
		if float(olay["zaman"]) > bitis + 0.001:
			sonraki = olay
			break
	dogrula(not sonraki.is_empty(), "uzundan sonra hamle olmalı")
	if sonraki.is_empty():
		return
	var dt := float(sonraki["zaman"]) - bitis
	var gereken := RitimKoreografi.gereken_bosluk(int(sonraki["yon"]), int(uzun["yon"]))
	dogrula(dt >= gereken - 0.0001,
		"uzun bitişinden sonraki hamle çok yakın (%.3f < %.2f)" % [dt, gereken])
	dogrula(int(sonraki["yon"]) != int(uzun["yon"]), "uzundan sonraki hamle farklı yönde olmalı")


func test_ayni_kume_uzun_ayni() -> void:
	# İki nakaratta göreli aynı yerde uzun: 16+2 = 18 ve 40+2 = 42.
	var harita := _uzun_harita([
		{"bas": 18.0, "bit": 20.0, "guc": 0.8},
		{"bas": 42.0, "bit": 44.0, "guc": 0.75},
	], RitimKoreografi.ZOR)
	var bir := _bolum_uzunu(harita, 2)
	var iki := _bolum_uzunu(harita, 4)
	dogrula(not bir.is_empty() and not iki.is_empty(), "iki nakaratta da uzun nota olmalı")
	if bir.is_empty() or iki.is_empty():
		return
	var bas1 := 16.0
	var bas2 := 40.0
	dogrula(absf((float(bir["zaman"]) - bas1) - (float(iki["zaman"]) - bas2)) <= 0.001,
		"iki nakaratta uzun göreli aynı zamanda başlamalı (%.3f / %.3f)" % [
			float(bir["zaman"]) - bas1, float(iki["zaman"]) - bas2])
	dogrula(absf((float(bir["bitis"]) - bas1) - (float(iki["bitis"]) - bas2)) <= 0.001,
		"iki nakaratta uzun göreli aynı zamanda bitmeli (%.3f / %.3f)" % [
			float(bir["bitis"]) - bas1, float(iki["bitis"]) - bas2])


# --- Kıvrık tutma (B: açılı sürükleme) ---

func test_analiz_v3_egim_okunur() -> void:
	var a := RitimAnalizi.sozlukten(_uzun_analizi([
		{"bas": 18.0, "bit": 20.0, "guc": 0.8, "egim": -1},
	]))
	dogrula(a != null, "v3 analiz okunmalı: " + RitimAnalizi.son_hata)
	if a != null and not a.uzunlar.is_empty():
		dogrula(int(a.uzunlar[0]["egim"]) == -1, "egim okunmalı (%d)" % int(a.uzunlar[0]["egim"]))
	var b := RitimAnalizi.sozlukten(_uzun_analizi([
		{"bas": 18.0, "bit": 20.0, "guc": 0.8},
	]))
	dogrula(b != null and not b.uzunlar.is_empty(), "egimsiz v3 analiz okunmalı")
	if b != null and not b.uzunlar.is_empty():
		dogrula(int(b.uzunlar[0]["egim"]) == 0, "egim yoksa 0 sayılmalı (%d)" % int(b.uzunlar[0]["egim"]))


func test_kolayda_kivrim_yok() -> void:
	var harita := _uzun_harita([{"bas": 18.0, "bit": 20.0, "guc": 0.8, "egim": 1}],
		RitimKoreografi.KOLAY)
	dogrula(not harita.is_empty(), "harita boş olmamalı")
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			dogrula(absf(float(olay.get("kivrim", 0.0))) <= 0.0001,
				"KOLAY'da kıvrım olmamalı (%.3f sn, %.3f)" % [float(olay["zaman"]), float(olay.get("kivrim", 0.0))])


func test_orta_kivrim_90() -> void:
	# 3 vuruşluk uzun (1,5 sn), egim 1: saat yönünde 90°.
	var harita := _uzun_harita([{"bas": 18.0, "bit": 19.5, "guc": 0.8, "egim": 1}],
		RitimKoreografi.ZOR)
	var uzun := _bolum_uzunu(harita, 2)
	dogrula(not uzun.is_empty(), "orta zorlukta kıvrık uzun nota olmalı")
	if uzun.is_empty():
		return
	dogrula(absf(float(uzun["kivrim"]) - PI * 0.5) <= 0.001,
		"kıvrım +90° olmalı (%.3f)" % float(uzun["kivrim"]))
	dogrula(int(uzun["bitis_yon"]) == posmod(int(uzun["yon"]) + 1, 4),
		"bitiş yönü saat yönünde komşu olmalı (%d → %d)" % [int(uzun["yon"]), int(uzun["bitis_yon"])])


func test_zor_kivrim_180() -> void:
	# 4 vuruşluk uzun (2,0 sn), egim -1: 180° (ters yön).
	var harita := _uzun_harita([{"bas": 18.0, "bit": 20.0, "guc": 0.8, "egim": -1}],
		RitimKoreografi.UZMAN)
	var uzun := _bolum_uzunu(harita, 2)
	dogrula(not uzun.is_empty(), "zor zorlukta kıvrık uzun nota olmalı")
	if uzun.is_empty():
		return
	dogrula(absf(absf(float(uzun["kivrim"])) - PI) <= 0.001,
		"kıvrım 180° olmalı (%.3f)" % float(uzun["kivrim"]))
	dogrula(int(uzun["bitis_yon"]) == Yon.ters(int(uzun["yon"])),
		"bitiş yönü ters olmalı (%d → %d)" % [int(uzun["yon"]), int(uzun["bitis_yon"])])


func test_kivrim_sonrasi_yon_farkli() -> void:
	var harita := _uzun_harita([{"bas": 18.0, "bit": 20.0, "guc": 0.8, "egim": 1}],
		RitimKoreografi.ZOR)
	var uzun := _bolum_uzunu(harita, 2)
	dogrula(not uzun.is_empty(), "kıvrık uzun nota bulunmalı")
	if uzun.is_empty():
		return
	var bitis := float(uzun["bitis"])
	var sonraki: Dictionary = {}
	for olay in harita:
		if str(olay.get("tur", "")) != "ok" or float(olay["zaman"]) <= bitis + 0.001:
			continue
		sonraki = olay
		break
	dogrula(not sonraki.is_empty(), "kıvrıktan sonra hamle olmalı")
	if sonraki.is_empty():
		return
	dogrula(int(sonraki["yon"]) != int(uzun["bitis_yon"]),
		"kıvrıktan sonraki hamle bitiş yönünden farklı olmalı (%d / %d)" % [
			int(sonraki["yon"]), int(uzun["bitis_yon"])])
	var gereken := RitimKoreografi.gereken_bosluk(int(sonraki["yon"]), int(uzun["bitis_yon"]))
	var dt := float(sonraki["zaman"]) - bitis
	dogrula(dt >= gereken - 0.0001,
		"kıvrık bitişinden sonraki hamle çok yakın (%.3f < %.2f)" % [dt, gereken])


func test_yol_acisi() -> void:
	var ok := {"yon": Yon.SAG, "zaman": 1.0, "bitis": 3.0, "kivrim": PI * 0.5}
	var a0 := Yon.aci(Yon.SAG)
	dogrula(absf(RitimKoreografi.yol_acisi(ok, 0.5) - a0) <= 1e-5, "başta yol yön açısında olmalı")
	dogrula(absf(RitimKoreografi.yol_acisi(ok, 2.0) - (a0 + PI * 0.25)) <= 1e-5,
		"ortada yol açısı yarı yolda olmalı (%.4f)" % RitimKoreografi.yol_acisi(ok, 2.0))
	dogrula(absf(RitimKoreografi.yol_acisi(ok, 3.0) - (a0 + PI * 0.5)) <= 1e-5,
		"sonda yol bitiş açısında olmalı (%.4f)" % RitimKoreografi.yol_acisi(ok, 3.0))
	dogrula(absf(RitimKoreografi.yol_acisi(ok, 4.0) - (a0 + PI * 0.5)) <= 1e-5,
		"bitişten sonra açı değişmemeli")


func test_ayni_kume_kivrim_ayni() -> void:
	# İkinci nakaratın kendi uzunu ters eğimli; tekrar kuralı ilk bölümün kıvrımını kopyalar.
	var harita := _uzun_harita([
		{"bas": 18.0, "bit": 20.0, "guc": 0.8, "egim": 1},
		{"bas": 42.0, "bit": 44.0, "guc": 0.75, "egim": -1},
	], RitimKoreografi.ZOR)
	var bir := _bolum_uzunu(harita, 2)
	var iki := _bolum_uzunu(harita, 4)
	dogrula(not bir.is_empty() and not iki.is_empty(), "iki nakaratta da kıvrık uzun olmalı")
	if bir.is_empty() or iki.is_empty():
		return
	dogrula(absf(float(bir["kivrim"]) - float(iki["kivrim"])) <= 0.001,
		"aynı kümede kıvrım aynı olmalı (%.3f / %.3f)" % [float(bir["kivrim"]), float(iki["kivrim"])])
	dogrula(float(bir["kivrim"]) > 0.0, "ilk bölümün eğimi saat yönünde olmalı (%.3f)" % float(bir["kivrim"]))

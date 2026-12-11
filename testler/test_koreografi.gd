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
	var a := _harita(RitimKoreografi.ORTA)
	var b := _harita(RitimKoreografi.ORTA)
	dogrula(a.size() > 0, "harita boş olmamalı")
	dogrula(a.size() == b.size(), "iki çağrı aynı sayıda olay vermeli (%d / %d)" % [a.size(), b.size()])
	for i in mini(a.size(), b.size()):
		dogrula(_olay_esit(a[i], b[i]), "%d. olay iki çağrıda aynı olmalı (%s)" % [i, a[i].get("tur", "?")])


func test_ayni_kume_ayni_desen() -> void:
	var harita := _harita(RitimKoreografi.ORTA)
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
	var harita := RitimKoreografi.olustur(a, RitimKoreografi.ORTA)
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
	var harita := _harita(RitimKoreografi.ORTA)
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
		var ters := int(simdiki["yon"]) == Yon.ters(int(onceki["yon"]))
		var gereken := 0.35 if ters else 0.25
		dogrula(dt >= gereken - 0.0001, "%d. ok çok yakın (%.3f < %.2f)" % [i, dt, gereken])


func test_kiskac_ayna_once() -> void:
	var harita := _harita(RitimKoreografi.ORTA)
	var bolum := _saldiri_bul(harita, "KISKAC")
	dogrula(bolum >= 0, "KISKAC bölümü olmalı")
	if bolum < 0:
		return
	var aynalar: Array[float] = []
	var isiriklar: Array[Dictionary] = []
	for olay in harita:
		if int(olay.get("bolum", -1)) != bolum:
			continue
		if str(olay.get("tur", "")) == "ayna_hakki":
			aynalar.append(float(olay["zaman"]))
		elif str(olay.get("tur", "")) == "ok" and bool(olay["isirik"]):
			isiriklar.append(olay)
	dogrula(not aynalar.is_empty(), "ayna hakkı verilmeli")
	dogrula(isiriklar.size() >= 2, "en az bir ısırık çifti olmalı (%d)" % isiriklar.size())
	if aynalar.is_empty() or isiriklar.size() < 2:
		return
	var ilk := float(isiriklar[0]["zaman"])
	dogrula(aynalar[0] <= ilk - 2.0 + 0.001, "ilk ısırıktan en az 1 ölçü önce ayna hakkı (ayna %.2f, ısırık %.2f)" % [aynalar[0], ilk])
	var ciftler := {}
	for ok in isiriklar:
		ciftler[int(ok["cift"])] = float(ok["zaman"])
	for ayna in aynalar:
		var sayi := 0
		for c in ciftler:
			if float(ciftler[c]) >= ayna - 0.001 and float(ciftler[c]) < ayna + 8.0:
				sayi += 1
		dogrula(sayi <= 6, "bir ayna süresinde en çok 6 ısırık olmalı (%d)" % sayi)


func test_pingpong_isik_sirasi_ok_sirasi() -> void:
	var harita := _harita(RitimKoreografi.ORTA)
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
	var harita := _harita(RitimKoreografi.ORTA)
	var nakarat := _bolum_oklari(harita, 2)
	var giris := _bolum_oklari(harita, 0)
	dogrula(not nakarat.is_empty() and not giris.is_empty(), "iki bölümde de ok olmalı")
	if nakarat.is_empty() or giris.is_empty():
		return
	dogrula(float(nakarat[0]["varis"]) < float(giris[0]["varis"]),
		"yüksek enerjili bölümün varışı kısa olmalı (%.2f / %.2f)" % [float(nakarat[0]["varis"]), float(giris[0]["varis"])])


func _ok_sayisi(harita: Array[Dictionary]) -> int:
	var sayi := 0
	for olay in harita:
		if str(olay.get("tur", "")) == "ok":
			sayi += 1
	return sayi


func test_zorluk_yogunluk() -> void:
	var kolay := _ok_sayisi(_harita(RitimKoreografi.KOLAY))
	var orta := _ok_sayisi(_harita(RitimKoreografi.ORTA))
	var zor := _ok_sayisi(_harita(RitimKoreografi.ZOR))
	dogrula(kolay < orta, "KOLAY (%d) < ORTA (%d) olmalı" % [kolay, orta])
	dogrula(orta < zor, "ORTA (%d) < ZOR (%d) olmalı" % [orta, zor])


func test_bos_analiz_bos_harita() -> void:
	var a := RitimAnalizi.sozlukten(_basit_veri([], 10.0))
	dogrula(a != null, "boş analiz kurulmalı: " + RitimAnalizi.son_hata)
	if a == null:
		return
	var harita := RitimKoreografi.olustur(a, RitimKoreografi.ORTA)
	dogrula(harita.is_empty(), "boş analiz boş harita vermeli (%d olay)" % harita.size())


# Kullanıcı ilk denemede "yavaş" dedi: orta zorlukta nakarat yaklaşık her vuruşa, kıta iki
# vuruşa bir ok almalı (Kıskaç çiftinin iki oku tek varış sayılır).
func _varis_sayisi(harita: Array[Dictionary], bolum: int) -> int:
	var anlar := {}
	for o in _bolum_oklari(harita, bolum):
		anlar[snappedf(float(o["zaman"]), 0.001)] = true
	return anlar.size()


func test_yogunluk_muzige_yetisir() -> void:
	var harita := _harita(RitimKoreografi.ORTA)
	var nakarat := _varis_sayisi(harita, 2)  # 16–32 sn, 32 vuruş, enerji 0,9
	var kita := _varis_sayisi(harita, 1)     # 8–16 sn, 16 vuruş, enerji 0,5
	dogrula(nakarat >= 24, "orta nakaratta vuruş başına ~1 ok olmalı (32 vuruşta %d)" % nakarat)
	dogrula(kita >= 6, "orta kıtada iki vuruşa ~1 ok olmalı (16 vuruşta %d)" % kita)

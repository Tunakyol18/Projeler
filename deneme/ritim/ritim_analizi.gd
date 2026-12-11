class_name RitimAnalizi
extends RefCounted

# `analiz.json` okuyucu (sürüm 1, 2 ve 3). Dosyayı sözlüğe çevirir, alanları tipli
# tutar; bozuk dosyada null döner ve sebebi `son_hata`da bırakır.
# Sürüm 2: bölümlerde `kume`, şarkıda `vurgular`. Sürüm 1'de `kume` etikete göre
# sıradan türetilir, `vurgular` boştur (eski dosyalar da açılabilsin).
# Sürüm 3: şarkıda `uzunlar` (harmonik sinyalde süren ses bölgeleri: baş, bitiş, güç).
# B aşaması: uzunlarda `egim` (-1/0/1; yoksa 0) — kıvrık tutmanın yönü.

static var son_hata := ""

var sure := 0.0
var bpm := 0.0
var vuruslar := PackedFloat64Array()
var olcu_baslari := PackedFloat64Array()
var bolumler: Array[Dictionary] = []
var vurgular: Array[Dictionary] = []
var uzunlar: Array[Dictionary] = []
var enerji_adim := 0.1
var enerji := PackedFloat32Array()


static func yukle(yol: String) -> RitimAnalizi:
	son_hata = ""
	if not FileAccess.file_exists(yol):
		son_hata = "Dosya yok: " + yol
		return null
	var dosya := FileAccess.open(yol, FileAccess.READ)
	if dosya == null:
		son_hata = "Dosya açılamadı: " + yol
		return null
	var metin := dosya.get_as_text()
	dosya.close()
	var json := JSON.new()
	if json.parse(metin) != OK:
		son_hata = "JSON çözülemedi (satır %d): %s" % [json.get_error_line(), json.get_error_message()]
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		son_hata = "Analiz bir sözlük değil"
		return null
	return sozlukten(json.data)


static func sozlukten(veri: Dictionary) -> RitimAnalizi:
	son_hata = ""
	if not (_sayi(veri.get("sure")) and float(veri["sure"]) > 0.0):
		son_hata = "sure > 0 olmalı"
		return null
	var a := RitimAnalizi.new()
	a.sure = float(veri["sure"])
	if _sayi(veri.get("bpm")):
		a.bpm = float(veri["bpm"])

	var ham_vurus = veri.get("vuruslar")
	if not _dizi_mi(ham_vurus):
		son_hata = "vuruslar bir dizi olmalı"
		return null
	for x in ham_vurus:
		if not _sayi(x):
			son_hata = "vuruslar sayı olmalı"
			return null
		a.vuruslar.append(float(x))

	var ham_olcu = veri.get("olcu_baslari", [])
	if not _dizi_mi(ham_olcu):
		son_hata = "olcu_baslari bir dizi olmalı"
		return null
	for x in ham_olcu:
		if not _sayi(x):
			son_hata = "olcu_baslari sayı olmalı"
			return null
		a.olcu_baslari.append(float(x))

	var ham_bolumler = veri.get("bolumler", [])
	if not _dizi_mi(ham_bolumler):
		son_hata = "bolumler bir dizi olmalı"
		return null
	var etiket_kume := {}
	for b in ham_bolumler:
		if typeof(b) != TYPE_DICTIONARY or not (_sayi(b.get("bas")) and _sayi(b.get("bit"))):
			son_hata = "bölümlerde bas/bit sayı olmalı"
			return null
		var etiket := str(b.get("etiket", "verse"))
		var kume := -1
		if _sayi(b.get("kume")):
			kume = int(b["kume"])
		if kume < 0:
			# Sürüm 1: aynı etiket aynı küme (ilk görünme sırası).
			if not etiket_kume.has(etiket):
				etiket_kume[etiket] = etiket_kume.size()
			kume = int(etiket_kume[etiket])
		a.bolumler.append({
			"bas": float(b["bas"]),
			"bit": float(b["bit"]),
			"etiket": etiket,
			"kume": kume,
		})

	var ham_vurgular = veri.get("vurgular", [])
	if not _dizi_mi(ham_vurgular):
		son_hata = "vurgular bir dizi olmalı"
		return null
	for v in ham_vurgular:
		if typeof(v) != TYPE_DICTIONARY or not _sayi(v.get("t")):
			son_hata = "vurgularda t sayı olmalı"
			return null
		a.vurgular.append({
			"t": float(v["t"]),
			"guc": clampf(float(v.get("guc", 0.0)), 0.0, 1.0),
			"tur": str(v.get("tur", "perkusif")),
		})

	# Uzun notalar (sürüm 3): sürüm 1/2 dosyalarında alan yoktur, boş kalır.
	var ham_uzunlar = veri.get("uzunlar", [])
	if not _dizi_mi(ham_uzunlar):
		son_hata = "uzunlar bir dizi olmalı"
		return null
	for u in ham_uzunlar:
		if typeof(u) != TYPE_DICTIONARY or not (_sayi(u.get("bas")) and _sayi(u.get("bit"))):
			son_hata = "uzunlarda bas/bit sayı olmalı"
			return null
		# `egim` (B: kıvrık tutma) isteğe bağlıdır; eski sürüm 3 dosyalarında yoktur.
		var egim := 0
		if _sayi(u.get("egim")):
			egim = clampi(int(u["egim"]), -1, 1)
		a.uzunlar.append({
			"bas": float(u["bas"]),
			"bit": float(u["bit"]),
			"guc": clampf(float(u.get("guc", 0.0)), 0.0, 1.0),
			"egim": egim,
		})
	a.uzunlar.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		return float(x["bas"]) < float(y["bas"]))

	var ham_enerji = veri.get("enerji")
	if typeof(ham_enerji) != TYPE_DICTIONARY:
		son_hata = "enerji bir sözlük olmalı"
		return null
	a.enerji_adim = maxf(float(ham_enerji.get("adim", 0.1)), 0.0001)
	var degerler = ham_enerji.get("degerler", [])
	if not _dizi_mi(degerler):
		son_hata = "enerji.degerler bir dizi olmalı"
		return null
	for d in degerler:
		if not _sayi(d):
			son_hata = "enerji değerleri sayı olmalı"
			return null
		a.enerji.append(float(d))
	return a


# Bölümün ortalama enerjisi (0..1).
func enerji_ort(bas: float, bit: float) -> float:
	if enerji.is_empty() or enerji_adim <= 0.0:
		return 0.0
	var i := clampi(int(round(bas / enerji_adim)), 0, enerji.size() - 1)
	var j := clampi(int(round(bit / enerji_adim)), i + 1, enerji.size())
	var toplam := 0.0
	for k in range(i, j):
		toplam += float(enerji[k])
	return toplam / float(j - i)


# Vuruşlar + boşluk tamamlama: iki vuruş arası medyan aralığın 1,5 katından büyükse
# aradaki yer, sonraki gerçek vuruşa hizalı olarak medyan aralıkla doldurulur.
func izgara() -> PackedFloat64Array:
	if vuruslar.size() < 2:
		return vuruslar.duplicate()
	var araliklar := PackedFloat64Array()
	for i in range(1, vuruslar.size()):
		araliklar.append(vuruslar[i] - vuruslar[i - 1])
	var medyan := _medyan(araliklar)
	if medyan <= 0.0:
		return vuruslar.duplicate()
	var sonuc := PackedFloat64Array()
	sonuc.append(vuruslar[0])
	for i in range(1, vuruslar.size()):
		if vuruslar[i] - vuruslar[i - 1] > 1.5 * medyan:
			# Geriye doğru doldur: son nokta sonraki gerçek vuruşta bitsin.
			var ara: Array[float] = []
			var t := vuruslar[i] - medyan
			while t > vuruslar[i - 1] + 0.5 * medyan:
				ara.append(t)
				t -= medyan
			ara.reverse()
			for x in ara:
				sonuc.append(x)
		sonuc.append(vuruslar[i])
	return sonuc


# Izgaranın her aralığını `bolme` parçaya bölen noktalar (çeyrek: bolme = 4).
func alt_izgara(bolme: int) -> PackedFloat64Array:
	var g := izgara()
	if g.size() < 2 or bolme < 1:
		return g
	var sonuc := PackedFloat64Array()
	for i in range(g.size() - 1):
		for k in range(bolme):
			sonuc.append(g[i] + (g[i + 1] - g[i]) * float(k) / float(bolme))
	sonuc.append(g[g.size() - 1])
	return sonuc


static func _sayi(x) -> bool:
	return typeof(x) == TYPE_FLOAT or typeof(x) == TYPE_INT


static func _dizi_mi(x) -> bool:
	return typeof(x) == TYPE_ARRAY \
		or typeof(x) == TYPE_PACKED_FLOAT64_ARRAY \
		or typeof(x) == TYPE_PACKED_FLOAT32_ARRAY \
		or typeof(x) == TYPE_PACKED_INT64_ARRAY \
		or typeof(x) == TYPE_PACKED_INT32_ARRAY


static func _medyan(degerler: PackedFloat64Array) -> float:
	var kopya := degerler.duplicate()
	kopya.sort()
	var n := kopya.size()
	if n == 0:
		return 0.0
	if n % 2 == 1:
		return kopya[n / 2]
	return 0.5 * (kopya[n / 2 - 1] + kopya[n / 2])

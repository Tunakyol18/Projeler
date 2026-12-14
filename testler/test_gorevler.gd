extends TestTemel

# Görev tablosu (Gorevler): tanımlar, ilerleme, tamamlanma ve "sıradaki görev" seçimi.

const BASARIM_SAYISI := 8
const GOREV_SAYISI := 60
# Kademeli görev tablosunun listenin başındaki bölümü (PLAN.md §44): id, sayaç, grup, hedef, ödül —
# sıra görünme sırasıdır. Grup boşsa grup anahtarı sayaç adıdır.
const GOREV_TABLOSU := [
	["GOREV_ADIM_1", "blok_toplam", "", 10, 1],
	["GOREV_ADIM_2", "blok_toplam", "", 20, 1],
	["GOREV_ADIM_3", "blok_toplam", "", 50, 2],
	["GOREV_ADIM_4", "blok_toplam", "", 100, 3],
	["GOREV_YON", "dort_yon", "", 4, 1],
	["GOREV_KOSU_1", "kosu", "", 3, 2],
	["GOREV_KOSU_2", "kosu", "", 10, 2],
	["GOREV_KOSU_3", "kosu", "", 25, 3],
	["GOREV_KOSU_4", "kosu", "", 50, 5],
	["GOREV_SKORK_1", "skor_tek", "skor_kolay", 30, 2],
	["GOREV_SKORK_2", "skor_tek", "skor_kolay", 75, 3],
	["GOREV_SKORK_3", "skor_tek", "skor_kolay", 125, 3],
	["GOREV_SKORK_4", "skor_tek", "skor_kolay", 200, 4],
	["GOREV_SALDIRI_1", "saldiri_cesit", "", 1, 2],
	["GOREV_SALDIRI_2", "saldiri_cesit", "", 3, 2],
	["GOREV_SALDIRI_3", "saldiri_cesit", "", 5, 3],
	["GOREV_SALDIRI_4", "saldiri_cesit", "", 7, 4],
	["GOREV_SATIN_1", "satin_alma", "", 1, 2],
	["GOREV_SATIN_2", "satin_alma", "", 3, 2],
	["GOREV_SATIN_3", "satin_alma", "", 6, 3],
	["GOREV_SATIN_4", "satin_alma", "", 10, 5],
	["GOREV_KADEME_1", "kademe_en", "", 2, 3],
	["GOREV_KADEME_2", "kademe_en", "", 3, 4],
	["GOREV_KADEME_3", "kademe_en", "", 4, 6],
	["GOREV_SERI_1", "seri_tek", "", 20, 2],
	["GOREV_SERI_2", "seri_tek", "", 40, 3],
	["GOREV_SERI_3", "seri_tek", "", 70, 5],
	["GOREV_SERI_4", "seri_tek", "", 100, 8],
	["GOREV_SERI_5", "seri_tek", "", 200, 12],
	["GOREV_SERI_6", "seri_tek", "", 500, 25],
	["GOREV_SERI_7", "seri_tek", "", 1000, 0],
	["GOREV_HALKA_1", "halka_kazan", "", 1, 2],
	["GOREV_HALKA_2", "halka_kazan", "", 5, 2],
	["GOREV_HALKA_3", "halka_kazan", "", 15, 3],
	["GOREV_HALKA_4", "halka_kazan", "", 30, 5],
	["GOREV_BOLUM_1", "bolum_seviye", "", 1, 3],
	["GOREV_BOLUM_2", "bolum_seviye", "", 5, 3],
	["GOREV_BOLUM_3", "bolum_seviye", "", 15, 4],
	["GOREV_BOLUM_4", "bolum_seviye", "", 30, 6],
]


func test_liste_benzersiz_ve_gecerli() -> void:
	var idler := {}
	var basarim := 0
	var gorev := 0
	for tanim: Dictionary in Gorevler.LISTE:
		var id := String(tanim.get("id", ""))
		dogrula(id != "", "her görevde id olmalı")
		dogrula(not idler.has(id), "id benzersiz olmalı: " + id)
		idler[id] = true
		var tur := String(tanim.get("tur", ""))
		dogrula(tur in ["basarim", "gorev"], "%s türü basarim ya da gorev olmalı: '%s'" % [id, tur])
		dogrula(String(tanim.get("sayac", "")) != "", "%s sayaç adı taşımalı" % id)
		dogrula(int(tanim.get("hedef", 0)) > 0, "%s hedefi 0'dan büyük olmalı" % id)
		dogrula(Gorevler.grup_anahtari(tanim) != "", "%s grup anahtarı taşımalı" % id)
		if tur == "basarim":
			basarim += 1
		else:
			gorev += 1
	dogrula(basarim == BASARIM_SAYISI, "%d başarım olmalı, %d geldi" % [BASARIM_SAYISI, basarim])
	dogrula(gorev == GOREV_SAYISI, "%d görev olmalı, %d geldi" % [GOREV_SAYISI, gorev])
	for id: String in idler:
		dogrula(tr(id) != id, "%s için çeviri yok (tr(id) == id)" % id)
		dogrula(tr(id + "_ACIKLAMA") != id + "_ACIKLAMA", "%s_ACIKLAMA için çeviri yok" % id)


# Kademeli görevler listenin başında ve tablodaki sayaç/grup/hedef/ödülle birebir tanımlı.
func test_gorev_tablosu() -> void:
	for i in GOREV_TABLOSU.size():
		var satir: Array = GOREV_TABLOSU[i]
		dogrula(String(Gorevler.LISTE[i]["id"]) == String(satir[0]),
			"%d. satır %s olmalı, '%s'" % [i, satir[0], Gorevler.LISTE[i]["id"]])
		var tanim := Gorevler.bul(String(satir[0]))
		dogrula(String(tanim.get("tur", "")) == "gorev", "%s türü gorev olmalı" % satir[0])
		dogrula(String(tanim.get("sayac", "")) == String(satir[1]), "%s sayacı %s olmalı" % [satir[0], satir[1]])
		var grup := String(tanim.get("grup", ""))
		dogrula(grup == String(satir[2]), "%s grubu '%s' olmalı, '%s'" % [satir[0], satir[2], grup])
		dogrula(int(tanim.get("hedef", 0)) == int(satir[3]), "%s hedefi %d olmalı" % [satir[0], satir[3]])
		dogrula(int(tanim.get("odul", 0)) == int(satir[4]), "%s ödülü %d olmalı" % [satir[0], satir[4]])


# Gruplama sayaçla değil grup anahtarıyla: aynı sayacı paylaşan iki skor grubu ayrı satır kalır.
func test_grup_anahtari_skor_gruplarini_ayirir() -> void:
	var kolay := Gorevler.grup_kademeleri("skor_kolay")
	dogrula(kolay == ["GOREV_SKORK_1", "GOREV_SKORK_2", "GOREV_SKORK_3", "GOREV_SKORK_4"],
		"skor_kolay 4 kademe olmalı: %s" % [kolay])
	for id: String in kolay:
		dogrula(String(Gorevler.bul(id)["sayac"]) == "skor_tek", "%s sayacı skor_tek olmalı" % id)
	var zor := Gorevler.grup_kademeleri("skor_tek")
	dogrula(zor == ["GOREV_SKOR_1", "GOREV_SKOR_2", "GOREV_SKOR_3", "GOREV_SKOR_4"],
		"skor_tek yalnız eski skor kademelerini taşımalı: %s" % [zor])
	dogrula(not zor.has("GOREV_SKORK_1"), "kolay skor kademesi zor gruba karışmamalı")
	dogrula(Gorevler.grup_anahtari(Gorevler.bul("GOREV_SKORK_1")) == "skor_kolay", "SKORK grubu skor_kolay olmalı")
	dogrula(Gorevler.grup_anahtari(Gorevler.bul("GOREV_SKOR_1")) == "skor_tek", "SKOR grubu skor_tek olmalı")
	dogrula(Gorevler.grup_simdiki("skor_kolay", {"skor_tek": 40}) == "GOREV_SKORK_2",
		"40 puanda kolay grubun kademesi GOREV_SKORK_2 olmalı")
	dogrula(Gorevler.grup_simdiki("skor_tek", {"skor_tek": 40}) == "GOREV_SKOR_1",
		"görev grubunun şimdiki kademesi GOREV_SKOR_1 olmalı")


# Görevler sekmesinin satır sırası: yeni gruplar başta ve LISTE sırasıyla.
func test_gruplar_yeni_gruplari_basta_verir() -> void:
	var g := Gorevler.gruplar("gorev")
	dogrula(g.size() == 16, "16 görev grubu olmalı, %d geldi: %s" % [g.size(), g])
	var beklenen: Array[String] = [
		"blok_toplam", "dort_yon", "kosu", "skor_kolay", "saldiri_cesit", "satin_alma",
		"kademe_en", "seri_tek", "halka_kazan", "bolum_seviye", "skor_tek", "tam_kalkan", "mavi_ok",
		"olum_KISKAC", "olum_KUSATMA", "ilk_ok_olum",
	]
	dogrula(g == beklenen, "gruplar başta yeni gruplar olacak şekilde sıralı olmalı: %s" % [g])
	var satirlar: Array[String] = []
	for anahtar: String in g:
		satirlar.append(Gorevler.grup_simdiki(anahtar, {}))
	dogrula(satirlar.slice(0, 10) == [
		"GOREV_ADIM_1", "GOREV_YON", "GOREV_KOSU_1", "GOREV_SKORK_1", "GOREV_SALDIRI_1",
		"GOREV_SATIN_1", "GOREV_KADEME_1", "GOREV_SERI_1", "GOREV_HALKA_1", "GOREV_BOLUM_1",
	], "ilk on satır yeni grupların ilk kademeleri olmalı: %s" % [satirlar])


func test_ilerleme_ve_tamam() -> void:
	dogrula(Gorevler.ilerleme("GOREV_SKOR_2", {"skor_tek": 412}) == 412,
		"412 puanda ilerleme 412 olmalı, %d" % Gorevler.ilerleme("GOREV_SKOR_2", {"skor_tek": 412}))
	dogrula(Gorevler.ilerleme("GOREV_SKOR_2", {"skor_tek": 600}) == 500,
		"hedefe kırpılmalı (500), %d" % Gorevler.ilerleme("GOREV_SKOR_2", {"skor_tek": 600}))
	dogrula(not Gorevler.tamam_mi("GOREV_SKOR_2", {"skor_tek": 499}), "499'da görev bitmemiş olmalı")
	dogrula(Gorevler.tamam_mi("GOREV_SKOR_2", {"skor_tek": 500}), "500'de görev bitmiş olmalı")
	dogrula(Gorevler.ilerleme("YOK_BOYLE", {}) == 0, "bilinmeyen id 0 ilerleme dönmeli")
	dogrula(Gorevler.bul("YOK_BOYLE").is_empty(), "bilinmeyen id boş sözlük dönmeli")
	dogrula(Gorevler.tamamlananlar({"skor_tek": 1000}).has("GOREV_SKOR_3"),
		"1000 puanda GOREV_SKOR_3 tamamlananlar arasında olmalı")


func test_en_yakin_grup_basi_ve_siralama() -> void:
	var s := {"skor_tek": 412, "tam_kalkan": 63, "mavi_ok": 11}
	var yakin := Gorevler.en_yakin(s, 3)
	dogrula(yakin.size() == 3, "3 aday dönmeli, %d geldi" % yakin.size())
	if yakin.size() == 3:
		dogrula(yakin[0] == "GOREV_SKOR_2", "ilk aday GOREV_SKOR_2 olmalı (412/500), '%s' geldi" % yakin[0])
		dogrula(yakin[1] == "GOREV_KALKAN_2", "ikinci aday GOREV_KALKAN_2 olmalı (63/100), '%s' geldi" % yakin[1])
		dogrula(yakin[2] == "GOREV_MAVI_2", "üçüncü aday GOREV_MAVI_2 olmalı (11/25), '%s' geldi" % yakin[2])
		dogrula(not yakin.has("GOREV_SKOR_1"), "bitmiş GOREV_SKOR_1 aday olmamalı")
		dogrula(not yakin.has("GOREV_SKOR_3"), "aynı grupta yalnızca en küçük hedefli bitmemiş aday olmalı")
		dogrula(not yakin.has("GOREV_ILK_OK"), "gizli görev asla aday olmamalı")
	for id: String in Gorevler.en_yakin({}, 30):
		var tanim := Gorevler.bul(id)
		dogrula(String(tanim["tur"]) == "gorev", "başarımlar aday olmamalı: " + id)
		dogrula(not bool(tanim.get("gizli", false)), "gizli görev aday olmamalı: " + id)
	var hepsi := Gorevler.en_yakin({}, 30)
	dogrula(hepsi.size() == 15, "boş sayaçlarda 15 grup adayı olmalı, %d geldi" % hepsi.size())
	if hepsi.size() == 15:
		dogrula(hepsi[0] == "GOREV_ADIM_1" and hepsi[14] == "GOREV_KUSATMA_1",
			"eşit oranda LISTE sırası korunmalı: %s" % [hepsi])
	# skor_kolay da 2000 puanla doldu: yalnız yeni gruplardan 9 aday kalır (gizli görev aday değil).
	dogrula(Gorevler.en_yakin({"skor_tek": 2000, "tam_kalkan": 500, "mavi_ok": 100, "olum_KISKAC": 100, "olum_KUSATMA": 100}, 30).size() == 9,
		"dolu sayaçlarda yalnız yeni gruplar aday kalmalı")
	dogrula(Gorevler.en_yakin({"blok_toplam": 100, "dort_yon": 4, "kosu": 50, "skor_tek": 2000,
		"saldiri_cesit": 7, "satin_alma": 10, "kademe_en": 4, "seri_tek": 1000, "halka_kazan": 30, "bolum_seviye": 30,
		"tam_kalkan": 500, "mavi_ok": 100, "olum_KISKAC": 100, "olum_KUSATMA": 100}, 30).is_empty(),
		"tüm görevler bitince aday kalmamalı")


# Aynı grupta daha büyük hedefli görev bitmişse küçüğü de bitmiş sayılır (hedefler artan sırada).
func test_grup_ici_hedefler_artan() -> void:
	var onceki := {}
	for tanim: Dictionary in Gorevler.LISTE:
		if String(tanim["tur"]) != "gorev" or bool(tanim.get("gizli", false)):
			continue
		var anahtar := Gorevler.grup_anahtari(tanim)
		if onceki.has(anahtar):
			dogrula(int(onceki[anahtar]) < int(tanim["hedef"]),
				"%s grubunda hedefler artan olmalı (%d → %d)" % [anahtar, int(onceki[anahtar]), int(tanim["hedef"])])
		onceki[anahtar] = tanim["hedef"]

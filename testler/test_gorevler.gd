extends TestTemel

# Görev ve başarım tablosu (Gorevler): tanımlar, gruplar, yakında, ilerleme ve "en yakın" seçimi.

const BASARIM_SAYISI := 20
const GOREV_SAYISI := 41

const GOREV_TABLOSU := [
	["GOREV_ADIM_1", "blok_toplam", 10, 1],
	["GOREV_ADIM_2", "blok_toplam", 20, 2],
	["GOREV_ADIM_3", "blok_toplam", 50, 3],
	["GOREV_ADIM_4", "blok_toplam", 100, 5],
	["GOREV_KOSU_1", "kosu", 3, 1],
	["GOREV_KOSU_2", "kosu", 10, 2],
	["GOREV_KOSU_3", "kosu", 25, 3],
	["GOREV_KOSU_4", "kosu", 50, 5],
	["GOREV_SKOR_1", "skor_tek", 30, 1],
	["GOREV_SKOR_2", "skor_tek", 75, 2],
	["GOREV_SKOR_3", "skor_tek", 125, 3],
	["GOREV_SKOR_4", "skor_tek", 200, 5],
	["GOREV_SKOR_5", "skor_tek", 500, 8],
	["GOREV_SKOR_6", "skor_tek", 1000, 12],
	["GOREV_SKOR_7", "skor_tek", 2000, 18],
	["GOREV_SERI_1", "seri_tek", 20, 2],
	["GOREV_SERI_2", "seri_tek", 40, 3],
	["GOREV_SERI_3", "seri_tek", 70, 5],
	["GOREV_SERI_4", "seri_tek", 100, 8],
	["GOREV_SALDIRI_1", "saldiri_cesit", 1, 1],
	["GOREV_SALDIRI_2", "saldiri_cesit", 3, 2],
	["GOREV_SALDIRI_3", "saldiri_cesit", 5, 3],
	["GOREV_SALDIRI_4", "saldiri_cesit", 8, 5],
	["GOREV_HALKA_1", "halka_kazan", 1, 1],
	["GOREV_HALKA_2", "halka_kazan", 5, 2],
	["GOREV_HALKA_3", "halka_kazan", 15, 3],
	["GOREV_HALKA_4", "halka_kazan", 30, 5],
	["GOREV_MAVI_1", "mavi_ok", 10, 2],
	["GOREV_MAVI_2", "mavi_ok", 25, 3],
	["GOREV_MAVI_3", "mavi_ok", 50, 5],
	["GOREV_MAVI_4", "mavi_ok", 100, 8],
	["GOREV_BOLUM_1", "bolum_seviye", 1, 2],
	["GOREV_BOLUM_2", "bolum_seviye", 5, 3],
	["GOREV_BOLUM_3", "bolum_seviye", 15, 5],
	["GOREV_BOLUM_4", "bolum_seviye", 30, 8],
	["GOREV_LEVEL_1", "level_gec", 1, 2],
	["GOREV_LEVEL_2", "level_gec", 3, 3],
	["GOREV_LEVEL_3", "level_gec", 5, 5],
	["GOREV_LEVEL_4", "level_gec", 10, 8],
	["GOREV_LEVEL_5", "level_gec", 20, 12],
	["GOREV_SATIN_1", "satin_alma", 1, 2],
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
			dogrula(String(tanim.get("basarim_grubu", "")) in Gorevler.BASARIM_GRUPLARI,
				"%s geçerli basarim_grubu taşımalı" % id)
		else:
			gorev += 1
	dogrula(basarim == BASARIM_SAYISI, "%d başarım olmalı, %d geldi" % [BASARIM_SAYISI, basarim])
	dogrula(gorev == GOREV_SAYISI, "%d görev olmalı, %d geldi" % [GOREV_SAYISI, gorev])
	for id: String in idler:
		dogrula(tr(id) != id, "%s için çeviri yok (tr(id) == id)" % id)
		dogrula(tr(id + "_ACIKLAMA") != id + "_ACIKLAMA", "%s_ACIKLAMA için çeviri yok" % id)
	for g: String in Gorevler.BASARIM_GRUPLARI:
		var k: String = Gorevler.basarim_grup_basligi(g)
		dogrula(tr(k) != k, "%s grup başlığı için çeviri yok" % k)


func test_gorev_tablosu() -> void:
	for i in GOREV_TABLOSU.size():
		var satir: Array = GOREV_TABLOSU[i]
		dogrula(String(Gorevler.LISTE[i]["id"]) == String(satir[0]),
			"%d. satır %s olmalı, '%s'" % [i, satir[0], Gorevler.LISTE[i]["id"]])
		var tanim := Gorevler.bul(String(satir[0]))
		dogrula(String(tanim.get("tur", "")) == "gorev", "%s türü gorev olmalı" % satir[0])
		dogrula(String(tanim.get("sayac", "")) == String(satir[1]), "%s sayacı %s olmalı" % [satir[0], satir[1]])
		dogrula(int(tanim.get("hedef", 0)) == int(satir[2]), "%s hedefi %d olmalı" % [satir[0], satir[2]])
		dogrula(int(tanim.get("odul", 0)) == int(satir[3]), "%s ödülü %d olmalı" % [satir[0], satir[3]])


func test_skor_tek_grupta_yedi_kademe() -> void:
	var kademeler := Gorevler.grup_kademeleri("skor_tek")
	dogrula(kademeler == [
		"GOREV_SKOR_1", "GOREV_SKOR_2", "GOREV_SKOR_3", "GOREV_SKOR_4",
		"GOREV_SKOR_5", "GOREV_SKOR_6", "GOREV_SKOR_7",
	], "skor_tek 7 kademeli tek grup olmalı: %s" % [kademeler])
	dogrula(Gorevler.grup_simdiki("skor_tek", {"skor_tek": 40}) == "GOREV_SKOR_2",
		"40 puanda sıradaki kademe GOREV_SKOR_2 olmalı")
	dogrula(Gorevler.grup_simdiki("skor_tek", {"skor_tek": 250}) == "GOREV_SKOR_5",
		"250 puanda sıradaki kademe GOREV_SKOR_5 (500) olmalı")


func test_gruplar_sirasi_ve_basarim_gruplari() -> void:
	var g := Gorevler.gruplar("gorev")
	var beklenen: Array[String] = [
		"blok_toplam", "kosu", "skor_tek", "seri_tek", "saldiri_cesit",
		"halka_kazan", "mavi_ok", "bolum_seviye", "level_gec", "satin_alma",
	]
	dogrula(g == beklenen, "10 görev grubu hedef sırada olmalı: %s" % [g])
	dogrula(Gorevler.basarim_grup_idleri("ustalik").size() == 9, "Ustalık 9 başarım (8 boss + Patron)")
	dogrula(Gorevler.basarim_grup_idleri("leveller").size() == 4, "Leveller 4 başarım (5/10/15/20)")
	dogrula(Gorevler.basarim_grup_idleri("efsane").size() == 4, "Efsane 4 başarım (200/500/1000 + 500 kalkan)")
	dogrula(Gorevler.basarim_grup_idleri("gizli").size() == 3, "Gizli 3 başarım")
	dogrula(int(Gorevler.bul("BASARIM_PATRON")["hedef"]) == 8, "BASARIM_PATRON hedefi 8 olmalı")


func test_ilerleme_ve_tamam() -> void:
	dogrula(Gorevler.ilerleme("GOREV_SKOR_5", {"skor_tek": 412}) == 412,
		"412 puanda ilerleme 412 olmalı, %d" % Gorevler.ilerleme("GOREV_SKOR_5", {"skor_tek": 412}))
	dogrula(Gorevler.ilerleme("GOREV_SKOR_5", {"skor_tek": 600}) == 500,
		"hedefe kırpılmalı (500), %d" % Gorevler.ilerleme("GOREV_SKOR_5", {"skor_tek": 600}))
	dogrula(not Gorevler.tamam_mi("GOREV_SKOR_5", {"skor_tek": 499}), "499'da görev bitmemiş olmalı")
	dogrula(Gorevler.tamam_mi("GOREV_SKOR_5", {"skor_tek": 500}), "500'de görev bitmiş olmalı")
	dogrula(Gorevler.ilerleme("YOK_BOYLE", {}) == 0, "bilinmeyen id 0 ilerleme dönmeli")
	dogrula(Gorevler.bul("YOK_BOYLE").is_empty(), "bilinmeyen id boş sözlük dönmeli")
	dogrula(Gorevler.tamamlananlar({"skor_tek": 1000}).has("GOREV_SKOR_6"),
		"1000 puanda GOREV_SKOR_6 tamamlananlar arasında olmalı")
	# Tanımlı olmayan level başarımı "Yakında" ve tamamlanmaz.
	if LevelTablolari.sayi() < 5:
		dogrula(Gorevler.yakinda_mi("BASARIM_LEVEL_5"), "5. level henüz yokken BASARIM_LEVEL_5 yakında olmalı")
		dogrula(not Gorevler.tamam_mi("BASARIM_LEVEL_5", {"level_5": 1}), "yakında başarım tamamlanmamalı")


func test_en_yakin_grup_basi_ve_siralama() -> void:
	var s := {"skor_tek": 412, "mavi_ok": 11, "blok_toplam": 5}
	var yakin := Gorevler.en_yakin(s, 3)
	dogrula(yakin.size() == 3, "3 aday dönmeli, %d geldi" % yakin.size())
	if yakin.size() == 3:
		dogrula(yakin[0] == "GOREV_SKOR_5", "ilk aday GOREV_SKOR_5 olmalı (412/500), '%s' geldi" % yakin[0])
		dogrula(yakin[1] == "GOREV_ADIM_1", "ikinci aday GOREV_ADIM_1 olmalı (5/10), '%s' geldi" % yakin[1])
		dogrula(yakin[2] == "GOREV_MAVI_2", "üçüncü aday GOREV_MAVI_2 olmalı (11/25), '%s' geldi" % yakin[2])
	for id: String in Gorevler.en_yakin({}, 30):
		var tanim := Gorevler.bul(id)
		dogrula(String(tanim["tur"]) == "gorev", "başarımlar aday olmamalı: " + id)
	var hepsi := Gorevler.en_yakin({}, 30)
	dogrula(hepsi.size() == 10, "boş sayaçlarda 10 grup adayı olmalı, %d geldi" % hepsi.size())
	if hepsi.size() == 10:
		dogrula(hepsi[0] == "GOREV_ADIM_1" and hepsi[9] == "GOREV_SATIN_1",
			"eşit oranda liste sırası korunmalı: ilk '%s', son '%s'" % [hepsi[0], hepsi[9]])

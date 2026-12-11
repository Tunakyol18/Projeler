extends TestTemel

# Görev tablosu (Gorevler): tanımlar, ilerleme, tamamlanma ve "sıradaki görev" seçimi.

const BASARIM_SAYISI := 8
const GOREV_SAYISI := 21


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
		dogrula(tur == "basarim" or tur == "gorev", "%s türü basarim ya da gorev olmalı: '%s'" % [id, tur])
		dogrula(String(tanim.get("sayac", "")) != "", "%s sayaç adı taşımalı" % id)
		dogrula(int(tanim.get("hedef", 0)) > 0, "%s hedefi 0'dan büyük olmalı" % id)
		if tur == "basarim":
			basarim += 1
		else:
			gorev += 1
	dogrula(basarim == BASARIM_SAYISI, "%d başarım olmalı, %d geldi" % [BASARIM_SAYISI, basarim])
	dogrula(gorev == GOREV_SAYISI, "%d görev olmalı, %d geldi" % [GOREV_SAYISI, gorev])
	for id: String in idler:
		dogrula(tr(id) != id, "%s için çeviri yok (tr(id) == id)" % id)
		dogrula(tr(id + "_ACIKLAMA") != id + "_ACIKLAMA", "%s_ACIKLAMA için çeviri yok" % id)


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
	dogrula(hepsi.size() == 5, "boş sayaçlarda 5 grup adayı olmalı, %d geldi" % hepsi.size())
	if hepsi.size() == 5:
		dogrula(hepsi[0] == "GOREV_SKOR_1" and hepsi[4] == "GOREV_KUSATMA_1",
			"eşit oranda LISTE sırası korunmalı: %s" % [hepsi])
	dogrula(Gorevler.en_yakin({"skor_tek": 2000, "tam_kalkan": 500, "mavi_ok": 100, "olum_KISKAC": 100, "olum_KUSATMA": 100}, 5).is_empty(),
		"tüm görevler bitince aday kalmamalı")


# Aynı grupta daha büyük hedefli görev bitmişse küçüğü de bitmiş sayılır (hedefler artan sırada).
func test_grup_ici_hedefler_artan() -> void:
	var onceki := {}
	for tanim: Dictionary in Gorevler.LISTE:
		if String(tanim["tur"]) != "gorev" or bool(tanim.get("gizli", false)):
			continue
		var sayac := String(tanim["sayac"])
		if onceki.has(sayac):
			dogrula(int(onceki[sayac]) < int(tanim["hedef"]),
				"%s grubunda hedefler artan olmalı (%d → %d)" % [sayac, int(onceki[sayac]), int(tanim["hedef"])])
		onceki[sayac] = tanim["hedef"]

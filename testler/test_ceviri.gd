extends TestTemel

const CSV := "res://ceviri/metinler.csv"
const GEREKLI := [
	"OYUN_BITTI", "SKOR", "REKOR", "YENI_REKOR", "YENIDEN", "ANA_MENU",
	"BASLA_IPUCU", "DURAKLATILDI", "DEVAM",
	"BOLUMLER", "GERI", "BU_HIZDAN", "TAMAMLANDI", "ULASILAN_HIZ",
	"AYARLAR", "AYAR_SES", "AYAR_DIL", "AYAR_GORUNTU", "AYAR_OYUN", "SES_EFEKTLERI", "SES_DUZEYI", "ARKA_TINI",
	"ACIK", "KAPALI",
	"FPS_SAYACI", "FPS_GOSTERGE",
	"PARLAMA", "TITRESIM",
	"OYNA",
	"YAKINDA", "KILITLI_IPUCU", "KADEME_IPUCU", "KILIT_NOTU",
	"OGRETICI_SIRA_SENDE", "MAVI_OK_ADI", "ACIKLAMA_MAVI_OK",
	"OGRETICILER", "SIFIRLA", "SIFIRLANDI",
	"KIL_PAYI", "DIL", "DIL_ADI", "EMIN_MISIN",
	"SKINLER", "MAGAZA", "SKIN_KALP", "SKIN_ALEV", "SKIN_KRISTAL", "SKIN_REAKTOR", "SKIN_NOVA", "SKIN_HILAL", "SECILI",
	"SEKME_CEKIRDEK", "SEKME_KALKAN", "SEKME_OK", "BASILI_TUT_AL", "ZIT_ETIKET",
	"KALKAN_KALP", "KALKAN_ALEV", "KALKAN_KRISTAL", "KALKAN_REAKTOR", "KALKAN_NOVA", "KALKAN_HILAL",
	"OK_KALP", "OK_SU", "OK_SONIK", "OK_GLITCH", "OK_KARADELIK", "OK_GUNES", "OK_DIKEN",
	"OK_ALEV", "OK_KRISTAL", "OK_REAKTOR", "OK_NOVA", "OK_HILAL",
	"GERI_SAR",
	"KALKAN_DUGME_BASLIK", "KALKAN_DUGME_METIN", "YUK_BASLIK", "YUK_METIN", "ULTI_BASLIK", "ULTI_METIN",
	"DUGME_GOREV", "ULTI_IPUCU",
]


# Temel öğreticinin (PLAN.md §57) yeni anahtarları: ikisi de dolu olmalı.
const TEMEL_ANAHTARLARI := [
	"TEMEL_BASLIK", "TEMEL_METIN", "TEMEL_2_GOREV", "TEMEL_4_GOREV", "OGRETICI_GEC",
]

# PLAN.md §57 tablosunun birebir karşılığı (TR / EN).
const TEMEL_METINLERI := {
	"TEMEL_BASLIK": ["Çekirdeği Koru", "Protect the Core"],
	"TEMEL_METIN": ["Kalkanla çekirdeğe gelen okları karşıla.",
		"Use the shield to block arrows heading for the core."],
	"TEMEL_2_GOREV": ["Parlayan yöne kaydır", "Swipe to the lit side"],
	"TEMEL_4_GOREV": ["Oku karşıla", "Block the arrow"],
	"OGRETICI_GEC": ["Geç", "Skip"],
}

# Geri sarma yazısı (PLAN.md §57 B): "Tekrar!" / "Again!".
func test_geri_sar_metni() -> void:
	var tablo := _tabloyu_oku()
	var satir: Dictionary = tablo.get("GERI_SAR", {})
	dogrula(satir.get("tr", "") == "Tekrar!", "GERI_SAR TR 'Tekrar!' olmalı, '%s'" % satir.get("tr", ""))
	dogrula(satir.get("en", "") == "Again!", "GERI_SAR EN 'Again!' olmalı, '%s'" % satir.get("en", ""))


# Yeni öğretici akışında kalkanan eski temel anahtarları.
const KALKAN_TEMEL_ANAHTARLARI := [
	"TEMEL_1_BASLIK", "TEMEL_1_METIN", "TEMEL_2_BASLIK", "TEMEL_2_METIN",
	"TEMEL_3_BASLIK", "TEMEL_3_METIN", "UYARI_YON",
]

# Öğretici açıklamalarının Türkçesi tasarım §4.2 tablosuyla birebir aynı olmalı.
const ACIKLAMA_TR := {
	"ACIKLAMA_YAGMUR": "Oklar art arda aynı yönden gelir.",
	"ACIKLAMA_FIRTINA": "Oklar kısa gruplar hâlinde gelir. Her grup başka bir yönden gelir.",
	"ACIKLAMA_PINGPONG": "Işıklar sırayı gösterir. Oklar aynı sırayla gelir.",
	"ACIKLAMA_GIRDAP": "Oklar dönerek yaklaşır. Çekirdeğe vardıkları yöne odaklan.",
	"ACIKLAMA_ALDATMACA": "Renkli ok seni yanıltır. Önce hızlı beyaz oklar çarpar.",
	"ACIKLAMA_KISKAC": "İki ok, zıt yönlerden aynı anda gelir. Ekrana çift dokun; ayna kalkanı arkanı korur.",
	"ACIKLAMA_KUSATMA": "Oklar yavaş ama her yönden gelir. Hepsini sırayla karşıla.",
	"ACIKLAMA_MAVI_OK": "Mavi oku karşılama, çekirdeğe ulaşsın. Mavi oklarla devam edebilir ve skin alabilirsin.",
}


# { anahtar: { "en": ..., "tr": ... } }
func _tabloyu_oku() -> Dictionary:
	var tablo := {}
	if not FileAccess.file_exists(CSV):
		dogrula(false, "Çeviri tablosu yok: " + CSV)
		return tablo
	var dosya := FileAccess.open(CSV, FileAccess.READ)
	var baslik := dosya.get_csv_line()
	dogrula(baslik == PackedStringArray(["keys", "en", "tr"]), "başlık 'keys,en,tr' olmalı, %s geldi" % baslik)
	while not dosya.eof_reached():
		var satir := dosya.get_csv_line()
		if satir.size() < 3 or satir[0].is_empty():
			continue
		tablo[satir[0]] = { "en": satir[1], "tr": satir[2] }
	return tablo


func test_tum_anahtarlarin_iki_dili_var() -> void:
	var tablo := _tabloyu_oku()
	for anahtar in tablo:
		dogrula(not tablo[anahtar]["en"].strip_edges().is_empty(), "%s için İngilizce boş" % anahtar)
		dogrula(not tablo[anahtar]["tr"].strip_edges().is_empty(), "%s için Türkçe boş" % anahtar)


func test_gerekli_anahtarlar_var() -> void:
	var tablo := _tabloyu_oku()
	for anahtar in GEREKLI:
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)


# Skinler'deki ayrı "Bitiş Önizle" butonu kalktı; çevirisi de kalmamalı.
func test_skin_onizle_anahtari_kalkti() -> void:
	var tablo := _tabloyu_oku()
	dogrula(not tablo.has("SKIN_ONIZLE"), "SKIN_ONIZLE çeviri tablosundan kalkmalı")


# Eski tek-tema anahtarları kalkmış olmalı; çoklu tema (Proje 2) için TEMA_<AD> anahtarları ve SEKME_TEMA vardır.
func test_tema_anahtarlari() -> void:
	var tablo := _tabloyu_oku()
	for anahtar in ["TEMA", "TEMA_SIYAH_BEYAZ"]:
		dogrula(not tablo.has(anahtar), "%s çeviri tablosundan kalkmalı" % anahtar)
	for anahtar in ["SEKME_TEMA", "TEMA_NEON", "TEMA_SYNTHWAVE", "TEMA_ZUMRUT", "TEMA_KEHRIBAR"]:
		dogrula(tablo.has(anahtar), "%s çeviri tablosunda olmalı" % anahtar)


# Yeni saldırı eklenince adının ve tanıtım açıklamasının çevirisi de eklenmeli: SALDIRI_<AD>, ACIKLAMA_<AD>.
func test_her_saldirinin_adi_cevrilmis() -> void:
	var tablo := _tabloyu_oku()
	for tanim in Saldirilar.LISTE:
		var ad := String(tanim["ad"])
		var anahtar := "SALDIRI_" + ad
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
		var aciklama := "ACIKLAMA_" + ad
		dogrula(tablo.has(aciklama), "çeviri tablosunda %s yok" % aciklama)
		if tablo.has(aciklama):
			dogrula(not tablo[aciklama]["en"].strip_edges().is_empty(), "%s EN boş" % aciklama)
			dogrula(not tablo[aciklama]["tr"].strip_edges().is_empty(), "%s TR boş" % aciklama)


func test_eski_ogretici_anahtarlari_kalkti() -> void:
	var tablo := _tabloyu_oku()
	dogrula(not tablo.has("OGRETICI_AYNA"), "OGRETICI_AYNA çeviri tablosundan kalkmalı")
	for anahtar: String in ["OGRETICI_ETIKET", "OGRETICI_DENE", "OGRETICI_IZLE", "OGRETICI_DEVAM"]:
		dogrula(tablo.has(anahtar), "%s çeviri tablosunda olmalı" % anahtar)
	for anahtar: String in KALKAN_TEMEL_ANAHTARLARI:
		dogrula(not tablo.has(anahtar), "%s çeviri tablosundan kalkmalı" % anahtar)


func test_ceviriler_projeye_kayitli() -> void:
	var onceki := TranslationServer.get_locale()
	TranslationServer.set_locale("tr")
	dogrula(TranslationServer.translate("OYUN_BITTI") == "Oyun Bitti", "Türkçe OYUN_BITTI 'Oyun Bitti' olmalı, '%s' geldi" % TranslationServer.translate("OYUN_BITTI"))
	TranslationServer.set_locale("en")
	dogrula(TranslationServer.translate("OYUN_BITTI") == "Game Over", "İngilizce OYUN_BITTI 'Game Over' olmalı, '%s' geldi" % TranslationServer.translate("OYUN_BITTI"))
	TranslationServer.set_locale(onceki)


func test_aldatmaca_aciklamasi_renkli_ok() -> void:
	var tablo := _tabloyu_oku()
	var tr_metin: String = tablo.get("ACIKLAMA_ALDATMACA", {}).get("tr", "")
	var en_metin: String = tablo.get("ACIKLAMA_ALDATMACA", {}).get("en", "")
	dogrula(not tr_metin.contains("Sarı"), "Aldatmaca TR artık 'Sarı' dememeli: '%s'" % tr_metin)
	dogrula(tr_metin.contains("Renkli ok"), "Aldatmaca TR 'Renkli ok' içermeli: '%s'" % tr_metin)
	dogrula(not en_metin.contains("Yellow"), "Aldatmaca EN artık 'Yellow' dememeli: '%s'" % en_metin)
	dogrula(en_metin.contains("colored arrow"), "Aldatmaca EN 'colored arrow' içermeli: '%s'" % en_metin)


func test_tum_bitis_sozleri_cevrilmis() -> void:
	var tablo := _tabloyu_oku()
	var onceki := TranslationServer.get_locale()
	var anahtarlar: Array[String] = ["KIL_PAYI", "DIL", "DIL_ADI", "EMIN_MISIN"]
	anahtarlar.append_array(BitisSozleri.tum_anahtarlar())
	for anahtar: String in anahtarlar:
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
		if tablo.has(anahtar):
			dogrula(not tablo[anahtar]["en"].strip_edges().is_empty(), "%s EN boş" % anahtar)
			dogrula(not tablo[anahtar]["tr"].strip_edges().is_empty(), "%s TR boş" % anahtar)
			TranslationServer.set_locale("tr")
			dogrula(TranslationServer.translate(anahtar) == tablo[anahtar]["tr"],
				"TR çevirisi projeye içe aktarılmış olmalı: %s" % anahtar)
			TranslationServer.set_locale("en")
			dogrula(TranslationServer.translate(anahtar) == tablo[anahtar]["en"],
				"EN çevirisi projeye içe aktarılmış olmalı: %s" % anahtar)
	TranslationServer.set_locale(onceki)


# Tasarım §4.1: temel öğreticinin yeni anahtarları iki dilde de dolu olmalı.
func test_temel_ogretici_anahtarlari_dolu() -> void:
	var tablo := _tabloyu_oku()
	for anahtar: String in TEMEL_ANAHTARLARI:
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
		if tablo.has(anahtar):
			dogrula(not tablo[anahtar]["tr"].strip_edges().is_empty(), "%s TR boş" % anahtar)
			dogrula(not tablo[anahtar]["en"].strip_edges().is_empty(), "%s EN boş" % anahtar)


# Tasarım §4.1 metinleri birebir kullanılmalı (virgüllü hücre yanlış tırnaklanırsa burada yakalanır).
func test_temel_metinleri_tabloyla_ayni() -> void:
	var tablo := _tabloyu_oku()
	for anahtar: String in TEMEL_METINLERI:
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
		if not tablo.has(anahtar):
			continue
		var beklenen: Array = TEMEL_METINLERI[anahtar]
		dogrula(tablo[anahtar]["tr"] == beklenen[0], "%s TR birebir olmalı: '%s'" % [anahtar, tablo[anahtar]["tr"]])
		dogrula(tablo[anahtar]["en"] == beklenen[1], "%s EN birebir olmalı: '%s'" % [anahtar, tablo[anahtar]["en"]])


# Virgül içeren hücre çift tırnaklanmazsa satır 3'ten fazla sütuna bölünür ve metin bozulur.
func test_her_satir_uc_sutun() -> void:
	var dosya := FileAccess.open(CSV, FileAccess.READ)
	if dosya == null:
		dogrula(false, "Çeviri tablosu açılamadı: " + CSV)
		return
	dosya.get_csv_line()  # Başlık
	var satir_no := 1
	while not dosya.eof_reached():
		var satir := dosya.get_csv_line()
		satir_no += 1
		if satir.size() == 1 and satir[0].is_empty():
			continue
		dogrula(satir.size() == 3, "%d. satır 3 sütun olmalı, %d geldi (virgüllü hücre tırnaklanmalı)" % [satir_no, satir.size()])


# Tasarım §4.2: açıklamalar tablodaki yeni metinlerle birebir aynı olmalı.
func test_ogretici_aciklamalari_tabloyla_ayni() -> void:
	var tablo := _tabloyu_oku()
	for anahtar: String in ACIKLAMA_TR:
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
		if tablo.has(anahtar):
			dogrula(tablo[anahtar]["tr"] == ACIKLAMA_TR[anahtar],
				"%s TR metni tasarımdakiyle aynı olmalı: '%s'" % [anahtar, tablo[anahtar]["tr"]])


# "Kademe Atla" kalktı: anahtarı da kalmamalı.
func test_kademe_atla_anahtari_kalkti() -> void:
	var tablo := _tabloyu_oku()
	dogrula(not tablo.has("KADEME_ATLA"), "KADEME_ATLA çeviri tablosundan kalkmalı")


# Metin kuralı: açıklama en çok iki cümle, ok işareti (→) yok.
func test_ogretici_metinleri_kisa_ve_okisiz() -> void:
	var tablo := _tabloyu_oku()
	for anahtar: String in tablo:
		var aciklama: bool = anahtar.begins_with("ACIKLAMA_")
		var temel_metin: bool = anahtar.begins_with("TEMEL_") and anahtar.ends_with("_METIN")
		if not (aciklama or temel_metin):
			continue
		var metin: String = tablo[anahtar]["tr"]
		dogrula(not metin.contains("→"), "%s TR metninde → olmamalı: '%s'" % [anahtar, metin])
		dogrula(metin.split(". ", false).size() <= 2, "%s TR metni en çok iki cümle olmalı: '%s'" % [anahtar, metin])

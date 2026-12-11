extends TestTemel

const CSV := "res://ceviri/metinler.csv"
const GEREKLI := [
	"OYUN_BITTI", "SKOR", "REKOR", "YENI_REKOR", "YENIDEN", "ANA_MENU",
	"BASLA_IPUCU", "DURAKLATILDI", "DEVAM",
	"BOLUMLER", "GERI", "BU_HIZDAN", "TAMAMLANDI", "ULASILAN_HIZ",
	"AYARLAR", "AYAR_SES", "AYAR_DIL", "AYAR_GORUNTU", "AYAR_OYUN", "SES_EFEKTLERI", "SES_DUZEYI", "ARKA_TINI",
	"ACIK", "KAPALI",
	"FPS_SAYACI", "FPS_GOSTERGE",
	"PARLAMA",
	"OYNA",
	"YAKINDA", "KILITLI_IPUCU", "KADEME_IPUCU", "KILIT_NOTU",
	"OGRETICI_SIRA_SENDE", "HALKA_ADI", "ACIKLAMA_HALKA", "MAVI_OK_ADI", "ACIKLAMA_MAVI_OK",
	"OGRETICILER", "SIFIRLA", "SIFIRLANDI",
	"KIL_PAYI", "DIL", "DIL_ADI", "EMIN_MISIN", "KADEME_ATLA",
	"SKINLER", "MAGAZA", "SKIN_KALP", "SKIN_ALEV", "SKIN_KRISTAL", "SKIN_REAKTOR", "SKIN_NOVA", "SKIN_HILAL", "SECILI",
	"SEKME_CEKIRDEK", "SEKME_KALKAN", "SEKME_OK", "BASILI_TUT_AL", "ZIT_ETIKET",
	"KALKAN_KALP", "KALKAN_ALEV", "KALKAN_KRISTAL", "KALKAN_REAKTOR", "KALKAN_NOVA", "KALKAN_HILAL",
	"OK_KALP", "OK_SU", "OK_SONIK", "OK_GLITCH", "OK_KARADELIK", "OK_GUNES", "OK_DIKEN",
	"OK_ALEV", "OK_KRISTAL", "OK_REAKTOR", "OK_NOVA", "OK_HILAL",
]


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
	dogrula(not tablo.has("OGRETICI_IZLE"), "OGRETICI_IZLE çeviri tablosundan kalkmalı")
	dogrula(not tablo.has("OGRETICI_AYNA"), "OGRETICI_AYNA çeviri tablosundan kalkmalı")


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

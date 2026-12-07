extends TestTemel

const CSV := "res://ceviri/metinler.csv"
const GEREKLI := [
	"OYUN_BITTI", "SKOR", "REKOR", "YENI_REKOR", "YENIDEN", "ANA_MENU",
	"BASLA_IPUCU", "DURAKLATILDI", "DEVAM",
	"TEMA", "KISAYOL",
	"BOLUMLER", "GERI", "BU_HIZDAN", "TAMAMLANDI", "ULASILAN_HIZ",
	"AYARLAR", "SES_EFEKTLERI", "SES_DUZEYI", "SES_STILI", "SES_STILI_FIZIKSEL", "SES_STILI_NEON", "ARKA_TINI",
	"ACIK", "KAPALI",
	"FPS_SAYACI", "FPS_GOSTERGE",
	"PARLAMA",
	"OYNA",
	"YAKINDA", "KILITLI_IPUCU", "KADEME_IPUCU", "KILIT_NOTU",
	"OGRETICI_YAGMUR", "OGRETICI_FIRTINA", "OGRETICI_PINGPONG", "OGRETICI_GIRDAP",
	"OGRETICI_ALDATMACA", "OGRETICI_KISKAC", "OGRETICI_KUSATMA", "OGRETICI_AYNA",
	"OGRETICILER", "SIFIRLA", "SIFIRLANDI",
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


# Yeni tema eklenince adının çevirisi de eklenmeli: TEMA_<AD>.
func test_her_temanin_adi_cevrilmis() -> void:
	var tablo := _tabloyu_oku()
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.SIRA:
		var anahtar := "TEMA_" + String(ad).to_upper()
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)
	tema.free()


# Yeni saldırı eklenince adının çevirisi de eklenmeli: SALDIRI_<AD>.
func test_her_saldirinin_adi_cevrilmis() -> void:
	var tablo := _tabloyu_oku()
	for tanim in Saldirilar.LISTE:
		var anahtar := "SALDIRI_" + String(tanim["ad"])
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)


func test_her_saldirinin_ogreticisi_cevrilmis() -> void:
	var tablo := _tabloyu_oku()
	for ad in Saldirilar.SIRA:
		var anahtar := "OGRETICI_" + String(ad)
		dogrula(tablo.has(anahtar), "çeviri tablosunda %s yok" % anahtar)


func test_ceviriler_projeye_kayitli() -> void:
	var onceki := TranslationServer.get_locale()
	TranslationServer.set_locale("tr")
	dogrula(TranslationServer.translate("OYUN_BITTI") == "Oyun Bitti", "Türkçe OYUN_BITTI 'Oyun Bitti' olmalı, '%s' geldi" % TranslationServer.translate("OYUN_BITTI"))
	TranslationServer.set_locale("en")
	dogrula(TranslationServer.translate("OYUN_BITTI") == "Game Over", "İngilizce OYUN_BITTI 'Game Over' olmalı, '%s' geldi" % TranslationServer.translate("OYUN_BITTI"))
	TranslationServer.set_locale(onceki)

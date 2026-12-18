extends Node

# Kalıcı veriler: rekor skor, ayarlar (ses) ve görülen saldırılar (Bölümler kilitleri). Dosya bozuk veya yoksa varsayılanlar
# kullanılır.

const VARSAYILAN_CEKIRDEK: String = "kristal"
const VARSAYILAN_KALKAN: String = "kalp"
const VARSAYILAN_OK: String = "kalp"
const SKINLER: Array[String] = ["kristal", "inci", "kalp", "alev", "reaktor", "prizma", "nova", "hilal", "gozcu", "karadelik", "ruh"]
const KALKAN_SKINLERI: Array[String] = ["kalp", "tel", "alev", "kristal", "sarmasik", "reaktor", "nova", "hilal", "simsek", "kanat", "ruh", "patron", "katana"]
const OK_SKINLERI: Array[String] = [
	"kalp", "igne", "su", "sonik", "glitch", "karadelik", "gunes", "diken",
	"alev", "kristal", "reaktor", "nova", "hilal", "mizrak",
]
const EN_YUKSEK_KADEME := 4  # Eski hız kademesi kaydı (yalnızca bölüm kilidi için okunur).
const GOREV_SURUMU: int = 2
# Eski kayıttaki görev/çaylak id'leri yeni yapıdaki karşılıklarına taşınır: ödül ikinci kez alınamaz
# (PLAN.md §44). Kaynakta düz yazılmaz; yalnızca eski dosyaları yeni tabloya taşımak için kullanılır.
const ESKI_GOREV_IDLERI := {
	"CAYLAK_BLOK": "GOREV_ADIM_1",
	"CAYLAK_KOSU": "GOREV_KOSU_1",
	"CAYLAK_SKOR_30": "GOREV_SKOR_1",
	"CAYLAK_SKOR_75": "GOREV_SKOR_2",
	"CAYLAK_SALDIRI": "GOREV_SALDIRI_1",
	"CAYLAK_SATIN": "GOREV_SATIN_1",
	"CAYLAK_HALKA": "GOREV_HALKA_1",
	"CAYLAK_BOLUM": "GOREV_BOLUM_1",
	"GOREV_SKORK_1": "GOREV_SKOR_1",
	"GOREV_SKORK_2": "GOREV_SKOR_2",
	"GOREV_SKORK_3": "GOREV_SKOR_3",
	"GOREV_SKORK_4": "GOREV_SKOR_4",
	"GOREV_SERI_5": "BASARIM_SERI_200",
	"GOREV_SERI_6": "BASARIM_SERI_500",
	"GOREV_SERI_7": "BASARIM_SERI_1000",
	"GOREV_KALKAN_4": "BASARIM_KALKAN_500",
	"GOREV_ILK_OK": "BASARIM_ILK_OK",
	"GOREV_KISKAC_3": "BASARIM_KISKAC_50",
	"GOREV_KISKAC_4": "BASARIM_KISKAC_50",
	"GOREV_KUSATMA_3": "BASARIM_KUSATMA_50",
	"GOREV_KUSATMA_4": "BASARIM_KUSATMA_50",
}
# Sürüm 1'deki GOREV_SKOR_1..4 (250/500/1000/2000), sürüm 2'de tek skor grubunda GOREV_SKOR_4..7 oldu.
const ESKI_SKOR_SURUM_1 := {
	"GOREV_SKOR_1": "GOREV_SKOR_4",
	"GOREV_SKOR_2": "GOREV_SKOR_5",
	"GOREV_SKOR_3": "GOREV_SKOR_6",
	"GOREV_SKOR_4": "GOREV_SKOR_7",
}
# Eski kayıttaki tema adı (başka bir oyuna ait karakter adı taşıdığı için yeniden adlandırıldı).
# Kaynakta düz yazılmaz; yalnızca eski dosyaları yeni ada taşımak için kullanılır.
const ESKI_TEMA_ADI: String = "und" + "yne"

var dosya_yolu := "user://ayarlar.cfg"
var rekor: int = 0
var mavi_ok: int = 0
var skin: String = VARSAYILAN_CEKIRDEK
var kalkan_skin: String = VARSAYILAN_KALKAN
var ok_skin: String = VARSAYILAN_OK
var acik_skinler: Array[String] = [VARSAYILAN_CEKIRDEK]
var acik_kalkanlar: Array[String] = [VARSAYILAN_KALKAN]
var acik_oklar: Array[String] = [VARSAYILAN_OK]
var dil: String = ""  # Boşsa sistem dili; bir dil seçilince kaydedilir.
var ses_acik := true
var ses_duzeyi := 1.0  # 0–1 (eski tek kaydırıcı uyumluluğu)
var muzik_duzeyi: float = 1.0  # 0–1 (Music bus)
var efekt_duzeyi: float = 1.0  # 0–1 (SFX + UI bus)
var arka_tini := true  # Eski kayıt uyumluluğu.
var fps_goster := false  # FPS sayacı (PLAN.md §17.4).
var parlama := true      # Işıma efekti açık/kapalı (PLAN.md §17.4).
var titresim := true     # Kıl payı ve seri basamağı titreşimi açık/kapalı.
var baslangic_turu := 0  # Hızlı başlangıç seçimi (Ilerleme.BASLANGIC_*; 0 = Normal), 2026-12-19.
var tema: String = "neon"  # Seçili renk teması; geçerli adlar Tema.SIRA'da.
# Saldırı adı → ana oyunda ya da bölümde görülen en yüksek hız kademesi (1–4) (PLAN.md §20).
var gorulen := {}
# Saldırı adı → { "seviye": int (0–8; 9 = boss'a ulaştı), "boss": bool } (PLAN.md §40).
var bolum_ilerleme := {}
# Öğreticisi tamamlanan saldırı adları (ve "AYNA"); Bölümler kilitlerinden ayrıdır (PLAN.md §23).
var ogretilen: Array[String] = []
const KISKAC_HATIRLATMA := 3  # İlk kaç Kıskaç'ta "Çift dokun!" hatırlatması çıkar (PLAN.md §56).
var kiskac_hatirlatma: int = KISKAC_HATIRLATMA
# Görev sayaçları (ad → toplam) ve toplanmış görev/başarım id'leri (PLAN.md §41).
var gorev_sayaclari: Dictionary = {}
var toplanan_gorevler: Array[String] = []
# Ödül çubuğu (PLAN.md §44): şimdiki dolum, doldurulmuş çubuk sayısı ve günün ilk oyunu işareti.
var cubuk_dolum: int = 0
var cubuk_sayisi: int = 0
var cubuk_son_gun: String = ""
# Mağaza noktasının söndüğü bakiye (PLAN.md §44; Task 6 kullanır).
var magaza_gorulen_bakiye: int = 0
# Ezber tabanlı leveller: en yüksek açık level (0 tabanlı), geçilen leveller ve deneme sayıları.
var level_acik_en_yuksek: int = 0
var level_gecildi: Array[int] = []
var level_denemeleri: Dictionary = {}


func _ready() -> void:
	yukle()
	if dil in diller():
		TranslationServer.set_locale(dil)


# Yüklü çeviri dillerinin kodları (bölge eki atılmış); önce "tr", "en", sonra alfabetik.
# Yeni dil = CSV'ye sütun eklemek (bkz. AGENTS.md).
func diller() -> Array[String]:
	var kodlar: Array[String] = []
	for yerel: String in TranslationServer.get_loaded_locales():
		var kod := yerel.split("_")[0]
		if not (kod in kodlar):
			kodlar.append(kod)
	kodlar.sort()
	var sirali: Array[String] = []
	for oncelikli: String in ["tr", "en"]:
		if oncelikli in kodlar:
			sirali.append(oncelikli)
			kodlar.erase(oncelikli)
	sirali.append_array(kodlar)
	return sirali


# Dilin kendi dilindeki adı (tablodaki DIL_ADI); çeviri nesnesi yoksa kodun büyük harfi.
func dil_adi(kod: String) -> String:
	var ceviri: Translation = TranslationServer.get_translation_object(kod)
	if ceviri == null:
		return kod.to_upper()
	var ad := String(ceviri.get_message("DIL_ADI"))
	return kod.to_upper() if ad.is_empty() else ad


func aktif_dil() -> String:
	if dil in diller():
		return dil
	return "tr" if TranslationServer.get_locale().begins_with("tr") else "en"


func dil_sec(kod: String) -> void:
	if not (kod in diller()):
		return
	dil = kod
	TranslationServer.set_locale(dil)
	kaydet()


# Her kategorinin ücretsiz varsayılan skini: çekirdek kristal, kalkan ve ok kalp.
static func kategori_varsayilani(kategori: String) -> String:
	match kategori:
		"cekirdek":
			return VARSAYILAN_CEKIRDEK
		"kalkan":
			return VARSAYILAN_KALKAN
	return VARSAYILAN_OK


func skin_acik(kategori: String, ad: String) -> bool:
	if ad == kategori_varsayilani(kategori):
		return true
	match kategori:
		"cekirdek":
			return acik_skinler.has(ad)
		"kalkan":
			return acik_kalkanlar.has(ad)
		"ok":
			return acik_oklar.has(ad)
	return false


func skin_sec(ad: String) -> void:
	if not (ad in SKINLER) or not skin_acik("cekirdek", ad):
		return
	skin = ad
	kaydet()


func kalkan_skin_sec(ad: String) -> void:
	if not (ad in KALKAN_SKINLERI) or not skin_acik("kalkan", ad):
		return
	kalkan_skin = ad
	kaydet()


func ok_skin_sec(ad: String) -> void:
	if not (ad in OK_SKINLERI) or not skin_acik("ok", ad):
		return
	ok_skin = ad
	kaydet()


func skin_satin_al(kategori: String, ad: String, fiyat: int) -> bool:
	if fiyat < 0:  # Görev/başarımla açılan deri satılmaz (PLAN.md §41).
		return false
	var gecerli_liste: Array[String] = _kategori_listesi(kategori)
	if not (ad in gecerli_liste):
		return false
	if not skin_acik(kategori, ad):
		# Yalnızca gerçek satın alma sayılır (açık skini yeniden takmak değil; PLAN.md §44).
		var bedel: int = maxi(fiyat, 0)
		if mavi_ok < bedel:
			return false
		mavi_ok -= bedel
		match kategori:
			"cekirdek":
				acik_skinler.append(ad)
			"kalkan":
				acik_kalkanlar.append(ad)
			"ok":
				acik_oklar.append(ad)
		sayac_ekle("satin_alma", 1, false)
	match kategori:
		"cekirdek":
			skin = ad
		"kalkan":
			kalkan_skin = ad
		"ok":
			ok_skin = ad
	kaydet()
	return true


func _kategori_listesi(kategori: String) -> Array[String]:
	match kategori:
		"cekirdek":
			return SKINLER
		"kalkan":
			return KALKAN_SKINLERI
		"ok":
			return OK_SKINLERI
	return []


func _acik_liste_yukle(deger: Variant, gecerli: Array[String], varsayilan: String) -> Array[String]:
	var sonuc: Array[String] = [varsayilan]
	if typeof(deger) == TYPE_ARRAY:
		for oge in deger:
			if typeof(oge) == TYPE_STRING and String(oge) in gecerli and not sonuc.has(String(oge)):
				sonuc.append(String(oge))
	return sonuc


func yukle() -> void:
	rekor = 0
	mavi_ok = 0
	skin = VARSAYILAN_CEKIRDEK
	kalkan_skin = VARSAYILAN_KALKAN
	ok_skin = VARSAYILAN_OK
	acik_skinler = [VARSAYILAN_CEKIRDEK]
	acik_kalkanlar = [VARSAYILAN_KALKAN]
	acik_oklar = [VARSAYILAN_OK]
	dil = ""
	ses_acik = true
	ses_duzeyi = 1.0
	muzik_duzeyi = 1.0
	efekt_duzeyi = 1.0
	arka_tini = true
	fps_goster = false
	parlama = true
	titresim = true
	baslangic_turu = 0
	tema = "neon"
	gorulen = {}
	bolum_ilerleme = {}
	ogretilen = []
	kiskac_hatirlatma = KISKAC_HATIRLATMA
	gorev_sayaclari = {}
	toplanan_gorevler = []
	cubuk_dolum = 0
	cubuk_sayisi = 0
	cubuk_son_gun = ""
	magaza_gorulen_bakiye = 0
	level_acik_en_yuksek = 0
	level_gecildi = []
	level_denemeleri = {}
	var dosya := ConfigFile.new()
	if dosya.load(dosya_yolu) != OK:
		return
	var okunan_rekor = dosya.get_value("oyun", "rekor", 0)
	if typeof(okunan_rekor) == TYPE_INT and okunan_rekor >= 0:
		rekor = okunan_rekor
	var okunan_mavi: Variant = dosya.get_value("oyun", "mavi_ok", 0)
	if typeof(okunan_mavi) == TYPE_INT and int(okunan_mavi) >= 0:
		mavi_ok = int(okunan_mavi)
	acik_skinler = _acik_liste_yukle(dosya.get_value("skinler", "cekirdek", [VARSAYILAN_CEKIRDEK]), SKINLER, VARSAYILAN_CEKIRDEK)
	acik_kalkanlar = _acik_liste_yukle(dosya.get_value("skinler", "kalkan", [VARSAYILAN_KALKAN]), KALKAN_SKINLERI, VARSAYILAN_KALKAN)
	acik_oklar = _acik_liste_yukle(dosya.get_value("skinler", "ok", [VARSAYILAN_OK]), OK_SKINLERI, VARSAYILAN_OK)
	var okunan_skin: Variant = dosya.get_value("ayarlar", "skin", VARSAYILAN_CEKIRDEK)
	if typeof(okunan_skin) == TYPE_STRING and String(okunan_skin) in SKINLER and skin_acik("cekirdek", String(okunan_skin)):
		skin = String(okunan_skin)
	var okunan_kalkan: Variant = dosya.get_value("ayarlar", "kalkan_skin", VARSAYILAN_KALKAN)
	if typeof(okunan_kalkan) == TYPE_STRING and String(okunan_kalkan) in KALKAN_SKINLERI and skin_acik("kalkan", String(okunan_kalkan)):
		kalkan_skin = String(okunan_kalkan)
	var okunan_ok: Variant = dosya.get_value("ayarlar", "ok_skin", VARSAYILAN_OK)
	if typeof(okunan_ok) == TYPE_STRING and String(okunan_ok) in OK_SKINLERI and skin_acik("ok", String(okunan_ok)):
		ok_skin = String(okunan_ok)
	var okunan_dil: Variant = dosya.get_value("ayarlar", "dil", "")
	if typeof(okunan_dil) == TYPE_STRING and String(okunan_dil) in diller():
		dil = String(okunan_dil)
	var okunan_acik = dosya.get_value("ayarlar", "ses_acik", true)
	if typeof(okunan_acik) == TYPE_BOOL:
		ses_acik = okunan_acik
	var okunan_duzey = dosya.get_value("ayarlar", "ses_duzeyi", 1.0)
	if typeof(okunan_duzey) in [TYPE_FLOAT, TYPE_INT] and okunan_duzey >= 0.0 and okunan_duzey <= 1.0:
		ses_duzeyi = float(okunan_duzey)
	var okunan_tini = dosya.get_value("ayarlar", "arka_tini", true)
	if typeof(okunan_tini) == TYPE_BOOL:
		arka_tini = okunan_tini
	# Eski kayıtlarda muzik_duzeyi / efekt_duzeyi yok: ses_duzeyi ve arka_tini'den geriye dönük göç.
	if dosya.has_section_key("ayarlar", "muzik_duzeyi"):
		var okunan_muzik = dosya.get_value("ayarlar", "muzik_duzeyi", 1.0)
		if typeof(okunan_muzik) in [TYPE_FLOAT, TYPE_INT] and okunan_muzik >= 0.0 and okunan_muzik <= 1.0:
			muzik_duzeyi = float(okunan_muzik)
	else:
		muzik_duzeyi = ses_duzeyi if arka_tini else 0.0
	if dosya.has_section_key("ayarlar", "efekt_duzeyi"):
		var okunan_efekt = dosya.get_value("ayarlar", "efekt_duzeyi", 1.0)
		if typeof(okunan_efekt) in [TYPE_FLOAT, TYPE_INT] and okunan_efekt >= 0.0 and okunan_efekt <= 1.0:
			efekt_duzeyi = float(okunan_efekt)
	else:
		efekt_duzeyi = ses_duzeyi
	var okunan_fps = dosya.get_value("ayarlar", "fps_goster", false)
	if typeof(okunan_fps) == TYPE_BOOL:
		fps_goster = okunan_fps
	var okunan_parlama = dosya.get_value("ayarlar", "parlama", true)
	if typeof(okunan_parlama) == TYPE_BOOL:
		parlama = okunan_parlama
	var okunan_titresim = dosya.get_value("ayarlar", "titresim", true)
	if typeof(okunan_titresim) == TYPE_BOOL:
		titresim = okunan_titresim
	var okunan_baslangic = dosya.get_value("ayarlar", "baslangic_turu", 0)
	if typeof(okunan_baslangic) == TYPE_INT:
		baslangic_turu = clampi(okunan_baslangic, 0, Ilerleme.BASLANGIC_REKOR.size() - 1)
	var okunan_tema: Variant = dosya.get_value("ayarlar", "tema", "neon")
	if typeof(okunan_tema) == TYPE_STRING:
		var tema_adi: String = String(okunan_tema)
		if tema_adi == ESKI_TEMA_ADI:  # Eski kayıt: tema yeni adıyla okunur.
			tema_adi = "zumrut"
		var tema_betik: GDScript = load("res://autoload/tema.gd")  # Geçerli adlar Tema.SIRA'da (tek kaynak).
		if tema_adi in tema_betik.SIRA:
			tema = tema_adi
	var okunan_gorulen = dosya.get_value("bolumler", "gorulen", {})
	if typeof(okunan_gorulen) == TYPE_DICTIONARY:
		for ad in okunan_gorulen:
			var kademe = okunan_gorulen[ad]
			if typeof(ad) == TYPE_STRING and typeof(kademe) == TYPE_INT and kademe >= 1:
				gorulen[ad] = mini(kademe, EN_YUKSEK_KADEME)
	var okunan_ilerleme = dosya.get_value("bolumler", "ilerleme", {})
	if typeof(okunan_ilerleme) == TYPE_DICTIONARY:
		for ad in okunan_ilerleme:
			var kayit = okunan_ilerleme[ad]
			if typeof(ad) != TYPE_STRING or typeof(kayit) != TYPE_DICTIONARY:
				continue
			var seviye = kayit.get("seviye", 0)
			if typeof(seviye) != TYPE_INT or int(seviye) < 0:
				continue
			var boss = kayit.get("boss", false)
			bolum_ilerleme[ad] = {
				"seviye": int(seviye),
				"boss": typeof(boss) == TYPE_BOOL and boss,
			}
	kiskac_hatirlatma = clampi(int(dosya.get_value("ogretici", "kiskac_hatirlatma", KISKAC_HATIRLATMA)), 0, KISKAC_HATIRLATMA)
	var okunan_ogretilen = dosya.get_value("ogretici", "gorulen", [])
	if typeof(okunan_ogretilen) == TYPE_ARRAY:
		for oge in okunan_ogretilen:
			if typeof(oge) == TYPE_STRING and not ogretilen.has(oge):
				ogretilen.append(oge)
	var okunan_sayaclar = dosya.get_value("gorevler", "sayaclar", {})
	if typeof(okunan_sayaclar) == TYPE_DICTIONARY:
		for ad in okunan_sayaclar:
			var deger = okunan_sayaclar[ad]
			if typeof(ad) == TYPE_STRING and typeof(deger) == TYPE_INT and int(deger) >= 0:
				gorev_sayaclari[String(ad)] = int(deger)
	var gorev_surumu: int = int(dosya.get_value("gorevler", "surum", 1))
	var okunan_toplanan = dosya.get_value("gorevler", "toplanan", [])
	if typeof(okunan_toplanan) == TYPE_ARRAY:
		for oge in okunan_toplanan:
			if typeof(oge) != TYPE_STRING:
				continue
			var ham := String(oge)
			var id: String = ham
			if gorev_surumu < GOREV_SURUMU and ESKI_SKOR_SURUM_1.has(ham):
				id = String(ESKI_SKOR_SURUM_1[ham])
			elif ESKI_GOREV_IDLERI.has(ham):
				id = String(ESKI_GOREV_IDLERI[ham])
			# Kaldırılan görev id'leri sessizce atlanır; geçerli karşılıklar yinelenmeden korunur.
			if not Gorevler.bul(id).is_empty() and not toplanan_gorevler.has(id):
				toplanan_gorevler.append(id)
	# Ödül çubuğu: bozuk değerler varsayılana, taşan dolum hedefin bir eksiğine kırpılır.
	var okunan_cubuk_sayi = dosya.get_value("cubuk", "sayi", 0)
	if typeof(okunan_cubuk_sayi) == TYPE_INT and int(okunan_cubuk_sayi) >= 0:
		cubuk_sayisi = int(okunan_cubuk_sayi)
	var okunan_cubuk_dolum = dosya.get_value("cubuk", "dolum", 0)
	if typeof(okunan_cubuk_dolum) == TYPE_INT:
		cubuk_dolum = clampi(int(okunan_cubuk_dolum), 0, Odul.hedef(cubuk_sayisi) - 1)
	var okunan_cubuk_gun = dosya.get_value("cubuk", "son_gun", "")
	if typeof(okunan_cubuk_gun) == TYPE_STRING:
		cubuk_son_gun = String(okunan_cubuk_gun)
	var okunan_bakiye = dosya.get_value("magaza", "gorulen_bakiye", 0)
	if typeof(okunan_bakiye) == TYPE_INT and int(okunan_bakiye) >= 0:
		magaza_gorulen_bakiye = int(okunan_bakiye)
	var okunan_lv_acik = dosya.get_value("leveller", "acik_en_yuksek", 0)
	if typeof(okunan_lv_acik) == TYPE_INT and int(okunan_lv_acik) >= 0:
		level_acik_en_yuksek = int(okunan_lv_acik)
	var okunan_lv_gecildi = dosya.get_value("leveller", "gecildi", [])
	if typeof(okunan_lv_gecildi) == TYPE_ARRAY:
		for oge in okunan_lv_gecildi:
			if typeof(oge) == TYPE_INT and int(oge) >= 0 and not level_gecildi.has(int(oge)):
				level_gecildi.append(int(oge))
	var okunan_lv_deneme = dosya.get_value("leveller", "denemeler", {})
	if typeof(okunan_lv_deneme) == TYPE_DICTIONARY:
		for anahtar in okunan_lv_deneme:
			var deger = okunan_lv_deneme[anahtar]
			if typeof(deger) == TYPE_INT and int(deger) >= 0:
				level_denemeleri[String(anahtar)] = int(deger)
	_gorevleri_geriye_donuk_tamamla()


func kaydet() -> void:
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", rekor)
	dosya.set_value("oyun", "mavi_ok", mavi_ok)
	dosya.set_value("ayarlar", "skin", skin)
	dosya.set_value("ayarlar", "kalkan_skin", kalkan_skin)
	dosya.set_value("ayarlar", "ok_skin", ok_skin)
	dosya.set_value("skinler", "cekirdek", acik_skinler)
	dosya.set_value("skinler", "kalkan", acik_kalkanlar)
	dosya.set_value("skinler", "ok", acik_oklar)
	dosya.set_value("ayarlar", "dil", dil)
	dosya.set_value("ayarlar", "ses_acik", ses_acik)
	dosya.set_value("ayarlar", "ses_duzeyi", ses_duzeyi)
	dosya.set_value("ayarlar", "muzik_duzeyi", muzik_duzeyi)
	dosya.set_value("ayarlar", "efekt_duzeyi", efekt_duzeyi)
	dosya.set_value("ayarlar", "arka_tini", arka_tini)
	dosya.set_value("ayarlar", "fps_goster", fps_goster)
	dosya.set_value("ayarlar", "parlama", parlama)
	dosya.set_value("ayarlar", "titresim", titresim)
	dosya.set_value("ayarlar", "baslangic_turu", baslangic_turu)
	dosya.set_value("ayarlar", "tema", tema)
	dosya.set_value("bolumler", "gorulen", gorulen)
	dosya.set_value("bolumler", "ilerleme", bolum_ilerleme)
	dosya.set_value("ogretici", "gorulen", ogretilen)
	dosya.set_value("ogretici", "kiskac_hatirlatma", kiskac_hatirlatma)
	dosya.set_value("gorevler", "surum", GOREV_SURUMU)
	dosya.set_value("gorevler", "sayaclar", gorev_sayaclari)
	dosya.set_value("gorevler", "toplanan", toplanan_gorevler)
	dosya.set_value("cubuk", "dolum", cubuk_dolum)
	dosya.set_value("cubuk", "sayi", cubuk_sayisi)
	dosya.set_value("cubuk", "son_gun", cubuk_son_gun)
	dosya.set_value("magaza", "gorulen_bakiye", magaza_gorulen_bakiye)
	dosya.set_value("leveller", "acik_en_yuksek", level_acik_en_yuksek)
	dosya.set_value("leveller", "gecildi", level_gecildi)
	dosya.set_value("leveller", "denemeler", level_denemeleri)
	dosya.save(dosya_yolu)


# Skor rekoru geçerse kaydeder ve true döner.
func rekor_dene(skor: int) -> bool:
	if skor <= rekor:
		return false
	rekor = skor
	kaydet()
	return true


# Saldırı bir hızda görüldü: o kademe ve altındakiler açılır. Yeni bir şey açıldıysa kaydeder, true döner.
func saldiri_gordu(ad: String, kademe: int) -> bool:
	kademe = clampi(kademe, 1, EN_YUKSEK_KADEME)
	if gorulen.get(ad, 0) >= kademe:
		return false
	gorulen[ad] = kademe
	kaydet()
	return true


func saldiri_acik(ad: String) -> bool:
	return gorulen.get(ad, 0) >= 1


# Bölümde ulaşılan en yüksek seviye (0 tabanlı; boss'a ulaştıysa seviye sayısı). Kayıt yoksa 0.
func bolum_seviyesi(ad: String) -> int:
	var kayit = bolum_ilerleme.get(ad, {})
	if typeof(kayit) != TYPE_DICTIONARY:
		return 0
	# Seviye sayısı azalırsa (2026-12-18: 8 → 7) eski kayıt en fazla boss'a (seviye_sayisi) kırpılır.
	var en_yuksek: int = BolumTablolari.seviye_sayisi(ad) if BolumTablolari.boss_var(ad) \
		else maxi(BolumTablolari.seviye_sayisi(ad) - 1, 0)
	return clampi(int(kayit.get("seviye", 0)), 0, en_yuksek)


# Seviye yükseldiyse yazar ve kaydeder; düşük/eşit seviyede false döner.
func bolum_seviye_ulasti(ad: String, seviye: int) -> bool:
	if seviye <= bolum_seviyesi(ad):
		return false
	var kayit: Dictionary = bolum_ilerleme.get(ad, {})
	kayit["seviye"] = seviye
	if not kayit.has("boss"):
		kayit["boss"] = false
	bolum_ilerleme[ad] = kayit
	kaydet()
	return true


func boss_yenildi_mi(ad: String) -> bool:
	var kayit = bolum_ilerleme.get(ad, {})
	if typeof(kayit) != TYPE_DICTIONARY:
		return false
	return bool(kayit.get("boss", false))


# Boss ilk kez yenildiyse kaydeder ve true döner (ödül yalnızca bir kez verilir).
func boss_yenildi_kaydet(ad: String) -> bool:
	if boss_yenildi_mi(ad):
		return false
	var kayit: Dictionary = bolum_ilerleme.get(ad, {})
	kayit["boss"] = true
	if not kayit.has("seviye"):
		kayit["seviye"] = 0
	bolum_ilerleme[ad] = kayit
	kaydet()
	return true


# Saldırı öğreticisi tamamlandı ya da ayna öğreticisi gösterildi (PLAN.md §23).
func ogretici_gordu(ad: String) -> void:
	if not ogretilen.has(ad):
		ogretilen.append(ad)


func ogretici_gorulmus(ad: String) -> bool:
	return ogretilen.has(ad)


func ogreticileri_sifirla() -> void:
	ogretilen = []
	kiskac_hatirlatma = KISKAC_HATIRLATMA


func rekoru_sifirla() -> void:
	rekor = 0


func mavi_ok_ekle(adet: int) -> void:
	if adet <= 0:
		return
	mavi_ok += adet
	kaydet()


func mavi_ok_harca(adet: int) -> bool:
	if adet <= 0 or mavi_ok < adet:
		return false
	mavi_ok -= adet
	kaydet()
	return true


# --- Mağaza noktası (PLAN.md §44) ---

# Üç skin kategorisinde bakiyeyle alınabilecek kilitli bir skin var mı? (Eşya ve temalar hariç:
# eşyalar hep ucuz olduğu için nokta hiç sönmezdi.) Patron gibi fiyatı negatif skinler sayılmaz.
func alinabilir_var() -> bool:
	for kategori: String in ["cekirdek", "kalkan", "ok"]:
		for ad: String in _kategori_listesi(kategori):
			if skin_acik(kategori, ad):
				continue
			var bedel: int = _skin_fiyati(kategori, ad)
			if bedel > 0 and bedel <= mavi_ok:
				return true
	return false


# Mağaza açıldı: nokta söner; bakiye bu değeri aşınca yeniden yanar.
func magaza_goruldu() -> void:
	magaza_gorulen_bakiye = mavi_ok
	kaydet()


func _skin_fiyati(kategori: String, ad: String) -> int:
	match kategori:
		"cekirdek":
			return CekirdekCizim.fiyat(ad)
		"kalkan":
			return KalkanCizim.fiyat(ad)
		"ok":
			return OkCizim.fiyat(ad)
	return 0


# --- Ödül çubuğu (PLAN.md §44) ---

# Bu gün henüz oynanmadıysa true (günün ilk oyunu ×2 için).
func gunun_ilki_mi(gun: String) -> bool:
	return gun != cubuk_son_gun


# Günü işaretler; kaydetmez (oyun koşu çarpanını belirlerken kaydı kendisi yazar).
func gunu_isaretle(gun: String) -> void:
	cubuk_son_gun = gun


# Çubuğa blok ekler: çarpan ve rekor ikramiyesi uygulanır, dolan çubuklar mavi ok verir.
# Görev sayacına (mavi_ok) dokunmaz; yalnızca harcanabilir bakiyeyi artırır.
func cubuk_ekle(blok: int, yeni_rekor: bool, carpan: int = 1) -> Dictionary:
	var eklenen: int = maxi(blok, 0) * maxi(carpan, 1) + (Odul.REKOR_IKRAMIYESI if yeni_rekor else 0)
	var onceki_dolum: int = cubuk_dolum
	var onceki_hedef: int = Odul.hedef(cubuk_sayisi)
	var hesap: Dictionary = Odul.hesapla(cubuk_dolum, cubuk_sayisi, eklenen)
	cubuk_dolum = int(hesap["dolum"])
	cubuk_sayisi = int(hesap["sayi"])
	mavi_ok += int(hesap["kazanilan"])
	kaydet()
	hesap["eklenen"] = eklenen
	hesap["gunun_ilki"] = carpan > 1
	hesap["rekor_ikramiyesi"] = yeni_rekor
	hesap["onceki_dolum"] = onceki_dolum
	hesap["onceki_hedef"] = onceki_hedef
	return hesap


# Menüdeki ince çubuk için durum.
func cubuk_durumu() -> Dictionary:
	return {"dolum": cubuk_dolum, "sayi": cubuk_sayisi, "hedef": Odul.hedef(cubuk_sayisi)}


# --- Görevler ve başarımlar (PLAN.md §41) ---

func sayac(ad: String) -> int:
	var deger = gorev_sayaclari.get(ad, 0)
	if typeof(deger) != TYPE_INT:
		return 0
	return int(deger)


# Sayacı artırır; bu artışla YENİ biten görev/başarım id'lerini döner (oyun bunları bildirir).
func sayac_ekle(ad: String, miktar: int = 1, kaydet_: bool = true) -> Array[String]:
	if miktar <= 0:
		return []
	var eski := _tamam_durumu()
	gorev_sayaclari[ad] = sayac(ad) + miktar
	_boss_hepsini_guncelle(ad)
	var yeni := _yeni_bitenler(eski)
	if kaydet_:
		kaydet()
	return yeni


# Sayacı en az `deger` yapar (skor ve boss sayaçları geri gitmez); yeni bitenleri döner.
func sayac_en_az(ad: String, deger: int, kaydet_: bool = true) -> Array[String]:
	if deger <= sayac(ad):
		return []
	var eski := _tamam_durumu()
	gorev_sayaclari[ad] = deger
	_boss_hepsini_guncelle(ad)
	var yeni := _yeni_bitenler(eski)
	if kaydet_:
		kaydet()
	return yeni


func gorev_toplanabilir(id: String) -> bool:
	if Gorevler.bul(id).is_empty() or Gorevler.yakinda_mi(id) or toplanan_gorevler.has(id):
		return false
	return Gorevler.tamam_mi(id, gorev_sayaclari)


# Ödül yalnızca "Topla" ile verilir; aynı görev ikinci kez toplanamaz.
func gorev_topla(id: String) -> bool:
	if not gorev_toplanabilir(id):
		return false
	var tanim := Gorevler.bul(id)
	var odul: int = int(tanim.get("odul", 0))
	if odul > 0:
		mavi_ok += odul
	var skin := String(tanim.get("skin", ""))
	if skin != "" and not acik_kalkanlar.has(skin):
		acik_kalkanlar.append(skin)
	toplanan_gorevler.append(id)
	kaydet()
	return true


func toplanacak_var() -> bool:
	for tanim: Dictionary in Gorevler.LISTE:
		if gorev_toplanabilir(String(tanim["id"])):
			return true
	return false


# Biten bütün görevler kendiliğinden toplanmaz (2026-12-12): oyuncu ödülleri Görevler ekranında
# "Topla" ile kendisi alır. Bu yüzden toplu toplama yardımcısı yoktur.


# boss_<AD> sayacı dolunca Kimmiş Patron sayacı (boss_hepsi) yeniden hesaplanır.
func _boss_hepsini_guncelle(ad: String) -> void:
	if not ad.begins_with("boss_") or ad == "boss_hepsi":
		return
	gorev_sayaclari["boss_hepsi"] = _yenilen_boss_sayisi()


func _yenilen_boss_sayisi() -> int:
	var sayi := 0
	for ad in gorev_sayaclari:
		if typeof(ad) != TYPE_STRING:
			continue
		var anahtar := String(ad)
		if anahtar.begins_with("boss_") and anahtar != "boss_hepsi" and sayac(anahtar) >= 1:
			sayi += 1
	return sayi


# Sayaç değişiminden önceki tamamlanma durumu (yeni bitenleri bulmak için).
func _tamam_durumu() -> Dictionary:
	var durum := {}
	for tanim: Dictionary in Gorevler.LISTE:
		var id := String(tanim["id"])
		durum[id] = Gorevler.tamam_mi(id, gorev_sayaclari)
	return durum


func _yeni_bitenler(eski: Dictionary) -> Array[String]:
	var yeni: Array[String] = []
	for tanim: Dictionary in Gorevler.LISTE:
		var id := String(tanim["id"])
		if bool(eski.get(id, false)):
			continue
		if Gorevler.tamam_mi(id, gorev_sayaclari):
			yeni.append(id)
	return yeni


# Görülen farklı saldırı sayısı: saldiri_cesit görevi ve geriye dönük tamamlama bunu kullanır.
func gorulen_saldiri_sayisi() -> int:
	var sayi := 0
	for tanim in Saldirilar.LISTE:
		var ad := String(tanim.get("ad", ""))
		if ad != "" and int(gorulen.get(ad, 0)) >= 1:
			sayi += 1
	return sayi


# Eski kayıtta görev bölümü yok: rekor ve yenilmiş boss'lar geriye dönük tamam sayılır (PLAN.md §41).
func _gorevleri_geriye_donuk_tamamla() -> void:
	if rekor > sayac("skor_tek"):
		gorev_sayaclari["skor_tek"] = rekor
	# Görülen saldırılar "kaç farklı saldırıyla karşılaştın" görevini geriye dönük doldurur (PLAN.md §44).
	var saldiri := gorulen_saldiri_sayisi()
	if saldiri > sayac("saldiri_cesit"):
		gorev_sayaclari["saldiri_cesit"] = saldiri
	for ad in bolum_ilerleme:
		if typeof(ad) == TYPE_STRING and boss_yenildi_mi(String(ad)):
			if sayac("boss_" + String(ad)) < 1:
				gorev_sayaclari["boss_" + String(ad)] = 1
	gorev_sayaclari["boss_hepsi"] = _yenilen_boss_sayisi()
	_level_sayaclarini_esitle()


func _level_sayaclarini_esitle() -> void:
	if level_gecildi.size() > sayac("level_gec"):
		gorev_sayaclari["level_gec"] = level_gecildi.size()
	for no: int in [5, 10, 15, 20]:
		if level_gecildi.has(no - 1) and sayac("level_%d" % no) < 1:
			gorev_sayaclari["level_%d" % no] = 1


# --- Leveller ---

func level_acik_mi(i: int) -> bool:
	return i >= 0 and i <= level_acik_en_yuksek


func level_gecildi_mi(i: int) -> bool:
	return level_gecildi.has(i)


# Level geçilince çağrılır: sonraki leveli açar, ilk geçişse true döner (ödül yalnızca bir kez).
func level_gec(i: int) -> bool:
	if i < 0:
		return false
	var ilk_gecis: bool = not level_gecildi.has(i)
	var degisti: bool = ilk_gecis
	if ilk_gecis:
		level_gecildi.append(i)
	if i + 1 > level_acik_en_yuksek:
		level_acik_en_yuksek = i + 1
		degisti = true
	if degisti:
		_level_sayaclarini_esitle()
		kaydet()
	return ilk_gecis


func level_deneme_ekle(i: int) -> int:
	if i < 0:
		return 0
	var anahtar := str(i)
	var yeni: int = int(level_denemeleri.get(anahtar, 0)) + 1
	level_denemeleri[anahtar] = yeni
	kaydet()
	return yeni


func level_deneme_sayisi(i: int) -> int:
	return int(level_denemeleri.get(str(i), 0))

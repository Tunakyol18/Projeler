extends Node

# Kalıcı veriler: rekor skor, ayarlar (tema, ses) ve görülen saldırılar (Bölümler kilitleri). Dosya bozuk veya yoksa varsayılanlar
# kullanılır.

const VARSAYILAN_TEMA := "neon"
const VARSAYILAN_SES_STILI := "neon"
const SES_STILLERI := ["fiziksel", "neon"]  # Ses.STILLER ile aynı (PLAN.md §18).
const DILLER: Array[String] = ["tr", "en"]
const EN_YUKSEK_KADEME := 4  # BolumAkisi.KADEMELER sayısı.

var dosya_yolu := "user://ayarlar.cfg"
var rekor: int = 0
var mavi_ok: int = 0
var tema: String = VARSAYILAN_TEMA
var dil: String = ""  # Boşsa sistem dili; "tr" veya "en" seçilince kaydedilir.
var ses_acik := true
var ses_duzeyi := 1.0  # 0–1
var ses_stili: String = VARSAYILAN_SES_STILI
var arka_tini := true  # Arkadaki pad (PLAN.md §18).
var fps_goster := false  # FPS sayacı (PLAN.md §17.4).
var parlama := true      # Işıma efekti açık/kapalı (PLAN.md §17.4).
# Saldırı adı → ana oyunda ya da bölümde görülen en yüksek hız kademesi (1–4) (PLAN.md §20).
var gorulen := {}
# Öğreticisi tamamlanan saldırı adları (ve "AYNA"); Bölümler kilitlerinden ayrıdır (PLAN.md §23).
var ogretilen: Array[String] = []


func _ready() -> void:
	yukle()
	if dil in DILLER:
		TranslationServer.set_locale(dil)


func aktif_dil() -> String:
	if dil in DILLER:
		return dil
	return "tr" if TranslationServer.get_locale().begins_with("tr") else "en"


func dil_sec(kod: String) -> void:
	if not (kod in DILLER):
		return
	dil = kod
	TranslationServer.set_locale(dil)
	kaydet()


func yukle() -> void:
	rekor = 0
	mavi_ok = 0
	tema = VARSAYILAN_TEMA
	dil = ""
	ses_acik = true
	ses_duzeyi = 1.0
	ses_stili = VARSAYILAN_SES_STILI
	arka_tini = true
	fps_goster = false
	parlama = true
	gorulen = {}
	ogretilen = []
	var dosya := ConfigFile.new()
	if dosya.load(dosya_yolu) != OK:
		return
	var okunan_rekor = dosya.get_value("oyun", "rekor", 0)
	if typeof(okunan_rekor) == TYPE_INT and okunan_rekor >= 0:
		rekor = okunan_rekor
	var okunan_mavi: Variant = dosya.get_value("oyun", "mavi_ok", 0)
	if typeof(okunan_mavi) == TYPE_INT and int(okunan_mavi) >= 0:
		mavi_ok = int(okunan_mavi)
	var okunan_tema = dosya.get_value("ayarlar", "tema", VARSAYILAN_TEMA)
	if typeof(okunan_tema) == TYPE_STRING:
		tema = okunan_tema
	var okunan_dil: Variant = dosya.get_value("ayarlar", "dil", "")
	if typeof(okunan_dil) == TYPE_STRING and okunan_dil in DILLER:
		dil = String(okunan_dil)
	var okunan_acik = dosya.get_value("ayarlar", "ses_acik", true)
	if typeof(okunan_acik) == TYPE_BOOL:
		ses_acik = okunan_acik
	var okunan_duzey = dosya.get_value("ayarlar", "ses_duzeyi", 1.0)
	if typeof(okunan_duzey) in [TYPE_FLOAT, TYPE_INT] and okunan_duzey >= 0.0 and okunan_duzey <= 1.0:
		ses_duzeyi = float(okunan_duzey)
	var okunan_stil = dosya.get_value("ayarlar", "ses_stili", VARSAYILAN_SES_STILI)
	if okunan_stil in SES_STILLERI:
		ses_stili = okunan_stil
	var okunan_tini = dosya.get_value("ayarlar", "arka_tini", true)
	if typeof(okunan_tini) == TYPE_BOOL:
		arka_tini = okunan_tini
	var okunan_fps = dosya.get_value("ayarlar", "fps_goster", false)
	if typeof(okunan_fps) == TYPE_BOOL:
		fps_goster = okunan_fps
	var okunan_parlama = dosya.get_value("ayarlar", "parlama", true)
	if typeof(okunan_parlama) == TYPE_BOOL:
		parlama = okunan_parlama
	var okunan_gorulen = dosya.get_value("bolumler", "gorulen", {})
	if typeof(okunan_gorulen) == TYPE_DICTIONARY:
		for ad in okunan_gorulen:
			var kademe = okunan_gorulen[ad]
			if typeof(ad) == TYPE_STRING and typeof(kademe) == TYPE_INT and kademe >= 1:
				gorulen[ad] = mini(kademe, EN_YUKSEK_KADEME)
	var okunan_ogretilen = dosya.get_value("ogretici", "gorulen", [])
	if typeof(okunan_ogretilen) == TYPE_ARRAY:
		for oge in okunan_ogretilen:
			if typeof(oge) == TYPE_STRING and not ogretilen.has(oge):
				ogretilen.append(oge)


func kaydet() -> void:
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", rekor)
	dosya.set_value("oyun", "mavi_ok", mavi_ok)
	dosya.set_value("ayarlar", "tema", tema)
	dosya.set_value("ayarlar", "dil", dil)
	dosya.set_value("ayarlar", "ses_acik", ses_acik)
	dosya.set_value("ayarlar", "ses_duzeyi", ses_duzeyi)
	dosya.set_value("ayarlar", "ses_stili", ses_stili)
	dosya.set_value("ayarlar", "arka_tini", arka_tini)
	dosya.set_value("ayarlar", "fps_goster", fps_goster)
	dosya.set_value("ayarlar", "parlama", parlama)
	dosya.set_value("bolumler", "gorulen", gorulen)
	dosya.set_value("ogretici", "gorulen", ogretilen)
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


# kademe 1–4.
func kademe_acik(ad: String, kademe: int) -> bool:
	return kademe >= 1 and gorulen.get(ad, 0) >= kademe


# Saldırı öğreticisi tamamlandı ya da ayna öğreticisi gösterildi (PLAN.md §23).
func ogretici_gordu(ad: String) -> void:
	if not ogretilen.has(ad):
		ogretilen.append(ad)


func ogretici_gorulmus(ad: String) -> bool:
	return ogretilen.has(ad)


func ogreticileri_sifirla() -> void:
	ogretilen = []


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

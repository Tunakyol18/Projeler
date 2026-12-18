class_name CifteKalkan
extends RefCounted

# Ayna kalkanı (eski adı çifte kalkan) ve tam kalkan (koruma halkası) (PLAN.md §26, §43).
# Ayna hakkı artık blokla kazanılmaz: yalnızca Kıskaç saldırısı verir ve Kıskaç bitince
# kullanılmamış hak silinir. Ana oyunda tam kalkan artık blokla kendiliğinden gelmez: hak, yük ve
# Kurtarıcı'ya güçlenme Yetenekler'de sayılır, kalkan düğmeyle takılır (spec 2026-12-18 §6.3).
# Buradaki blok sayaçları (blok_kaydet_esik / ustalik_*) yalnız Ustalıkta kullanılır.
# Oyuncu hakkı açarsa kalkanın karşısında ikinci bir kalkan belirir; SURE dolunca ya da karşı
# taraf AZAMI_BLOK ok blokladığında kapanır. Tam kalkan ayrıdır: ayna açılınca kalır ve kalbe
# değen bir oku yutar; kırılınca ayna hakkı gitmez.

const HALKA_BLOK_YAVAS := 50
const HALKA_BLOK_HIZLI := 25
const HALKA_HIZLI_KADEME := 3
const KAZANC_HALKA := 2
const KAZANC_GUCLU := 4
const SURE := 8.0         # Kullanıcı (2026-12-06): ok toleransı uzatıldı (5 → 8 sn, 3 → 6 ok).
const AZAMI_BLOK := 6
# Ustalıkta blokla tam kalkan (kullanıcı, 2026-12-17). 0 tabanlı seviye; boss = seviye_sayisi() (7).
const USTALIK_HALKA_SEVIYE := 4      # 5. seviyeden itibaren 50 blokta bir.
const USTALIK_HIZLI_SEVIYE := 6      # 7. seviyeden itibaren 25 blokta bir.
const USTALIK_KURTARICI_SEVIYE := 7  # Boss'ta Kurtarıcı güçlenmesi de açık (8. seviye 2026-12-18'de kalktı).

var halka_sayac := 0
var guclenme_sayac := 0
var hak_var := false    # Ayna hakkı (çift dokunuş / Boşluk). Yalnız Kıskaç verir.
var halka_var := false  # Yedek can (kalbin etrafındaki tam kalkan).
var guclu := false      # Kurtarıcı (güçlenmiş) tam kalkan (PLAN.md §58).
var acik := false
var kalan_sure := 0.0
var kalan_blok := 0


static func halka_gereken(kademe: int) -> int:
	return HALKA_BLOK_HIZLI if kademe >= HALKA_HIZLI_KADEME else HALKA_BLOK_YAVAS


# Ustalık seviyesinde tam kalkan için gereken blok; 0 = bu seviyede blokla kalkan yok.
static func ustalik_gereken(seviye: int) -> int:
	if seviye < USTALIK_HALKA_SEVIYE:
		return 0
	return HALKA_BLOK_HIZLI if seviye >= USTALIK_HIZLI_SEVIYE else HALKA_BLOK_YAVAS


static func ustalik_guclenme_acik(seviye: int) -> bool:
	return seviye >= USTALIK_KURTARICI_SEVIYE


# Bu blokla kazanılanların bit maskesini döner (0 = yok, KAZANC_HALKA, KAZANC_GUCLU). Ayna hakkı
# blokla kazanılmaz; onu yalnızca Kıskaç verir.
func blok_kaydet(kademe: int) -> int:
	return blok_kaydet_esik(halka_gereken(kademe), true)


# gereken: halka (ve güçlenme) için blok sayısı (<= 0 ise hiçbir şey sayılmaz). guclenme_acik false
# iken halka doluyken sayaç durur (Ustalığın 1–7. seviyeleri).
func blok_kaydet_esik(gereken: int, guclenme_acik: bool) -> int:
	if gereken <= 0:
		return 0
	if halka_var:
		if guclu or not guclenme_acik:
			return 0
		guclenme_sayac += 1
		if guclenme_sayac >= gereken:
			guclu = true
			guclenme_sayac = 0
			return KAZANC_GUCLU
		return 0
	halka_sayac += 1
	if halka_sayac >= gereken:
		halka_var = true
		halka_sayac = 0
		return KAZANC_HALKA
	return 0


# Ayna hakkını ve tam kalkanı doldurur (Kıskaç kartı ve bölümün verdiği hak).
func hak_ver() -> void:
	hak_var = true
	if not halka_var:  # Halka zaten varsa güçlenme ve sayacı korunur (Kıskaç güçlü kalkanı silmesin).
		guclu = false
		guclenme_sayac = 0
	halka_var = true
	halka_sayac = 0


func guclu_mu() -> bool:
	return halka_var and guclu


# Kullanılmamış ayna hakkını siler; açık ayna kapatılmaz (oyuncu açtığı aynayı kaybetmez).
func hak_sil() -> void:
	if not acik:
		hak_var = false


# Hak varsa ve kalkan kapalıysa açar (ayna hakkı harcanır, halka kalır); açıldıysa true.
func ac() -> bool:
	if not hak_var or acik:
		return false
	hak_var = false
	acik = true
	kalan_sure = SURE
	kalan_blok = AZAMI_BLOK
	return true


# Açıksa süreyi düşürür; bu çağrıda kapandıysa true.
func ilerle(delta: float) -> bool:
	if not acik:
		return false
	kalan_sure -= delta
	if kalan_sure <= 0.0:
		_kapat()
		return true
	return false


# Karşı kalkanın bir blokunu sayar; blok hakkı bitip kapandıysa true.
func karsi_blok() -> bool:
	if not acik:
		return false
	kalan_blok -= 1
	if kalan_blok <= 0:
		_kapat()
		return true
	return false


# Halka varsa kalbe değen oku yutar (halka gider, ayna hakkı kalır); yuttuysa true.
func hakki_kullan() -> bool:
	if not halka_var:
		return false
	halka_var = false
	guclu = false
	guclenme_sayac = 0
	return true


func kapat() -> void:
	_kapat()


func _kapat() -> void:
	acik = false
	kalan_sure = 0.0
	kalan_blok = 0

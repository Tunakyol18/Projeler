class_name Yetenekler
extends RefCounted

# Ana oyunun yetenek durumu (saf mantık): kalkan hakkı, kalkan yükleri, ulti dolumu.
# Tam kalkanın kendisi (halka_var, guclu) CifteKalkan'da kalır; bu sınıf yalnız nasıl
# kazanılıp yüklendiğini yönetir. Ustalık ve ayna yolu CifteKalkan'da aynen sürer.
# Bkz. docs/superpowers/specs/2026-12-18-yetenekler-design.md §6.2.

# --- Ayar sayıları (tek yer, spec §9) ---
const KALKAN_ESIK := 25       # bu kadar blokta bir tık (hak ya da yük)
const AZAMI_YUK := 4          # bu kadar yükte kalkan patlamaya hazır (Kurtarıcı)
const KIL_PAYI_PUANI := 3     # kılpayı kurtarış sayaçlarda kaç blok sayılır
const ULTI_ESIK := 100        # ulti bu kadar blokta dolar
const KALKAN_KADEME := 2      # kalkan hakkı bu kademeden itibaren
const YUK_KADEME := 3         # yük biriktirme bu kademeden itibaren
const ULTI_KADEME := 4        # ulti bu kademeden itibaren
const ULTI_SURE := 10.0       # ulti süresi (sn) — kullanıcı 2026-12-19
const USTALIK_YUK_ESIK := 6   # Ustalık boss'unda yük başına blok (4 yük ≈ 24 blok, eski 25'lik Kurtarıcı temposu)
const KALKAN_IZ_SURE := 0.2   # düğmeden çekirdeğe ışık izi (sn); halka çizimi iz bitince belirir (spec §7.1)

# --- blok_kaydet olay bitleri ---
const OLAY_HAK := 1           # düğmeye kalkan hakkı geldi
const OLAY_YUK := 2           # takılı kalkana bir yük eklendi
const OLAY_HAZIR := 4         # yük AZAMI_YUK'a ulaştı (çağıran cifte.guclu = true yapar)
const OLAY_ULTI_HAZIR := 8    # ulti çubuğu doldu

# --- Durum ---
var sayac := 0                # KALKAN_ESIK'lik kalkan sayacı
var kalkan_hakki := false     # düğmede bekleyen hak (en fazla 1)
var yuk := 0                  # 0..AZAMI_YUK
var ulti_dolum := 0           # 0..ULTI_ESIK
var hak_esik := KALKAN_ESIK  # Son kayıtta kullanılan hak eşiği (düğmenin dolum oranı için)
var ulti_aktif := false
var ulti_kalan := 0.0


# Bir bloğu kaydeder (ana oyun); olay bit maskesi döner. puan: normal blokta 1, kılpayında KIL_PAYI_PUANI.
# Tık uygulanamıyorsa sayaç eşikte durur; uygulanabilir olunca sonraki blok tıkı verir.
func blok_kaydet(puan: int, kademe: int, halka_var: bool) -> int:
	var olay := 0
	if kademe >= KALKAN_KADEME:
		olay = blok_kaydet_esik(puan, KALKAN_ESIK, KALKAN_ESIK if kademe >= YUK_KADEME else 0, halka_var)
	if kademe >= ULTI_KADEME and not ulti_aktif and ulti_dolum < ULTI_ESIK:
		ulti_dolum = mini(ulti_dolum + puan, ULTI_ESIK)
		if ulti_dolum >= ULTI_ESIK:
			olay |= OLAY_ULTI_HAZIR
	return olay


# Kalkan sayacı (ana oyun + Ustalık): halka yokken hak_esik_ blokta düğmeye hak, halka varken yuk_esik
# blokta bir yük (yuk_esik <= 0: yük yok). Ulti dolumuna dokunmaz. hak_esik_ <= 0 ise hiçbir şey sayılmaz.
func blok_kaydet_esik(puan: int, hak_esik_: int, yuk_esik: int, halka_var: bool) -> int:
	if hak_esik_ <= 0:
		return 0
	hak_esik = hak_esik_
	var olay := 0
	sayac += puan
	while true:
		var esik: int = yuk_esik if halka_var else hak_esik_
		if halka_var and (yuk_esik <= 0 or yuk >= AZAMI_YUK):
			sayac = mini(sayac, hak_esik_)
			break
		if not halka_var and kalkan_hakki:
			sayac = mini(sayac, hak_esik_)
			break
		if sayac < esik:
			break
		sayac -= esik
		if halka_var:
			yuk += 1
			olay |= OLAY_YUK
			if yuk >= AZAMI_YUK:
				olay |= OLAY_HAZIR
		else:
			kalkan_hakki = true
			olay |= OLAY_HAK
	return olay


# 4 yük doluyken düğmeye basıldı: yükler ve sayaç sıfırlanır (patlamayı çağıran yapar). Patladıysa true.
func patlat() -> bool:
	if yuk < AZAMI_YUK:
		return false
	yuk = 0
	sayac = 0
	return true


func patlamaya_hazir() -> bool:
	return yuk >= AZAMI_YUK


# Düğmedeki hakkı harcar. Halka zaten varsa düğme pasiftir; o denetimi çağıran yapar.
# Çağıran true dönünce cifte.halka_var = true; cifte.guclu = false yapar.
func kalkan_tak() -> bool:
	if not kalkan_hakki:
		return false
	kalkan_hakki = false
	yuk = 0
	sayac = 0
	return true


# Kalkan kırıldı ya da patladı: yükler gider, yeni hak için yine KALKAN_ESIK blok gerekir.
func halka_kirildi() -> void:
	yuk = 0
	sayac = 0


func ulti_baslat() -> bool:
	if ulti_aktif or ulti_dolum < ULTI_ESIK:
		return false
	ulti_dolum = 0
	ulti_aktif = true
	ulti_kalan = ULTI_SURE
	return true


# Ulti süresini düşürür; ulti bu çağrıda bittiyse true döner.
func ilerle(delta: float) -> bool:
	if not ulti_aktif:
		return false
	ulti_kalan -= delta
	if ulti_kalan <= 0.0:
		ulti_kalan = 0.0
		ulti_aktif = false
		return true
	return false


# Kaybetme: aktif ulti iptal olur; ulti dolumu, hak, yük ve sayaç korunur.
func olum() -> void:
	ulti_aktif = false
	ulti_kalan = 0.0


func kalkan_orani() -> float:
	return clampf(float(sayac) / maxi(hak_esik, 1), 0.0, 1.0)


func ulti_orani() -> float:
	return clampf(float(ulti_dolum) / ULTI_ESIK, 0.0, 1.0)


# yetenek: "kalkan", "yuk", "ulti".
static func acik_mi(yetenek: String, kademe: int) -> bool:
	match yetenek:
		"kalkan":
			return kademe >= KALKAN_KADEME
		"yuk":
			return kademe >= YUK_KADEME
		"ulti":
			return kademe >= ULTI_KADEME
	return false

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
const ULTI_SURE := 5.0        # ulti süresi (sn)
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
var ulti_aktif := false
var ulti_kalan := 0.0


# Bir bloğu kaydeder; olay bit maskesi döner. puan: normal blokta 1, kılpayında KIL_PAYI_PUANI.
# Tık uygulanamıyorsa sayaç KALKAN_ESIK'te durur; uygulanabilir olunca sonraki blok tıkı verir.
func blok_kaydet(puan: int, kademe: int, halka_var: bool) -> int:
	var olay := 0
	if kademe >= KALKAN_KADEME:
		sayac += puan
		while sayac >= KALKAN_ESIK:
			if not halka_var and not kalkan_hakki:
				sayac -= KALKAN_ESIK
				kalkan_hakki = true
				olay |= OLAY_HAK
			elif halka_var and kademe >= YUK_KADEME and yuk < AZAMI_YUK:
				sayac -= KALKAN_ESIK
				yuk += 1
				olay |= OLAY_YUK
				if yuk >= AZAMI_YUK:
					olay |= OLAY_HAZIR
			else:
				sayac = KALKAN_ESIK
				break
	if kademe >= ULTI_KADEME and not ulti_aktif and ulti_dolum < ULTI_ESIK:
		ulti_dolum = mini(ulti_dolum + puan, ULTI_ESIK)
		if ulti_dolum >= ULTI_ESIK:
			olay |= OLAY_ULTI_HAZIR
	return olay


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
	return clampf(float(sayac) / KALKAN_ESIK, 0.0, 1.0)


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

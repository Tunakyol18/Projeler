class_name BitisSozleri
extends RefCounted

# Bitiş ekranı söz seçim motoru: durum havuzları, tekrar engeli, kilometre taşı ilk rekorları,
# %20 nadir ücretsiz devam ("Burdan Bırakamazsın, İzin Vermiyorum") ve hayal kırıklığı tepkisi.

const IZIN_VERMIYORUM_SANSI: float = 0.20
const AGLAYAN_REKOR_ANAHTARI: String = "SOZ_REKOR_2"
const IZIN_VERMIYORUM_ANAHTARI: String = "SOZ_IZIN_VERMIYORUM"
const HAYAL_KIRIKLIGI_ANAHTARI: String = "SOZ_HAYAL_KIRIKLIGI"
const BILIYORDUM_ANAHTARI: String = "SOZ_BILIYORDUM"

const ESIKLER: Array[Dictionary] = [
	{ "deger": 2000, "anahtar": "SOZ_ESIK_2000" },
	{ "deger": 1000, "anahtar": "SOZ_ESIK_1000" },
	{ "deger": 500, "anahtar": "SOZ_ESIK_500" },
	{ "deger": 250, "anahtar": "SOZ_ESIK_250" },
]

const HAVUZLAR: Dictionary = {
	"rekor": ["SOZ_REKOR_1", "SOZ_REKOR_2", "SOZ_REKOR_3"],
	"yakin": ["SOZ_YAKIN_1", "SOZ_YAKIN_2", "SOZ_YAKIN_3", "SOZ_YAKIN_4"],
	"erken": ["SOZ_ERKEN_1", "SOZ_ERKEN_2", "SOZ_ERKEN_3", "SOZ_ERKEN_4"],
	"normal": ["SOZ_NORMAL_1", "SOZ_NORMAL_2", "SOZ_NORMAL_3"],
}

var _son_secilen: Dictionary = {}


# Tüm bitiş sözü çeviri anahtarlarını döner (çeviri testleri için).
static func tum_anahtarlar() -> Array[String]:
	var liste: Array[String] = [HAYAL_KIRIKLIGI_ANAHTARI, BILIYORDUM_ANAHTARI, IZIN_VERMIYORUM_ANAHTARI]
	for esik: Dictionary in ESIKLER:
		liste.append(String(esik["anahtar"]))
	for tur: String in HAVUZLAR:
		var havuz: Array = HAVUZLAR[tur]
		for anahtar: String in havuz:
			liste.append(anahtar)
	return liste


func sec(tur: String, skor: int, eski_rekor: int, yeni_rekor: bool,
		devam_kullanildi: bool, rng: RandomNumberGenerator, ucretsiz_hak_var: bool = true) -> Dictionary:
	# 1. Ücretsiz devam sonrası sonuç: rekor kırıldıysa zafer, kırılmadıysa hayal kırıklığı.
	if devam_kullanildi:
		if yeni_rekor:
			return {
				"anahtar": BILIYORDUM_ANAHTARI,
				"ucretsiz_devam": false,
				"aglayan_rekor": false,
				"hayal_kirikligi": false,
			}
		return {
			"anahtar": HAYAL_KIRIKLIGI_ANAHTARI,
			"ucretsiz_devam": false,
			"aglayan_rekor": false,
			"hayal_kirikligi": true,
		}

	# 2. Kilometre taşı ilk rekoru: eski rekor > 0 iken en yüksek ilk kez aşılan eşik.
	if yeni_rekor and eski_rekor > 0:
		for esik: Dictionary in ESIKLER:
			var deger: int = int(esik["deger"])
			if skor >= deger and eski_rekor < deger:
				return {
					"anahtar": String(esik["anahtar"]),
					"ucretsiz_devam": false,
					"aglayan_rekor": false,
					"hayal_kirikligi": false,
				}

	# 3. Nadir ücretsiz devam (yalnızca "yakin" ve koşuda ilk kez).
	if tur == "yakin" and not devam_kullanildi and ucretsiz_hak_var and rng.randf() < IZIN_VERMIYORUM_SANSI:
		return {
			"anahtar": IZIN_VERMIYORUM_ANAHTARI,
			"ucretsiz_devam": true,
			"aglayan_rekor": false,
			"hayal_kirikligi": false,
		}

	# 4. Durum havuzundan ardışık tekrar etmeden seçim.
	var grup: String = tur if HAVUZLAR.has(tur) else "normal"
	var adaylar: Array[String] = []
	for anahtar: String in HAVUZLAR[grup]:
		# İlk oyunda (eski_rekor <= 0) ağlayacak eski rekor yoktur.
		if anahtar == AGLAYAN_REKOR_ANAHTARI and eski_rekor <= 0:
			continue
		adaylar.append(anahtar)

	var onceki: String = String(_son_secilen.get(grup, ""))
	var filtrelenmis: Array[String] = []
	for aday: String in adaylar:
		if aday != onceki:
			filtrelenmis.append(aday)
	var kaynak: Array[String] = filtrelenmis if not filtrelenmis.is_empty() else adaylar
	var secilen: String = kaynak[rng.randi_range(0, kaynak.size() - 1)]
	_son_secilen[grup] = secilen
	return {
		"anahtar": secilen,
		"ucretsiz_devam": false,
		"aglayan_rekor": secilen == AGLAYAN_REKOR_ANAHTARI and eski_rekor > 0,
		"hayal_kirikligi": false,
	}

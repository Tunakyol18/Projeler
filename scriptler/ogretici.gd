class_name Ogretici
extends RefCounted

# Öğretici adım makinesi (PLAN.md §25–26, §56–57): TEMEL iki adımdır (CEVIR → PRATIK); saldırı
# öğreticileri OKUMA (kart, 2,2 sn) → GOSTERIM (hologram) → DENEME (oyuncu gerçek kalkanla).
# HALKA'da DENEME atlanır (pasif tam kalkan). SIRA_SENDE yoktur; TEMEL'de Geç yoktur, saldırı
# öğreticilerinde Geç öğreticinin tamamını atlar. Öğretici boyunca gerçek oyun durur.

const ASGARI_KART := 0.6          # OKUMA açıldıktan sonra "Geç"in etkin olduğu an (sn).
const OKUMA_SURESI := 1.2         # TEMEL CEVIR'de kart açıldıktan sonra girdi/el ipucunun açılma süresi (sn).
const SALDIRI_OKUMA_SURESI := 2.2 # Saldırı öğreticisinde kartın okuma süresi (sn).
const DENEME_BITIS := 0.4         # Dört yön / pratik tamamlanınca bir sonraki adıma kadar (sn).
const AZAMI_GOSTERIM := 14.0      # Güvenlik sınırı: gösterim bu süreden uzun sürmez (gerçek sn).
const DENEME_YON_SAYISI := 4
const PRATIK_OK_SAYISI := 3       # "Oku Durdur" pratiğinde bloklanacak ok sayısı.

enum Asama { YOK, OKUMA, CEVIR, GOSTERIM, DENEME, PRATIK }

# deneme_yon() sonucu. İstenmeyen yön sessizce yok sayılır (YOK_SAYILDI).
enum Deneme { YOK_SAYILDI, DOGRU }

var asama: int = Asama.YOK
var ad := ""

var _sure := 0.0
var _adimlar: Array[int] = []
var _adim := 0
var _deneme_yapilan: Array[int] = []
var _deneme_bekle := 0.0
var _istenen: Array[int] = []   # CEVIR'de sırayla istenen yönler (rastgele karışık).
var _ilk_kalkan_yon := Yon.YUKARI
var _pratik_tamamlanan := 0     # PRATIK'te bloklanan ok sayısı.
var kacan := 0                  # PRATIK'te kaçırılan ok sayısı.
var _rng := RandomNumberGenerator.new()
var _biten := ""               # Kendiliğinden (iptal edilmeden) biten son öğretici; biten_al() bir kez okur.


# Öğreticiyi başlatır. _sira_sende eski çağrılarla uyumluluk için tutulur (SIRA_SENDE kaldırıldı).
# kalkan_yon: TEMEL CEVIR'de ilk istenen yönün farklı olacağı kalkan yönü.
func basla(ad_: String, _sira_sende: bool = true, kalkan_yon: int = Yon.YUKARI) -> bool:
	if asama != Asama.YOK:
		return false
	ad = ad_
	_ilk_kalkan_yon = kalkan_yon if kalkan_yon in Yon.HEPSI else Yon.YUKARI
	if ad_ == "TEMEL":
		_adimlar = [Asama.CEVIR, Asama.PRATIK]
	elif ad_ == "HALKA":
		_adimlar = [Asama.OKUMA, Asama.GOSTERIM]
	else:
		_adimlar = [Asama.OKUMA, Asama.GOSTERIM, Asama.DENEME]
	_adim = 0
	_adim_uygula()
	return true


func ilerle(gercek_delta: float, gosterim_bitti: bool) -> String:
	match asama:
		Asama.OKUMA:
			_sure += gercek_delta
			if _sure >= SALDIRI_OKUMA_SURESI - 1e-6:
				return _sonraki_adim()
		Asama.CEVIR, Asama.PRATIK:
			_sure += gercek_delta
			if _zorunlu_bitti():
				_deneme_bekle += gercek_delta
				if _deneme_bekle >= DENEME_BITIS - 1e-6:
					return _sonraki_adim()
		Asama.GOSTERIM:
			_sure += gercek_delta
			if gosterim_bitti or _sure >= AZAMI_GOSTERIM - 1e-6:
				return _sonraki_adim()
		Asama.DENEME:
			_sure += gercek_delta
			if gosterim_bitti:
				return _sonraki_adim()
	return ""


# Kendiliğinden biten son öğreticinin adını bir kez döner (ilerle ya da Geç ile bitmiş olabilir).
func biten_al() -> String:
	var biten := _biten
	_biten = ""
	return biten


# "Geç" tuşu ya da Enter: saldırı öğreticisinin tamamını atlar (TEMEL'de Geç yoktur).
func gec() -> bool:
	if not gec_etkin():
		return false
	var biten := ad
	iptal()
	_biten = biten
	return true


# "Geç" tuşu basılabilir mi? OKUMA'da asgari süre dolduysa, GOSTERIM ve DENEME'de hemen.
func gec_etkin() -> bool:
	match asama:
		Asama.OKUMA:
			return _sure >= ASGARI_KART - 1e-6
		Asama.GOSTERIM, Asama.DENEME:
			return true
	return false


# CEVIR'de oyuncunun algılanan kaydırma yönü: istenen yönse sayılır (DOGRU), değilse sessizce yok
# sayılır (YOK_SAYILDI). Dördü dolunca adım kendiliğinden ilerler.
func deneme_yon(yon: int) -> int:
	if asama != Asama.CEVIR or not girdi_acik() or not (yon in Yon.HEPSI) \
			or _deneme_yapilan.size() >= DENEME_YON_SAYISI:
		return Deneme.YOK_SAYILDI
	if yon != istenen_yon():
		return Deneme.YOK_SAYILDI
	_deneme_yapilan.append(yon)
	return Deneme.DOGRU


# CEVIR'de sıradaki istenen yön (bittiyse Yon.YOK).
func istenen_yon() -> int:
	if asama != Asama.CEVIR or _deneme_yapilan.size() >= _istenen.size():
		return Yon.YOK
	return _istenen[_deneme_yapilan.size()]


# CEVIR'de okuma süresi doldu mu (girdi ve el ipucu bu andan sonra açılır)?
func okuma_bitti() -> bool:
	return asama == Asama.CEVIR and _sure >= OKUMA_SURESI - 1e-6


# PRATIK: ok oyuncunun kalkanına çarptı (üç ok bloklanınca adım biter).
func pratik_tamam() -> void:
	if asama == Asama.PRATIK and _pratik_tamamlanan < PRATIK_OK_SAYISI:
		_pratik_tamamlanan += 1


func pratik_kacti() -> void:
	if asama == Asama.PRATIK and _pratik_tamamlanan < PRATIK_OK_SAYISI:
		kacan += 1


func pratik_sayisi() -> int:
	return _pratik_tamamlanan if asama == Asama.PRATIK else 0


# Zorunlu (Geç ile atlanamayan, TEMEL) adımda mı?
func zorunlu_adim() -> bool:
	return asama in [Asama.CEVIR, Asama.PRATIK]


func zorunlu_tamam() -> bool:
	return _zorunlu_bitti()


func _zorunlu_bitti() -> bool:
	match asama:
		Asama.CEVIR:
			return _deneme_yapilan.size() >= DENEME_YON_SAYISI
		Asama.PRATIK:
			return _pratik_tamamlanan >= PRATIK_OK_SAYISI
	return false


# OKUMA adımının kendi doluluk oranı (0–1).
func okuma_ilerleme() -> float:
	if asama != Asama.OKUMA or SALDIRI_OKUMA_SURESI <= 0.0:
		return 0.0
	return clampf(_sure / SALDIRI_OKUMA_SURESI, 0.0, 1.0)


# Tüm öğreticinin 0–1 arası sürekli ilerleme oranı (alt_oran: GOSTERIM/DENEME iç oranı).
func ilerleme(alt_oran: float = 0.0) -> float:
	if _adimlar.is_empty():
		return 0.0
	var ic := 0.0
	match asama:
		Asama.OKUMA:
			ic = okuma_ilerleme()
		Asama.CEVIR:
			ic = float(_deneme_yapilan.size()) / float(DENEME_YON_SAYISI)
		Asama.PRATIK:
			ic = float(_pratik_tamamlanan) / float(PRATIK_OK_SAYISI)
		Asama.GOSTERIM, Asama.DENEME:
			ic = clampf(alt_oran, 0.0, 1.0)
	return clampf((float(_adim) + ic) / float(_adimlar.size()), 0.0, 1.0)


func deneme_yapilan() -> Array:
	return _deneme_yapilan.duplicate()


func deneme_sayisi() -> int:
	return _deneme_yapilan.size()


# O anki adımın 1 tabanlı sırası (YOK iken 0).
func adim_no() -> int:
	if asama == Asama.YOK:
		return 0
	return mini(_adim + 1, _adimlar.size())


# Toplam adım sayısı (TEMEL: 2, HALKA: 2, saldırılar ve MAVI_OK: 3).
func adim_sayisi() -> int:
	return _adimlar.size()


func hiz_carpani() -> float:
	return 0.0 if aktif() else 1.0


func girdi_acik() -> bool:
	if asama == Asama.CEVIR:
		return _sure >= OKUMA_SURESI - 1e-6
	return asama in [Asama.YOK, Asama.PRATIK, Asama.DENEME]


func aktif() -> bool:
	return asama != Asama.YOK


func iptal() -> void:
	asama = Asama.YOK
	ad = ""
	_sure = 0.0
	_adimlar.clear()
	_adim = 0
	_deneme_yapilan.clear()
	_deneme_bekle = 0.0
	_istenen.clear()
	_ilk_kalkan_yon = Yon.YUKARI
	_pratik_tamamlanan = 0
	kacan = 0
	_biten = ""


func _adim_uygula() -> void:
	asama = _adimlar[_adim]
	_sure = 0.0
	_deneme_bekle = 0.0
	if asama == Asama.CEVIR:
		_deneme_yapilan.clear()
		_istenen = _karistirilmis_yonler()
	elif asama == Asama.PRATIK:
		_pratik_tamamlanan = 0
		kacan = 0


# Dört yönü karıştırır; kalkanın o anki yönü en sona konur (ilk istenen yön kalkanın yönü olmaz;
# aynı yöne kaydırma da algılanan yönle en sonda sayılır).
func _karistirilmis_yonler() -> Array[int]:
	var yonler: Array[int] = []
	for y: int in Yon.HEPSI:
		if y != _ilk_kalkan_yon:
			yonler.append(y)
	_rng.randomize()
	for i in range(yonler.size() - 1, 0, -1):  # Karıştır (Fisher–Yates).
		var j := _rng.randi_range(0, i)
		var g := yonler[i]
		yonler[i] = yonler[j]
		yonler[j] = g
	yonler.append(_ilk_kalkan_yon)
	return yonler


func _sonraki_adim() -> String:
	_adim += 1
	if _adim >= _adimlar.size():
		var biten := ad
		iptal()
		_biten = biten
		return biten
	_adim_uygula()
	return ""

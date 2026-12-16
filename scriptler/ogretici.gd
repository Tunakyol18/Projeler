class_name Ogretici
extends RefCounted

# Öğretici adım makinesi (PLAN.md §25–26, §56): kart(lar) → hayalet gösterim → "Sıra sende!"
# → oyun. Kartlar süreyle kapanmaz; "Geç" tuşu ilerletir. TEMEL: kart, kaydırma denemesi (yönler
# rastgele sırayla tek tek), tek oku durdurma pratiği, kart; ardından gösterim. KISKAC: kart, gösterim,
# çift dokunuş denemesi. Deneme/pratik adımları ("zorunlu" adımlar) Geç ile atlanamaz: doğru hareket
# yapılmadan geçilmez. Öğretici boyunca gerçek oyun durur (hız çarpanı 0).

const ASGARI_KART := 0.6        # Kart/deneme açıldıktan sonra "Geç"in etkin olduğu an (sn).
const DENEME_BITIS := 0.4       # Dört yön tamamlanınca bir sonraki adıma kadar (sn).
const SIRA_SENDE_SURESI := 0.9
const AZAMI_GOSTERIM := 14.0    # Güvenlik sınırı: gösterim bu süreden uzun sürmez (gerçek sn).
const DENEME_YON_SAYISI := 4
const CIFT_BITIS := 1.0         # Ayna açılınca (görünsün diye) bir sonraki adıma kadar (sn).

enum Asama { YOK, TANITIM, DENEME, GOSTERIM, SIRA_SENDE, PRATIK, CIFT }

# deneme_yon() sonucu.
enum Deneme { YOK_SAYILDI, DOGRU, YANLIS }

var asama: int = Asama.YOK
var ad := ""
var sayfa: int = 0              # TEMEL'de 1..3 (kart metni), diğerlerinde 0.

var _sure := 0.0
var _adimlar: Array[int] = []
var _sayfalar: Array[int] = []
var _adim := 0
var _deneme_yapilan: Array[int] = []
var _deneme_bekle := 0.0
var _istenen: Array[int] = []   # DENEME'de sırayla istenen yönler (rastgele karışık).
var _zorunlu_tamam := false     # PRATIK/CIFT adımının hareketi yapıldı mı.
var kacan := 0                  # PRATIK'te kaçırılan ok sayısı.
var _rng := RandomNumberGenerator.new()
var _biten := ""               # Kendiliğinden (iptal edilmeden) biten son öğretici; biten_al() bir kez okur.


# sira_sende false ise (ardından başka öğretici gelecekse) "Sıra sende!" adımı atlanır; öğretici
# gösterim bitince biter.
func basla(ad_: String, sira_sende: bool = true) -> bool:
	if asama != Asama.YOK:
		return false
	ad = ad_
	if ad_ == "TEMEL":
		_adimlar = [Asama.TANITIM, Asama.DENEME, Asama.PRATIK, Asama.TANITIM, Asama.GOSTERIM, Asama.SIRA_SENDE]
		_sayfalar = [1, 2, 4, 3, 0, 0]
	elif ad_ == "KISKAC":
		_adimlar = [Asama.TANITIM, Asama.GOSTERIM, Asama.CIFT, Asama.SIRA_SENDE]
		_sayfalar = [0, 0, 0, 0]
	else:
		_adimlar = [Asama.TANITIM, Asama.GOSTERIM, Asama.SIRA_SENDE]
		_sayfalar = [0, 0, 0]
	if not sira_sende:
		_adimlar.pop_back()
		_sayfalar.pop_back()
	_adim = 0
	_adim_uygula()
	return true


func ilerle(gercek_delta: float, gosterim_bitti: bool) -> String:
	match asama:
		Asama.TANITIM:
			_sure += gercek_delta
		Asama.DENEME, Asama.PRATIK, Asama.CIFT:
			_sure += gercek_delta
			if _zorunlu_bitti():
				_deneme_bekle += gercek_delta
				var bekle: float = CIFT_BITIS if asama == Asama.CIFT else DENEME_BITIS
				if _deneme_bekle >= bekle - 1e-6:
					_sonraki_adim()
		Asama.GOSTERIM:
			_sure += gercek_delta
			if gosterim_bitti or _sure >= AZAMI_GOSTERIM - 1e-6:
				_sonraki_adim()
		Asama.SIRA_SENDE:
			_sure += gercek_delta
			if _sure >= SIRA_SENDE_SURESI - 1e-6:
				var biten := ad
				iptal()
				_biten = biten
				return biten
	return ""


# Kendiliğinden biten son öğreticinin adını bir kez döner (ilerle ya da Geç ile bitmiş olabilir).
func biten_al() -> String:
	var biten := _biten
	_biten = ""
	return biten


# "Geç" tuşu ya da Enter: kartları (asgari süre dolduysa) ve gösterimi atlar. Zorunlu adımlar atlanmaz.
func gec() -> bool:
	match asama:
		Asama.TANITIM:
			if _sure < ASGARI_KART - 1e-6:
				return false
			_sonraki_adim()
			return true
		Asama.GOSTERIM:
			_sonraki_adim()
			return true
	return false


# "Geç" tuşu basılabilir mi (asgari kart süresi doldu mu)?
func gec_etkin() -> bool:
	match asama:
		Asama.TANITIM:
			return _sure >= ASGARI_KART - 1e-6
		Asama.GOSTERIM:
			return true
	return false


# DENEME'de oyuncunun kaydırdığı yön: istenen yönse sayılır (DOGRU), değilse YANLIS. Dördü dolunca
# adım kendiliğinden ilerler.
func deneme_yon(yon: int) -> int:
	if asama != Asama.DENEME or not (yon in Yon.HEPSI) or _deneme_yapilan.size() >= DENEME_YON_SAYISI:
		return Deneme.YOK_SAYILDI
	if yon != istenen_yon():
		return Deneme.YANLIS
	_deneme_yapilan.append(yon)
	return Deneme.DOGRU


# DENEME'de sıradaki istenen yön (bittiyse Yon.YOK).
func istenen_yon() -> int:
	if asama != Asama.DENEME or _deneme_yapilan.size() >= _istenen.size():
		return Yon.YOK
	return _istenen[_deneme_yapilan.size()]


# PRATIK: ok oyuncunun kalkanına çarptı.
func pratik_tamam() -> void:
	if asama == Asama.PRATIK:
		_zorunlu_tamam = true


func pratik_kacti() -> void:
	if asama == Asama.PRATIK and not _zorunlu_tamam:
		kacan += 1


# CIFT: oyuncu çift dokunuşla aynayı açtı.
func cift_tamam() -> void:
	if asama == Asama.CIFT:
		_zorunlu_tamam = true


# Zorunlu (Geç ile atlanamayan) adımda mı?
func zorunlu_adim() -> bool:
	return asama in [Asama.DENEME, Asama.PRATIK, Asama.CIFT]


func zorunlu_tamam() -> bool:
	return _zorunlu_bitti()


func _zorunlu_bitti() -> bool:
	match asama:
		Asama.DENEME:
			return _deneme_yapilan.size() >= DENEME_YON_SAYISI
		Asama.PRATIK, Asama.CIFT:
			return _zorunlu_tamam
	return false


func deneme_yapilan() -> Array:
	return _deneme_yapilan.duplicate()


func deneme_sayisi() -> int:
	return _deneme_yapilan.size()


# O anki adımın 1 tabanlı sırası; SIRA_SENDE ve YOK sayılmaz (0 döner).
func adim_no() -> int:
	if asama == Asama.YOK or asama == Asama.SIRA_SENDE:
		return 0
	var no := 0
	for i in range(mini(_adim + 1, _adimlar.size())):
		if _adimlar[i] != Asama.SIRA_SENDE:
			no += 1
	return no


# SIRA_SENDE dışındaki toplam adım sayısı (TEMEL: 5, KISKAC: 3, diğerleri: 2).
func adim_sayisi() -> int:
	var toplam := 0
	for a: int in _adimlar:
		if a != Asama.SIRA_SENDE:
			toplam += 1
	return toplam


func hiz_carpani() -> float:
	return 0.0 if aktif() else 1.0


func girdi_acik() -> bool:
	return asama in [Asama.YOK, Asama.DENEME, Asama.PRATIK, Asama.CIFT, Asama.SIRA_SENDE]


func aktif() -> bool:
	return asama != Asama.YOK


func iptal() -> void:
	asama = Asama.YOK
	ad = ""
	sayfa = 0
	_sure = 0.0
	_adimlar.clear()
	_sayfalar.clear()
	_adim = 0
	_deneme_yapilan.clear()
	_deneme_bekle = 0.0
	_istenen.clear()
	_zorunlu_tamam = false
	kacan = 0
	_biten = ""


func _adim_uygula() -> void:
	asama = _adimlar[_adim]
	sayfa = _sayfalar[_adim]
	_sure = 0.0
	_deneme_bekle = 0.0
	_zorunlu_tamam = false
	if asama == Asama.DENEME:
		_deneme_yapilan.clear()
		_istenen.assign(Yon.HEPSI.duplicate())
		_rng.randomize()
		for i in range(_istenen.size() - 1, 0, -1):  # Karıştır (Fisher–Yates).
			var j := _rng.randi_range(0, i)
			var g := _istenen[i]
			_istenen[i] = _istenen[j]
			_istenen[j] = g


func _sonraki_adim() -> void:
	_adim += 1
	if _adim >= _adimlar.size():
		var biten := ad
		iptal()
		_biten = biten
		return
	_adim_uygula()

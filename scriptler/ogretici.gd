class_name Ogretici
extends RefCounted

# Öğretici adım makinesi (PLAN.md §25–26, tasarım §7): kart(lar) → hayalet gösterim → "Sıra sende!"
# → oyun. Kartlar süreyle kapanmaz; "Geç" tuşu ilerletir. TEMEL öğreticisi üç sayfadır: kart,
# kaydırma denemesi (girdi açık), kart; ardından gösterim gelir. Öğretici boyunca gerçek oyun durur
# (hız çarpanı 0); girdi yalnızca DENEME ve "Sıra sende!"de açıktır.

const ASGARI_KART := 0.6        # Kart/deneme açıldıktan sonra "Geç"in etkin olduğu an (sn).
const DENEME_BITIS := 0.4       # Dört yön tamamlanınca bir sonraki adıma kadar (sn).
const SIRA_SENDE_SURESI := 0.9
const AZAMI_GOSTERIM := 14.0    # Güvenlik sınırı: gösterim bu süreden uzun sürmez (gerçek sn).
const DENEME_YON_SAYISI := 4

enum Asama { YOK, TANITIM, DENEME, GOSTERIM, SIRA_SENDE }

var asama: int = Asama.YOK
var ad := ""
var sayfa: int = 0              # TEMEL'de 1..3 (kart metni), diğerlerinde 0.

var _sure := 0.0
var _adimlar: Array[int] = []
var _sayfalar: Array[int] = []
var _adim := 0
var _deneme_yapilan: Array[int] = []
var _deneme_bekle := 0.0
var _biten := ""               # Kendiliğinden (iptal edilmeden) biten son öğretici; biten_al() bir kez okur.


# sira_sende false ise (ardından başka öğretici gelecekse) "Sıra sende!" adımı atlanır; öğretici
# gösterim bitince biter.
func basla(ad_: String, sira_sende: bool = true) -> bool:
	if asama != Asama.YOK:
		return false
	ad = ad_
	if ad_ == "TEMEL":
		_adimlar = [Asama.TANITIM, Asama.DENEME, Asama.TANITIM, Asama.GOSTERIM, Asama.SIRA_SENDE]
		_sayfalar = [1, 2, 3, 0, 0]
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
		Asama.DENEME:
			_sure += gercek_delta
			if _deneme_yapilan.size() >= DENEME_YON_SAYISI:
				_deneme_bekle += gercek_delta
				if _deneme_bekle >= DENEME_BITIS - 1e-6:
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


# "Geç" tuşu ya da Enter: kartları ve denemeyi (asgari süre dolduysa), gösterimi atlar.
func gec() -> bool:
	match asama:
		Asama.TANITIM, Asama.DENEME:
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
		Asama.TANITIM, Asama.DENEME:
			return _sure >= ASGARI_KART - 1e-6
		Asama.GOSTERIM:
			return true
	return false


# DENEME'de oyuncunun kaydırdığı yönleri biriktirir; dördü dolunca adım kendiliğinden ilerler.
func deneme_yon(yon: int) -> void:
	if asama != Asama.DENEME or not (yon in Yon.HEPSI) or _deneme_yapilan.has(yon):
		return
	_deneme_yapilan.append(yon)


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


# SIRA_SENDE dışındaki toplam adım sayısı (TEMEL: 4, diğerleri: 2).
func adim_sayisi() -> int:
	var toplam := 0
	for a: int in _adimlar:
		if a != Asama.SIRA_SENDE:
			toplam += 1
	return toplam


func hiz_carpani() -> float:
	return 0.0 if aktif() else 1.0


func girdi_acik() -> bool:
	return asama == Asama.YOK or asama == Asama.DENEME or asama == Asama.SIRA_SENDE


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
	_biten = ""


func _adim_uygula() -> void:
	asama = _adimlar[_adim]
	sayfa = _sayfalar[_adim]
	_sure = 0.0
	_deneme_bekle = 0.0
	if asama == Asama.DENEME:
		_deneme_yapilan.clear()


func _sonraki_adim() -> void:
	_adim += 1
	if _adim >= _adimlar.size():
		var biten := ad
		iptal()
		_biten = biten
		return
	_adim_uygula()

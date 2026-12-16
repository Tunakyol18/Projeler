class_name LevelAkisi
extends RefCounted

# Ezber tabanlı levellerin deterministik akış motoru (BolumAkisi'nin kardeşi).
# Kendi tohumlu RNG'siyle içeride SaldiriAkisi kullanır; oyunun genel RNG'sine dokunmaz.
# OkUretici'ye aynı arayüzü sunar: ilerle(delta, _t) -> Array, hiz_saniyesi(), asiri(),
# ayna_bagla(ayna), tamamlandi.

const SABIT_ADIM: float = 1.0 / 60.0  # Farklı kare hızlarında birebir aynı olay sırası için sabit zaman adımı.
const ADIM_TOLERANSI: float = 0.000000001
const UZUN_SERBEST: float = 99999.0   # SaldiriAkisi'nın havuzdan rastgele saldırı seçmesini engeller.

var level_no: int = 0
var tamamlandi: bool = false

var _veri: Dictionary = {}
var _akis: SaldiriAkisi
var _adim_indis: int = 0
var _adim_kalan: float = 0.0
var _serbest_modda: bool = false
var _guvenlik_agi: bool = false
var _basladi: bool = false
var _biriken: float = 0.0


func _init(level_no_: int) -> void:
	level_no = level_no_
	_veri = LevelTablolari.level(level_no)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_veri["tohum"])
	_akis = SaldiriAkisi.new(rng, UZUN_SERBEST)
	_akis.mavi_ok_acik = false
	_akis.serbest_sabit = UZUN_SERBEST


func hiz_saniyesi() -> float:
	return float(_veri["hiz"])


func asiri() -> float:
	return float(_veri.get("asiri", 0.0))


func hedef() -> int:
	return int(_veri["hedef"])


func ayna_bagla(ayna: CifteKalkan) -> void:
	_akis.ayna_bagla(ayna)


func guvenlik_aginda_mi() -> bool:
	return _guvenlik_agi


func aktif_ad() -> String:
	return _akis.aktif_ad if _akis != null else ""


func ilerle(delta: float, _t: float) -> Array:
	var olaylar: Array = []
	if tamamlandi:
		return olaylar
	if not _basladi:
		_basladi = true
		_siradaki_adimi_kur(olaylar)
	_biriken += delta
	while _biriken + ADIM_TOLERANSI >= SABIT_ADIM:
		_biriken = maxf(_biriken - SABIT_ADIM, 0.0)
		_adim_ilerle(SABIT_ADIM, olaylar)
	return olaylar


func _adim_ilerle(adim_dt: float, olaylar: Array) -> void:
	_ic_ekle(_akis.ilerle(adim_dt, hiz_saniyesi()), olaylar)
	if _guvenlik_agi:
		return
	if _serbest_modda:
		_adim_kalan -= adim_dt
		if _adim_kalan <= 0.0:
			_adim_indis += 1
			_siradaki_adimi_kur(olaylar)
	elif _akis.asama == SaldiriAkisi.Asama.SERBEST:
		_adim_indis += 1
		_siradaki_adimi_kur(olaylar)


func _siradaki_adimi_kur(olaylar: Array) -> void:
	var akis_listesi: Array = _veri.get("akis", [])
	if _adim_indis >= akis_listesi.size():
		_guvenlik_agi = true
		_serbest_modda = true
		_akis.serbest_baslat(UZUN_SERBEST)
		return
	var adim: Dictionary = akis_listesi[_adim_indis]
	if adim.has("serbest"):
		_serbest_modda = true
		_adim_kalan = float(adim["serbest"])
		_akis.serbest_baslat(UZUN_SERBEST)
	else:
		_serbest_modda = false
		var tanim: Dictionary = Saldirilar.bul(String(adim["saldiri"]))
		var adim_t: float = float(adim.get("t", hiz_saniyesi()))
		_ic_ekle(_akis.saldiri_kur(tanim, adim_t), olaylar)


func _ic_ekle(kaynak: Array, hedef_dizi: Array) -> void:
	for olay: Dictionary in kaynak:
		if String(olay.get("tur", "")) == "kart":
			var tanim: Dictionary = Saldirilar.bul(_akis.aktif_ad)
			if bool(tanim.get("ayna_sart", false)):
				hedef_dizi.append({"tur": "hak"})
		hedef_dizi.append(olay)

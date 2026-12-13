class_name RushEAkisi
extends RefCounted

# Rush E akışı (docs/superpowers/plans/2026-12-13-rush-e-modu.md): OkUretici'nin bölüm akışıyla
# aynı arayüzü sunar (ilerle(delta, t) -> olaylar). Zaman, şarkının *duyulan* saniyesinden
# (saat Callable'ı) gelir; kare gecikmesi okları kaydırmaz, geç kalan karede olaylar sırayla toplu döner.
#   uyari → { "tur", "yon", "sure": 1.0, "nota" }  (nota zamanı − UYARI − uçuş gelince)
#   kart  → { "tur", "ad" }                         (bölüm sınırında; RUSH_E_TEK/CIFT/FINAL)
#   zafer → { "tur" }                               (şarkı bitince, bir kez)

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI

var aktif_ad := ""
var mavi_ok_acik := false
var bitti := false

var _oklar: Array = []
var _bolumler: Array = []
var _sure := 0.0
var _saat: Callable
var _varis_getir: Callable
var _ok_sira := 0
var _bolum_sira := 0


func _init(harita: Dictionary, saat: Callable, varis_getir: Callable) -> void:
	_oklar = harita["oklar"]
	_bolumler = harita["bolumler"]
	_sure = float(harita["sure"])
	_saat = saat
	_varis_getir = varis_getir


func baslangic_sn() -> float:
	return RushE.ON_BOSLUK


func ilerle(_delta: float, _t: float) -> Array:
	var olaylar: Array = []
	if bitti:
		return olaylar
	var saat: float = _saat.call()
	while _bolum_sira < _bolumler.size() and (_bolum_sira == 0 or saat >= float(_bolumler[_bolum_sira]["den"])):
		aktif_ad = RushE.BOLUM_ADLARI[_bolum_sira]
		olaylar.append({ "tur": "kart", "ad": aktif_ad })
		_bolum_sira += 1
	var esik := saat + UYARI_SURESI + float(_varis_getir.call())
	while _ok_sira < _oklar.size() and float(_oklar[_ok_sira]["zaman"]) <= esik:
		var ok: Dictionary = _oklar[_ok_sira]
		olaylar.append({ "tur": "uyari", "yon": int(ok["yon"]), "sure": 1.0, "nota": int(ok["nota"]),
				"dilim": float(ok.get("dilim", 0.0)) })
		_ok_sira += 1
	if saat >= _sure and _ok_sira >= _oklar.size():
		bitti = true
		olaylar.append({ "tur": "zafer" })
	return olaylar


# --- OyunBolum yollarının beklediği BolumAkisi arayüzü ---
func hiz_saniyesi() -> float:
	return maxf(float(_saat.call()), 0.0)


func asiri() -> float:
	return 0.0


func seviye_ilerleme() -> float:
	return clampf(maxf(float(_saat.call()), 0.0) / maxf(_sure, 0.001), 0.0, 1.0)


func seviye_sayisi() -> int:
	return 1


func boss_var() -> bool:
	return false


func ayna_bagla(_ayna) -> void:
	pass

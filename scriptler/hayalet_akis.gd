class_name HayaletAkis
extends RefCounted

# Hayalet gösterimin ok akışı (PLAN.md §25): saldırının gerçek tanımını kendi SaldiriAkisi'nda
# oynatır, yalnızca o saldırının olaylarını üretir; üretim bitince serbest ok hiç vermez.

const ON_SURE := 0.3  # Kıskaç dışındaki saldırılarda ilk uyarıya kadar kısa ön bekleme (sn).

var _akis: SaldiriAkisi
var _uretim_bitti := false
var _atla := 0.0


func _init(rng: RandomNumberGenerator, tanim: Dictionary, t: float, ayna: CifteKalkan = null) -> void:
	_akis = SaldiriAkisi.new(rng)
	if ayna != null:
		_akis.ayna_bagla(ayna)
	_akis.saldiri_kur(tanim, t)  # Dönen "kart" olayı hayalette kullanılmaz.
	if not tanim.get("isirik", false):
		_atla = maxf(SaldiriAkisi.KART_SURESI + float(tanim.get("kart_sonrasi", 0.0)) - ON_SURE, 0.0)


func ilerle(delta: float, t: float) -> Array:
	if _uretim_bitti:
		_akis.bekle(delta)
		return []
	var adim := delta + _atla
	_atla = 0.0
	var olaylar := _akis.ilerle(adim, t).filter(func(o): return o["tur"] != "kart")
	if _akis.asama == SaldiriAkisi.Asama.SERBEST:
		_uretim_bitti = true
	return olaylar


func uretim_bitti() -> bool:
	return _uretim_bitti


func bitti() -> bool:
	return _uretim_bitti and _akis.saldiri_kalan_varis() <= 0.0

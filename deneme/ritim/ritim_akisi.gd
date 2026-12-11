class_name RitimAkisi
extends RefCounted

# OkUretici'nin beklediği akış arayüzünün ritim sürümü: okları haritadaki vuruş zamanlarına
# göre yayar. Zaman, şarkının *duyulan* ses saatinden gelir (Callable), bu yüzden kare gecikmesi
# varışı kaydırmaz: geç kalan karede "sure" küçültülür.
# Oyunun akışta aradığı alanlar için boş karşılıklar da burada.

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI  # Uyarı parıltısından okun doğuşuna (sn).
const EN_KISA_SURE := 0.05                       # "sure" bunun altına inmez (ok yine görünür).

var aktif_ad := ""       # Oyun kart adı okur (ritimde kart yok).
var mavi_ok_acik := false  # Mavi ok ritimde yok.

var _harita: Array[Dictionary]
var _saat: Callable
var _varis_getir: Callable
var _sira := 0


func _init(harita: Array[Dictionary], saat: Callable, varis_getir: Callable) -> void:
	_harita = harita
	_saat = saat
	_varis_getir = varis_getir


func ayna_bagla(_ayna) -> void:
	pass


func bitti() -> bool:
	return _sira >= _harita.size()


# Sıradaki ok, uyarı süresi + varış süresi kadar kaldıysa olayı yayar. Bir karede birden çok olay olabilir.
func ilerle(_delta: float, _t: float) -> Array:
	var olaylar := []
	while _sira < _harita.size():
		var varis: float = maxf(float(_varis_getir.call()), 0.001)
		var zaman: float = _harita[_sira]["zaman"]
		var simdi: float = _saat.call()
		if zaman - simdi > UYARI_SURESI + varis:
			break
		var sure: float = maxf((zaman - simdi - UYARI_SURESI) / varis, EN_KISA_SURE)
		olaylar.append({"tur": "uyari", "yon": int(_harita[_sira]["yon"]), "sure": sure})
		_sira += 1
	return olaylar

class_name RitimAkisi
extends RefCounted

# OkUretici'nin beklediği akış arayüzünün ritim sürümü: koreografi olaylarını şarkının
# *duyulan* ses saatine göre yayar. Zaman Callable'dan gelir, bu yüzden kare gecikmesi
# varışı kaydırmaz: geç kalan karede "sure" küçültülür.
#
# Olaylar (RitimKoreografi.olustur) zamana göre sıralıdır:
#   ok        → zaman - saat ≤ UYARI_SURESI + varis olunca "uyari"
#   duyuru    → zaman ≤ saat olunca "duyuru" (ışık; ok doğurmaz)
#   ayna_hakki→ zaman ≤ saat olunca ayna_hakki_geldi sinyali
#   bolum     → zaman ≤ saat olunca bolum_basladi(no, saldiri) sinyali
# Oyunun akışta aradığı alanlar için boş karşılıklar da burada.

signal ayna_hakki_geldi
signal bolum_basladi(no: int, saldiri: String)

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI  # Uyarı parıltısından okun doğuşuna (sn).
const EN_KISA_SURE := 0.05                       # "sure" bunun altına inmez (ok yine görünür).

var aktif_ad := ""       # Oyun kart adı okur (ritimde kart yok).
var mavi_ok_acik := false  # Mavi ok ritimde yok.

var _olaylar: Array[Dictionary]
var _saat: Callable
var _varis_getir: Callable
var _sira := 0


func _init(olaylar: Array[Dictionary], saat: Callable, varis_getir: Callable) -> void:
	_olaylar = olaylar
	_saat = saat
	_varis_getir = varis_getir


func ayna_bagla(_ayna) -> void:
	pass


func bitti() -> bool:
	return _sira >= _olaylar.size()


# Bir karede birden çok olay olabilir; sıradaki olay daha gelmediyse durur.
func ilerle(_delta: float, _t: float) -> Array:
	var gelen := []
	while _sira < _olaylar.size():
		var olay: Dictionary = _olaylar[_sira]
		var simdi: float = _saat.call()
		var zaman := float(olay.get("zaman", 0.0))
		match str(olay.get("tur", "ok")):
			"duyuru":
				if zaman > simdi:
					break
				gelen.append({
					"tur": "duyuru",
					"yon": int(olay.get("yon", 0)),
					"a": bool(olay.get("a", false)),
				})
				_sira += 1
			"ayna_hakki":
				if zaman > simdi:
					break
				ayna_hakki_geldi.emit()
				_sira += 1
			"bolum":
				if zaman > simdi:
					break
				bolum_basladi.emit(int(olay.get("bolum", 0)), str(olay.get("saldiri", "")))
				_sira += 1
			_:
				var varis := maxf(float(_varis_getir.call()), 0.001)
				var ucus := float(olay.get("varis", varis))
				if zaman - simdi > UYARI_SURESI + ucus:
					break
				var sure := maxf((zaman - simdi - UYARI_SURESI) / varis, EN_KISA_SURE)
				gelen.append({
					"tur": "uyari",
					"yon": int(olay.get("yon", 0)),
					"sure": sure,
					"yol": int(olay.get("yol", OkYolu.DUZ)),
					"sapma": float(olay.get("sapma", 0.0)),
					"isirik": bool(olay.get("isirik", false)),
					"cift": int(olay.get("cift", -1)),
					"yalanci": bool(olay.get("yalanci", false)),
					"aldatmaca": bool(olay.get("aldatmaca", false)),
					"pingpong_ses": str(olay.get("pingpong_ses", "")),
				})
				_sira += 1
	return gelen

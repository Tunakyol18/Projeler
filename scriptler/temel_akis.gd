class_name TemelAkis
extends RefCounted

# Temel öğreticinin hayalet gösterimi (tasarım §5.2): dört yavaş tek ok, her biri başka yönden,
# aralarında boşluk. Oyun durduğu için zorluk saniyesi değişmez; süreler ilk saniyeye göre verilir.

const OK_SAYISI := 4
const ILK_OK := 0.5        # İlk okun uyarı anı (sn).
const ARALIK := 2.6        # Oklar arası boşluk (sn); okun uçuşundan uzun ki desen okunsun.
const VARIS_SURESI := 2.2  # Okun kalbe varış süresi (sn); ilk saniyenin 1,6'sından yavaş.

var _yonler: Array = Yon.HEPSI.duplicate()
var _saat := 0.0
var _verilen := 0


func ilerle(delta: float, _t: float) -> Array:
	_saat += delta
	var olaylar: Array = []
	while _verilen < OK_SAYISI and _saat >= ILK_OK + ARALIK * _verilen - 1e-6:
		olaylar.append({
			"tur": "uyari", "yon": _yonler[_verilen],
			"sure": VARIS_SURESI / Zorluk.varis_suresi(0.0),
			"yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false, "aldatmaca": false,
		})
		_verilen += 1
	return olaylar


func bitti() -> bool:
	return _verilen >= OK_SAYISI

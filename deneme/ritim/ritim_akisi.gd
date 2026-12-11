class_name RitimAkisi
extends RefCounted

# OkUretici'nin beklediği akış arayüzünün ritim sürümü: koreografi olaylarını şarkının
# *duyulan* ses saatine göre yayar. Zaman Callable'dan gelir, bu yüzden kare gecikmesi
# varışı kaydırmaz: geç kalan karede "sure" küçültülür.
#
# `varis_getir` okun KALBE varış süresini verir (Ok.varis_suresi × Arena.KALP_YOL_ORANI);
# böylece "zaman" alanı müzikal vurguya (kalbe varışa) denk gelir.
#
# Olaylar (RitimKoreografi.olustur) zamana göre sıralıdır; akış yine de kendi kuyruğunu
# "uyarı anı"na göre kurar: bir okun uyarısı, kendisinden sonraki bir bölüm/ayna/duyuru
# olayı yüzünden gecikmemeli (ok uçuşu kısalmamalı).
#   ok        → zaman - saat ≤ UYARI_SURESI + varis olunca "uyari"
#   duyuru    → zaman ≤ saat olunca "duyuru" (ışık; ok doğurmaz)
#   ayna_hakki→ zaman ≤ saat olunca ayna_hakki_geldi sinyali
#   bolum     → zaman ≤ saat olunca bolum_basladi(no, saldiri) sinyali

signal ayna_hakki_geldi
signal bolum_basladi(no: int, saldiri: String)

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI  # Uyarı parıltısından okun doğuşuna (sn).
const EN_KISA_SURE := 0.05                       # "sure" bunun altına inmez (ok yine görünür).

var aktif_ad := ""       # Oyun kart adı okur (ritimde kart yok).
var mavi_ok_acik := false  # Mavi ok ritimde yok.
var oksuz := false  # true: "ok" olayları ok doğurmadan atlanır (yay modu; bölüm/ışık olayları sürer).

var _kuyruk: Array[Dictionary] = []
var _saat: Callable
var _varis_getir: Callable
var _sira := 0


func _init(olaylar: Array[Dictionary], saat: Callable, varis_getir: Callable) -> void:
	_saat = saat
	_varis_getir = varis_getir
	for olay in olaylar:
		var kopya: Dictionary = olay.duplicate()
		var zaman := float(olay.get("zaman", 0.0))
		if str(olay.get("tur", "ok")) == "ok":
			var ucus := float(olay.get("varis", maxf(float(_varis_getir.call()), 0.001)))
			kopya["_uyari_ani"] = zaman - ucus - UYARI_SURESI
		else:
			kopya["_uyari_ani"] = zaman
		_kuyruk.append(kopya)
	_kuyruk.sort_custom(_kuyruk_sirala)


func ayna_bagla(_ayna) -> void:
	pass


func bitti() -> bool:
	return _sira >= _kuyruk.size()


# Bir karede birden çok olay olabilir; sıradaki olay daha gelmediyse durur.
func ilerle(_delta: float, _t: float) -> Array:
	var gelen := []
	while _sira < _kuyruk.size():
		var olay: Dictionary = _kuyruk[_sira]
		var simdi: float = _saat.call()
		var tur := str(olay.get("tur", "ok"))
		if float(olay["_uyari_ani"]) - simdi > 0.000001:
			break
		if tur == "ok" and oksuz:
			_sira += 1
			continue
		if tur == "ok":
			var varis := maxf(float(_varis_getir.call()), 0.001)
			var sure := maxf((float(olay.get("zaman", 0.0)) - simdi - UYARI_SURESI) / varis, EN_KISA_SURE)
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
			continue
		if float(olay["_uyari_ani"]) > simdi:
			break
		match tur:
			"duyuru":
				gelen.append({
					"tur": "duyuru",
					"yon": int(olay.get("yon", 0)),
					"a": bool(olay.get("a", false)),
				})
			"ayna_hakki":
				ayna_hakki_geldi.emit()
			"bolum":
				bolum_basladi.emit(int(olay.get("bolum", 0)), str(olay.get("saldiri", "")))
		_sira += 1
	return gelen


static func _kuyruk_sirala(a: Dictionary, b: Dictionary) -> bool:
	var da := float(a.get("_uyari_ani", 0.0))
	var db := float(b.get("_uyari_ani", 0.0))
	if absf(da - db) > 1e-9:
		return da < db
	var ta := _tur_sirasi(str(a.get("tur", "ok")))
	var tb := _tur_sirasi(str(b.get("tur", "ok")))
	if ta != tb:
		return ta < tb
	return float(a.get("zaman", 0.0)) < float(b.get("zaman", 0.0))


static func _tur_sirasi(tur: String) -> int:
	match tur:
		"bolum":
			return 0
		"ayna_hakki":
			return 1
		"duyuru":
			return 2
	return 3

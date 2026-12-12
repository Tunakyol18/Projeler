class_name Odul
extends RefCounted

# Ödül döngüsü sayıları ve saf hesaplar (PLAN.md §44). Oyun ayarı sayıları yalnızca burada.

const CUBUK_ILK := 20          # İlk çubuğun boyu (blok).
const CUBUK_ARTIS := 5         # Her doluşta çubuk bu kadar uzar...
const CUBUK_TAVAN := 100       # ...ve bu boyda sabitlenir.
const REKOR_IKRAMIYESI := 10   # Yeni rekorlu koşuya ek blok (koşu başına bir kez).
const GUNUN_ILKI_CARPANI := 2  # Günün ilk (blok > 0) koşusu.
const AZ_KALDI_ORANI := 0.25   # Kalan / hedef bu oranın altındaysa "az kaldı" parlaması.


# Toplam `sayi` kez dolmuş çubuğun şimdiki hedefi.
static func hedef(sayi: int) -> int:
	return mini(CUBUK_ILK + CUBUK_ARTIS * maxi(sayi, 0), CUBUK_TAVAN)


# Saf hesap: (dolum, sayi) durumuna `eklenen` blok eklenince yeni durum. "adimlar" bitiş animasyonu içindir:
# her öğe {"bas": int, "son": int, "hedef": int, "doldu": bool}; eklenen 0 ise boş dizi.
static func hesapla(dolum: int, sayi: int, eklenen: int) -> Dictionary:
	var s := maxi(sayi, 0)
	var d := clampi(dolum, 0, hedef(s) - 1)
	var kalan := maxi(eklenen, 0)
	var kazanilan := 0
	var adimlar: Array[Dictionary] = []
	while kalan > 0:
		var h := hedef(s)
		var bosluk := h - d
		if kalan >= bosluk:
			adimlar.append({"bas": d, "son": h, "hedef": h, "doldu": true})
			kalan -= bosluk
			d = 0
			s += 1
			kazanilan += 1
		else:
			adimlar.append({"bas": d, "son": d + kalan, "hedef": h, "doldu": false})
			d += kalan
			kalan = 0
	return {"dolum": d, "sayi": s, "hedef": hedef(s), "kazanilan": kazanilan, "adimlar": adimlar}

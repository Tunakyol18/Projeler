class_name Saldiri

# Saldırı tanımlarını somut ok yönlerine açar, oklar arasındaki bekleme süresini adillik
# sınırıyla hesaplar ve havuzdan saldırı seçer. Düğümden bağımsızdır (testli).

const ASGARI_FARKLI_YON := 0.25
const ASGARI_AYNI_YON := 0.12


# Göreli yönleri A tarafı ve dönüş yönüne göre gerçek yönlere çevirir.
# Yon değerleri saat yönünde sıralı olduğundan (üst, sağ, alt, sol) "bir sonraki" = +1.
static func ac(tanim: Dictionary, a_tarafi: int, saat_yonu: bool, rng: RandomNumberGenerator) -> Array:
	var sonuc := []
	for adim in tanim["adimlar"]:
		var goreli: int = adim[0]
		var yon: int
		if goreli == Saldirilar.RASTGELE:
			yon = rng.randi_range(0, 3)
		else:
			var kayma := goreli if saat_yonu else (4 - goreli) % 4
			yon = (a_tarafi + kayma) % 4
		sonuc.append({ "yon": yon, "carpan": float(adim[1]) })
	return sonuc


static func bekleme(carpan: float, aralik: float, onceki_yon: int, yeni_yon: int) -> float:
	var sinir := ASGARI_AYNI_YON if onceki_yon == yeni_yon else ASGARI_FARKLI_YON
	return maxf(carpan * aralik, sinir)


static func havuz(t: float) -> Array:
	return Saldirilar.LISTE.filter(func(tanim): return tanim["giris"] <= t)


# Havuzdan rastgele bir saldırı; birden fazla aday varsa bir öncekiyle aynısını seçmez.
static func sec(t: float, onceki_ad: String, rng: RandomNumberGenerator) -> Dictionary:
	var adaylar := havuz(t)
	if adaylar.size() > 1:
		adaylar = adaylar.filter(func(tanim): return tanim["ad"] != onceki_ad)
	return adaylar[rng.randi_range(0, adaylar.size() - 1)]

class_name Ilerleme
extends RefCounted

# Skora bağlı ilerleme (tasarım 2026-12-18 §6.1). Ana oyunda zorluk saniyesi geçen süre değil,
# skordan hesaplanan "eşdeğer saniye"dir; bütün saniye tabloları (kademe, hız, saldırı ağırlıkları,
# mavi ok, ızgara) aynen kalır. Bölüm ve Level kendi sabit hız saniyesini kullanmaya devam eder.

# Kalibrasyon noktaları [skor, saniye]: bugünkü SaldiriAkisi 20 tohumla 500 sn simüle edildi,
# kusursuz oyuncunun o saniyeye kadarki blok sayısı ölçüldü (2026-12-18).
const ESDEGER: Array = [[0, 0.0], [30, 25.0], [50, 40.0], [66, 50.0], [105, 75.0], [146, 100.0],
	[195, 125.0], [278, 160.0], [377, 200.0], [612, 300.0], [1083, 500.0]]


# Noktalar arasında doğrusal ara değer; son noktadan sonra son iki noktanın eğimiyle sürer; 0'ın altı 0.
static func esdeger_saniye(zorluk_skoru: int) -> float:
	if zorluk_skoru <= 0:
		return 0.0
	for i in range(1, ESDEGER.size()):
		var bas: Array = ESDEGER[i - 1]
		var son: Array = ESDEGER[i]
		if zorluk_skoru <= int(son[0]):
			if zorluk_skoru == int(son[0]):
				return float(son[1])  # Noktada tam değer (kademe sınırları buna dayanır).
			var oran := float(zorluk_skoru - int(bas[0])) / float(int(son[0]) - int(bas[0]))
			return lerpf(float(bas[1]), float(son[1]), oran)
	var sondan_onceki: Array = ESDEGER[ESDEGER.size() - 2]
	var sonuncu: Array = ESDEGER[ESDEGER.size() - 1]
	var egim := (float(sonuncu[1]) - float(sondan_onceki[1])) / float(int(sonuncu[0]) - int(sondan_onceki[0]))
	return float(sonuncu[1]) + float(zorluk_skoru - int(sonuncu[0])) * egim


# Kademenin başladığı en küçük skor: esdeger_saniye'si HizOku.KADEME_SINIRLARI[kademe-1]'e ulaşan
# ilk skor. Kademe 1 (ve altı) 0'dır.
static func kademe_skoru(kademe: int) -> int:
	if kademe <= 1:
		return 0
	var sinir: float = HizOku.KADEME_SINIRLARI[mini(kademe, HizOku.KADEME_SINIRLARI.size()) - 1]
	var skor := 0
	while esdeger_saniye(skor) < sinir:
		skor += 1
	return skor

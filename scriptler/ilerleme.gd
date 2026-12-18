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


# --- Hızlı başlangıç (kullanıcı, 2026-12-19) ---
# Ana menüde seçilir; rekora göre açılır. Kademe 1 ve 2'nin blok uzunluğunu kısaltır; skor gerçek blok
# sayısı kalır, zorluk (ve yetenek kilitleri) sıkıştırılmış "zorluk skoru"ndan hesaplanır.
# [kademe 1 blok, kademe 2 blok]; Normal = 50 / 96 (kademe 2 skor 50'de, kademe 3 146'da).
const BASLANGIC_UZUNLUK: Array = [[50, 96], [25, 96], [20, 58], [0, 58], [0, 38]]
const BASLANGIC_REKOR: Array = [0, 250, 500, 1000, 2000]   # Açılma şartı (ana oyun rekoru).
const BASLANGIC_ADLARI: Array = ["BASLANGIC_NORMAL", "BASLANGIC_HIZLI_1", "BASLANGIC_HIZLI_2",
	"BASLANGIC_HIZLI_3", "BASLANGIC_HIZLI_4"]


# Gerçek skoru seçilen başlangıç türüne göre zorluk skoruna çevirir (tür 0: aynen).
static func zorluk_skoru(skor: int, tur: int) -> int:
	var k2: int = kademe_skoru(2)
	var k3: int = kademe_skoru(3)
	var u: Array = BASLANGIC_UZUNLUK[clampi(tur, 0, BASLANGIC_UZUNLUK.size() - 1)]
	var l1: int = u[0]
	var l2: int = u[1]
	if skor < l1:
		return skor * k2 / l1
	if skor < l1 + l2:
		return k2 + (skor - l1) * (k3 - k2) / l2
	return k3 + skor - l1 - l2


static func baslangic_acik_mi(tur: int, rekor: int) -> bool:
	return tur >= 0 and tur < BASLANGIC_REKOR.size() and rekor >= int(BASLANGIC_REKOR[tur])


# Sıradaki açık tür; sonuncudan sonra Normal (0).
static func sonraki_baslangic(tur: int, rekor: int) -> int:
	var t: int = tur + 1
	while t < BASLANGIC_REKOR.size():
		if baslangic_acik_mi(t, rekor):
			return t
		t += 1
	return 0


# Kayıtlı seçim kilitliyse (rekor düşük kayıt vb.) en yüksek açık türe iner.
static func gecerli_baslangic(tur: int, rekor: int) -> int:
	var t: int = clampi(tur, 0, BASLANGIC_REKOR.size() - 1)
	while t > 0 and not baslangic_acik_mi(t, rekor):
		t -= 1
	return t

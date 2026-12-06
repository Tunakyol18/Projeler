class_name Carpisma

# Fizik motoru yerine mesafe + yön: çözünürlükten bağımsız ve kesin.
# Ok kalkan ile kalp arasındayken kalkan o yöne dönerse yine blok sayılır (son an kurtarışı).

enum Sonuc { DEVAM, BLOK, VURUS, KARSI_BLOK }


# karsi_acik: çifte kalkan açıksa kalkanın karşı tarafı da bloklar (KARSI_BLOK).
static func kontrol(mesafe: float, ok_yonu: int, kalkan_yonu: int, arena: Arena, karsi_acik := false) -> int:
	if mesafe <= arena.kalkan_yaricapi:
		if ok_yonu == kalkan_yonu:
			return Sonuc.BLOK
		if karsi_acik and ok_yonu == Yon.ters(kalkan_yonu):
			return Sonuc.KARSI_BLOK
	if mesafe <= arena.kalp_yaricapi:
		return Sonuc.VURUS
	return Sonuc.DEVAM

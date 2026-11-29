class_name Carpisma

# Fizik motoru yerine mesafe + yön: çözünürlükten bağımsız ve kesin.
# Ok kalkan ile kalp arasındayken kalkan o yöne dönerse yine blok sayılır (son an kurtarışı).

enum Sonuc { DEVAM, BLOK, VURUS }


static func kontrol(mesafe: float, ok_yonu: int, kalkan_yonu: int, arena: Arena) -> int:
	if mesafe <= arena.kalkan_yaricapi and ok_yonu == kalkan_yonu:
		return Sonuc.BLOK
	if mesafe <= arena.kalp_yaricapi:
		return Sonuc.VURUS
	return Sonuc.DEVAM

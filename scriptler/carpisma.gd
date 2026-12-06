class_name Carpisma

# Fizik motoru yerine mesafe + yön: çözünürlükten bağımsız ve kesin.
# Ok kalkan ile kalp arasındayken kalkan o yöne dönerse yine blok sayılır (son an kurtarışı).
# İstisna: asıl kalkan bir Kıskaç ısırığının yalnızca bir okunu durdurabilir (ok_kontrol).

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


# Oyun döngüsünün kullandığı denetim: kontrol() + Kıskaç kuralı. Kullanıcı (2026-12-06): Kıskaç'ta
# aynayı kullanmazsan ölürsün. Asıl kalkan bir ısırığın yalnızca bir okunu durdurabilir; eşi
# bloklanmış oku ancak ayna durdurur (yoksa birini bloklayıp karşıya dönmek aynasız kurtarırdı).
static func ok_kontrol(ok: Ok, mesafe: float, kalkan_yonu: int, arena: Arena, karsi_acik := false) -> int:
	var sonuc := kontrol(mesafe, ok.yon, kalkan_yonu, arena, karsi_acik)
	if sonuc == Sonuc.BLOK and ok.isirik and ok.esi_bloklandi:
		return Sonuc.VURUS if mesafe <= arena.kalp_yaricapi else Sonuc.DEVAM
	return sonuc

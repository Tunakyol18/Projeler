class_name Carpisma

# Fizik motoru yerine mesafe + yön: çözünürlükten bağımsız ve kesin.
# Ok kalkan ile kalp arasındayken kalkan o yöne dönerse yine blok sayılır (son an kurtarışı).
# İstisna: asıl kalkan bir Kıskaç ısırığının yalnızca bir okunu durdurabilir (ok_kontrol).

enum Sonuc { DEVAM, BLOK, VURUS, KARSI_BLOK }

# Kıl payı (PLAN.md §47, tatmin paketi §6): son an kurtarışı (ok kalkan yarıçapının içindeyken kalkan
# başka yöne bakıyordu) ve ok kalbe yaklaşmışken blok. Ayarlar tablette ince ayar için burada.
const KIL_PAYI_ORANI := 0.75      # Kalp → kalkan aralığında kalbe yakın bu kısım (0 = kalbe değerken).
const KIL_PAYI_DONMA := 0.06      # sn: kıl payında oyunun kısa donması.
const KIL_PAYI_YAVAS := 0.25      # Donma sonrası ağır çekim başlangıç zaman ölçeği.
const KIL_PAYI_YAVAS_SURE := 0.45 # sn (gerçek zaman): ease-out ile 1.0'a dönüş süresi.


static func kil_payi_olcek(gecen: float) -> float:
	var p: float = clampf(gecen / KIL_PAYI_YAVAS_SURE, 0.0, 1.0)
	var e: float = 1.0 - (1.0 - p) * (1.0 - p)
	return lerpf(KIL_PAYI_YAVAS, 1.0, e)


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


static func kil_payi_mi(mesafe: float, arena: Arena) -> bool:
	return mesafe <= arena.kalp_yaricapi + KIL_PAYI_ORANI * (arena.kalkan_yaricapi - arena.kalp_yaricapi)


# Oyun döngüsünün kullandığı denetim: kontrol() + Kıskaç kuralı. Kullanıcı (2026-12-06): Kıskaç'ta
# aynayı kullanmazsan ölürsün. Asıl kalkan bir ısırığın yalnızca bir okunu durdurabilir; eşi
# bloklanmış oku ancak ayna durdurur (yoksa birini bloklayıp karşıya dönmek aynasız kurtarırdı).
static func ok_kontrol(ok: Ok, mesafe: float, kalkan_yonu: int, arena: Arena, karsi_acik := false) -> int:
	if ok.bumerang_carpisma_kapali_mi():
		return Sonuc.DEVAM
	var sonuc := kontrol(mesafe, ok.yon, kalkan_yonu, arena, karsi_acik)
	if sonuc == Sonuc.BLOK and ok.isirik and ok.esi_bloklandi:
		return Sonuc.VURUS if mesafe <= arena.kalp_yaricapi else Sonuc.DEVAM
	return sonuc

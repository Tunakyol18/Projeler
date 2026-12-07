class_name Yerlesim
extends RefCounted

# Menü düzeni (PLAN.md §17.4, §17.9): yatay ekranda sağ sütun, arena kalan alanın merkezinde
# küçültülür; dikey ekranda eski düzen — panel yok, arena tam ortada (butonlar sağ altta).
# Ayarlar ve dikeyde duraklat/bitiş ekranın ortasında açılan bir pencerededir. Oyna/kaydırma
# geçişinde kübik yavaşlayan eğriyle arena büyüyüp merkeze kayar, sütun dışarı kayıp solar.

const SUTUN_ORANI := 0.38
const MENU_OLCEGI := 0.72
const GECIS_SURESI := 0.6
const ARENA_PAYI := 0.9  # Kalan alanın kenarlarına taşmaması için güvenlik payı.
const PENCERE_EN := 1.1   # Pencere eni / kısa kenar.
const PENCERE_BOY := 0.9  # Pencere boyu / kısa kenar.
const PENCERE_SINIR := 0.92  # Pencere ekranın bu oranından büyük olmaz.
const KUCUK_PENCERE_EN := 0.8   # Dikeyde duraklat/bitiş penceresi.
const KUCUK_PENCERE_BOY := 0.95


static func menu(ekran: Vector2) -> Dictionary:
	var yatay := ekran.x >= ekran.y
	if not yatay:
		return {
			"sutun": Rect2(),
			"arena_merkez": ekran / 2.0,
			"arena_olcek": MENU_OLCEGI,
			"yatay": false,
		}
	var kisa := minf(ekran.x, ekran.y)
	var en := ekran.x * SUTUN_ORANI
	var sutun := Rect2(ekran.x - en, 0.0, en, ekran.y)
	var kalan := Rect2(0.0, 0.0, ekran.x - en, ekran.y)
	var sigan := (minf(kalan.size.x, kalan.size.y) / maxf(kisa, 1.0)) * ARENA_PAYI
	return {
		"sutun": sutun,
		"arena_merkez": kalan.get_center(),
		"arena_olcek": minf(MENU_OLCEGI, sigan),
		"yatay": true,
	}


# Ekranın ortasında, kısa kenara göre boyutlanan pencere (oranlar kısa kenarın katı).
static func pencere(ekran: Vector2, en_orani := PENCERE_EN, boy_orani := PENCERE_BOY) -> Rect2:
	var kisa := minf(ekran.x, ekran.y)
	var boyut := Vector2(minf(kisa * en_orani, ekran.x * PENCERE_SINIR), minf(kisa * boy_orani, ekran.y * PENCERE_SINIR))
	return Rect2((ekran - boyut) / 2.0, boyut)


# p: 0 (menü) → 1 (tam ekran oyun). Kübik yavaşlayan eğri (ease-out cubic).
static func gecis(p: float, ekran: Vector2) -> Dictionary:
	var x := clampf(p, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - x, 3.0)
	var m := menu(ekran)
	var sutun: Rect2 = m["sutun"]
	var kayma := Vector2(sutun.size.x * e, 0.0) if m["yatay"] else Vector2(0.0, sutun.size.y * e)
	return {
		"olcek": lerpf(m["arena_olcek"], 1.0, e),
		"merkez": m["arena_merkez"].lerp(ekran / 2.0, e),
		"sutun_alfa": 1.0 - e,
		"sutun_kayma": kayma,
	}


# Ekran ortasında çizilen dünyayı verilen ölçekle hedef merkeze taşır ($Arayuz etkilenmez).
static func dunya_donusumu(ekran: Vector2, merkez: Vector2, olcek: float) -> Transform2D:
	var yarim := ekran / 2.0
	return Transform2D(Vector2(olcek, 0.0), Vector2(0.0, olcek), merkez - yarim * olcek)

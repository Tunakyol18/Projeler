class_name Yerlesim
extends RefCounted

# Menü C düzeni (PLAN.md §17.4): yatay ekranda sağ sütun, dikey ekranda alt panel;
# arena kalan alanın merkezinde küçültülür. Oyna/kaydırma geçişinde kübik yavaşlayan
# eğriyle arena büyüyüp merkeze kayar, sütun dışarı kayıp solar.

const SUTUN_ORANI := 0.38
const GENIS_SUTUN_ORANI := 0.56
const PANEL_ORANI := 0.4
const GENIS_PANEL_ORANI := 0.62
const MENU_OLCEGI := 0.72
const GECIS_SURESI := 0.6
const ARENA_PAYI := 0.9  # Kalan alanın kenarlarına taşmaması için güvenlik payı.


static func menu(ekran: Vector2, genis := false) -> Dictionary:
	var yatay := ekran.x >= ekran.y
	var kisa := minf(ekran.x, ekran.y)
	var sutun: Rect2
	var kalan: Rect2
	if yatay:
		var en := ekran.x * (GENIS_SUTUN_ORANI if genis else SUTUN_ORANI)
		sutun = Rect2(ekran.x - en, 0.0, en, ekran.y)
		kalan = Rect2(0.0, 0.0, ekran.x - en, ekran.y)
	else:
		var boy := ekran.y * (GENIS_PANEL_ORANI if genis else PANEL_ORANI)
		sutun = Rect2(0.0, ekran.y - boy, ekran.x, boy)
		kalan = Rect2(0.0, 0.0, ekran.x, ekran.y - boy)
	var arena_merkez := kalan.position + kalan.size / 2.0
	var sigan := (minf(kalan.size.x, kalan.size.y) / maxf(kisa, 1.0)) * ARENA_PAYI
	var arena_olcek := minf(MENU_OLCEGI, sigan)
	return {
		"sutun": sutun,
		"arena_merkez": arena_merkez,
		"arena_olcek": arena_olcek,
		"yatay": yatay,
	}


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

class_name Zorluk

# Zorluk eğrisi: oyunda geçen süreye göre okların varış süresi ve ok aralığı.
# Başta rahat (smoothstep yavaş başlar), ~3 dakikada tabana iner, sonra sabit kalır.
# Tüm ayar sayıları burada; hissi değiştirmek için yalnızca bu sabitler değişir.

const VARIS_BASLANGIC := 1.6
const VARIS_TABAN := 0.7
const ARALIK_BASLANGIC := 1.1
const ARALIK_TABAN := 0.4
const TABAN_SURESI := 160.0
const ASGARI_BOSLUK := 0.25
# Bölümlerin son seviyeleri ana oyunun tavanını aşar (kullanıcı, 2026-12-11: 5. seviyeden sonra
# "illallah"). asiri 0 → taban, 1 → bu değerler. Ana oyun asiri'yi hep 0 tutar.
const VARIS_ASIRI := 0.56
const ARALIK_ASIRI := 0.3

# Bölüm motoru her kare ayarlar; ana oyun, menü ve demo 0'a çeker (oyun.gd).
static var asiri := 0.0


static func _ilerleme(t: float) -> float:
	return smoothstep(0.0, 1.0, clampf(t / TABAN_SURESI, 0.0, 1.0))


# 0 (başlangıç) → 1 (TABAN_SURESI ve sonrası).
static func ilerleme(t: float) -> float:
	return _ilerleme(t)


static func varis_suresi(t: float) -> float:
	var v := lerpf(VARIS_BASLANGIC, VARIS_TABAN, _ilerleme(t))
	if asiri > 0.0:
		v = minf(v, lerpf(VARIS_TABAN, VARIS_ASIRI, clampf(asiri, 0.0, 1.0)))
	return v


static func aralik(t: float) -> float:
	var a := lerpf(ARALIK_BASLANGIC, ARALIK_TABAN, _ilerleme(t))
	if asiri > 0.0:
		a = minf(a, lerpf(ARALIK_TABAN, ARALIK_ASIRI, clampf(asiri, 0.0, 1.0)))
	return maxf(a, ASGARI_BOSLUK)

class_name Zorluk

# Zorluk eğrisi: oyunda geçen süreye göre okların varış süresi ve ok aralığı.
# Başta rahat (smoothstep yavaş başlar), ~3 dakikada tabana iner, sonra sabit kalır.
# Tüm ayar sayıları burada; hissi değiştirmek için yalnızca bu sabitler değişir.

const VARIS_BASLANGIC := 1.6
const VARIS_TABAN := 0.7
const ARALIK_BASLANGIC := 1.1
const ARALIK_TABAN := 0.4
const TABAN_SURESI := 180.0
const ASGARI_BOSLUK := 0.25
const BILDIRIM_ESIKLERI := [30.0, 75.0, 120.0, 180.0]


static func _ilerleme(t: float) -> float:
	return smoothstep(0.0, 1.0, clampf(t / TABAN_SURESI, 0.0, 1.0))


# 0 (başlangıç) → 1 (TABAN_SURESI ve sonrası).
static func ilerleme(t: float) -> float:
	return _ilerleme(t)


static func varis_suresi(t: float) -> float:
	return lerpf(VARIS_BASLANGIC, VARIS_TABAN, _ilerleme(t))


static func aralik(t: float) -> float:
	return maxf(lerpf(ARALIK_BASLANGIC, ARALIK_TABAN, _ilerleme(t)), ASGARI_BOSLUK)


# Önceki ve şimdiki süre arasında bir bildirim eşiği geçildiyse true.
static func esik_gecildi_mi(onceki: float, simdi: float) -> bool:
	for esik in BILDIRIM_ESIKLERI:
		if onceki < esik and simdi >= esik:
			return true
	return false

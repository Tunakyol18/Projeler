extends TestTemel

# Kurtarıcı (güçlenmiş tam kalkan patlaması) mantık testleri (PLAN.md §58).

const BETIK := "res://scriptler/kurtarici.gd"


func test_ceyrek_secimi_ve_45_sinirlari() -> void:
	var b = load(BETIK)
	if b == null:
		dogrula(false, "Kurtarici betiği yok")
		return
	var merkez := Vector2(500.0, 400.0)
	dogrula(b.ceyrek_yonu(merkez + Vector2(0.0, -50.0), merkez) == Yon.YUKARI, "tam yukarı YUKARI çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(50.0, 0.0), merkez) == Yon.SAG, "tam sağ SAG çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(0.0, 50.0), merkez) == Yon.ASAGI, "tam aşağı ASAGI çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(-50.0, 0.0), merkez) == Yon.SOL, "tam sol SOL çeyreği")
	# ±45° sınırları: x baskınsa SAG/SOL, y baskınsa YUKARI/ASAGI.
	dogrula(b.ceyrek_yonu(merkez + Vector2(40.0, -39.0), merkez) == Yon.SAG, "44° sağ-yukarı SAG çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(39.0, -40.0), merkez) == Yon.YUKARI, "46° sağ-yukarı YUKARI çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(-40.0, 39.0), merkez) == Yon.SOL, "44° sol-aşağı SOL çeyreği")
	dogrula(b.ceyrek_yonu(merkez + Vector2(-39.0, 40.0), merkez) == Yon.ASAGI, "46° sol-aşağı ASAGI çeyreği")


func test_yaricap_sure_sonunda_kenari_gecer() -> void:
	var k = ornek_olustur(BETIK)
	if k == null:
		return
	var ekran := Vector2(1280.0, 800.0)
	var bas_r := 60.0
	k.baslat(bas_r, ekran)
	dogrula(not k.bitti(), "başlatılınca aktif olmalı")
	var yari_r: float = k.ilerle(k.KURTARICI_SURE * 0.5)
	dogrula(yari_r > bas_r and yari_r < ekran.length() * 0.5, "yarı sürede yarıçap büyümüş olmalı")
	dogrula(not k.bitti(), "yarı sürede bitmemiş olmalı")
	var son_r: float = k.ilerle(k.KURTARICI_SURE * 0.5 + 0.01)
	dogrula(k.bitti(), "KURTARICI_SURE sonunda bitmeli")
	dogrula(son_r >= ekran.length() * 0.5 - 0.1, "süre sonunda yarıçap ekran köşegeninin yarısına ulaşmalı")


func test_temizlenir_mi_mesafe_ve_mavi_haric() -> void:
	var b = load(BETIK)
	if b == null:
		dogrula(false, "Kurtarici betiği yok")
		return
	var merkez := Vector2(500.0, 400.0)
	dogrula(b.temizlenir_mi(merkez + Vector2(100.0, 0.0), merkez, 150.0) == true,
		"yarıçap içindeki normal ok temizlenmeli")
	dogrula(b.temizlenir_mi(merkez + Vector2(200.0, 0.0), merkez, 150.0) == false,
		"yarıçap dışındaki ok temizlenmemeli")
	dogrula(b.temizlenir_mi(merkez + Vector2(100.0, 0.0), merkez, 150.0, true) == false,
		"mavi ok yarıçap içinde olsa da temizlenmemeli")


# Patlama eğrisi (2026-12-19): fırla → süzül → hızlanıp çık.
func test_egri_firlama_suzulme_kacis() -> void:
	var b = load(BETIK)
	if b == null:
		dogrula(false, "Kurtarici betiği yok")
		return
	var bas := 60.0
	var son := 760.0
	var f: float = b.yaricap_orani(b.FIRLAMA_BITIS, bas, son)
	dogrula(absf(f - bas * b.FIRLAMA_KAT) < bas * 0.01, "fırlama sonunda %.2f×, %.1f" % [b.FIRLAMA_KAT, f])
	var s: float = b.yaricap_orani(b.SUZULME_BITIS, bas, son)
	dogrula(absf(s - bas * b.SUZULME_KAT) < bas * 0.01, "süzülme sonunda %.2f×, %.1f" % [b.SUZULME_KAT, s])
	dogrula(s - f < bas * 0.2, "süzülürken neredeyse durur")
	dogrula(is_equal_approx(b.yaricap_orani(1.0, bas, son), son), "sonda ekran dışına")
	var onceki: float = bas
	for i in 101:
		var r: float = b.yaricap_orani(i / 100.0, bas, son)
		dogrula(r >= onceki - 0.001, "eğri azalmamalı (t=%.2f)" % (i / 100.0))
		onceki = r


func test_sure_bir_saniyeyi_gecmez() -> void:
	var b = load(BETIK)
	if b == null:
		return
	dogrula(b.KURTARICI_SURE <= 1.0 and b.KURTARICI_SURE >= 0.7, "patlama 0,7–1 sn")

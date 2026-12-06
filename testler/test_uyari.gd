extends TestTemel

# Uyarı halkası: dışarıdan içeri daralır, ok doğarken (ilerleme 1) çekirdeğe kapanır.

const BETIK := "res://scriptler/ok_uretici.gd"


func test_halka_daralip_cekirdege_kapanir() -> void:
	var betik = load(BETIK)
	if not betik.has_method("halka_orani"):
		dogrula(false, "halka_orani() yok")
		return
	dogrula(is_equal_approx(betik.halka_orani(0.0), betik.HALKA_BAS_ORANI), "başta halka en büyük olmalı")
	dogrula(is_equal_approx(betik.halka_orani(1.0), betik.CEKIRDEK_ORANI), "ok doğarken halka çekirdeğe kapanmalı")
	dogrula(betik.HALKA_BAS_ORANI > betik.CEKIRDEK_ORANI * 3.0, "halka belirgin biçimde dışarıdan başlamalı")
	var onceki: float = betik.halka_orani(0.0)
	for i in range(1, 21):
		var simdi: float = betik.halka_orani(i / 20.0)
		dogrula(simdi < onceki, "halka sürekli daralmalı (%d/20)" % i)
		onceki = simdi
	dogrula(is_equal_approx(betik.halka_orani(1.5), betik.CEKIRDEK_ORANI), "süre aşılınca çekirdekte kalmalı")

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


class SahteAkis:
	var olaylar := []
	func ilerle(_delta: float, _t: float) -> Array:
		var sonuc := olaylar
		olaylar = []
		return sonuc


func test_yalanci_bilgisi_oka_gecer() -> void:
	var uretici = ornek_olustur(BETIK)
	if uretici == null:
		return
	var akis := SahteAkis.new()
	akis.olaylar = [
		{ "tur": "uyari", "yon": Yon.SAG, "sure": 2.5, "yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": true, "aldatmaca": true },
		{ "tur": "uyari", "yon": Yon.SOL, "sure": 0.6, "yol": OkYolu.DUZ, "sapma": 0.0 },
	]
	var dogan := []
	uretici.ok_dogdu.connect(func(ok): dogan.append(ok))
	uretici.baslat(akis)
	uretici.ilerle(0.0, 0.0)
	uretici.ilerle(uretici.UYARI_SURESI + 0.01, 0.0)
	dogrula(dogan.size() == 2, "iki ok doğmalı, %d doğdu" % dogan.size())
	if dogan.size() == 2:
		dogrula("yalanci" in dogan[0] and dogan[0].yalanci, "yalancı uyarıdan doğan ok yalancı olmalı")
		dogrula("yalanci" in dogan[1] and not dogan[1].yalanci, "sıradan uyarıdan doğan ok yalancı olmamalı")
		dogrula("aldatmaca" in dogan[0] and dogan[0].aldatmaca, "aldatmaca bilgisi oka geçmeli")
		dogrula("aldatmaca" in dogan[1] and not dogan[1].aldatmaca, "sıradan ok aldatmaca grubunda olmamalı")
	for ok in dogan:
		ok.free()
	uretici.free()

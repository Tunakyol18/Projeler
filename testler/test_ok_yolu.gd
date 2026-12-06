extends TestTemel

const BETIK := "res://scriptler/ok_yolu.gd"


func _yol() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


# Sarmalın dönüşünü bitirdiği oran (yolun yarısı); sonrası düz gelir.
const BITIS := 0.5


func test_duz_kayma_yok() -> void:
	var y = _yol()
	if y == null:
		return
	for oran in [1.0, 0.6, 0.2, 0.0]:
		dogrula(y.kayma(y.DUZ, 1.0, oran) == 0.0, "düz yolda kayma 0 olmalı (oran %.1f)" % oran)


func test_acili_sabit() -> void:
	var y = _yol()
	if y == null:
		return
	dogrula(is_equal_approx(y.kayma(y.ACILI, 0.4, 1.0), 0.4), "açılı yolda doğuşta kayma = sapma")
	dogrula(is_equal_approx(y.kayma(y.ACILI, 0.4, 0.2), 0.4), "açılı yolda kalbe yakınken de kayma = sapma")


func test_sarmal_yarim_tur() -> void:
	var y = _yol()
	if y == null:
		return
	dogrula(is_equal_approx(y.get("SARMAL_BITIS_ORANI") if y.get("SARMAL_BITIS_ORANI") != null else -1.0, BITIS), "SARMAL_BITIS_ORANI 0,5 olmalı")
	dogrula(is_equal_approx(y.kayma(y.SARMAL, PI, 1.0), PI), "sarmal doğuşta yarım tur geride olmalı")
	dogrula(is_equal_approx(y.kayma(y.SARMAL, PI, BITIS), 0.0), "sarmal yolun yarısında dönüşü bitirmeli")
	dogrula(is_equal_approx(y.kayma(y.SARMAL, PI, 0.3), 0.0), "sarmal dönüşten sonra düz gelmeli")
	dogrula(is_equal_approx(y.kayma(y.SARMAL, PI, (1.0 + BITIS) / 2.0), PI / 2.0), "sarmal dönüşün ortasında çeyrek tur kalmalı")
	dogrula(is_equal_approx(y.kayma(y.SARMAL, -PI, 1.0), -PI), "ters dönüşte kayma eksi olmalı")

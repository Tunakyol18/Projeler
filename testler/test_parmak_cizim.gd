extends TestTemel

# Öğretici eli (PLAN.md §56.2): Google Material Symbols "touch_app" ikonu kullanılır.
# Doku yüklü ve boyutlu olmalı; parmak ucunun doku içindeki oranı 0–1 aralığında olmalı.

const BETIK := "res://scriptler/parmak_cizim.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK)


func test_doku_yuklu_ve_boyutlu() -> void:
	var s := _betik()
	if s == null:
		return
	var doku: Texture2D = s.DOKU
	dogrula(doku != null, "DOKU yüklü olmalı")
	if doku == null:
		return
	var boyut := doku.get_size()
	dogrula(boyut.x > 0.0 and boyut.y > 0.0, "doku boyutu sıfırdan büyük olmalı, %s geldi" % boyut)


func test_uc_orani_doku_icinde() -> void:
	var s := _betik()
	if s == null:
		return
	var uc: Vector2 = s.UC_ORANI
	dogrula(uc.x > 0.0 and uc.x < 1.0 and uc.y > 0.0 and uc.y < 1.0,
		"UC_ORANI 0–1 aralığında olmalı, %s geldi" % uc)

extends TestTemel

# Demo (PLAN.md §17.4): menüde arkada kendi kendine oynayan kalkanın yön seçimi.

const YOL := "res://scriptler/demo.gd"


class SahteOk extends RefCounted:
	var yon: int
	var _sure: float

	func _init(yon_: int, sure_: float) -> void:
		yon = yon_
		_sure = sure_

	func kalan_sure() -> float:
		return _sure


func _betik() -> Script:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL)


func test_en_yakin_oka_doner() -> void:
	var demo = _betik()
	if demo == null:
		return
	var oklar := [
		SahteOk.new(Yon.YUKARI, 1.2),
		SahteOk.new(Yon.SOL, 0.35),
		SahteOk.new(Yon.SAG, 0.8),
	]
	var secilen: int = demo.kalkan_yonu(oklar)
	dogrula(secilen == Yon.SOL, "en kısa kalan süreli ok (SOL) seçilmeli, %d geldi" % secilen)


func test_ok_yoksa_yok() -> void:
	var demo = _betik()
	if demo == null:
		return
	dogrula(demo.kalkan_yonu([]) == Yon.YOK, "ok yokken Yon.YOK dönmeli")


func test_hiz_saniyesi_baslangicta() -> void:
	var demo = _betik()
	if demo == null:
		return
	dogrula(is_equal_approx(demo.HIZ_SANIYESI, 0.0), "demo hız saniyesi 0.0 olmalı")

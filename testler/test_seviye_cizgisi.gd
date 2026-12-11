extends TestTemel

# Görev 5: Bölüm HUD'undaki kesikli seviye çizgisi. 8 kısa parça + boss için bir uzun parça.

const BETIK := "res://arayuz/seviye_cizgisi.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_parcalar_sayisi() -> void:
	var s = _betik()
	if s == null:
		return
	var bosslu: Array = s.parcalar(Rect2(0, 0, 800, 20), 8, true)
	dogrula(bosslu.size() == 9, "8 seviye + boss = 9 parça olmalı, %d" % bosslu.size())
	var bosssuz: Array = s.parcalar(Rect2(0, 0, 800, 20), 4, false)
	dogrula(bosssuz.size() == 4, "4 seviye = 4 parça olmalı, %d" % bosssuz.size())


func test_boss_parcasi_uzun() -> void:
	var s = _betik()
	if s == null:
		return
	var p: Array = s.parcalar(Rect2(0, 0, 800, 20), 8, true)
	if p.size() < 9:
		return
	dogrula(absf(p[-1].size.x - p[0].size.x * s.BOSS_KAT) <= 0.5 and s.BOSS_KAT > 1.0,
		"boss parçası kısa parçadan uzun olmalı (%.2f / %.2f)" % [p[-1].size.x, p[0].size.x])


func test_parcalar_alanda() -> void:
	var s = _betik()
	if s == null:
		return
	var alan := Rect2(40, 10, 800, 20)
	for r in s.parcalar(alan, 8, true):
		dogrula(alan.encloses(r), "parça alanın içinde olmalı: %s / %s" % [r, alan])


func test_parcalar_ortali() -> void:
	var s = _betik()
	if s == null:
		return
	var alan := Rect2(40, 10, 800, 20)
	var p: Array = s.parcalar(alan, 8, true)
	if p.is_empty():
		return
	var sol: float = p[0].position.x - alan.position.x
	var sag: float = alan.end.x - p[-1].end.x
	dogrula(absf(sol - sag) <= 1.0, "parçalar yatay ortalı olmalı (sol %.2f / sağ %.2f)" % [sol, sag])

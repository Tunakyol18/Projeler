extends TestTemel

# 720x720 arena: kalkan yarıçapı 79.2, kalp yarıçapı 36.

const BETIK := "res://scriptler/carpisma.gd"


func _carpisma() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_dogru_yon_blok() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(79.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.BLOK, "kalkan yarıçapında doğru yön BLOK olmalı")


func test_yanlis_yon_devam() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(79.0, Yon.SAG, Yon.SOL, arena) == c.Sonuc.DEVAM, "kalkan yarıçapında yanlış yön DEVAM olmalı")


func test_uzakta_devam() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(200.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.DEVAM, "kalkana ulaşmamış ok DEVAM olmalı")


func test_kalbe_ulasan_vurus() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(35.0, Yon.SAG, Yon.SOL, arena) == c.Sonuc.VURUS, "kalbe ulaşan ok VURUS olmalı")


func test_son_an_kurtarisi() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(50.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.BLOK, "kalkan ile kalp arasında kalkan dönerse BLOK olmalı")

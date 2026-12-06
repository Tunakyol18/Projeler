extends TestTemel

# KareOlcer (PLAN.md §17.4): son PENCERE saniyedeki karelerden ortalama FPS ve en kötü kare.

const YOL := "res://scriptler/kare_olcer.gd"


func test_sabit_60() -> void:
	var olcer = ornek_olustur(YOL)
	if olcer == null:
		return
	for i in 120:
		olcer.ekle(1.0 / 60.0)
	var fps: float = olcer.ortalama_fps()
	var ms: float = olcer.en_kotu_kare_ms()
	dogrula(absf(fps - 60.0) <= 0.5, "sabit 60'ta ortalama 60 olmalı, %s geldi" % fps)
	dogrula(absf(ms - 16.7) <= 0.2, "sabit 60'ta en kötü kare 16,7 ms olmalı, %s geldi" % ms)


func test_takilma_gorunur() -> void:
	var olcer = ornek_olustur(YOL)
	if olcer == null:
		return
	for i in 59:
		olcer.ekle(1.0 / 60.0)
	olcer.ekle(0.05)
	var ms: float = olcer.en_kotu_kare_ms()
	dogrula(absf(ms - 50.0) <= 0.1, "50 ms'lik takılma en kötü kare olmalı, %s geldi" % ms)


func test_eski_kareler_duser() -> void:
	var olcer = ornek_olustur(YOL)
	if olcer == null:
		return
	for i in 20:
		olcer.ekle(0.05)
	for i in 60:
		olcer.ekle(1.0 / 60.0)
	var fps: float = olcer.ortalama_fps()
	var ms: float = olcer.en_kotu_kare_ms()
	dogrula(absf(fps - 60.0) <= 0.5, "eski yavaş kareler düşmeli, ortalama ~60 olmalı, %s geldi" % fps)
	dogrula(absf(ms - 16.7) <= 0.2, "eski 50 ms'lik kareler en kötü kareden düşmeli, %s geldi" % ms)


func test_bos_olcer_sifir() -> void:
	var olcer = ornek_olustur(YOL)
	if olcer == null:
		return
	dogrula(olcer.ortalama_fps() == 0.0, "kare yokken ortalama 0 olmalı")
	dogrula(olcer.en_kotu_kare_ms() == 0.0, "kare yokken en kötü kare 0 olmalı")

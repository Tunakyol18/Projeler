extends TestTemel

const TEST_YOLU := "user://test_ayarlar.cfg"


func _yeni_kayit() -> Object:
	var kayit = ornek_olustur("res://autoload/kayit.gd")
	if kayit != null:
		kayit.dosya_yolu = TEST_YOLU
	return kayit


func _dosyayi_sil() -> void:
	if FileAccess.file_exists(TEST_YOLU):
		DirAccess.remove_absolute(TEST_YOLU)


func test_kaydet_yukle() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.rekor = 42
	kayit.tema = "siyah_beyaz"
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.rekor == 42, "rekor 42 okunmalı, %s geldi" % yeni.rekor)
	dogrula(yeni.tema == "siyah_beyaz", "tema siyah_beyaz okunmalı, %s geldi" % yeni.tema)
	yeni.free()
	_dosyayi_sil()


func test_rekor_dene() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.rekor = 10
	dogrula(kayit.rekor_dene(5) == false, "5 rekor kırmamalı")
	dogrula(kayit.rekor == 10, "rekor 10 kalmalı")
	dogrula(kayit.rekor_dene(11) == true, "11 rekor kırmalı")
	dogrula(kayit.rekor == 11, "rekor 11 olmalı")
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.rekor == 11, "yeni rekor dosyaya yazılmış olmalı")
	yeni.free()
	_dosyayi_sil()


func test_bozuk_dosya_varsayilan() -> void:
	var dosya := FileAccess.open(TEST_YOLU, FileAccess.WRITE)
	dosya.store_string("%%bozuk")
	dosya.close()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.rekor == 0, "bozuk dosyada rekor 0 olmalı")
	dogrula(kayit.tema == "neon", "bozuk dosyada tema neon olmalı")
	kayit.free()
	_dosyayi_sil()


func test_dosya_yoksa_varsayilan() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.rekor == 0, "dosya yoksa rekor 0 olmalı")
	dogrula(kayit.tema == "neon", "dosya yoksa tema neon olmalı")
	kayit.free()

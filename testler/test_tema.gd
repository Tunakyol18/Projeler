extends TestTemel

const ANAHTARLAR := ["arka_plan", "kilavuz", "kalp", "kalkan", "ok", "siradaki_ok", "uyari", "halka", "yazi", "vurgu"]


func test_her_temada_tum_anahtarlar() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	for ad in tema.TEMALAR:
		for anahtar in ANAHTARLAR:
			dogrula(tema.TEMALAR[ad].has(anahtar), "%s temasında '%s' yok" % [ad, anahtar])
	tema.free()


func test_sonraki_tema_doner() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.aktif == "neon", "varsayılan tema neon olmalı, %s geldi" % tema.aktif)
	tema.sonraki()
	dogrula(tema.aktif == "siyah_beyaz", "neon'dan sonra siyah_beyaz gelmeli, %s geldi" % tema.aktif)
	tema.sonraki()
	dogrula(tema.aktif == "neon", "siyah_beyaz'dan sonra neon'a dönmeli, %s geldi" % tema.aktif)
	tema.free()


func test_renk_aktif_temadan_gelir() -> void:
	var tema = ornek_olustur("res://autoload/tema.gd")
	if tema == null:
		return
	dogrula(tema.renk("arka_plan") == Color("#0f1024"), "neon arka planı #0f1024 olmalı")
	tema.sonraki()
	dogrula(tema.renk("arka_plan") == Color("#000000"), "siyah_beyaz arka planı #000000 olmalı")
	tema.free()

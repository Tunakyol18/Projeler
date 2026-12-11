extends TestTemel

# Temel öğreticinin hayalet akışı (tasarım §5.2): dört yavaş tek ok, her biri farklı yönden,
# aralarında boşluk; dört ok verilince "bitti" der.

const BETIK := "res://scriptler/temel_akis.gd"


func _yeni() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Betik yok: " + BETIK)
		return null
	return load(BETIK).new()


# Akışı 0,05 sn'lik adımlarla çalıştırır; olayları ve üretildikleri anları toplar.
func _topla(akis: Object) -> Dictionary:
	var olaylar: Array = []
	var anlar: Array[float] = []
	var gecen := 0.0
	while gecen < 30.0:
		for olay: Dictionary in akis.ilerle(0.05, 0.0):
			olaylar.append(olay)
			anlar.append(gecen)
		gecen += 0.05
		if akis.bitti():
			break
	return { "olaylar": olaylar, "anlar": anlar }


func test_dort_ok_farkli_yon() -> void:
	var akis := _yeni()
	if akis == null:
		return
	var veri := _topla(akis)
	var olaylar: Array = veri["olaylar"]
	dogrula(olaylar.size() == akis.OK_SAYISI, "dört ok üretmeli, %d üretti" % olaylar.size())
	var yonler: Array = []
	for olay: Dictionary in olaylar:
		dogrula(olay["tur"] == "uyari", "yalnızca uyarı olayı üretmeli, '%s' geldi" % olay["tur"])
		yonler.append(olay["yon"])
	var benzersiz := {}
	for y: int in yonler:
		benzersiz[y] = true
	dogrula(benzersiz.size() == 4, "dört farklı yön olmalı: %s" % [yonler])
	dogrula(akis.bitti(), "dört ok verilince akış bitmeli")


func test_oklar_yavas_ve_aralikli() -> void:
	var akis := _yeni()
	if akis == null:
		return
	var ilk_saniye: float = Zorluk.varis_suresi(0.0)
	var veri := _topla(akis)
	var olaylar: Array = veri["olaylar"]
	var anlar: Array[float] = veri["anlar"]
	if olaylar.size() < akis.OK_SAYISI:
		dogrula(false, "dört ok üretilmedi, %d" % olaylar.size())
		return
	for i in olaylar.size():
		var varis: float = float(olaylar[i]["sure"]) * ilk_saniye
		dogrula(varis > ilk_saniye + 0.1, "%d. ok ilk saniyenin varışından yavaş olmalı: %.2f vs %.2f" % [i, varis, ilk_saniye])
	for i in range(1, anlar.size()):
		dogrula(anlar[i] - anlar[i - 1] >= akis.ARALIK - 0.1,
			"oklar arası boşluk en az ARALIK olmalı: %.2f" % [anlar[i] - anlar[i - 1]])

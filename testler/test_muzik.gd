extends TestTemel

# Muzik (PLAN.md §18): her blok sıralı melodinin bir sonraki notası; akor her yeni saldırıda ilerler.

const YOL := "res://scriptler/muzik.gd"


func _yeni() -> RefCounted:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL).new()


func test_melodi_sirayla_calinir() -> void:
	var m = _yeni()
	if m == null:
		return
	var ilk := [m.blok_notasi(), m.blok_notasi(), m.blok_notasi()]
	dogrula(ilk == [64, 62, 60], "ilk üç nota 64, 62, 60 olmalı, %s geldi" % [ilk])


func test_melodi_sonda_basa_doner() -> void:
	var m = _yeni()
	if m == null:
		return
	for i in 16:
		m.blok_notasi()
	dogrula(m.blok_notasi() == 64, "16 notadan sonra melodi başa dönmeli")


func test_akor_sirasi_ve_donus() -> void:
	var m = _yeni()
	if m == null:
		return
	var sira := [m.akor_adi()]
	for i in 4:
		m.akor_ilerlet()
		sira.append(m.akor_adi())
	dogrula(sira == ["am", "f", "c", "g", "am"], "akor sırası am-f-c-g-am olmalı, %s geldi" % [sira])


func test_sifirla_ikisini_de_basa_alir() -> void:
	var m = _yeni()
	if m == null:
		return
	for i in 5:
		m.blok_notasi()
	m.akor_ilerlet()
	m.akor_ilerlet()
	m.sifirla()
	dogrula(m.blok_notasi() == 64 and m.akor_adi() == "am", "sıfırlayınca melodi ve akor başa dönmeli")


func test_melodi_notalari_dosyalarla_ayni() -> void:
	var m = _yeni()
	if m == null:
		return
	for nota in m.MELODI:
		for stil in ["fiziksel", "neon"]:
			var yol := "res://sesler/%s/nota_%d.ogg" % [stil, nota]
			dogrula(ResourceLoader.exists(yol), "melodi notasının dosyası olmalı: " + yol)


func test_kaybetme_temposu() -> void:
	var m = _yeni()
	if m == null:
		return
	if not "KAYBETME_TEMPO" in m or not "KAYBETME_VURUS" in m:
		dogrula(false, "Muzik.KAYBETME_TEMPO / KAYBETME_VURUS yok")
		return
	dogrula(is_equal_approx(m.KAYBETME_TEMPO, 126.0), "KAYBETME_TEMPO 126.0 olmalı, %s geldi" % m.KAYBETME_TEMPO)
	dogrula(m.KAYBETME_VURUS == 32, "KAYBETME_VURUS 32 olmalı, %s geldi" % m.KAYBETME_VURUS)

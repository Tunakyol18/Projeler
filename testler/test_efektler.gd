extends TestTemel

# Blok efekti: kıvılcımlar ve okun parçaları dışa saçılır, kısa sürede kaybolur (PLAN.md §15).

const BETIK := "res://scriptler/efektler.gd"


func test_blokta_kivilcim_ve_parca() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	e.blok(Vector2(100, 0), 0.0, 10, 720.0)
	dogrula(e.kivilcimlar.size() == 10, "10 kıvılcım olmalı, %d geldi" % e.kivilcimlar.size())
	dogrula(e.parcalar.size() == e.PARCA_SAYISI, "ok %d parçaya ayrılmalı" % e.PARCA_SAYISI)
	e.free()


func test_disa_dogru_sacilir() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	# Sağ taraftaki blok (açı 0): her şey merkezden uzağa, yani sağa doğru savrulmalı.
	e.blok(Vector2(100, 0), 0.0, 12, 720.0)
	for k in e.kivilcimlar + e.parcalar:
		dogrula(k["hiz"].x > 0.0, "kıvılcım/parça dışa doğru gitmeli, hız %s" % k["hiz"])
	e.free()


func test_kisa_surede_kaybolur() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	e.blok(Vector2.ZERO, 1.0, 10, 720.0)
	var gecen := 0.0
	while gecen < 1.0:
		e.ilerle(0.05)
		gecen += 0.05
	dogrula(e.kivilcimlar.is_empty() and e.parcalar.is_empty(), "1 sn içinde efekt bitmeli")
	e.free()


func test_temizle() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	e.blok(Vector2.ZERO, 1.0, 4, 720.0)
	e.temizle()
	dogrula(e.kivilcimlar.is_empty() and e.parcalar.is_empty(), "temizle() her şeyi silmeli")
	e.free()


# Ok hangi renkteyse (sarı/beyaz) o renkte kırılır; kıvılcımlar da.
func test_parcalar_okun_renginde() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	e.blok(Vector2.ZERO, 0.0, 5, 720.0, "siradaki_ok")
	for k in e.kivilcimlar + e.parcalar:
		dogrula(k.get("renk") == "siradaki_ok", "sarı ok sarı parçalanmalı, %s geldi" % k.get("renk"))
	e.temizle()
	e.blok(Vector2.ZERO, 0.0, 5, 720.0, "ok")
	for k in e.kivilcimlar + e.parcalar:
		dogrula(k.get("renk") == "ok", "beyaz ok beyaz parçalanmalı, %s geldi" % k.get("renk"))
	e.free()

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


func test_zit_tepki_eslesmeleri() -> void:
	var betik: Script = load(BETIK)
	dogrula(betik.zit_tepki("su", "alev") == "buhar", "su × alev → buhar olmalı")
	dogrula(betik.zit_tepki("sonik", "kristal") == "catlak", "sonik × kristal → catlak olmalı")
	dogrula(betik.zit_tepki("glitch", "reaktor") == "kisadevre", "glitch × reaktor → kisadevre olmalı")
	dogrula(betik.zit_tepki("karadelik", "nova") == "supernova", "karadelik × nova → supernova olmalı")
	dogrula(betik.zit_tepki("gunes", "hilal") == "tutulma", "gunes × hilal → tutulma olmalı")
	dogrula(betik.zit_tepki("diken", "kalp") == "sektirme", "diken × kalp → sektirme olmalı")
	dogrula(betik.zit_tepki("kalp", "kalp") == "", "klasik çiftte zıt tepki olmamalı")
	dogrula(betik.zit_tepki("su", "kristal") == "", "zıt olmayan çiftte boş dönmeli")


func test_tum_ok_ve_kalkan_skinleri_parcalanir_ve_biter() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	var oklar: Array[String] = [
		"kalp", "su", "sonik", "glitch", "karadelik", "gunes", "diken",
		"alev", "kristal", "reaktor", "nova", "hilal", "bilinmeyen",
	]
	for ok_skin: String in oklar:
		e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_1", ok_skin, "kalp")
		var toplam: int = e.kivilcimlar.size() + e.parcalar.size() + e.halkalar.size() + e.bulutlar.size() + e.arklar.size() + e.tutulmalar.size()
		dogrula(toplam > 0, "%s oku efekt üretmeli" % ok_skin)
		var gecen: float = 0.0
		while gecen < 1.0:
			e.ilerle(0.05)
			gecen += 0.05
		var kalan: int = e.kivilcimlar.size() + e.parcalar.size() + e.halkalar.size() + e.bulutlar.size() + e.arklar.size() + e.tutulmalar.size()
		dogrula(kalan == 0, "%s oku 1 sn içinde tamamen bitmeli, %d kaldı" % [ok_skin, kalan])
	var kalkanlar: Array[String] = ["kalp", "alev", "kristal", "reaktor", "nova", "hilal"]
	for kalkan_skin: String in kalkanlar:
		e.blok(Vector2(100, 0), 0.0, 8, 720.0, "ok", "kalp", kalkan_skin)
		e.temizle()
		var kalan: int = e.kivilcimlar.size() + e.parcalar.size() + e.halkalar.size() + e.bulutlar.size() + e.arklar.size() + e.tutulmalar.size()
		dogrula(kalan == 0, "%s kalkanı temizle() sonrası sıfırlanmalı" % kalkan_skin)
	e.free()


func test_zit_tepkiler_ekstra_katman_ekler() -> void:
	var e = ornek_olustur(BETIK)
	if e == null:
		return
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "su_ok", "su", "alev")
	dogrula(e.bulutlar.size() >= 4, "su × alev buhar bulutları üretmeli")
	e.temizle()
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_2", "sonik", "kristal")
	dogrula(e.arklar.size() >= 4, "sonik × kristal buz çatlakları üretmeli")
	e.temizle()
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_3", "glitch", "reaktor")
	dogrula(e.arklar.size() >= 4, "glitch × reaktor kısa devre arkları üretmeli")
	e.temizle()
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_4", "karadelik", "nova")
	dogrula(e.tutulmalar.size() >= 1, "karadelik × nova süpernova diski üretmeli")
	e.temizle()
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_2", "gunes", "hilal")
	dogrula(e.tutulmalar.size() >= 1, "gunes × hilal güneş tutulması üretmeli")
	e.temizle()
	e.blok(Vector2(100, 0), 0.0, 10, 720.0, "siradaki_ok_1", "diken", "kalp")
	dogrula(e.kivilcimlar.size() >= 12, "diken × kalp yoğun sektirme kıvılcımları üretmeli")
	e.free()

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
	var ses_betigi: Script = load("res://autoload/ses.gd")
	var oklar: Array = load("res://autoload/kayit.gd").OK_SKINLERI  # ok_cizim.gd Tema'ya bağlı, testte derlenmez.
	for nota in m.MELODI:
		for k in range(1, 5):
			for ok_adi in oklar:
				var yol: String = ses_betigi.ok_nota_yolu(ok_adi, nota, k)
				dogrula(ResourceLoader.exists(yol), "ok notası dosyası olmalı: " + yol)


func test_kaybetme_temposu() -> void:
	var m = _yeni()
	if m == null:
		return
	if not "KAYBETME_TEMPO" in m or not "KAYBETME_VURUS" in m:
		dogrula(false, "Muzik.KAYBETME_TEMPO / KAYBETME_VURUS yok")
		return
	dogrula(is_equal_approx(m.KAYBETME_TEMPO, 126.0), "KAYBETME_TEMPO 126.0 olmalı, %s geldi" % m.KAYBETME_TEMPO)
	dogrula(m.KAYBETME_VURUS == 32, "KAYBETME_VURUS 32 olmalı, %s geldi" % m.KAYBETME_VURUS)


func test_bitis_turu_secimi() -> void:
	var m = load(YOL)
	if not m.has_method("bitis_turu"):
		dogrula(false, "Muzik.bitis_turu() yok")
		return
	dogrula(m.bitis_turu(55, 50, true) == "rekor", "eski rekor geçilince 'rekor' olmalı")
	dogrula(m.bitis_turu(5, 0, true) == "erken", "ilk koşuda (eski_rekor=0) düşük skor 'erken' olmalı")
	dogrula(m.bitis_turu(25, 0, true) == "normal", "ilk koşuda (eski_rekor=0) 25 skor 'normal' olmalı")
	dogrula(m.bitis_turu(42, 50, false) == "yakin", "rekorun %80+'ı 'yakin' olmalı")
	dogrula(m.bitis_turu(16, 25, false) == "yakin", "rekora <=10 blok kala (eski>=20) 'yakin' olmalı")
	dogrula(m.bitis_turu(8, 50, false) == "erken", "skor < 15 'erken' olmalı")
	dogrula(m.bitis_turu(25, 50, false) == "normal", "aradaki normal koşu 'normal' olmalı")
	dogrula(m.bitis_turu(14, 15, false) == "erken", "eski_rekor < 20 iken yakın değil, skor < 15 ise 'erken' olmalı")


func test_bitis_tempolari() -> void:
	var m = load(YOL)
	if not m.has_method("bitis_temposu"):
		dogrula(false, "Muzik.bitis_temposu() yok")
		return
	dogrula(is_equal_approx(m.bitis_temposu("rekor"), 132.0), "rekor temposu 132 olmalı")
	dogrula(is_equal_approx(m.bitis_temposu("yakin"), 138.0), "yakin temposu 138 olmalı")
	dogrula(is_equal_approx(m.bitis_temposu("erken"), 116.0), "erken temposu 116 olmalı")
	dogrula(is_equal_approx(m.bitis_temposu("normal"), 126.0), "normal temposu 126 olmalı")
	dogrula(is_equal_approx(m.bitis_temposu("bilinmeyen"), 126.0), "bilinmeyen tür varsayılan 126 olmalı")

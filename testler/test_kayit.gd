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
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.rekor == 42, "rekor 42 okunmalı, %s geldi" % yeni.rekor)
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
	kayit.free()
	_dosyayi_sil()


func test_dosya_yoksa_varsayilan() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.rekor == 0, "dosya yoksa rekor 0 olmalı")
	kayit.free()


func test_eski_tema_anahtari_neona_doner() -> void:
	_dosyayi_sil()
	var d := ConfigFile.new()
	d.set_value("oyun", "rekor", 7)
	d.set_value("ayarlar", "tema", "siyah_beyaz")
	d.save(TEST_YOLU)
	var k = _yeni_kayit()
	k.yukle()
	dogrula(k.rekor == 7 and k.tema == "neon", "bilinmeyen tema neon olmalı, rekor korunmalı")
	k.free()
	_dosyayi_sil()


# Eski kayıttaki tema adı yeni ada taşınır (ad değişti; başka bilinmeyen değerler neon'a döner).
func test_eski_tema_adi_zumrute_tasinir() -> void:
	_dosyayi_sil()
	var k = _yeni_kayit()
	if k == null:
		return
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", 5)
	dosya.set_value("ayarlar", "tema", k.ESKI_TEMA_ADI)
	dosya.save(TEST_YOLU)
	k.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.tema == "zumrut", "eski tema adı 'zumrut' olarak okunmalı, '%s' geldi" % yeni.tema)
	dogrula(yeni.rekor == 5, "eski kayıttan rekor korunmalı, %d" % yeni.rekor)
	yeni.free()
	_dosyayi_sil()


func test_tema_kaydedilir() -> void:
	_dosyayi_sil()
	var k = _yeni_kayit()
	dogrula(k.tema == "neon", "varsayılan tema neon")
	k.tema = "synthwave"
	k.kaydet()
	k.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.tema == "synthwave", "synthwave kaydet/yükle turunda kalmalı")
	yeni.free()
	_dosyayi_sil()


func test_ses_ayarlari_kaydedilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	dogrula(kayit.get("ses_acik") == true, "varsayılan: ses açık")
	dogrula(kayit.get("ses_duzeyi") == 1.0, "varsayılan: ses düzeyi tam")
	dogrula(kayit.get("arka_tini") == true, "varsayılan: arka tını açık")
	kayit.set("ses_acik", false)
	kayit.set("arka_tini", false)
	kayit.set("ses_duzeyi", 0.4)
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.get("ses_acik") == false, "ses kapalı okunmalı")
	dogrula(is_equal_approx(yeni.get("ses_duzeyi"), 0.4), "ses düzeyi 0,4 okunmalı")
	dogrula(yeni.get("arka_tini") == false, "arka tını kapalı okunmalı")
	yeni.free()
	_dosyayi_sil()


func test_bozuk_ses_ayarlari_varsayilana_doner() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "ses_acik", "evet")
	dosya.set_value("ayarlar", "ses_duzeyi", 7.5)
	dosya.set_value("ayarlar", "ses_stili", "kus")
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.get("ses_acik") == true, "bozuk ses_acik → açık")
	dogrula(kayit.get("ses_duzeyi") == 1.0, "aralık dışı ses düzeyi → 1")
	kayit.free()
	_dosyayi_sil()


func test_eski_kayit_gocu_ve_kristal_varsayilan() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "skin", "kalp")
	dosya.set_value("skinler", "cekirdek", ["kalp"])
	dosya.set_value("ayarlar", "ses_stili", "fiziksel")
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.skin == "kalp", "eski oyuncunun seçili 'kalp' çekirdeği korunmalı, %s geldi" % kayit.skin)
	dogrula(kayit.skin_acik("cekirdek", "kristal"), "yeni varsayılan 'kristal' otomatik açık olmalı")
	dogrula(kayit.skin_acik("cekirdek", "kalp"), "eski oyuncunun 'kalp' çekirdeği açık kalmalı")
	kayit.free()
	_dosyayi_sil()


func test_diller_tablodan_gelir() -> void:
	var k = _yeni_kayit()
	var d: Array[String] = k.diller()
	dogrula(d.size() >= 2 and d[0] == "tr" and d[1] == "en", "diller tr, en ile başlamalı: %s" % [d])
	dogrula(k.dil_adi("tr") == "Türkçe" and k.dil_adi("en") == "English", "dil adları kendi dilinde olmalı")
	k.free()


func test_yuklu_olmayan_kayitli_dil_dusulur() -> void:
	_dosyayi_sil()
	var d := ConfigFile.new()
	d.set_value("ayarlar", "dil", "de")
	d.save(TEST_YOLU)
	var k = _yeni_kayit()
	k.yukle()
	dogrula(k.dil == "" and k.aktif_dil() in k.diller(), "yüklü olmayan dil boşa düşmeli")
	k.free()
	_dosyayi_sil()


func test_dil_ayari_kaydedilir_ve_bozuksa_sifirlanir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.dil = "en"
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.dil == "en", "kaydedilen dil 'en' okunmalı, '%s'" % yeni.dil)
	yeni.free()

	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "dil", "zz")
	dosya.save(TEST_YOLU)
	var bozuk = _yeni_kayit()
	bozuk.yukle()
	dogrula(bozuk.dil == "", "bilinmeyen dil kodu boş varsayılana dönmeli, '%s'" % bozuk.dil)
	bozuk.free()
	_dosyayi_sil()


func test_rekoru_sifirla() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.rekor = 250
	kayit.kaydet()
	kayit.rekoru_sifirla()
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.rekor == 0, "rekoru_sifirla() sonrası kayıtlı rekor 0 olmalı, %d" % yeni.rekor)
	yeni.free()
	_dosyayi_sil()


func test_fps_goster_kaydedilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	dogrula(kayit.get("fps_goster") == false, "varsayılan: FPS sayacı kapalı")
	kayit.set("fps_goster", true)
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.get("fps_goster") == true, "FPS sayacı açık okunmalı")
	yeni.free()
	_dosyayi_sil()


func test_bozuk_fps_goster_kapali() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "fps_goster", "evet")
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.get("fps_goster") == false, "bozuk fps_goster → kapalı")
	kayit.free()
	_dosyayi_sil()


func test_parlama_kaydedilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	dogrula(kayit.get("parlama") == true, "varsayılan: parlama açık")
	kayit.set("parlama", false)
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.get("parlama") == false, "parlama kapalı okunmalı")
	yeni.free()
	_dosyayi_sil()


func test_bozuk_parlama_acik() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("ayarlar", "parlama", "hayir")
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.get("parlama") == true, "bozuk parlama → açık")
	kayit.free()
	_dosyayi_sil()


# Bölümler kilitleri (PLAN.md §20): saldırı ve kademeleri görüldükçe açılır.
func test_saldiri_gordu_yukseltir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	dogrula(not kayit.saldiri_acik("YAGMUR"), "başta kapalı olmalı")
	dogrula(kayit.saldiri_gordu("YAGMUR", 1), "ilk görüş yeni açılış")
	dogrula(not kayit.saldiri_gordu("YAGMUR", 1), "aynı kademe yeni değil")
	dogrula(kayit.saldiri_gordu("YAGMUR", 3), "daha yüksek kademe yeni açılış")
	dogrula(not kayit.saldiri_gordu("YAGMUR", 2), "düşük kademe geri almamalı")
	dogrula(kayit.gorulen.get("YAGMUR") == 3, "görülen 3 kalmalı, %s" % kayit.gorulen.get("YAGMUR"))
	dogrula(kayit.saldiri_acik("YAGMUR") and not kayit.saldiri_acik("FIRTINA"), "yalnızca Yağmur açık")
	kayit.free()
	_dosyayi_sil()


func test_gorulen_kaydet_yukle() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.saldiri_gordu("GIRDAP", 2)
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.gorulen.get("GIRDAP", 0) == 2, "görülen kademe kalıcı olmalı")
	yeni.free()
	_dosyayi_sil()


func test_bozuk_gorulen() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("bolumler", "gorulen", 5)
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.gorulen.is_empty(), "sözlük olmayan değer yok sayılmalı")
	dosya.set_value("bolumler", "gorulen", {"YAGMUR": 9, 3: 1, "FIRTINA": "x"})
	dosya.save(TEST_YOLU)
	kayit.yukle()
	dogrula(kayit.gorulen == {"YAGMUR": 4}, "geçerli girdi 4'e kırpılmalı, bozuklar atlanmalı, %s" % [kayit.gorulen])
	kayit.free()
	_dosyayi_sil()


# Saldırı öğreticileri (PLAN.md §23): öğretilenler Bölümler kilitlerinden ayrı tutulur.
func test_ogretici_gordu() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("ogretici_gordu"):
		dogrula(false, "Kayit.ogretici_gordu() yok")
		kayit.free()
		return
	kayit.ogretici_gordu("YAGMUR")
	kayit.ogretici_gordu("YAGMUR")
	var beklenen: Array[String] = ["YAGMUR"]
	dogrula(kayit.ogretilen == beklenen, "aynı öğretici tek kez eklenmeli, %s" % [kayit.ogretilen])
	dogrula(kayit.ogretici_gorulmus("YAGMUR"), "YAGMUR öğretilmiş olmalı")
	dogrula(not kayit.ogretici_gorulmus("GIRDAP"), "GIRDAP öğretilmemiş olmalı")
	kayit.free()
	_dosyayi_sil()


func test_ogretilen_kaydet_yukle() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("ogretici_gordu"):
		dogrula(false, "Kayit.ogretici_gordu() yok")
		kayit.free()
		return
	kayit.ogretici_gordu("YAGMUR")
	kayit.ogretici_gordu("AYNA")
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	var beklenen: Array[String] = ["YAGMUR", "AYNA"]
	dogrula(yeni.ogretilen == beklenen, "öğretilen listesi kalıcı olmalı, %s" % [yeni.ogretilen])
	yeni.free()
	_dosyayi_sil()


func test_bozuk_ogretilen() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("ogretici", "gorulen", 5)
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not "ogretilen" in kayit:
		dogrula(false, "Kayit.ogretilen yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.yukle()
	dogrula(kayit.ogretilen.is_empty(), "dizi olmayan değer yok sayılmalı")
	dosya.set_value("ogretici", "gorulen", ["YAGMUR", 3, "YAGMUR"])
	dosya.save(TEST_YOLU)
	kayit.yukle()
	var beklenen: Array[String] = ["YAGMUR"]
	dogrula(kayit.ogretilen == beklenen, "yalnızca benzersiz dizgiler alınmalı, %s" % [kayit.ogretilen])
	kayit.free()
	_dosyayi_sil()


func test_sifirlama_kilitlere_dokunmaz() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("ogreticileri_sifirla"):
		dogrula(false, "Kayit.ogreticileri_sifirla() yok")
		kayit.free()
		return
	kayit.saldiri_gordu("GIRDAP", 2)
	kayit.ogretici_gordu("GIRDAP")
	kayit.ogreticileri_sifirla()
	dogrula(kayit.ogretilen.is_empty(), "sıfırlama öğretilenleri boşaltmalı")
	dogrula(kayit.saldiri_acik("GIRDAP"), "sıfırlama Bölümler kilitlerine dokunmamalı")
	kayit.free()
	_dosyayi_sil()


func test_mavi_ok_ekle_harca_ve_kaydet() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not ("mavi_ok" in kayit) or not kayit.has_method("mavi_ok_ekle") or not kayit.has_method("mavi_ok_harca"):
		dogrula(false, "Kayit.mavi_ok / mavi_ok_ekle / mavi_ok_harca yok")
		kayit.free()
		return
	dogrula(kayit.mavi_ok == 0, "varsayılan mavi_ok 0 olmalı")
	dogrula(not kayit.mavi_ok_harca(1), "0 stokla harcama false dönmeli")
	kayit.mavi_ok_ekle(2)
	kayit.mavi_ok_ekle(-5)
	dogrula(kayit.mavi_ok == 2, "negatif ekleme yok sayılmalı, stok 2 olmalı")
	dogrula(kayit.mavi_ok_harca(1), "1 harcama true dönmeli")
	dogrula(not kayit.mavi_ok_harca(2), "yetersiz stokta harcama false dönmeli")
	dogrula(kayit.mavi_ok == 1, "kalan stok 1 olmalı")
	kayit.rekor = 200
	kayit.rekoru_sifirla()
	kayit.kaydet()
	dogrula(kayit.mavi_ok == 1, "rekoru_sifirla mavi_ok stoğuna dokunmamalı")
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.mavi_ok == 1, "mavi_ok kalıcı okunmalı, %d" % yeni.mavi_ok)
	yeni.free()

	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "mavi_ok", -3)
	dosya.save(TEST_YOLU)
	var bozuk = _yeni_kayit()
	bozuk.yukle()
	dogrula(bozuk.mavi_ok == 0, "negatif bozuk mavi_ok 0'a dönmeli")
	bozuk.free()
	_dosyayi_sil()


# Bölüm 2.0 ilerlemesi (PLAN.md §40): seviye yükselir, düşmez; boss ödülü yalnızca ilk kez.
func test_bolum_seviyesi_yukselir_dusmez() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("bolum_seviye_ulasti"):
		dogrula(false, "Kayit.bolum_seviye_ulasti() yok")
		kayit.free()
		return
	dogrula(kayit.bolum_seviyesi("PINGPONG") == 0, "kayıt yokken seviye 0 olmalı")
	dogrula(kayit.bolum_seviye_ulasti("PINGPONG", 3), "3. seviyeye ulaşmak true dönmeli")
	dogrula(not kayit.bolum_seviye_ulasti("PINGPONG", 1), "daha düşük seviye false dönmeli")
	dogrula(kayit.bolum_seviyesi("PINGPONG") == 3, "seviye 3'te kalmalı, %d" % kayit.bolum_seviyesi("PINGPONG"))
	kayit.free()
	_dosyayi_sil()


func test_boss_ilk_kez_true() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("boss_yenildi_kaydet"):
		dogrula(false, "Kayit.boss_yenildi_kaydet() yok")
		kayit.free()
		return
	dogrula(not kayit.boss_yenildi_mi("PINGPONG"), "başta boss yenilmemiş olmalı")
	dogrula(kayit.boss_yenildi_kaydet("PINGPONG"), "ilk boss yenilgisi true dönmeli")
	dogrula(not kayit.boss_yenildi_kaydet("PINGPONG"), "ikinci kez false dönmeli")
	dogrula(kayit.boss_yenildi_mi("PINGPONG"), "boss yenildi olarak kalmalı")
	kayit.free()
	_dosyayi_sil()


func test_bolum_ilerleme_kaydedilip_yuklenir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("bolum_seviye_ulasti") or not kayit.has_method("boss_yenildi_kaydet"):
		dogrula(false, "bölüm ilerleme metotları yok")
		kayit.free()
		return
	kayit.bolum_seviye_ulasti("PINGPONG", 5)
	kayit.boss_yenildi_kaydet("PINGPONG")
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.bolum_seviyesi("PINGPONG") == 5, "seviye kalıcı olmalı, %d" % yeni.bolum_seviyesi("PINGPONG"))
	dogrula(yeni.boss_yenildi_mi("PINGPONG"), "boss yenilgisi kalıcı olmalı")
	dogrula(not yeni.boss_yenildi_mi("GIRDAP"), "başka saldırının boss'u yenilmemiş olmalı")
	yeni.free()
	_dosyayi_sil()

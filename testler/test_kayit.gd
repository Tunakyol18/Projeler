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


# --- Görevler ve başarımlar (PLAN.md §41) ---

const BOSS_ADLARI := ["YAGMUR", "FIRTINA", "PINGPONG", "GIRDAP", "ALDATMACA", "KISKAC", "KUSATMA"]


func test_sayac_ekle_yeni_bitenleri_doner() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("sayac_ekle"):
		dogrula(false, "Kayit.sayac_ekle() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.gorev_sayaclari = {"tam_kalkan": 19}
	var yeni: Array[String] = kayit.sayac_ekle("tam_kalkan")
	var beklenen: Array[String] = ["GOREV_KALKAN_1"]
	dogrula(yeni == beklenen, "20. tam kalkan GOREV_KALKAN_1'i bitirmeli, %s" % [yeni])
	dogrula(kayit.sayac("tam_kalkan") == 20, "sayaç 20 olmalı, %d" % kayit.sayac("tam_kalkan"))
	dogrula(kayit.sayac_ekle("tam_kalkan").is_empty(), "bitmiş görev yeniden dönmemeli")
	dogrula(kayit.sayac("tam_kalkan") == 21, "sayaç 21'e çıkmalı, %d" % kayit.sayac("tam_kalkan"))
	dogrula(kayit.sayac_en_az("tam_kalkan", 5).is_empty(), "düşük değer sayacı geri almamalı")
	dogrula(kayit.sayac("tam_kalkan") == 21, "en_az düşük değerde sayacı değiştirmemeli")
	kayit.free()
	_dosyayi_sil()


func test_gorev_topla_bir_kez() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("gorev_topla"):
		dogrula(false, "Kayit.gorev_topla() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.gorev_sayaclari = {"skor_tek": 500}
	kayit.mavi_ok = 0
	dogrula(kayit.gorev_toplanabilir("GOREV_SKOR_2"), "500 puanda GOREV_SKOR_2 toplanabilir olmalı")
	dogrula(kayit.gorev_topla("GOREV_SKOR_2"), "toplama true dönmeli")
	dogrula(kayit.mavi_ok == 4, "4 mavi ok eklenmeli, %d geldi" % kayit.mavi_ok)
	dogrula(not kayit.gorev_topla("GOREV_SKOR_2"), "aynı görev ikinci kez toplanamamalı")
	dogrula(kayit.mavi_ok == 4, "ikinci toplama bakiyeyi değiştirmemeli, %d" % kayit.mavi_ok)
	dogrula(not kayit.gorev_toplanabilir("GOREV_SKOR_3"), "bitmemiş görev toplanabilir olmamalı")
	dogrula(kayit.toplanacak_var(), "GOREV_SKOR_1 hâlâ toplanabilir olmalı")
	kayit.gorev_topla("GOREV_SKOR_1")
	# Aynı sayacı (skor_tek) paylaşan kolay skor grubu da doldu: hepsi toplanınca toplanacak kalmaz.
	for id: String in ["GOREV_SKORK_1", "GOREV_SKORK_2", "GOREV_SKORK_3", "GOREV_SKORK_4"]:
		dogrula(kayit.gorev_topla(id), "%s da toplanabilmeli" % id)
	dogrula(not kayit.toplanacak_var(), "toplanacak kalmayınca false dönmeli")
	kayit.free()
	_dosyayi_sil()


func test_patron_toplaninca_kalkan_acilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("gorev_topla"):
		dogrula(false, "Kayit.gorev_topla() yok")
		kayit.free()
		_dosyayi_sil()
		return
	for ad: String in BOSS_ADLARI:
		kayit.sayac_en_az("boss_" + ad, 1)
	dogrula(kayit.sayac("boss_hepsi") == 7, "yedi boss boss_hepsi'ni 7 yapmalı, %d" % kayit.sayac("boss_hepsi"))
	dogrula(Gorevler.tamam_mi("BASARIM_PATRON", kayit.gorev_sayaclari), "yedi boss'ta Kimmiş Patron tamam olmalı")
	dogrula(not kayit.skin_acik("kalkan", "patron"), "patron kalkanı toplanmadan açık olmamalı")
	kayit.kalkan_skin_sec("patron")
	dogrula(kayit.kalkan_skin != "patron", "toplanmadan patron kalkanı seçilememeli")
	dogrula(kayit.gorev_topla("BASARIM_PATRON"), "Kimmiş Patron toplanabilmeli")
	dogrula("patron" in kayit.acik_kalkanlar, "toplanınca patron kalkanı açık olmalı")
	kayit.free()
	_dosyayi_sil()


func test_eski_kayit_geriye_donuk() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", 1200)
	dosya.set_value("bolumler", "ilerleme", {"PINGPONG": {"seviye": 3, "boss": true}})
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("sayac"):
		dogrula(false, "Kayit.sayac() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.yukle()
	dogrula(kayit.sayac("skor_tek") == 1200, "rekor skor_tek sayacına geçmeli, %d" % kayit.sayac("skor_tek"))
	dogrula(Gorevler.tamam_mi("GOREV_SKOR_3", kayit.gorev_sayaclari), "1200 rekorla GOREV_SKOR_3 tamam olmalı")
	dogrula(not Gorevler.tamam_mi("GOREV_SKOR_4", kayit.gorev_sayaclari), "1200 rekorla GOREV_SKOR_4 bitmemeli")
	dogrula(Gorevler.tamam_mi("BASARIM_PINGPONG", kayit.gorev_sayaclari), "yenilmiş boss başarımı tamam sayılmalı")
	dogrula(not Gorevler.tamam_mi("BASARIM_PATRON", kayit.gorev_sayaclari), "tek boss Kimmiş Patron'u bitirmemeli")
	dogrula(not kayit.toplanan_gorevler.has("GOREV_SKOR_3"), "geriye dönük tamamlanan toplanmamış olmalı")
	dogrula(kayit.gorev_toplanabilir("GOREV_SKOR_3"), "geriye dönük tamamlanan toplanabilmeli")
	kayit.free()
	_dosyayi_sil()


func test_gorevler_kaydet_yukle() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("gorev_topla"):
		dogrula(false, "Kayit.gorev_topla() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.gorev_sayaclari = {"tam_kalkan": 120, "mavi_ok": 3, "boss_PINGPONG": 1, "boss_hepsi": 1}
	kayit.mavi_ok = 10
	kayit.gorev_topla("GOREV_KALKAN_2")
	kayit.kaydet()
	var toplanan: Array[String] = kayit.toplanan_gorevler.duplicate()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.sayac("tam_kalkan") == 120, "sayaç kalıcı olmalı, %d" % yeni.sayac("tam_kalkan"))
	dogrula(yeni.sayac("mavi_ok") == 3, "mavi ok sayacı kalıcı olmalı, %d" % yeni.sayac("mavi_ok"))
	dogrula(yeni.toplanan_gorevler == toplanan, "toplananlar kalıcı olmalı, %s" % [yeni.toplanan_gorevler])
	dogrula(yeni.mavi_ok == 16, "toplanan ödül de kalıcı olmalı (10+6=16), %d" % yeni.mavi_ok)
	dogrula(not yeni.gorev_toplanabilir("GOREV_KALKAN_2"), "toplanmış görev yeniden toplanabilir olmamalı")

	var bozuk := ConfigFile.new()
	bozuk.set_value("gorevler", "sayaclar", 5)
	bozuk.set_value("gorevler", "toplanan", "YOK")
	bozuk.save(TEST_YOLU)
	yeni.yukle()
	dogrula(yeni.gorev_sayaclari.is_empty() or yeni.sayac("skor_tek") == 0, "bozuk sayaçlar yok sayılmalı")
	dogrula(yeni.toplanan_gorevler.is_empty(), "bozuk toplanan listesi yok sayılmalı")
	yeni.free()
	_dosyayi_sil()


# Ekonomi (PLAN.md §41): yeni fiyatlar ve yalnızca başarımla açılan "patron" kalkanı.
func test_fiyatlar_ve_patron_skini() -> void:
	dogrula(CekirdekCizim.fiyat("nova") == 60, "çekirdek nova 60 olmalı, %d" % CekirdekCizim.fiyat("nova"))
	dogrula(CekirdekCizim.fiyat("kalp") == 15, "çekirdek kalp 15 olmalı, %d" % CekirdekCizim.fiyat("kalp"))
	dogrula(CekirdekCizim.fiyat("reaktor") == 45, "çekirdek reaktör 45 olmalı, %d" % CekirdekCizim.fiyat("reaktor"))
	dogrula(CekirdekCizim.fiyat("inci") == 5, "çekirdek inci 5 olmalı, %d" % CekirdekCizim.fiyat("inci"))
	dogrula(KalkanCizim.fiyat("alev") == 12, "kalkan alev 12 olmalı, %d" % KalkanCizim.fiyat("alev"))
	dogrula(KalkanCizim.fiyat("hilal") == 50, "kalkan hilal 50 olmalı, %d" % KalkanCizim.fiyat("hilal"))
	dogrula(KalkanCizim.fiyat("tel") == 5, "kalkan tel 5 olmalı, %d" % KalkanCizim.fiyat("tel"))
	dogrula(OkCizim.fiyat("glitch") == 40, "ok glitch 40 olmalı, %d" % OkCizim.fiyat("glitch"))
	dogrula(OkCizim.fiyat("alev") == 10, "ok alev 10 olmalı, %d" % OkCizim.fiyat("alev"))
	dogrula(OkCizim.fiyat("kristal") == 12, "ok kristal 12 olmalı, %d" % OkCizim.fiyat("kristal"))
	dogrula(OkCizim.fiyat("diken") == 30, "ok diken 30 olmalı, %d" % OkCizim.fiyat("diken"))
	dogrula(OkCizim.fiyat("igne") == 5, "ok iğne 5 olmalı, %d" % OkCizim.fiyat("igne"))
	dogrula("patron" in KalkanCizim.SIRA, "patron kalkanı SIRA'da olmalı")
	dogrula(KalkanCizim.fiyat("patron") < 0, "patron kalkanı satılmaz (fiyat negatif), %d" % KalkanCizim.fiyat("patron"))

	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("gorev_topla"):
		dogrula(false, "Kayit.gorev_topla() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.mavi_ok = 500
	var once: Array[String] = kayit.acik_kalkanlar.duplicate()
	dogrula(not kayit.skin_satin_al("kalkan", "patron", -1), "patron kalkanı satın alınamamalı")
	dogrula(kayit.acik_kalkanlar == once, "satın alma denemesi açık listeyi değiştirmemeli")
	dogrula(kayit.mavi_ok == 500, "satın alma denemesi mavi ok harcamamalı, %d" % kayit.mavi_ok)
	dogrula(not kayit.skin_acik("kalkan", "patron"), "patron kalkanı başarımsız açık olmamalı")
	for ad: String in BOSS_ADLARI:
		kayit.sayac_en_az("boss_" + ad, 1)
	dogrula(kayit.gorev_topla("BASARIM_PATRON"), "Kimmiş Patron toplanabilmeli")
	dogrula(kayit.skin_acik("kalkan", "patron"), "toplanınca patron kalkanı açık olmalı")
	kayit.kalkan_skin_sec("patron")
	dogrula(kayit.kalkan_skin == "patron", "açıldıktan sonra patron kalkanı seçilebilmeli, %s" % kayit.kalkan_skin)
	kayit.free()
	_dosyayi_sil()

# --- Ma�aza e�yalar� (PLAN.md �43) ---

func test_esya_al_ve_harca() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("esya_al") or not kayit.has_method("esya_harca") or not kayit.has_method("esya_sayisi"):
		dogrula(false, "Kayit.esya_al / esya_harca / esya_sayisi yok")
		kayit.free()
		_dosyayi_sil()
		return
	dogrula(kayit.esya_sayisi("SAVURMA") == 0, "ba�ta stok 0 olmal�")
	kayit.mavi_ok = 5
	dogrula(not kayit.esya_al("SAVURMA"), "5 mavi okla 6'l�k e�ya al�namamal�")
	dogrula(kayit.mavi_ok == 5, "ba�ar�s�z al�m bakiyeyi d���rmemeli, %d" % kayit.mavi_ok)
	dogrula(kayit.esya_sayisi("SAVURMA") == 0, "ba�ar�s�z al�m sto�u art�rmamal�")
	kayit.mavi_ok = 10
	dogrula(kayit.esya_al("SAVURMA"), "10 mavi okla 6'l�k e�ya al�nmal�")
	dogrula(kayit.mavi_ok == 4, "6 harcan�p 4 kalmal�, %d" % kayit.mavi_ok)
	dogrula(kayit.esya_sayisi("SAVURMA") == 1, "stok 1 olmal�, %d" % kayit.esya_sayisi("SAVURMA"))
	# AZAMI_STOK (9) s�n�r�nda al�m yok.
	kayit.esya_stok["MAVI_SANS"] = 9
	kayit.mavi_ok = 100
	dogrula(not kayit.esya_al("MAVI_SANS"), "stok 9 iken al�m olmamal�")
	dogrula(kayit.esya_sayisi("MAVI_SANS") == 9 and kayit.mavi_ok == 100, "s�n�rda bakiye ve stok de�i�memeli")
	dogrula(not kayit.esya_al("OLMAYAN"), "bilinmeyen e�ya al�namamal�")
	# Harcama: 1 -> 0 true, 0'da false.
	dogrula(kayit.esya_harca("SAVURMA"), "stok varken harcama true d�nmeli")
	dogrula(kayit.esya_sayisi("SAVURMA") == 0, "harcama sto�u 0'a indirmeli")
	dogrula(not kayit.esya_harca("SAVURMA"), "stok 0'da harcama false d�nmeli")
	kayit.free()
	_dosyayi_sil()


func test_esya_stok_kaydedilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("esya_al"):
		dogrula(false, "Kayit.esya_al() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.mavi_ok = 20
	kayit.esya_al("MAVI_SANS")
	kayit.esya_al("MAVI_SANS")
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.esya_sayisi("MAVI_SANS") == 2, "MAVI_SANS sto�u kal�c� olmal�, %d" % yeni.esya_sayisi("MAVI_SANS"))
	dogrula(yeni.esya_sayisi("SAVURMA") == 0, "al�nmayan e�ya 0 olmal�")
	# Bozuk de�erler 0 say�l�r; ge�erli olan korunur.
	var dosya := ConfigFile.new()
	dosya.set_value("esyalar", "stok", {"MAVI_SANS": -3, "XYZ": "x", "SAVURMA": 4, 5: 2})
	dosya.save(TEST_YOLU)
	var bozuk = _yeni_kayit()
	bozuk.yukle()
	dogrula(bozuk.esya_sayisi("MAVI_SANS") == 0, "negatif stok 0 say�lmal�, %d" % bozuk.esya_sayisi("MAVI_SANS"))
	dogrula(bozuk.esya_sayisi("XYZ") == 0, "metin stok 0 say�lmal�, %d" % bozuk.esya_sayisi("XYZ"))
	dogrula(bozuk.esya_sayisi("SAVURMA") == 4, "ge�erli stok korunmal�, %d" % bozuk.esya_sayisi("SAVURMA"))
	bozuk.free()
	yeni.free()
	_dosyayi_sil()


# --- Ödül çubuğu (PLAN.md §44) ---

func test_cubuk_ekle_carpan_ve_mavi_ok() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("cubuk_ekle"):
		dogrula(false, "Kayit.cubuk_ekle() yok")
		kayit.free()
		_dosyayi_sil()
		return
	var h: Dictionary = kayit.cubuk_ekle(30, false, 2)
	dogrula(int(h["eklenen"]) == 60, "çarpanlı eklenen 60 olmalı, %d" % int(h["eklenen"]))
	dogrula(kayit.mavi_ok == 2, "20+25 dolunca 2 mavi ok gelmeli, %d" % kayit.mavi_ok)
	dogrula(kayit.cubuk_dolum == 15 and kayit.cubuk_sayisi == 2,
		"15 blok / 3. çubuk olmalı: %d, %d" % [kayit.cubuk_dolum, kayit.cubuk_sayisi])
	dogrula(bool(h["gunun_ilki"]), "çarpan > 1 ise günün ilki bayrağı açık olmalı")
	dogrula(not bool(h["rekor_ikramiyesi"]), "rekor ikramiyesi bayrağı kapalı olmalı")
	dogrula(int(h["onceki_dolum"]) == 0 and int(h["onceki_hedef"]) == 20,
		"önceki durum 0/20 olmalı: %d, %d" % [int(h["onceki_dolum"]), int(h["onceki_hedef"])])
	dogrula(kayit.sayac("mavi_ok") == 0, "çubuktan gelen ok görev sayacını artırmamalı, %d" % kayit.sayac("mavi_ok"))
	kayit.free()
	_dosyayi_sil()


func test_gunun_ilki_isaretlenir_ve_kalici() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("gunun_ilki_mi") or not kayit.has_method("gunu_isaretle"):
		dogrula(false, "Kayit.gunun_ilki_mi / gunu_isaretle yok")
		kayit.free()
		_dosyayi_sil()
		return
	dogrula(kayit.gunun_ilki_mi("2026-12-12"), "ilk gün true olmalı")
	kayit.gunu_isaretle("2026-12-12")
	dogrula(not kayit.gunun_ilki_mi("2026-12-12"), "işaretlenen gün false olmalı")
	dogrula(kayit.gunun_ilki_mi("2026-12-13"), "başka gün true olmalı")
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(not yeni.gunun_ilki_mi("2026-12-12"), "gün işareti kalıcı olmalı")
	yeni.free()
	_dosyayi_sil()


func test_rekor_ikramiyesi_eklenir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("cubuk_ekle"):
		dogrula(false, "Kayit.cubuk_ekle() yok")
		kayit.free()
		_dosyayi_sil()
		return
	var h: Dictionary = kayit.cubuk_ekle(0, true)
	dogrula(int(h["eklenen"]) == 10, "rekor ikramiyesi 10 blok eklemeli, %d" % int(h["eklenen"]))
	dogrula(kayit.cubuk_dolum == 10, "çubuk 10 dolmalı, %d" % kayit.cubuk_dolum)
	dogrula(bool(h["rekor_ikramiyesi"]), "rekor ikramiyesi bayrağı true olmalı")
	dogrula(kayit.mavi_ok == 0, "dolmayan çubuk mavi ok vermemeli, %d" % kayit.mavi_ok)
	kayit.free()
	_dosyayi_sil()


func test_cubuk_kaydedilip_yuklenir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("cubuk_ekle"):
		dogrula(false, "Kayit.cubuk_ekle() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.cubuk_ekle(10, false)
	kayit.gunu_isaretle("2026-12-12")
	kayit.magaza_gorulen_bakiye = 7
	kayit.kaydet()
	kayit.free()

	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.cubuk_dolum == 10, "dolum kalıcı olmalı, %d" % yeni.cubuk_dolum)
	dogrula(yeni.cubuk_sayisi == 0, "sayı kalıcı olmalı, %d" % yeni.cubuk_sayisi)
	dogrula(yeni.cubuk_son_gun == "2026-12-12", "gün kalıcı olmalı, '%s'" % yeni.cubuk_son_gun)
	dogrula(yeni.magaza_gorulen_bakiye == 7, "görülen bakiye kalıcı olmalı, %d" % yeni.magaza_gorulen_bakiye)
	var durum: Dictionary = yeni.cubuk_durumu()
	dogrula(int(durum["dolum"]) == 10 and int(durum["sayi"]) == 0 and int(durum["hedef"]) == 20,
		"çubuk durumu 10/20 dönmeli: %s" % [durum])
	yeni.free()

	# Bozuk türler varsayılana döner; taşan dolum hedefin bir eksiğine kırpılır.
	var dosya := ConfigFile.new()
	dosya.set_value("cubuk", "dolum", "x")
	dosya.set_value("cubuk", "sayi", -5)
	dosya.set_value("cubuk", "son_gun", 3)
	dosya.set_value("magaza", "gorulen_bakiye", -2)
	dosya.save(TEST_YOLU)
	var bozuk = _yeni_kayit()
	bozuk.yukle()
	dogrula(bozuk.cubuk_dolum == 0 and bozuk.cubuk_sayisi == 0 and bozuk.cubuk_son_gun == ""
		and bozuk.magaza_gorulen_bakiye == 0, "bozuk çubuk değerleri varsayılana dönmeli: %d, %d, '%s', %d"
		% [bozuk.cubuk_dolum, bozuk.cubuk_sayisi, bozuk.cubuk_son_gun, bozuk.magaza_gorulen_bakiye])
	dosya = ConfigFile.new()
	dosya.set_value("cubuk", "dolum", 999)
	dosya.set_value("cubuk", "sayi", 1)
	dosya.save(TEST_YOLU)
	bozuk.yukle()
	dogrula(bozuk.cubuk_dolum == 24, "taşan dolum hedef-1 (24) olmalı, %d" % bozuk.cubuk_dolum)
	bozuk.free()
	_dosyayi_sil()


func test_rekoru_sifirla_cubuga_dokunmaz() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("cubuk_ekle"):
		dogrula(false, "Kayit.cubuk_ekle() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.cubuk_ekle(10, false)
	kayit.rekor = 100
	kayit.rekoru_sifirla()
	dogrula(kayit.cubuk_dolum == 10 and kayit.cubuk_sayisi == 0,
		"rekoru_sifirla çubuğa dokunmamalı: %d, %d" % [kayit.cubuk_dolum, kayit.cubuk_sayisi])
	kayit.free()
	_dosyayi_sil()


# --- Mağaza noktası ve satın alma gösterisi (PLAN.md §44) ---

func test_alinabilir_var_uc_kategoride() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("alinabilir_var"):
		dogrula(false, "Kayit.alinabilir_var() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.mavi_ok = 0
	dogrula(not kayit.alinabilir_var(), "0 bakiyede alınabilir skin olmamalı")
	kayit.mavi_ok = 5
	dogrula(kayit.alinabilir_var(), "5 okla inci/tel/iğne alınabilir")
	kayit.mavi_ok = 3
	dogrula(not kayit.alinabilir_var(), "3 ok en ucuz skinlere yetmez")
	kayit.mavi_ok = 11
	dogrula(kayit.alinabilir_var(), "11 okla 10'luk alev oku alınabilir")
	# Her şey açıksa (patron hariç) nokta yanmaz; fiyatı negatif patron sayılmaz.
	kayit.mavi_ok = 1000
	kayit.acik_skinler.assign(["kristal", "inci", "kalp", "alev", "reaktor", "nova", "hilal"])
	kayit.acik_oklar.assign(["kalp", "igne", "su", "sonik", "glitch", "karadelik", "gunes", "diken",
		"alev", "kristal", "reaktor", "nova", "hilal"])
	kayit.acik_kalkanlar.assign(["kalp", "tel", "alev", "kristal", "reaktor", "nova", "hilal"])
	dogrula(not kayit.alinabilir_var(), "yalnız patron kalınca nokta yanmamalı")
	kayit.free()
	_dosyayi_sil()


func test_magaza_goruldu_noktayi_sondurur() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not kayit.has_method("magaza_goruldu"):
		dogrula(false, "Kayit.magaza_goruldu() yok")
		kayit.free()
		_dosyayi_sil()
		return
	kayit.mavi_ok = 5
	kayit.magaza_gorulen_bakiye = 0
	dogrula(kayit.mavi_ok > kayit.magaza_gorulen_bakiye, "mağaza görülmeden nokta koşulu doğru olmalı")
	kayit.magaza_goruldu()
	dogrula(kayit.magaza_gorulen_bakiye == 5, "görülen bakiye 5'e eşitlenmeli, %d" % kayit.magaza_gorulen_bakiye)
	dogrula(not (kayit.mavi_ok > kayit.magaza_gorulen_bakiye), "mağaza görülünce nokta sönmeli")
	kayit.mavi_ok = 6
	dogrula(kayit.mavi_ok > kayit.magaza_gorulen_bakiye, "bakiye artınca nokta yeniden yanmalı")
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.magaza_gorulen_bakiye == 5, "görülen bakiye kalıcı olmalı, %d" % yeni.magaza_gorulen_bakiye)
	yeni.free()
	_dosyayi_sil()


# Eski kayıttaki çaylak id'leri yeni ilk kademe id'lerine taşınır; ödül ikinci kez alınamaz.
func test_eski_caylak_toplananlari_tasinir() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("gorevler", "toplanan", ["CAYLAK_BLOK", "GOREV_ADIM_1", "CAYLAK_YON", "CAYLAK_SKOR_75"])
	dosya.set_value("oyun", "rekor", 80)
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.mavi_ok = 0
	kayit.yukle()
	dogrula(kayit.toplanan_gorevler.has("GOREV_ADIM_1"), "CAYLAK_BLOK GOREV_ADIM_1'e taşınmalı: %s" % [kayit.toplanan_gorevler])
	dogrula(kayit.toplanan_gorevler.has("GOREV_YON"), "CAYLAK_YON GOREV_YON'a taşınmalı")
	dogrula(kayit.toplanan_gorevler.has("GOREV_SKORK_2"), "CAYLAK_SKOR_75 GOREV_SKORK_2'ye taşınmalı")
	dogrula(not kayit.toplanan_gorevler.has("CAYLAK_BLOK"), "eski id listede kalmamalı: %s" % [kayit.toplanan_gorevler])
	dogrula(kayit.toplanan_gorevler.count("GOREV_ADIM_1") == 1, "taşınan id yinelenmemeli: %s" % [kayit.toplanan_gorevler])
	dogrula(not kayit.gorev_topla("GOREV_ADIM_1"), "taşınan görevin ödülü ikinci kez alınamamalı")
	dogrula(kayit.mavi_ok == 0, "ikinci toplama bakiyeyi değiştirmemeli, %d" % kayit.mavi_ok)
	kayit.free()
	_dosyayi_sil()


# Satın alma sayacı yalnızca gerçek alımda artar (açık skini yeniden takmak sayılmaz).
func test_satin_alma_sayaci_gercek_alimda_artar() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.mavi_ok = 100
	kayit.gorev_sayaclari = {"satin_alma": 1}
	dogrula(kayit.skin_satin_al("ok", "su", 30), "kilitli ok satın alınabilmeli")
	dogrula(kayit.sayac("satin_alma") == 2, "gerçek alım sayacı 2 yapmalı, %d" % kayit.sayac("satin_alma"))
	dogrula(kayit.skin_satin_al("ok", "su", 30), "açık skini seçmek true dönmeli")
	dogrula(kayit.sayac("satin_alma") == 2, "takmak sayılmamalı, %d" % kayit.sayac("satin_alma"))
	dogrula(kayit.esya_al("MAVI_SANS"), "eşya alınabilmeli")
	dogrula(kayit.sayac("satin_alma") == 3, "eşya alımı da sayılmalı, %d" % kayit.sayac("satin_alma"))
	kayit.free()
	_dosyayi_sil()


# Eski kayıtta rekor ≥ 75 ise kolay skor görevleri toplanabilir görünür (geriye dönük).
func test_eski_kayitta_kolay_skor_gorunur() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("oyun", "rekor", 80)
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(Gorevler.tamam_mi("GOREV_SKORK_1", kayit.gorev_sayaclari), "rekor 80 ile 30 hedefi tamam olmalı")
	dogrula(Gorevler.tamam_mi("GOREV_SKORK_2", kayit.gorev_sayaclari), "rekor 80 ile 75 hedefi tamam olmalı")
	dogrula(kayit.gorev_toplanabilir("GOREV_SKORK_1"), "kolay skor ödülü toplanabilir görünmeli")
	kayit.free()
	_dosyayi_sil()


# Eski kayıtta görülen saldırılar saldiri_cesit sayacına geriye dönük yazılır (PLAN.md §44).
func test_eski_kayitta_saldiri_cesit_geriye_donuk() -> void:
	_dosyayi_sil()
	var dosya := ConfigFile.new()
	dosya.set_value("bolumler", "gorulen", {"YAGMUR": 1, "KISKAC": 2, "PINGPONG": 1})
	dosya.save(TEST_YOLU)
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	kayit.yukle()
	dogrula(kayit.gorulen_saldiri_sayisi() == 3, "görülen saldırı sayısı 3 olmalı, %d" % kayit.gorulen_saldiri_sayisi())
	dogrula(kayit.sayac("saldiri_cesit") == 3, "saldiri_cesit geriye dönük 3 olmalı, %d" % kayit.sayac("saldiri_cesit"))
	dogrula(Gorevler.tamam_mi("GOREV_SALDIRI_2", kayit.gorev_sayaclari), "3 saldırıyla GOREV_SALDIRI_2 tamam olmalı")
	dogrula(not Gorevler.tamam_mi("GOREV_SALDIRI_3", kayit.gorev_sayaclari), "3 saldırıyla GOREV_SALDIRI_3 bitmemeli")
	kayit.free()
	_dosyayi_sil()


# 1000 seri görevi (GOREV_SERI_7) toplanınca Katana kalkanı açılır; mağazada satılmaz (§48 B).
func test_katana_bin_seride_acilir() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	dogrula(KalkanCizim.gorev_skini_mi("katana"), "katana kalkanı satılmamalı")
	kayit.gorev_sayaclari["seri_tek"] = 999
	dogrula(not kayit.gorev_toplanabilir("GOREV_SERI_7"), "999 seride İmkânsız bitmemeli")
	kayit.gorev_sayaclari["seri_tek"] = 1000
	dogrula(not kayit.skin_acik("kalkan", "katana"), "toplanmadan katana açık olmamalı")
	dogrula(kayit.gorev_topla("GOREV_SERI_7"), "İmkânsız toplanabilmeli")
	dogrula(kayit.skin_acik("kalkan", "katana"), "toplanınca katana kalkanı açık olmalı")
	kayit.free()
	_dosyayi_sil()


func test_titresim_varsayilan_ve_kayit() -> void:
	_dosyayi_sil()
	var kayit = _yeni_kayit()
	if kayit == null:
		return
	if not "titresim" in kayit:
		dogrula(false, "Kayit.titresim alanı yok")
		kayit.free()
		return
	kayit.yukle()
	dogrula(kayit.titresim == true, "titreşim varsayılan açık olmalı")
	kayit.titresim = false
	kayit.kaydet()
	kayit.free()
	var yeni = _yeni_kayit()
	yeni.yukle()
	dogrula(yeni.titresim == false, "titreşim kapalı kaydı korunmalı")
	yeni.free()
	_dosyayi_sil()

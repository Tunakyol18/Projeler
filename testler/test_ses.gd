extends TestTemel

const BETIK := "res://autoload/ses.gd"


func _ses_betigi() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


# Ağaçta çalışan bir Ses örneği (_ready oynatıcıları kurar). Testten sonra free() edilmeli.
func _agacta_ses() -> Node:
	var ses = ornek_olustur(BETIK)
	if ses == null:
		return null
	Engine.get_main_loop().root.add_child(ses)
	ses.acik_ayarla(true)
	ses.duzey_ayarla(1.0)
	ses.cekirdek_sec("kristal")
	ses.ok_skin_sec("kalp")
	return ses


func _dinle(ses: Node) -> Array:
	var calinanlar := []
	ses.calindi.connect(func(ad: String): calinanlar.append(ad))
	return calinanlar


func test_dosya_yolu() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.dosya_yolu("neon", "nota_64") == "res://sesler/neon/nota_64.ogg", "dosya yolu sesler/<stil>/<ad>.ogg olmalı")


func test_blok_melodiyi_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi()
	ses.blok()
	ses.blok()
	dogrula(calinanlar == ["kristal_arka_1", "nota_64", "nota_62"], "koşu başı çekirdek arka planı, sonra melodi; %s geldi" % [calinanlar])
	ses.free()


func test_saldiri_degisince_akor_ve_pad() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi()
	ses.saldiri_degisti()
	ses.an_cal("hak")
	dogrula(calinanlar == ["kristal_arka_1", "hak_f"], "yeni saldırıda çekirdek kesilmez, an F akoruyla çalınır; %s geldi" % [calinanlar])
	ses.free()


func test_kapaliyken_pad_sessiz_acilinca_doner() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.kosu_basladi()
	ses.saldiri_degisti()
	var calinanlar := _dinle(ses)
	ses.acik_ayarla(false)
	ses.blok()
	ses.an_cal("olum")
	dogrula(calinanlar.is_empty(), "kapalıyken hiçbir şey çalmamalı, %s çaldı" % [calinanlar])
	dogrula(not ses.pad_caliyor(), "kapalıyken pad durmalı")
	ses.acik_ayarla(true)
	dogrula(calinanlar == ["kristal_arka_1"], "açılınca çekirdek arka planı dönmeli, %s geldi" % [calinanlar])
	dogrula(ses.pad_caliyor(), "açılınca pad çalmalı")
	ses.free()


func test_havuz_dolunca_pad_kesilmez() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.kosu_basladi()
	for i in 20:
		ses.blok()
	dogrula(ses.pad_caliyor(), "20 blok sonra da pad çalmalı")
	dogrula(ses.nota_oynatici_sayisi() == ses.NOTA_HAVUZU, "nota havuzu büyümemeli")
	ses.free()


func test_cekirdek_stili_ve_ok_klasoru() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.cekirdek_sec("hilal")
	dogrula(ses.stil == "fiziksel", "hilal fiziksel ses dünyası olmalı")
	ses.cekirdek_sec("kus")
	dogrula(ses.cekirdek == "hilal", "bilinmeyen çekirdek yok sayılmalı")
	ses.kosu_basladi()
	ses.an_cal("hak")
	dogrula(ses.son_dosya().begins_with("res://sesler/fiziksel/"), "fiziksel klasöründen çalmalı: " + ses.son_dosya())
	ses.free()


func test_pad_sustur_ve_menu_kisik() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.menu_modu(true)
	ses.pad_baslat()
	dogrula(ses.pad_caliyor(), "menüde pad çalmalı")
	dogrula(ses.pad_seviyesi() < 1.0, "menüde pad daha kısık olmalı")
	ses.menu_modu(false)
	ses.pad_sustur(0.0)
	dogrula(not ses.pad_caliyor(), "sönme süresi 0 iken pad hemen durmalı")
	ses.free()


func test_ana_kanalda_sikistirici() -> void:
	# Yeni 5-bus düzeninde Master üzerinde yalnızca -1 dB HardLimiter güvenlik ağı vardır;
	# Music -> MusicDuck -> Master, SFX -> Master, UI -> Master yönlendirmesi doğrulanır.
	var etki := AudioServer.get_bus_effect(0, 0) if AudioServer.get_bus_effect_count(0) > 0 else null
	dogrula(etki is AudioEffectHardLimiter, "Master kanalında AudioEffectHardLimiter olmalı")
	dogrula(AudioServer.get_bus_send(AudioServer.get_bus_index(&"Music")) == &"MusicDuck", "Music -> MusicDuck olmalı")
	dogrula(AudioServer.get_bus_send(AudioServer.get_bus_index(&"MusicDuck")) == &"Master", "MusicDuck -> Master olmalı")
	dogrula(AudioServer.get_bus_send(AudioServer.get_bus_index(&"SFX")) == &"Master", "SFX -> Master olmalı")
	dogrula(AudioServer.get_bus_send(AudioServer.get_bus_index(&"UI")) == &"Master", "UI -> Master olmalı")


func test_bos_oynatici_secilir() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, false, true, false], 0) == 1, "ilk boştaki (1) seçilmeli")
	dogrula(s.oynatici_sec([false, false, false, false], 2) == 0, "hepsi boşsa 0 seçilmeli")


func test_hepsi_doluysa_en_eskisi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, true, true, true], 2) == 2, "hepsi doluysa en eski (2) kesilmeli")


func test_ses_duzeyi_hesabi() -> void:
	var s = _ses_betigi()
	if s == null or not s.has_method("hacim_hesapla"):
		dogrula(false, "Ses.hacim_hesapla() yok")
		return
	dogrula(is_equal_approx(s.hacim_hesapla(-8.0, 1.0), -8.0), "tam düzeyde sesin kendi hacmi")
	dogrula(absf(s.hacim_hesapla(0.0, 0.5) - linear_to_db(0.25)) < 0.01, "yarım düzey ≈ −12 dB (karesi)")
	dogrula(s.hacim_hesapla(0.0, 0.0) <= -60.0, "sıfır düzeyde duyulmamalı")


func test_perde_oynamasi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	if not s.has_method("perde_sec"):
		dogrula(false, "Ses.perde_sec() yok")
		return
	dogrula(is_equal_approx(s.perde_sec(1.0, 0.1, 0.0), 0.9), "en düşük perde 0,9 olmalı")
	dogrula(is_equal_approx(s.perde_sec(1.0, 0.1, 1.0), 1.1), "en yüksek perde 1,1 olmalı")
	dogrula(is_equal_approx(s.perde_sec(1.5, 0.0, 0.7), 1.5), "oynama yoksa perde sabit kalmalı")


# Kullanıcı (2026-12-07): Ayarlar'dan arkadaki tını (pad) kapatılabilir; notalar çalmaya devam eder.
func test_arka_tini_kapaliyken_nota_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.arka_tini_ayarla(false)
	ses.kosu_basladi()
	ses.blok()
	dogrula(calinanlar == ["nota_64"], "arka tını kapalıyken yalnızca nota çalmalı, %s geldi" % [calinanlar])
	dogrula(not ses.pad_caliyor(), "arka tını kapalıyken pad çalmamalı")
	ses.arka_tini_ayarla(true)
	dogrula(calinanlar == ["nota_64", "kristal_arka_1"], "açılınca arka plan geri gelmeli, %s geldi" % [calinanlar])
	ses.arka_tini_ayarla(false)
	dogrula(not ses.pad_caliyor(), "kapatınca pad hemen durmalı")
	ses.free()


# Kullanıcı (2026-12-07): menüdeki demo oklarının notaları da pad gibi kısık çalar.
func test_menude_notalar_kisik() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.menu_modu(true)
	ses.blok()
	var menu_db: float = ses.son_nota_db()
	ses.menu_modu(false)
	ses.blok()
	var oyun_db: float = ses.son_nota_db()
	dogrula(menu_db < oyun_db - 1.0, "menüde nota daha kısık olmalı: menü %.1f dB, oyun %.1f dB" % [menu_db, oyun_db])
	ses.free()


# Akordan bağımsız anlar (tık, bölüm sonu, geçiş) cal() ile çalar; bilinmeyen ad sessiz geçer.
func test_tekil_anlar_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.cal("tik")
	ses.cal("bolum_sonu")
	ses.cal("gecis")
	ses.cal("yok_boyle_ses")
	dogrula(calinanlar == ["tik", "bolum_sonu", "gecis"], "tekil anlar çalmalı, %s geldi" % [calinanlar])
	ses.free()



# PLAN.md §21: hız kademesi arttıkça pad aynı akorun sertleşen döngüsüne geçer.
func test_pad_adi_kademeye_gore() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.pad_adi("am", 1) == "pad_am", "1. kademe bugünkü pad olmalı")
	dogrula(s.pad_adi("f", 3) == "pad_f_3", "3. kademe pad_f_3 olmalı, %s geldi" % s.pad_adi("f", 3))
	dogrula(s.pad_adi("g", 9) == "pad_g_4", "kademe 4'e kırpılmalı")
	dogrula(s.pad_adi("c", 0) == "pad_c", "kademe 1'e kırpılmalı")


func test_kademe_degisince_pad_gecer() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi()
	ses.hiz_kademesi(1)
	ses.hiz_kademesi(2)
	ses.hiz_kademesi(2)
	ses.saldiri_degisti()
	ses.hiz_kademesi(4)
	dogrula(calinanlar == ["kristal_arka_1", "kristal_arka_2", "kristal_arka_4"],
			"kademe aynı çekirdeğin katmanını seçmeli, aynı kademe ve saldırı tekrar başlatmamalı; %s geldi" % [calinanlar])
	ses.free()


func test_kosu_kademeyle_baslar_menu_sakinler() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi(3)
	ses.menu_modu(true)
	ses.pad_baslat()
	dogrula(calinanlar == ["kristal_arka_3", "kristal_arka_1"], "bölüm 3. kademeden başlar, menüde sakin katmana döner; %s geldi" % [calinanlar])
	dogrula(ses.kademe == 1, "menüde kademe 1 olmalı")
	ses.free()


func test_pad_susukken_kademe_yalnizca_hatirlanir() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.hiz_kademesi(3)
	dogrula(calinanlar.is_empty(), "pad istenmemişken kademe pad başlatmamalı, %s geldi" % [calinanlar])
	ses.pad_baslat()
	dogrula(calinanlar == ["kristal_arka_3"], "sonra açılan arka plan hatırlanan kademede olmalı, %s geldi" % [calinanlar])
	ses.free()


# Bitiş döngüsü (Yağmurda Düşüş: 112 vuruş/dk, 24 vuruş = 8 ölçü × 3/4 ≈ 12,857 sn) ve Ses API'si.
func test_kaybetme_dongusu_uzunlugu() -> void:
	var muzik = load("res://scriptler/muzik.gd")
	if not "KAYBETME_TEMPO" in muzik or not "KAYBETME_VURUS" in muzik:
		dogrula(false, "Muzik.KAYBETME_TEMPO / KAYBETME_VURUS yok")
		return
	var beklenen: float = float(muzik.KAYBETME_VURUS) * 60.0 / muzik.KAYBETME_TEMPO
	for stil in ["neon", "fiziksel"]:
		var yol := "res://sesler/%s/kaybetme_dongusu.ogg" % stil
		if not ResourceLoader.exists(yol):
			dogrula(false, "kaybetme_dongusu.ogg yok: " + yol)
			continue
		var akis: AudioStream = load(yol)
		dogrula(akis != null and absf(akis.get_length() - beklenen) < 0.01,
			"%s kaybetme_dongusu uzunluğu %.3f sn olmalı, %.3f geldi" % [stil, beklenen, akis.get_length() if akis else -1.0])


func test_kaybetme_calar_ve_susar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("kaybetme_baslat"):
		dogrula(false, "Ses.kaybetme_baslat() yok")
		ses.free()
		return
	var calinanlar := _dinle(ses)
	ses.kaybetme_baslat()
	dogrula(calinanlar == ["kaybetme_dongusu"] and ses.kaybetme_caliyor(), "kaybetme_baslat döngüyü çalmalı, %s" % [calinanlar])
	ses.kaybetme_baslat()
	dogrula(calinanlar == ["kaybetme_dongusu"], "ikinci kaybetme_baslat yeni kayıt eklememeli")
	ses.arka_tini_ayarla(false)
	dogrula(ses.kaybetme_caliyor(), "arka_tini kapanınca Ant durmamalı")
	ses.cekirdek_sec("reaktor")
	dogrula(ses.kaybetme_caliyor(), "çekirdek değişince Ant yeni stille sürmeli")
	ses.kaybetme_sustur(0.0)
	dogrula(not ses.kaybetme_caliyor(), "kaybetme_sustur(0) hemen durdurmalı")
	ses.free()


func test_kaybetme_ses_kapaliyken() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("kaybetme_baslat"):
		dogrula(false, "Ses.kaybetme_baslat() yok")
		ses.free()
		return
	var calinanlar := _dinle(ses)
	ses.acik_ayarla(false)
	ses.kaybetme_baslat()
	dogrula(calinanlar.is_empty() and not ses.kaybetme_caliyor(), "ses kapalıyken Ant çalmamalı")
	ses.acik_ayarla(true)
	dogrula(calinanlar == ["kaybetme_dongusu"] and ses.kaybetme_caliyor(), "ses açılınca istenmiş Ant geri başlamalı, %s" % [calinanlar])
	ses.kaybetme_sustur(0.0)
	ses.free()


# PLAN.md §25: menüde pad çok kısık (-22 dB), demo notaları ayrı sabitle (-8 dB) kısık.
func test_menude_pad_cok_kisik() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.menu_modu(true)
	dogrula(is_equal_approx(ses.pad_seviyesi(), db_to_linear(-22.0)),
		"menüde pad düzeyi -22 dB olmalı, %.4f geldi" % ses.pad_seviyesi())
	ses.free()


func test_menude_notalar_ayri_kisik() -> void:
	var s = _ses_betigi()
	var ses = _agacta_ses()
	if s == null or ses == null:
		return
	ses.menu_modu(true)
	ses.blok()
	var beklenen_menu: float = s.hacim_hesapla(-8.0, ses.duzey)
	dogrula(is_equal_approx(ses.son_nota_db(), beklenen_menu),
		"menüde notalar -8 dB kısık olmalı: %.2f beklenen, %.2f geldi" % [beklenen_menu, ses.son_nota_db()])
	ses.menu_modu(false)
	ses.blok()
	var beklenen_oyun: float = s.hacim_hesapla(0.0, ses.duzey)
	dogrula(is_equal_approx(ses.son_nota_db(), beklenen_oyun),
		"oyunda notalar tam düzeyde olmalı: %.2f beklenen, %.2f geldi" % [beklenen_oyun, ses.son_nota_db()])
	ses.free()


func test_nota_adi_kademeye_gore() -> void:
	var s = _ses_betigi()
	if s == null or not s.has_method("nota_adi"):
		dogrula(false, "Ses.nota_adi() yok")
		return
	dogrula(s.nota_adi(64, 1) == "nota_64", "1. kademe nota_64 olmalı")
	dogrula(s.nota_adi(64, 2) == "nota_64_2", "2. kademe nota_64_2 olmalı")
	dogrula(s.nota_adi(64, 4) == "nota_64_4", "4. kademe nota_64_4 olmalı")
	dogrula(s.nota_adi(64, 9) == "nota_64_4", "üst sınır 4'e kırpılmalı")


func test_blok_kademe_notasi_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi(3)
	ses.blok()
	dogrula(calinanlar == ["kristal_arka_3", "nota_64_3"], "3. kademede blok nota_64_3 çalmalı, %s geldi" % [calinanlar])
	calinanlar.clear()
	ses.menu_modu(true)
	ses.blok()
	dogrula(calinanlar.has("nota_62") and not calinanlar.has("nota_62_3"), "menüde kademe 1'e inip sakin nota_62 çalmalı, %s geldi" % [calinanlar])
	ses.free()


func test_dinamik_bitis_muzigi_ve_stil_gecisi() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("bitis_dosya_adi"):
		dogrula(false, "Ses.bitis_dosya_adi() yok")
		ses.free()
		return
	var calinanlar := _dinle(ses)
	ses.kaybetme_baslat("rekor")
	dogrula(calinanlar == ["bitis_rekor"] and ses.kaybetme_caliyor(), "rekor türü bitis_rekor çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.cekirdek_sec("reaktor")
	dogrula(calinanlar == ["bitis_rekor"] and ses.kaybetme_caliyor(), "çekirdek değişince aynı rekor türü yeni stille sürmeli: %s" % [calinanlar])
	calinanlar.clear()
	ses.kaybetme_baslat("yakin")
	dogrula(calinanlar == ["bitis_yakin"], "yakin türü bitis_yakin çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.kaybetme_baslat("erken")
	dogrula(calinanlar == ["bitis_erken"], "erken türü bitis_erken çalmalı: %s" % [calinanlar])
	ses.kaybetme_sustur(0.0)
	ses.free()


func test_yeni_bitis_ve_kademe_dosyalari_var() -> void:
	var muzik = load("res://scriptler/muzik.gd")
	for stil: String in ["neon", "fiziksel"]:
		for tur: String in ["rekor", "yakin", "erken"]:
			var dosya: String = "bitis_" + tur
			var yol: String = "res://sesler/%s/%s.ogg" % [stil, dosya]
			dogrula(ResourceLoader.exists(yol), "bitiş dosyası olmalı: " + yol)
			if ResourceLoader.exists(yol):
				var akis: AudioStream = load(yol)
				var beklenen: float = float(muzik.BITIS_VURUSLARI[tur]) * 60.0 / float(muzik.BITIS_TEMPOLARI[tur])
				dogrula(akis != null and absf(akis.get_length() - beklenen) < 0.015,
					"%s/%s uzunluğu %.3f sn olmalı, %.3f geldi" % [stil, dosya, beklenen, akis.get_length() if akis else -1.0])
		if stil == "neon":  # Standart ok (kalp) Neon notalarını kullanır.
			for k: int in [2, 3, 4]:
				for m: int in [57, 59, 60, 62, 64, 67, 69]:
					var yol: String = "res://sesler/%s/nota_%d_%d.ogg" % [stil, m, k]
					dogrula(ResourceLoader.exists(yol), "kademe notası olmalı: " + yol)


func test_cekirdek_ve_ok_ses_yonetimi() -> void:
	var s = _ses_betigi()
	var ses = _agacta_ses()
	if s == null or ses == null:
		return
	for c: String in ["kristal", "hilal", "alev"]:
		dogrula(s.cekirdek_stili(c) == "fiziksel", "%s fiziksel olmalı" % c)
	for c: String in ["kalp", "reaktor", "nova"]:
		dogrula(s.cekirdek_stili(c) == "neon", "%s neon olmalı" % c)
	ses.ok_skin_sec("ejderha")
	dogrula(ses.ok_skin == "kalp", "bilinmeyen ok yok sayılmalı")
	ses.ok_skin_sec("su")
	ses.kosu_basladi()
	ses.blok()
	dogrula(ses.son_dosya() == "res://sesler/oklar/su/nota_64_1.ogg", "su oku 1. kademe: " + ses.son_dosya())
	ses.hiz_kademesi(3)
	ses.blok()
	dogrula(ses.son_dosya() == "res://sesler/oklar/su/nota_62_3.ogg", "su oku 3. kademe: " + ses.son_dosya())
	ses.ok_skin_sec("kalp")
	ses.blok()
	dogrula(ses.son_dosya() == "res://sesler/neon/nota_60_3.ogg", "standart ok Neon notası: " + ses.son_dosya())
	ses.cekirdek_sec("reaktor")
	dogrula(ses.stil == "neon" and ses.pad_dosyasi() == "res://sesler/cekirdek/reaktor/arka_3.ogg",
		"reaktor neon ve kademe 3 arka planı: " + ses.pad_dosyasi())
	ses.free()


func test_ok_onizle_state_bozmaz() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.menu_modu(true)
	ses.ok_onizle("glitch", 67, 1)
	dogrula(ses.son_dosya() == "res://sesler/oklar/glitch/nota_67_1.ogg", "önizleme dosyası: " + ses.son_dosya())
	dogrula(ses.ok_skin == "kalp", "önizleme seçili oku değiştirmemeli")
	dogrula(is_equal_approx(ses.son_nota_db(), 0.0), "önizleme menüde bile tam düzeyde: %.2f" % ses.son_nota_db())
	ses.free()


func test_magaza_onizleme_modu() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.menu_modu(true)
	ses.magaza_modu(true, "cekirdek")
	dogrula(is_equal_approx(ses.pad_seviyesi(), db_to_linear(-4.0)), "çekirdek sekmesi -4 dB")
	ses.magaza_modu(true, "ok")
	dogrula(is_equal_approx(ses.pad_seviyesi(), db_to_linear(-10.0)), "ok sekmesi -10 dB")
	ses.magaza_modu(false)
	dogrula(is_equal_approx(ses.pad_seviyesi(), db_to_linear(-22.0)), "kapanınca menü -22 dB")
	ses.free()


func test_ok_ve_cekirdek_dosyalari_var() -> void:
	var oklar: Array[String] = ["su", "sonik", "glitch", "karadelik", "gunes", "diken", "alev", "kristal", "reaktor", "nova", "hilal"]
	for ok: String in oklar:
		for k: int in [1, 2, 3, 4]:
			for m: int in [57, 59, 60, 62, 64, 67, 69]:
				var yol: String = "res://sesler/oklar/%s/nota_%d_%d.ogg" % [ok, m, k]
				dogrula(ResourceLoader.exists(yol), "ok notası olmalı: " + yol)
	for c: String in ["kristal", "inci", "kalp", "alev", "reaktor", "nova", "hilal"]:
		var ilk_uzunluk := -1.0
		for k: int in [1, 2, 3, 4]:
			var yol: String = "res://sesler/cekirdek/%s/arka_%d.ogg" % [c, k]
			dogrula(ResourceLoader.exists(yol), "çekirdek döngüsü olmalı: " + yol)
			if ResourceLoader.exists(yol):
				var akis: AudioStream = load(yol)
				var uzunluk: float = akis.get_length() if akis != null else 0.0
				# Kademeler hizalı katmanlardır: 4 dosya aynı uzunlukta (PLAN.md §45: uzunluk tempoya göre değişir).
				if ilk_uzunluk < 0.0:
					ilk_uzunluk = uzunluk
				dogrula(uzunluk >= 8.0 and uzunluk <= 32.0 and absf(uzunluk - ilk_uzunluk) < 0.02,
					"%s uzunluğu 8–32 sn ve öbür kademelerle aynı olmalı (%.2f)" % [yol, uzunluk])


# --- Ödül çubuğu tıkı ve ses kaynağı eşlemesi (PLAN.md §44) ---

# Bitiş ekranındaki çubuk her dolum sınırında bir öncekinden tiz kısa nota çalar.
func test_cubuk_tiki_yukselen_notalar_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("cubuk_tiki"):
		dogrula(false, "Ses.cubuk_tiki() yok")
		ses.free()
		return
	var calinanlar := _dinle(ses)
	ses.cubuk_tiki(0)
	ses.cubuk_tiki(6)
	dogrula(calinanlar == ["nota_57", "nota_69"], "0. ve 6. tık 57/69 notası olmalı, %s geldi" % [calinanlar])
	calinanlar.clear()
	ses.cubuk_tiki(-3)
	ses.cubuk_tiki(99)
	dogrula(calinanlar == ["nota_57", "nota_69"], "aralık dışı adım kırpılmalı, %s geldi" % [calinanlar])
	ses.free()


func test_cubuk_tiki_ses_kapaliyken_sessiz() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("cubuk_tiki"):
		dogrula(false, "Ses.cubuk_tiki() yok")
		ses.free()
		return
	var calinanlar := _dinle(ses)
	ses.acik_ayarla(false)
	ses.cubuk_tiki(0)
	dogrula(calinanlar.is_empty(), "ses kapalıyken tık çalmamalı, %s çaldı" % [calinanlar])
	ses.free()


# Eşleme tabloları boşken mevcut davranış birebir korunur (yeni skinler Task 5'te eşlenir).
func test_ses_kaynagi_eslemesi_bosken_ayni() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	if not s.has_method("ok_ses_kaynagi") or not s.has_method("cekirdek_ses_kaynagi"):
		dogrula(false, "Ses.ok_ses_kaynagi / cekirdek_ses_kaynagi yok")
		return
	dogrula(s.ok_ses_kaynagi("su") == "su", "ok eşlemesi boşken ad aynı kalmalı")
	dogrula(s.cekirdek_ses_kaynagi("kristal") == "kristal", "çekirdek eşlemesi boşken ad aynı kalmalı")
	dogrula(s.ok_nota_yolu("kalp", 64, 1) == "res://sesler/neon/nota_64.ogg",
		"kalp Neon notası olmalı: " + s.ok_nota_yolu("kalp", 64, 1))
	dogrula(s.ok_nota_yolu("su", 64, 1) == "res://sesler/oklar/su/nota_64_1.ogg",
		"su kendi klasöründen çalmalı: " + s.ok_nota_yolu("su", 64, 1))


# Yeni skinler mevcut ses dünyalarına eşlenir (PLAN.md §44): yeni ses dosyası yok.
func test_yeni_skinlerin_ses_kaynagi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.ok_ses_kaynagi("igne") == "kalp", "iğne kalp (Neon) notalarını kullanmalı")
	dogrula(s.ok_nota_yolu("igne", 64, 1) == "res://sesler/neon/nota_64.ogg",
		"iğne Neon notası olmalı: " + s.ok_nota_yolu("igne", 64, 1))
	dogrula(s.ok_nota_adi("igne", 64, 1) == "nota_64", "iğnenin kısa adı nota_64 olmalı: " + s.ok_nota_adi("igne", 64, 1))
	dogrula(s.cekirdek_ses_kaynagi("inci") == "kristal", "inci kristal ses dünyasını kullanmalı")
	dogrula(s.cekirdek_arka_yolu("inci", 2) == "res://sesler/cekirdek/inci/arka_2.ogg",
		"inci'nin kendi arka müziği olmalı (PLAN.md §45): " + s.cekirdek_arka_yolu("inci", 2))
	dogrula(s.cekirdek_stili("inci") == "fiziksel", "inci fiziksel stile düşmeli, '%s'" % s.cekirdek_stili("inci"))
	dogrula(s.cekirdek_ses_kaynagi("prizma") == "kristal" and s.cekirdek_stili("prizma") == "fiziksel", "prizma kristal (fiziksel) ses dünyasını kullanmalı")
	dogrula(s.cekirdek_ses_kaynagi("gozcu") == "hilal" and s.cekirdek_stili("gozcu") == "fiziksel", "gozcu hilal (fiziksel) ses dünyasını kullanmalı")
	dogrula(s.cekirdek_ses_kaynagi("karadelik") == "nova" and s.cekirdek_stili("karadelik") == "neon", "karadelik nova (neon) ses dünyasını kullanmalı")


# Seçili okun ses dünyası çubuk tıkında da kullanılır (su oku kendi notasını çalar).
func test_cubuk_tiki_secili_okun_sesiyle() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("cubuk_tiki"):
		ses.free()
		return
	ses.ok_skin_sec("su")
	var calinanlar := _dinle(ses)
	ses.cubuk_tiki(2)
	dogrula(calinanlar == ["ok_su_60_1"], "su okunun 60 notası çalmalı, %s geldi" % [calinanlar])
	dogrula(ses.son_dosya() == "res://sesler/oklar/su/nota_60_1.ogg", "yol su klasörü olmalı: " + ses.son_dosya())
	ses.free()


# Görevlerden ok toplama sesleri (2026-12-13): 11 dosya var; varışlar 1..8, sonrası en tizde kalır.
func test_topla_sesleri() -> void:
	for ad: String in ["topla_1", "topla_2", "topla_3", "topla_4", "topla_5", "topla_6", "topla_7", "topla_8",
			"topla_son", "topla_patla", "topla_firlat"]:
		dogrula(ResourceLoader.exists("res://sesler/arayuz/%s.ogg" % ad), "toplama sesi eksik: " + ad)
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.topla_patla()
	ses.topla_firlat()
	ses.topla_sesi(1)
	ses.topla_sesi(9)
	ses.topla_sesi(0)
	ses.topla_son()
	dogrula(calinanlar == ["topla_patla", "topla_firlat", "topla_1", "topla_8", "topla_1", "topla_son"],
		"toplama sesleri sırası yanlış: %s" % [calinanlar])
	calinanlar.clear()
	ses.acik_ayarla(false)
	ses.topla_sesi(2)
	ses.topla_son()
	dogrula(calinanlar.is_empty(), "ses kapalıyken toplama sesi çalmamalı: %s" % [calinanlar])
	ses.free()


# Tatmin paketi Adım B: arka tını (pad) kazancı ve Master bus sınırlayıcı.
func test_arka_kazanc_uygulanir() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not "ARKA_KAZANC_DB" in ses:
		dogrula(false, "Ses.ARKA_KAZANC_DB yok")
		ses.free()
		return
	dogrula(ses.ARKA_KAZANC_DB > 0.0, "ARKA_KAZANC_DB pozitif olmalı: %.2f" % ses.ARKA_KAZANC_DB)
	ses.kosu_basladi()
	ses._pad_zarf[ses._pad_etkin] = 1.0
	ses._pad_seviye = 1.0
	ses._pad_sesi_guncelle()
	var duck_idx: int = AudioServer.get_bus_index(&"MusicDuck")
	var oyun_db: float = ses._pad[ses._pad_etkin].volume_db + AudioServer.get_bus_volume_db(duck_idx)
	dogrula(absf(ses._pad[ses._pad_etkin].volume_db - ses.ARKA_KAZANC_DB) < 0.05,
		"oyun pad düzeyi %.1f dB olmalı, %.2f geldi" % [ses.ARKA_KAZANC_DB, ses._pad[ses._pad_etkin].volume_db])
	ses.menu_modu(true)
	ses._pad_seviye = ses.pad_seviyesi()
	ses._pad_sesi_guncelle()
	var menu_db: float = ses._pad[ses._pad_etkin].volume_db + AudioServer.get_bus_volume_db(duck_idx)
	dogrula(absf((menu_db - oyun_db) - ses.MENU_PAD_DB) < 0.05,
		"menü kısıklığı korunmalı: fark %.2f dB" % (menu_db - oyun_db))
	ses.menu_modu(false)
	ses.cekirdek_sec("kalp")
	ses._pad_zarf[ses._pad_etkin] = 1.0
	ses._pad_seviye = 1.0
	ses._pad_sesi_guncelle()
	var kalp_db: float = ses._pad[ses._pad_etkin].volume_db
	dogrula(absf(kalp_db - ses.ARKA_KAZANC_DB) < 0.05,
		"kalp çekirdeği diğer çekirdeklerle eşit kazanç almalı (%.2f dB geldi)" % kalp_db)
	ses.free()


func test_ana_kanalda_sinirlayici() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	ses._ready()
	var sinirlayici_sayisi := 0
	var esik_ok := false
	for i in AudioServer.get_bus_effect_count(0):
		var etki := AudioServer.get_bus_effect(0, i)
		if etki is AudioEffectHardLimiter or etki is AudioEffectLimiter:
			sinirlayici_sayisi += 1
			if is_equal_approx(etki.ceiling_db, -1.0):
				esik_ok = true
	dogrula(sinirlayici_sayisi == 1, "Master kanalında 1 sınırlayıcı olmalı, %d bulundu" % sinirlayici_sayisi)
	dogrula(esik_ok, "sınırlayıcı eşiği -1.0 dB olmalı")
	var ses2 = _agacta_ses()
	ses2._ready()
	var sinirlayici_sayisi_2 := 0
	for i in AudioServer.get_bus_effect_count(0):
		var etki := AudioServer.get_bus_effect(0, i)
		if etki is AudioEffectHardLimiter or etki is AudioEffectLimiter:
			sinirlayici_sayisi_2 += 1
	dogrula(sinirlayici_sayisi_2 == 1, "ikinci _ready sınırlayıcıyı çoğaltmamalı, %d oldu" % sinirlayici_sayisi_2)
	ses2.free()
	ses.free()


# Tatmin paketi 5.3: seri katmanları, blok katmanlı çalma, kırılma ve dosyalar.
func test_tatmin_armoni_melodi_b_ve_katman_dosyalari() -> void:
	var muzik_betik: Script = load("res://scriptler/muzik.gd")
	dogrula(muzik_betik.armoni_notasi(64) == 67, "armoni_notasi(64) == 67 olmalı")
	dogrula(muzik_betik.armoni_notasi(72) == 76, "armoni_notasi(72) == 76 olmalı")
	var m = muzik_betik.new()
	m.katman = 3
	dogrula(m.blok_notasi() == m.MELODI_B[0], "katman 3'te blok_notasi() MELODI_B[0] döndürmeli")
	var dosyalar: Array[String] = [
		"bas_45", "bas_41", "bas_48", "bas_43",
		"parilti", "kirilma",
		"katman_1", "katman_2", "katman_3",
		"seri_basamak_1", "seri_basamak_2", "seri_basamak_3", "seri_basamak_4", "seri_basamak_5",
		"kil_payi",
	]
	for ad in dosyalar:
		var yol := "res://sesler/katman/%s.ogg" % ad
		dogrula(ResourceLoader.exists(yol), "katman ses dosyası eksik: " + yol)


func test_seri_katmani_ve_blok_katmanlari() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("seri_katmani"):
		dogrula(false, "Ses.seri_katmani() yok")
		ses.free()
		return
	ses.kosu_basladi()
	var calinanlar := _dinle(ses)
	ses.seri_katmani(1)
	dogrula(calinanlar == ["katman_1"], "0→1 katman_1 çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.blok()
	dogrula(calinanlar == ["nota_64", "bas_45"], "katman 1 blok melodi + bas çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.seri_katmani(2)
	dogrula(calinanlar == ["katman_2"], "1→2 katman_2 çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.blok()
	dogrula(calinanlar == ["nota_62", "bas_45", "nota_65"], "katman 2 blok melodi + bas + armoni çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.seri_katmani(3)
	dogrula(calinanlar == ["katman_3"], "2→3 katman_3 çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	# _nota şu an 2; MELODI_B[2] = 72, armonisi 76.
	ses.blok()
	dogrula(calinanlar == ["nota_72", "bas_45", "nota_76", "parilti"],
		"katman 3 blok MELODI_B + bas + armoni + parıltı çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.seri_katmani(0)
	dogrula(calinanlar.is_empty() and ses.seri_katman == 0 and ses.muzik.katman == 0,
		"katman düşüşü sessiz olmalı: %s" % [calinanlar])
	ses.free()


func test_seri_kirildi_ve_menu_izolasyonu() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("seri_kirildi"):
		dogrula(false, "Ses.seri_kirildi() yok")
		ses.free()
		return
	ses.kosu_basladi()
	ses.seri_katmani(2)
	var calinanlar := _dinle(ses)
	ses.seri_kirildi()
	dogrula(calinanlar == ["kirilma"], "seri_kirildi kirilma.ogg çalmalı: %s" % [calinanlar])
	dogrula(ses.seri_katman == 0 and ses.muzik.katman == 0, "kırılmadan sonra katman 0 olmalı")
	calinanlar.clear()
	ses.seri_katmani(3)
	calinanlar.clear()
	ses.menu_modu(true)
	dogrula(ses.seri_katman == 0, "menü modunda katman 0'a çekilmeli")
	ses.blok()
	dogrula(calinanlar.size() == 1, "menü demosu katmansız tek nota çalmalı: %s" % [calinanlar])
	calinanlar.clear()
	ses.ok_onizle("su", 64, 1)
	dogrula(calinanlar == ["ok_su_64_1"], "mağaza ok önizlemesi katmansız tek nota çalmalı: %s" % [calinanlar])
	ses.free()


func test_kil_payi_yeni_ses_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kil_payi()
	dogrula(calinanlar == ["kil_payi"], "kil_payi() kil_payi.ogg çalmalı, %s geldi" % [calinanlar])
	dogrula(ses.son_dosya() == "res://sesler/katman/kil_payi.ogg", "dosya katman/kil_payi.ogg olmalı: " + ses.son_dosya())
	ses.free()


func test_seri_basamak_yeni_ses_calar() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.seri_basamak(1)
	dogrula(calinanlar == ["seri_basamak_1"], "1. basamak seri_basamak_1 çalmalı, %s geldi" % [calinanlar])
	dogrula(ses.son_dosya() == "res://sesler/katman/seri_basamak_1.ogg", "yol katman klasörü olmalı: " + ses.son_dosya())
	calinanlar.clear()
	ses.seri_basamak(5)
	dogrula(calinanlar == ["seri_basamak_5"], "5. basamak seri_basamak_5 çalmalı, %s geldi" % [calinanlar])
	calinanlar.clear()
	ses.seri_basamak(6)
	dogrula(calinanlar == ["seri_basamak_3"], "6. basamak 3-4-5 döngüsünde seri_basamak_3 çalmalı, %s geldi" % [calinanlar])
	ses.free()


func test_bus_duzeni_ve_sifir_mute() -> void:
	for ad: StringName in [&"Master", &"MusicDuck", &"Music", &"SFX", &"UI"]:
		dogrula(AudioServer.get_bus_index(ad) != -1, "Bus eksik: %s" % String(ad))
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("muzik_duzeyi_ayarla") or not ses.has_method("efekt_duzeyi_ayarla"):
		dogrula(false, "Ses.muzik_duzeyi_ayarla / efekt_duzeyi_ayarla yok")
		ses.free()
		return
	var muzik_idx := AudioServer.get_bus_index(&"Music")
	var sfx_idx := AudioServer.get_bus_index(&"SFX")
	var ui_idx := AudioServer.get_bus_index(&"UI")
	ses.muzik_duzeyi_ayarla(0.0)
	dogrula(AudioServer.is_bus_mute(muzik_idx), "0.0 düzeyde Music mute olmalı")
	ses.muzik_duzeyi_ayarla(0.5)
	dogrula(not AudioServer.is_bus_mute(muzik_idx), "0.5 düzeyde Music mute kalkmalı")
	var beklenen_db := linear_to_db(0.25)
	dogrula(absf(AudioServer.get_bus_volume_db(muzik_idx) - beklenen_db) < 0.1,
		"Music karesel dB dönüşümü %.2f olmalı, %.2f geldi" % [beklenen_db, AudioServer.get_bus_volume_db(muzik_idx)])
	ses.efekt_duzeyi_ayarla(0.0)
	dogrula(AudioServer.is_bus_mute(sfx_idx) and AudioServer.is_bus_mute(ui_idx), "0.0 düzeyde SFX ve UI mute olmalı")
	ses.efekt_duzeyi_ayarla(1.0)
	dogrula(not AudioServer.is_bus_mute(sfx_idx) and not AudioServer.is_bus_mute(ui_idx), "1.0 düzeyde SFX ve UI açılmalı")
	ses.muzik_duzeyi_ayarla(1.0)
	ses.free()


func test_ducking_muzik_kaydiricisini_ezmez() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("muzik_duzeyi_ayarla"):
		dogrula(false, "Ses.muzik_duzeyi_ayarla yok")
		ses.free()
		return
	var muzik_idx := AudioServer.get_bus_index(&"Music")
	var duck_idx := AudioServer.get_bus_index(&"MusicDuck")
	ses.muzik_duzeyi_ayarla(0.6)
	var onceki_db := AudioServer.get_bus_volume_db(muzik_idx)
	ses.kil_payi()
	ses.menu_modu(true)
	var sonraki_db := AudioServer.get_bus_volume_db(muzik_idx)
	dogrula(absf(onceki_db - sonraki_db) < 0.01, "Ducking/menü kısılması Music bus'ını değiştirmemeli")
	var duck_db := AudioServer.get_bus_volume_db(duck_idx)
	dogrula(duck_db < -10.0, "Menü/ducking MusicDuck bus'ını kısmalı (%.2f dB geldi)" % duck_db)
	ses.menu_modu(false)
	dogrula(absf(AudioServer.get_bus_volume_db(duck_idx)) < 0.05, "Menüden çıkınca MusicDuck 0 dB'ye dönmeli")
	ses.muzik_duzeyi_ayarla(1.0)
	ses.free()


func test_ui_cal_menu_kisikligindan_etkilenmez() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("ui_cal"):
		dogrula(false, "Ses.ui_cal yok")
		ses.free()
		return
	ses.menu_modu(true)
	var calinanlar := _dinle(ses)
	ses.ui_cal("tik_ana")
	dogrula(calinanlar == ["tik_ana"], "ui_cal UI sesini çalmalı, %s geldi" % [calinanlar])
	dogrula(ses.son_ui_db() >= -0.5, "UI sesi MENU_NOTA_DB ile kısılmamalı: %.2f" % ses.son_ui_db())
	ses.menu_modu(false)
	ses.free()


func test_pad_synchronized_katman_gecisi() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	if not ses.has_method("pad_sync_akisi"):
		dogrula(false, "Ses.pad_sync_akisi() yok")
		ses.free()
		return
	ses.kosu_basladi(1)
	var sync: AudioStreamSynchronized = ses.pad_sync_akisi()
	dogrula(sync != null and sync.stream_count == 4, "AudioStreamSynchronized 4 katmanlı olmalı")
	var ilk_etkin: int = ses._pad_etkin
	dogrula(sync.get_sync_stream_volume(0) > -1.0 and sync.get_sync_stream_volume(1) <= -60.0,
		"Kademe 1'de yalnızca 0. katman açık olmalı (%.1f / %.1f)" % [sync.get_sync_stream_volume(0), sync.get_sync_stream_volume(1)])
	ses.hiz_kademesi(3)
	dogrula(ses._pad_etkin == ilk_etkin, "Aynı çekirdekte kademe değişimi oynatıcıyı değiştirmemeli")
	dogrula(sync.get_sync_stream_volume(2) > -1.0 and sync.get_sync_stream_volume(3) <= -60.0,
		"Kademe 3'te 0..2 açık, 3 kapalı olmalı (%.1f / %.1f)" % [sync.get_sync_stream_volume(2), sync.get_sync_stream_volume(3)])
	ses.cekirdek_sec("alev")
	var yeni_sync: AudioStreamSynchronized = ses.pad_sync_akisi()
	dogrula(yeni_sync != null and yeni_sync != sync, "Çekirdek değişince yeni AudioStreamSynchronized yüklenmeli")
	dogrula(yeni_sync.get_sync_stream_volume(2) > -1.0 and yeni_sync.get_sync_stream_volume(3) <= -60.0,
		"Yeni çekirdek mevcut kademeyle (3) başlamalı")
	ses.free()


func test_ruh_cekirdegi_kendi_dort_kademe_muzigi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	for k in range(1, 5):
		var yol: String = s.cekirdek_arka_yolu("ruh", k)
		dogrula(yol == "res://sesler/cekirdek/ruh/arka_%d.ogg" % k,
			"ruh %d. kademe kendi müziğini kullanmalı: %s" % [k, yol])
		dogrula(ResourceLoader.exists(yol), "ruh müzik dosyası mevcut olmalı: %s" % yol)
	var ses = _agacta_ses()
	if ses == null:
		return
	ses.cekirdek_sec("ruh")
	ses.kosu_basladi(1)
	dogrula(ses.pad_caliyor(), "ruh çekirdeği kendi 4 kademe müziğini çalmalı")
	var sync: AudioStreamSynchronized = ses.pad_sync_akisi()
	dogrula(sync != null and sync.stream_count == 4, "ruh AudioStreamSynchronized 4 katmanlı olmalı")
	ses.free()


func test_mizrak_kendi_blok_sesleri() -> void:
	var s = _ses_betigi()
	var muzik_betik: Script = load("res://scriptler/muzik.gd")
	if s == null or muzik_betik == null:
		return
	dogrula(s.ok_ses_kaynagi("mizrak") == "mizrak",
		"mizrak kendi ses kaynağını kullanmalı: %s" % s.ok_ses_kaynagi("mizrak"))
	for k: int in [1, 2, 3, 4]:
		for m: int in muzik_betik.LA_MINOR:
			var yol: String = s.ok_nota_yolu("mizrak", m, k)
			dogrula(yol == "res://sesler/oklar/mizrak/nota_%d_%d.ogg" % [m, k],
				"mizrak nota yolu beklenen biçimde olmalı: %s" % yol)
			dogrula(ResourceLoader.exists(yol), "mizrak nota dosyası mevcut olmalı: %s" % yol)
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.ok_skin_sec("mizrak")
	ses.kosu_basladi(1)
	calinanlar.clear()
	ses.blok()
	dogrula(calinanlar == ["ok_mizrak_64_1"], "mizrak bloğu ok_mizrak_64_1 çalmalı: %s" % [calinanlar])
	dogrula(ses.son_dosya() == "res://sesler/oklar/mizrak/nota_64_1.ogg",
		"mizrak son_dosya kendi klasörü olmalı: %s" % ses.son_dosya())
	ses.free()


func test_ruh_kirilma_sesleri() -> void:
	dogrula(ResourceLoader.exists("res://sesler/cekirdek/ruh/kirilma.ogg"), "ruh kirilma.ogg olmalı")
	dogrula(ResourceLoader.exists("res://sesler/cekirdek/ruh/parcalanma.ogg"), "ruh parcalanma.ogg olmalı")
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.ruh_catladi()
	ses.ruh_parcalandi()
	dogrula(calinanlar == ["ruh_kirilma", "ruh_parcalanma"], "ruh sesleri sırayla çalmalı: %s" % [calinanlar])


# Yetenek sesleri (spec §6.8): akorlu anahtarlar her stil ve akor için, tekler sesler/yetenek/ altında.
func test_yetenek_sesleri_var() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	for anahtar: String in s.YETENEK_AKORLU:
		for stil_: String in ["fiziksel", "neon"]:
			for akor: String in Muzik.AKORLAR:
				var yol: String = s.dosya_yolu(stil_, "%s_%s" % [anahtar, akor])
				dogrula(ResourceLoader.exists(yol), "yetenek sesi eksik: %s" % yol)
	for anahtar: String in s.YETENEK_TEKLER:
		var yol: String = s.YETENEK_KLASORU + anahtar + ".ogg"
		dogrula(ResourceLoader.exists(yol), "yetenek sesi eksik: %s" % yol)
	var hepsi: Array = s.YETENEK_AKORLU + s.YETENEK_TEKLER
	for anahtar: String in ["kalkan_hak", "kalkan_tak", "yuk_1", "yuk_2", "yuk_3", "yuk_4", "ulti_hazir",
			"ulti_ac", "kopya", "ulti_bitis"]:
		dogrula(hepsi.has(anahtar), "yetenek anahtarı tanımlı olmalı: %s" % anahtar)


func test_yetenek_cal_akorlu_ve_tekler() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var calinanlar := _dinle(ses)
	ses.kosu_basladi(1)
	calinanlar.clear()
	ses.yetenek_cal("kalkan_hak")
	ses.yetenek_cal("yuk_4")
	ses.yetenek_cal("kopya")
	ses.yetenek_cal("yok_boyle")
	dogrula(calinanlar == ["kalkan_hak_am", "yuk_4_am", "kopya"],
		"akorlu yetenek sesi o anki akorla, tekler adıyla çalmalı: %s" % [calinanlar])
	dogrula(ses.son_dosya() == ses.YETENEK_KLASORU + "kopya.ogg", "tek yetenek sesi kendi klasöründen: %s" % ses.son_dosya())
	ses.free()


# Ulti filtresi MusicDuck bus'ındaki alçak geçireni açar/kapatır; Music kaydırıcısına dokunmaz.
func test_ulti_filtre_muzik_duck() -> void:
	var ses = _agacta_ses()
	if ses == null:
		return
	var duck := AudioServer.get_bus_index(&"MusicDuck")
	var muzik_idx := AudioServer.get_bus_index(&"Music")
	var muzik_db := AudioServer.get_bus_volume_db(muzik_idx)
	ses.ulti_filtre(true)
	var sira: int = ses.ulti_filtre_sirasi()
	dogrula(sira >= 0 and AudioServer.get_bus_effect(duck, sira) is AudioEffectLowPassFilter,
		"MusicDuck'ta alçak geçiren olmalı")
	dogrula(sira >= 0 and AudioServer.is_bus_effect_enabled(duck, sira), "ulti_filtre(true) filtreyi açmalı")
	dogrula(ses.ulti_filtre_acik(), "ulti_filtre_acik true olmalı")
	ses.menu_modu(true)  # Menüye dönüş filtreyi her durumda kapatır.
	dogrula(not ses.ulti_filtre_acik(), "menüye dönünce filtre kapanmalı")
	ses.menu_modu(false)
	ses.ulti_filtre(true)
	ses.kosu_basladi(1)
	dogrula(not ses.ulti_filtre_acik(), "yeni koşu filtreyi kapatmalı")
	ses.ulti_filtre(true)
	ses.ulti_filtre(false)
	ses.free()  # Ağaçtan çıkınca kapanış tween'i kalmaz; filtre kalıcı açık kalmasın.
	var ses2 = ornek_olustur(BETIK)
	ses2.ulti_filtre(false)  # Ağaçta değilken anında kapanır.
	dogrula(not AudioServer.is_bus_effect_enabled(duck, sira), "ulti_filtre(false) filtreyi kapatmalı")
	dogrula(absf(AudioServer.get_bus_volume_db(muzik_idx) - muzik_db) < 0.01, "ulti filtresi Music düzeyini değiştirmemeli")
	ses2.free()

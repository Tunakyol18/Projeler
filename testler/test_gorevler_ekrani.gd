extends TestTemel

# Görevler ekranı (PLAN.md §41): sekmeler, "Topla" ödülü, gizli görevin adı ve ana menüdeki
# "Görevler" düğmesi/pembe nokta.

const EKRAN_YOLU := "res://arayuz/gorevler_ekrani.gd"


# Sayaç tabanını temizler (testler sıra bağımsız).
func _gorevleri_sifirla() -> void:
	Kayit.gorev_sayaclari.clear()
	Kayit.toplanan_gorevler.clear()


func _ekran_olustur() -> Control:
	var betik: Script = load(EKRAN_YOLU) if ResourceLoader.exists(EKRAN_YOLU) else null
	if betik == null:
		dogrula(false, "Görevler ekranı yok: " + EKRAN_YOLU)
		return null
	var ekran: Control = betik.new()
	ekran._ready()
	return ekran


func test_sekmeler() -> void:
	_gorevleri_sifirla()
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	dogrula(ekran.sekme == "basarim", "ekran Başarımlar sekmesinde açılmalı, '%s'" % ekran.sekme)
	dogrula(ekran.sekmeler() == ["basarim", "gorev"], "iki sekme olmalı (Başarımlar / Görevler): %s" % [ekran.sekmeler()])
	var basarimlar: Array[String] = ekran.satir_idleri()
	dogrula(basarimlar.size() == 20, "Başarımlar sekmesinde 20 satır olmalı, %d" % basarimlar.size())
	if basarimlar.size() == 20:
		dogrula(basarimlar[0] == "BASARIM_YAGMUR", "ilk başarım BASARIM_YAGMUR olmalı, '%s'" % basarimlar[0])
		dogrula(basarimlar[7] == "BASARIM_BUMERANG", "8. başarım BASARIM_BUMERANG olmalı, '%s'" % basarimlar[7])
		dogrula(basarimlar[8] == "BASARIM_PATRON", "9. başarım BASARIM_PATRON olmalı, '%s'" % basarimlar[8])
		dogrula(basarimlar[19] == "BASARIM_KUSATMA_50", "son başarım BASARIM_KUSATMA_50 olmalı, '%s'" % basarimlar[19])
	dogrula(ekran.grup_basliklari().size() == 4, "Başarımlar 4 grup başlığına sahip olmalı")
	ekran.sekme_sec("gorev")
	var gorevler: Array[String] = ekran.satir_idleri()
	dogrula(gorevler.size() == 10, "Görevler sekmesinde kademe grubu başına 1, toplam 10 satır olmalı, %d" % gorevler.size())
	if gorevler.size() == 10:
		dogrula(gorevler[0] == "GOREV_ADIM_1", "ilk satır GOREV_ADIM_1 olmalı, '%s'" % gorevler[0])
		dogrula(gorevler[1] == "GOREV_KOSU_1", "ikinci satır GOREV_KOSU_1 olmalı, '%s'" % gorevler[1])
		dogrula(gorevler[2] == "GOREV_SKOR_1", "üçüncü satır GOREV_SKOR_1 olmalı, '%s'" % gorevler[2])
		dogrula(gorevler[8] == "GOREV_LEVEL_1", "dokuzuncu satır GOREV_LEVEL_1 olmalı, '%s'" % gorevler[8])
		dogrula(gorevler[9] == "GOREV_SATIN_1", "onuncu satır GOREV_SATIN_1 olmalı, '%s'" % gorevler[9])
	ekran.free()


# Ödül topla: biten kademe satırdan kayar (sıradaki kademe gelir), ödül ikinci kez alınamaz.
func test_topla_ve_satir_kaymasi() -> void:
	_gorevleri_sifirla()
	Kayit.mavi_ok = 0
	Kayit.gorev_sayaclari = {"blok_toplam": 10}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	dogrula(ekran.topla("GOREV_ADIM_1"), "biten görev toplanabilmeli")
	dogrula(Kayit.mavi_ok == 1, "görev ödülü 1 mavi ok vermeli, %d" % Kayit.mavi_ok)
	dogrula(not ekran.topla("GOREV_ADIM_1"), "aynı görev ikinci kez toplanamamalı")
	ekran.sekme_sec("gorev")
	var idler: Array[String] = ekran.satir_idleri()
	dogrula(idler.has("GOREV_ADIM_2") and not idler.has("GOREV_ADIM_1"),
		"toplanan kademe satırı sonrakine kaymalı: %s" % [idler])
	ekran.free()
	_gorevleri_sifirla()


# Kademeli satır: bitmemiş ilk kademe gösterilir, sonraki kademe öncekisi bitene kadar görünmez;
# toplanmamış önceki kademenin "Topla"sı aynı satırda durur.
func test_kademeli_satir() -> void:
	_gorevleri_sifirla()
	Kayit.gorev_sayaclari = {"skor_tek": 300}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	ekran.sekme_sec("gorev")
	var idler: Array[String] = ekran.satir_idleri()
	dogrula(idler.has("GOREV_SKOR_5") and not idler.has("GOREV_SKOR_1") and not idler.has("GOREV_SKOR_6"),
		"300 puanda skor satırı 5. kademeyi (500) göstermeli: %s" % [idler])
	dogrula(ekran.ad_metni("GOREV_SKOR_5") == tr("GOREV_SKOR_5"), "satır şu anki kademenin adını göstermeli")
	var topla_dugme: Button = ekran.satir_topla_butonu("GOREV_SKOR_5")
	var rozet: OdulRozeti = topla_dugme.get_node_or_null("Rozet") if topla_dugme != null else null
	dogrula(rozet != null and rozet.metin() == "+1" and rozet.ikonlu(),
		"1. kademenin ödülü (+1) 5. kademe satırında toplanabilmeli")
	dogrula(ekran.topla("GOREV_SKOR_1"), "1. kademe toplanabilmeli")
	Kayit.gorev_sayaclari = {"skor_tek": 2500}
	ekran.sekme_sec("gorev")
	dogrula(ekran.satir_idleri().has("GOREV_SKOR_7"), "hepsi bitince satır son kademede (7) kalmalı")
	ekran.free()
	_gorevleri_sifirla()


func test_topla_bakiyeyi_artirir() -> void:
	_gorevleri_sifirla()
	Kayit.gorev_sayaclari = {"skor_tek": 500}
	Kayit.mavi_ok = 0
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	dogrula(ekran.topla("GOREV_SKOR_5"), "biten görev toplanabilmeli")
	dogrula(Kayit.mavi_ok == 8, "toplama 8 mavi ok vermeli, %d" % Kayit.mavi_ok)
	dogrula(not ekran.topla("GOREV_SKOR_5"), "aynı görev ikinci kez toplanamamalı")
	dogrula(Kayit.mavi_ok == 8, "ikinci toplama bakiyeyi değiştirmemeli, %d" % Kayit.mavi_ok)
	dogrula(not ekran.topla("GOREV_SKOR_6"), "bitmemiş görev toplanamamalı")
	ekran.free()
	_gorevleri_sifirla()


func test_gizli_gorev_ad_gizli() -> void:
	_gorevleri_sifirla()
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	ekran.sekme_sec("basarim")
	dogrula(ekran.ad_metni("BASARIM_ILK_OK") == "???", "bitmemiş gizli başarımın adı '???' olmalı, '%s'" % ekran.ad_metni("BASARIM_ILK_OK"))
	dogrula(ekran.ad_metni("BASARIM_YAGMUR") == tr("BASARIM_YAGMUR"), "gizli olmayan başarım adı çevrilmiş olmalı")
	Kayit.sayac_en_az("ilk_ok_olum", 1)
	ekran.sekme_sec("basarim")
	dogrula(ekran.ad_metni("BASARIM_ILK_OK") == tr("BASARIM_ILK_OK"),
		"biten gizli başarımın adı görünmeli, '%s'" % ekran.ad_metni("BASARIM_ILK_OK"))
	ekran.free()
	_gorevleri_sifirla()


# --- Elle toplama gösterisi (2026-12-12): uçan mavi oklar ve bakiye hapı ---

# topla sonrası gösteri başlar; uçan ok sayısı min(ödül, 8); hap toplamadan önceki değeri gösterir.
func test_topla_gosterisi_ucan_oklar() -> void:
	_gorevleri_sifirla()
	Kayit.mavi_ok = 0
	Kayit.gorev_sayaclari = {"blok_toplam": 10}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	if not ("toplama" in ekran) or ekran.toplama == null:
		dogrula(false, "GorevlerEkrani.toplama yok")
		ekran.free()
		return
	dogrula(not ekran.toplama.aktif(), "toplamadan önce gösteri sessiz olmalı")
	var odul: int = int(Gorevler.bul("GOREV_ADIM_1").get("odul", 0))
	dogrula(ekran.topla("GOREV_ADIM_1"), "biten görev toplanabilmeli")
	dogrula(ekran.toplama.aktif(), "toplama sonrası gösteri etkin olmalı")
	dogrula(ekran.toplama.ucusan_sayisi() == mini(odul, 8),
		"uçan ok sayısı min(ödül, 8) olmalı: %d vs %d" % [ekran.toplama.ucusan_sayisi(), odul])
	dogrula(ekran.toplama.gosterilen() == Kayit.mavi_ok - odul,
		"hap animasyon boyunca toplamadan önceki değeri göstermeli: %d" % ekran.toplama.gosterilen())
	ekran.free()
	_gorevleri_sifirla()


# Zaman ilerleyince hap değeri Kayit.mavi_ok'a ulaşır.
func test_topla_hap_degeri_bakiyeye_ulasir() -> void:
	_gorevleri_sifirla()
	Kayit.mavi_ok = 0
	Kayit.gorev_sayaclari = {"skor_tek": 500}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	if not ("toplama" in ekran) or ekran.toplama == null:
		dogrula(false, "GorevlerEkrani.toplama yok")
		ekran.free()
		return
	dogrula(ekran.topla("GOREV_SKOR_5"), "biten görev toplanabilmeli")
	var hedef: int = Kayit.mavi_ok
	dogrula(hedef == 8, "GOREV_SKOR_5 ödülü 8 mavi ok olmalı, %d" % hedef)
	for i in 200:
		ekran.toplama._process(0.02)
		if not ekran.toplama.aktif():
			break
	dogrula(not ekran.toplama.aktif(), "oklar kısa sürede varır")
	dogrula(ekran.toplama.gosterilen() == hedef,
		"hap değeri bakiyeye ulaşmalı: %d vs %d" % [ekran.toplama.gosterilen(), hedef])
	ekran.free()
	_gorevleri_sifirla()


# Toplanamayan görevde gösteri başlamaz.
func test_toplanamayan_gorevde_gosteri_yok() -> void:
	_gorevleri_sifirla()
	Kayit.mavi_ok = 0
	Kayit.gorev_sayaclari = {}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	dogrula(not ekran.topla("GOREV_SKOR_6"), "bitmemiş görev toplanamamalı")
	if ekran.toplama != null:
		dogrula(not ekran.toplama.aktif(), "toplanamayan görevde gösteri başlamamalı")
	ekran.free()
	_gorevleri_sifirla()


# Duraklatma paneli: bitmeye en yakın üç görev grubunun şu anki kademeleri.
func test_duraklatma_paneli_en_yakin_gorevleri_gosterir() -> void:
	_gorevleri_sifirla()
	if not ResourceLoader.exists("res://arayuz/pause_ekrani.tscn"):
		dogrula(false, "pause_ekrani.tscn yok")
		return
	var sahne: Control = load("res://arayuz/pause_ekrani.tscn").instantiate()
	sahne.arkaplan = sahne.get_node("Arkaplan")
	sahne.sutun = sahne.get_node("Sutun")
	sahne.kutu = sahne.get_node("Sutun/Kutu")
	sahne.baslik = sahne.get_node("Sutun/Kutu/Baslik")
	sahne.bosluk = sahne.get_node("Sutun/Kutu/Bosluk")
	sahne.devam_butonu = sahne.get_node("Sutun/Kutu/Devam")
	sahne.tekrar_butonu = sahne.get_node("Sutun/Kutu/Tekrar")
	sahne.ayarlar_butonu = sahne.get_node("Sutun/Kutu/Ayarlar")
	sahne.menu_butonu = sahne.get_node("Sutun/Kutu/Menu")
	sahne._ready()
	sahne.gorevleri_guncelle()
	var adlar: Array[String] = []
	for satir in sahne.gorev_satirlari.get_children():
		adlar.append(String(satir.name).trim_prefix("Gorev_"))
	dogrula(adlar == ["GOREV_ADIM_1", "GOREV_KOSU_1", "GOREV_SKOR_1"], "panel en yakın görevleri göstermeli: %s" % [adlar])
	sahne.free()
	_gorevleri_sifirla()


# Toplama sesleri (2026-12-13): basınca pop + vuuş, varışlarda yükselen ding, en sonda akor.
func test_topla_sesleri_sirasi() -> void:
	_gorevleri_sifirla()
	Kayit.mavi_ok = 0
	Kayit.gorev_sayaclari = {"blok_toplam": 10}
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	var calinanlar: Array[String] = []
	var dinleyici := func(ad: String): calinanlar.append(ad)
	Ses.calindi.connect(dinleyici)
	var odul: int = int(Gorevler.bul("GOREV_ADIM_1").get("odul", 0))
	ekran.topla("GOREV_ADIM_1")
	for i in 40:
		ekran.toplama._process(0.05)
	Ses.calindi.disconnect(dinleyici)
	var topla_sesleri: Array[String] = []
	for ad in calinanlar:
		if ad.begins_with("topla_"):
			topla_sesleri.append(ad)
	var beklenen: Array[String] = ["topla_patla", "topla_firlat"]
	for i in range(1, mini(odul, 8)):
		beklenen.append("topla_%d" % i)
	beklenen.append("topla_son")
	if Ses.acik:
		dogrula(topla_sesleri == beklenen, "toplama sesleri %s olmalı, %s geldi" % [beklenen, topla_sesleri])
	dogrula(not calinanlar.has("hak_am") and not calinanlar.any(func(a): return a.begins_with("nota_")),
		"toplamada eski blok notası/hak sesi çalmamalı: %s" % [calinanlar])
	ekran.free()
	_gorevleri_sifirla()

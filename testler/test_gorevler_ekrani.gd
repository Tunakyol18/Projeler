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
	var basarimlar: Array[String] = ekran.satir_idleri()
	dogrula(basarimlar.size() == 8, "Başarımlar sekmesinde 8 satır olmalı, %d" % basarimlar.size())
	if basarimlar.size() == 8:
		dogrula(basarimlar[0] == "BASARIM_YAGMUR", "ilk başarım BASARIM_YAGMUR olmalı, '%s'" % basarimlar[0])
		dogrula(basarimlar[7] == "BASARIM_PATRON", "son başarım BASARIM_PATRON olmalı, '%s'" % basarimlar[7])
	ekran.sekme_sec("gorev")
	var gorevler: Array[String] = ekran.satir_idleri()
	dogrula(gorevler.size() == 6, "Görevler sekmesinde kademe grubu başına 1, toplam 6 satır olmalı, %d" % gorevler.size())
	ekran.free()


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
	dogrula(idler.has("GOREV_SKOR_2") and not idler.has("GOREV_SKOR_1") and not idler.has("GOREV_SKOR_3"),
		"300 puanda skor satırı 2. kademeyi göstermeli: %s" % [idler])
	dogrula(idler.has("GOREV_KALKAN_1"), "hiç kırılmamışken kalkan satırı 1. kademede olmalı: %s" % [idler])
	dogrula(ekran.ad_metni("GOREV_SKOR_2") == tr("GOREV_SKOR_2"), "satır şu anki kademenin adını göstermeli")
	var topla_dugme: Button = ekran.satir_topla_butonu("GOREV_SKOR_2")
	var rozet: OdulRozeti = topla_dugme.get_node_or_null("Rozet") if topla_dugme != null else null
	dogrula(rozet != null and rozet.metin() == "+2" and rozet.ikonlu(),
		"1. kademenin ödülü (+2) 2. kademe satırında toplanabilmeli")
	dogrula(ekran.topla("GOREV_SKOR_1"), "1. kademe toplanabilmeli")
	Kayit.gorev_sayaclari = {"skor_tek": 2500}
	ekran.sekme_sec("gorev")
	dogrula(ekran.satir_idleri().has("GOREV_SKOR_4"), "hepsi bitince satır son kademede kalmalı")
	ekran.free()
	_gorevleri_sifirla()


func test_topla_bakiyeyi_artirir() -> void:
	_gorevleri_sifirla()
	Kayit.gorev_sayaclari = {"skor_tek": 500}
	Kayit.mavi_ok = 0
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	dogrula(ekran.topla("GOREV_SKOR_2"), "biten görev toplanabilmeli")
	dogrula(Kayit.mavi_ok == 4, "toplama 4 mavi ok vermeli, %d" % Kayit.mavi_ok)
	dogrula(not ekran.topla("GOREV_SKOR_2"), "aynı görev ikinci kez toplanamamalı")
	dogrula(Kayit.mavi_ok == 4, "ikinci toplama bakiyeyi değiştirmemeli, %d" % Kayit.mavi_ok)
	dogrula(not ekran.topla("GOREV_SKOR_3"), "bitmemiş görev toplanamamalı")
	ekran.free()
	_gorevleri_sifirla()


func test_gizli_gorev_ad_gizli() -> void:
	_gorevleri_sifirla()
	var ekran := _ekran_olustur()
	if ekran == null:
		return
	ekran.sekme_sec("gorev")
	dogrula(ekran.ad_metni("GOREV_ILK_OK") == "???", "bitmemiş gizli görevin adı '???' olmalı, '%s'" % ekran.ad_metni("GOREV_ILK_OK"))
	dogrula(ekran.ad_metni("GOREV_SKOR_1") == tr("GOREV_SKOR_1"), "gizli olmayan görev adı çevrilmiş olmalı")
	Kayit.sayac_en_az("ilk_ok_olum", 1)
	ekran.sekme_sec("gorev")
	dogrula(ekran.ad_metni("GOREV_ILK_OK") == tr("GOREV_ILK_OK"),
		"biten gizli görevin adı görünmeli, '%s'" % ekran.ad_metni("GOREV_ILK_OK"))
	ekran.free()
	_gorevleri_sifirla()


# Ana menüdeki "Görevler" düğmesi ve pembe nokta gerçek sahnede (duman_durum) sınanır; burada
# ekranın yalnızca görev tarafı test edilir.

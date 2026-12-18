extends TestTemel

# Bumerang okunun yaşam döngüsü, çarpışma, varış/adillik hesabı ve oyun döngüsü testleri (5a).

const OK_BETIK := "res://scriptler/ok.gd"


func _bumerang_ok(yon: int = Yon.SAG, varis: float = 1.6) -> Node2D:
	var ok = ornek_olustur(OK_BETIK)
	if ok == null:
		return null
	ok.yon = yon
	ok.varis_suresi = varis
	if "bumerang" in ok:
		ok.bumerang = true
	return ok


func _sabit_rng(tohum: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	return rng


func _oyun_sahnesi_kur() -> Dictionary:
	var kayit_eski_yol: String = Kayit.dosya_yolu
	var kayit_eski_rekor: int = Kayit.rekor
	var kayit_eski_ogretilen: Array = Kayit.ogretilen.duplicate()
	var ses_eski: bool = Ses.acik
	Kayit.dosya_yolu = "user://test_bumerang_ayarlar.cfg"
	Kayit.rekor = 0
	Kayit.ogretilen.assign(["temel", "MAVI", "PINGPONG", "GIRDAP", "ALDATMACA", "KISKAC", "KUSATMA"])
	Ses.acik_ayarla(false)
	var sahne: Node2D = load("res://sahneler/oyun.tscn").instantiate()
	sahne.arena = Arena.new(Vector2(1280, 800))
	sahne.arena_cizim = sahne.get_node("ArenaCizim")
	sahne.arena_cizim.arena = sahne.arena
	sahne.uretici = sahne.get_node("OkUretici")
	sahne.oklar = sahne.get_node("Oklar")
	sahne.kalkan = sahne.get_node("Kalkan")
	sahne.kalkan.arena = sahne.arena
	sahne.efektler = load("res://scriptler/efektler.gd").new()
	sahne.add_child(sahne.efektler)
	sahne.kaybetme = Kaybetme.new()
	sahne.add_child(sahne.kaybetme)
	sahne.hayalet = load("res://scriptler/hayalet_gosterim.gd").new()
	sahne.add_child(sahne.hayalet)
	sahne.hud = sahne.get_node("Arayuz/Hud")
	sahne.hud.skor_kutusu = sahne.hud.get_node("SkorKutusu")
	sahne.hud.duraklat_butonu = sahne.hud.get_node("DuraklatButonu")
	sahne.hud.geri_sayim = sahne.hud.get_node("GeriSayim")
	sahne.hud.saldiri_duyurusu = sahne.hud.get_node("SaldiriDuyurusu")
	sahne.hud.tanitim = sahne.hud.get_node("Tanitim")
	sahne.hud.tanitim_baslik = sahne.hud.get_node("Tanitim/TanitimBaslik")
	sahne.hud.tanitim_aciklama = sahne.hud.get_node("Tanitim/TanitimAciklama")
	sahne.hud.sira_sende = sahne.hud.get_node("SiraSende")
	sahne.hud._ready()
	sahne.ana_menu = sahne.get_node("Arayuz/AnaMenu")
	sahne.bolumler_ekrani = sahne.get_node("Arayuz/BolumlerEkrani")
	sahne.pause_ekrani = sahne.get_node("Arayuz/PauseEkrani")
	sahne.bitis_ekrani = sahne.get_node("Arayuz/BitisEkrani")
	sahne.ayarlar_ekrani = sahne.get_node("Arayuz/AyarlarEkrani")
	sahne.durum = Durum.OYUN
	sahne.skor = 0
	sahne.gecen_sure = 0.0
	return {
		"sahne": sahne,
		"yol": kayit_eski_yol,
		"rekor": kayit_eski_rekor,
		"ogretilen": kayit_eski_ogretilen,
		"ses": ses_eski,
	}


func _oyun_sahnesi_kapat(baglam: Dictionary) -> void:
	var sahne: Node = baglam["sahne"]
	if is_instance_valid(sahne):
		sahne.free()
	Kayit.dosya_yolu = baglam["yol"]
	Kayit.rekor = baglam["rekor"]
	Kayit.ogretilen.assign(baglam["ogretilen"])
	Ses.acik_ayarla(baglam["ses"])


func test_bumerang_durum_gecisleri() -> void:
	var ok = _bumerang_ok(Yon.SAG, 1.6)
	if ok == null:
		return
	if not ("bumerang" in ok) or not ("bumerang_durum" in ok) or not ok.has_method("sek"):
		dogrula(false, "Ok üzerinde bumerang / bumerang_durum / sek() tanımlı değil")
		ok.free()
		return
	var b = load(OK_BETIK)
	dogrula(ok.bumerang_durum == b.BumerangDurum.RUZGARLI, "bumerang ok RUZGARLI başlamalı")
	ok.oran = Arena.KALKAN_VARIS_ORANI
	ok.sek()
	dogrula(ok.bumerang_durum == b.BumerangDurum.SEKIYOR, "sek() sonrası SEKIYOR olmalı")
	var onceki_oran: float = ok.oran
	ok.ilerle(0.05)
	dogrula(ok.oran > onceki_oran, "SEKIYOR iken oran dışarı doğru artmalı: %.4f → %.4f" % [onceki_oran, ok.oran])
	# Sekme bitince beklemeden doğrudan DONUYOR aşamasına geçmeli.
	var dondu := false
	var adim := 0.02
	for i in 200:
		ok.ilerle(adim)
		if ok.bumerang_durum == b.BumerangDurum.DONUYOR:
			dondu = true
			break
	dogrula(dondu, "SEKIYOR → DONUYOR geçişi görülmeli")
	var donus_orani: float = ok.oran
	ok.ilerle(0.1)
	dogrula(ok.oran < donus_orani, "DONUYOR iken oran merkeze doğru azalmalı: %.4f → %.4f" % [donus_orani, ok.oran])
	ok.free()


func test_bumerang_kesintisiz_duraklama_yok() -> void:
	var b = load(OK_BETIK)
	for dt in [1.0 / 60.0, 1.0 / 30.0]:
		var ok = _bumerang_ok(Yon.SAG, 0.7)
		ok.oran = Arena.KALKAN_VARIS_ORANI
		ok.sek()
		var onceki_oran: float = ok.oran
		var sifir_adim_sayisi := 0
		var dondu_an := -1.0
		var gecen := 0.0
		for i in int(ceilf((Bumerang.DONUS_GECIKMESI + 0.3) / dt)):
			ok.ilerle(dt)
			gecen += dt
			if absf(ok.oran - onceki_oran) < 0.00001:
				sifir_adim_sayisi += 1
			onceki_oran = ok.oran
			if dondu_an < 0.0 and ok.bumerang_durum == b.BumerangDurum.DONUYOR:
				dondu_an = gecen
		dogrula(sifir_adim_sayisi == 0,
			"dt=%.4f: hiçbir karede hız sıfır (duraklama) olmamalı, %d duraklama karesi" % [dt, sifir_adim_sayisi])
		dogrula(dondu_an > 0.0 and absf(dondu_an - Bumerang.DONUS_GECIKMESI) <= dt + 0.001,
			"dt=%.4f: DONUYOR geçişi DONUS_GECIKMESI (%.2f) anında olmalı, %.3f" % [dt, Bumerang.DONUS_GECIKMESI, dondu_an])
		ok.free()


func test_bumerang_sekme_bekleme_suresi_kare_hizindan_bagimsiz() -> void:
	var b = load(OK_BETIK)
	if not ("BUMERANG_DONUS_GECIKMESI" in b):
		dogrula(false, "Ok.BUMERANG_DONUS_GECIKMESI tanımlı değil")
		return
	var gecikme: float = b.BUMERANG_DONUS_GECIKMESI
	var hedef_toplam: float = gecikme + 0.25  # Sekme+bekleme + 0.25 sn dönüş.
	var diziler: Array = [
		[],  # 60 fps
		[],  # 30 fps
		[0.011, 0.047, 0.016, 0.083, 0.009, 0.052, 0.031, 0.064],  # düzensiz tekrarlı
	]
	# 60 fps ve 30 fps ile hedef_toplam'a tam ulaşan diziler kur.
	var t60 := 0.0
	while t60 < hedef_toplam - 0.0001:
		var d: float = minf(1.0 / 60.0, hedef_toplam - t60)
		diziler[0].append(d)
		t60 += d
	var t30 := 0.0
	while t30 < hedef_toplam - 0.0001:
		var d: float = minf(1.0 / 30.0, hedef_toplam - t30)
		diziler[1].append(d)
		t30 += d
	var duzensiz: Array = []
	var td := 0.0
	var idx := 0
	var oruntu: Array = diziler[2]
	while td < hedef_toplam - 0.0001:
		var d: float = minf(oruntu[idx % oruntu.size()], hedef_toplam - td)
		duzensiz.append(d)
		td += d
		idx += 1
	diziler[2] = duzensiz

	var oranlar: Array[float] = []
	for dizi in diziler:
		var ok = _bumerang_ok(Yon.YUKARI, 1.6)
		ok.oran = Arena.KALKAN_VARIS_ORANI
		ok.sek()
		for d: float in dizi:
			ok.ilerle(d)
		dogrula(ok.bumerang_durum == b.BumerangDurum.DONUYOR,
			"gecikme + 0.25 sn sonra DONUYOR olmalı")
		oranlar.append(ok.oran)
		ok.free()
	dogrula(absf(oranlar[0] - oranlar[1]) < 0.0005,
		"60 fps (%.5f) ve 30 fps (%.5f) aynı konuma ulaşmalı" % [oranlar[0], oranlar[1]])
	dogrula(absf(oranlar[0] - oranlar[2]) < 0.0005,
		"60 fps (%.5f) ve düzensiz delta (%.5f) aynı konuma ulaşmalı" % [oranlar[0], oranlar[2]])


func test_bumerang_donuste_yavas() -> void:
	var b = load(OK_BETIK)
	var ruzgarli = _bumerang_ok(Yon.SAG, 1.6)
	var donen = _bumerang_ok(Yon.SAG, 1.6)
	if ruzgarli == null or not ("bumerang_durum" in donen):
		dogrula(false, "Ok.bumerang_durum yok")
		if ruzgarli != null:
			ruzgarli.free()
		if donen != null:
			donen.free()
		return
	ruzgarli.oran = 0.8
	donen.oran = 0.8
	donen.bumerang_durum = b.BumerangDurum.DONUYOR
	ruzgarli.ilerle(0.4)
	donen.ilerle(0.4)
	var yol_ilk: float = 0.8 - ruzgarli.oran
	var yol_donus: float = 0.8 - donen.oran
	dogrula(yol_donus < yol_ilk,
		"dönen bumerang ilkinden yavaş olmalı (ilk=%.4f, donus=%.4f)" % [yol_ilk, yol_donus])
	dogrula(is_equal_approx(yol_ilk / yol_donus, b.BUMERANG_DONUS_SURE_CARPANI),
		"hız oranı BUMERANG_DONUS_SURE_CARPANI'na eşit olmalı")
	ruzgarli.free()
	donen.free()


func test_bumerang_sekiyor_ve_bekliyor_carpisma_yok() -> void:
	var b = load(OK_BETIK)
	var ok = _bumerang_ok(Yon.SAG, 1.6)
	if ok == null or not ("bumerang_durum" in ok):
		dogrula(false, "Ok.bumerang_durum yok")
		if ok != null:
			ok.free()
		return
	var arena := Arena.new(Vector2(720, 720))
	ok.bumerang_durum = b.BumerangDurum.SEKIYOR
	dogrula(Carpisma.ok_kontrol(ok, arena.kalkan_yaricapi - 1.0, Yon.SAG, arena, true) == Carpisma.Sonuc.DEVAM,
		"SEKIYOR iken kalkan yarıçapında çarpışma olmamalı")
	dogrula(Carpisma.ok_kontrol(ok, arena.kalp_yaricapi - 1.0, Yon.SOL, arena, false) == Carpisma.Sonuc.DEVAM,
		"SEKIYOR iken kalp yarıçapında çarpışma olmamalı")
	ok.bumerang_durum = b.BumerangDurum.DONUYOR
	dogrula(Carpisma.ok_kontrol(ok, arena.kalkan_yaricapi - 1.0, Yon.SAG, arena, false) == Carpisma.Sonuc.BLOK,
		"DONUYOR iken kalkan yarıçapında BLOK dönmeli")
	dogrula(Carpisma.ok_kontrol(ok, arena.kalp_yaricapi - 1.0, Yon.SOL, arena, false) == Carpisma.Sonuc.VURUS,
		"DONUYOR iken kalp yarıçapında VURUS dönmeli")
	ok.free()


func test_bumerang_mavi_ve_isirik_olmaz() -> void:
	var ok_mavi = _bumerang_ok(Yon.SAG, 1.6)
	var ok_isirik = _bumerang_ok(Yon.SOL, 1.6)
	if ok_mavi == null or not ok_mavi.has_method("bumerang_ruzgarli_mi"):
		dogrula(false, "Ok.bumerang_ruzgarli_mi() yok")
		if ok_mavi != null:
			ok_mavi.free()
		if ok_isirik != null:
			ok_isirik.free()
		return
	ok_mavi.mavi = true
	ok_isirik.isirik = true
	dogrula(not ok_mavi.bumerang_ruzgarli_mi(), "mavi ok bumerang olmamalı")
	dogrula(not ok_isirik.bumerang_ruzgarli_mi(), "Kıskaç ısırık oku bumerang olmamalı")
	ok_mavi.free()
	ok_isirik.free()


func test_bumerang_kalan_sure_ve_siradaki() -> void:
	var b = load(OK_BETIK)
	var bm = _bumerang_ok(Yon.SAG, 1.6)
	if bm == null or not ("bumerang_durum" in bm):
		dogrula(false, "Ok.bumerang_durum yok")
		if bm != null:
			bm.free()
		return
	# RUZGARLI: normal hesap
	bm.oran = 0.5
	var beklenen_ilk: float = (0.5 - Arena.KALP_VARIS_ORANI) * 1.6
	dogrula(is_equal_approx(bm.kalan_sure(), beklenen_ilk),
		"RUZGARLI kalan_sure %.4f olmalı, %.4f" % [beklenen_ilk, bm.kalan_sure()])

	# SEKIYOR / BEKLIYOR: kalan gecikme + dönüşte kalbe varış
	bm.oran = Arena.KALKAN_VARIS_ORANI
	bm.sek()
	var gecen := 0.3
	bm.ilerle(gecen)
	var donus_sure: float = (b.BUMERANG_SEKME_ORANI - Arena.KALP_VARIS_ORANI) * 1.6 * b.BUMERANG_DONUS_SURE_CARPANI
	var beklenen_sek: float = (b.BUMERANG_DONUS_GECIKMESI - gecen) + donus_sure
	dogrula(is_equal_approx(bm.kalan_sure(), beklenen_sek),
		"SEKIYOR/BEKLIYOR kalan_sure %.4f olmalı, %.4f" % [beklenen_sek, bm.kalan_sure()])

	# SEKIYOR aşamasında siradaki() sıralamasını sına.
	dogrula(bm.bumerang_durum == b.BumerangDurum.SEKIYOR, "SEKIYOR aşamasında olmalı")
	var hizli_normal = ornek_olustur(OK_BETIK)
	hizli_normal.yon = Yon.SOL
	hizli_normal.varis_suresi = 1.0
	hizli_normal.oran = 0.8  # ~0.69 sn, bekleyen bumerangdan önce varır.
	dogrula(b.siradaki([bm, hizli_normal]) == hizli_normal,
		"duran bumerangdan önce varacak normal ok siradaki() olmalı")

	var cok_yavas = ornek_olustur(OK_BETIK)
	cok_yavas.yon = Yon.YUKARI
	cok_yavas.varis_suresi = 10.0
	cok_yavas.oran = 0.95  # ~8.4 sn, bumerangdan sonra varır.
	dogrula(b.siradaki([bm, cok_yavas]) == bm,
		"bumerang diğer oktan önce varacaksa siradaki() bumerang olmalı")

	# DONUYOR: yavaş hızla normal hesap
	while bm.bumerang_durum != b.BumerangDurum.DONUYOR:
		bm.ilerle(0.02)
	var beklenen_don: float = (bm.oran - Arena.KALP_VARIS_ORANI) * 1.6 * b.BUMERANG_DONUS_SURE_CARPANI
	dogrula(is_equal_approx(bm.kalan_sure(), beklenen_don),
		"DONUYOR kalan_sure %.4f olmalı, %.4f" % [beklenen_don, bm.kalan_sure()])
	bm.free()
	hizli_normal.free()
	cok_yavas.free()


func test_saldiri_akisi_bumerang_varis_ve_adillik() -> void:
	var b = load(OK_BETIK)
	if not b.has_method("bumerang_ikinci_varis_suresi"):
		dogrula(false, "Ok.bumerang_ikinci_varis_suresi() yok")
		return
	var akis := SaldiriAkisi.new(_sabit_rng(42), 10.0)
	var t := 100.0
	var tanim := {
		"ad": "BUMERANG_TEST",
		"giris": 0.0,
		"bumerang": true,
		"adimlar": [[0, 1.0]],
	}
	akis.saldiri_kur(tanim, t)
	var uyari_olayi: Dictionary = {}
	var saat := 0.0
	for i in 60:
		for olay: Dictionary in akis.ilerle(0.05, t):
			if olay["tur"] == "uyari":
				uyari_olayi = olay
		saat += 0.05
		if not uyari_olayi.is_empty():
			break
	dogrula(not uyari_olayi.is_empty() and bool(uyari_olayi.get("bumerang", false)),
		"bumerang saldırısı bumerang=true uyarısı üretmeli")
	var ok_varis: float = Zorluk.varis_suresi(t)
	var ilk_varis_suresi: float = SaldiriAkisi.UYARI_SURESI + ok_varis * Arena.KALP_YOL_ORANI
	# İlk geliş bittiğinde (bumerang sekmiş ve beklerken/dönerken) saldırı bitmiş sayılmamalı!
	var bekle_sure := ilk_varis_suresi + 0.15
	var adimlar := int(ceilf(bekle_sure / 0.05))
	for i in adimlar:
		akis.bekle(0.05)
	dogrula(akis.saldiri_kalan_varis() > 0.5,
		"bumerang ilk gelişinden sonra saldiri_kalan_varis() > 0 olmalı, %.3f" % akis.saldiri_kalan_varis())
	dogrula(akis.kalan_varis() > 0.5,
		"bumerang ilk gelişinden sonra kalan_varis() > 0 olmalı, %.3f" % akis.kalan_varis())
	# Bumerangın ikinci varış anına çakışacak yeni bir ok adillikle ertelenmeli.
	var ikinci_an: float = akis._saat + akis.kalan_varis()
	var diger_yon: int = (int(uyari_olayi["yon"]) + 1) % 4
	var gecikme: float = Saldiri.gereken_gecikme(ikinci_an, diger_yon, akis._varislar)
	dogrula(gecikme >= Saldiri.ASGARI_FARKLI_YON - 0.001,
		"bumerangın dönüşüyle çakışan ok adillikle ertelenmeli: %.3f" % gecikme)
	# İkinci geliş de geçince 0 olmalı.
	var kalan_iki: float = akis.saldiri_kalan_varis() + 0.1
	akis.bekle(kalan_iki)
	dogrula(is_equal_approx(akis.saldiri_kalan_varis(), 0.0),
		"bumerang ikinci gelişinden sonra saldiri_kalan_varis() 0 olmalı, %.3f" % akis.saldiri_kalan_varis())


func test_oyun_bumerang_iki_vurus_iki_blok_ve_silinme() -> void:
	var baglam := _oyun_sahnesi_kur()
	var sahne: Node2D = baglam["sahne"]
	var b = load(OK_BETIK)
	if not ("BumerangDurum" in b):
		dogrula(false, "Ok.BumerangDurum yok")
		_oyun_sahnesi_kapat(baglam)
		return
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.varis_suresi = 1.6
	ok.bumerang = true
	ok.oran = Arena.KALKAN_VARIS_ORANI + 0.01
	sahne.kalkan.cevir(Yon.SAG)
	sahne.oklar.add_child(ok)
	ok.guncelle(sahne.arena)

	var bas_skor: int = sahne.skor
	# İlk vuruş: kalkan yarıçapına girsin.
	sahne._oklari_ilerlet(0.05)
	dogrula(not ok.is_queued_for_deletion(), "rüzgarlı bumerang ilk blokta silinmemeli")
	dogrula(ok.bumerang_durum == b.BumerangDurum.SEKIYOR, "ilk blokta SEKIYOR olmalı")
	dogrula(sahne.skor == bas_skor + 1, "ilk blok skoru +1 artırmalı: %d → %d" % [bas_skor, sahne.skor])

	# Sekme + bekleme + dönüş: ikinci kez kalkana gelene kadar ilerlet.
	var ikinci_silindi := false
	for i in 300:
		sahne._oklari_ilerlet(0.03)
		if ok.is_queued_for_deletion():
			ikinci_silindi = true
			break
	dogrula(ikinci_silindi, "dönen bumerang ikinci blokta silinmeli")
	dogrula(sahne.skor == bas_skor + 2, "iki vuruş toplam +2 skor vermeli: %d → %d" % [bas_skor, sahne.skor])
	_oyun_sahnesi_kapat(baglam)


func test_oyun_bumerang_ayna_kalkani() -> void:
	var baglam := _oyun_sahnesi_kur()
	var sahne: Node2D = baglam["sahne"]
	var b = load(OK_BETIK)
	if not ("BumerangDurum" in b):
		dogrula(false, "Ok.BumerangDurum yok")
		_oyun_sahnesi_kapat(baglam)
		return
	sahne.cifte.hak_ver()
	sahne.cifte.ac()
	sahne.kalkan.cevir(Yon.SOL)  # Asıl kalkan SOL, ayna kalkanı SAG'a bakar.
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.varis_suresi = 1.6
	ok.bumerang = true
	ok.oran = Arena.KALKAN_VARIS_ORANI + 0.01
	sahne.oklar.add_child(ok)
	ok.guncelle(sahne.arena)

	var bas_skor: int = sahne.skor
	sahne._oklari_ilerlet(0.05)
	dogrula(not ok.is_queued_for_deletion(), "ayna kalkanı rüzgarlı bumerangı silmemeli")
	dogrula(ok.bumerang_durum == b.BumerangDurum.SEKIYOR, "ayna kalkanı rüzgarlı bumerangı sektirmeli")
	dogrula(sahne.skor == bas_skor + 1, "ayna ilk bloğu skoru +1 artırmalı")

	var silindi := false
	for i in 300:
		sahne._oklari_ilerlet(0.03)
		if ok.is_queued_for_deletion():
			silindi = true
			break
	dogrula(silindi, "ayna kalkanı dönen bumerangı silmeli")
	dogrula(sahne.skor == bas_skor + 2, "ayna ile iki vuruş toplam +2 skor vermeli")
	_oyun_sahnesi_kapat(baglam)


func test_oyun_bumerang_cevre_kalkani() -> void:
	var baglam := _oyun_sahnesi_kur()
	var sahne: Node2D = baglam["sahne"]
	var b = load(OK_BETIK)
	if not ("BumerangDurum" in b):
		dogrula(false, "Ok.BumerangDurum yok")
		_oyun_sahnesi_kapat(baglam)
		return
	# 1) Rüzgarlı bumerang çevre kalkanına çarparsa: halka harcanır ama ok yaşar ve seker.
	sahne.cifte.halka_var = true
	sahne.kalkan.cevir(Yon.SOL)  # Ok SAG'dan geliyor, kalkan bakmıyor.
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.varis_suresi = 1.6
	ok.bumerang = true
	ok.oran = Arena.KALP_VARIS_ORANI + 0.005
	sahne.oklar.add_child(ok)
	ok.guncelle(sahne.arena)

	sahne._oklari_ilerlet(0.05)
	dogrula(sahne.durum == Durum.OYUN, "çevre kalkanı varken oyun sürmeli")
	dogrula(not sahne.cifte.halka_var, "çevre kalkanı harcanmalı")
	dogrula(not ok.is_queued_for_deletion(), "rüzgarlı bumerang çevre kalkanında yok olmamalı")
	dogrula(ok.bumerang_durum == b.BumerangDurum.SEKIYOR, "rüzgarlı bumerang çevre kalkanından sekmeli")

	# 2) Dönen bumerang çevre kalkanına çarparsa: halka harcanır ve ok yutulur (silinir).
	sahne.cifte.halka_var = true
	ok.bumerang_durum = b.BumerangDurum.DONUYOR
	ok.oran = Arena.KALP_VARIS_ORANI + 0.005
	sahne._oklari_ilerlet(0.05)
	dogrula(sahne.durum == Durum.OYUN, "dönen bumerangda çevre kalkanı oyunu kurtarmalı")
	dogrula(not sahne.cifte.halka_var, "dönen bumerangda çevre kalkanı harcanmalı")
	dogrula(ok.is_queued_for_deletion(), "dönen bumerang çevre kalkanında yutulmalı (silinmeli)")
	_oyun_sahnesi_kapat(baglam)


func test_oyun_bumerang_kalkan_yokken_olum() -> void:
	var b = load(OK_BETIK)
	if not ("BumerangDurum" in b):
		dogrula(false, "Ok.BumerangDurum yok")
		return
	# 1) Rüzgarlı bumerang kalkan/halka yokken çekirdeğe değerse oyun biter.
	var b1 := _oyun_sahnesi_kur()
	var s1: Node2D = b1["sahne"]
	s1.cifte.halka_var = false
	s1.kalkan.cevir(Yon.SOL)
	var ok1 := Ok.new()
	ok1.yon = Yon.SAG
	ok1.varis_suresi = 1.6
	ok1.bumerang = true
	ok1.oran = Arena.KALP_VARIS_ORANI + 0.005
	s1.oklar.add_child(ok1)
	ok1.guncelle(s1.arena)
	s1._oklari_ilerlet(0.05)
	dogrula(s1.durum == Durum.BITTI, "rüzgarlı bumerang çekirdeğe değince oyun bitmeli")
	_oyun_sahnesi_kapat(b1)

	# 2) Dönen bumerang kalkan/halka yokken çekirdeğe değerse oyun biter.
	var b2 := _oyun_sahnesi_kur()
	var s2: Node2D = b2["sahne"]
	s2.cifte.halka_var = false
	s2.kalkan.cevir(Yon.SOL)
	var ok2 := Ok.new()
	ok2.yon = Yon.SAG
	ok2.varis_suresi = 1.6
	ok2.bumerang = true
	ok2.bumerang_durum = b.BumerangDurum.DONUYOR
	ok2.oran = Arena.KALP_VARIS_ORANI + 0.005
	s2.oklar.add_child(ok2)
	ok2.guncelle(s2.arena)
	s2._oklari_ilerlet(0.05)
	dogrula(s2.durum == Durum.BITTI, "dönen bumerang çekirdeğe değince oyun bitmeli")
	_oyun_sahnesi_kapat(b2)


# --- Görev 5b: Sarı / okunurluk testleri ---

func test_bumerang_yalanci_sari_hizli_oku_saklar() -> void:
	var b = load(OK_BETIK)
	var bm = _bumerang_ok(Yon.SAG, 1.6)
	var hizli = ornek_olustur(OK_BETIK)
	if bm == null or hizli == null or not b.has_method("siradaki_isaretle"):
		dogrula(false, "Ok.siradaki_isaretle() yok")
		if bm != null:
			bm.free()
		if hizli != null:
			hizli.free()
		return
	bm.yalanci = true
	bm.aldatmaca = true
	hizli.yon = Yon.SAG
	hizli.varis_suresi = 0.8
	hizli.aldatmaca = true
	hizli.oran = 0.5  # ~0.31 sn, bumerangdan çok önce varır.
	# 1) Bumerang sekerken: sarı bumerangda (soluk), hızlı düz ok beyaz kalır.
	bm.oran = Arena.KALKAN_VARIS_ORANI
	bm.sek()
	bm.ilerle(0.2)
	dogrula(b.siradaki([bm, hizli]) == bm, "yalancı bumerang varken siradaki() bumerang olmalı")
	b.siradaki_isaretle([bm, hizli], 3)
	dogrula(not hizli.siradaki_mi and not hizli.soluk_siradaki_mi, "sollayan hızlı düz ok beyaz kalmalı")
	dogrula(bm.soluk_siradaki_mi and not bm.siradaki_mi, "bekleyen bumerang soluk sarı olmalı")
	dogrula(bm.renk_anahtari() == "siradaki_ok_3", "bekleyen bumerang kademe rengini kullanmalı")
	# 2) Bumerang dönerken (DONUYOR): yalancı kuralı sürer, dönen bumerang tam parlak sarı olur.
	while bm.bumerang_durum != b.BumerangDurum.DONUYOR:
		bm.ilerle(0.02)
	b.siradaki_isaretle([bm, hizli], 3)
	dogrula(bm.siradaki_mi and not bm.soluk_siradaki_mi, "dönen yalancı bumerang tam parlak sarı olmalı")
	dogrula(not hizli.siradaki_mi, "dönen yalancı bumerang varken aynı saldırının hızlı oku beyaz kalmalı")
	bm.free()
	hizli.free()


func test_bumerang_yalanci_baska_saldiri_okunu_saklamaz() -> void:
	var b = load(OK_BETIK)
	var bm = _bumerang_ok(Yon.SAG, 1.6)
	var serbest = ornek_olustur(OK_BETIK)
	if bm == null or serbest == null or not b.has_method("siradaki_isaretle"):
		dogrula(false, "Ok.siradaki_isaretle() yok")
		if bm != null:
			bm.free()
		if serbest != null:
			serbest.free()
		return
	bm.yalanci = true
	bm.aldatmaca = true
	bm.oran = Arena.KALKAN_VARIS_ORANI
	bm.sek()
	serbest.yon = Yon.SOL
	serbest.varis_suresi = 0.8
	serbest.oran = 0.5  # aldatmaca = false; bumerangdan önce varır.
	dogrula(b.siradaki([bm, serbest]) == serbest, "başka saldırı/serbest oku önce varacaksa sarı dürüst olmalı")
	b.siradaki_isaretle([bm, serbest], 2)
	dogrula(serbest.siradaki_mi and not serbest.soluk_siradaki_mi, "önce varan serbest ok tam parlak sarı olmalı")
	dogrula(bm.soluk_siradaki_mi and not bm.siradaki_mi, "seken/bekleyen bumerang aynı anda soluk sarı kalmalı")
	bm.free()
	serbest.free()


func test_bekleyen_bumerang_soluk_hareket_eden_tam_parlak() -> void:
	var b = load(OK_BETIK)
	var b1 = _bumerang_ok(Yon.YUKARI, 1.6)
	var b2 = _bumerang_ok(Yon.SAG, 1.6)
	var hareketli = _bumerang_ok(Yon.ASAGI, 1.6)
	if b1 == null or not b.has_method("siradaki_isaretle") or not b1.has_method("cizim_alfasi"):
		dogrula(false, "Ok.siradaki_isaretle() veya Ok.cizim_alfasi() yok")
		for ok in [b1, b2, hareketli]:
			if ok != null:
				ok.free()
		return
	b1.oran = Arena.KALKAN_VARIS_ORANI
	b1.sek()
	b2.oran = Arena.KALKAN_VARIS_ORANI
	b2.sek()
	b2.ilerle(0.35)
	hareketli.oran = 0.7  # RUZGARLI ve en kısa sürede varacak.
	b.siradaki_isaretle([b1, b2, hareketli], 4)
	dogrula(hareketli.siradaki_mi and not hareketli.soluk_siradaki_mi, "hareket eden sıradaki ok tam parlak olmalı")
	dogrula(is_equal_approx(hareketli.cizim_alfasi(), 1.0), "tam parlak okun alfası 1.0 olmalı")
	dogrula(b1.soluk_siradaki_mi and not b1.siradaki_mi, "SEKIYOR bumerang 1 soluk sarı olmalı")
	dogrula(b2.soluk_siradaki_mi and not b2.siradaki_mi, "SEKIYOR bumerang 2 soluk sarı olmalı")
	dogrula(b1.cizim_alfasi() < 0.8 and b2.cizim_alfasi() < 0.8,
		"soluk bumerangların alfası düşük olmalı: %.2f, %.2f" % [b1.cizim_alfasi(), b2.cizim_alfasi()])
	dogrula(b1.renk_anahtari() == "siradaki_ok_4" and b2.renk_anahtari() == "siradaki_ok_4",
		"soluk bumeranglar tema sıradaki anahtarını kullanmalı")
	for ok in [b1, b2, hareketli]:
		ok.free()


func test_yalanci_kapali_bumerang_normal_siralanir() -> void:
	var b = load(OK_BETIK)
	var bm = _bumerang_ok(Yon.SAG, 1.6)
	var normal = ornek_olustur(OK_BETIK)
	if bm == null or normal == null or not b.has_method("siradaki_isaretle"):
		dogrula(false, "Ok.siradaki_isaretle() yok")
		if bm != null:
			bm.free()
		if normal != null:
			normal.free()
		return
	bm.yalanci = false
	bm.aldatmaca = false
	bm.oran = 0.9
	normal.yon = Yon.SOL
	normal.varis_suresi = 1.0
	normal.oran = 0.5
	dogrula(b.siradaki([bm, normal]) == normal, "yalancı kapalıyken önce varacak ok seçilmeli")
	b.siradaki_isaretle([bm, normal], 2)
	dogrula(normal.siradaki_mi and not bm.siradaki_mi, "yalancı kapalı bumerang sıradaki oku gizlememeli")
	bm.free()
	normal.free()


func test_saldiri_ac_bumerang_yalanci_sari() -> void:
	var tanim := {
		"ad": "BUMERANG_Y_TEST",
		"giris": 0.0,
		"bumerang": true,
		"yalanci_sari": true,
		"adimlar": [[0, 1.0], [1, 1.0]],
	}
	var adimlar: Array = Saldiri.ac(tanim, Yon.YUKARI, true, _sabit_rng(7))
	dogrula(adimlar.size() == 2, "2 adım açılmalı")
	for adim: Dictionary in adimlar:
		dogrula(bool(adim.get("bumerang", false)), "bumerang bayrağı açık olmalı")
		dogrula(bool(adim.get("yalanci", false)), "yalanci_sari=true bumerang adımları yalanci=true olmalı")
		dogrula(bool(adim.get("aldatmaca", false)), "yalanci_sari=true bumerang adımları aldatmaca=true olmalı")


# --- Görev 5c: Rüzgar kalkanı ve dağılma testleri ---

func test_bumerang_ruzgar_gorunurlugu_ve_dagilma() -> void:
	var normal = ornek_olustur(OK_BETIK)
	var bm = _bumerang_ok(Yon.SAG, 1.6)
	if bm == null or normal == null or not bm.has_method("ruzgar_gorunur") or not bm.has_method("ruzgar_dagiliyor_mu"):
		dogrula(false, "Ok.ruzgar_gorunur() veya Ok.ruzgar_dagiliyor_mu() yok")
		if normal != null:
			normal.free()
		if bm != null:
			bm.free()
		return
	dogrula(not normal.ruzgar_gorunur() and not normal.ruzgar_dagiliyor_mu(),
		"normal okta rüzgar ve dağılma olmamalı")
	dogrula(bm.ruzgar_gorunur(), "RUZGARLI bumerangda rüzgar görünür olmalı")
	dogrula(not bm.ruzgar_dagiliyor_mu(), "sek() öncesi dağılma başlamamalı")

	bm.oran = Arena.KALKAN_VARIS_ORANI
	bm.sek()
	dogrula(not bm.ruzgar_gorunur(), "sek() sonrası SEKIYOR durumunda rüzgar kalkanı kalkmalı")
	dogrula(bm.ruzgar_dagiliyor_mu(), "sek() sonrası rüzgar dağılması başlamalı")

	# Dağılma süresinin ortasında hâlâ sürüyor olmalı.
	var sure: float = Bumerang.RUZGAR_DAGILMA_SURESI
	bm.ilerle(sure * 0.5)
	dogrula(bm.ruzgar_dagiliyor_mu(), "dağılma süresinin yarısında hâlâ dağılıyor olmalı")

	# Süre bitince dağılma bitmeli.
	bm.ilerle(sure * 0.6)
	dogrula(not bm.ruzgar_dagiliyor_mu(), "dağılma süresi sonunda dağılma bitmeli")

	# BEKLIYOR ve DONUYOR durumlarında rüzgar ve dağılma kapalı olmalı.
	for i in 100:
		bm.ilerle(0.03)
		dogrula(not bm.ruzgar_gorunur(), "SEKIYOR/BEKLIYOR/DONUYOR sırasında rüzgar görünmemeli")
		dogrula(not bm.ruzgar_dagiliyor_mu(), "dağılma bittikten sonra tekrar açılmamalı")
	normal.free()
	bm.free()


func test_bumerang_ruzgar_rengi_tum_temalarda_var() -> void:
	if not ("RUZGAR_RENK_ANAHTARI" in Bumerang):
		dogrula(false, "Bumerang.RUZGAR_RENK_ANAHTARI tanımlı değil")
		return
	var anahtar: String = Bumerang.RUZGAR_RENK_ANAHTARI
	dogrula(not anahtar.is_empty(), "rüzgar tema anahtarı boş olmamalı")
	for tema_adi: String in Tema.SIRA:
		dogrula(Tema.TEMALAR[tema_adi].has(anahtar),
			"%s temasında '%s' anahtarı olmalı" % [tema_adi, anahtar])
		if Tema.TEMALAR[tema_adi].has(anahtar):
			var c: Color = Tema.renk_temadan(tema_adi, anahtar)
			dogrula(c.a > 0.0, "%s temasında '%s' rengi geçerli olmalı" % [tema_adi, anahtar])


# --- Görev 5d / Adım 10: BUMERANG figür saldırısı testleri ---

func test_bumerang_havuzda_250_sonrasi() -> void:
	var adlar_199: Array = Saldiri.havuz(199.9, true).map(func(t): return t["ad"])
	var adlar_200: Array = Saldiri.havuz(200.0, true).map(func(t): return t["ad"])
	dogrula(not adlar_199.has("BUMERANG"), "t < 200 iken BUMERANG havuzda olmamalı")
	dogrula(adlar_200.has("BUMERANG"), "t >= 200 iken BUMERANG havuzda olmalı")
	dogrula(Saldirilar.SIRA.has("BUMERANG") and Saldirilar.SIRA[-1] == "BUMERANG",
		"BUMERANG Bölümler sırasının (SIRA) en sonunda olmalı")


func test_bumerang_250_500_tek_figur_ve_uc_figur_gorulur() -> void:
	var tanim: Dictionary = Saldirilar.bul("BUMERANG")
	if tanim.is_empty():
		dogrula(false, "Saldirilar.bul('BUMERANG') boş")
		return
	var gorulen_figurler := {}
	for tohum in range(1, 35):
		var rng := _sabit_rng(tohum)
		var v: Dictionary = Saldiri.varyant(tanim, 260.0, rng)
		var adimlar: Array = Saldiri.ac(v, rng.randi_range(0, 3), rng.randi_range(0, 1) == 0, rng)
		# 2026-12-15: 250–500'de 2–3 figür zinciri (Kuşatma kadar kalkan hareketi); şekil ilk figürde denetlenir.
		dogrula(adimlar.size() % 4 == 0 and adimlar.size() / 4 >= 2 and adimlar.size() / 4 <= 3,
			"tohum %d: 250–500 2–3 figür (8 ya da 12 adım) olmalı, %d" % [tohum, adimlar.size()])
		if adimlar.size() < 4:
			continue
		var fig: String = String(adimlar[0].get("figur", ""))
		dogrula(fig in ["A", "B", "C"], "tohum %d: figür A/B/C olmalı, '%s'" % [tohum, fig])
		gorulen_figurler[fig] = true
		for a: Dictionary in adimlar:
			dogrula(not bool(a.get("yalanci", false)) and not bool(a.get("aldatmaca", false)),
				"BUMERANG saldırısında sarı dürüst (yalanci=false, aldatmaca=false) olmalı")
		var y0: int = int(adimlar[0]["yon"])
		var y1: int = int(adimlar[1]["yon"])
		var y2: int = int(adimlar[2]["yon"])
		var y3: int = int(adimlar[3]["yon"])
		match fig:
			"A":  # Çağrı/cevap: yan1(B) → yan2(düz), sonra yan3(B) → yan4(düz)
				dogrula(adimlar[0]["bumerang"] and not adimlar[1]["bumerang"] and adimlar[2]["bumerang"] and not adimlar[3]["bumerang"],
					"Figür A: [B, düz, B, düz] olmalı")
				dogrula(y0 != y1 and y2 != y3 and y0 != y2, "Figür A: farklı kenarlar kullanılmalı")
			"B":  # Örgü: X(B) ↔ karşı(B), sonra diğer eksen
				dogrula(adimlar[0]["bumerang"] and adimlar[1]["bumerang"] and adimlar[2]["bumerang"] and adimlar[3]["bumerang"],
					"Figür B: 4 bumerang olmalı")
				dogrula(y1 == Yon.ters(y0) and y3 == Yon.ters(y2) and y2 != y0 and y2 != y1,
					"Figür B: karşılıklı iki eksen olmalı: %s" % str([y0, y1, y2, y3]))
			"C":  # Yankı: X(B), X(B), sonra yeni kenar Y(B), Y(B)
				dogrula(adimlar[0]["bumerang"] and adimlar[1]["bumerang"] and adimlar[2]["bumerang"] and adimlar[3]["bumerang"],
					"Figür C: 4 bumerang olmalı")
				dogrula(y0 == y1 and y2 == y3 and y0 != y2,
					"Figür C: aynı kenardan çift + yeni kenardan çift olmalı: %s" % str([y0, y1, y2, y3]))
	dogrula(gorulen_figurler.has("A") and gorulen_figurler.has("B") and gorulen_figurler.has("C"),
		"250–500'de A, B, C'nin üçü de görülmeli: %s" % str(gorulen_figurler.keys()))


func test_bumerang_500_sonrasi_iki_uc_figur_zincir() -> void:
	var tanim: Dictionary = Saldirilar.bul("BUMERANG")
	if tanim.is_empty():
		dogrula(false, "Saldirilar.bul('BUMERANG') boş")
		return
	var zincir_boylari := {}
	for tohum in range(1, 35):
		var rng := _sabit_rng(tohum)
		var v: Dictionary = Saldiri.varyant(tanim, 520.0, rng)
		var adimlar: Array = Saldiri.ac(v, rng.randi_range(0, 3), rng.randi_range(0, 1) == 0, rng)
		var figur_sayisi: int = adimlar.size() / 4
		dogrula(adimlar.size() % 4 == 0 and figur_sayisi >= 3 and figur_sayisi <= 4,
			"500+: 3 veya 4 figür zinciri (12 veya 16 adım) olmalı, %d adım" % adimlar.size())
		zincir_boylari[figur_sayisi] = true
	dogrula(zincir_boylari.has(3) and zincir_boylari.has(4),
		"500+: hem 3 hem 4 figürlü zincirler görülmeli: %s" % str(zincir_boylari.keys()))


func test_bumerang_figurler_adillik_ihlali_yok_30_ve_60_fps() -> void:
	var tanim: Dictionary = Saldirilar.bul("BUMERANG")
	if tanim.is_empty():
		dogrula(false, "Saldirilar.bul('BUMERANG') boş")
		return
	var arena := Arena.new(Vector2(1280, 800))
	for t in [260.0, 520.0]:
		for dt in [1.0 / 60.0, 1.0 / 30.0]:
			for tohum in [1, 4, 7, 11, 15, 22]:
				var akis := SaldiriAkisi.new(_sabit_rng(tohum), 10.0)
				akis.saldiri_kur(tanim, t)
				var uretici: Node2D = load("res://scriptler/ok_uretici.gd").new()
				uretici.arena = arena
				uretici.baslat(akis)
				uretici.varis_suresi = Zorluk.varis_suresi(t)
				var aktif_oklar: Array[Ok] = []
				uretici.ok_dogdu.connect(func(ok: Ok) -> void: aktif_oklar.append(ok))
				var vuruslar: Array[Dictionary] = []
				var saat := 0.0
				for step in int(ceilf(24.0 / dt)):
					uretici.ilerle(dt, t)
					for ok: Ok in aktif_oklar.duplicate():
						ok.ilerle(dt)
						if not ok.bumerang_carpisma_kapali_mi() and ok.mesafe(arena) <= arena.kalkan_yaricapi:
							vuruslar.append({ "an": saat, "yon": ok.yon })
							if ok.bumerang_ruzgarli_mi():
								ok.sek()
							else:
								aktif_oklar.erase(ok)
								ok.free()
					saat += dt
					if akis.asama == SaldiriAkisi.Asama.SERBEST and aktif_oklar.is_empty():
						break
				for ok: Ok in aktif_oklar:
					ok.free()
				uretici.free()
				dogrula(vuruslar.size() >= 6, "t=%.0f dt=%.3f tohum=%d: vuruşlar gelmeli (%d)" % [t, dt, tohum, vuruslar.size()])
				for i in range(1, vuruslar.size()):
					var fark: float = float(vuruslar[i]["an"]) - float(vuruslar[i - 1]["an"])
					var sinir: float = Saldiri.ASGARI_AYNI_YON if vuruslar[i]["yon"] == vuruslar[i - 1]["yon"] else Saldiri.ASGARI_FARKLI_YON
					dogrula(fark >= sinir - dt - 0.005,
						"t=%.0f dt=%.3f tohum=%d adım %d: adillik ihlali (fark=%.3f < %.2f)" % [t, dt, tohum, i, fark, sinir])


func test_bumerang_sari_durust() -> void:
	var tanim: Dictionary = Saldirilar.bul("BUMERANG")
	if tanim.is_empty():
		dogrula(false, "Saldirilar.bul('BUMERANG') boş")
		return
	var arena := Arena.new(Vector2(1280, 800))
	var akis := SaldiriAkisi.new(_sabit_rng(5), 10.0)
	var t := 260.0
	akis.saldiri_kur(tanim, t)
	var uretici: Node2D = load("res://scriptler/ok_uretici.gd").new()
	uretici.arena = arena
	uretici.baslat(akis)
	uretici.varis_suresi = Zorluk.varis_suresi(t)
	var aktif_oklar: Array[Ok] = []
	uretici.ok_dogdu.connect(func(ok: Ok) -> void: aktif_oklar.append(ok))
	var dt := 1.0 / 60.0
	for step in 500:
		uretici.ilerle(dt, t)
		for ok: Ok in aktif_oklar.duplicate():
			ok.ilerle(dt)
			if not ok.bumerang_carpisma_kapali_mi() and ok.mesafe(arena) <= arena.kalkan_yaricapi:
				if ok.bumerang_ruzgarli_mi():
					ok.sek()
				else:
					aktif_oklar.erase(ok)
					ok.free()
		if not aktif_oklar.is_empty():
			var s: Ok = Ok.siradaki(aktif_oklar)
			var gercek: Ok = aktif_oklar[0]
			for ok: Ok in aktif_oklar:
				if ok.kalan_sure() < gercek.kalan_sure():
					gercek = ok
			dogrula(s == gercek, "sarı her an gerçekten ilk varacak okta olmalı")
		if akis.asama == SaldiriAkisi.Asama.SERBEST and aktif_oklar.is_empty():
			break
	for ok: Ok in aktif_oklar:
		ok.free()
	uretici.free()


func test_bumerang_saldirisi_kusursuz_bot() -> void:
	var tanim: Dictionary = Saldirilar.bul("BUMERANG")
	if tanim.is_empty():
		dogrula(false, "Saldirilar.bul('BUMERANG') boş")
		return
	for durum_veri in [[260.0, 2], [260.0, 5], [260.0, 9], [520.0, 3]]:
		var t: float = float(durum_veri[0])
		var tohum: int = int(durum_veri[1])
		var baglam := _oyun_sahnesi_kur()
		var sahne: Node2D = baglam["sahne"]
		sahne._bas_skor = Ilerleme.kademe_skoru(HizOku.kademe_bul(t))  # Zorluk skora bağlı (2026-12-18 §6.1).
		var akis := SaldiriAkisi.new(_sabit_rng(tohum), 10.0)
		akis.saldiri_kur(tanim, t)
		sahne.uretici.arena = sahne.arena
		sahne.uretici.baslat(akis)
		sahne.uretici.varis_suresi = Zorluk.varis_suresi(t)
		var bm_sayisi := [0]
		var duz_sayisi := [0]
		sahne.uretici.ok_dogdu.connect(func(ok: Ok) -> void:
			if ok.bumerang:
				bm_sayisi[0] += 1
			else:
				duz_sayisi[0] += 1
			sahne.oklar.add_child(ok)
			ok.guncelle(sahne.arena)
		)
		var bas_skor: int = sahne.skor
		var dt := 1.0 / 60.0
		for step in 1500:
			var en_yakin: Ok = null
			for ok: Ok in sahne.oklar.get_children():
				if ok.is_queued_for_deletion() or ok.bumerang_carpisma_kapali_mi():
					continue
				if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
					en_yakin = ok
			if en_yakin != null:
				sahne.kalkan.cevir(en_yakin.yon)
			if not sahne._oklari_ilerlet(dt):
				break
			sahne.uretici.ilerle(dt, t)
			if akis.asama == SaldiriAkisi.Asama.SERBEST:
				var kalan_aktif := 0
				for ok: Ok in sahne.oklar.get_children():
					if not ok.is_queued_for_deletion():
						kalan_aktif += 1
				if kalan_aktif == 0:
					break
		var beklenen: int = 2 * bm_sayisi[0] + duz_sayisi[0]
		dogrula(sahne.durum == Durum.OYUN, "t=%.0f tohum=%d: kusursuz bot ölmemeli" % [t, tohum])
		dogrula(beklenen >= 6 and sahne.skor == bas_skor + beklenen,
			"t=%.0f tohum=%d: skor 2×B + düz (%d) olmalı, %d geldi" % [t, tohum, beklenen, sahne.skor - bas_skor])
		_oyun_sahnesi_kapat(baglam)


func test_bumerang_ceviri_var() -> void:
	var onceki: String = TranslationServer.get_locale()
	TranslationServer.set_locale("tr")
	dogrula(TranslationServer.translate("SALDIRI_BUMERANG") == "Bumerang",
		"TR çevirisi 'Bumerang' olmalı, '%s' geldi" % TranslationServer.translate("SALDIRI_BUMERANG"))
	TranslationServer.set_locale("en")
	dogrula(TranslationServer.translate("SALDIRI_BUMERANG") == "Boomerang",
		"EN çevirisi 'Boomerang' olmalı, '%s' geldi" % TranslationServer.translate("SALDIRI_BUMERANG"))
	TranslationServer.set_locale(onceki)




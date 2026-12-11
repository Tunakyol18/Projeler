extends TestTemel

# Nadir Mavi Ok: doğma olasılıkları, soğuma, yavaş varış, adillik boşluğu (0.35 sn),
# saldırı erteleme ve ilk doğuş hologram öğretici tetiklemesi.


func _sabit_rng(tohum: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	return rng


func test_mavi_bosluk_yon_fark_etmeksizin_korunur() -> void:
	if not ("ASGARI_MAVI_BOSLUK" in Saldiri):
		dogrula(false, "Saldiri.ASGARI_MAVI_BOSLUK tanımlı değil")
		return
	var mavi_an: float = 5.0
	var varislar: Array = [{ "an": mavi_an, "yon": Yon.SAG, "mavi": true }]
	# Aynı yönden gelen normal ok 0.15 sn yakınsa en az ASGARI_MAVI_BOSLUK sonraya itilmeli.
	var g_ayni: float = Saldiri.gereken_gecikme(5.15, Yon.SAG, varislar)
	dogrula(5.15 + g_ayni >= mavi_an + Saldiri.ASGARI_MAVI_BOSLUK - 0.001,
		"aynı yöndeki normal ok mavi oktan >= 0.35 sn uzak olmalı: %.3f" % (5.15 + g_ayni))
	# Farklı yönden gelen normal ok mavi oktan önce yakınsa yine itilmeli.
	var g_farkli: float = Saldiri.gereken_gecikme(4.85, Yon.SOL, varislar)
	dogrula(4.85 + g_farkli >= mavi_an + Saldiri.ASGARI_MAVI_BOSLUK - 0.001,
		"farklı yöndeki normal ok mavi oka çakışmamalı: %.3f" % (4.85 + g_farkli))
	# Yeni doğan mavi ok da mevcut normal oka yön fark etmeksizin 0.35 sn boşluk korumalı.
	var normal_varislar: Array = [{ "an": 5.0, "yon": Yon.YUKARI }]
	var g_mavi: float = Saldiri.gereken_gecikme(5.15, Yon.YUKARI, normal_varislar, true)
	dogrula(5.15 + g_mavi >= 5.0 + Saldiri.ASGARI_MAVI_BOSLUK - 0.001,
		"yeni mavi ok mevcut normal okla >= 0.35 sn boşluk korumalı: %.3f" % (5.15 + g_mavi))


func test_mavi_ok_kapaliysa_veya_saldirida_dogmaz() -> void:
	var akis := SaldiriAkisi.new(_sabit_rng(17), 5.0)
	if not ("mavi_ok_acik" in akis):
		dogrula(false, "SaldiriAkisi.mavi_ok_acik yok")
		return
	dogrula(not akis.mavi_ok_acik, "mavi_ok_acik varsayılan olarak false olmalı")
	var mavi_kapali := 0
	for i in 2000:
		for olay: Dictionary in akis.ilerle(0.1, 170.0):
			if olay.get("mavi", false):
				mavi_kapali += 1
	dogrula(mavi_kapali == 0, "mavi_ok_acik false iken mavi ok doğmamalı, %d doğdu" % mavi_kapali)

	# Açıkken bile saldırı aşamasında mavi ok doğmamalı.
	var akis2 := SaldiriAkisi.new(_sabit_rng(29), 3.0)
	akis2.mavi_ok_acik = true
	var saldirida_mavi := 0
	for i in 2500:
		var onceki_asama: int = akis2.asama
		for olay: Dictionary in akis2.ilerle(0.05, 170.0):
			if olay.get("mavi", false) and (onceki_asama == SaldiriAkisi.Asama.SALDIRI or akis2.asama == SaldiriAkisi.Asama.SALDIRI):
				saldirida_mavi += 1
	dogrula(saldirida_mavi == 0, "saldırı içinde mavi ok doğmamalı, %d doğdu" % saldirida_mavi)


func test_mavi_ok_kademeyle_artar_ve_soguma_uygular() -> void:
	var ornek := SaldiriAkisi.new(_sabit_rng(1), 10.0)
	if not ("mavi_ok_acik" in ornek):
		dogrula(false, "SaldiriAkisi.mavi_ok_acik yok")
		return
	var k1_mavi := 0
	var k4_mavi := 0
	var a1 := SaldiriAkisi.new(_sabit_rng(101), 600.0)
	a1.mavi_ok_acik = true
	for i in 6000:
		for olay: Dictionary in a1.ilerle(0.1, 5.0):
			if olay.get("mavi", false):
				k1_mavi += 1
	var a4 := SaldiriAkisi.new(_sabit_rng(101), 600.0)
	a4.mavi_ok_acik = true
	var son_mavi_an: float = -1000.0
	var soguma_ihlali := 0
	var hiz_hatasi := 0
	var t_saat := 0.0
	for i in 6000:
		for olay: Dictionary in a4.ilerle(0.1, 190.0):
			if olay["tur"] == "uyari":
				if olay.get("mavi", false):
					k4_mavi += 1
					if t_saat - son_mavi_an < SaldiriAkisi.MAVI_SOGUMA - 0.15:
						soguma_ihlali += 1
					son_mavi_an = t_saat
					if not is_equal_approx(float(olay["sure"]), SaldiriAkisi.MAVI_SURE_CARPANI):
						hiz_hatasi += 1
				else:
					if not is_equal_approx(float(olay["sure"]), 1.0):
						hiz_hatasi += 1
		t_saat += 0.1
	dogrula(k4_mavi > k1_mavi and k4_mavi >= 8,
		"4. kademede mavi ok belirgin biçimde daha sık çıkmalı (k1=%d, k4=%d)" % [k1_mavi, k4_mavi])
	dogrula(soguma_ihlali == 0, "mavi ok soğuma süresi (%s sn) ihlal edildi: %d" % [SaldiriAkisi.MAVI_SOGUMA, soguma_ihlali])
	dogrula(hiz_hatasi == 0, "mavi ok 1.55x yavaş, normal serbest oklar 1.0x hızda olmalı: %d hata" % hiz_hatasi)


func test_mavi_ok_yoldayken_normal_ok_cakismaz_ve_saldiri_ertelenir() -> void:
	var akis := SaldiriAkisi.new(_sabit_rng(77), 4.0)
	if not ("mavi_ok_acik" in akis):
		dogrula(false, "SaldiriAkisi.mavi_ok_acik yok")
		return
	akis.mavi_ok_acik = true
	var saat := 0.0
	var mavi_varislar: Array[float] = []
	var normal_varislar: Array[float] = []
	var erken_kart := 0
	var aktif_mavi_varis := -1.0
	var mavi_sonrasi_normal := 0
	var t := 170.0
	var taban_varis: float = Zorluk.varis_suresi(t) * Arena.KALP_YOL_ORANI
	for i in 4000:
		for olay: Dictionary in akis.ilerle(0.05, t):
			if olay["tur"] == "uyari":
				var v: float = saat + SaldiriAkisi.UYARI_SURESI + taban_varis * float(olay["sure"])
				if olay.get("mavi", false):
					mavi_varislar.append(v)
					aktif_mavi_varis = v
				else:
					normal_varislar.append(v)
					if saat < aktif_mavi_varis:
						mavi_sonrasi_normal += 1
			elif olay["tur"] == "kart":
				if saat < aktif_mavi_varis - 0.05:
					erken_kart += 1
		saat += 0.05
	dogrula(mavi_varislar.size() >= 2, "simülasyonda en az 2 mavi ok çıkmalı, %d çıktı" % mavi_varislar.size())
	dogrula(mavi_sonrasi_normal > 0, "mavi ok yoldayken normal oklar gelmeye devam etmeli")
	dogrula(erken_kart == 0, "mavi ok yoldayken saldırı kartı başlamamalı, %d kez başladı" % erken_kart)
	var cakisma := 0
	for mv: float in mavi_varislar:
		for nv: float in normal_varislar:
			if absf(mv - nv) < Saldiri.ASGARI_MAVI_BOSLUK - 0.06:
				cakisma += 1
	dogrula(cakisma == 0, "hiçbir normal ok mavi okla 0.35 sn içinde değmemeli, %d çakışma" % cakisma)


func test_ilk_mavi_okta_ogretici_tetiklenir_sonra_mavi_ok_dogar() -> void:
	var akis := SaldiriAkisi.new(_sabit_rng(55), 300.0)
	if not ("mavi_ogretici_bekle" in akis):
		dogrula(false, "SaldiriAkisi.mavi_ogretici_bekle yok")
		return
	akis.mavi_ok_acik = true
	var goruldu := [false]
	akis.mavi_ogretici_bekle = func() -> bool: return not goruldu[0]
	var ogretici_geldi := false
	var ogretici_aninda_alan_bos := false
	var ogretici_sonrasi_mavi := false
	var ogretici_oncesi_mavi := false
	for i in 5000:
		for olay: Dictionary in akis.ilerle(0.05, 170.0):
			if olay["tur"] == "mavi_ogretici":
				ogretici_geldi = true
				ogretici_aninda_alan_bos = akis.kalan_varis() <= 0.001
				goruldu[0] = true
			elif olay["tur"] == "uyari" and olay.get("mavi", false):
				if ogretici_geldi:
					ogretici_sonrasi_mavi = true
					break
				else:
					ogretici_oncesi_mavi = true
		if ogretici_sonrasi_mavi:
			break
	dogrula(not ogretici_oncesi_mavi, "öğretici görülmeden gerçek mavi ok doğmamalı")
	dogrula(ogretici_geldi, "ilk mavi okta mavi_ogretici olayı üretilmeli")
	dogrula(ogretici_aninda_alan_bos, "mavi_ogretici olayı alan boşaldığında gelmeli")
	dogrula(ogretici_sonrasi_mavi, "öğretici sonrası bekleyen gerçek mavi ok doğmalı")


func test_ok_siradaki_mavi_oku_atlar() -> void:
	var mavi_ok := Ok.new()
	if not ("mavi" in mavi_ok):
		dogrula(false, "Ok.mavi özelliği yok")
		mavi_ok.free()
		return
	mavi_ok.mavi = true
	mavi_ok.oran = 0.25
	mavi_ok.varis_suresi = 1.0
	var normal_ok := Ok.new()
	normal_ok.oran = 0.70
	normal_ok.varis_suresi = 1.0
	dogrula(mavi_ok.renk_anahtari() == "mavi_ok",
		"mavi ok renk anahtarı 'mavi_ok' olmalı, '%s'" % mavi_ok.renk_anahtari())
	dogrula(Ok.siradaki([mavi_ok, normal_ok]) == normal_ok,
		"Ok.siradaki() mavi oku atlayıp normal oku seçmeli")
	dogrula(Ok.siradaki([mavi_ok]) == null,
		"yalnızca mavi ok varken Ok.siradaki() null dönmeli")
	mavi_ok.free()
	normal_ok.free()


func test_mavi_topla_efekti_ilerler_ve_temizlenir() -> void:
	var efektler: Node2D = load("res://scriptler/efektler.gd").new()
	if not efektler.has_method("mavi_topla"):
		dogrula(false, "Efektler.mavi_topla() yok")
		efektler.free()
		return
	efektler.mavi_topla(Vector2(360.0, 360.0), 720.0)
	dogrula(efektler.kivilcimlar.size() > 0, "mavi_topla kıvılcım üretmeli")
	dogrula(efektler.halkalar.size() > 0, "mavi_topla genişleyen halka üretmeli")
	efektler.ilerle(1.2)
	dogrula(efektler.kivilcimlar.is_empty() and efektler.halkalar.is_empty(),
		"mavi_topla efektleri süre bitince temizlenmeli")
	efektler.free()


func test_mavi_ok_cizim_yuklenir() -> void:
	var yol := "res://scriptler/mavi_ok_cizim.gd"
	dogrula(ResourceLoader.exists(yol), "mavi_ok_cizim.gd bulunamadı")
	if not ResourceLoader.exists(yol):
		return
	var betik: Script = load(yol)
	dogrula(betik != null and betik.has_method("ikon_ciz") and betik.has_method("yildiz_ciz"),
		"MaviOkCizim.ikon_ciz ve yildiz_ciz tanımlı olmalı")


func test_mavi_ok_akis_tek_yavas_mavi_ok_verir() -> void:
	var yol := "res://scriptler/mavi_ok_akis.gd"
	dogrula(ResourceLoader.exists(yol), "mavi_ok_akis.gd bulunamadı")
	if not ResourceLoader.exists(yol):
		return
	var akis = load(yol).new(Yon.SAG)
	dogrula(not akis.bitti(), "başta bitti false olmalı")
	var erken: Array = akis.ilerle(0.2, 10.0)
	dogrula(erken.is_empty(), "OK_ANI dolmadan olay üretmemeli")
	var olaylar: Array = akis.ilerle(0.25, 10.0)
	dogrula(olaylar.size() == 1, "tek mavi ok olayı üretmeli, %d" % olaylar.size())
	if olaylar.size() == 1:
		var o: Dictionary = olaylar[0]
		dogrula(o["tur"] == "uyari" and o["yon"] == Yon.SAG and bool(o.get("mavi", false)),
			"sağdan mavi uyarı olayı olmalı: %s" % [o])
		dogrula(is_equal_approx(float(o["sure"]), SaldiriAkisi.MAVI_SURE_CARPANI),
			"mavi ok akışı yavaş çarpan kullanmalı: %s" % o["sure"])
	dogrula(akis.bitti(), "tek ok sonrası bitti true olmalı")


func test_hayalet_gosterim_mavi_oku_bilerek_iskalar() -> void:
	if not ResourceLoader.exists("res://scriptler/mavi_ok_akis.gd"):
		dogrula(false, "mavi_ok_akis.gd yok")
		return
	var hayalet: Node2D = load("res://scriptler/hayalet_gosterim.gd").new()
	hayalet._ready()
	var arena := Arena.new(Vector2(720.0, 1280.0))
	hayalet.baslat("MAVI_OK", 10.0, arena)
	dogrula(hayalet.kalkan.yon == Yon.SAG, "başlangıçta hayalet kalkan mavi okun yönünde (SAG) olmalı")
	var kacti := false
	for i in 120:
		hayalet.ilerle(0.05, 10.0)
		if hayalet.kalkan.yon != Yon.SAG:
			kacti = true
		if hayalet.bitti():
			break
	dogrula(kacti, "hayalet kalkan mavi ok yaklaşırken bilerek başka yöne çekilmeli")
	dogrula(hayalet.bitti(), "hayalet mavi ok gösterimi toplama sonrası tamamlanmalı")
	hayalet.free()


func _hud_kur(ekran: Vector2) -> Control:
	var hud: Control = load("res://arayuz/hud.tscn").instantiate()
	hud.skor_kutusu = hud.get_node("SkorKutusu")
	hud.duraklat_butonu = hud.get_node("DuraklatButonu")
	hud.yetenekler = hud.get_node("YetenekGostergesi")
	hud.geri_sayim = hud.get_node("GeriSayim")
	hud.saldiri_duyurusu = hud.get_node("SaldiriDuyurusu")
	hud.tanitim = hud.get_node("Tanitim")
	hud.tanitim_baslik = hud.get_node("Tanitim/TanitimBaslik")
	hud.tanitim_aciklama = hud.get_node("Tanitim/TanitimAciklama")
	hud.sira_sende = hud.get_node("SiraSende")
	hud._ready()
	hud.yerlesimi_uygula(ekran)
	return hud


func test_hud_mavi_bildirim_varsayilan_gizli_ve_toplayinca_gosterir() -> void:
	var hud := _hud_kur(Vector2(720.0, 1280.0))
	if not hud.has_method("mavi_ok_kazanildi") or not ("mavi_bildirim" in hud):
		dogrula(false, "Hud.mavi_ok_kazanildi() veya mavi_bildirim yok")
		hud.free()
		return
	dogrula(not hud.mavi_bildirim.visible, "oyun içinde sabit mavi ok göstergesi olmamalı (varsayılan gizli)")
	hud.mavi_ok_kazanildi()
	dogrula(hud.mavi_bildirim.visible, "mavi_ok_kazanildi() sonrası +1 bildirimi görünmeli")
	hud._process(2.5)
	dogrula(not hud.mavi_bildirim.visible, "2.5 sn sonra +1 bildirimi yavaşça solup gizlenmeli")
	hud.mavi_ok_kazanildi()
	dogrula(hud.mavi_bildirim.visible, "yeniden toplandığında bildirim tekrar açılmalı")
	hud.temizle()
	dogrula(not hud.mavi_bildirim.visible, "hud.temizle() bildirimi gizlemeli")
	hud.free()


func test_hud_mavi_bildirim_yatayda_saldiri_duyurusuyla_cakismaz() -> void:
	var ekran_yatay := Vector2(1280.0, 800.0)
	var hud := _hud_kur(ekran_yatay)
	if not hud.has_method("mavi_ok_kazanildi") or not ("mavi_bildirim" in hud):
		dogrula(false, "Hud.mavi_ok_kazanildi() veya mavi_bildirim yok")
		hud.free()
		return
	var h: Dictionary = Yerlesim.hud(ekran_yatay)
	hud.saldiri_adi_goster("Yağmur")
	hud.mavi_ok_kazanildi()
	dogrula(hud.mavi_bildirim.position.y >= float(h["ad_y"]),
		"yatayda saldırı duyurusu etkinken +1 bildirimi ad_y (%.1f) altında olmalı: %.1f" % [float(h["ad_y"]), hud.mavi_bildirim.position.y])
	# Dikeyde (ad_ustte == true) doğrudan skor kutusunun altında olmalı.
	var ekran_dikey := Vector2(720.0, 1280.0)
	hud.yerlesimi_uygula(ekran_dikey)
	var hd: Dictionary = Yerlesim.hud(ekran_dikey)
	var kutu_d: Rect2 = hd["kutu"]
	dogrula(is_equal_approx(hud.mavi_bildirim.position.x, kutu_d.position.x),
		"dikeyde +1 bildirimi skor kutusu sol hizasında olmalı")
	dogrula(hud.mavi_bildirim.position.y >= kutu_d.end.y,
		"dikeyde +1 bildirimi skor kutusunun altında olmalı")
	hud.free()


func test_mavi_devam_maliyeti_katlanir() -> void:
	var oyun_betik: Script = load("res://scriptler/oyun.gd")
	if not oyun_betik.has_method("mavi_devam_maliyeti"):
		dogrula(false, "Oyun.mavi_devam_maliyeti() yok")
		return
	dogrula(oyun_betik.mavi_devam_maliyeti(0) == 1, "0. devam maliyeti 1 olmalı")
	dogrula(oyun_betik.mavi_devam_maliyeti(1) == 2, "1. devam maliyeti 2 olmalı")
	dogrula(oyun_betik.mavi_devam_maliyeti(2) == 4, "2. devam maliyeti 4 olmalı")
	dogrula(oyun_betik.mavi_devam_maliyeti(3) == 8, "3. devam maliyeti 8 olmalı")


func _ana_menu_kur() -> Control:
	var m: Control = load("res://arayuz/ana_menu.tscn").instantiate()
	m.sutun = m.get_node("Sutun")
	m.icerik = m.get_node("Sutun/Icerik")
	m.rekor = m.get_node("Sutun/Icerik/Rekor")
	m.bosluk = m.get_node("Sutun/Icerik/Bosluk")
	m.oyna_butonu = m.get_node("Sutun/Icerik/OynaButonu")
	m.bolumler_butonu = m.get_node("Sutun/Icerik/BolumlerButonu")
	m.ayarlar_butonu = m.get_node("Sutun/Icerik/AyarlarButonu")
	m.ipucu = m.get_node("Sutun/Icerik/Ipucu")
	m.dikey = m.get_node("Dikey")
	m.kose = m.get_node("Dikey/Kose")
	m._ready()
	return m


func test_ana_menu_dikey_yerlesim_ve_rozet() -> void:
	var m := _ana_menu_kur()
	if not ("mavi_rozet" in m) or not m.has_method("guvenli_alan_uygula"):
		dogrula(false, "AnaMenu.mavi_rozet veya guvenli_alan_uygula() yok")
		m.free()
		return
	var ekran := Vector2(720.0, 1280.0)
	m.goster(412, 3, true)
	m.yerlesimi_uygula(ekran)
	dogrula(not m.ipucu.visible, "ana menüde 'Başlamak için kaydır' ipucu kaldırılmış (gizli) olmalı")
	dogrula(m.rekor.visible, "rekor > 0 iken görünmeli")
	dogrula(m.rekor.position.y < ekran.y * 0.25, "dikeyde rekor üst bölgede olmalı: %.1f" % m.rekor.position.y)
	dogrula(m.mavi_rozet.visible, "rozet açıkken mavi ok rozeti görünmeli")
	dogrula(m.mavi_rozet.position.y >= m.rekor.position.y + m.rekor.size.y - 2.0,
		"dikeyde mavi rozet rekorun altında olmalı")
	var kose_merkez_x: float = m.kose.position.x + m.kose.size.x * 0.5
	dogrula(absf(kose_merkez_x - ekran.x * 0.5) <= 2.5,
		"dikeyde Bölümler/Ayarlar orta aşağıda yatay ortalanmalı: %.1f vs %.1f" % [kose_merkez_x, ekran.x * 0.5])
	var arena_alt: float = ekran.y * 0.5 - ekran.x * Yerlesim.MENU_YUKARI + ekran.x * Yerlesim.MENU_OLCEGI * 0.5
	dogrula(m.kose.position.y >= arena_alt - 2.0 and m.kose.position.y + m.kose.size.y <= ekran.y + 1.0,
		"dikeyde butonlar arenanın altında ve ekran içinde olmalı: y=%.1f..%.1f (arena_alt=%.1f)" % [m.kose.position.y, m.kose.position.y + m.kose.size.y, arena_alt])
	# Rozet kapalıyken gizli olmalı.
	m.goster(412, 0, false)
	dogrula(not m.mavi_rozet.visible, "mavi_rozet_goster=false iken rozet gizli olmalı")
	m.free()


func test_ana_menu_yatay_yerlesim_ipucu_gizli() -> void:
	var m := _ana_menu_kur()
	if not ("mavi_rozet" in m):
		dogrula(false, "AnaMenu.mavi_rozet yok")
		m.free()
		return
	m.goster(412, 2, true)
	m.yerlesimi_uygula(Vector2(1280.0, 800.0))
	dogrula(not m.ipucu.visible, "yatayda da ipucu gizli olmalı")
	dogrula(m.mavi_rozet.visible, "yatayda mavi rozet görünmeli")
	m.free()


func test_mavi_ogretici_olayi_yalnizca_bir_kez_yayilir() -> void:
	var akis := SaldiriAkisi.new(_sabit_rng(55), 300.0)
	akis.mavi_ok_acik = true
	var bekle := [true]
	akis.mavi_ogretici_bekle = func() -> bool: return bekle[0]
	var ogretici_sayisi := 0
	for i in 5000:
		for olay: Dictionary in akis.ilerle(0.05, 190.0):
			if olay["tur"] == "mavi_ogretici":
				ogretici_sayisi += 1
		if ogretici_sayisi > 0:
			break
	dogrula(ogretici_sayisi == 1, "ilk mavi_ogretici olayı 1 kez gelmeli, %d" % ogretici_sayisi)
	# Öğretici sürerken (delta = 0.0) 30 kare daha ilerletilir; yeniden mavi_ogretici yayılmamalı.
	for i in 30:
		for olay: Dictionary in akis.ilerle(0.0, 190.0):
			if olay["tur"] == "mavi_ogretici":
				ogretici_sayisi += 1
	dogrula(ogretici_sayisi == 1, "öğretici oynarken mavi_ogretici tekrarlanmamalı, %d kez geldi" % ogretici_sayisi)
	bekle[0] = false
	var zorunlu_dogdu := false
	for i in 20:
		for olay: Dictionary in akis.ilerle(0.05, 190.0):
			if olay["tur"] == "uyari" and bool(olay.get("mavi", false)):
				zorunlu_dogdu = true
				break
		if zorunlu_dogdu:
			break
	dogrula(zorunlu_dogdu, "öğretici bitince bekleyen gerçek mavi ok hemen doğmalı")


func test_ertelenen_mavi_ok_serbest_sonunda_kaybolmaz() -> void:
	var akis := SaldiriAkisi.new(_sabit_rng(9), 0.05)
	akis.mavi_ok_acik = true
	# Serbest bölümün son karesinde çakışmaya takılıp ertelenen mavi ok durumunu kur.
	akis._bekleyen_tekli_yon = Yon.SAG
	akis._bekleyen_tekli_yol = [OkYolu.DUZ, 0.0]
	akis._bekleyen_tekli_mavi = true
	akis._tekli_sayac = 0.25
	var mavi_dogdu := false
	var once_kart := false
	for i in 40:
		for olay: Dictionary in akis.ilerle(0.05, 190.0):
			if olay["tur"] == "uyari" and bool(olay.get("mavi", false)):
				mavi_dogdu = true
				break
			elif olay["tur"] == "kart" and not mavi_dogdu:
				once_kart = true
		if mavi_dogdu:
			break
	dogrula(mavi_dogdu and not once_kart,
		"serbest sonunda ertelenen mavi ok saldırıya geçilip düşürülmemeli (mavi=%s, once_kart=%s)" % [mavi_dogdu, once_kart])


func test_ana_menu_rekor_dikey_ortali() -> void:
	var m := _ana_menu_kur()
	m.goster(412, 3, true)
	m.yerlesimi_uygula(Vector2(1600.0, 2560.0))
	dogrula(m.rekor.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,
		"AnaMenu.rekor dikey ortalanmalı ki yüksek çözünürlüklü dikey ekranda neon hale tam hizalı olsun")
	# Dikey telefon (720x1600): butonlar, rekor ve mavi ok rozeti rahat dokunulacak/okunacak büyüklükte ve arenayla çakışmasın.
	var tel := Vector2(720.0, 1600.0)
	m.yerlesimi_uygula(tel)
	var arena_ust: float = tel.y * 0.5 - tel.x * Yerlesim.MENU_YUKARI - tel.x * Yerlesim.MENU_OLCEGI * 0.5
	var arena_alt: float = tel.y * 0.5 - tel.x * Yerlesim.MENU_YUKARI + tel.x * Yerlesim.MENU_OLCEGI * 0.5
	dogrula(m.oyna_butonu.custom_minimum_size.x >= tel.x * 0.58 and m.oyna_butonu.custom_minimum_size.y >= tel.x * 0.11,
		"telefonda Oyna butonu yeterince büyük olmalı: %s" % m.oyna_butonu.custom_minimum_size)
	dogrula(m.bolumler_butonu.custom_minimum_size.x >= tel.x * 0.28 and m.bolumler_butonu.custom_minimum_size.y >= tel.x * 0.09,
		"telefonda Bölümler butonu yeterince büyük olmalı: %s" % m.bolumler_butonu.custom_minimum_size)
	dogrula(m.rekor.label_settings.font_size >= 110,
		"telefonda Rekor fontu büyük olmalı: %d" % m.rekor.label_settings.font_size)
	dogrula(m.mavi_rozet.size.y >= 68.0,
		"telefonda mavi ok rozeti yeterince büyük olmalı: %s" % m.mavi_rozet.size)
	# Not: ağaç dışında Control.size önbellekteki eski (büyük ekrandan kalan) min boyuta kenetlenir;
	# bu yüzden asıl rozet boyunu custom_minimum_size verir.
	var rozet_alt: float = m.mavi_rozet.position.y + m.mavi_rozet.custom_minimum_size.y
	dogrula(rozet_alt <= arena_ust + 1.0,
		"üst blok (rekor + rozet) arenaya taşmamalı: %.1f vs %.1f" % [rozet_alt, arena_ust])
	dogrula(m.kose.position.y >= arena_alt - 1.0 and m.kose.position.y + m.kose.size.y <= tel.y + 1.0,
		"alt butonlar arenanın altında ve ekran içinde olmalı: %.1f..%.1f" % [m.kose.position.y, m.kose.position.y + m.kose.size.y])
	m.free()


func test_kademe_atla_maliyeti() -> void:
	var oyun_betik: Script = load("res://scriptler/oyun.gd")
	if not oyun_betik.has_method("kademe_atla_maliyeti"):
		dogrula(false, "Oyun.kademe_atla_maliyeti() yok")
		return
	dogrula(oyun_betik.kademe_atla_maliyeti(1) == 1, "1. kademeden atlama maliyeti 1 olmalı")
	dogrula(oyun_betik.kademe_atla_maliyeti(2) == 2, "2. kademeden atlama maliyeti 2 olmalı")
	dogrula(oyun_betik.kademe_atla_maliyeti(3) == 0, "3. kademeden atlama olmamalı (0)")
	dogrula(oyun_betik.kademe_atla_maliyeti(4) == 0, "4. kademeden atlama olmamalı (0)")


func test_hud_kademe_atla_butonu_yerlesim_ve_sinyal() -> void:
	var ekran_dikey := Vector2(720.0, 1600.0)
	var hud := _hud_kur(ekran_dikey)
	if not ("kademe_atla_butonu" in hud) or not hud.has_method("kademe_atla_goster"):
		dogrula(false, "Hud.kademe_atla_butonu veya kademe_atla_goster() yok")
		hud.free()
		return
	dogrula(not hud.kademe_atla_butonu.visible, "kademe atla butonu varsayılan gizli olmalı")
	var tiklandi := [false]
	hud.kademe_atla_istendi.connect(func(): tiklandi[0] = true)
	hud.kademe_atla_goster(1)
	dogrula(hud.kademe_atla_butonu.visible, "kademe_atla_goster(1) butonu görünür yapmalı")
	hud.kademe_atla_butonu.pressed.emit()
	dogrula(tiklandi[0], "buton basılınca kademe_atla_istendi sinyali yayılmalı")

	# Dikey telefon yerleşimi: doğma çemberinin altında, yeteneklerle ve ekran sınırlarıyla çakışmamalı.
	var r_dikey := Rect2(hud.kademe_atla_butonu.position, hud.kademe_atla_butonu.size)
	var arena_dikey_alt: float = ekran_dikey.y * 0.5 + Arena.DOGMA_ORANI * minf(ekran_dikey.x, ekran_dikey.y)
	var yetenek_dikey := Rect2(hud.yetenekler.position, hud.yetenekler.size)
	dogrula(r_dikey.position.y >= arena_dikey_alt - 1.0,
		"dikeyde kademe atla butonu doğma çemberinin altında olmalı: %.1f vs %.1f" % [r_dikey.position.y, arena_dikey_alt])
	dogrula(not r_dikey.intersects(yetenek_dikey), "dikeyde kademe atla butonu yeteneklerle çakışmamalı")
	dogrula(r_dikey.end.x <= ekran_dikey.x + 1.0 and r_dikey.end.y <= ekran_dikey.y + 1.0,
		"dikeyde kademe atla butonu ekran içinde kalmalı")

	# Yatay tablet yerleşimi: sağ altta, doğma çemberi dışına taşmalı ve diğer öğelerle çakışmamalı.
	var ekran_yatay := Vector2(1280.0, 800.0)
	hud.yerlesimi_uygula(ekran_yatay)
	var r_yatay := Rect2(hud.kademe_atla_butonu.position, hud.kademe_atla_butonu.size)
	var merkez_y := ekran_yatay * 0.5
	var yaricap_y: float = Arena.DOGMA_ORANI * minf(ekran_yatay.x, ekran_yatay.y)
	dogrula(r_yatay.position.distance_to(merkez_y) >= yaricap_y,
		"yatayda kademe atla butonu doğma çemberi dışında kalmalı")
	dogrula(not r_yatay.intersects(Rect2(hud.duraklat_butonu.position, hud.duraklat_butonu.size)),
		"yatayda kademe atla butonu duraklat ile çakışmamalı")
	dogrula(not r_yatay.intersects(Rect2(hud.yetenekler.position, hud.yetenekler.size)),
		"yatayda kademe atla butonu yeteneklerle çakışmamalı")

	hud.temizle()
	dogrula(not hud.kademe_atla_butonu.visible, "hud.temizle() kademe atla butonunu gizlemeli")
	hud.free()


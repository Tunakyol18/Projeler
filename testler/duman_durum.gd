extends SceneTree

# Durum makinesi duman testi: gerçek oyun sahnesinde pause / geri tuşu / geri sayım /
# güvenli alan geçişlerini başsız doğrular.
#   godot --headless --path . --script res://testler/duman_durum.gd

var sahne: Node
var kayit: Node
var hatalar: Array[String] = []


func _initialize() -> void:
	kayit = root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek rekor dosyasına dokunma.
		kayit.dosya_yolu = "user://duman_durum_ayarlar.cfg"
		kayit.rekor = 0
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)
	_calistir.call_deferred()


func _calistir() -> void:
	await process_frame
	await _cift_geri_bildirimi_tek_basis_sayilir()
	await _geri_tusu_pause_ekraninda_devam_eder()
	await _geri_sayimda_geri_tusu_tekrar_duraklatir()
	await _saldiri_ortasinda_pause_kaldigi_yerden_surer()
	await _cifte_kalkan_duraklamada_durur_tekrarda_sifirlanir()
	_tekrar_yeni_akis_baslatir()
	_kisayol_130_saniyeden_baslatir()
	_yarida_birakilan_kosu_rekora_sayilir()
	_guvenli_alan_boyut_degismeden_guncellenir()
	if sahne.has_method("bolumu_baslat"):
		_bolumler_ekrani_ve_geri_tusu()
		_bolum_dugmesi_bolumu_baslatir()
		await _bolum_vurulunca_biter_ve_bu_hizdan_tekrar()
		await _bolumde_pause_menu_bolumlere_doner()
		await _kademede_hak_verilir()
		_bolumden_sonra_ana_oyun_temiz()
		await _bolum_bitince_geri_tusu()
	else:
		_dogrula(false, "oyunda bölüm modu yok (bolumu_baslat)")
	await _kaybedince_tv_kapanir_sonra_sifirlanir()
	_cift_dokunus_ayna_kalkanini_acar()
	if sahne.has_method("ayarlari_ac"):
		_ayarlar_ana_menuden_acilir_ve_geri_doner()
		_ayarlar_duraklatmadan_acilir_geri_tusu_duraklatmaya_doner()
		_ayar_degisince_uygulanir_ve_kaydedilir()
		_bolumler_butonu_ana_menude()
	else:
		_dogrula(false, "oyunda ayarlar yok (ayarlari_ac)")
	await create_timer(0.7).timeout  # Bekleyen await'ler bitsin, çıkışta sızıntı kalmasın.
	for h in hatalar:
		print("  - " + h)
	print("DUMAN DURUM GECTI" if hatalar.is_empty() else "DUMAN DURUM KALDI")
	quit(0 if hatalar.is_empty() else 1)


# Android'de tek geri tuşu basışı ~20 ms arayla iki GO_BACK_REQUEST üretiyor (tablette görüldü).
func _cift_geri_bildirimi_tek_basis_sayilir() -> void:
	sahne.oyunu_baslat()
	sahne._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	sahne._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_dogrula(sahne.durum == Durum.DURAKLADI and sahne.pause_ekrani.visible, "tek basışın çift bildirimi oyunu duraklatıp öyle bırakmalı")
	await create_timer(0.5).timeout  # Sonraki senaryo yeni bir basış sayılsın.


func _geri_tusu_pause_ekraninda_devam_eder() -> void:
	sahne.oyunu_baslat()
	sahne.skor = 120
	sahne.duraklat()
	sahne._geri_tusu()
	_dogrula(sahne.durum != Durum.MENU, "pause ekranında geri tuşu menüye atmamalı (koşu kaybolur)")
	_dogrula(not sahne.pause_ekrani.visible, "pause ekranında geri tuşu ekranı kapatıp devam etmeli")
	await create_timer(2.0).timeout
	_dogrula(sahne.durum == Durum.OYUN, "geri sayımdan sonra oyun sürmeli, durum %d" % sahne.durum)


func _geri_sayimda_geri_tusu_tekrar_duraklatir() -> void:
	sahne.oyunu_baslat()  # Önceki senaryodan bağımsız başla.
	sahne.duraklat()
	sahne.devam_et()
	await create_timer(0.3).timeout
	if sahne.durum == Durum.MENU:  # Menüde geri tuşu uygulamadan çıkar; testi öldürmesin.
		_dogrula(false, "geri sayım sırasında durum MENU olmamalı")
		return
	sahne._geri_tusu()
	_dogrula(sahne.durum == Durum.DURAKLADI and sahne.pause_ekrani.visible, "geri sayımda geri tuşu yeniden duraklatmalı")
	await create_timer(2.0).timeout
	_dogrula(sahne.durum == Durum.DURAKLADI, "iptal edilen geri sayım oyunu başlatmamalı")


# Koruma testi: saldırı ortasında duraklatınca akış donmalı (baştan başlamamalı, atlamamalı).
func _saldiri_ortasinda_pause_kaldigi_yerden_surer() -> void:
	sahne.oyunu_baslat()
	Engine.time_scale = 4.0
	var akis = sahne.uretici.akis
	var gecen := 0.0
	while gecen < 30.0:
		await process_frame
		gecen += 1.0 / 60.0
		var en_yakin = null  # Otomatik kalkan: ölmeden saldırıya ulaş.
		for ok in sahne.oklar.get_children():
			if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
				en_yakin = ok
		if en_yakin != null and en_yakin.oran < 0.6:
			sahne.kalkan.cevir(en_yakin.yon)
		if akis.asama == akis.Asama.SALDIRI and akis.kalan_adim() <= _adim_sayisi(akis.aktif_ad) - 2:
			break
	Engine.time_scale = 1.0
	if akis.asama != akis.Asama.SALDIRI or sahne.durum != Durum.OYUN:
		_dogrula(false, "saldırı ortasına ulaşılamadı (aşama %d, durum %d)" % [akis.asama, sahne.durum])
		return
	sahne.duraklat()
	var ad: String = akis.aktif_ad
	var kalan: int = akis.kalan_adim()
	await create_timer(1.0).timeout
	_dogrula(akis.asama == akis.Asama.SALDIRI and akis.aktif_ad == ad and akis.kalan_adim() == kalan, "duraklamada saldırı ilerlememeli")


# Çifte kalkan: hak yokken açılmaz; açıkken duraklamada süre akmaz; Tekrar her şeyi sıfırlar.
func _cifte_kalkan_duraklamada_durur_tekrarda_sifirlanir() -> void:
	sahne.oyunu_baslat()
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "hak yokken çifte kalkan açılmamalı")
	sahne.cifte.hak_var = true
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik and sahne.kalkan.karsi_oran > 0.0, "hak varken çifte kalkan açılmalı ve çizilmeli")
	sahne.duraklat()
	var kalan: float = sahne.cifte.kalan_sure
	await create_timer(2.0).timeout
	_dogrula(is_equal_approx(sahne.cifte.kalan_sure, kalan), "duraklamada çifte kalkan süresi akmamalı")
	sahne.oyunu_baslat()
	_dogrula(not sahne.cifte.acik and not sahne.cifte.hak_var and sahne.cifte.sayac == 0, "Tekrar çifte kalkanı sıfırlamalı")
	_dogrula(sahne.kalkan.karsi_oran == 0.0, "Tekrar karşı kalkanı kaldırmalı")
	_dogrula(not sahne.hud.cifte_kalkan_butonu.hazir, "Tekrar butonu söndürmeli")


# Test sürümünde ana menüdeki kısayol oyunu 130. saniyeden (serbest bölümle) başlatır.
func _kisayol_130_saniyeden_baslatir() -> void:
	sahne.ana_menuye_don()
	var buton = sahne.ana_menu.get_node_or_null("KisayolButonu")
	_dogrula(buton != null and buton.visible, "test sürümünde ana menüde kısayol butonu görünmeli")
	if buton == null:
		return
	buton.pressed.emit()
	_dogrula(sahne.durum == Durum.OYUN, "kısayol oyunu başlatmalı, durum %d" % sahne.durum)
	_dogrula(is_equal_approx(sahne.gecen_sure, 130.0), "kısayol 130. saniyeden başlatmalı, %s geldi" % sahne.gecen_sure)
	var akis = sahne.uretici.akis
	_dogrula(akis.asama == akis.Asama.SERBEST, "kısayolla da serbest bölümle başlamalı")
	sahne.oyunu_baslat()
	_dogrula(is_equal_approx(sahne.gecen_sure, 0.0), "normal Tekrar 0. saniyeden başlamalı")


func _tekrar_yeni_akis_baslatir() -> void:
	sahne.hud.saldiri_karti_goster("TEST")
	sahne.hud.bildirim_goster("TEST")
	sahne.oyunu_baslat()
	var akis = sahne.uretici.akis
	_dogrula(akis.asama == akis.Asama.SERBEST and akis.aktif_ad == "", "Tekrar yeni akışla, serbest bölümden başlamalı")
	_dogrula(not sahne.hud.saldiri_karti.visible and not sahne.hud.bildirim.visible, "Tekrar eski saldırı kartını ve bildirimi temizlemeli")


func _adim_sayisi(ad: String) -> int:
	for tanim in Saldirilar.LISTE:
		if tanim["ad"] == ad:
			return tanim.get("adimlar", []).size()  # Sağanaklı saldırıda adım sayısı rastgele.
	return 999


func _yarida_birakilan_kosu_rekora_sayilir() -> void:
	sahne.oyunu_baslat()
	sahne.duraklat()
	sahne.skor = 120
	sahne.ana_menuye_don()
	_dogrula(kayit != null and kayit.rekor == 120, "pause'dan menüye dönünce skor rekora sayılmalı, rekor %s" % (kayit.rekor if kayit else -1))


func _guvenli_alan_boyut_degismeden_guncellenir() -> void:
	# Yatay ↔ ters yatay dönüşte ekran boyutu değişmez ama çentik diğer tarafa geçer.
	var ekran := Vector2(3200, 2136)
	sahne._guvenli_alani_kontrol_et(Rect2(100, 0, 3100, 2136), ekran, 2.0)
	_dogrula(is_equal_approx(sahne.hud.offset_left, 50.0), "çentik soldayken sol boşluk 50 olmalı, %s" % sahne.hud.offset_left)
	sahne._guvenli_alani_kontrol_et(Rect2(0, 0, 3100, 2136), ekran, 2.0)
	_dogrula(is_equal_approx(sahne.hud.offset_left, 0.0), "çentik sağa geçince sol boşluk 0 olmalı, %s" % sahne.hud.offset_left)
	_dogrula(is_equal_approx(sahne.hud.offset_right, -50.0), "çentik sağa geçince sağ boşluk 50 olmalı, %s" % sahne.hud.offset_right)


# --- Bölümler (PLAN.md §14) ---

func _bolumler_ekrani_ve_geri_tusu() -> void:
	sahne.ana_menuye_don()
	sahne.bolumler_ekranini_ac()
	_dogrula(sahne.durum == Durum.BOLUMLER, "Bölümler ekranı açılınca durum BOLUMLER olmalı, %d" % sahne.durum)
	_dogrula(sahne.bolumler_ekrani.visible and not sahne.ana_menu.visible, "Bölümler ekranı görünmeli, ana menü gizlenmeli")
	sahne._yon_girdisi(Yon.YUKARI)
	_dogrula(sahne.durum == Durum.BOLUMLER, "Bölümler ekranında kaydırma oyunu başlatmamalı")
	sahne._geri_tusu()
	_dogrula(sahne.durum == Durum.MENU and sahne.ana_menu.visible, "Bölümler ekranında geri tuşu ana menüye dönmeli")
	_dogrula(not sahne.bolumler_ekrani.visible, "ana menüye dönünce Bölümler ekranı gizlenmeli")


func _bolum_dugmesi_bolumu_baslatir() -> void:
	sahne.bolumler_ekranini_ac()
	var buton: Button = sahne.bolumler_ekrani.kademe_butonu("GIRDAP", 2)
	_dogrula(buton != null, "Girdap'ın 3. kademe butonu olmalı")
	if buton == null:
		return
	buton.pressed.emit()
	_dogrula(sahne.durum == Durum.OYUN, "kademe butonu bölümü başlatmalı, durum %d" % sahne.durum)
	_dogrula(sahne.bolum_adi == "GIRDAP" and sahne.bolum_kademe == 2, "Girdap 3. kademeden başlamalı")
	_dogrula(not sahne.bolumler_ekrani.visible, "bölüm başlayınca Bölümler ekranı gizlenmeli")
	_dogrula(sahne.uretici.akis is BolumAkisi, "bölümde ok üretici bölüm akışını kullanmalı")


func _bolum_vurulunca_biter_ve_bu_hizdan_tekrar() -> void:
	sahne.bolumu_baslat("FIRTINA", 1)
	var bekleme := 0.0
	while sahne.durum == Durum.OYUN and bekleme < 20.0:
		await create_timer(0.1).timeout
		bekleme += 0.1
	_dogrula(sahne.durum == Durum.BITTI, "kalkan hiç dönmezse bölüm bitmeli, durum %d" % sahne.durum)
	await create_timer(1.2).timeout  # Kaybetme canlandırması (~0,85 sn) bitip bölüm sonu ekranı gelsin.
	_dogrula(sahne.bitis_ekrani.visible, "bölüm sonu ekranı görünmeli")
	_dogrula(sahne.bitis_ekrani.tekrar_butonu.text == tr("BU_HIZDAN"), "bölüm sonunda Tekrar butonu 'Bu hızdan' olmalı")
	_dogrula(sahne.bitis_ekrani.menu_butonu.text == tr("BOLUMLER"), "bölüm sonunda Menü butonu 'Bölümler' olmalı")
	sahne.bitis_ekrani.tekrar_istendi.emit()
	_dogrula(sahne.durum == Durum.OYUN and sahne.bolum_adi == "FIRTINA" and sahne.bolum_kademe == 1, "Bu hızdan tekrar aynı kademeden başlamalı")


func _bolumde_pause_menu_bolumlere_doner() -> void:
	sahne.bolumu_baslat("YAGMUR", 0)
	await create_timer(0.1).timeout
	sahne.duraklat()
	var sayac: float = sahne.bolum_akisi._sayac
	await create_timer(2.0).timeout
	_dogrula(sahne.bolum_kademe == 0 and sahne.bolum_akisi.kademe == 0, "duraklamada kademe değişmemeli")
	_dogrula(is_equal_approx(sahne.bolum_akisi._sayac, sayac), "duraklamada bölüm akışı ilerlememeli")
	sahne.pause_ekrani.menu_istendi.emit()
	_dogrula(sahne.durum == Durum.BOLUMLER and sahne.bolumler_ekrani.visible, "bölümde pause → Menü Bölümler ekranına dönmeli")


func _kademede_hak_verilir() -> void:
	sahne.bolumu_baslat("KUSATMA", 0)
	await create_timer(0.1).timeout
	_dogrula(sahne.cifte.hak_var and sahne.hud.cifte_kalkan_butonu.hazir, "Kuşatma bölümünde kademe başında hak verilmeli")
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "verilen hakla çifte kalkan açılmalı")
	sahne._kademe_basladi(1, true)
	_dogrula(sahne.cifte.acik and sahne.cifte.hak_var, "yeni kademe açık karşı kalkanı kapatmamalı, hakkı tazelemeli")
	_dogrula(sahne.bolum_kademe == 1, "kademe olayı bolum_kademe'yi güncellemeli")
	sahne.bolumu_baslat("GIRDAP", 0)
	await create_timer(0.1).timeout
	_dogrula(not sahne.cifte.hak_var, "Girdap bölümünde hak verilmemeli")
	for i in 60:
		sahne._blok_say()
	_dogrula(not sahne.cifte.hak_var, "bölümde bloklarla hak kazanılmamalı")


func _bolumden_sonra_ana_oyun_temiz() -> void:
	sahne.bolumu_baslat("GIRDAP", 1)
	sahne.ana_menuye_don()
	sahne.oyunu_baslat()
	_dogrula(sahne.bolum_adi == "", "ana oyunda bölüm modu kalmamalı")
	_dogrula(sahne.uretici.akis is SaldiriAkisi, "ana oyunda ok üretici saldırı akışını kullanmalı")
	_dogrula(sahne.hud.skor_etiketi.text == "0", "ana oyunda skor gösterilmeli, '%s' geldi" % sahne.hud.skor_etiketi.text)


func _bolum_bitince_geri_tusu() -> void:
	sahne.bolumu_baslat("GIRDAP", 0)
	sahne._bolum_bitir(false)
	sahne._geri_tusu()
	_dogrula(sahne.durum == Durum.BOLUMLER, "bölüm biterken geri tuşu Bölümler ekranına dönmeli, durum %d" % sahne.durum)
	await create_timer(0.7).timeout
	_dogrula(not sahne.bitis_ekrani.visible, "Bölümler ekranına dönünce bitiş ekranı sonradan açılmamalı")


# --- Ayarlar (PLAN.md §16) ---

func _ayarlar_ana_menuden_acilir_ve_geri_doner() -> void:
	sahne.ana_menuye_don()
	sahne.ana_menu.ayarlar_butonu.pressed.emit()
	_dogrula(sahne.ayarlar_ekrani.visible, "ana menüdeki çark ayarları açmalı")
	_dogrula(sahne.durum == Durum.MENU, "ayarlar açılınca oyunun durumu değişmemeli")
	sahne._yon_girdisi(Yon.YUKARI)
	_dogrula(sahne.durum == Durum.MENU, "ayarlar açıkken kaydırma oyunu başlatmamalı")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()
	_dogrula(not sahne.ayarlar_ekrani.visible and sahne.ana_menu.visible, "Geri ana menüye dönmeli")
	sahne.ana_menu.ayarlar_butonu.pressed.emit()
	sahne._geri_tusu()
	_dogrula(not sahne.ayarlar_ekrani.visible and sahne.durum == Durum.MENU, "geri tuşu ayarları kapatmalı, uygulamadan çıkmamalı")


func _ayarlar_duraklatmadan_acilir_geri_tusu_duraklatmaya_doner() -> void:
	sahne.oyunu_baslat()
	sahne.duraklat()
	sahne.pause_ekrani.ayarlar_butonu.pressed.emit()
	_dogrula(sahne.ayarlar_ekrani.visible, "duraklat menüsündeki Ayarlar ayarları açmalı")
	_dogrula(sahne.durum == Durum.DURAKLADI, "ayarlar açıkken oyun duraklatılmış kalmalı")
	sahne._geri_tusu()
	_dogrula(not sahne.ayarlar_ekrani.visible and sahne.pause_ekrani.visible, "geri tuşu duraklat menüsüne dönmeli")
	_dogrula(sahne.durum == Durum.DURAKLADI, "ayarlardan dönünce oyun hâlâ duraklatılmış olmalı")
	sahne.ana_menuye_don()


func _ayar_degisince_uygulanir_ve_kaydedilir() -> void:
	var ekran = sahne.ayarlar_ekrani
	var tema = root.get_node("Tema")  # Autoload adları bu betikte derlenmez.
	var ses = root.get_node("Ses")
	sahne.ayarlari_ac()
	ekran.tema_butonu("siyah_beyaz").pressed.emit()
	_dogrula(tema.aktif == "siyah_beyaz" and kayit.tema == "siyah_beyaz", "tema seçilince uygulanıp kaydedilmeli")
	ekran.ses_butonu(false).pressed.emit()
	_dogrula(not ses.acik and not kayit.ses_acik, "ses kapatılınca kapanıp kaydedilmeli")
	ekran.ok_sesi_butonu("savurma").pressed.emit()
	_dogrula(ses.ok_sesi == "savurma" and kayit.ok_sesi == "savurma", "ok sesi seçilince uygulanıp kaydedilmeli")
	ekran.duzey_kaydirici.value = 40
	_dogrula(is_equal_approx(ses.duzey, 0.4) and is_equal_approx(kayit.ses_duzeyi, 0.4), "ses düzeyi uygulanıp kaydedilmeli")
	# Eski hale döndür (sonraki senaryolar ve gerçek oyun etkilenmesin).
	ekran.tema_butonu("neon").pressed.emit()
	ekran.ses_butonu(true).pressed.emit()
	ekran.ok_sesi_butonu("ruzgar").pressed.emit()
	ekran.duzey_kaydirici.value = 100
	_dogrula(tema.aktif == "neon" and ses.acik and ses.ok_sesi == "ruzgar", "ayarlar geri alınabilmeli")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()


func _bolumler_butonu_ana_menude() -> void:
	sahne.ana_menuye_don()
	sahne.ana_menu.bolumler_butonu.pressed.emit()
	_dogrula(sahne.durum == Durum.BOLUMLER, "ana menüdeki Bölümler butonu Bölümler ekranını açmalı")
	sahne.ana_menuye_don()


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)


# Kaybetme: sarsıntı + kalp kırılır + TV kapanması, ancak bittikten sonra bitiş ekranı; tekrar
# başlayınca görüntü ve kalp eski haline döner.
func _kaybedince_tv_kapanir_sonra_sifirlanir() -> void:
	sahne.oyunu_baslat()
	await create_timer(0.1).timeout
	sahne.oyunu_bitir()
	_dogrula(sahne.kaybetme.calisiyor, "kaybedince canlandırma başlamalı")
	_dogrula(not sahne.arena_cizim.kalp_gorunur, "canlandırma kalbi devralmalı")
	await create_timer(0.5).timeout
	_dogrula(not sahne.bitis_ekrani.visible, "canlandırma sürerken bitiş ekranı görünmemeli")
	_dogrula(sahne.get_viewport().canvas_transform.get_scale().y < 0.9, "görüntü TV gibi ezilmeli")
	await create_timer(0.8).timeout
	_dogrula(sahne.bitis_ekrani.visible, "canlandırma bitince bitiş ekranı görünmeli")
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY, "bitiş ekranında görüntü düzelmeli")
	_dogrula(sahne.get_node("Arayuz").transform == Transform2D.IDENTITY, "arayüz katmanı düzelmeli")
	sahne.bitis_ekrani.tekrar_istendi.emit()
	_dogrula(sahne.arena_cizim.kalp_gorunur, "tekrar başlayınca kalp görünmeli")
	# Canlandırma ortasında menüye dönülürse de her şey sıfırlanmalı.
	sahne.oyunu_bitir()
	await create_timer(0.45).timeout
	sahne.ana_menuye_don()
	_dogrula(not sahne.kaybetme.calisiyor and sahne.get_viewport().canvas_transform == Transform2D.IDENTITY,
		"menüye dönünce canlandırma durmalı ve görüntü düzelmeli")
	_dogrula(sahne.arena_cizim.kalp_gorunur, "menüye dönünce kalp görünmeli")


func _dokunus(konum: Vector2, basili: bool) -> void:
	var olay := InputEventScreenTouch.new()
	olay.index = 0
	olay.position = konum
	olay.pressed = basili
	sahne._unhandled_input(olay)


# Çift dokunuş (kaydırmasız iki hızlı dokunuş) hak varken ayna kalkanını açar; tek dokunuş açmaz.
func _cift_dokunus_ayna_kalkanini_acar() -> void:
	sahne.oyunu_baslat()
	_dogrula(sahne.durum == Durum.OYUN, "oyun başlamalı")
	sahne.cifte.hak_var = true
	var nokta: Vector2 = sahne.arena.merkez + Vector2(sahne.arena.kisa_kenar * 0.3, 0)
	_dokunus(nokta, true)
	_dokunus(nokta, false)
	_dogrula(not sahne.cifte.acik, "tek dokunuş ayna kalkanını açmamalı")
	_dokunus(nokta, true)
	_dokunus(nokta, false)
	_dogrula(sahne.cifte.acik, "çift dokunuş ayna kalkanını açmalı")
	sahne.ana_menuye_don()

extends SceneTree

# Durum makinesi duman testi: gerçek oyun sahnesinde pause / geri tuşu / geri sayım /
# güvenli alan geçişlerini başsız doğrular.
#   godot --headless --path . --script res://testler/duman_durum.gd

var sahne: Node
var kayit: Node
var hatalar: Array[String] = []
var sesler: Array[String] = []  # Ses.calindi ile çalınan dosyaların kısa adları (PLAN.md §18).


func _initialize() -> void:
	kayit = root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek rekor dosyasına dokunma; önceki koşunun dosyasını temizle.
		kayit.dosya_yolu = "user://duman_durum_ayarlar.cfg"
		if FileAccess.file_exists(kayit.dosya_yolu):
			DirAccess.remove_absolute(kayit.dosya_yolu)
		kayit.rekor = 0
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)
	root.get_node("Ses").calindi.connect(func(ad: String): sesler.append(ad))
	_calistir.call_deferred()


func _calistir() -> void:
	await process_frame
	await _cift_geri_bildirimi_tek_basis_sayilir()
	await _geri_tusu_pause_ekraninda_devam_eder()
	await _geri_sayimda_geri_tusu_tekrar_duraklatir()
	await _saldiri_ortasinda_pause_kaldigi_yerden_surer()
	await _cifte_kalkan_duraklamada_durur_tekrarda_sifirlanir()
	_tekrar_yeni_akis_baslatir()
	await _ad_kayip_cikar()
	_ust_uste_kartta_ad_tek()
	_kisayol_130_saniyeden_baslatir()
	_yarida_birakilan_kosu_rekora_sayilir()
	_guvenli_alan_boyut_degismeden_guncellenir()
	if sahne.has_method("bolumu_baslat"):
		_bolumler_ekrani_ve_geri_tusu()
		await _bolumler_dizisi()
		await _bolumler_kaydirma_dokunusla()
		await _bolumler_surukleme_takip()
		await _bolumler_fiske()
		await _bolumler_uc_lastik()
		await _bolumler_kayarken_sayfa()
		_saldiri_sayfasi_kademeler()
		await _bolum_vurulunca_biter_ve_bu_hizdan_tekrar()
		await _bolumde_pause_menu_bolumlere_doner()
		await _kademede_hak_verilir()
		_bolumden_sonra_ana_oyun_temiz()
		_ana_oyunda_gorulen_saldiri_acilir()
		await _bolum_bitince_geri_tusu()
	else:
		_dogrula(false, "oyunda bölüm modu yok (bolumu_baslat)")
	await _kaybedince_kalp_yarilir_ve_ant_calar()
	await _bitisten_tekrarda_temiz()
	await _bolum_tamamlaninca_kalp_saglam()
	await _canlandirmada_menuye_donus()
	_cift_dokunus_ayna_kalkanini_acar()
	await _ayna_acilinca_halka_kalir()
	if sahne.has_method("ayarlari_ac"):
		_ayarlar_ana_menuden_acilir_ve_geri_doner()
		_ayarlar_duraklatmadan_acilir_geri_tusu_duraklatmaya_doner()
		_ayar_degisince_uygulanir_ve_kaydedilir()
		_bolumler_butonu_ana_menude()
		await _fps_sayaci_ayardan_acilir()
		_parlama_ayardan_kapanir()
	else:
		_dogrula(false, "oyunda ayarlar yok (ayarlari_ac)")
	await _menude_demo_oynar()
	await _oyna_gecisle_baslar()
	await _kaydirma_gecisle_baslar()
	await _dikeyde_eski_duzen()
	_ayarlar_ortada_pencere()
	_bolumler_tam_ekran()
	_dikeyde_pause_ortada_pencere()
	await _geciste_geri_tusu()
	_duraklatinca_sutun_acilir()
	await _bitis_yerlesimi()
	await _uzun_oyunda_dugum_artmaz()
	_blokta_melodi_notasi()
	_yeni_saldirida_akor_ilerler()
	await _olumde_pad_soner()
	await _tekrarda_melodi_ve_pad_bastan()
	await _menude_demo_nota_calar()
	_stil_degisince_pad_yeni_tiniya_gecer()
	_girdap_okunda_ses()
	_kalan_anlar_calar()
	await _sayimda_notalar()
	await _yeni_rekorda_ses()
	await _tema_degisince_kutu_yeniden_cizilir()
	_bolumde_kutu_tire()
	await _ana_oyunda_60_snde_kademe_2()
	_tekrarda_hiz_oku_sifirlanir()
	await _ogretici_ilk_saldirida()
	_ogretici_bir_kez()
	_ogretici_bolumde_yok()
	await _ogreticide_olunce_isaretlenmez()
	_ayna_ogreticisi()
	_ogretici_ipucu()
	_ogretici_sifirla()
	root.get_node("Ses").acik_ayarla(false)  # Çıkışta çalan ses akışı kalmasın (başsızda sızıntı uyarısı).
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
	_dogrula(sahne.hud.yetenekler.ayna == "yok" and not sahne.hud.yetenekler.halka, "Tekrar yetenekleri söndürmeli")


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
	sahne.hud.saldiri_adi_goster("TEST")
	_dogrula(sahne.hud.saldiri_adi.visible, "saldırı adı hemen görünmeli")
	sahne.oyunu_baslat()
	var akis = sahne.uretici.akis
	_dogrula(akis.asama == akis.Asama.SERBEST and akis.aktif_ad == "", "Tekrar yeni akışla, serbest bölümden başlamalı")
	_dogrula(not sahne.hud.saldiri_adi.visible, "Tekrar saldırı adını gizlemeli")
	_dogrula(sahne.hud.get_node_or_null("SaldiriKarti") == null and sahne.hud.get_node_or_null("Bildirim") == null,
		"eski kart ve bildirim etiketleri kalkmış olmalı (PLAN.md §19)")


# Saldırı adı soldan gelir, durur, yine sola gidip ekrandan çıkar ve gizlenir; yazısı eğik
# (kullanıcı, 2026-12-07).
func _ad_kayip_cikar() -> void:
	sahne.oyunu_baslat()
	var hud = sahne.hud
	hud.saldiri_adi_goster("TEST")
	_dogrula(hud.saldiri_adi.size.x > 0.0, "etiket metne göre boyutlanmalı (giriş/çıkış -en)")
	_dogrula(hud.saldiri_adi.position.x + hud.saldiri_adi.size.x <= 0.0, "ad ekranın sol dışından başlamalı")
	var yazi_tipi = hud.saldiri_adi.get_theme_font("font")
	_dogrula(yazi_tipi is FontVariation and yazi_tipi.variation_transform.x.y > 0.0, "ad eğik yazılmalı")
	await create_timer(hud.AD_GELIS + 0.2).timeout
	var kutu: Rect2 = Yerlesim.hud(hud.size)["kutu"]
	_dogrula(hud.saldiri_adi.visible and is_equal_approx(hud.saldiri_adi.position.x, kutu.position.x),
		"ad kutunun sol hizasında durmalı, x %s / %s" % [hud.saldiri_adi.position.x, kutu.position.x])
	await create_timer(hud.AD_DURUS + hud.AD_GIDIS).timeout
	_dogrula(not hud.saldiri_adi.visible, "ad sola çıkıp gizlenmeli")
	sahne.ana_menuye_don()


# Arka arkaya iki saldırıda tek ad görünür: yenisi eskisini keser.
func _ust_uste_kartta_ad_tek() -> void:
	sahne.oyunu_baslat()
	var hud = sahne.hud
	var etiket_sayisi: int = hud.get_children().filter(func(c): return c is Label).size()
	hud.saldiri_adi_goster("BIR")
	hud.saldiri_adi_goster("IKI")
	_dogrula(hud.get_children().filter(func(c): return c is Label).size() == etiket_sayisi, "ikinci ad yeni etiket açmamalı")
	_dogrula(hud.saldiri_adi.text == "IKI" and hud.saldiri_adi.visible, "görünen ad ikincisi olmalı")
	sahne.ana_menuye_don()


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


# Saldırı dizisi (PLAN.md §20): odak Yağmur'da başlar, ok tuşu ve yan karta dokunuş kaydırır; kilitli ve
# "Pek yakında" kartı sayfa açmaz; açık karta dokunmak sayfayı açar; geri tuşu sayfa → dizi → ana menü.
func _bolumler_dizisi() -> void:
	kayit.gorulen = {"YAGMUR": 2}
	sahne.ana_menuye_don()
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	_dogrula(b.odak == 0 and not b.sayfa_acik, "Bölümler dizide, Yağmur'da açılmalı (odak %d)" % b.odak)
	b.kaydir(-1)
	_dogrula(b.odak == 0, "ilk kartın solu yok")
	sahne._yon_girdisi(Yon.SAG)
	_dogrula(b.odak == 1, "sağ ok sonraki saldırıya geçmeli, odak %d" % b.odak)
	await create_timer(b.KAYMA_SURESI + 0.1).timeout
	b.dokun(b.kart_merkezi(1))
	_dogrula(not b.sayfa_acik, "kilitli Fırtına sayfa açmamalı")
	b.dokun(b.kart_merkezi(0))  # Yandaki karta dokunmak onu ortaya getirir.
	_dogrula(b.odak == 0 and not b.sayfa_acik, "yan karta dokunmak odağı kaydırmalı, sayfa açmamalı")
	await create_timer(b.KAYMA_SURESI + 0.1).timeout
	b.dokun(b.kart_merkezi(0))
	_dogrula(b.sayfa_acik and b.sayfa_adi == "YAGMUR", "açık Yağmur'a dokununca sayfası açılmalı")
	b.kaydir(1)
	_dogrula(b.odak == 0, "sayfa açıkken dizi kaymamalı")
	sahne._geri_tusu()
	_dogrula(sahne.durum == Durum.BOLUMLER and not b.sayfa_acik and b.odak == 0, "geri tuşu sayfadan diziye dönmeli")
	for i in 20:
		b.kaydir(1)
	var son: int = b.kart_adlari().size() - 1
	_dogrula(b.odak == son, "son karta kadar gidilmeli, odak %d" % b.odak)
	await create_timer(b.KAYMA_SURESI + 0.1).timeout
	b.dokun(b.kart_merkezi(son))
	_dogrula(not b.sayfa_acik, "'Pek yakında' sayfa açmamalı")
	b.ana_menu_butonu.pressed.emit()
	_dogrula(sahne.durum == Durum.MENU and sahne.ana_menu.visible, "Ana menü tuşu ana menüye dönmeli")
	sahne.bolumler_ekranini_ac()
	_dogrula(b.odak == son, "aynı oturumda Bölümler son odakta açılmalı")
	b.odak_ayarla(0)
	sahne.ana_menuye_don()


# Parmakla kaydırma ekranın kendisinde: bir kaydırma tek kart; oyunun algılayıcısı ikinci kez saymaz.
func _bolumler_kaydirma_dokunusla() -> void:
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	var bas: Vector2 = b.kart_merkezi(0)
	var bit := bas - Vector2(b.size.y * 0.3, 0.0)
	for olay in [_dokunus_olayi(bas, true), _surukle(bas.lerp(bit, 0.5)), _surukle(bit), _dokunus_olayi(bit, false)]:
		root.push_input(olay, true)  # Başsız modda pencere 64×64; viewport birimi için local push_input.
		await process_frame
	await process_frame
	_dogrula(b.odak == 1, "sola kaydırma tek kart ilerletmeli, odak %d" % b.odak)
	sahne.ana_menuye_don()
	b.odak_ayarla(0)


func _dokunus_olayi(konum: Vector2, basili: bool) -> InputEventScreenTouch:
	var olay := InputEventScreenTouch.new()
	olay.position = konum
	olay.pressed = basili
	return olay


func _surukle(konum: Vector2, hiz := Vector2.ZERO) -> InputEventScreenDrag:
	var olay := InputEventScreenDrag.new()
	olay.position = konum
	olay.velocity = hiz
	return olay


# Sürükleme parmağı birebir takip eder (PLAN.md §24): 0,23 S sola → _kayma ≈ 0,5; yavaş bırakış → 1.
func _bolumler_surukleme_takip() -> void:
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	b.odak_ayarla(0)
	var s := minf(b.size.x, b.size.y)
	var bas: Vector2 = b.kart_merkezi(0)
	var bit := bas - Vector2(0.23 * s, 0.0)
	for olay in [_dokunus_olayi(bas, true), _surukle(bas.lerp(bit, 0.5)), _surukle(bit)]:
		root.push_input(olay, true)
		await process_frame
	_dogrula(absf(b._kayma - 0.5) < 0.05, "dizi parmağı takip etmeli (_kayma %.2f)" % b._kayma)
	root.push_input(_dokunus_olayi(bit, false), true)
	await process_frame
	_dogrula(b.odak == 1, "yarı yolda yavaş bırakış 1'e oturmalı, odak %d" % b.odak)
	sahne.ana_menuye_don()
	b.odak_ayarla(0)


# Hızlı fiske hıza göre birden fazla kart atlatır (PLAN.md §24).
func _bolumler_fiske() -> void:
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	b.odak_ayarla(0)
	var s := minf(b.size.x, b.size.y)
	var bas: Vector2 = b.kart_merkezi(0)
	var bit := bas - Vector2(0.1 * s, 0.0)
	for olay in [_dokunus_olayi(bas, true), _surukle(bit, Vector2(-3.7 * s, 0.0)), _dokunus_olayi(bit, false)]:
		root.push_input(olay, true)
		await process_frame
	_dogrula(b.odak == 3, "hızlı sola fiske 3'e atlatmalı, odak %d" % b.odak)
	sahne.ana_menuye_don()
	b.odak_ayarla(0)


# İlk kartta sağa sürükleme lastik direnciyle esner, bırakınca 0'a geri oturur (PLAN.md §24).
func _bolumler_uc_lastik() -> void:
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	b.odak_ayarla(0)
	var s := minf(b.size.x, b.size.y)
	var bas: Vector2 = b.kart_merkezi(0)
	var bit := bas + Vector2(0.3 * s, 0.0)
	for olay in [_dokunus_olayi(bas, true), _surukle(bas.lerp(bit, 0.5)), _surukle(bit)]:
		root.push_input(olay, true)
		await process_frame
	_dogrula(b._kayma < 0.0 and b._kayma > -0.3, "uçta esnemeli (_kayma %.2f)" % b._kayma)
	root.push_input(_dokunus_olayi(bit, false), true)
	await create_timer(b.KAYMA_SURESI + 0.1).timeout
	_dogrula(b.odak == 0 and is_zero_approx(b._kayma), "uçta bırakınca 0'a geri dönmeli (odak %d, _kayma %.2f)" % [b.odak, b._kayma])
	sahne.ana_menuye_don()
	b.odak_ayarla(0)


# Kayan dizide odak karta dokunup sayfa açılırsa, geri dönünce dizi kartın üstünde durmalı (yarıda değil).
func _bolumler_kayarken_sayfa() -> void:
	kayit.gorulen = {"YAGMUR": 2}
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	b.odak_ayarla(1)
	b.kaydir(-1)
	await process_frame
	await process_frame
	var konum: Vector2 = b.kart_merkezi(0)
	for olay in [_dokunus_olayi(konum, true), _dokunus_olayi(konum, false)]:
		root.push_input(olay, true)
		await process_frame
	_dogrula(b.sayfa_acik, "kayan dizide odak karta dokunmak sayfayı açmalı")
	b.geri()
	_dogrula(b.odak == 0 and is_equal_approx(b._kayma, 0.0), "sayfadan dönünce dizi yarıda kalmamalı (_kayma %.2f)" % b._kayma)
	sahne.ana_menuye_don()
	b.odak_ayarla(0)


# Saldırı sayfası: görülmemiş kademe basılmaz; açık kademe bölümü o kademeden başlatır.
func _saldiri_sayfasi_kademeler() -> void:
	kayit.gorulen = {"GIRDAP": 3}
	sahne.bolumler_ekranini_ac("GIRDAP")
	var b = sahne.bolumler_ekrani
	_dogrula(b.sayfa_acik and b.sayfa_adi == "GIRDAP", "saldırı adıyla açılınca sayfası açık olmalı")
	_dogrula(b.geri_butonu.visible and b.ana_menu_butonu.visible, "sayfada Geri ve Ana menü tuşları olmalı")
	_dogrula(not b.kademe_butonu(2).disabled and b.kademe_butonu(3).disabled, "3. kademe açık, 4. kilitli olmalı")
	b.geri_butonu.pressed.emit()
	_dogrula(not b.sayfa_acik and b.kart_adlari()[b.odak] == "GIRDAP", "Geri diziye, Girdap'ta dönmeli")
	sahne.bolumler_ekranini_ac("GIRDAP")
	b.kademe_butonu(2).pressed.emit()
	_dogrula(sahne.durum == Durum.OYUN, "kademe butonu bölümü başlatmalı, durum %d" % sahne.durum)
	_dogrula(sahne.bolum_adi == "GIRDAP" and sahne.bolum_kademe == 2, "Girdap 3. kademeden başlamalı")
	_dogrula(not b.visible, "bölüm başlayınca Bölümler ekranı gizlenmeli")
	_dogrula(sahne.uretici.akis is BolumAkisi, "bölümde ok üretici bölüm akışını kullanmalı")


# Ana oyunda başlayan saldırı Bölümler'de o hıza kadar açılır (PLAN.md §20).
func _ana_oyunda_gorulen_saldiri_acilir() -> void:
	kayit.gorulen = {}
	sahne.oyunu_baslat(130.0)
	sahne.uretici.saldiri_basladi.emit("ALDATMACA")
	_dogrula(kayit.kademe_acik("ALDATMACA", 3) and not kayit.kademe_acik("ALDATMACA", 4),
		"130. sn'de görülen saldırı 3. kademeye kadar açılmalı, %s" % [kayit.gorulen])
	sahne.ana_menuye_don()


func _bolum_vurulunca_biter_ve_bu_hizdan_tekrar() -> void:
	sahne.bolumu_baslat("FIRTINA", 1)
	var bekleme := 0.0
	while sahne.durum == Durum.OYUN and bekleme < 20.0:
		await create_timer(0.1).timeout
		bekleme += 0.1
	_dogrula(sahne.durum == Durum.BITTI, "kalkan hiç dönmezse bölüm bitmeli, durum %d" % sahne.durum)
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout  # Kaybetme canlandırması bitip bölüm sonu ekranı gelsin.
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
	_dogrula(sahne.bolumler_ekrani.sayfa_acik and sahne.bolumler_ekrani.sayfa_adi == "YAGMUR", "o saldırının sayfası açılmalı")


func _kademede_hak_verilir() -> void:
	sahne.bolumu_baslat("KUSATMA", 0)
	await create_timer(0.1).timeout
	_dogrula(sahne.cifte.hak_var and sahne.hud.yetenekler.ayna == "hazir", "Kuşatma bölümünde kademe başında hak verilmeli")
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
	var skor_yazisi: String = sahne.hud.skor_kutusu.skor_etiketi.text
	_dogrula(skor_yazisi == "0" and sahne.hud.skor_kutusu.skor_etiketi.visible, "ana oyunda skor gösterilmeli, '%s' geldi" % skor_yazisi)


func _bolum_bitince_geri_tusu() -> void:
	sahne.bolumu_baslat("GIRDAP", 0)
	sahne._bolum_bitir(false)
	sahne._geri_tusu()
	_dogrula(sahne.durum == Durum.BOLUMLER, "bölüm biterken geri tuşu Bölümler ekranına dönmeli, durum %d" % sahne.durum)
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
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
	ekran.ses_stili_butonu("fiziksel").pressed.emit()
	_dogrula(ses.stil == "fiziksel" and kayit.ses_stili == "fiziksel", "ses stili seçilince uygulanıp kaydedilmeli")
	ekran.arka_tini_butonu(false).pressed.emit()
	_dogrula(not ses.arka_tini and not kayit.arka_tini, "arka tını kapatılınca kapanıp kaydedilmeli")
	ekran.duzey_kaydirici.value = 40
	_dogrula(is_equal_approx(ses.duzey, 0.4) and is_equal_approx(kayit.ses_duzeyi, 0.4), "ses düzeyi uygulanıp kaydedilmeli")
	# Eski hale döndür (sonraki senaryolar ve gerçek oyun etkilenmesin).
	ekran.tema_butonu("neon").pressed.emit()
	ekran.ses_butonu(true).pressed.emit()
	ekran.ses_stili_butonu("neon").pressed.emit()
	ekran.arka_tini_butonu(true).pressed.emit()
	ekran.duzey_kaydirici.value = 100
	_dogrula(tema.aktif == "neon" and ses.acik and ses.stil == "neon" and ses.arka_tini, "ayarlar geri alınabilmeli")
	_dogrula(ses.pad_caliyor(), "ses ve arka tını geri açılınca menüde pad dönmeli")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()


func _bolumler_butonu_ana_menude() -> void:
	sahne.ana_menuye_don()
	sahne.ana_menu.bolumler_butonu.pressed.emit()
	_dogrula(sahne.durum == Durum.BOLUMLER, "ana menüdeki Bölümler butonu Bölümler ekranını açmalı")
	sahne.ana_menuye_don()


# FPS sayacı (PLAN.md §17.4): Ayarlar'da Açık → gösterge görünür ve kaydedilir; Kapalı → gizli.
func _fps_sayaci_ayardan_acilir() -> void:
	var ekran = sahne.ayarlar_ekrani
	var gosterge = sahne.fps_gostergesi
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	ekran.fps_butonu(true).pressed.emit()
	await process_frame
	await process_frame
	_dogrula(kayit.fps_goster == true, "Ayarlar'da Açık → Kayit.fps_goster true olmalı")
	_dogrula(gosterge.visible, "FPS açılınca gösterge görünmeli")
	await create_timer(0.4).timeout
	_dogrula(gosterge.text.contains("FPS"), "gösterge FPS yazmalı, '%s' geldi" % gosterge.text)
	var ekran_boyu: float = sahne.get_viewport_rect().size.y
	var alan: Rect2 = gosterge.get_global_rect()
	_dogrula(alan.position.y > ekran_boyu / 2.0 and alan.end.y <= ekran_boyu + 0.5,
		"FPS göstergesi ekranın alt kenarında olmalı, %s (ekran boyu %s)" % [alan, ekran_boyu])
	_dogrula(not alan.intersects(sahne.hud.skor_kutusu.get_global_rect()), "FPS göstergesi skorla çakışmamalı")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()
	sahne.oyunu_baslat()
	await process_frame
	_dogrula(gosterge.visible, "FPS göstergesi oyunda da görünmeli")
	sahne.duraklat()
	await process_frame
	_dogrula(gosterge.visible, "FPS göstergesi duraklatmada da görünmeli")
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	ekran.fps_butonu(false).pressed.emit()
	await process_frame
	await process_frame  # process_frame, düğümlerin _process'inden önce gelir.
	_dogrula(kayit.fps_goster == false, "Ayarlar'da Kapalı → Kayit.fps_goster false olmalı")
	_dogrula(not gosterge.visible, "FPS kapatılınca gösterge gizlenmeli")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()


# Parlama ayarı (PLAN.md §17.4): Ayarlar'da Kapalı → iki temada da ışıma 0 ve Kayit.parlama false;
# Açık → siyah-beyazda da ışıma var.
func _parlama_ayardan_kapanir() -> void:
	var ekran = sahne.ayarlar_ekrani
	var tema = root.get_node("Tema")
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	ekran.parlama_butonu(false).pressed.emit()
	_dogrula(tema.efekt("isima") == 0.0 and kayit.parlama == false, "parlama kapatılınca neon ışıması 0 ve kayıtlı olmalı")
	ekran.tema_butonu("siyah_beyaz").pressed.emit()
	_dogrula(tema.efekt("isima") == 0.0, "parlama kapalı + siyah-beyazda ışıma 0 olmalı")
	ekran.parlama_butonu(true).pressed.emit()
	_dogrula(tema.efekt("isima") > 0.0 and kayit.parlama == true, "siyah-beyazda parlama açılınca ışıma > 0 ve kayıtlı olmalı")
	ekran.tema_butonu("neon").pressed.emit()
	_dogrula(tema.efekt("isima") > 0.0, "neonda parlama açıkken ışıma > 0 olmalı")
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()


# Menü demosu (PLAN.md §17.4): 6 sn demo → ok doğar, skor/rekor/hak sayılmaz,
# durum MENU; oyuna başlayınca demo okları silinir.
func _menude_demo_oynar() -> void:
	sahne.oyunu_baslat()
	sahne.ana_menuye_don()
	var onceki_rekor: int = kayit.rekor if kayit != null else 0
	var dogan := [0]
	var say := func(_ok): dogan[0] += 1
	sahne.uretici.ok_dogdu.connect(say)
	Engine.time_scale = 4.0
	await create_timer(6.0).timeout
	Engine.time_scale = 1.0
	sahne.uretici.ok_dogdu.disconnect(say)
	_dogrula(dogan[0] >= 1, "menüde 6 sn içinde en az bir demo oku doğmalı, %d doğdu" % dogan[0])
	_dogrula(sahne.skor == 0, "demo skora sayılmamalı, %d geldi" % sahne.skor)
	_dogrula(kayit == null or kayit.rekor == onceki_rekor, "demo rekora sayılmamalı")
	_dogrula(sahne.cifte.sayac == 0 and not sahne.cifte.hak_var, "demo çifte kalkan sayacına sayılmamalı")
	_dogrula(sahne.durum == Durum.MENU, "demoda ölüm olmamalı, durum MENU kalmalı (%d)" % sahne.durum)
	sahne.oyunu_baslat()
	await process_frame
	_dogrula(sahne.oklar.get_child_count() == 0, "oyuna başlayınca demo oku kalmamalı, %d kaldı" % sahne.oklar.get_child_count())
	sahne.ana_menuye_don()


# Ana menü C düzeni ve geçiş (PLAN.md §17.4).
func _oyna_gecisle_baslar() -> void:
	sahne.ana_menuye_don()
	Engine.time_scale = 4.0
	await create_timer(2.0).timeout  # Demo oku doğsun.
	Engine.time_scale = 1.0
	sahne.ana_menu.oyna_butonu.pressed.emit()
	_dogrula(sahne._geciste, "Oyna geçişi başlatmalı")
	await process_frame
	_dogrula(sahne.oklar.get_child_count() == 0, "geçiş başlarken demo okları silinmeli")
	await create_timer(0.7).timeout
	_dogrula(sahne.durum == Durum.OYUN, "Oyna → 0,7 sn sonra durum OYUN olmalı, %d geldi" % sahne.durum)
	_dogrula(not sahne._geciste, "geçiş bitmiş olmalı")
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY, "oyunda dönüşüm birim olmalı")
	_dogrula(sahne.skor == 0, "oyun 0 skorla başlamalı")
	sahne.ana_menuye_don()


func _kaydirma_gecisle_baslar() -> void:
	sahne.ana_menuye_don()
	sahne._yon_girdisi(Yon.YUKARI)
	_dogrula(sahne._geciste, "menüde kaydırma geçişi başlatmalı")
	await create_timer(0.7).timeout
	_dogrula(sahne.durum == Durum.OYUN, "kaydırma → 0,7 sn sonra durum OYUN olmalı, %d geldi" % sahne.durum)
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY, "kaydırma sonrası dönüşüm birim olmalı")
	_dogrula(sahne.skor == 0, "kaydırma sonrası skor 0 olmalı")
	sahne.ana_menuye_don()


# Dikeyde eski düzen (PLAN.md §17.9): sütun yok, Bölümler ve Ayarlar sağ altta, logo yok.
func _dikeyde_eski_duzen() -> void:
	sahne.ana_menuye_don()
	_dogrula(not sahne.ana_menu.has_node("Sutun/Icerik/Logo"), "ana menüde logo olmamalı")
	var dikey := Vector2(800, 1280)
	sahne.ana_menu.yerlesimi_uygula(dikey)
	await process_frame  # Konteyner dizilimi bir kare sonra oturur.
	_dogrula(not sahne.ana_menu.sutun.visible, "dikeyde menü sütunu görünmemeli")
	for buton: Button in [sahne.ana_menu.bolumler_butonu, sahne.ana_menu.ayarlar_butonu]:
		var kutu := buton.get_global_rect()
		_dogrula(buton.is_visible_in_tree(), "dikeyde %s görünmeli" % buton.name)
		_dogrula(kutu.position.x > dikey.x * 0.5 and kutu.position.y > dikey.y * 0.75 and kutu.end.y <= dikey.y,
			"dikeyde %s sağ altta olmalı, %s" % [buton.name, kutu])
	sahne.ana_menu.yerlesimi_uygula(sahne.get_viewport_rect().size)
	_dogrula(sahne.ana_menu.sutun.visible and sahne.ana_menu.oyna_butonu.is_visible_in_tree(), "yataya dönünce sütun geri gelmeli")


# Ayarlar ana menüde yan sütun değil, ortada pencere; arkadaki menü düzeni değişmez.
func _ayarlar_ortada_pencere() -> void:
	sahne.ana_menuye_don()
	var ekran: Vector2 = sahne.get_viewport_rect().size
	var onceki: Transform2D = sahne.get_viewport().canvas_transform
	sahne.ayarlari_ac()
	var kutu: Rect2 = sahne.ayarlar_ekrani.sutun.get_rect()
	_dogrula(kutu.size.is_equal_approx(Yerlesim.pencere(ekran).size), "ayarlar penceresi Yerlesim.pencere boyutunda olmalı, %s" % kutu)
	_dogrula(sahne.get_viewport().canvas_transform.is_equal_approx(onceki), "ayarlar açılınca arkadaki düzen kaymamalı")
	_dogrula(sahne.ana_menu.visible, "ayarlar penceresinin arkasında ana menü kalmalı")
	sahne.ayarlari_kapat()


# Bölümler tam ekran sayfa; arkada demo oynamaz.
func _bolumler_tam_ekran() -> void:
	sahne.bolumler_ekranini_ac()
	var ekran: Vector2 = sahne.get_viewport_rect().size
	_dogrula(sahne.bolumler_ekrani.sutun.get_rect().size.is_equal_approx(ekran), "Bölümler tam ekran olmalı, %s" % sahne.bolumler_ekrani.sutun.get_rect())
	_dogrula(not sahne.uretici._calisiyor, "tam ekran Bölümler'in arkasında demo çalışmamalı")
	sahne.ana_menuye_don()


# Dikeyde duraklat menüsü de ortada pencere olur (alt panel yok).
func _dikeyde_pause_ortada_pencere() -> void:
	var dikey := Vector2(800, 1280)
	sahne.pause_ekrani.yerlesimi_uygula(dikey)
	var kutu: Rect2 = sahne.pause_ekrani.sutun.get_rect()
	_dogrula(kutu.get_center().distance_to(dikey / 2.0) < 1.0, "dikeyde pause ortada olmalı, %s" % kutu)
	sahne.pause_ekrani.yerlesimi_uygula(sahne.get_viewport_rect().size)


func _geciste_geri_tusu() -> void:
	sahne.ana_menuye_don()
	var ekran: Vector2 = sahne.get_viewport_rect().size
	var m: Dictionary = Yerlesim.menu(ekran)
	var beklenen: Transform2D = Yerlesim.dunya_donusumu(ekran, m["arena_merkez"], m["arena_olcek"])
	sahne.gecisi_baslat()
	await create_timer(0.25).timeout
	sahne._geri_tusu()
	_dogrula(not sahne._geciste and sahne.durum == Durum.MENU, "geçişte geri tuşu menüye dönmeli")
	_dogrula(sahne.ana_menu.visible and is_equal_approx(sahne.ana_menu.sutun.modulate.a, 1.0),
		"geçiş iptalinde sütun tam görünür olmalı")
	_dogrula(sahne.get_viewport().canvas_transform.is_equal_approx(beklenen),
		"geçiş iptalinde yarım dönüşüm kalmamalı")
	# Odak kaybında da yarım dönüşüm kalmamalı.
	sahne.gecisi_baslat()
	await create_timer(0.25).timeout
	sahne._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_dogrula(not sahne._geciste and sahne.durum == Durum.MENU and sahne.get_viewport().canvas_transform.is_equal_approx(beklenen),
		"geçişte odak kaybında yarım dönüşüm kalmamalı")


# Görev 6 (PLAN.md §17.4): Duraklatma sütunu açılır, oyun olduğu yerde donar.
func _duraklatinca_sutun_acilir() -> void:
	sahne.oyunu_baslat()
	sahne.duraklat()
	var ekran: Vector2 = sahne.get_viewport_rect().size
	var beklenen_sutun: Rect2 = Yerlesim.menu(ekran)["sutun"]
	_dogrula(sahne.pause_ekrani.visible, "duraklatınca pause ekranı görünmeli")
	_dogrula(sahne.pause_ekrani.sutun.size.is_equal_approx(beklenen_sutun.size), "pause sütunu C düzeni boyutunda olmalı")
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY, "duraklatınca oyun olduğu yerde donmalı")
	sahne.ana_menuye_don()


# Panelsiz bitiş yerleşimi (PLAN.md §22): başlık kalbin üstünde, butonlar altında ve kesişmez.
func _bitis_yerlesimi() -> void:
	sahne.bitis_ekrani.goster(12, 30, false)
	await process_frame
	await process_frame
	var ekran := Rect2(Vector2.ZERO, sahne.get_viewport_rect().size)
	var tekrar: Rect2 = sahne.bitis_ekrani.tekrar_butonu.get_global_rect()
	var menu: Rect2 = sahne.bitis_ekrani.menu_butonu.get_global_rect()
	var baslik_r: Rect2 = sahne.bitis_ekrani.baslik.get_global_rect()
	_dogrula(ekran.encloses(tekrar) and ekran.encloses(menu), "bitiş butonları ekranın içinde olmalı: %s, %s" % [tekrar, menu])
	_dogrula(not tekrar.intersects(menu), "Tekrar ve Menü butonları kesişmemeli")
	_dogrula(tekrar.position.y > sahne.arena.merkez.y and menu.position.y > sahne.arena.merkez.y,
		"butonlar kalp merkezinin altında olmalı")
	_dogrula(baslik_r.end.y < sahne.arena.merkez.y, "başlık kalp merkezinin üstünde olmalı")
	sahne.bitis_ekrani.gizle()


# Görev 8: 3 dakikalık (180 oyun sn) koşuda ok/kıvılcım düğümleri temizlenir, birikme olmaz.
func _uzun_oyunda_dugum_artmaz() -> void:
	# Normal hızda 3 dk koşu: ilk kez görülen saldırılardaki öğretici yavaşlatması ok sayısını düşürmesin.
	var ogretilen_yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(Saldirilar.SIRA + ["AYNA"])
	sahne.oyunu_baslat()
	await process_frame
	var bas_cocuk: int = sahne.get_child_count()
	var dogan := [0]
	var say := func(_ok): dogan[0] += 1
	sahne.uretici.ok_dogdu.connect(say)
	var en_cok_ok := 0
	var en_cok_kivilcim := 0
	var dt := 1.0 / 30.0
	for sn in 180:
		for adim in 30:
			if sahne.durum != Durum.OYUN:
				sahne.oyunu_baslat()
			var yoldakiler: Array = []
			for ok in sahne.oklar.get_children():
				if not ok.is_queued_for_deletion():
					yoldakiler.append(ok)
			var hedef := Demo.kalkan_yonu(yoldakiler)
			if hedef != Yon.YOK:
				sahne.kalkan.cevir(hedef)
			if sahne.cifte.hak_var:
				sahne.cifte_kalkan_ac()
			sahne._process(dt)
			sahne.efektler._process(dt)
		await process_frame  # queue_free() temizlensin.
		en_cok_ok = maxi(en_cok_ok, sahne.oklar.get_child_count())
		en_cok_kivilcim = maxi(en_cok_kivilcim, sahne.efektler.kivilcimlar.size())
	sahne.uretici.ok_dogdu.disconnect(say)
	_dogrula(dogan[0] >= 100, "3 dk koşuda en az 100 ok doğmalı, %d doğdu" % dogan[0])
	_dogrula(sahne.get_child_count() == bas_cocuk, "3 dk koşuda sahne çocuk sayısı artmamalı (%d → %d)" % [bas_cocuk, sahne.get_child_count()])
	_dogrula(en_cok_ok <= 40, "3 dk koşuda ok sayısı sınırlı kalmalı, en çok %d oldu" % en_cok_ok)
	_dogrula(en_cok_kivilcim <= 200, "3 dk koşuda kıvılcım sayısı sınırlı kalmalı, en çok %d oldu" % en_cok_kivilcim)
	sahne.ana_menuye_don()
	await process_frame
	_dogrula(sahne.oklar.get_child_count() == 0, "menüye dönünce eski ok kalmamalı")
	kayit.ogretilen.assign(ogretilen_yedek)


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)


# Kaybetme (PLAN.md §22): sarsıntı + kırık kalp kalır, ezilme yok, demo yok, Ant çalar.
func _kaybedince_kalp_yarilir_ve_ant_calar() -> void:
	var ses = root.get_node("Ses")
	var onceki_rekor: int = kayit.rekor if kayit != null else 0
	var hedef_skor := onceki_rekor + 15
	sahne.oyunu_baslat()
	sahne.skor = hedef_skor
	await create_timer(0.1).timeout
	sahne.oyunu_bitir()
	_dogrula(sahne.kaybetme.calisiyor, "kaybedince canlandırma başlamalı")
	_dogrula(not sahne.arena_cizim.kalp_gorunur, "canlandırma kalbi devralmalı")
	await create_timer(0.35).timeout
	_dogrula(not sahne.bitis_ekrani.visible, "canlandırma sürerken bitiş ekranı görünmemeli")
	_dogrula(sahne.get_viewport().canvas_transform.get_scale().is_equal_approx(Vector2.ONE),
		"görüntü ezilmemeli (ölçek 1)")
	var kalan: float = sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI - 0.35 + 0.2
	await create_timer(kalan).timeout
	_dogrula(sahne.bitis_ekrani.visible, "canlandırma bitince bitiş ekranı görünmeli")
	_dogrula(kayit == null or kayit.rekor == hedef_skor, "bitişte skor rekora yazılmalı")
	_dogrula(sahne.kaybetme.gorunur(), "bitiş ekranında kırık kalp görünür kalmalı")
	_dogrula(ses.kaybetme_caliyor(), "bitiş ekranında kaybetme melodisi (Ant) çalmalı")
	_dogrula(not sahne.kalkan.visible, "bitiş ekranında kalkan gizli olmalı")
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY,
		"bitiş ekranında dünya kimlik dönüşümünde kalmalı")
	_dogrula(sahne.get_node("Arayuz").transform == Transform2D.IDENTITY, "arayüz katmanı düzelmeli")
	await create_timer(1.0).timeout
	_dogrula(sahne.oklar.get_child_count() == 0, "bitiş ekranında hiç demo oku doğmamalı, %d var" % sahne.oklar.get_child_count())
	sahne.ana_menuye_don()


# Bitiş ekranından Tekrar: Ant susar, kırık kalp kalkar, kalkan ve sağlam kalp döner.
func _bitisten_tekrarda_temiz() -> void:
	var ses = root.get_node("Ses")
	sahne.oyunu_baslat()
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	sahne.bitis_ekrani.tekrar_istendi.emit()
	await process_frame
	_dogrula(sahne.durum == Durum.OYUN, "Tekrar oyunu başlatmalı")
	_dogrula(not ses.kaybetme_caliyor(), "Tekrar'da kaybetme melodisi susmalı")
	_dogrula(not sahne.kaybetme.gorunur(), "Tekrar'da kırık kalp kaybolmalı")
	_dogrula(sahne.kalkan.visible, "Tekrar'da kalkan görünmeli")
	_dogrula(sahne.arena_cizim.kalp_gorunur, "Tekrar'da sağlam kalp görünmeli")
	_dogrula(sahne.get_viewport().canvas_transform == Transform2D.IDENTITY, "Tekrar birim dönüşümle başlamalı")
	sahne.ana_menuye_don()


# Bölüm tamamlanınca: kalp sağlam kalır, Ant çalmaz, kısık pad döner.
func _bolum_tamamlaninca_kalp_saglam() -> void:
	var ses = root.get_node("Ses")
	sahne.bolumu_baslat("YAGMUR", 3)
	sahne._bolum_bitir(true)
	await create_timer(sahne.BITIS_GECIKMESI + 0.2).timeout
	_dogrula(sahne.bitis_ekrani.visible, "bölüm tamamlanınca bitiş ekranı açılmalı")
	_dogrula(sahne.arena_cizim.kalp_gorunur, "bölüm tamamlanınca kalp sağlam görünmeli")
	_dogrula(not sahne.kaybetme.gorunur(), "bölüm tamamlanınca kırık kalp olmamalı")
	_dogrula(not sahne.kalkan.visible, "bölüm tamamlanınca kalkan gizli olmalı")
	_dogrula(not ses.kaybetme_caliyor(), "bölüm tamamlanınca Ant çalmamalı")
	_dogrula(ses.pad_caliyor(), "bölüm tamamlanınca pad çalmalı")
	sahne.ana_menuye_don()


# İnceleme odağı 2: canlandırma sürerken menüye dönülünce Ant ve bitiş sonradan açılmamalı.
func _canlandirmada_menuye_donus() -> void:
	var ses = root.get_node("Ses")
	sahne.oyunu_baslat()
	sahne.oyunu_bitir()
	await create_timer(0.2).timeout
	sahne.ana_menuye_don()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.5).timeout
	_dogrula(not ses.kaybetme_caliyor(), "canlandırmada menüye dönünce Ant sonradan başlamamalı")
	_dogrula(not sahne.bitis_ekrani.visible, "canlandırmada menüye dönünce bitiş ekranı sonradan açılmamalı")
	_dogrula(not sahne.kaybetme.calisiyor and not sahne.kaybetme.gorunur(), "menüye dönünce kırık kalp kalmamalı")
	_dogrula(sahne.kalkan.visible and sahne.arena_cizim.kalp_gorunur, "menüye dönünce kalp ve kalkan görünmeli")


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


# --- Müzikal kalkan (PLAN.md §18) ---

func _blokta_melodi_notasi() -> void:
	sahne.oyunu_baslat()
	sesler.clear()
	sahne._blok_say()
	sahne._blok_say()
	_dogrula(sesler == ["nota_64", "nota_62"], "bloklar melodiyi sırayla çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()


func _yeni_saldirida_akor_ilerler() -> void:
	sahne.oyunu_baslat()
	sesler.clear()
	sahne.uretici.saldiri_basladi.emit("KUSATMA")
	_dogrula(sesler == ["pad_f", "kart_f"], "yeni saldırıda pad F'ye geçmeli, kart sesi çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()
	sesler.clear()
	sahne.uretici.saldiri_basladi.emit("KUSATMA")  # Menüdeki demo akoru ilerletmez.
	_dogrula(sesler.is_empty(), "menüde demo saldırısı akoru ilerletmemeli, %s geldi" % [sesler])


func _olumde_pad_soner() -> void:
	var ses = root.get_node("Ses")
	sahne.oyunu_baslat()
	sesler.clear()
	sahne.oyunu_bitir()
	_dogrula(sesler == ["olum_am"], "ölümde o anki akorun ölüm sesi çalmalı, %s geldi" % [sesler])
	_dogrula(not ses.pad_caliyor(), "ölümde pad sönmeye başlamalı")
	await create_timer(ses.OLUM_SONMESI + 0.05).timeout  # Ölümde pad söner.
	_dogrula(not ses._pad[0].playing and not ses._pad[1].playing, "ölümden sonra pad oynatıcıları durmuş olmalı")
	var kalan: float = sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI - ses.OLUM_SONMESI + 0.15
	await create_timer(kalan).timeout
	_dogrula(sahne.bitis_ekrani.visible, "bitiş ekranı görünmeli")
	_dogrula(not ses.pad_caliyor() and ses.kaybetme_caliyor(), "ölüm bitişinde pad yerine kaybetme melodisi çalmalı")
	sahne.ana_menuye_don()


# Review Focus 4: Tekrar melodiyi ve akoru baştan alır.
func _tekrarda_melodi_ve_pad_bastan() -> void:
	sahne.oyunu_baslat()
	for i in 3:
		sahne._blok_say()
	sahne.uretici.saldiri_basladi.emit("KUSATMA")
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	sesler.clear()
	sahne.bitis_ekrani.tekrar_istendi.emit()
	sahne._blok_say()
	_dogrula(sesler == ["pad_am", "nota_64"], "Tekrar'da pad Am'den, melodi baştan başlamalı, %s geldi" % [sesler])
	_dogrula(is_equal_approx(root.get_node("Ses").pad_seviyesi(), 1.0), "oyunda pad tam düzeyde olmalı")
	sahne.ana_menuye_don()


# Kullanıcı (2026-12-07): menüdeki demoda kalbe gelen oklar da nota çalar; pad gibi kısık.
func _menude_demo_nota_calar() -> void:
	var ses = root.get_node("Ses")
	sahne.ana_menuye_don()
	sesler.clear()
	Engine.time_scale = 4.0
	await create_timer(3.0).timeout
	Engine.time_scale = 1.0
	_dogrula(sesler.any(func(ad): return ad.begins_with("nota_")), "menüdeki demo okları nota çalmalı, %s" % [sesler])
	_dogrula(ses.son_nota_db() < -1.0, "menüde notalar kısık çalmalı, %.1f dB" % ses.son_nota_db())
	_dogrula(ses.pad_caliyor() and ses.pad_seviyesi() < 1.0, "menüde pad kısık çalmalı")


# Review Focus 3: duraklatmada stil değişince pad hemen yeni tınıya geçer.
func _stil_degisince_pad_yeni_tiniya_gecer() -> void:
	var ses = root.get_node("Ses")
	sahne.oyunu_baslat()
	sahne.duraklat()
	sahne.pause_ekrani.ayarlar_butonu.pressed.emit()
	sesler.clear()
	sahne.ayarlar_ekrani.ses_stili_butonu("fiziksel").pressed.emit()
	_dogrula(ses.stil == "fiziksel" and kayit.ses_stili == "fiziksel", "stil uygulanıp kaydedilmeli")
	var padler := sesler.filter(func(ad): return ad.begins_with("pad_"))  # Butonun tıkı da çalar.
	_dogrula(padler == ["pad_am"] and ses.pad_dosyasi().begins_with("res://sesler/fiziksel/"),
		"pad fiziksel tınıya geçmeli, %s / %s" % [sesler, ses.pad_dosyasi()])
	sahne.ayarlar_ekrani.ses_stili_butonu("neon").pressed.emit()
	sahne.ana_menuye_don()


# Kullanıcı (2026-12-07): ayna kalkanı açılınca halka (yedek can) kalır ve bir oku yine yutar.
func _ayna_acilinca_halka_kalir() -> void:
	sahne.oyunu_baslat()
	for i in CifteKalkan.GEREKEN_BLOK:
		sahne._blok_say()
	_dogrula(sahne.hud.get_node_or_null("CifteKalkanButonu") == null, "ayna butonu kalkmış olmalı (PLAN.md §19)")
	_dogrula(sahne.arena_cizim.halka_var and sahne.hud.yetenekler.ayna == "hazir" and sahne.hud.yetenekler.halka,
		"40 blokta halka ve hazır ayna göstergede yanmalı")
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "ayna açılmalı")
	_dogrula(sahne.arena_cizim.halka_var, "ayna açılınca halka çizimde kalmalı")
	_dogrula(sahne.hud.yetenekler.ayna == "acik" and sahne.hud.yetenekler.halka, "ayna açılınca göstergede açık, halka duruyor")
	var oran: float = sahne.hud.yetenekler.kalan_oran
	await create_timer(0.5).timeout
	_dogrula(sahne.hud.yetenekler.kalan_oran < oran, "açık aynanın yayları kalan süreyle kısalmalı")
	sahne.ana_menuye_don()


# Kullanıcı (2026-12-07): Girdap'ın sarmal oku doğarken akora uygun dönen bir ses; menü demosunda yok.
func _girdap_okunda_ses() -> void:
	sahne.oyunu_baslat()
	sesler.clear()
	sahne._ok_dogdu(_test_oku(OkYolu.SARMAL))
	sahne._ok_dogdu(_test_oku(OkYolu.DUZ))
	_dogrula(sesler == ["girdap_am"], "sarmal ok doğunca yalnızca girdap sesi çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()
	sesler.clear()
	sahne._ok_dogdu(_test_oku(OkYolu.SARMAL))
	_dogrula(sesler.is_empty(), "menü demosunda girdap sesi çalmamalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()


func _test_oku(yol: int) -> Node:
	var ok = load("res://scriptler/ok.gd").new()  # Ok sınıfı burada derlenmez (Tema autoload'u).
	ok.yol = yol
	return ok


# Kalan anlar (PLAN.md §18.7 adım 3): kademe, bölüm sonu, Ping-Pong ışıkları, buton, geçiş.
func _kalan_anlar_calar() -> void:
	sahne.bolumu_baslat("KUSATMA", 0)
	sesler.clear()
	sahne._kademe_basladi(1, false)
	_dogrula(sesler == ["kademe_am", "pad_am_2"], "kademe atlayınca kademe sesi çalmalı, pad 2. kademeye geçmeli (PLAN.md §21); %s geldi" % [sesler])
	sesler.clear()
	sahne.uretici.duyuru_yandi.emit(true)
	sahne.uretici.duyuru_yandi.emit(false)
	_dogrula(sesler == ["ping_am", "pong_am"], "Ping-Pong ışıkları A'da ping, B'de pong çalmalı, %s geldi" % [sesler])
	sesler.clear()
	sahne._bolum_bitir(true)
	_dogrula(sesler.has("bolum_sonu"), "bölüm tamamlanınca bölüm sonu sesi çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()
	sesler.clear()
	sahne.ana_menu.ayarlar_butonu.pressed.emit()
	_dogrula(sesler.has("tik"), "butona basınca tık çalmalı, %s geldi" % [sesler])
	sahne.ayarlar_ekrani.geri_butonu.pressed.emit()
	sesler.clear()
	sahne.gecisi_baslat()
	_dogrula(sesler == ["gecis"], "menüden oyuna geçişte geçiş sesi çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()


func _sayimda_notalar() -> void:
	sahne.oyunu_baslat()
	sahne.duraklat()
	sesler.clear()
	sahne.devam_et()
	await create_timer(sahne.GERI_SAYIM_ADIMI * 3 + 0.2).timeout
	_dogrula(sesler == ["sayim_am", "sayim_am", "sayim_am", "sayim_son_am"],
		"3-2-1'de üç sayım ve başlarken son nota çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()


func _yeni_rekorda_ses() -> void:
	kayit.rekor = 0
	sahne.oyunu_baslat()
	sahne.skor = 7
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	_dogrula(sesler.has("rekor_am"), "yeni rekorla bitiş ekranında rekor sesi çalmalı, %s geldi" % [sesler])
	sahne.ana_menuye_don()



# Ekran düzeni (PLAN.md §19): tema değişince skor kutusu yeni renklerle yeniden çizilir.
func _tema_degisince_kutu_yeniden_cizilir() -> void:
	var tema := root.get_node("Tema")
	sahne.oyunu_baslat()
	tema.sonraki()
	await process_frame
	var rekor_etiketi: Label = sahne.hud.skor_kutusu.rekor_etiketi
	var renk: Color = rekor_etiketi.get_theme_color("font_color")
	_dogrula(renk.is_equal_approx(tema.renk("rekor")), "tema değişince rekor rengi yeni temadan gelmeli, %s" % renk)
	tema.sonraki()
	await process_frame


# Bölümde kutuda bölüm adı yok: rekor ve skor yerinde "–" (kullanıcı, PLAN.md §20).
func _bolumde_kutu_tire() -> void:
	sahne.bolumu_baslat("GIRDAP", 1)
	_dogrula(root.get_node("Ses").kademe == 2, "bölüm 2. kademeden başlayınca pad 2. kademede olmalı")
	# Kullanıcı (2026-12-07): bölüm açık olan son kademede biter; bitişte kilit notu.
	var gorulen_yedek: Dictionary = kayit.gorulen.duplicate()
	kayit.gorulen = { "YAGMUR": 3 }
	sahne.bolumu_baslat("YAGMUR", 2)
	_dogrula(sahne.bolum_akisi.son_kademe == 2, "4. kademe kilitliyken bölüm 3. kademede bitmeli, son %d" % sahne.bolum_akisi.son_kademe)
	var bitis = sahne.bitis_ekrani
	bitis.bolum_goster("YAGMUR", 2, true, true)
	_dogrula(bitis.rekor.visible and bitis.rekor.text == tr("KILIT_NOTU"), "kilitli kademe kaldıysa bitişte not görünmeli")
	bitis.bolum_goster("YAGMUR", 3, true, false)
	_dogrula(not bitis.rekor.visible, "tüm kademeler bittiyse not görünmemeli")
	bitis.gizle()
	kayit.gorulen = gorulen_yedek
	sahne.bolumu_baslat("GIRDAP", 1)
	var kutu = sahne.hud.skor_kutusu
	_dogrula(kutu.bolumde and kutu.skor_etiketi.text == "–" and kutu.rekor_etiketi.text == "–"
		and kutu.skor_etiketi.visible and kutu.rekor_etiketi.visible, "bölümde kutuda iki \"–\" olmalı")
	sahne.oyunu_baslat()
	_dogrula(not kutu.bolumde and kutu.skor_etiketi.visible, "ana oyunda kutu skoru göstermeli")


# Hız oku (PLAN.md §19.5): ana oyunda 60. sn'de 2. kademe ve kademe sesi.
func _ana_oyunda_60_snde_kademe_2() -> void:
	sahne.oyunu_baslat(59.5)
	var ok = sahne.hud.skor_kutusu.hiz_oku
	_dogrula(ok.kademe == 1, "59,5. sn'de 1. kademe olmalı, %d" % ok.kademe)
	sesler.clear()
	await create_timer(0.7).timeout
	_dogrula(ok.kademe == 2, "60. sn geçince 2. kademe olmalı, %d" % ok.kademe)
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("kademe_")), "kademe atlayınca kademe sesi çalmalı: %s" % [sesler])
	var ses = root.get_node("Ses")
	_dogrula(ses.kademe == 2 and ses.pad_dosyasi().ends_with("_2.ogg"),
		"2. kademede pad sertleşen döngüye geçmeli (PLAN.md §21), %d / %s" % [ses.kademe, ses.pad_dosyasi()])


# Tekrar: ok sessizce yeni koşunun kademesine döner.
func _tekrarda_hiz_oku_sifirlanir() -> void:
	sahne.oyunu_baslat(130.0)
	var ok = sahne.hud.skor_kutusu.hiz_oku
	_dogrula(ok.kademe == 3, "130. sn'den başlayınca 3. kademe olmalı, %d" % ok.kademe)
	var ses = root.get_node("Ses")
	_dogrula(ses.kademe == 3 and ses.pad_dosyasi().ends_with("_3.ogg"),
		"130. sn'den başlayan koşunun pad'i 3. kademede olmalı, %s" % ses.pad_dosyasi())
	sesler.clear()
	sahne._tekrar()
	_dogrula(ok.kademe == 1, "Tekrar'da 1. kademeye dönmeli, %d" % ok.kademe)
	_dogrula(ses.kademe == 1 and ses.pad_dosyasi().ends_with("/pad_am.ogg"),
		"Tekrar'da pad sakin döngüye dönmeli, %s" % ses.pad_dosyasi())
	_dogrula(not sesler.any(func(ad: String): return ad.begins_with("kademe_")), "Tekrar'da kademe sesi çalmamalı")


# --- Saldırı öğreticileri (PLAN.md §23) ---

func _ogretici_ilk_saldirida() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	if sahne.get("ogretici") == null or sahne.hud.get("ogretici_yazisi") == null:
		_dogrula(false, "oyun.ogretici veya hud.ogretici_yazisi yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("GIRDAP")
	_dogrula(sahne.ogretici.aktif(), "ilk saldırıda öğretici başlamalı")
	_dogrula(sahne.hud.ogretici_yazisi.visible and sahne.hud.ogretici_yazisi.text == tr("OGRETICI_GIRDAP"),
		"öğretici yazısı GIRDAP metnini göstermeli, '%s'" % sahne.hud.ogretici_yazisi.text)
	var cizim = sahne.get("ogretici_cizim")
	_dogrula(cizim != null and cizim.ad == "GIRDAP" and cizim.visible, "öğretici ipucu çizimi GIRDAP göstermeli")
	await create_timer(0.5).timeout
	_dogrula(sahne.ogretici.hiz_carpani() < 0.4, "0,5 sn sonra oyun yavaşlamış olmalı, %.2f" % sahne.ogretici.hiz_carpani())
	var bas_sure: float = sahne.gecen_sure
	await create_timer(0.5).timeout
	var artis: float = sahne.gecen_sure - bas_sure
	_dogrula(artis < 0.25, "yavaşlamada 0,5 gerçek sn'de oyun saati < 0,25 artmalı, %.3f" % artis)
	# İnceleme odağı 1: duraklat → devam sırasında çarpan korunmalı.
	sahne.duraklat()
	await create_timer(0.3).timeout
	_dogrula(sahne.ogretici.hiz_carpani() < 0.4, "duraklamada öğretici çarpanı bozulmamalı")
	sahne.ogretici.iptal()
	sahne.ana_menuye_don()
	_dogrula(cizim != null and not cizim.visible, "menüye dönünce öğretici ipucu gizlenmeli")
	kayit.ogretilen.assign(yedek)


func _ogretici_bir_kez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["GIRDAP"])
	sahne.oyunu_baslat()
	if sahne.get("ogretici") == null:
		_dogrula(false, "oyun.ogretici yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("GIRDAP")
	_dogrula(not sahne.ogretici.aktif(), "daha önce görülen saldırıda öğretici çıkmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _ogretici_bolumde_yok() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.bolumu_baslat("GIRDAP", 0)
	if sahne.get("ogretici") == null:
		_dogrula(false, "oyun.ogretici yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("GIRDAP")
	_dogrula(not sahne.ogretici.aktif(), "bölüm modunda öğretici başlamamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _ogreticide_olunce_isaretlenmez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	if sahne.get("ogretici") == null:
		_dogrula(false, "oyun.ogretici yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("GIRDAP")
	await create_timer(0.35).timeout
	sahne.oyunu_bitir()
	_dogrula(not kayit.ogretici_gorulmus("GIRDAP"), "öğreticide ölünce saldırı öğretilmiş sayılmamalı")
	_dogrula(is_equal_approx(sahne.ogretici.hiz_carpani(), 1.0), "ölünce hız çarpanı 1'e dönmeli")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _ayna_ogreticisi() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	if sahne.get("ogretici") == null or sahne.hud.get("ogretici_yazisi") == null:
		_dogrula(false, "oyun.ogretici veya hud.ogretici_yazisi yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	for i in CifteKalkan.GEREKEN_BLOK:
		sahne._blok_say()
	_dogrula(kayit.ogretici_gorulmus("AYNA"), "40 blokta ayna öğreticisi kaydedilmeli")
	_dogrula(sahne.hud.ogretici_yazisi.visible and sahne.hud.ogretici_yazisi.text == tr("OGRETICI_AYNA"),
		"ayna öğreticisi görünmeli, '%s'" % sahne.hud.ogretici_yazisi.text)
	_dogrula(is_equal_approx(sahne.ogretici.hiz_carpani(), 1.0), "ayna öğreticisinde yavaşlatma olmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _ogretici_ipucu() -> void:
	var cizim = sahne.get("ogretici_cizim")
	if cizim == null:
		_dogrula(false, "oyun.ogretici_cizim yok")
		return
	cizim.goster("KISKAC")
	_dogrula(cizim.ad == "KISKAC" and cizim.visible, "ipucu KISKAC için görünmeli")
	cizim.gizle()
	_dogrula(not cizim.visible, "gizle() sonrası ipucu görünmemeli")


func _ogretici_sifirla() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretici_gordu("YAGMUR")
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	if not sahne.ayarlar_ekrani.has_method("ogretici_sifirla_butonu"):
		_dogrula(false, "AyarlarEkrani.ogretici_sifirla_butonu() yok")
		sahne.ayarlari_kapat()
		kayit.ogretilen.assign(yedek)
		return
	var buton: Button = sahne.ayarlar_ekrani.ogretici_sifirla_butonu()
	_dogrula(not buton.disabled and buton.text == tr("SIFIRLA"), "Ayarlar açılınca Sıfırla etkin olmalı")
	buton.pressed.emit()
	_dogrula(kayit.ogretilen.is_empty(), "Sıfırla öğretilenleri boşaltmalı")
	_dogrula(buton.disabled and buton.text == tr("SIFIRLANDI"), "Sıfırla basınca devre dışı ve 'Sıfırlandı' olmalı")
	sahne.ayarlari_kapat()
	sahne.ayarlari_ac()
	_dogrula(not buton.disabled and buton.text == tr("SIFIRLA"), "Ayarlar yeniden açılınca Sıfırla tekrar etkin olmalı")
	sahne.ayarlari_kapat()
	kayit.ogretilen.assign(yedek)

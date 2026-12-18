extends SceneTree

# Durum makinesi duman testi: gerçek oyun sahnesinde pause / geri tuşu / geri sayım /
# güvenli alan geçişlerini başsız doğrular.
#   godot --headless --path . --script res://testler/duman_durum.gd

const KAYMA_BEKLEME := 0.3  # Ekran/panel açılırken oynayan kayma animasyonunun süresi (sn).

var sahne: Node
var kayit: Node
var hatalar: Array[String] = []
var sesler: Array[String] = []  # Ses.calindi ile çalınan dosyaların kısa adları (PLAN.md §18).


# Ilerleme.kademe_skoru'nu çalışma anında yükler: Ilerleme HizOku'ya, HizOku da Ses autoload'una
# bağlı; SceneTree betiği autoload'lar kurulmadan derlendiği için sınıf adıyla anılamaz.
func _kademe_skoru(kademe: int) -> int:
	return load("res://scriptler/ilerleme.gd").kademe_skoru(kademe)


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
	# Varsayılan: bütün öğreticiler görülmüş sayılır; öğretici testleri listeyi kendi kurar.
	kayit.ogretilen.assign(Saldirilar.SIRA)
	kayit.ogretilen.append_array(["TEMEL", "MAVI_OK", "AYNA", "KALKAN_DUGME", "YUK", "ULTI"])
	await _cift_geri_bildirimi_tek_basis_sayilir()
	await _geri_tusu_pause_ekraninda_devam_eder()
	await _geri_sayimda_geri_tusu_tekrar_duraklatir()
	await _saldiri_ortasinda_pause_kaldigi_yerden_surer()
	await _cifte_kalkan_duraklamada_durur_tekrarda_sifirlanir()
	_tekrar_yeni_akis_baslatir()
	await _ad_kayip_cikar()
	_ust_uste_kartta_ad_tek()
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
		await _bolum_mavi_yetmezse_devam_yok()
		await _bolumde_pause_menu_bolumlere_doner()
		await _kademede_hak_verilir()
		await _boss_basinda_tam_kalkan()
		await _test_modunda_kayit_yazilmaz()
		await _zafer_aninda_pause_zaman_olcegi_duzelir()
		await _zafer_sonrasi_bitis_ekrani()
		await _boss_asamasi_efekt_sifirlanir()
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
	_kiskac_disinda_ayna_acilmaz()
	await _ayna_acilinca_halka_kalir()
	# Yetenekler Görev 4: tam kalkan düğmeyle (spec 2026-12-18 §6.3).
	test_kalkan_akisi_hak_tak_kir()
	kalkan_izi_bitince_halka_gorunur()
	kalkan_izi_duraklatmada_donar()
	iz_surerken_halka_kirilirsa_cizilmez()
	test_ana_oyunda_otomatik_halka_yok()
	test_yukler_kurtarici()
	# Yetenekler Görev 6: yük animasyonları arenada (spec §7.2).
	yukler_arenada_yonlerden_gelir()
	dolu_yukte_ok_degerse_kirilir()
	ustalikta_kalkan_dugmesi()
	hizli_baslangic_secici()
	iz_surerken_gelen_yuk_halkayla_gorunur()
	test_kilpayi_3_sayar()
	test_halka_varken_dugme_pasif()
	# Yetenekler Görev 5: düğmeler, kademe göstergesi, girdi kuralı (spec §6.5, Review Focus 1 ve 5).
	await kademe_1_dugmeler_gizli()
	await kademe_2_kalkan_gorunur_ulti_gizli()
	await kademe_4_ikisi_gorunur_guvenli_alanda()
	await bolumde_dugmeler_gizli()
	await dugmede_baslayan_kaydirma_kalkani_cevirir()
	await dugmeye_cift_dokunus_aynayi_acmaz()
	await dugmeye_tek_dokunus_kalkani_takar()
	await centikli_ekranda_dugmeye_dokunus()
	await dikey_telefonda_dugmeler_guvenli()
	await centik_yer_degistirince_dugmeler_yerlesir()
	await q_tusu_kalkani_takar()
	# Yetenekler Görev 7: Zaman Baloncuğu ulti akışı (spec §6.4, §8; Review Focus 3 ve 4).
	ulti_dolu_e_tusu_baslatir()
	ulti_oklar_yavaslar()
	kopya_ayni_yone_ilk_kaydirmada()
	farkli_yon_kopya_gondermez_cevirir()
	kopya_isirik_esini_isaretler()
	ulti_bitince_ekran_temiz_ve_nefes()
	ulti_duraklatmada_donar()
	olumde_ulti_iptal_dolum_korunur()
	devam_yollari_ulti()
	ogretici_sirasinda_ulti_baslamaz()
	ultiden_cikis_bolumu_etkilemez()
	# Yetenekler Görev 9: yetenek öğreticileri (ISARET), "Geç" hatası, HALKA öğreticisi yok (spec §6.6, §8 #7–8).
	ilk_hakta_kalkan_ogreticisi()
	kalkan_ogreticisinde_gec()
	yuk_ogreticisi_tek_kart()
	ulti_ogreticisi_baloncugu_acar()
	ulti_sirasinda_ogretici_ertelenir()
	mavi_ogretici_ultide_acilmaz()
	await ogretici_kartinda_seri_gizli()
	await gec_sonrasi_saldiri_gelir()
	await kendiliginden_biten_iptal_eder()
	await halka_ogreticisi_yok()
	yetenek_kullanilinca_bekleyen_ogretici_gorulur()
	if sahne.has_method("ayarlari_ac"):
		_ayarlar_ana_menuden_acilir_ve_geri_doner()
		_ayarlar_bolumleri_sirali()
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
	await _menu_tuslari_ekranda()
	await _uzun_ekranda_menu_ve_bitis()
	await _diger_ekranlar_tasmaz()
	await _tema_degisince_menu_yenilenir()
	await _magaza_dar_ekranda_dort_sekme()
	await _kayan_listeye_dokunus_takmaz()


# Tema değişince ana menü kendini yeniden biçimlendirmeli (düğme rengi tazelenir).
func _tema_degisince_menu_yenilenir() -> void:
	var tema = root.get_node("Tema")
	tema.sec("neon")
	sahne.skinleri_ac()
	await process_frame
	tema.sec("synthwave")
	await process_frame
	var arka: Color = sahne.ana_menu.oyna_butonu.get_theme_stylebox("normal").bg_color
	var beklenen := Color("#ff5fa8")
	_dogrula(absf(arka.r - beklenen.r) < 0.01 and absf(arka.g - beklenen.g) < 0.01 and absf(arka.b - beklenen.b) < 0.01,
		"tema değişince oyna düğmesi yeniden renklenmeli (%s ~ %s)" % [arka, beklenen])
	tema.sec("neon")
	sahne.skinleri_kapat()
	await process_frame


# Dar ve geniş ekranda mağazanın beş sekmesi ile geri düğmesi görünür kalmalı; Türkçe ve İngilizce.
func _magaza_dar_ekranda_dort_sekme() -> void:
	var eski_yerel: String = TranslationServer.get_locale()
	for dil: String in ["tr", "en"]:
		TranslationServer.set_locale(dil)
		for boyut: Vector2 in [Vector2(720.0, 1600.0), Vector2(1280.0, 800.0), Vector2(540.0, 1200.0)]:
			sahne.skinleri_ac()
			sahne.skinler_ekrani.yerlesimi_uygula(boyut)
			await process_frame
			await process_frame
			var alan := Rect2(Vector2.ZERO, boyut)
			var pencere: Rect2 = sahne.skinler_ekrani.sutun.get_global_rect()
			_dogrula(sahne.skinler_ekrani._sekme_butonlari.size() == 4,
				"%s/%s ekranında 4 sekme butonu olmalı, %d" % [dil, boyut, sahne.skinler_ekrani._sekme_butonlari.size()])
			var kutular: Array[Rect2] = []
			for anahtar in sahne.skinler_ekrani._sekme_butonlari:
				var buton: Control = sahne.skinler_ekrani._sekme_butonlari[anahtar]
				var kutu: Rect2 = buton.get_global_rect()
				_dogrula(alan.encloses(kutu),
					"'%s' sekme butonu %s/%s ekranında tamamen görünmeli" % [anahtar, dil, boyut])
				_dogrula(pencere.encloses(kutu),
					"'%s' sekmesi %s/%s penceresinin içinde olmalı" % [anahtar, dil, boyut])
				# Yazı düğmenin içinde kalmalı (kırpılmamalı): iç paylar (kapsülün content margin'leri)
				# çıkarıldıktan sonra sığmalı.
				var font: Font = buton.get_theme_font("font")
				var yazi_boy: int = buton.get_theme_font_size("font_size")
				var yazi_en: float = font.get_string_size(buton.text, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy).x
				var stil: StyleBox = buton.get_theme_stylebox("normal")
				var ic_en: float = kutu.size.x - stil.content_margin_left - stil.content_margin_right
				_dogrula(yazi_en <= ic_en + 0.5,
					"'%s' sekme yazısı sığmalı (%s/%s): %.1f > %.1f" % [buton.text, dil, boyut, yazi_en, ic_en])
				_dogrula(yazi_boy >= sahne.skinler_ekrani.SEKME_YAZI_ASGARI,
					"'%s' sekme yazı boyu en küçükten büyük olmalı, %d" % [buton.text, yazi_boy])
				kutular.append(kutu)
			for i in kutular.size():
				for j in range(i + 1, kutular.size()):
					_dogrula(not kutular[i].intersects(kutular[j]),
						"%s/%s: sekmeler çakışmamalı" % [dil, boyut])
			var satir: HBoxContainer = sahne.skinler_ekrani.sekme_satiri
			_dogrula(satir.get_combined_minimum_size().x <= satir.size.x + 0.5,
				"%s/%s: dört sekme tek satıra sığmalı (%.1f > %.1f)" % [dil, boyut,
					satir.get_combined_minimum_size().x, satir.size.x])
			_dogrula(alan.encloses(sahne.skinler_ekrani.geri_butonu.get_global_rect()),
				"geri butonu %s/%s ekranında tamamen görünmeli" % [dil, boyut])
			sahne.skinleri_kapat()
			await process_frame
	TranslationServer.set_locale(eski_yerel)


# Kayan (fiske/lastik) listeye dokunmak yalnızca listeyi durdurur; kısa dokunuş skin takmaz.
func _kayan_listeye_dokunus_takmaz() -> void:
	var eski_ok: String = kayit.ok_skin
	var eski_acik: Array[String] = kayit.acik_oklar.duplicate()
	kayit.acik_oklar.assign(["kalp", "su"])
	kayit.ok_skin = "kalp"
	sahne.skinleri_ac()
	await process_frame
	sahne.skinler_ekrani.sekme_sec("ok")
	await process_frame
	var kart: Control = sahne.skinler_ekrani.kart_butonu("su")
	if kart == null:
		_dogrula(false, "ok sekmesinde 'su' kartı bulunamadı")
		kayit.ok_skin = eski_ok
		kayit.acik_oklar.assign(eski_acik)
		sahne.skinleri_kapat()
		return
	var nokta: Vector2 = _pencere_konumu(kart, kart.size * 0.5)
	# Liste kayan haldeyken dokun: yalnızca durdurur, takmaz.
	sahne.skinler_ekrani._kaydirma.konum = -40.0
	await process_frame
	_dogrula(sahne.skinler_ekrani._kaydirma.hareketli(), "liste kayan halde olmalı (test kurulumu)")
	await _gercek_dokun(nokta)
	_dogrula(kayit.ok_skin == "kalp", "kayan listeye dokunmak skin takmamalı (%s)" % kayit.ok_skin)
	_dogrula(sahne.skinler_ekrani._dokunus_ad == "", "kayan listeye dokunuş kısa dokunuş başlatmamalı")
	# Liste durunca aynı dokunuş skini takar (davranış değişmedi).
	await create_timer(0.8).timeout
	await process_frame
	_dogrula(not sahne.skinler_ekrani._kaydirma.hareketli(), "lastik geri dönüşü bitmeli")
	await _gercek_dokun(nokta)
	_dogrula(kayit.ok_skin == "su", "duran listede kısa dokunuş skini takmalı (%s)" % kayit.ok_skin)
	kayit.ok_skin = eski_ok
	kayit.acik_oklar.assign(eski_acik)
	sahne.skinleri_kapat()
	await process_frame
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
	await _siradaki_ok_kademe_renginde()
	_dikeyde_saldiri_adi_ust_boslukta()
	_bolumler_sag_alt_butonlar_ve_guvenli_alan()
	await _dinamik_bitis_ve_kademeli_blok_sesi()
	await _ucretsiz_devam_kalp_tamiri_ve_hayal_kirikligi()
	_mavi_ok_toplama_ve_blok()
	_mavi_ok_devam_rekor_ve_ucretsiz_tepki()
	_pingpong_blok_sesi_duyuru_ile_ayni()
	await _skinler_yerlesimi()
	_skinler_ekrani_ve_secim()
	await _skinler_ses_onizleme_ve_geri_donus()
	await _skinler_gercek_dokunus()
	await _skinler_sekme_sonrasi_kaydirma()
	await _hayalet_ilk_saldirida()
	await _hayalet_bitince_sira_sende()
	_hayalette_girdi_kapali()
	await _hayalet_kiskac_aynasi()
	_hayalet_menuye_donunce_gorulmez()
	await _ogretici_alan_bos()
	await _tanitim_karti()
	await _tanitim_suresiz_ve_gec()
	await _gec_tusu_kalkani_cevirmez()
	await _ogretici_kart_tasmaz()
	await _ogretici_tek_duzen_ve_kalkan_ustu()
	await _halka_ve_kiskac_hologrami_karismaz()
	_ogretici_bir_kez()
	_ogretici_bolumde_yok()
	_bloklar_ayna_hakki_vermez()
	_ogretici_sifirla()
	await _temel_ogretici_akisi()
	await _temel_yarida_menu()
	await _temel_bolumde_yok()
	await _temel_duraklat_devam()
	await _kiskac_uyarisi()
	await _kiskacta_cift_dokunus_ayna()
	# Görevler ve başarımlar (PLAN.md §41).
	if kayit != null and kayit.has_method("sayac"):
		await _gorev_skor_sayaci()
		await _gorev_seri_sayaci()
		await _gorev_boss_sayaci()
		await _gorev_ilk_okta_olum()
		await _gorev_test_modu_ana_oyunu_etkilemez()
		await _gorev_bildirim_seridi()
		await _patron_skini_cizilir()
		await _gorevler_ekrani_menu()
		await _gorevler_duraklatmadan()
		await _bitis_ekrani_gorev_satiri()
	else:
		_dogrula(false, "Kayit görev API'si yok (sayac)")
	await _level_modu_akisi()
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


# Ayna kalkanı: hak yokken açılmaz; açıkken duraklamada süre akmaz; Tekrar her şeyi sıfırlar.
func _cifte_kalkan_duraklamada_durur_tekrarda_sifirlanir() -> void:
	sahne.oyunu_baslat()
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "hak yokken çifte kalkan açılmamalı")
	sahne.cifte.hak_var = true
	sahne.uretici.akis.aktif_ad = "KISKAC"  # Ayna yalnız Kıskaç'ta açılır (§43).
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik and sahne.kalkan.karsi_oran > 0.0, "hak varken çifte kalkan açılmalı ve çizilmeli")
	sahne.duraklat()
	var kalan: float = sahne.cifte.kalan_sure
	await create_timer(2.0).timeout
	_dogrula(is_equal_approx(sahne.cifte.kalan_sure, kalan), "duraklamada çifte kalkan süresi akmamalı")
	sahne.oyunu_baslat()
	_dogrula(not sahne.cifte.acik and not sahne.cifte.hak_var and sahne.cifte.halka_sayac == 0, "Tekrar çifte kalkanı sıfırlamalı")
	_dogrula(sahne.kalkan.karsi_oran == 0.0, "Tekrar karşı kalkanı kaldırmalı")
	_dogrula(not sahne.arena_cizim.halka_var, "Tekrar halkayı söndürmeli")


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
	# Önceki testler oyun oynayıp rekoru büyütüyor; bu test kendi tabanını kurar (sıra bağımsız).
	kayit.rekor = 0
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


# Saldırı sayfası: tek Oyna düğmesi bölümü 1. seviyeden başlatır; test modunda seviye seçici var.
func _saldiri_sayfasi_kademeler() -> void:
	kayit.gorulen = {"GIRDAP": 3}
	sahne.bolumler_ekranini_ac("GIRDAP")
	var b = sahne.bolumler_ekrani
	_dogrula(b.sayfa_acik and b.sayfa_adi == "GIRDAP", "saldırı adıyla açılınca sayfası açık olmalı")
	_dogrula(b.geri_butonu.visible and b.ana_menu_butonu.visible, "sayfada Geri ve Ana menü tuşları olmalı")
	_dogrula(b.oyna_butonu().visible and not b.oyna_butonu().disabled, "açık saldırıda Oyna basılabilir olmalı")
	_dogrula(b._seviye_cizgisi.visible and not b._seviye_cizgisi.yanip_sonme, "sayfada sönük seviye çizgisi olmalı")
	b.geri_butonu.pressed.emit()
	_dogrula(not b.sayfa_acik and b.kart_adlari()[b.odak] == "GIRDAP", "Geri diziye, Girdap'ta dönmeli")
	sahne.bolumler_ekranini_ac("GIRDAP")
	b.oyna_butonu().pressed.emit()
	_dogrula(sahne.durum == Durum.OYUN, "Oyna bölümü başlatmalı, durum %d" % sahne.durum)
	_dogrula(sahne.bolum_adi == "GIRDAP" and sahne.bolum_seviye == 0, "Oyna 1. seviyeden başlamalı")
	_dogrula(not b.visible, "bölüm başlayınca Bölümler ekranı gizlenmeli")
	_dogrula(sahne.uretici.akis is BolumAkisi, "bölümde ok üretici bölüm akışını kullanmalı")
	# Test modu seviye seçici: 5. düğme 5. seviyeden başlatır.
	kayit.gorulen["PINGPONG"] = 1
	sahne.bolumler_ekranini_ac("PINGPONG")
	b.test_modu = true
	b.yerlesimi_uygula(sahne.get_viewport_rect().size)
	_dogrula(b.seviye_secici_butonu(7).visible, "test modunda boss seçici görünmeli")
	b.seviye_secici_butonu(4).pressed.emit()
	_dogrula(sahne.durum == Durum.OYUN and sahne.bolum_seviye == 4,
		"seçici 5. seviyeden başlatmalı, seviye %d" % sahne.bolum_seviye)
	b.test_modu = false
	sahne.ana_menuye_don()


# Ana oyunda başlayan saldırı Bölümler'de o hıza kadar açılır (PLAN.md §20).
func _ana_oyunda_gorulen_saldiri_acilir() -> void:
	kayit.gorulen = {}
	sahne.oyunu_baslat(_kademe_skoru(3))
	sahne.uretici.saldiri_basladi.emit("ALDATMACA")
	_dogrula(kayit.gorulen.get("ALDATMACA", 0) == 3,
		"3. kademe skorunda görülen saldırı 3. kademe olarak kaydedilmeli, %s" % [kayit.gorulen])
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
	_dogrula(sahne.bitis_ekrani.tekrar_butonu.text == tr("BASTAN_BASLA"),
		"bölüm sonunda Tekrar butonu 'Baştan başla' olmalı")
	_dogrula(sahne.bitis_ekrani.menu_butonu.text == tr("BOLUMLER"), "bölüm sonunda Menü butonu 'Bölümler' olmalı")
	sahne.bitis_ekrani.tekrar_istendi.emit()
	_dogrula(sahne.durum == Durum.OYUN and sahne.bolum_adi == "FIRTINA" and sahne.bolum_seviye == 1,
		"Baştan başla ölünen seviyenin başından açmalı (1. seviyeden değil), seviye %d" % sahne.bolum_seviye)
	# Mavi okla devam: seviye kaldığı yerden sürer (akış korunur); bedel seviye numarası x 2^devam sayısı.
	sahne.bolumu_baslat("FIRTINA", 1)
	var akis_once = sahne.bolum_akisi
	var cizgi_once: bool = sahne.hud.seviye_cizgisi.visible
	sahne._bolum_bitir(false)
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	kayit.mavi_ok = 20
	sahne.bitis_ekrani.mavi_devam_istendi.emit()
	_dogrula(sahne.durum == Durum.DURAKLADI and sahne.bolum_seviye == 1 and sahne.bolum_akisi == akis_once,
		"mavi devam aynı akışla kalp tamirine geçmeli (baştan başlamamalı), seviye %d" % sahne.bolum_seviye)
	_dogrula(kayit.mavi_ok == 18, "2. seviye (indeks 1) ilk devamı 2 mavi ok harcamalı, stok %d" % kayit.mavi_ok)
	_dogrula(not sahne.hud.skor_kutusu.visible, "bölümde devam edince skor kutusu görünmemeli")
	_dogrula(sahne.hud.seviye_cizgisi.visible == cizgi_once, "bölümde devam edince seviye çizgisi değişmemeli")
	await create_timer(5.5).timeout  # Tamir + 3-2-1 bitsin: oyuna dönünce de skor kutusu görünmemeli.
	_dogrula(sahne.durum == Durum.OYUN and not sahne.hud.skor_kutusu.visible,
		"devam sonrası oyunda skor kutusu görünmemeli, durum %d" % sahne.durum)
	# İkinci ölümde bedel katlanır (4); Baştan başla devam sayacını sıfırlar.
	sahne.durum_degistir(Durum.OYUN)
	sahne._bolum_bitir(false)
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	sahne.bitis_ekrani.mavi_devam_istendi.emit()
	_dogrula(kayit.mavi_ok == 14, "ikinci devam 4 mavi ok harcamalı, stok %d" % kayit.mavi_ok)
	_dogrula(sahne.bolum_devam_maliyeti(6, 0) == 7 and sahne.bolum_devam_maliyeti(6, 1) == 14 and sahne.bolum_devam_maliyeti(6, 2) == 28,
		"7. seviye devam bedeli 7 -> 14 -> 28 olmalı")


# İnceleme odağı 2: mavi ok yetmezse devam isteği hiçbir şey harcamaz ve bölüm başlamaz.
func _bolum_mavi_yetmezse_devam_yok() -> void:
	sahne.bolumu_baslat("PINGPONG", 4)
	sahne._bolum_bitir(false)
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	kayit.mavi_ok = 1  # 5. seviyenin (indeks 4) ilk devam bedeli 5.
	sahne.bitis_ekrani.mavi_devam_istendi.emit()
	_dogrula(sahne.durum == Durum.BITTI, "mavi ok yetmezse bölüm başlamamalı, durum %d" % sahne.durum)
	_dogrula(kayit.mavi_ok == 1, "mavi ok yetmezse stok değişmemeli, %d" % kayit.mavi_ok)


func _bolumde_pause_menu_bolumlere_doner() -> void:
	sahne.bolumu_baslat("YAGMUR", 0)
	await create_timer(0.1).timeout
	sahne.duraklat()
	var sayac: float = sahne.bolum_akisi._sayac
	await create_timer(2.0).timeout
	_dogrula(sahne.bolum_seviye == 0 and sahne.bolum_akisi.seviye == 0, "duraklamada seviye değişmemeli")
	_dogrula(is_equal_approx(sahne.bolum_akisi._sayac, sayac), "duraklamada bölüm akışı ilerlememeli")
	sahne.pause_ekrani.menu_istendi.emit()
	_dogrula(sahne.durum == Durum.BOLUMLER and sahne.bolumler_ekrani.visible, "bölümde pause → Menü Bölümler ekranına dönmeli")
	_dogrula(sahne.bolumler_ekrani.sayfa_acik and sahne.bolumler_ekrani.sayfa_adi == "YAGMUR", "o saldırının sayfası açılmalı")


func _kademede_hak_verilir() -> void:
	# Bölüm Kıskaç'ı hakkını kart öncesi `hak_verildi` ile alır (§43).
	sahne.bolumu_baslat("KISKAC", 0)
	await create_timer(0.1).timeout
	sahne.uretici.hak_verildi.emit()
	_dogrula(sahne.cifte.hak_var, "Kıskaç bölümü hak_verildi ile ayna hakkı almalı")
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "Kıskaç bölümünde verilen hakla çifte kalkan açılmalı")
	sahne._seviye_basladi(1, false, true)
	_dogrula(sahne.cifte.acik and sahne.cifte.hak_var, "yeni seviye açık karşı kalkanı kapatmamalı, hakkı tazelemeli")
	_dogrula(sahne.bolum_seviye == 1, "seviye olayı bolum_seviye'yi güncellemeli")
	# §43: ayna yalnız Kıskaç'ta açılır; Kuşatma'nın verdiği hak aynayı açmaz.
	sahne.bolumu_baslat("KUSATMA", 0)
	await create_timer(0.1).timeout
	_dogrula(sahne.cifte.hak_var, "Kuşatma bölümünde kademe başında hak verilmeli")
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "Kıskaç dışındaki bölümde ayna açılmamalı (§43)")
	sahne.bolumu_baslat("GIRDAP", 0)
	await create_timer(0.1).timeout
	_dogrula(not sahne.cifte.hak_var, "Girdap bölümünde hak verilmemeli")
	for i in 60:
		sahne._blok_say()
	_dogrula(not sahne.cifte.hak_var, "bölümde bloklarla hak kazanılmamalı")


# Boss'a girerken kalkan düğmesine hak verilir (2026-12-19; eskiden halka takılı gelirdi).
func _boss_basinda_tam_kalkan() -> void:
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.2).timeout
	_dogrula(sahne.bolum_seviye == 7, "boss 8. seviye olarak başlamalı, %d" % sahne.bolum_seviye)
	_dogrula(sahne.yetenekler.kalkan_hakki and not sahne.cifte.halka_var, "boss başında düğmeye hak gelmeli, halka takılı gelmemeli")
	_dogrula(sahne.hud.kalkan_dugmesi.visible and not sahne.hud.ulti_dugmesi.visible, "boss'ta kalkan düğmesi görünür, ulti yok")
	_dogrula(not sahne.hud.kademe_gostergesi.visible, "Ustalıkta kademe göstergesi yok")
	_dogrula(sahne._kalkan_dugmesi() and sahne.cifte.halka_var, "boss'ta düğme kalkanı takmalı")
	for i in Yetenekler.USTALIK_YUK_ESIK * Yetenekler.AZAMI_YUK:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.patlamaya_hazir(), "boss'ta 24 blokta 4 yük (yuk=%d)" % sahne.yetenekler.yuk)
	_dogrula(sahne._kalkan_dugmesi() and sahne.kurtarici.aktif and not sahne.cifte.halka_var, "boss'ta 4 yükte düğme patlatmalı")
	_dogrula(sahne.hud.seviye_cizgisi.boss, "HUD çizgisinde boss parçası olmalı")
	sahne.ana_menuye_don()


# İnceleme odağı 3: "Test: tümü açık" açıkken bölüm kayda ilerleme yazmaz, boss ödülü vermez.
func _test_modunda_kayit_yazilmaz() -> void:
	var once: int = int(kayit.bolum_seviyesi("PINGPONG"))
	var mavi: int = int(kayit.mavi_ok)
	sahne.bolumler_ekrani.test_modu = true
	sahne.bolumu_baslat("PINGPONG", 2)
	await create_timer(0.2).timeout
	_dogrula(kayit.bolum_seviyesi("PINGPONG") == once,
		"test modunda seviye kayda yazılmamalı, %d" % kayit.bolum_seviyesi("PINGPONG"))
	sahne._zafer()
	await process_frame
	_dogrula(kayit.mavi_ok == mavi, "test modunda boss ödülü verilmemeli")
	sahne.ana_menuye_don()
	sahne.bolumler_ekrani.test_modu = false


# İnceleme odağı 1: zafer ağır çekimindeyken duraklatınca zaman ölçeği 1'e dönmeli.
func _zafer_aninda_pause_zaman_olcegi_duzelir() -> void:
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.2).timeout
	sahne.uretici.zafer.emit()
	_dogrula(is_equal_approx(Engine.time_scale, 0.3), "zafer anında ağır çekim başlamalı, %s" % Engine.time_scale)
	sahne.duraklat()
	_dogrula(is_equal_approx(Engine.time_scale, 1.0), "duraklatınca zaman ölçeği 1 olmalı, %s" % Engine.time_scale)
	sahne.ana_menuye_don()


# Zaferden ~2 sn sonra bitiş ekranı açılmalı ve zaman ölçeği 1'de kalmalı.
func _zafer_sonrasi_bitis_ekrani() -> void:
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.2).timeout
	sahne.uretici.zafer.emit()
	await create_timer(2.5, true, false, true).timeout
	_dogrula(sahne.bitis_ekrani.visible, "zaferden sonra bitiş ekranı açılmalı")
	_dogrula(is_equal_approx(Engine.time_scale, 1.0), "zafer sonrası zaman ölçeği 1 olmalı, %s" % Engine.time_scale)
	sahne.ana_menuye_don()


# Boss aşaması efektleri menüye dönünce sıfırlanmalı.
func _boss_asamasi_efekt_sifirlanir() -> void:
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.2).timeout
	sahne.uretici.boss_asamasi.emit(2)
	_dogrula(is_equal_approx(sahne.izgara.nabiz, 1.0), "2. aşamada ızgara nabzı 1 olmalı")
	sahne._menuye_don()
	_dogrula(is_equal_approx(sahne.izgara.nabiz, 0.0), "menüye dönünce ızgara nabzı 0 olmalı")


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


func _ayarlar_bolumleri_sirali() -> void:
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	var ayar: Node = sahne.ayarlar_ekrani
	var beklenen: Array[String] = ["AYAR_SES", "AYAR_DIL", "AYAR_GORUNTU", "AYAR_OYUN"]
	_dogrula(ayar.bolum_basliklari() == beklenen, "bölüm başlıkları sıralı olmalı, %s" % [ayar.bolum_basliklari()])
	# "Ses" hem başlık hem satır adı olabilir: başlık = yanında seçenek kutusu olmayan etiket.
	var baslik_yeri := {}
	var satir_yeri := {}
	var cocuklar: Array[Node] = ayar.izgara.get_children()
	for i in cocuklar.size():
		if cocuklar[i] is Label:
			var etiket: Label = cocuklar[i]
			if cocuklar[i + 1] is HBoxContainer:
				satir_yeri[etiket.text] = i
			else:
				baslik_yeri[etiket.text] = i
	var ses_bas: int = baslik_yeri.get(ayar.tr("AYAR_SES"), -1)
	var oyun_bas: int = baslik_yeri.get(ayar.tr("AYAR_OYUN"), -1)
	_dogrula(ses_bas >= 0 and oyun_bas > ses_bas, "SES ve OYUN başlıkları izgarada olmalı")
	_dogrula(satir_yeri.get(ayar.tr("SES_EFEKTLERI"), -1) > ses_bas, "Ses efektleri SES başlığından sonra olmalı")
	_dogrula(satir_yeri.get(ayar.tr("OGRETICILER"), -1) > oyun_bas, "Öğreticiler OYUN başlığından sonra olmalı")
	_dogrula(satir_yeri.get(ayar.tr("REKOR"), -1) > oyun_bas, "Rekor OYUN başlığından sonra olmalı")
	sahne.ayarlari_kapat()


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
	var ses = root.get_node("Ses")  # Autoload adları bu betikte derlenmez.
	sahne.ayarlari_ac()
	_dogrula(not ekran.has_method("tema_butonu"), "Ayarlar'da tema seçimi kalkmış olmalı")
	ekran.ses_butonu(false).pressed.emit()
	_dogrula(not ses.acik and not kayit.ses_acik, "ses kapatılınca kapanıp kaydedilmeli")
	_dogrula(not ekran.has_method("ses_stili_butonu"), "Ayarlar'da ses stili seçimi kalkmış olmalı")
	ekran.muzik_kaydirici.value = 35
	_dogrula(is_equal_approx(ses.muzik_duzeyi, 0.35) and is_equal_approx(kayit.muzik_duzeyi, 0.35), "müzik düzeyi uygulanıp kaydedilmeli")
	ekran.efekt_kaydirici.value = 40
	_dogrula(is_equal_approx(ses.efekt_duzeyi, 0.4) and is_equal_approx(kayit.efekt_duzeyi, 0.4), "efekt düzeyi uygulanıp kaydedilmeli")
	# Eski hale döndür (sonraki senaryolar ve gerçek oyun etkilenmesin).
	ekran.ses_butonu(true).pressed.emit()
	ekran.muzik_kaydirici.value = 100
	ekran.efekt_kaydirici.value = 100
	_dogrula(ses.acik and is_equal_approx(ses.muzik_duzeyi, 1.0) and is_equal_approx(ses.efekt_duzeyi, 1.0), "ayarlar geri alınabilmeli")
	_dogrula(ses.pad_caliyor(), "ses ve müzik geri açılınca menüde pad dönmeli")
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


# Parlama ayarı (PLAN.md §17.4): Ayarlar'da Kapalı → ışıma 0 ve Kayit.parlama false; Açık → ışıma var.
func _parlama_ayardan_kapanir() -> void:
	var ekran = sahne.ayarlar_ekrani
	var tema = root.get_node("Tema")
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	ekran.parlama_butonu(false).pressed.emit()
	_dogrula(tema.efekt("isima") == 0.0 and kayit.parlama == false, "parlama kapatılınca neon ışıması 0 ve kayıtlı olmalı")
	ekran.parlama_butonu(true).pressed.emit()
	_dogrula(tema.efekt("isima") > 0.0 and kayit.parlama == true, "parlama açılınca ışıma > 0 ve kayıtlı olmalı")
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
	_dogrula(sahne.cifte.halka_sayac == 0 and not sahne.cifte.hak_var, "demo çifte kalkan sayacına sayılmamalı")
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


# Dikey menü (Proje 2): sütun yok; Oyna arenanın altında, altında Bölümler + Mağaza yan yana,
# Ayarlar sağ üstte ikon tuşu, logo yok.
func _dikeyde_eski_duzen() -> void:
	sahne.ana_menuye_don()
	_dogrula(not sahne.ana_menu.has_node("Sutun/Icerik/Logo"), "ana menüde logo olmamalı")
	var dikey := Vector2(800, 1280)
	sahne.ana_menu.yerlesimi_uygula(dikey)
	await process_frame  # Konteyner dizilimi bir kare sonra oturur.
	_dogrula(not sahne.ana_menu.sutun.visible, "dikeyde menü sütunu görünmemeli")
	var kose_kutu: Rect2 = sahne.ana_menu.kose.get_global_rect()
	_dogrula(absf(kose_kutu.get_center().x - dikey.x * 0.5) <= 2.5 and kose_kutu.position.y > dikey.y * 0.5 and kose_kutu.end.y <= dikey.y,
		"dikeyde menü butonları orta altta olmalı, %s" % kose_kutu)
	for buton: Button in [sahne.ana_menu.oyna_butonu, sahne.ana_menu.bolumler_butonu, sahne.ana_menu.magaza_butonu]:
		var kutu := buton.get_global_rect()
		_dogrula(buton.is_visible_in_tree(), "dikeyde %s görünmeli" % buton.name)
		_dogrula(kutu.position.y > dikey.y * 0.5 and kutu.end.y <= dikey.y and kutu.position.x >= 0.0 and kutu.end.x <= dikey.x,
			"dikeyde %s alt alanda ve ekran içinde olmalı, %s" % [buton.name, kutu])
	_dogrula(not sahne.ana_menu.ipucu.visible, "dikeyde kaydırma ipucu gizli olmalı")
	sahne.ana_menu.yerlesimi_uygula(sahne.get_viewport_rect().size)
	_dogrula(sahne.ana_menu.sutun.visible and sahne.ana_menu.oyna_butonu.is_visible_in_tree(), "yataya dönünce sütun geri gelmeli")


# Her ekran boyutunda dört menü tuşu ekran içinde, birbirine değmeden; Ayarlar sağ üst çeyrekte.
func _menu_tuslari_ekranda() -> void:
	sahne.ana_menuye_don()
	for ekran: Vector2 in [Vector2(1280, 800), Vector2(800, 1280), Vector2(720, 1600), Vector2(780, 1688)]:
		sahne.ana_menu.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var menu = sahne.ana_menu
		var tuslar: Array[Button] = [menu.oyna_butonu, menu.bolumler_butonu, menu.magaza_butonu, menu.ayarlar_butonu]
		var alan := Rect2(Vector2.ZERO, ekran)
		for i in tuslar.size():
			var kutu := tuslar[i].get_global_rect()
			_dogrula(tuslar[i].is_visible_in_tree(), "%s: %s görünmeli" % [ekran, tuslar[i].name])
			_dogrula(alan.encloses(kutu), "%s: %s ekran içinde olmalı, %s" % [ekran, tuslar[i].name, kutu])
			for j in range(i + 1, tuslar.size()):
				_dogrula(not kutu.intersects(tuslar[j].get_global_rect()),
					"%s: %s ile %s çakışmamalı" % [ekran, tuslar[i].name, tuslar[j].name])
		var ayar: Vector2 = menu.ayarlar_butonu.get_global_rect().get_center()
		_dogrula(ayar.x > ekran.x * 0.5 and ayar.y < ekran.y * 0.5, "%s: Ayarlar sağ üst çeyrekte olmalı, %s" % [ekran, ayar])
	sahne.ana_menu.yerlesimi_uygula(sahne.get_viewport_rect().size)


# Uzun telefonda (PLAN.md §35) Oyna butonu ekran yüksekliğinin ~%7'sinden büyük olmalı; bitiş ekranı
# düğmeleri de ekranın içinde, alt pay bırakarak ve çakışmadan durmalı.
func _uzun_ekranda_menu_ve_bitis() -> void:
	for ekran: Vector2 in [Vector2(780, 1688), Vector2(720, 1600)]:
		var alan := Rect2(Vector2.ZERO, ekran)
		sahne.ana_menu.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var oyna: Button = sahne.ana_menu.oyna_butonu
		var boy: float = maxf(oyna.size.y, oyna.custom_minimum_size.y)
		_dogrula(boy >= ekran.y * 0.07, "%s: Oyna butonu yüksekliği ~%%7 olmalı: %f" % [ekran, boy])
		sahne.bitis_ekrani.goster(12, 30, false)
		await process_frame
		sahne.bitis_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var bitis = sahne.bitis_ekrani
		var tuslar: Array[Button] = [bitis.tekrar_butonu, bitis.menu_butonu]
		for i in tuslar.size():
			var kutu := tuslar[i].get_global_rect()
			_dogrula(alan.encloses(kutu), "%s: bitiş '%s' ekran içinde olmalı, %s" % [ekran, tuslar[i].name, kutu])
			_dogrula(kutu.end.y <= ekran.y - ekran.y * 0.03,
				"%s: bitiş '%s' alt pay bırakmalı, %s" % [ekran, tuslar[i].name, kutu])
			for j in range(i + 1, tuslar.size()):
				_dogrula(not kutu.intersects(tuslar[j].get_global_rect()), "%s: bitiş butonları çakışmamalı" % ekran)
		sahne.bitis_ekrani.gizle()
		await process_frame
	sahne.ana_menu.yerlesimi_uygula(sahne.get_viewport_rect().size)


# Görev 6 (PLAN.md §35): Ayarlar, Duraklat, Oyun Bitti ve Bölümler yeni kapsül stiline sığmalı.
# Dört ekran boyutunda hiçbir tuş ekranın ya da pencerenin dışına taşmamalı; aynı satırdaki iki
# tuş üst üste binmemeli.
func _diger_ekranlar_tasmaz() -> void:
	sahne.ana_menuye_don()
	await process_frame
	for ekran: Vector2 in [Vector2(1280, 800), Vector2(800, 1280), Vector2(720, 1600), Vector2(540, 1200)]:
		var alan := Rect2(Vector2.ZERO, ekran)

		# Ayarlar: ekranın ortasında pencere (arka plan kararır, arkadaki menü kıpırdamaz).
		sahne.ayarlari_ac()
		await _kayma_bekle()
		sahne.ayarlar_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var ayar_pencere: Rect2 = sahne.ayarlar_ekrani.sutun.get_global_rect()
		_dogrula(alan.encloses(ayar_pencere), "%s: Ayarlar penceresi ekran içinde olmalı, %s" % [ekran, ayar_pencere])
		_tuslari_denetle("Ayarlar", sahne.ayarlar_ekrani, alan, ayar_pencere, ekran)
		sahne.ayarlari_kapat()
		await process_frame

		# Duraklat: yatayda sağ sütun, dikeyde ortada pencere.
		sahne.oyunu_baslat()
		await process_frame
		sahne.duraklat()
		await _kayma_bekle()
		sahne.pause_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var duraklat_pencere: Rect2 = sahne.pause_ekrani.sutun.get_global_rect()
		_dogrula(alan.encloses(duraklat_pencere), "%s: duraklat penceresi ekran içinde olmalı, %s" % [ekran, duraklat_pencere])
		_tuslari_denetle("Duraklat", sahne.pause_ekrani, alan, duraklat_pencere, ekran,
			[sahne.pause_ekrani.gorev_paneli.get_global_rect()])
		sahne.ana_menuye_don()
		await process_frame

		# Oyun Bitti: normal bitiş ve bölüm sonu (uzun ad + kilit notu) halleri.
		sahne.bitis_ekrani.goster(12, 30, false)
		await process_frame
		sahne.bitis_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		_tuslari_denetle("Oyun Bitti", sahne.bitis_ekrani, alan, alan, ekran)
		sahne.bitis_ekrani.gizle()
		await process_frame
		sahne.bitis_ekrani.bolum_goster(tr("SALDIRI_" + Saldirilar.SIRA[0]), 2, 8, false, 1, 0)
		await process_frame
		sahne.bitis_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		_tuslari_denetle("Bölüm Sonu", sahne.bitis_ekrani, alan, alan, ekran)
		sahne.bitis_ekrani.gizle()
		await process_frame

		# Bölümler: dizi (kart dizisi + köşe tuşları) ve sayfa (4 hız kademesi).
		sahne.bolumler_ekranini_ac()
		sahne.bolumler_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		_tuslari_denetle("Bölümler", sahne.bolumler_ekrani, alan, alan, ekran)
		sahne.bolumler_ekranini_ac(Saldirilar.SIRA[0])
		sahne.bolumler_ekrani.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		_tuslari_denetle("Bölüm sayfası", sahne.bolumler_ekrani, alan, alan, ekran)
		sahne.ana_menuye_don()
		await process_frame


func _kayma_bekle() -> void:
	# Sütun/pencere açılırken kısa bir kayma animasyonu oynar; yerleşim ondan sonra okunmalı.
	await create_timer(KAYMA_BEKLEME).timeout
	await process_frame


# Tuşların görünen kutusu: kaydırılan kaptaki (ScrollContainer) kısım kırpılır, çünkü orada
# görünmeyen kısım çizilmez. Tamamen dışarı kaymış tuş atlanır.
# ek_pencereler: pencerenin dışında duran ama kendi panellerinde olan tuşlar (duraklatmada görev paneli).
func _tuslari_denetle(ad: String, kok: Node, alan: Rect2, pencere: Rect2, ekran: Vector2,
		ek_pencereler: Array = []) -> void:
	var tuslar := _gorunur_tuslar(kok)
	for dugme: Button in tuslar:
		var kutu := _kirpilmis_kutu(dugme)
		if kutu.size.x <= 0.0 or kutu.size.y <= 0.0:
			continue
		_dogrula(alan.encloses(kutu), "%s %s: '%s' ekran içinde olmalı, %s" % [ad, ekran, dugme.text, kutu])
		var pencere_icinde: bool = pencere.encloses(kutu)
		for ek: Rect2 in ek_pencereler:
			pencere_icinde = pencere_icinde or ek.encloses(kutu)
		_dogrula(pencere_icinde, "%s %s: '%s' pencerenin içinde olmalı, %s" % [ad, ekran, dugme.text, kutu])
	for i in tuslar.size():
		for j in range(i + 1, tuslar.size()):
			var a := _kirpilmis_kutu(tuslar[i])
			var b := _kirpilmis_kutu(tuslar[j])
			if a.size.x <= 0.0 or a.size.y <= 0.0 or b.size.x <= 0.0 or b.size.y <= 0.0:
				continue
			_dogrula(not a.intersects(b), "%s %s: '%s' ile '%s' çakışmamalı" % [ad, ekran, tuslar[i].text, tuslar[j].text])


func _gorunur_tuslar(kok: Node) -> Array:
	var sonuc: Array = []
	for cocuk in kok.get_children():
		if cocuk is Button and cocuk.is_visible_in_tree():
			sonuc.append(cocuk)
		if cocuk.get_child_count() > 0:
			sonuc.append_array(_gorunur_tuslar(cocuk))
	return sonuc


func _kirpilmis_kutu(dugum: Control) -> Rect2:
	var kutu := dugum.get_global_rect()
	var ust := dugum.get_parent()
	while ust != null:
		if ust is ScrollContainer:
			kutu = kutu.intersection(ust.get_global_rect())
		ust = ust.get_parent()
	return kutu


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


# Dikeyde duraklat menüsü ortada pencere olur; görev paneli hemen altında, ikisi birlikte ortalanır
# ve ekrana sığar (PLAN.md §41).
func _dikeyde_pause_ortada_pencere() -> void:
	var dikey := Vector2(800, 1280)
	sahne.pause_ekrani.gorevleri_guncelle()
	sahne.pause_ekrani.yerlesimi_uygula(dikey)
	var kutu: Rect2 = sahne.pause_ekrani.sutun.get_rect()
	var panel: Rect2 = sahne.pause_ekrani.gorev_paneli.get_rect()
	var birlesik: Rect2 = kutu.merge(panel)
	_dogrula(absf(kutu.get_center().x - dikey.x * 0.5) < 1.0, "dikeyde pause yatayda ortada olmalı, %s" % kutu)
	_dogrula(absf(birlesik.get_center().y - dikey.y * 0.5) < 1.0,
		"dikeyde pause + görev paneli birlikte ortalanmalı, %s" % birlesik)
	_dogrula(panel.position.y >= kutu.end.y and birlesik.end.y <= dikey.y,
		"görev paneli pencerenin altında ve ekran içinde olmalı, %s / %s" % [kutu, panel])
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
	kayit.ogretilen.assign(Saldirilar.SIRA + ["AYNA", "TEMEL", "MAVI_OK", "KALKAN_DUGME", "YUK", "ULTI"])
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


# "Geç" tuşu etkinse basar (öğretici kartlarını ilerletir).
func _gec_bas() -> void:
	var buton: Button = sahne.hud.get("gec_butonu")
	if buton != null and buton.visible and not buton.disabled:
		buton.pressed.emit()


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
	# Hızlı tekrar (PLAN.md §47): bitiş ekranı sarsıntı biter bitmez açılır, kalp arkada kırılmayı sürdürür.
	_dogrula(sahne.bitis_ekrani.visible, "sarsıntıdan sonra bitiş ekranı açılmalı (hızlı tekrar)")
	_dogrula(not ses.kaybetme_caliyor(), "kalp kırılırken bitiş müziği henüz başlamamalı")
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
	# Tekrar her zaman baştan (2026-12-13: kademe dönüşü kaldırıldı); duraklat Tekrar'ı da baştandır.
	sahne.oyunu_baslat(_kademe_skoru(4))
	sahne.skor = 40
	sahne.oyunu_bitir()
	await create_timer(sahne.BITIS_ACILIS + 0.1).timeout
	_dogrula(sahne.bitis_ekrani.tekrar_butonu.text == tr("YENIDEN"),
		"Tekrar yazısı düz olmalı: '%s'" % sahne.bitis_ekrani.tekrar_butonu.text)
	sahne.bitis_ekrani.tekrar_istendi.emit()
	await process_frame
	# Zorluk skora bağlı (2026-12-18 §6.1): baştan = başlangıç skoru 0 ve 1. kademe.
	_dogrula(sahne.durum == Durum.OYUN and sahne.skor == 0 and sahne.gecen_sure < 1.0
		and sahne._bas_skor == 0 and sahne._zorluk_kademesi() == 1,
		"Tekrar baştan başlamalı, %.2f sn, bas_skor %d" % [sahne.gecen_sure, sahne._bas_skor])
	_dogrula(not sahne.kaybetme.gorunur() and not ses.kaybetme_caliyor(), "kalp kırılırken Tekrar temiz başlamalı")
	sahne.oyunu_baslat(_kademe_skoru(4))
	sahne.duraklat()
	sahne.pause_ekrani.tekrar_istendi.emit()
	await process_frame
	_dogrula(sahne.gecen_sure < 1.0 and sahne._bas_skor == 0 and sahne._zorluk_kademesi() == 1,
		"duraklat Tekrar'ı baştan başlatmalı, %.2f sn, bas_skor %d" % [sahne.gecen_sure, sahne._bas_skor])
	sahne.ana_menuye_don()


# Bölüm tamamlanınca: kalp sağlam kalır, Ant çalmaz, kısık pad döner.
func _bolum_tamamlaninca_kalp_saglam() -> void:
	var ses = root.get_node("Ses")
	sahne.bolumu_baslat("GIRDAP", 0)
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


# Çift dokunuş (kaydırmasız iki hızlı dokunuş) Kıskaç'ta ayna kalkanını açar; tek dokunuş açmaz.
func _cift_dokunus_ayna_kalkanini_acar() -> void:
	sahne.oyunu_baslat()
	_dogrula(sahne.durum == Durum.OYUN, "oyun başlamalı")
	sahne.cifte.hak_var = true
	sahne.uretici.akis.aktif_ad = "KISKAC"  # Ayna yalnız Kıskaç'ta açılır (§43).
	var nokta: Vector2 = sahne.arena.merkez + Vector2(sahne.arena.kisa_kenar * 0.3, 0)
	_dokunus(nokta, true)
	_dokunus(nokta, false)
	_dogrula(not sahne.cifte.acik, "tek dokunuş ayna kalkanını açmamalı")
	_dokunus(nokta, true)
	_dokunus(nokta, false)
	_dogrula(sahne.cifte.acik, "çift dokunuş ayna kalkanını açmalı")
	sahne.ana_menuye_don()


# Ayna yalnızca Kıskaç saldırısında açılabilir: Kıskaç dışında hak olsa bile açılmaz (§43).
func _kiskac_disinda_ayna_acilmaz() -> void:
	sahne.oyunu_baslat()
	sahne.uretici.akis.aktif_ad = "YAGMUR"
	sahne.cifte.hak_var = true
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "Kıskaç dışında ayna kalkanı açılmamalı")
	_dogrula(sahne.cifte.hak_var, "Kıskaç dışında ayna hakkı harcanmamalı")
	sahne.uretici.akis.aktif_ad = "KISKAC"
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "Kıskaç aktifken ayna kalkanı açılmalı")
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
	# "Kaç farklı saldırıyla karşılaştın" görevi (PLAN.md §44) saldırı başında yazılır ve biten görev
	# "hak" sesi çalar; bu senaryo yalnız kart sesini ölçtüğü için sayaç önceden doldurulur.
	kayit.gorev_sayaclari["saldiri_cesit"] = 99
	sesler.clear()
	sahne.uretici.saldiri_basladi.emit("KUSATMA")
	_dogrula(sesler == ["kart_f"], "yeni saldırıda çekirdek kesilmeden kart sesi F ile çalmalı, %s geldi" % [sesler])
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
	_dogrula(sesler == [root.get_node("Ses").cekirdek + "_arka_1", "nota_64"], "Tekrar'da çekirdek müziği ve melodi baştan başlamalı, %s geldi" % [sesler])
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
	ses.cekirdek_sec("reaktor")
	_dogrula(ses.stil == "neon" and ses.pad_dosyasi().begins_with("res://sesler/cekirdek/reaktor/"),
		"çekirdek değişince arka plan hemen yeni çekirdeğe geçmeli, %s / %s" % [sesler, ses.pad_dosyasi()])
	ses.cekirdek_sec(kayit.skin)
	sahne.ana_menuye_don()


# Kullanıcı (2026-12-07): ayna kalkanı açılınca halka (yedek can) kalır ve bir oku yine yutar.
func _ayna_acilinca_halka_kalir() -> void:
	sahne.oyunu_baslat()
	sahne.cifte.halka_var = true
	sahne._halkayi_goster()
	sahne.cifte.hak_var = true
	sahne.uretici.akis.aktif_ad = "KISKAC"  # Ayna yalnız Kıskaç'ta açılır (§43).
	_dogrula(sahne.hud.get_node_or_null("CifteKalkanButonu") == null, "ayna butonu kalkmış olmalı (PLAN.md §19)")
	_dogrula(sahne.hud.get_node_or_null("YetenekGostergesi") == null, "sol alttaki yetenek ikonları kalkmış olmalı (§43)")
	_dogrula(sahne.arena_cizim.halka_var, "halka çizimde görünmeli")
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "ayna açılmalı")
	_dogrula(sahne.cifte.halka_var, "ayna açılınca halka kalmalı")
	_dogrula(sahne.arena_cizim.halka_var, "ayna açılınca halka çizimde kalmalı")
	var oran: float = sahne.kalkan.karsi_oran
	await create_timer(0.5).timeout
	_dogrula(sahne.kalkan.karsi_oran < oran, "açık aynanın yayları kalan süreyle kısalmalı")
	sahne.ana_menuye_don()


# --- Yetenekler: kalkan düğmesi (spec 2026-12-18 §6.3, §6.7) ---

var _gorev_yedek: Dictionary = {}
var _toplanan_yedek: Array[String] = []


# Ana oyunu verilen kademenin skorundan, ok üretimi durmuş hâlde başlatır; yetenekler yoksa false.
# Görev sayaçları yedeklenip sıfırlanır (sayımlar mutlak denetlenir), _kalkan_akisi_bitir geri yükler.
func _kalkan_akisi_kur(kademe: int) -> bool:
	_gorev_yedek = kayit.gorev_sayaclari.duplicate(true)
	_toplanan_yedek.assign(kayit.toplanan_gorevler)
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat(_kademe_skoru(kademe))
	sahne.uretici.durdur()
	if sahne.get("yetenekler") == null:
		_dogrula(false, "oyun.yetenekler yok (Görev 4)")
		_kalkan_akisi_bitir()
		return false
	return true


# Testin izini bırakmadan menüye döner. Bloklar rekora / ödül çubuğuna sayılmaz; görev sayaçları
# geri yüklenir. Sıfırlanmış sayaçlar sonraki testlerde (ör. ölüm, seviye) görevi yeniden bitirip
# "hak" sesi çalardı ve ses testlerini bozardı.
func _kalkan_akisi_bitir() -> void:
	sahne.skor = 0
	sahne.ana_menuye_don()
	kayit.gorev_sayaclari = _gorev_yedek
	kayit.toplanan_gorevler.assign(_toplanan_yedek)
	sahne.hud.gorev_bildirimlerini_temizle()


# Kalkanın göremediği yönden çekirdeğe bir ok değdirir (Carpisma.Sonuc.VURUS).
func _cekirdege_ok_vur() -> void:
	sahne.kalkan.cevir(Yon.YUKARI)
	var ok: Node2D = load("res://scriptler/ok.gd").new()
	ok.yon = Yon.SAG
	ok.oran = Arena.KALP_VARIS_ORANI * 0.8
	ok.varis_suresi = 1.6
	sahne.oklar.add_child(ok)
	sahne._process(0.016)


# Kademe 2: 25 blokta düğmeye hak gelir (halka kendiliğinden takılmaz); düğme takar ve görevi
# sayar; ok değince halka kırılır, yetenek sayacı ve yükler sıfırlanır.
func test_kalkan_akisi_hak_tak_kir() -> void:
	if not _kalkan_akisi_kur(2):
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki, "kademe 2'de 25 blokta kalkan hakkı gelmeli")
	_dogrula(not sahne.cifte.halka_var, "hak gelince halka kendiliğinden takılmamalı")
	_dogrula(kayit.sayac("halka_kazan") == 0, "hak gelmesi görevi saymamalı, %d" % kayit.sayac("halka_kazan"))
	_dogrula(sahne._kalkan_dugmesi(), "hak varken düğme kalkanı takmalı")
	_dogrula(sahne.cifte.halka_var and not sahne.cifte.guclu, "düğmeden sonra güçsüz halka takılı olmalı")
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE + 0.02)
	_dogrula(sahne.arena_cizim.halka_var, "takılan halka iz bitince çizimde görünmeli")
	_dogrula(not sahne.yetenekler.kalkan_hakki, "takınca düğmedeki hak harcanmalı")
	_dogrula(kayit.sayac("halka_kazan") == 1, "kalkan takmak halka_kazan'ı 1 artırmalı, %d" % kayit.sayac("halka_kazan"))
	_dogrula(not sahne._kalkan_dugmesi(), "hak yokken düğme bir şey yapmamalı")
	_dogrula(kayit.sayac("halka_kazan") == 1, "boş basış görevi saymamalı, %d" % kayit.sayac("halka_kazan"))
	for i in 5:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.sayac == 5, "takılıyken sayaç sürmeli, %d" % sahne.yetenekler.sayac)
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.OYUN, "halka oku yutmalı, oyun sürmeli")
	_dogrula(not sahne.cifte.halka_var, "ok değince halka kırılmalı")
	_dogrula(sahne.yetenekler.yuk == 0 and sahne.yetenekler.sayac == 0,
		"halka kırılınca yükler ve sayaç sıfırlanmalı (yuk=%d, sayac=%d)" % [sahne.yetenekler.yuk, sahne.yetenekler.sayac])
	_kalkan_akisi_bitir()


# Işık izini oyun karesiyle ilerletir (uretici durmuş; ok yok).
func _kalkan_izini_ilerlet(sure: float) -> void:
	var adim := 0.04
	var gecen := 0.0
	while gecen < sure:
		sahne._process(minf(adim, sure - gecen))
		gecen += adim


# Spec §7.1: başarılı basışta düğmeden çekirdeğe 0.2 sn ışık izi; mantık hemen, halka çizimi iz bitince.
func kalkan_izi_bitince_halka_gorunur() -> void:
	if not _kalkan_akisi_kur(2):
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._kalkan_dugmesi(), "hak varken düğme kalkanı takmalı")
	_dogrula(sahne.cifte.halka_var and kayit.sayac("halka_kazan") == 1, "mantık (halka, görev) basışta hemen işlemeli")
	_dogrula(sahne.hud.kalkan_izi_aktif(), "basıştan hemen sonra ışık izi sürmeli")
	_dogrula(not sahne.arena_cizim.halka_var, "iz sürerken halka henüz çizilmemeli")
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE * 0.5)
	_dogrula(sahne.hud.kalkan_izi_aktif() and not sahne.arena_cizim.halka_var, "izin yarısında halka hâlâ çizilmemeli")
	_dogrula(absf(sahne.hud._iz_oran - 0.5) < 0.15, "iz yarıda ~0.5 olmalı, %.2f" % sahne.hud._iz_oran)
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE * 0.5 + 0.02)
	_dogrula(not sahne.hud.kalkan_izi_aktif(), "0.2 sn sonra iz bitmeli")
	_dogrula(sahne.arena_cizim.halka_var, "iz bitince halka çizimde görünmeli")
	_kalkan_akisi_bitir()


func kalkan_izi_duraklatmada_donar() -> void:
	if not _kalkan_akisi_kur(2):
		return
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	_kalkan_izini_ilerlet(0.08)
	var oran: float = sahne.hud._iz_oran
	sahne.duraklat()
	_kalkan_izini_ilerlet(1.0)
	_dogrula(sahne.hud.kalkan_izi_aktif() and is_equal_approx(sahne.hud._iz_oran, oran),
		"duraklatmada iz donmalı, %.2f / %.2f" % [sahne.hud._iz_oran, oran])
	_dogrula(not sahne.arena_cizim.halka_var, "duraklatmada halka çizimi beklemeli")
	sahne.durum_degistir(Durum.OYUN)  # Geri sayımsız devam.
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE)
	_dogrula(sahne.arena_cizim.halka_var, "devam edince iz biter, halka görünür")
	_kalkan_akisi_bitir()


# İz sürerken ok halkayı kırarsa ya da koşu biterse iz halka göstermez.
func iz_surerken_halka_kirilirsa_cizilmez() -> void:
	if not _kalkan_akisi_kur(2):
		return
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.OYUN and not sahne.cifte.halka_var, "iz sürerken halka oku yutmalı (mantık hemen)")
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE + 0.05)
	_dogrula(not sahne.hud.kalkan_izi_aktif(), "halka kırılınca iz bitmeli")
	_dogrula(not sahne.arena_cizim.halka_var, "kırılan halka iz bitince çizilmemeli")
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	_dogrula(sahne.hud.kalkan_izi_aktif(), "yeni basışta iz başlamalı")
	sahne.ana_menuye_don()
	_dogrula(not sahne.hud.kalkan_izi_aktif() and sahne._halka_iz_kalan < 0.0, "koşu bitince iz kesilmeli")
	_kalkan_akisi_bitir()


# Ana oyunda "50 blokta halka" kuralı kalktı: kademe 4'te 100 blok bile halkayı takmaz, hak
# düğmede bekler; Q tuşu (geçici, Görev 5 düğmeyi ekler) kalkanı takar.
func test_ana_oyunda_otomatik_halka_yok() -> void:
	if not _kalkan_akisi_kur(4):
		return
	for i in 100:
		sahne._blok_say()
	_dogrula(not sahne.cifte.halka_var, "ana oyunda bloklarla halka kendiliğinden gelmemeli")
	_dogrula(not sahne.arena_cizim.halka_var, "halka çizimi de görünmemeli")
	_dogrula(sahne.yetenekler.kalkan_hakki, "hak düğmede beklemeli")
	var tus := InputEventKey.new()
	tus.keycode = KEY_Q
	tus.pressed = true
	sahne._unhandled_input(tus)
	_dogrula(sahne.cifte.halka_var, "Q tuşu kalkanı takmalı")
	_kalkan_akisi_bitir()


# Kademe 3: takılı kalkan 25 blokta bir yük alır; 4 yükte Kurtarıcı olur. Kurtarıcı patlayınca
# da yükler gider.
func test_yukler_kurtarici() -> void:
	if not _kalkan_akisi_kur(3):
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._kalkan_dugmesi(), "kademe 3'te hak gelip kalkan takılmalı")
	for i in 75:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.yuk == 3 and not sahne._kalkan_dugmesi(),
		"3 yükte düğme patlatmamalı (yuk=%d)" % sahne.yetenekler.yuk)
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._zorluk_kademesi() == 3, "test kademe 3'te kalmalı, %d" % sahne._zorluk_kademesi())
	_dogrula(sahne.cifte.guclu_mu() and sahne.yetenekler.patlamaya_hazir(), "tak + 100 blokta 4 yük, Kurtarıcı hazır")
	sahne._process(0.016)
	_dogrula(sahne.hud.kalkan_dugmesi.durum == sahne.hud.kalkan_dugmesi.Durum.HAZIR and sahne.hud.kalkan_dugmesi.yuk == 4,
		"4 yükte kalkan düğmesi HAZIR")
	var seri_once: int = sahne.seri.sayi
	var kalkan_gorevi: int = kayit.sayac("tam_kalkan")
	_dogrula(sahne._kalkan_dugmesi(), "4 yükte düğme Kurtarıcı'yı patlatmalı")
	_dogrula(sahne.kurtarici.aktif and not sahne.cifte.halka_var, "patlama başlamalı, halka gitmeli")
	_dogrula(sahne.yetenekler.yuk == 0 and sahne.yetenekler.sayac == 0, "patlayınca yük ve sayaç 0")
	if seri_once >= 0:
		_dogrula(sahne.seri.sayi == seri_once, "elle patlama seriyi sıfırlamamalı")
	_dogrula(kayit.sayac("tam_kalkan") == kalkan_gorevi, "elle patlama tam_kalkan görevini saymamalı")
	_kalkan_akisi_bitir()


# 4 yük doluyken basmadan ok değerse kalkan normal kırılır, yükler gider, patlama olmaz (seçenek A).
func dolu_yukte_ok_degerse_kirilir() -> void:
	if not _kalkan_akisi_kur(3):
		return
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	for i in 100:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.patlamaya_hazir(), "100 blokta 4 yük")
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.OYUN and not sahne.cifte.halka_var, "kalkan oku yutup kırılmalı")
	_dogrula(not sahne.kurtarici.aktif, "basılmadan patlama olmamalı")
	_dogrula(sahne.yetenekler.yuk == 0, "kırılınca yükler gitmeli")
	_kalkan_akisi_bitir()


# Her yük sırayla üst, sağ, alt, sol çeyreği hemen parlatır (uçan parça yok, 2026-12-19).
func yukler_arenada_yonlerden_gelir() -> void:
	if not _kalkan_akisi_kur(3):
		return
	var a: Node2D = sahne.arena_cizim
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE + 0.05)
	_dogrula(a.halka_var and a.yuk_sayisi == 0, "takılan halka yüksüz görünmeli (yuk_sayisi=%d)" % a.yuk_sayisi)
	var beklenen := [Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL]
	for n in 4:
		for i in 25:
			sahne._blok_say()
		_dogrula(a.yuk_sayisi == n + 1 and a.son_yuk_yonu == beklenen[n],
			"%d. yük %d çeyreğinde (yuk_sayisi=%d, yön=%d)" % [n + 1, beklenen[n], a.yuk_sayisi, a.son_yuk_yonu])
	sahne._process(0.016)
	_dogrula(a.halka_guclu and a._dalga_t >= 0.0, "4. yükte güçlenme parıltısı ve dalgası hemen başlamalı")
	_cekirdege_ok_vur()
	_dogrula(not a.halka_var and a.yuk_sayisi == 0, "kalkan kırılınca parlak çeyrekler sönmeli (%d)" % a.yuk_sayisi)
	_kalkan_akisi_bitir()


# Işık izi sürerken gelen yük halka belirince parlak çeyrek olarak görünür.
func iz_surerken_gelen_yuk_halkayla_gorunur() -> void:
	if not _kalkan_akisi_kur(3):
		return
	var a: Node2D = sahne.arena_cizim
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	for i in 25:
		sahne._blok_say()
	_dogrula(not a.halka_var and a.yuk_sayisi == 1, "iz sürerken yük sayısı tutulmalı")
	_kalkan_izini_ilerlet(Yetenekler.KALKAN_IZ_SURE + 0.05)
	_dogrula(a.halka_var and a.yuk_sayisi == 1, "halka belirince yük çeyreği görünmeli (yuk_sayisi=%d)" % a.yuk_sayisi)
	_cekirdege_ok_vur()
	_dogrula(a.yuk_sayisi == 0, "halka kırılınca parlak çeyrekler sönmeli (%d)" % a.yuk_sayisi)
	_kalkan_akisi_bitir()


# Ustalıkta kalkan düğmesi 5. seviyeden (0 tabanlı 4) itibaren; blokla halka kendiliğinden takılmaz.
func ustalikta_kalkan_dugmesi() -> void:
	sahne.bolumu_baslat("PINGPONG", 3)
	sahne._process(0.016)
	_dogrula(not sahne.hud.kalkan_dugmesi.visible, "Ustalık 4. seviyede kalkan düğmesi görünmemeli")
	for i in 60:
		sahne._blok_say()
	_dogrula(not sahne.yetenekler.kalkan_hakki and not sahne.cifte.halka_var, "4. seviyede blok kalkan vermemeli")
	sahne.ana_menuye_don()
	sahne.bolumu_baslat("PINGPONG", 4)
	sahne._process(0.016)
	_dogrula(sahne.hud.kalkan_dugmesi.visible and not sahne.hud.ulti_dugmesi.visible, "5. seviyede kalkan düğmesi var, ulti yok")
	for i in 50:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki and not sahne.cifte.halka_var, "5. seviyede 50 blokta düğmeye hak, halka takılı değil")
	_dogrula(sahne._kalkan_dugmesi() and sahne.cifte.halka_var, "düğme Ustalıkta kalkanı takmalı")
	for i in 100:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.yuk == 0, "boss öncesi yük yok")
	_dogrula(not sahne._ulti_dugmesi(), "Ustalıkta ulti çalışmamalı")
	sahne.ana_menuye_don()


# Hızlı başlangıç (2026-12-19): seçici rekor 250'ye dek gizli, basınca açık türler arasında döner; seçilen
# tür ana oyunda kademe 1–2'yi kısaltır, skor gerçek kalır.
func hizli_baslangic_secici() -> void:
	var eski_rekor: int = kayit.rekor
	var eski_tur: int = kayit.baslangic_turu
	var d: Button = sahne.ana_menu.baslangic_butonu
	kayit.baslangic_turu = 0
	sahne.ana_menu.goster(100)
	_dogrula(not d.visible, "rekor 100'de seçici gizli")
	sahne.ana_menu.goster(600)
	_dogrula(d.visible, "rekor 600'de seçici görünür")
	_dogrula(is_equal_approx(d.size.x, d.size.y * 2.0) and is_equal_approx(d.size.y, sahne.ana_menu.ayarlar_butonu.size.y),
		"seçici Ayarlar boyunda, eni 2 katı (%s)" % d.size)
	_dogrula(d.position.x + d.size.x <= sahne.ana_menu.ayarlar_butonu.position.x, "seçici Ayarlar'ın solunda")
	d.pressed.emit()
	_dogrula(kayit.baslangic_turu == 1, "1. basış Hızlı")
	d.pressed.emit()
	_dogrula(kayit.baslangic_turu == 2, "2. basış Hızlı 2")
	d.pressed.emit()
	_dogrula(kayit.baslangic_turu == 0, "kilitliler atlanır, Normal'e döner (%d)" % kayit.baslangic_turu)
	kayit.rekor = 1000
	kayit.baslangic_turu = 3
	sahne.oyunu_baslat()
	sahne._process(0.016)
	_dogrula(sahne.skor == 0 and sahne._zorluk_kademesi() == 2, "Hızlı 3 kademe 2'den başlar, skor 0 (kademe %d)" % sahne._zorluk_kademesi())
	_dogrula(sahne.hud.kalkan_dugmesi.visible, "Hızlı 3'te kalkan düğmesi baştan açık")
	sahne.ana_menuye_don()
	kayit.rekor = eski_rekor
	kayit.baslangic_turu = eski_tur


# Kılpayı bloğu yetenek sayacında Yetenekler.KIL_PAYI_PUANI (3), seride SeriSayaci.KIL_PAYI_PUANI (2) sayar.
func test_kilpayi_3_sayar() -> void:
	if not _kalkan_akisi_kur(2):
		return
	sahne._blok_say("", Yon.YOK, SeriSayaci.KIL_PAYI_PUANI)
	_dogrula(sahne.yetenekler.sayac == 3, "kılpayı kalkan sayacını 3 artırmalı, %d" % sahne.yetenekler.sayac)
	_dogrula(sahne.seri.sayi == 2, "kılpayı seriyi 2 artırmalı, %d" % sahne.seri.sayi)
	sahne._blok_say()
	_dogrula(sahne.yetenekler.sayac == 4, "normal blok sayacı 1 artırmalı, %d" % sahne.yetenekler.sayac)
	_kalkan_akisi_bitir()


# Kıskaç'ın bedava halkası takılıyken düğme pasif: hak, yükler ve sayaç korunur, görev sayılmaz.
func test_halka_varken_dugme_pasif() -> void:
	if not _kalkan_akisi_kur(3):
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki, "kademe 3'te 25 blokta hak gelmeli")
	sahne.cifte.hak_ver()  # Kıskaç'ın verdiği bedava halka.
	sahne._halkayi_goster()
	for i in 30:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.yuk == 1 and sahne.yetenekler.sayac == 5,
		"bedava halka da yük almalı (yuk=%d, sayac=%d)" % [sahne.yetenekler.yuk, sahne.yetenekler.sayac])
	_dogrula(not sahne._kalkan_dugmesi(), "halka takılıyken düğme pasif olmalı")
	_dogrula(sahne.yetenekler.kalkan_hakki, "pasif düğme hakkı harcamamalı")
	_dogrula(sahne.yetenekler.yuk == 1 and sahne.yetenekler.sayac == 5,
		"pasif düğme yük ve sayacı silmemeli (yuk=%d, sayac=%d)" % [sahne.yetenekler.yuk, sahne.yetenekler.sayac])
	_dogrula(kayit.sayac("halka_kazan") == 0, "Kıskaç halkası ve pasif basış görevi saymamalı, %d" % kayit.sayac("halka_kazan"))
	# Halka kırılınca bekleyen hak kullanılabilir (spec §8 #5).
	_cekirdege_ok_vur()
	_dogrula(not sahne.cifte.halka_var, "ok bedava halkayı kırmalı")
	_dogrula(sahne._kalkan_dugmesi(), "halka kırılınca bekleyen hak kullanılabilmeli")
	_dogrula(kayit.sayac("halka_kazan") == 1, "düğmeyle takış görevi saymalı, %d" % kayit.sayac("halka_kazan"))
	_kalkan_akisi_bitir()


# --- Yetenek düğmeleri (Görev 5) ---

# Ana oyunu verilen kademeden başlatır, bir kare işler (HUD yetenekleri günceller).
func _dugme_kur(kademe: int, blok := 0) -> bool:
	if not _kalkan_akisi_kur(kademe):
		return false
	var vp: Vector2 = sahne.get_viewport_rect().size
	sahne._guvenli_alani_kontrol_et(Rect2(Vector2.ZERO, vp), vp, 1.0)  # Önceki testin çentiği kalmasın.
	if sahne.hud.get("kalkan_dugmesi") == null:
		_dogrula(false, "hud.kalkan_dugmesi yok (Görev 5)")
		_kalkan_akisi_bitir()
		return false
	for i in blok:
		sahne._blok_say()
	sahne._process(0.016)
	await process_frame
	return true


func _dugme_merkezi(dugme: Control) -> Vector2:
	return dugme.get_global_rect().get_center()


func kademe_1_dugmeler_gizli() -> void:
	if not await _dugme_kur(1):
		return
	_dogrula(not sahne.hud.kalkan_dugmesi.visible, "kademe 1'de kalkan düğmesi gizli olmalı")
	_dogrula(not sahne.hud.ulti_dugmesi.visible, "kademe 1'de ulti düğmesi gizli olmalı")
	_dogrula(sahne.hud.kademe_gostergesi.visible, "kademe 1'de kademe göstergesi görünmeli")
	_kalkan_akisi_bitir()


func kademe_2_kalkan_gorunur_ulti_gizli() -> void:
	if not await _dugme_kur(2):
		return
	_dogrula(sahne.hud.kalkan_dugmesi.visible, "kademe 2'de kalkan düğmesi görünmeli")
	_dogrula(not sahne.hud.ulti_dugmesi.visible, "kademe 2'de ulti düğmesi gizli olmalı")
	_kalkan_akisi_bitir()


# Review Focus 5: düğmeler ekranın (HUD'un) içinde, arenanın altında ya da yanında, birbirine binmez.
func kademe_4_ikisi_gorunur_guvenli_alanda() -> void:
	if not await _dugme_kur(4):
		return
	var k: Control = sahne.hud.kalkan_dugmesi
	var u: Control = sahne.hud.ulti_dugmesi
	_dogrula(k.visible and u.visible, "kademe 4'te iki düğme de görünmeli")
	var alan: Rect2 = sahne.hud.get_global_rect()
	_dogrula(alan.encloses(k.get_global_rect()) and alan.encloses(u.get_global_rect()),
		"düğmeler güvenli alanın içinde olmalı (%s, %s / %s)" % [k.get_global_rect(), u.get_global_rect(), alan])
	_dogrula(not k.get_global_rect().intersects(u.get_global_rect()), "düğmeler çakışmamalı")
	var merkez: Vector2 = sahne.arena.merkez
	var r: float = sahne.arena.dogma_yaricapi
	for d: Control in [k, u]:
		_dogrula(_dugme_merkezi(d).distance_to(merkez) > r + d.size.x * 0.5,
			"düğme doğma çemberine binmemeli: %s" % d.get_global_rect())
		_dogrula(not d.get_global_rect().intersects(sahne.hud.seri_gostergesi.get_global_rect()),
			"düğme seri sayacına binmemeli")
	_kalkan_akisi_bitir()


func bolumde_dugmeler_gizli() -> void:
	if not await _dugme_kur(4, 30):
		return
	sahne.bolumu_baslat("YAGMUR", 0)
	sahne._process(0.016)
	_dogrula(not sahne.hud.kalkan_dugmesi.visible and not sahne.hud.ulti_dugmesi.visible,
		"bölümde yetenek düğmeleri gizli olmalı")
	_dogrula(not sahne.hud.kademe_gostergesi.visible, "bölümde kademe göstergesi gizli olmalı")
	sahne.level_baslat(0)
	sahne._process(0.016)
	_dogrula(not sahne.hud.kalkan_dugmesi.visible and not sahne.hud.kademe_gostergesi.visible,
		"levelde yetenek düğmeleri ve gösterge gizli olmalı")
	sahne.ana_menuye_don()
	_dogrula(not sahne.hud.kalkan_dugmesi.visible, "menüde yetenek düğmeleri gizli olmalı")
	_kalkan_akisi_bitir()


func _surukleme(konum: Vector2) -> void:
	var olay := InputEventScreenDrag.new()
	olay.index = 0
	olay.position = konum
	sahne._unhandled_input(olay)


# Review Focus 1: düğmede başlayıp eşiği geçen dokunuş kaydırmadır; düğme tetiklenmez.
func dugmede_baslayan_kaydirma_kalkani_cevirir() -> void:
	if not await _dugme_kur(2, 25):
		return
	_dogrula(sahne.yetenekler.kalkan_hakki, "kaydırma testi için hak gelmeli")
	sahne.kalkan.cevir(Yon.YUKARI)
	var bas: Vector2 = _dugme_merkezi(sahne.hud.kalkan_dugmesi)
	var son: Vector2 = bas + Vector2(sahne.kaydirma.esik * 1.6, 0.0)
	_dokunus(bas, true)
	_surukleme(son)
	_dokunus(son, false)
	_dogrula(sahne.kalkan.yon == Yon.SAG, "düğmede başlayan kaydırma kalkanı çevirmeli, yön %d" % sahne.kalkan.yon)
	_dogrula(not sahne.cifte.halka_var, "düğmede başlayan kaydırma kalkanı takmamalı")
	_dogrula(sahne.yetenekler.kalkan_hakki, "düğmede başlayan kaydırma hakkı harcamamalı")
	_kalkan_akisi_bitir()


func dugmeye_cift_dokunus_aynayi_acmaz() -> void:
	if not await _dugme_kur(2):
		return
	sahne.cifte.hak_var = true
	sahne.uretici.akis.aktif_ad = "KISKAC"
	var m: Vector2 = _dugme_merkezi(sahne.hud.kalkan_dugmesi)
	for i in 2:
		_dokunus(m, true)
		_dokunus(m, false)
	_dogrula(not sahne.cifte.acik, "düğmeye iki hızlı dokunuş aynayı açmamalı")
	# Arena dokunuşu + düğme dokunuşu da eşleşmez.
	var nokta: Vector2 = sahne.arena.merkez + Vector2(sahne.arena.kisa_kenar * 0.3, 0)
	_dokunus(nokta, true)
	_dokunus(nokta, false)
	_dokunus(m, true)
	_dokunus(m, false)
	_dogrula(not sahne.cifte.acik, "arena + düğme dokunuşu aynayı açmamalı")
	_kalkan_akisi_bitir()


# Kademe 3'te takılan kalkan KULLANIMDA (yük noktaları) görünür; kademe 2'de yük olmadığı için PASIF.
func dugmeye_tek_dokunus_kalkani_takar() -> void:
	if not await _dugme_kur(3, 25):
		return
	var m: Vector2 = _dugme_merkezi(sahne.hud.kalkan_dugmesi)
	_dokunus(m, true)
	_dokunus(m, false)
	_dogrula(sahne.cifte.halka_var, "düğmeye tek dokunuş kalkanı takmalı")
	_dogrula(not sahne.yetenekler.kalkan_hakki, "düğmeye dokununca hak harcanmalı")
	sahne._process(0.016)
	_dogrula(sahne.hud.kalkan_dugmesi.durum == sahne.hud.kalkan_dugmesi.Durum.KULLANIMDA,
		"kademe 3'te kalkan takılınca düğme KULLANIMDA olmalı, %d" % sahne.hud.kalkan_dugmesi.durum)
	_kalkan_akisi_bitir()


# Güvenli alan HUD'u kaydırınca dokunuş yine düğmenin ekrandaki yerine göre değerlendirilir.
func centikli_ekranda_dugmeye_dokunus() -> void:
	if not await _dugme_kur(2, 25):
		return
	var vp: Vector2 = sahne.get_viewport_rect().size
	sahne._guvenli_alani_kontrol_et(Rect2(0, 60, vp.x, vp.y - 120), vp, 1.0)
	await process_frame
	sahne._process(0.016)
	var alan: Rect2 = sahne.hud.get_global_rect()
	var d: Control = sahne.hud.kalkan_dugmesi
	_dogrula(alan.encloses(d.get_global_rect()), "çentikli ekranda düğme güvenli alanda olmalı: %s / %s" % [d.get_global_rect(), alan])
	var m: Vector2 = _dugme_merkezi(d)
	_dokunus(m, true)
	_dokunus(m, false)
	_dogrula(sahne.cifte.halka_var, "çentikli ekranda düğmeye dokunuş kalkanı takmalı")
	sahne._process(0.016)
	_dogrula(d.durum == d.Durum.PASIF, "kademe 2'de takılı kalkanla düğme PASIF olmalı, %d" % d.durum)
	sahne._guvenli_alani_kontrol_et(Rect2(Vector2.ZERO, vp), vp, 1.0)
	await process_frame
	_kalkan_akisi_bitir()


# Review Focus 5 (spec §8 satır 15): dikey telefonda (720×1560 ≈ 1080×2340) düğmeler HUD'un içinde; seri,
# kılpayı ve doğma çemberiyle çakışmaz. Üstten ve alttan çentikli güvenli alanda da.
func dikey_telefonda_dugmeler_guvenli() -> void:
	if not await _dugme_kur(4):
		return
	var hud = sahne.hud
	# [tam ekran, üst çentik, alt boşluk]: alt boşluk Geç'i tamamen, düğmeleri yarı yarıya yükseltirdi.
	for durum_: Array in [[Vector2(720, 1560), 0.0, 0.0], [Vector2(720, 1560), 60.0, 60.0],
			[Vector2(720, 1440), 0.0, 0.0], [Vector2(720, 1440), 0.0, 48.0], [Vector2(720, 1280), 0.0, 48.0]]:
		var tam: Vector2 = durum_[0]
		var centik: float = durum_[1]
		var alt_pay: float = durum_[2]
		hud.guvenli_alan_uygula(0.0, centik, 0.0, alt_pay)
		var ekran := Vector2(tam.x, tam.y - centik - alt_pay)
		hud.yerlesimi_uygula(ekran)  # Başsız viewport kare; HUD'u telefon boyunda yerleştir.
		var alan := Rect2(Vector2.ZERO, ekran)
		var cember_m := tam * 0.5 - Vector2(0.0, centik)  # Arena viewport ortasında; HUD yerel koordinatı.
		var gec: Rect2 = Yerlesim.alt_dugme(ekran)  # Öğreticinin "Geç" düğmesi (_gec_yerlestir aynısını kullanır).
		var cember_r: float = Arena.DOGMA_ORANI * tam.x
		var seri: Rect2 = hud._son_hud["seri"]
		var kil: Rect2 = hud._son_hud["kil_payi"]
		_dogrula(hud._son_hud.has("kademe"), "ana oyunda HUD yetenek düzeninde olmalı")
		for d: Control in [hud.kalkan_dugmesi, hud.ulti_dugmesi]:
			var k := Rect2(d.position, d.size)
			_dogrula(alan.encloses(k), "dikey telefonda (çentik %d) %s güvenli alanda olmalı: %s" % [centik, d.name, k])
			_dogrula(not k.intersects(seri) and not k.intersects(kil), "dikey telefonda %s seri/kılpayına binmemeli" % d.name)
			_dogrula(k.get_center().distance_to(cember_m) > cember_r + k.size.x * 0.5,
				"dikey telefonda (çentik %d) %s doğma çemberine binmemeli: %s" % [centik, d.name, k])
			_dogrula(k.get_center().y > cember_m.y + cember_r, "dikey telefonda %s arenanın altında olmalı" % d.name)
			# Hazır düğmenin pop/ışıması (DUGME_TASMA·r) dahil daire Geç'in üstünde, payla.
			var tasma: float = k.get_center().y + Yerlesim.DUGME_TASMA * k.size.x * 0.5
			_dogrula(not k.intersects(gec) and tasma < gec.position.y,
				"dikey telefonda (%s, alt %d) %s Geç'e binmemeli: taşma %.0f, Geç üstü %.0f" % [tam, alt_pay, d.name, tasma, gec.position.y])
		_dogrula(not Rect2(hud.kalkan_dugmesi.position, hud.kalkan_dugmesi.size).intersects(
			Rect2(hud.ulti_dugmesi.position, hud.ulti_dugmesi.size)), "dikey telefonda düğmeler çakışmamalı")
	hud.guvenli_alan_uygula(0.0, 0.0, 0.0, 0.0)
	hud.yerlesimi_uygula(hud.size)
	await process_frame
	_kalkan_akisi_bitir()


# Ekran boyu değişmeden çentik karşı kenara geçince (resized gelmez) düğmeler yine arenaya göre doğru yerde.
func centik_yer_degistirince_dugmeler_yerlesir() -> void:
	if not await _dugme_kur(4):
		return
	var vp: Vector2 = sahne.get_viewport_rect().size
	var arena_alt: float = sahne.arena.merkez.y + sahne.arena.dogma_yaricapi
	for guvenli: Rect2 in [Rect2(60, 0, vp.x - 60, vp.y), Rect2(0, 0, vp.x - 60, vp.y)]:
		sahne._guvenli_alani_kontrol_et(guvenli, vp, 1.0)
		var beklenen: Dictionary = Yerlesim.yetenek_dugmeleri(vp, guvenli, arena_alt)
		for tur: String in ["kalkan", "ulti"]:
			var d: Control = sahne.hud.kalkan_dugmesi if tur == "kalkan" else sahne.hud.ulti_dugmesi
			var gercek := Rect2(d.get_global_transform().origin, d.size)
			_dogrula(gercek.position.distance_to(beklenen[tur].position) < 1.0,
				"çentik %s iken %s düğmesi yanlış yerde: %s / %s" % [guvenli, tur, gercek, beklenen[tur]])
	sahne._guvenli_alani_kontrol_et(Rect2(Vector2.ZERO, vp), vp, 1.0)
	_kalkan_akisi_bitir()


func q_tusu_kalkani_takar() -> void:
	if not await _dugme_kur(2, 25):
		return
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	sahne._unhandled_input(e)
	_dogrula(not sahne.cifte.halka_var, "E tuşu kalkanı takmamalı")
	var tus := InputEventKey.new()
	tus.keycode = KEY_Q
	tus.pressed = true
	sahne._unhandled_input(tus)
	_dogrula(sahne.cifte.halka_var, "Q tuşu kalkanı takmalı")
	_kalkan_akisi_bitir()


# --- Zaman Baloncuğu ulti akışı (Görev 7, spec §6.4) ---

# ZamanBaloncugu sınıfı burada derlenmez (bağımlılıkları autoload'a dayanır); sabitler için yüklenir.
func _zb() -> GDScript:
	return load("res://scriptler/zaman_baloncugu.gd")


# Ana oyunu kademe 4'ten, ok üretimi durmuş ve ulti çubuğu dolu başlatır; baslat ise ultiyi açar.
func _ulti_kur(baslat := true) -> bool:
	if not _kalkan_akisi_kur(4):
		return false
	if sahne.get("baloncuk") == null:
		_dogrula(false, "oyun.baloncuk yok (Görev 7)")
		_kalkan_akisi_bitir()
		return false
	sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK
	if baslat:
		_dogrula(sahne._ulti_dugmesi(), "ulti dolu iken düğme ultiyi başlatmalı")
	return true


# Verilen yönden gelen, merkezden kalkan yarıçapının mesafe_kati katı uzakta duran bir ok.
func _ulti_oku(yon: int, mesafe_kati: float, varis := 1.6) -> Node2D:
	var ok: Node2D = load("res://scriptler/ok.gd").new()
	ok.yon = yon
	ok.varis_suresi = varis
	ok.oran = sahne.arena.kalkan_yaricapi * mesafe_kati / sahne.arena.dogma_yaricapi
	sahne.oklar.add_child(ok)
	ok.guncelle(sahne.arena)
	return ok


# Sahnedeki silinmeyi beklemeyen ve mavi olmayan oklar.
func _mavi_olmayan_ok_sayisi() -> int:
	var n := 0
	for ok in sahne.oklar.get_children():
		if not ok.is_queued_for_deletion() and not ok.mavi:
			n += 1
	return n


func _kare_ilerlet(sure: float, adim := 0.04) -> void:
	var gecen := 0.0
	while gecen < sure - 0.0001:
		sahne._process(minf(adim, sure - gecen))
		gecen += adim


func ulti_dolu_e_tusu_baslatir() -> void:
	if not _ulti_kur(false):
		return
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK - 1
	sahne._unhandled_input(e)
	_dogrula(not sahne.yetenekler.ulti_aktif, "dolmamış ulti E ile başlamamalı")
	sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK
	sahne._unhandled_input(e)
	_dogrula(sahne.yetenekler.ulti_aktif, "ulti dolu iken E ultiyi başlatmalı")
	_dogrula(sahne.yetenekler.ulti_dolum == 0, "ulti başlayınca çubuk boşalmalı, %d" % sahne.yetenekler.ulti_dolum)
	sahne._process(0.016)
	var D = load("res://arayuz/yetenek_dugmesi.gd").Durum
	_dogrula(sahne.hud.ulti_dugmesi.durum == D.KULLANIMDA, "ulti sürerken düğme KULLANIMDA olmalı (%d)" % sahne.hud.ulti_dugmesi.durum)
	_kalkan_akisi_bitir()


# Baloncuğun içindeki ok bir karede normal ilerlemesinin ULTI_YAVAS × 1,5'inden az ilerler; mavi ok yavaşlamaz.
func ulti_oklar_yavaslar() -> void:
	if not _ulti_kur():
		return
	sahne.kalkan.cevir(Yon.ASAGI)
	var ok := _ulti_oku(Yon.YUKARI, 1.4)
	var mavi := _ulti_oku(Yon.SOL, 6.0, 20.0)
	mavi.mavi = true
	var once: float = ok.oran
	var mavi_once: float = mavi.oran
	sahne._process(0.016)
	var normal: float = 0.016 / ok.varis_suresi
	var ilerleme: float = once - ok.oran
	_dogrula(ilerleme > 0.0 and ilerleme < _zb().ULTI_YAVAS * 1.5 * normal,
		"baloncuktaki ok neredeyse durmalı (ilerleme %.6f, normal %.6f)" % [ilerleme, normal])
	_dogrula(is_equal_approx(mavi_once - mavi.oran, 0.016 / mavi.varis_suresi), "mavi ok yavaşlamamalı")
	_kalkan_akisi_bitir()


# Kalkan YUKARI: yeni dokunuşun ilk yukarı kaydırması kopya gönderir; kopya baloncuktaki oku siler
# (skor ve seri +1; kalkan sayacı, ulti çubuğu ve blok_toplam değişmez). Aynı dokunuşun devam eden
# yukarı hareketi ikinci kopyayı göndermez; parmak kalkıp yeniden kaydırınca gönderir.
func kopya_ayni_yone_ilk_kaydirmada() -> void:
	if not _ulti_kur():
		return
	sahne.kalkan.cevir(Yon.YUKARI)
	var ok := _ulti_oku(Yon.YUKARI, 1.5)
	var skor0: int = sahne.skor
	var seri0: int = sahne.seri.sayi
	var sayac0: int = sahne.yetenekler.sayac
	var blok0: int = kayit.sayac("blok_toplam")
	var bas: Vector2 = sahne.arena.merkez
	var adim := Vector2(0.0, -sahne.kaydirma.esik * 1.5)
	_dokunus(bas, true)
	_surukleme(bas + adim)
	_dogrula(sahne.baloncuk.kopyalar.size() == 1, "ilk yukarı kaydırma kopya göndermeli (%d)" % sahne.baloncuk.kopyalar.size())
	_dogrula(sahne.kalkan.yon == Yon.YUKARI, "kopya kalkanı çevirmemeli")
	_kare_ilerlet(_zb().KOPYA_SURE + 0.05)
	_dogrula(ok.is_queued_for_deletion(), "kopya baloncuktaki oku silmeli")
	_dogrula(sahne.skor == skor0 + 1, "kopyanın sildiği ok skoru 1 artırmalı (%d → %d)" % [skor0, sahne.skor])
	_dogrula(sahne.seri.sayi == seri0 + 1, "kopyanın sildiği ok seriyi 1 artırmalı (%d → %d)" % [seri0, sahne.seri.sayi])
	_dogrula(sahne.yetenekler.sayac == sayac0, "kopya kalkan sayacını değiştirmemeli (%d)" % sahne.yetenekler.sayac)
	_dogrula(sahne.yetenekler.ulti_dolum == 0, "kopya ulti çubuğunu doldurmamalı")
	_dogrula(kayit.sayac("blok_toplam") == blok0, "kopya blok_toplam görevini saymamalı")
	_dogrula(sahne.baloncuk.kopyalar.is_empty(), "kopya KOPYA_SURE'de sönmeli")
	_surukleme(bas + adim * 2.0)  # Aynı dokunuş, bekleme (KOPYA_ARALIGI) çoktan doldu.
	_dogrula(sahne.baloncuk.kopyalar.is_empty(), "aynı dokunuşun devam eden hareketi ikinci kopyayı göndermemeli")
	_dokunus(bas + adim * 2.0, false)
	_dokunus(bas, true)
	_surukleme(bas + adim)
	_dogrula(sahne.baloncuk.kopyalar.size() == 1, "parmak kalkıp yeniden kaydırınca yeni kopya gitmeli")
	_dokunus(bas + adim, false)
	_kalkan_akisi_bitir()


# Ulti sırasında farklı yöne kaydırma kalkanı çevirir, kopya göndermez. Klavyede aynı yön tuşuna
# her basış bir kopyadır.
func farkli_yon_kopya_gondermez_cevirir() -> void:
	if not _ulti_kur():
		return
	sahne.kalkan.cevir(Yon.YUKARI)
	var bas: Vector2 = sahne.arena.merkez
	var son: Vector2 = bas + Vector2(sahne.kaydirma.esik * 1.5, 0.0)
	_dokunus(bas, true)
	_surukleme(son)
	_dokunus(son, false)
	_dogrula(sahne.kalkan.yon == Yon.SAG, "farklı yöne kaydırma kalkanı çevirmeli (%d)" % sahne.kalkan.yon)
	_dogrula(sahne.baloncuk.kopyalar.is_empty(), "farklı yöne kaydırma kopya göndermemeli")
	var tus := InputEventKey.new()
	tus.keycode = KEY_RIGHT
	tus.pressed = true
	sahne._unhandled_input(tus)
	_dogrula(sahne.baloncuk.kopyalar.size() == 1, "klavyede bakılan yönün tuşu kopya göndermeli")
	_kare_ilerlet(_zb().KOPYA_ARALIGI + 0.02)
	sahne._unhandled_input(tus)
	_dogrula(sahne.baloncuk.kopyalar.size() == 2, "klavyede her basış yeni kopya olmalı (%d)" % sahne.baloncuk.kopyalar.size())
	_kalkan_akisi_bitir()


# Spec §8 #13: kopya Kıskaç ısırığının bir okunu silerse eşi esi_bloklandi olur (asıl kalkan
# bloklamış gibi: eşini artık yalnız ayna durdurur).
func kopya_isirik_esini_isaretler() -> void:
	if not _ulti_kur():
		return
	sahne.kalkan.cevir(Yon.YUKARI)
	var ust := _ulti_oku(Yon.YUKARI, 1.5)
	var alt := _ulti_oku(Yon.ASAGI, 1.5)
	for o in [ust, alt]:
		o.isirik = true
		o.cift = 7
	sahne._yon_girdisi(Yon.YUKARI)
	_kare_ilerlet(_zb().KOPYA_SURE + 0.05)
	_dogrula(ust.is_queued_for_deletion(), "kopya üstteki ısırık okunu silmeli")
	_dogrula(not alt.is_queued_for_deletion() and alt.esi_bloklandi, "eşi kalmalı ve esi_bloklandi olmalı")
	_kalkan_akisi_bitir()


# Review Focus 3: ulti bitince baloncuk patlar, ekrandaki bütün normal ve bumerang oklar sayılmadan
# silinir (mavi kalır); ULTI_NEFES boyunca yolda bekleyen uyarılar dahil hiç ok doğmaz; nefes bitince
# üretim serbest aralıktan sürer.
func ulti_bitince_ekran_temiz_ve_nefes() -> void:
	if not _ulti_kur():
		return
	sahne._ana_oyun_akisini_kur(0.3)  # Üretim ulti boyunca sürer: saldırı kartı 0,3 sn sonra.
	sahne.uretici.akis.mavi_ok_acik = false
	sahne.kalkan.cevir(Yon.YUKARI)
	_ulti_oku(Yon.SAG, 1.5)
	var bum := _ulti_oku(Yon.SOL, 3.0)
	bum.bumerang = true
	var mavi := _ulti_oku(Yon.ASAGI, 6.0, 30.0)
	mavi.mavi = true
	var gecen := 0.0
	while sahne.yetenekler.ulti_kalan > 0.1 and gecen < Yetenekler.ULTI_SURE + 1.0:
		sahne._process(0.04)
		gecen += 0.04
	_dogrula(sahne.durum == Durum.OYUN, "ulti boyunca baloncuktaki oklar çekirdeğe ulaşmamalı")
	var skor0: int = sahne.skor
	# Patlamadan hemen önce yolda bir uyarı: patlama onu da iptal etmeli (yoksa nefeste ok doğar).
	sahne.uretici._uyarilar.append({
		"yon": Yon.SOL, "kalan": 0.3, "varis": 1.6, "yol": OkYolu.DUZ, "sapma": 0.0, "yalanci": false,
		"aldatmaca": false, "isirik": false, "cift": -1,
	})
	while sahne.yetenekler.ulti_aktif and gecen < Yetenekler.ULTI_SURE + 1.0:
		sahne._process(0.04)
		gecen += 0.04
	_dogrula(not sahne.yetenekler.ulti_aktif, "ulti ULTI_SURE'de bitmeli")
	_dogrula(_mavi_olmayan_ok_sayisi() == 0, "patlamada mavi olmayan bütün oklar silinmeli (%d kaldı)" % _mavi_olmayan_ok_sayisi())
	_dogrula(bum.is_queued_for_deletion(), "bumerang oku da silinmeli (sekmeden)")
	_dogrula(not mavi.is_queued_for_deletion(), "mavi ok patlamada kalmalı")
	_dogrula(sahne.skor == skor0, "patlamanın sildiği oklar skora sayılmamalı (%d → %d)" % [skor0, sahne.skor])
	_dogrula(sahne.uretici.akis.uretim_durdu and sahne._nefes_kalan > 0.0, "patlamadan sonra nefes: üretim durmalı")
	_dogrula(sahne.arena_cizim.nefes_aktif(), "nefeste kalkan ve çekirdek parlamalı")
	var dogan := [0]
	var say := func(_ok): dogan[0] += 1
	sahne.uretici.ok_dogdu.connect(say)
	_kare_ilerlet(sahne.baloncuk.ULTI_NEFES - 0.05)
	_dogrula(dogan[0] == 0, "nefeste hiç ok doğmamalı (%d doğdu)" % dogan[0])
	_dogrula(_mavi_olmayan_ok_sayisi() == 0, "nefeste ekranda ok olmamalı")
	_dogrula(sahne.uretici.akis.uretim_durdu, "nefes sürerken üretim durmalı")
	_kare_ilerlet(0.1)
	sahne.uretici.ok_dogdu.disconnect(say)
	_dogrula(not sahne.uretici.akis.uretim_durdu and sahne._nefes_kalan < 0.0, "nefes bitince üretim sürmeli")
	_dogrula(sahne.uretici.akis.asama == SaldiriAkisi.Asama.SERBEST, "nefesten sonra serbest aralıktan devam etmeli")
	_dogrula(not sahne.arena_cizim.nefes_aktif(), "nefes parıltısı bitmeli")
	mavi.queue_free()
	_kalkan_akisi_bitir()


func ulti_duraklatmada_donar() -> void:
	if not _ulti_kur():
		return
	sahne._process(0.1)
	var kalan: float = sahne.yetenekler.ulti_kalan
	sahne.duraklat()
	_kare_ilerlet(2.0)
	_dogrula(is_equal_approx(sahne.yetenekler.ulti_kalan, kalan), "duraklatmada ulti donmalı (%.2f / %.2f)" % [sahne.yetenekler.ulti_kalan, kalan])
	var ses = root.get_node("Ses")
	_dogrula(not ses.ulti_filtre_acik(), "duraklatmada ulti müzik filtresi kapanmalı")
	sahne.durum_degistir(Durum.OYUN)  # Geri sayımsız devam.
	_dogrula(ses.ulti_filtre_acik(), "devamda ulti sürüyorsa müzik filtresi geri açılmalı")
	sahne._process(0.1)
	_dogrula(sahne.yetenekler.ulti_kalan < kalan - 0.05, "devam edince ulti azalmalı")
	_kalkan_akisi_bitir()
	_dogrula(not ses.ulti_filtre_acik(), "menüye dönünce ulti müzik filtresi kapanmalı")


# Spec §4.6: dolu (başlatılmamış) ulti ölümde korunur; aktif ulti ölümde iptal olur.
func olumde_ulti_iptal_dolum_korunur() -> void:
	if not _ulti_kur(false):
		return
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.BITTI, "halkasız vuruş oyunu bitirmeli")
	_dogrula(sahne.yetenekler.ulti_dolum == Yetenekler.ULTI_ESIK, "dolu ulti ölümde korunmalı (%d)" % sahne.yetenekler.ulti_dolum)
	_kalkan_akisi_bitir()
	if not _ulti_kur():
		return
	sahne.kalkan.cevir(Yon.YUKARI)
	sahne._yon_girdisi(Yon.YUKARI)
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.BITTI, "ulti sırasında da halkasız vuruş oyunu bitirmeli")
	_dogrula(not sahne.yetenekler.ulti_aktif and sahne.baloncuk.kopyalar.is_empty(), "ölümde ulti iptal olmalı, kopyalar gitmeli")
	_kalkan_akisi_bitir()


# Review Focus 4: ulti açıkken ve kalkan takılıyken üç devam yolunun her biri.
func devam_yollari_ulti() -> void:
	for yol in ["ucretsiz", "mavi", "tamir"]:
		_devam_yolu_ulti(yol)


func _devam_yolu_ulti(yol: String) -> void:
	if not _ulti_kur():
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._kalkan_dugmesi(), "%s: ulti sırasında kalkan takılabilmeli" % yol)
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.yuk == 1, "%s: takılı kalkan yük almalı (%d)" % [yol, sahne.yetenekler.yuk])
	_dogrula(sahne.yetenekler.ulti_dolum == 0, "%s: ulti sürerken çubuk dolmamalı" % yol)
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.OYUN and not sahne.cifte.halka_var, "%s: ilk vuruş halkayı kırmalı" % yol)
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki, "%s: halka kırılınca 25 blokta yeni hak gelmeli" % yol)
	sahne.kalkan.cevir(Yon.YUKARI)
	sahne._yon_girdisi(Yon.YUKARI)
	_cekirdege_ok_vur()
	_dogrula(sahne.durum == Durum.BITTI, "%s: halkasız ikinci vuruş oyunu bitirmeli" % yol)
	var mavi_yedek: int = kayit.mavi_ok
	match yol:
		"ucretsiz":
			sahne._ucretsiz_devam_et()
		"mavi":
			kayit.mavi_ok = 100
			sahne._mavi_okla_devam_et()
		"tamir":
			sahne._kalp_tamiriyle_devam_et()
	kayit.mavi_ok = mavi_yedek
	_dogrula(sahne.durum == Durum.DURAKLADI, "%s: devam tamir canlandırmasına geçmeli (%d)" % [yol, sahne.durum])
	_dogrula(not sahne.yetenekler.ulti_aktif, "%s: devamda ulti kapalı olmalı" % yol)
	_dogrula(sahne.baloncuk.kopyalar.is_empty(), "%s: devamda kopya kalmamalı" % yol)
	_dogrula(not sahne.uretici.akis.uretim_durdu and sahne._nefes_kalan < 0.0, "%s: devamda üretim açık, nefes yok" % yol)
	_dogrula(sahne.yetenekler.ulti_dolum == 0, "%s: harcanmış ulti dolumu geri gelmemeli" % yol)
	_dogrula(not sahne.cifte.halka_var, "%s: bugünkü kural: devam halka vermez" % yol)
	_dogrula(sahne.yetenekler.kalkan_hakki, "%s: düğmedeki hak devamda korunmalı" % yol)
	_dogrula(sahne.yetenekler.yuk == 0, "%s: halka yokken yük 0 olmalı (%d)" % [yol, sahne.yetenekler.yuk])
	_kalkan_akisi_bitir()


func ogretici_sirasinda_ulti_baslamaz() -> void:
	if not _ulti_kur(false):
		return
	sahne.ogretici.basla("PINGPONG", true, sahne.kalkan.yon)
	_dogrula(sahne.ogretici.aktif(), "test öğreticisi açılmalı")
	_dogrula(not sahne._ulti_dugmesi(), "öğretici sırasında ulti başlamamalı")
	_dogrula(not sahne.yetenekler.ulti_aktif and sahne.yetenekler.ulti_dolum == Yetenekler.ULTI_ESIK,
		"reddedilen basış çubuğu harcamamalı")
	_kalkan_akisi_bitir()


# Ulti ya da nefes sürerken menüye dönülürse ikisi de kapanır; bölüm ulti görmez.
func ultiden_cikis_bolumu_etkilemez() -> void:
	if not _ulti_kur():
		return
	sahne.yetenekler.ulti_kalan = 0.05
	sahne._process(0.06)
	_dogrula(sahne._nefes_kalan > 0.0 and sahne.arena_cizim.nefes_aktif(), "ulti bitince nefes başlamalı")
	sahne.ana_menuye_don()
	_dogrula(sahne._nefes_kalan < 0.0 and not sahne.arena_cizim.nefes_aktif(), "menüye dönünce nefes kapanmalı")
	_kalkan_akisi_bitir()
	if not _ulti_kur():
		return
	sahne.bolumu_baslat("YAGMUR", 0)
	_dogrula(not sahne.yetenekler.ulti_aktif and sahne.baloncuk.kopyalar.is_empty(), "bölüme geçince ulti kapanmalı")
	var ok := _ulti_oku(Yon.YUKARI, 1.4)
	var once: float = ok.oran
	sahne._process(0.016)
	_dogrula(is_equal_approx(once - ok.oran, 0.016 / ok.varis_suresi), "bölümde oklar yavaşlamamalı")
	_kalkan_akisi_bitir()

# --- Yetenek öğreticileri (Görev 9, spec §6.6) ---

# Kayıttaki öğretilenlerden verilen adları çıkarır; eski listeyi döner (test sonunda geri yüklenir).
func _ogretilmemis_yap(adlar: Array) -> Array[String]:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	var yeni: Array[String] = []
	for ad: String in yedek:
		if not adlar.has(ad):
			yeni.append(ad)
	kayit.ogretilen.assign(yeni)
	return yedek


func _tus_bas(kod: Key) -> void:
	var tus := InputEventKey.new()
	tus.keycode = kod
	tus.pressed = true
	sahne._unhandled_input(tus)


# Kademe 2'de ilk hak: öğretici bekler (yeni ok doğmaz), yoldaki ok gidince KALKAN_DUGME açılır; ISARET'te
# kaydırma ve Boşluk yok sayılır, Q kalkanı takar ve öğreticiyi bitirir.
func ilk_hakta_kalkan_ogreticisi() -> void:
	var yedek := _ogretilmemis_yap(["KALKAN_DUGME"])
	if not _kalkan_akisi_kur(2):
		kayit.ogretilen.assign(yedek)
		return
	sahne._ana_oyun_akisini_kur(5.0)  # Üretim açık: bekleme sırasında ok doğmadığı görülebilsin.
	sahne.uretici.akis.mavi_ok_acik = false
	var yoldaki := _ulti_oku(Yon.SOL, 3.0, 30.0)  # Yavaş, sahneyi dolu tutan ok.
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki, "kademe 2'de 25 blokta hak gelmeli")
	_dogrula(sahne._bekleyen_yetenek_ogretici == "KALKAN_DUGME", "ilk hakta KALKAN_DUGME beklemeli, '%s'" % sahne._bekleyen_yetenek_ogretici)
	_dogrula(sahne.uretici.akis.uretim_durdu, "öğretici beklerken üretim durmalı")
	var dogan := [0]
	var say := func(_ok): dogan[0] += 1
	sahne.uretici.ok_dogdu.connect(say)
	_kare_ilerlet(2.0)
	sahne.uretici.ok_dogdu.disconnect(say)
	_dogrula(dogan[0] == 0, "öğretici beklerken yeni ok doğmamalı (%d doğdu)" % dogan[0])
	_dogrula(not sahne.ogretici.aktif(), "yolda ok varken öğretici açılmamalı")
	yoldaki.queue_free()
	sahne._process(0.016)
	_dogrula(sahne.ogretici.aktif() and sahne.ogretici.ad == "KALKAN_DUGME" and sahne.ogretici.asama == Ogretici.Asama.OKUMA,
		"sahne boşalınca KALKAN_DUGME OKUMA açılmalı (ad=%s, asama=%d)" % [sahne.ogretici.ad, sahne.ogretici.asama])
	_dogrula(sahne.hud.tanitim_baslik.text == tr("KALKAN_DUGME_BASLIK") and sahne.hud.tanitim_aciklama.text == tr("KALKAN_DUGME_METIN"),
		"kart KALKAN_DUGME metinlerini göstermeli, '%s'" % sahne.hud.tanitim_baslik.text)
	_dogrula(not sahne._kalkan_dugmesi(), "OKUMA'da kalkan düğmesi yok sayılmalı")
	_kare_ilerlet(Ogretici.SALDIRI_OKUMA_SURESI + 0.05)
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.ISARET, "okumadan sonra ISARET olmalı, %d" % sahne.ogretici.asama)
	_dogrula(sahne.hud.el_isareti_turu() == "kalkan", "ISARET'te el kalkan düğmesini göstermeli")
	_dogrula(sahne.hud.tanitim_gorev.text == tr("DUGME_GOREV"), "ISARET'te görev 'Bas!' olmalı, '%s'" % sahne.hud.tanitim_gorev.text)
	var uc: Vector2 = sahne.hud.el_ucu()
	var d: Control = sahne.hud.kalkan_dugmesi
	_dogrula(Rect2(d.position, d.size).has_point(uc), "parmak ucu kalkan düğmesinin üstünde olmalı (%s / %s)" % [uc, Rect2(d.position, d.size)])
	var yon0: int = sahne.kalkan.yon
	sahne._yon_girdisi(Yon.ters(yon0))
	_dogrula(sahne.kalkan.yon == yon0, "ISARET'te kaydırma kalkanı çevirmemeli")
	_tus_bas(KEY_E)
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.ISARET, "ISARET'te E öğreticiyi bitirmemeli")
	_tus_bas(KEY_Q)
	_dogrula(sahne.cifte.halka_var, "ISARET'te Q kalkanı takmalı")
	_dogrula(not sahne.ogretici.aktif(), "Q basınca öğretici bitmeli")
	_dogrula(not sahne.uretici.akis.uretim_durdu, "öğretici bitince üretim sürmeli")
	_dogrula(kayit.ogretici_gorulmus("KALKAN_DUGME"), "KALKAN_DUGME görülmüş sayılmalı")
	_dogrula(sahne.hud.el_isareti_turu() == "" and not sahne.hud.tanitim.visible, "öğretici bitince el ve kart gizlenmeli")
	_dogrula(kayit.sayac("halka_kazan") == 1, "öğreticideki ilk takış görevi saymalı, %d" % kayit.sayac("halka_kazan"))
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Yetenek öğreticisinde Geç: hak düğmede kalır, kalkan takılmaz, üretim sürer.
func kalkan_ogreticisinde_gec() -> void:
	var yedek := _ogretilmemis_yap(["KALKAN_DUGME"])
	if not _kalkan_akisi_kur(2):
		kayit.ogretilen.assign(yedek)
		return
	for i in 25:
		sahne._blok_say()
	sahne._process(0.016)
	_dogrula(sahne.ogretici.ad == "KALKAN_DUGME", "boş sahnede KALKAN_DUGME hemen açılmalı")
	_kare_ilerlet(Ogretici.ASGARI_KART + 0.05)
	_gec_bas()
	_dogrula(not sahne.ogretici.aktif() and sahne.ogretici.gecildi, "Geç öğreticiyi bitirmeli")
	_dogrula(sahne.yetenekler.kalkan_hakki and not sahne.cifte.halka_var, "Geç'te hak kullanılmamış kalmalı")
	_dogrula(not sahne.uretici.akis.uretim_durdu, "Geç'ten sonra üretim sürmeli")
	_dogrula(kayit.ogretici_gorulmus("KALKAN_DUGME"), "Geç ile atlanan da görülmüş sayılmalı")
	_dogrula(sahne._kalkan_dugmesi(), "Geç'ten sonra düğme normal çalışmalı")
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Kademe 3'te ilk yük: yalnız kart (ISARET yok), okuma bitince kendiliğinden kapanır.
func yuk_ogreticisi_tek_kart() -> void:
	var yedek := _ogretilmemis_yap(["YUK"])
	if not _kalkan_akisi_kur(3):
		kayit.ogretilen.assign(yedek)
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._kalkan_dugmesi(), "kademe 3'te hak takılmalı")
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.yuk == 1, "25 blokta ilk yük gelmeli (%d)" % sahne.yetenekler.yuk)
	sahne._process(0.016)
	_dogrula(sahne.ogretici.ad == "YUK" and sahne.ogretici.adim_sayisi() == 1, "ilk yükte YUK kartı açılmalı (ad=%s)" % sahne.ogretici.ad)
	_dogrula(sahne.hud.tanitim_baslik.text == tr("YUK_BASLIK"), "YUK kartı başlığı, '%s'" % sahne.hud.tanitim_baslik.text)
	_kare_ilerlet(Ogretici.SALDIRI_OKUMA_SURESI + 0.05)
	_dogrula(not sahne.ogretici.aktif() and kayit.ogretici_gorulmus("YUK"), "YUK okuma bitince kapanmalı ve kaydedilmeli")
	_dogrula(not sahne.uretici.akis.uretim_durdu, "YUK bitince üretim sürmeli")
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Ulti ilk dolunca ULTI öğreticisi; ISARET'te E baloncuğu açar, "Aynı yöne kaydır!" görünür ve ilk kopyada gizlenir.
func ulti_ogreticisi_baloncugu_acar() -> void:
	var yedek := _ogretilmemis_yap(["ULTI"])
	if not _kalkan_akisi_kur(4):
		kayit.ogretilen.assign(yedek)
		return
	sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK - 1
	sahne._blok_say()
	sahne._process(0.016)
	_dogrula(sahne.ogretici.ad == "ULTI", "ulti dolunca ULTI öğreticisi açılmalı (ad=%s)" % sahne.ogretici.ad)
	_kare_ilerlet(Ogretici.SALDIRI_OKUMA_SURESI + 0.05)
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.ISARET and sahne.hud.el_isareti_turu() == "ulti",
		"ULTI ISARET'inde el ulti düğmesini göstermeli")
	_dogrula(not sahne.yetenekler.ulti_aktif, "ISARET'e kadar ulti başlamamalı")
	_tus_bas(KEY_E)
	_dogrula(sahne.yetenekler.ulti_aktif, "ISARET'te E ultiyi başlatmalı")
	_dogrula(not sahne.ogretici.aktif() and kayit.ogretici_gorulmus("ULTI"), "E basınca ULTI öğreticisi bitmeli")
	_dogrula(sahne.hud.ulti_ipucu_acik() and sahne.hud.ulti_ipucu.text == tr("ULTI_IPUCU"), "baloncuk açılınca ipucu görünmeli")
	var balon_ust: float = sahne.hud.get_global_transform().origin.y + sahne.hud.ulti_ipucu.position.y + sahne.hud.ulti_ipucu.size.y
	var balon_r: float = _zb().balon_yaricapi(sahne.arena.kalkan_yaricapi)
	_dogrula(balon_ust <= sahne.arena.merkez.y - balon_r + 0.5, "ipucu baloncuğun üstünde olmalı (%.1f / %.1f)" % [balon_ust, sahne.arena.merkez.y - balon_r])
	sahne._process(0.1)
	_dogrula(sahne.hud.ulti_ipucu_acik(), "ipucu kopya gönderilene kadar kalmalı")
	sahne.kalkan.cevir(Yon.YUKARI)
	sahne._yon_girdisi(Yon.YUKARI)
	_dogrula(sahne.baloncuk.kopyalar.size() == 1, "aynı yöne kaydırma kopya göndermeli")
	_dogrula(not sahne.hud.ulti_ipucu_acik(), "ilk kopyada ipucu gizlenmeli")
	sahne.hud.ulti_ipucu_goster(tr("ULTI_IPUCU"))
	sahne.yetenekler.ulti_kalan = 0.05
	sahne._process(0.06)
	_dogrula(not sahne.hud.ulti_ipucu_acik(), "ulti bitince ipucu gizlenmeli")
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Spec §8 #7: ulti sırasında tetiklenen öğretici ulti ve nefes bitene kadar ertelenir; saldırı öğreticisi
# ulti/nefeste açılmaz; açık bir öğretici varken nefes saati akmaz (öğretilen saldırıyı iptal etmez).
func ulti_sirasinda_ogretici_ertelenir() -> void:
	var yedek := _ogretilmemis_yap(["KALKAN_DUGME", "PINGPONG"])
	if not _ulti_kur():
		kayit.ogretilen.assign(yedek)
		return
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._bekleyen_yetenek_ogretici == "KALKAN_DUGME", "ulti sırasında da hak öğreticiyi beklemeye almalı")
	_kare_ilerlet(0.5)
	_dogrula(not sahne.ogretici.aktif(), "ulti sürerken öğretici açılmamalı (sahne boş olsa da)")
	_dogrula(not sahne.uretici.akis.uretim_durdu, "spec §6.4: ulti sürerken bekleyen öğretici üretimi durdurmamalı")
	sahne.uretici.saldiri_basladi.emit("PINGPONG")
	_dogrula(not sahne.ogretici.aktif(), "ulti sürerken saldırı öğreticisi açılmamalı")
	var gecen := 0.0
	while sahne.yetenekler.ulti_aktif and gecen < Yetenekler.ULTI_SURE + 1.0:
		sahne._process(0.04)
		gecen += 0.04
	_dogrula(sahne._nefes_kalan > 0.0 and not sahne.ogretici.aktif(), "nefeste de öğretici açılmamalı")
	_dogrula(sahne.uretici.akis.uretim_durdu, "nefeste üretim durmalı")
	# Patlamadan sağ çıkan yavaş mavi ok sahneyi dolu tutar: nefesten sonra öğretici bekler, üretim durur.
	var mavi := _ulti_oku(Yon.SOL, 3.0, 30.0)
	mavi.mavi = true
	_kare_ilerlet(sahne.baloncuk.ULTI_NEFES + 0.1)
	_dogrula(sahne._nefes_kalan < 0.0 and not sahne.ogretici.aktif(), "yolda ok varken nefesten sonra da öğretici beklemeli")
	_dogrula(sahne.uretici.akis.uretim_durdu, "ulti ve nefes bitince bekleyen öğretici üretimi durdurmalı")
	mavi.queue_free()
	sahne._process(0.016)
	_dogrula(sahne.ogretici.ad == "KALKAN_DUGME", "sahne boşalınca KALKAN_DUGME açılmalı (ad=%s)" % sahne.ogretici.ad)
	_kalkan_akisi_bitir()
	# Açık öğretici varken nefes saati durur: nefes bitip saldırıyı iptal edemez.
	if not _ulti_kur():
		kayit.ogretilen.assign(yedek)
		return
	sahne.yetenekler.ulti_kalan = 0.05
	sahne._process(0.06)
	var nefes: float = sahne._nefes_kalan
	sahne.ogretici.basla("PINGPONG", true, sahne.kalkan.yon)
	_kare_ilerlet(0.5)
	_dogrula(is_equal_approx(sahne._nefes_kalan, nefes), "öğretici açıkken nefes saati akmamalı (%.2f / %.2f)" % [sahne._nefes_kalan, nefes])
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Spec §8 #7: mavi ok öğreticisi ulti ya da nefes sürerken açılmaz; bekleme bırakılır, akış normal sürer.
func mavi_ogretici_ultide_acilmaz() -> void:
	var yedek := _ogretilmemis_yap(["MAVI_OK"])
	if not _ulti_kur():
		kayit.ogretilen.assign(yedek)
		return
	sahne._ana_oyun_akisini_kur(5.0)  # Üretim açık (_ulti_kur durdurur).
	var akis = sahne.uretici.akis
	akis._mavi_ogretici_bekliyor = true  # Mavi ok seçildi, alan boşalması bekleniyordu; sonra E'ye basıldı.
	_kare_ilerlet(0.3)
	_dogrula(sahne.yetenekler.ulti_aktif, "test boyunca ulti sürmeli")
	_dogrula(not sahne.ogretici.aktif(), "ulti sürerken mavi öğretici açılmamalı (ad=%s)" % sahne.ogretici.ad)
	_dogrula(not akis._mavi_ogretici_bekliyor, "ulti sürerken mavi öğretici beklemesi bırakılmalı")
	sahne._mavi_ogretici_baslat()
	_dogrula(not sahne.ogretici.aktif(), "ulti sürerken _mavi_ogretici_baslat öğretici açmamalı")
	sahne.yetenekler.ulti_kalan = 0.05
	sahne._process(0.06)
	_dogrula(sahne._nefes_kalan > 0.0, "ulti bitince nefes başlamalı")
	sahne._mavi_ogretici_baslat()
	_dogrula(not sahne.ogretici.aktif(), "nefeste de mavi öğretici açılmamalı")
	_dogrula(not kayit.ogretici_gorulmus("MAVI_OK"), "atlanan mavi öğretici görülmemiş kalmalı")
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Dikey telefonda yetenek düzeninde seri satırı kartın altına düşer: kart açıkken seri sayacı (ve içindeki
# kılpayı yazısı) gizlenir, kart kapanınca geri gelir.
func ogretici_kartinda_seri_gizli() -> void:
	var yedek := _ogretilmemis_yap(["YAGMUR"])
	if not _kalkan_akisi_kur(2):
		kayit.ogretilen.assign(yedek)
		return
	var hud = sahne.hud
	hud.yerlesimi_uygula(Vector2(720, 1560))
	for i in 12:
		sahne._blok_say()
	await process_frame
	_dogrula(hud.seri_gostergesi.visible, "kart yokken seri sayacı görünmeli")
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	hud.yerlesimi_uygula(Vector2(720, 1560))
	await process_frame
	_dogrula(hud.tanitim.visible, "YAGMUR kartı açılmalı")
	var kart: Rect2 = hud.tanitim_zemini.get_global_rect()
	var seri: Rect2 = hud.seri_gostergesi.get_global_rect()
	_dogrula(not hud.seri_gostergesi.visible or not kart.intersects(seri),
		"kart açıkken seri sayacı kartın üstünde görünmemeli (kart %s, seri %s)" % [kart, seri])
	_kare_ilerlet(Ogretici.ASGARI_KART + 0.05)
	_gec_bas()
	_dogrula(not hud.tanitim.visible and hud.seri_gostergesi.visible, "kart kapanınca seri sayacı geri gelmeli")
	hud.yerlesimi_uygula(hud.size)
	await process_frame
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Spec §6.6 "Geç" hatası: saldırı öğreticisi Geç ile atlanınca bekleyen gerçek saldırı iptal edilmez.
func gec_sonrasi_saldiri_gelir() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	var akis = sahne.uretici.akis
	akis.mavi_ok_acik = false
	akis.saldiri_kur(Saldirilar.bul("PINGPONG"), sahne._zorluk_saniyesi())
	sahne.uretici.saldiri_basladi.emit("PINGPONG")
	_dogrula(sahne.ogretici.ad == "PINGPONG" and sahne.ogretici.asama == Ogretici.Asama.OKUMA, "PINGPONG öğreticisi açılmalı")
	_kare_ilerlet(Ogretici.ASGARI_KART + 0.05)
	_gec_bas()
	_dogrula(not sahne.ogretici.aktif(), "Geç öğreticiyi bitirmeli")
	_dogrula(akis.aktif_ad == "PINGPONG" and akis.asama != SaldiriAkisi.Asama.SERBEST,
		"Geç'ten sonra saldırı iptal edilmemeli (ad=%s, asama=%d)" % [akis.aktif_ad, akis.asama])
	_dogrula(sahne.hud.saldiri_duyurusu.visible, "Geç'ten sonra saldırı adı görünmeli")
	_kare_ilerlet(SaldiriAkisi.KART_SURESI + 0.2, 0.02)
	_dogrula(akis.aktif_ad == "PINGPONG" and akis.asama != SaldiriAkisi.Asama.KART and akis.asama != SaldiriAkisi.Asama.SERBEST,
		"kart süresinden sonra saldırı duyuru/oklarla sürmeli (asama=%d)" % akis.asama)
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)
	await process_frame


# PLAN.md §57 C korunur: DENEME tamamlanarak biten öğreticiden sonra bekleyen saldırı iptal olur.
func kendiliginden_biten_iptal_eder() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	var akis = sahne.uretici.akis
	akis.mavi_ok_acik = false
	akis.saldiri_kur(Saldirilar.bul("YAGMUR"), sahne._zorluk_saniyesi())
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	var sira := await _ogreticileri_bitir()
	_dogrula(sira == ["YAGMUR"] and not sahne.ogretici.gecildi, "YAGMUR öğreticisi kendiliğinden bitmeli: %s" % [sira])
	_dogrula(akis.asama == SaldiriAkisi.Asama.SERBEST and akis.aktif_ad == "",
		"kendiliğinden biten öğreticiden sonra saldırı iptal olmalı (ad=%s, asama=%d)" % [akis.aktif_ad, akis.asama])
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# HALKA öğreticisi kaldırıldı: ana oyunda kalkan takılınca ne o an ne sonraki saldırı kartında HALKA açılır.
func halka_ogreticisi_yok() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL", "KALKAN_DUGME"])
	if not _kalkan_akisi_kur(2):
		kayit.ogretilen.assign(yedek)
		return
	for i in 25:
		sahne._blok_say()
	_tus_bas(KEY_Q)
	_dogrula(sahne.cifte.halka_var, "Q kalkanı takmalı")
	_kare_ilerlet(0.3)
	_dogrula(not sahne.ogretici.aktif(), "kalkan takılınca öğretici açılmamalı (ad=%s)" % sahne.ogretici.ad)
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	_dogrula(sahne.ogretici.ad == "YAGMUR", "halka varken doğrudan YAGMUR öğreticisi açılmalı (ad=%s)" % sahne.ogretici.ad)
	var sira := await _ogreticileri_bitir()
	_dogrula(sira == ["YAGMUR"], "yalnız YAGMUR öğreticisi oynamalı: %s" % [sira])
	_dogrula(not kayit.ogretici_gorulmus("HALKA"), "HALKA kaydedilmemeli")
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)


# Son inceleme: öğretici sahnenin boşalmasını beklerken oyuncu yeteneği kendisi kullanırsa (Q / E) öğretici
# görülmüş sayılır ve bekleme kalkar; yoksa her yeni hak üretimi yeniden durdururdu.
func yetenek_kullanilinca_bekleyen_ogretici_gorulur() -> void:
	var yedek := _ogretilmemis_yap(["KALKAN_DUGME", "ULTI"])
	if not _kalkan_akisi_kur(4):
		kayit.ogretilen.assign(yedek)
		return
	sahne._ana_oyun_akisini_kur(5.0)
	sahne.uretici.akis.mavi_ok_acik = false
	var yoldaki := _ulti_oku(Yon.SOL, 3.0, 30.0)  # Sahne dolu: öğretici açılamaz, bekler.
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne._bekleyen_yetenek_ogretici == "KALKAN_DUGME", "ilk hakta KALKAN_DUGME beklemeli, '%s'" % sahne._bekleyen_yetenek_ogretici)
	_tus_bas(KEY_Q)
	_dogrula(sahne.cifte.halka_var, "beklerken Q kalkanı takmalı")
	_dogrula(kayit.ogretici_gorulmus("KALKAN_DUGME"), "Q ile kullanılan kalkanın öğreticisi görülmüş sayılmalı")
	_dogrula(sahne._bekleyen_yetenek_ogretici == "", "kullanınca bekleme kalkmalı, '%s'" % sahne._bekleyen_yetenek_ogretici)
	_dogrula(not sahne.uretici.akis.uretim_durdu, "kullanınca üretim sürmeli")
	sahne.cifte.halka_var = false  # Halka kırıldı; sonraki 25 blokta yeni hak.
	for i in 25:
		sahne._blok_say()
	_dogrula(sahne.yetenekler.kalkan_hakki, "halka kırılınca 25 blokta yeni hak gelmeli")
	_dogrula(sahne._bekleyen_yetenek_ogretici == "" and not sahne.uretici.akis.uretim_durdu,
		"sonraki hak öğreticiyi yeniden bekletmemeli ('%s')" % sahne._bekleyen_yetenek_ogretici)
	sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK - 1
	sahne._blok_say()
	_dogrula(sahne._bekleyen_yetenek_ogretici == "ULTI", "ulti dolunca ULTI beklemeli, '%s'" % sahne._bekleyen_yetenek_ogretici)
	_tus_bas(KEY_E)
	_dogrula(sahne.yetenekler.ulti_aktif, "beklerken E ultiyi başlatmalı")
	_dogrula(kayit.ogretici_gorulmus("ULTI") and sahne._bekleyen_yetenek_ogretici == "",
		"E ile kullanılan ultinin öğreticisi görülmüş sayılmalı, bekleme kalkmalı")
	yoldaki.queue_free()
	_kalkan_akisi_bitir()
	kayit.ogretilen.assign(yedek)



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
	sahne.bolum_akisi.seviye = 2  # 3. seviye 60. sn hızında: 2. kademeye ilk geçiş.
	sesler.clear()
	sahne._seviye_basladi(2, false, false)
	_dogrula(sesler == ["kademe_am", root.get_node("Ses").cekirdek + "_arka_2"], "kademe atlayınca kademe sesi çalmalı, çekirdek 2. kademeye geçmeli (PLAN.md §21); %s geldi" % [sesler])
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



# Ekran düzeni (PLAN.md §19): Tema.degisti (parlama değişince de yayılır) yeniden çizimi tetikler,
# skor kutusunun rekor rengi temadan gelmeye devam eder.
func _tema_degisince_kutu_yeniden_cizilir() -> void:
	var tema := root.get_node("Tema")
	sahne.oyunu_baslat()
	var sayac := [0]
	var say := func(): sayac[0] += 1
	tema.degisti.connect(say)
	tema.parlama_ayarla(false)
	await process_frame
	_dogrula(sayac[0] == 1, "parlama kapanınca degisti yayılmalı, %d kez yayıldı" % sayac[0])
	_dogrula(tema.efekt("isima") == 0.0, "parlama kapalıyken ışıma 0 olmalı")
	tema.parlama_ayarla(true)
	await process_frame
	tema.degisti.disconnect(say)
	_dogrula(sayac[0] == 2, "parlama açılınca degisti yayılmalı, toplam %d" % sayac[0])
	var rekor_etiketi: Label = sahne.hud.skor_kutusu.rekor_etiketi
	var renk: Color = rekor_etiketi.get_theme_color("font_color")
	_dogrula(renk.is_equal_approx(tema.renk("rekor")), "rekor rengi temadan gelmeli, %s" % renk)


# Bölümde skor kutusu gizli, seviye çizgisi görünür; ana oyuna dönünce tersi.
func _bolumde_kutu_tire() -> void:
	sahne.bolumu_baslat("GIRDAP", 2)  # 3. seviye: 60. sn hızı → 2. kademe.
	_dogrula(root.get_node("Ses").kademe == 2, "bölüm 3. seviyeden başlayınca pad 2. kademede olmalı")
	var kutu = sahne.hud.skor_kutusu
	_dogrula(not kutu.visible, "bölümde skor kutusu gizli olmalı")
	_dogrula(sahne.hud.seviye_cizgisi.visible, "bölümde seviye çizgisi görünmeli")
	_dogrula(sahne.hud.seviye_cizgisi.seviye_sayisi == 7 and sahne.hud.seviye_cizgisi.boss,
		"her saldırıda 7 seviye parçası + boss olmalı")
	sahne.oyunu_baslat()
	_dogrula(not sahne.hud.seviye_cizgisi.visible, "ana oyunda seviye çizgisi gizli olmalı")
	_dogrula(kutu.visible, "ana oyunda skor kutusu görünmeli")


# Hız oku (PLAN.md §19.5): ana oyunda 2. kademenin skoruna ulaşınca 2. kademe ve kademe sesi.
# Zorluk skora bağlı (2026-12-18 §6.1): süre beklemek yerine bir blok eklenir.
func _ana_oyunda_60_snde_kademe_2() -> void:
	sahne.oyunu_baslat(_kademe_skoru(2) - 1)
	var ok = sahne.hud.skor_kutusu.hiz_oku
	_dogrula(not ok.visible, "hız oku ekranda görünmemeli")
	_dogrula(ok.kademe == 1, "2. kademe skorunun bir altında 1. kademe olmalı, %d" % ok.kademe)
	sesler.clear()
	sahne._blok_say()
	await process_frame
	await process_frame
	_dogrula(ok.kademe == 2, "2. kademe skoruna ulaşınca 2. kademe olmalı, %d" % ok.kademe)
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("kademe_")), "kademe atlayınca kademe sesi çalmalı: %s" % [sesler])
	var ses = root.get_node("Ses")
	_dogrula(ses.kademe == 2 and ses.pad_dosyasi().ends_with("_2.ogg"),
		"2. kademede pad sertleşen döngüye geçmeli (PLAN.md §21), %d / %s" % [ses.kademe, ses.pad_dosyasi()])


# Tekrar: ok sessizce yeni koşunun kademesine döner.
func _tekrarda_hiz_oku_sifirlanir() -> void:
	sahne.oyunu_baslat(_kademe_skoru(3))
	var ok = sahne.hud.skor_kutusu.hiz_oku
	_dogrula(ok.kademe == 3, "3. kademe skorundan başlayınca 3. kademe olmalı, %d" % ok.kademe)
	var ses = root.get_node("Ses")
	_dogrula(ses.kademe == 3 and ses.pad_dosyasi().ends_with("_3.ogg"),
		"3. kademe skorundan başlayan koşunun pad'i 3. kademede olmalı, %s" % ses.pad_dosyasi())
	sesler.clear()
	sahne._tekrar()
	_dogrula(ok.kademe == 1, "Tekrar'da 1. kademeye dönmeli, %d" % ok.kademe)
	_dogrula(ses.kademe == 1 and ses.pad_dosyasi().ends_with("/arka_1.ogg"),
		"Tekrar'da pad sakin döngüye dönmeli, %s" % ses.pad_dosyasi())
	_dogrula(not sesler.any(func(ad: String): return ad.begins_with("kademe_")), "Tekrar'da kademe sesi çalmamalı")


# --- Hayalet öğretici (PLAN.md §25) ---

func _hayalet_ilk_saldirida() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.get("hayalet") == null:
		_dogrula(false, "oyun.hayalet yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	var bas_sure: float = sahne.gecen_sure
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	Engine.time_scale = 4.0
	var kare := 0
	while sahne.ogretici.asama == Ogretici.Asama.OKUMA and kare < 600:
		await process_frame
		kare += 1
	Engine.time_scale = 1.0
	await create_timer(0.1).timeout
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.GOSTERIM, "okuma süresi bitince GOSTERIM aşamasına geçmeli, %d" % sahne.ogretici.asama)
	_dogrula(is_equal_approx(sahne.ogretici.hiz_carpani(), 0.0), "gösterimde hız çarpanı 0 olmalı")
	_dogrula(sahne.hayalet.visible, "gösterimde hayalet görünür olmalı")
	_dogrula(sahne.hayalet.get("_katman") != null and sahne.hayalet._katman is CanvasGroup and is_equal_approx(sahne.hayalet._katman.self_modulate.a, sahne.hayalet.HAYALET_ALFA),
		"hayalet katmanı CanvasGroup olmalı ve 0,5 saydam birleştirme yapmalı")
	_dogrula(is_equal_approx(sahne.hayalet.modulate.a, 1.0), "dokunuşların tam parlak olması için hayalet kök alfası 1 olmalı")
	_dogrula(not sahne.kalkan.visible, "gösterimde gerçek kalkan gizli olmalı")
	_dogrula(sahne.oklar.modulate.a < 0.5, "gösterimde gerçek oklar soluk olmalı, %.2f" % sahne.oklar.modulate.a)
	var ok_gordu := false
	var gecen := 0.0
	while gecen < 2.0:
		await process_frame
		gecen += 1.0 / 60.0
		if sahne.hayalet.oklar.get_child_count() > 0:
			ok_gordu = true
			break
	_dogrula(ok_gordu, "2 sn içinde hayalet kapta en az bir ok görünmeli")
	_dogrula(is_equal_approx(sahne.gecen_sure, bas_sure), "gösterim boyunca gecen_sure artmamalı (%.3f → %.3f)" % [bas_sure, sahne.gecen_sure])
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _hayalet_bitince_sira_sende() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.get("hayalet") == null or sahne.hud.get("sira_sende") == null or sahne.hud.get("tanitim") == null:
		_dogrula(false, "oyun.hayalet, hud.sira_sende veya hud.tanitim yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	Engine.time_scale = 4.0
	var deneme_gordu := false
	var deneme_kalkan := false
	var bitti := false
	var kare := 0
	while kare < 2400:
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.DENEME:
			deneme_gordu = true
			if sahne.kalkan.visible:
				deneme_kalkan = true
			var yoldakiler: Array = []
			for o in sahne.hayalet.oklar.get_children():
				if not o.is_queued_for_deletion():
					yoldakiler.append(o)
			var hedef := Demo.kalkan_yonu(yoldakiler)
			if hedef != Yon.YOK:
				sahne._yon_girdisi(hedef)
		if deneme_gordu and sahne.ogretici.asama == Ogretici.Asama.YOK:
			bitti = true
			break
	Engine.time_scale = 1.0
	_dogrula(deneme_gordu and deneme_kalkan, "gösterim bitince DENEME'de gerçek kalkan görünmeli")
	_dogrula(bitti and not sahne.hud.tanitim.visible, "DENEME bitince doğrudan YOK aşamasına geçip tanıtım gizlenmeli")
	_dogrula(kayit.ogretici_gorulmus("YAGMUR"), "tamamlanan öğretici kaydedilmeli")
	_dogrula(is_equal_approx(sahne.ogretici.hiz_carpani(), 1.0), "sonrasında hız çarpanı 1 olmalı")
	_dogrula(sahne.uretici.akis.asama == SaldiriAkisi.Asama.SERBEST, "öğretici bitince bekleyen saldırı iptal olup serbest aralıktan devam etmeli")
	await create_timer(0.4).timeout
	_dogrula(is_equal_approx(sahne.oklar.modulate.a, 1.0), "0,4 sn sonra gerçek oklar tam görünür olmalı, %.2f" % sahne.oklar.modulate.a)
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _hayalette_girdi_kapali() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.get("hayalet") == null:
		_dogrula(false, "oyun.hayalet yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	var bas_yon: int = sahne.kalkan.yon
	sahne._yon_girdisi((bas_yon + 1) % 4)
	_dogrula(sahne.kalkan.yon == bas_yon, "tanıtımda kaydırma gerçek kalkanı çevirmemeli")
	sahne.cifte.hak_ver()
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "tanıtımda çift dokunuş/Boşluk gerçek aynayı açmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _hayalet_kiskac_aynasi() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.get("hayalet") == null:
		_dogrula(false, "oyun.hayalet yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.cifte.hak_ver()
	sahne.uretici.saldiri_basladi.emit("KISKAC")
	Engine.time_scale = 4.0
	var kare := 0
	while sahne.ogretici.asama == Ogretici.Asama.OKUMA and kare < 600:
		await process_frame
		kare += 1
	Engine.time_scale = 1.0
	await create_timer(1.0).timeout
	_dogrula(sahne.hayalet._ayna != null and sahne.hayalet._ayna.acik, "Kıskaç hayaletinde 1 sn sonra hayalet ayna açık olmalı")
	_dogrula(sahne.cifte.hak_var and not sahne.cifte.acik, "hayalet ayna gerçek cifte hakkına dokunmamalı")
	Engine.time_scale = 4.0
	var deneme_gordu := false
	kare = 0
	while kare < 2400:
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.DENEME:
			deneme_gordu = true
			sahne.cifte_kalkan_ac()  # Kıskaç DENEME'de ayna çift dokunuşla açılır (§57 C).
			var yoldakiler: Array = []
			for o in sahne.hayalet.oklar.get_children():
				if not o.is_queued_for_deletion():
					yoldakiler.append(o)
			var hedef := Demo.kalkan_yonu(yoldakiler)
			if hedef != Yon.YOK:
				sahne._yon_girdisi(hedef)
		if sahne.ogretici.asama == Ogretici.Asama.YOK:
			break
	Engine.time_scale = 1.0
	_dogrula(deneme_gordu and sahne.ogretici.asama == Ogretici.Asama.YOK and kayit.ogretici_gorulmus("KISKAC"),
		"Kıskaç DENEME ayna + kalkanla geçilip bitmeli")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _hayalet_menuye_donunce_gorulmez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.get("hayalet") == null:
		_dogrula(false, "oyun.hayalet yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	sahne.ana_menuye_don()
	_dogrula(not kayit.ogretici_gorulmus("YAGMUR"), "öğreticide menüye dönünce saldırı görülmemiş kalmalı")
	_dogrula(not sahne.hayalet.visible, "menüye dönünce hayalet gizlenmeli")
	_dogrula(not sahne.hud.tanitim.visible, "menüye dönünce tanıtım kartı gizlenmeli")
	_dogrula(sahne.kalkan.visible, "menüye dönünce gerçek kalkan görünmeli")
	_dogrula(is_equal_approx(sahne.oklar.modulate.a, 1.0), "menüye dönünce okların alfası 1 olmalı")
	kayit.ogretilen.assign(yedek)


# PLAN.md §26: İlk kez görülen saldırının öğreticisi başlarken alanda hiç ok kalmaz.
func _ogretici_alan_bos() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	Engine.time_scale = 6.0
	var tanitim_gordu := false
	var ok_sayisi := -1
	var kare := 0
	while kare < 2000:
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.OKUMA:
			tanitim_gordu = true
			ok_sayisi = 0
			for ok in sahne.oklar.get_children():
				if not ok.is_queued_for_deletion():
					ok_sayisi += 1
			break
		var yoldakiler: Array = []
		for ok in sahne.oklar.get_children():
			if not ok.is_queued_for_deletion():
				yoldakiler.append(ok)
		var hedef := Demo.kalkan_yonu(yoldakiler)
		if hedef != Yon.YOK:
			sahne.kalkan.cevir(hedef)
	Engine.time_scale = 1.0
	_dogrula(tanitim_gordu, "serbest bölüm sonunda ilk saldırı TANITIM'a geçmeli")
	_dogrula(ok_sayisi == 0, "TANITIM başlarken alanda hiç ok kalmamalı, %d ok var" % ok_sayisi)
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# PLAN.md §57 C: Saldırı kartı OKUMA (2,2 sn) sonra kendiliğinden GOSTERIM'e geçer.
func _tanitim_karti() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.OKUMA, "görülmemiş saldırıda asama OKUMA olmalı, %d" % sahne.ogretici.asama)
	_dogrula(sahne.hud.tanitim.visible, "OKUMA'da hud.tanitim görünür olmalı")
	_dogrula(sahne.hud.tanitim_baslik.text == tr("SALDIRI_YAGMUR"),
		"tanıtım başlığı SALDIRI_YAGMUR olmalı, '%s'" % sahne.hud.tanitim_baslik.text)
	_dogrula(sahne.hud.tanitim_aciklama.text == tr("ACIKLAMA_YAGMUR"),
		"tanıtım açıklaması ACIKLAMA_YAGMUR olmalı, '%s'" % sahne.hud.tanitim_aciklama.text)
	_dogrula(not sahne.hud.saldiri_adi.visible, "öğretici olan saldırıda üstte ayrıca saldırı adı çıkmamalı")
	sahne.cifte.hak_ver()
	sahne.cifte_kalkan_ac()
	_dogrula(not sahne.cifte.acik, "OKUMA'da çift dokunuş aynayı açmamalı")
	Engine.time_scale = 4.0
	var gosterim_gordu := false
	var kare := 0
	while kare < 600:
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.GOSTERIM:
			gosterim_gordu = true
			break
	Engine.time_scale = 1.0
	_dogrula(gosterim_gordu and sahne.hayalet.visible, "okuma süresi bitince GOSTERIM'e geçip hayalet görünmeli")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# PLAN.md §57 C: OKUMA'da "Geç" ilk 0,6 sn etkisizdir; sonrasında saldırı öğreticisinin tamamını atlar.
func _tanitim_suresiz_ve_gec() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	if sahne.hud.get("gec_butonu") == null or sahne.hud.get("tanitim") == null:
		_dogrula(false, "hud.gec_butonu veya hud.tanitim yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("GIRDAP")
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.OKUMA, "OKUMA başlamalı")
	_dogrula(sahne.hud.tanitim.visible and sahne.hud.gec_butonu.visible, "kart ve Geç görünmeli")
	_dogrula(sahne.hud.gec_butonu.disabled, "ilk 0,6 sn'de Geç devre dışı olmalı")
	sahne.hud.gec_butonu.pressed.emit()
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.OKUMA, "ilk 0,6 sn'de Geç aşamayı değiştirmemeli")
	await create_timer(0.7).timeout
	_dogrula(not sahne.hud.gec_butonu.disabled, "0,6 sn sonra Geç etkin olmalı")
	_gec_bas()
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.YOK, "saldırıda Geç tüm öğreticiyi atlamalı, %d" % sahne.ogretici.asama)
	_dogrula(not sahne.hud.gec_butonu.visible and not sahne.hud.tanitim.visible, "atlayınca Geç ve kart gizlenmeli")
	_dogrula(kayit.ogretici_gorulmus("GIRDAP"), "Geç ile atlanan öğretici görülmüş sayılmalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Tasarım §2 anti-hedef: "Geç" tuşu kalkanı çevirmez, ayna kalkanını açmaz (çift dokunuş sayılmaz).
func _gec_tusu_kalkani_cevirmez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	await create_timer(0.7).timeout
	if sahne.hud.get("gec_butonu") == null:
		_dogrula(false, "hud.gec_butonu yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.cifte.hak_ver()
	var bas_yon: int = sahne.kalkan.yon
	var merkez: Vector2 = _pencere_konumu(sahne.hud.gec_butonu, sahne.hud.gec_butonu.size * 0.5)
	await _gercek_dokun(merkez)
	await create_timer(0.1).timeout
	await _gercek_dokun(merkez)
	_dogrula(sahne.kalkan.yon == bas_yon, "Geç tuşuna dokunmak kalkanı çevirmemeli (%d → %d)" % [bas_yon, sahne.kalkan.yon])
	_dogrula(not sahne.cifte.acik, "Geç tuşuna iki dokunuş ayna kalkanını açmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Review Focus 5: kart + görev satırı + Geç, TR ve EN'de dört ekranda da içeride ve çakışmasız.
func _ogretici_kart_tasmaz() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	var eski_dil: String = TranslationServer.get_locale()
	kayit.ogretilen.assign(["TEMEL"])
	for dil: String in ["tr", "en"]:
		TranslationServer.set_locale(dil)
		for ekran: Vector2 in [Vector2(1280, 800), Vector2(800, 1280), Vector2(720, 1600), Vector2(540, 1200)]:
			sahne.oyunu_baslat()
			sahne.hud.yerlesimi_uygula(ekran)
			await process_frame
			var alan := Rect2(Vector2.ZERO, ekran)
			for anahtar: String in ["ACIKLAMA_KISKAC", "ACIKLAMA_MAVI_OK"]:
				for devam_mi: bool in [true, false]:
					var etiket: String = tr("OGRETICI_ETIKET" if devam_mi else "OGRETICI_DENE")
					sahne.hud.tanitim_goster(tr("SALDIRI_KISKAC"), tr(anahtar), etiket, 2, 4, tr("TEMEL_2_GOREV"))
					sahne.hud.gorev_sayaci(2, 4)
					sahne.hud.alt_dugme_goster(devam_mi)
					await process_frame
					await process_frame
					var kart: Rect2 = sahne.hud.tanitim_zemini.get_global_rect()
					var tus: Rect2 = sahne.hud.gec_butonu.get_global_rect()
					var baslik: Rect2 = sahne.hud.tanitim_baslik.get_global_rect()
					var aciklama: Rect2 = sahne.hud.tanitim_aciklama.get_global_rect()
					var gorev: Rect2 = sahne.hud.tanitim_gorev.get_global_rect()
					_dogrula(alan.encloses(kart), "%s/%s/%s: kart ekran içinde olmalı, %s" % [dil, ekran, anahtar, kart])
					_dogrula(alan.encloses(tus), "%s/%s/%s: Geç ekran içinde olmalı, %s" % [dil, ekran, anahtar, tus])
					_dogrula(kart.encloses(baslik) and kart.encloses(aciklama) and kart.encloses(gorev),
						"%s/%s/%s: başlık, açıklama ve görev kart zemininin içinde olmalı" % [dil, ekran, anahtar])
					_dogrula(not tus.intersects(kart), "%s/%s/%s: Geç kartla çakışmamalı" % [dil, ekran, anahtar])
					_dogrula(not tus.intersects(aciklama), "%s/%s/%s: Geç açıklamayla çakışmamalı" % [dil, ekran, anahtar])
	# Cila (§51): dört yön bitince sayaç metni kalkar (yerine ✓ çizilir), yeni öğreticide geri gelir.
	sahne.hud.gorev_sayaci(4, 4)
	_dogrula(sahne.hud.tanitim_gorev_sayac.text == "", "görev tamamlanınca sayaç metni yerine ✓ çizilmeli")
	sahne.hud.gorev_sayaci(0, 4)
	_dogrula(sahne.hud.tanitim_gorev_sayac.text == "0/4", "yeni öğreticide sayaç 0/4'e dönmeli")
	sahne.hud.tanitim_gizle()
	sahne.hud.gec_gizle()
	TranslationServer.set_locale(eski_dil)
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Öğretici yenilemesi §3.5: 720×1559, 1559×720 ve 1280×800 ekranlarda tüm adımlarda kartın alt kenarı
# kalkan çemberinin üst ucunun (merkez.y - kalkan_yaricapi) üstünde kalmalı; alt düğme yeri sabit olmalı.
func _ogretici_tek_duzen_ve_kalkan_ustu() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	for ekran: Vector2 in [Vector2(720, 1559), Vector2(1559, 720), Vector2(1280, 800)]:
		sahne.oyunu_baslat()
		sahne.hud.yerlesimi_uygula(ekran)
		await process_frame
		var arena := Arena.new(ekran)
		var kalkan_ust: float = arena.merkez.y - arena.kalkan_yaricapi
		var ilk_tus_konum := Vector2(-1.0, -1.0)
		var adimlar: Array = [
			[tr("TEMEL_BASLIK"), tr("TEMEL_METIN"), tr("OGRETICI_DENE"), 1, 2, tr("TEMEL_2_GOREV"), false],
			[tr("TEMEL_BASLIK"), tr("TEMEL_METIN"), tr("OGRETICI_DENE"), 2, 2, tr("TEMEL_4_GOREV"), false],
			[tr("SALDIRI_KISKAC"), tr("ACIKLAMA_KISKAC"), tr("OGRETICI_ETIKET"), 1, 3, "", false],
			[tr("SALDIRI_KISKAC"), tr("ACIKLAMA_KISKAC"), tr("OGRETICI_DENE"), 3, 3, tr("CIFT_GOREV"), false],
		]
		for a: Array in adimlar:
			sahne.hud.tanitim_goster(a[0], a[1], a[2], a[3], a[4], a[5])
			if not String(a[5]).is_empty():
				sahne.hud.gorev_sayaci(2, 4)
			sahne.hud.alt_dugme_goster(a[6])
			await process_frame
			await process_frame
			var kart_alt: float = sahne.hud.tanitim_zemini.get_global_rect().end.y
			_dogrula(kart_alt < kalkan_ust,
				"%s adım %d/%d: kart altı (%.1f) kalkan üstünün (%.1f) üstünde olmalı" % [ekran, a[3], a[4], kart_alt, kalkan_ust])
			var tus_konum: Vector2 = sahne.hud.gec_butonu.position
			if ilk_tus_konum.x < 0.0:
				ilk_tus_konum = tus_konum
			else:
				_dogrula(tus_konum.is_equal_approx(ilk_tus_konum),
					"%s adım %d/%d: alt düğme konumu sabit olmalı (%s != %s)" % [ekran, a[3], a[4], tus_konum, ilk_tus_konum])
	sahne.hud.tanitim_gizle()
	sahne.hud.gec_gizle()
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Açık öğreticileri yeni akışla (OKUMA → GOSTERIM → DENEME, bot girdisiyle) sonuna kadar oynatır.
func _ogreticileri_bitir() -> Array:
	var sira: Array = []
	Engine.time_scale = 4.0
	var kare := 0
	while sahne.ogretici.aktif() and kare < 4000:
		var ad: String = sahne.ogretici.ad
		if sira.is_empty() or sira[-1] != ad:
			sira.append(ad)
			_dogrula(sahne.hud.tanitim.visible or sahne.ogretici.asama != Ogretici.Asama.OKUMA,
				"%s kartı görünür olmalı" % ad)
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.DENEME:
			if sahne.ogretici.ad == "KISKAC":
				sahne.cifte_kalkan_ac()
			var yoldakiler: Array = []
			for o in sahne.hayalet.oklar.get_children():
				if not o.is_queued_for_deletion():
					yoldakiler.append(o)
			var hedef := Demo.kalkan_yonu(yoldakiler)
			if hedef != Yon.YOK:
				sahne._yon_girdisi(hedef)
	Engine.time_scale = 1.0
	_dogrula(not sahne.ogretici.aktif(), "öğreticiler bitip YOK aşamasına dönmeli")
	return sira


func _halka_ve_kiskac_hologrami_karismaz() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	sahne.cifte.hak_ver()
	sahne._halkayi_goster()
	sahne.uretici.saldiri_basladi.emit("KISKAC")
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.OKUMA and sahne.ogretici.ad == "KISKAC",
		"halka varken KISKAC ilk kez gelirse KISKAC öğreticisi öncelikli olmalı (ad=%s)" % sahne.ogretici.ad)
	Engine.time_scale = 4.0
	var kare := 0
	var gosterimde_halka_gizli := false
	while sahne.ogretici.aktif() and sahne.ogretici.ad == "KISKAC" and kare < 2400:
		await process_frame
		kare += 1
		if sahne.ogretici.asama == Ogretici.Asama.GOSTERIM and sahne.arena_cizim.halka_gizli:
			gosterimde_halka_gizli = true
		if sahne.ogretici.asama == Ogretici.Asama.DENEME:
			sahne.cifte_kalkan_ac()
			var yoldakiler: Array = []
			for o in sahne.hayalet.oklar.get_children():
				if not o.is_queued_for_deletion():
					yoldakiler.append(o)
			var hedef := Demo.kalkan_yonu(yoldakiler)
			if hedef != Yon.YOK:
				sahne._yon_girdisi(hedef)
	Engine.time_scale = 1.0
	_dogrula(gosterimde_halka_gizli, "KISKAC hologram gösterimi sırasında oyuncunun gerçek tam kalkan halkası gizlenmeli")
	# HALKA öğreticisi kaldırıldı (Yetenekler Görev 9); KISKAC'tan sonra öğretici kalmaz.
	_dogrula(not sahne.ogretici.aktif(),
		"KISKAC'tan sonra HALKA kartı açılmamalı (ad=%s, asama=%d)" % [sahne.ogretici.ad, sahne.ogretici.asama])
	_dogrula(not sahne.arena_cizim.halka_gizli and sahne.kalkan.visible and not sahne.hayalet.visible,
		"öğretici bitince hologram kapanmalı, gerçek kalkan ve halka görünmeli")
	_dogrula(kayit.ogretici_gorulmus("KISKAC") and not kayit.ogretici_gorulmus("HALKA"),
		"KISKAC tamamlanmalı, HALKA kaydedilmemeli")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _ogretici_bir_kez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL", "GIRDAP"])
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
	kayit.ogretilen.assign(["TEMEL"])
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


func _bloklar_ayna_hakki_vermez() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(["TEMEL"])
	sahne.oyunu_baslat()
	for i in 60:
		sahne._blok_say()
	_dogrula(not sahne.cifte.hak_var, "bloklar ayna hakkı vermemeli (%d blokta geldi)" % sahne.skor)
	_dogrula(not kayit.ogretici_gorulmus("AYNA"), "AYNA öğreticisi kaydedilmemeli (PLAN.md §26)")
	_dogrula(not sahne.ogretici.aktif() and not sahne.hayalet.visible, "ayna için öğretici/hayalet çıkmamalı")
	_dogrula(is_equal_approx(sahne.ogretici.hiz_carpani(), 1.0), "oyun durmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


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
	kayit.ogretici_gordu("TEMEL")
	buton.pressed.emit()
	_dogrula(kayit.ogretilen.is_empty(), "Sıfırla öğretilenleri boşaltmalı")
	_dogrula(not kayit.ogretici_gorulmus("TEMEL"), "Sıfırla TEMEL'i de geri getirmeli")
	_dogrula(buton.disabled and buton.text == tr("SIFIRLANDI"), "Sıfırla basınca devre dışı ve 'Sıfırlandı' olmalı")
	sahne.ayarlari_kapat()
	sahne.ayarlari_ac()
	_dogrula(not buton.disabled and buton.text == tr("SIFIRLA"), "Ayarlar yeniden açılınca Sıfırla tekrar etkin olmalı")
	sahne.ayarlari_kapat()
	kayit.ogretilen.assign(yedek)


# PLAN.md §57 A: ilk ana oyunda oklar başlamadan iki adımlı temel öğretici (CEVIR → PRATIK).
func _temel_ogretici_akisi() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	await process_frame
	await process_frame
	_dogrula(sahne.ogretici.ad == "TEMEL", "ilk ana oyunda TEMEL başlamalı, ad='%s'" % sahne.ogretici.ad)
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.CEVIR,
		"TEMEL CEVIR ile başlamalı (%d)" % sahne.ogretici.asama)
	_dogrula(sahne.oklar.get_child_count() == 0, "temel öğreticide alanda ok olmamalı")
	_dogrula(sahne.hud.tanitim_baslik.text == tr("TEMEL_BASLIK"),
		"TEMEL başlığı TEMEL_BASLIK olmalı, '%s'" % sahne.hud.tanitim_baslik.text)
	_dogrula(sahne.hud.tanitim.visible and sahne.hud.tanitim_gorev.visible, "kart ve görev satırı görünmeli")
	_dogrula(sahne.hud.tanitim_gorev.text == tr("TEMEL_2_GOREV"),
		"görev satırı TEMEL_2_GOREV olmalı, '%s'" % sahne.hud.tanitim_gorev.text)
	_dogrula(sahne.hud.tanitim.position.y < sahne.get_viewport_rect().size.y * 0.5, "kart üst kısımda olmalı")
	_dogrula(not sahne.hud.gec_butonu.visible, "TEMEL'de Geç görünmemeli")
	var bas_sure: float = sahne.gecen_sure
	await create_timer(Ogretici.OKUMA_SURESI + 0.15).timeout
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.CEVIR, "okuma sonrası hâlâ CEVIR olmalı")
	_dogrula(sahne.oklar.get_child_count() == 0, "okuma sonrası hâlâ gerçek ok doğmamalı")
	_dogrula(is_equal_approx(sahne.gecen_sure, bas_sure), "öğreticide gecen_sure artmamalı")
	_dogrula(sahne.isaretler.gorunur, "istenen kenar yayı görünmeli")
	_dogrula(sahne.hayalet.parmak_ipucu_aktif(), "hayalet parmak ipucu oynamalı")
	var ilk: int = sahne.ogretici.istenen_yon()
	sahne._yon_girdisi(Yon.HEPSI[(Yon.HEPSI.find(ilk) + 1) % 4])
	_dogrula(not sahne.hud.uyari_acik() and sahne.ogretici.deneme_sayisi() == 0,
		"yanlış yön sessizce yok sayılmalı (uyarı yok, sayaç 0)")
	for i in range(4):
		var yon: int = sahne.ogretici.istenen_yon()
		_dogrula(sahne.isaretler.istenen == yon, "işaret istenen yönü göstermeli")
		sahne._yon_girdisi(yon)
		_dogrula(sahne.kalkan.yon == yon, "kalkan %d yönüne dönmeli, %d" % [yon, sahne.kalkan.yon])
	_dogrula(sahne.ogretici.deneme_yapilan().size() == 4, "dört yön de sayılmalı, %d" % sahne.ogretici.deneme_yapilan().size())
	await create_timer(0.5).timeout
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.PRATIK,
		"dört yön sonra PRATIK gelmeli (%d)" % sahne.ogretici.asama)
	_dogrula(not sahne.isaretler.gorunur, "CEVIR bitince yön işareti kapanmalı")
	_dogrula(not sahne.hayalet.parmak_ipucu_aktif(), "CEVIR bitince parmak ipucu durmalı")
	_dogrula(sahne.hayalet.pratik_aktif() and not sahne.hud.gec_butonu.visible, "pratik oku gelmeli, Geç yok")
	Engine.time_scale = 4.0
	var bekle := 0
	while sahne.ogretici.asama == Ogretici.Asama.PRATIK and bekle < 1200:
		if sahne.hayalet.oklar.get_child_count() > 0:
			sahne._yon_girdisi(sahne.hayalet.oklar.get_child(0).yon)
		await process_frame
		bekle += 1
	Engine.time_scale = 1.0
	_dogrula(not sahne.ogretici.aktif(), "3 pratik oku bloklanınca TEMEL doğrudan bitmeli")
	_dogrula(kayit.ogretici_gorulmus("TEMEL"), "TEMEL görülmüş sayılmalı")
	_dogrula(sahne.durum == Durum.OYUN and is_equal_approx(sahne.ogretici.hiz_carpani(), 1.0), "oyun sürmeli")
	sahne.ana_menuye_don()
	sahne.oyunu_baslat()
	await process_frame
	await process_frame
	_dogrula(not sahne.ogretici.aktif(), "ikinci oyunda TEMEL bir daha çıkmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Tasarım §5.2: yarıda menüye dönülürse TEMEL görülmemiş sayılır.
func _temel_yarida_menu() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	await process_frame
	await process_frame
	_dogrula(sahne.ogretici.ad == "TEMEL", "TEMEL başlamalı")
	sahne.ana_menuye_don()
	_dogrula(not kayit.ogretici_gorulmus("TEMEL"), "yarıda menüye dönünce TEMEL görülmemiş kalmalı")
	kayit.ogretilen.assign(yedek)


# Tasarım §2: temel öğretici yalnızca ana oyunda; bölümde hiç açılmaz.
func _temel_bolumde_yok() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.bolumu_baslat("GIRDAP", 0)
	await process_frame
	await process_frame
	_dogrula(not sahne.ogretici.aktif(), "bölüm modunda TEMEL açılmamalı (ad='%s')" % sahne.ogretici.ad)
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# Tasarım §5.1: duraklat/devam öğreticiyi aynı adımdan sürdürür, yapılan yönler korunur.
func _temel_duraklat_devam() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign([])
	sahne.oyunu_baslat()
	await create_timer(Ogretici.OKUMA_SURESI + 0.15).timeout
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.CEVIR, "CEVIR adımında olmalı")
	sahne._yon_girdisi(sahne.ogretici.istenen_yon())
	sahne._yon_girdisi(sahne.ogretici.istenen_yon())
	sahne.duraklat()
	await create_timer(0.4).timeout
	sahne.devam_et()
	await create_timer(3.0).timeout
	_dogrula(sahne.durum == Durum.OYUN, "geri sayımdan sonra oyun sürmeli, durum %d" % sahne.durum)
	_dogrula(sahne.ogretici.asama == Ogretici.Asama.CEVIR, "devam edince aynı adım sürmeli, %d" % sahne.ogretici.asama)
	_dogrula(sahne.ogretici.deneme_yapilan().size() == 2, "yapılan yönler korunmalı, %d" % sahne.ogretici.deneme_yapilan().size())
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


# PLAN.md §25: Kıskaç her geldiğinde ünlem, kalp ve ayna simgesi eşzamanlı 2 kez yanıp söner.
func _kiskac_uyarisi() -> void:
	var yedek: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretici_gordu("KISKAC")
	kayit.ogretici_gordu("YAGMUR")
	sahne.oyunu_baslat()
	if sahne.arena_cizim.get("uyari") == null:
		_dogrula(false, "arena_cizim.uyari yok")
		sahne.ana_menuye_don()
		kayit.ogretilen.assign(yedek)
		return
	sahne.uretici.saldiri_basladi.emit("KISKAC")
	await create_timer(0.15).timeout
	_dogrula(sahne.arena_cizim.uyari > 0.5, "Kıskaç başında ünlem parlamalı (%.2f)" % sahne.arena_cizim.uyari)
	await create_timer(0.8).timeout
	_dogrula(is_equal_approx(sahne.arena_cizim.uyari, 0.0),
		"0,8 sn sonra uyarı sönmüş olmalı (%.2f)" % sahne.arena_cizim.uyari)
	sahne.uretici.saldiri_basladi.emit("YAGMUR")
	await create_timer(0.15).timeout
	_dogrula(is_equal_approx(sahne.arena_cizim.uyari, 0.0), "başka saldırıda Kıskaç uyarısı çıkmamalı")
	sahne.ana_menuye_don()
	kayit.ogretilen.assign(yedek)


func _siradaki_ok_kademe_renginde() -> void:
	var ok_betik: Script = load("res://scriptler/ok.gd")
	sahne.oyunu_baslat(_kademe_skoru(3))
	var ok_ana = ok_betik.new()
	ok_ana.yon = Yon.SAG
	ok_ana.oran = 0.3
	ok_ana.varis_suresi = 1.6
	sahne.oklar.add_child(ok_ana)
	await process_frame
	await process_frame
	_dogrula(ok_ana.siradaki_mi and ok_ana.hiz_kademesi == 3 and ok_ana.renk_anahtari() == "siradaki_ok_3",
		"3. kademe skorunda sıradaki ok 3. kademe (turuncu) olmalı: %s / %d" % [ok_ana.renk_anahtari(), ok_ana.hiz_kademesi])
	sahne.bolumu_baslat("YAGMUR", 4)  # 5. seviye: 160. sn hızı → 4. kademe.
	var ok_bolum = ok_betik.new()
	ok_bolum.yon = Yon.SOL
	ok_bolum.oran = 0.3
	ok_bolum.varis_suresi = 1.6
	sahne.oklar.add_child(ok_bolum)
	await process_frame
	await process_frame
	_dogrula(ok_bolum.siradaki_mi and ok_bolum.hiz_kademesi == 4 and ok_bolum.renk_anahtari() == "siradaki_ok_4",
		"bölüm 4. kademede sıradaki ok 4. kademe (kırmızı) olmalı: %s / %d" % [ok_bolum.renk_anahtari(), ok_bolum.hiz_kademesi])
	sahne.ana_menuye_don()


func _dikeyde_saldiri_adi_ust_boslukta() -> void:
	var hud = sahne.hud
	var eski_boyut: Vector2 = hud.size
	var dikey := Vector2(1080, 2400)
	hud.yerlesimi_uygula(dikey)
	hud.saldiri_adi_goster("Fırtına")
	var alan: Rect2 = Yerlesim.hud(dikey)["ad_alani"]
	_dogrula(hud.saldiri_duyurusu.ustte_mod and hud.saldiri_duyurusu.visible,
		"dikey telefonda saldırı duyurusu üst modda görünmeli")
	var merkez: Vector2 = hud.saldiri_duyurusu.position + hud.saldiri_adi.position + hud.saldiri_adi.size * 0.5
	_dogrula(alan.has_point(merkez), "dikey saldırı adı üst boşluk bandının içinde olmalı: %s / %s" % [merkez, alan])
	_dogrula(absf(merkez.x - dikey.x * 0.5) < 4.0, "dikey saldırı adı yatayda ortalı olmalı: %s" % merkez.x)
	hud.temizle()
	_dogrula(not hud.saldiri_duyurusu.visible, "temizle() dikey saldırı duyurusunu gizlemeli")
	hud.yerlesimi_uygula(eski_boyut)


func _bolumler_sag_alt_butonlar_ve_guvenli_alan() -> void:
	sahne.bolumler_ekranini_ac()
	var b = sahne.bolumler_ekrani
	b.guvenli_alan_uygula(0.0, 0.0, 0.0, 0.0)
	var ekran: Vector2 = sahne.get_viewport_rect().size
	_dogrula(b.ana_menu_butonu.position.x > ekran.x * 0.5 and b.ana_menu_butonu.position.y > ekran.y * 0.5,
		"Bölümler'de Menü sağ altta olmalı: %s" % b.ana_menu_butonu.position)
	var onceki_x: float = b.ana_menu_butonu.position.x
	var onceki_y: float = b.ana_menu_butonu.position.y
	b.guvenli_alan_uygula(0.0, 20.0, 30.0, 40.0)
	_dogrula(b.ana_menu_butonu.position.x < onceki_x and b.ana_menu_butonu.position.y < onceki_y,
		"güvenli alan Bölümler sağ alt butonunu içeri çekmeli")
	b.guvenli_alan_uygula(0.0, 0.0, 0.0, 0.0)
	sahne.ana_menuye_don()


func _dinamik_bitis_ve_kademeli_blok_sesi() -> void:
	var eski_rekor: int = kayit.rekor
	# 1. Kademe 3'te blok notası nota_<midi>_3 çalmalı.
	sahne.oyunu_baslat(_kademe_skoru(3))
	sesler.clear()
	sahne._blok_say()
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("nota_") and ad.ends_with("_3")),
		"3. kademe skorunda blok sesi 3. kademe notası olmalı: %s" % [sesler])
	# 2. Eski rekor (50) geçilince bitis_rekor çalmalı (eski_rekor Kayit.rekor_dene öncesi okunmalı).
	kayit.rekor = 50
	sahne.skor = 55
	sesler.clear()
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sesler.has("bitis_rekor"), "rekor kırılınca bitis_rekor (Taç) çalmalı: %s" % [sesler])
	# 3. Rekora %80+ (45 / 55) yaklaşınca bitis_yakin çalmalı.
	sahne.oyunu_baslat()
	sahne.skor = 48
	sesler.clear()
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sesler.has("bitis_yakin"), "rekora çok yaklaşınca bitis_yakin (Kıl Payı) çalmalı: %s" % [sesler])
	# 4. Skor < 15 (5) iken bitis_erken çalmalı.
	sahne.oyunu_baslat()
	sahne.skor = 5
	sesler.clear()
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sesler.has("bitis_erken"), "çok başta yanınca bitis_erken (Ufak Takılma) çalmalı: %s" % [sesler])
	kayit.rekor = eski_rekor
	sahne.ana_menuye_don()


func _ucretsiz_devam_kalp_tamiri_ve_hayal_kirikligi() -> void:
	var eski_rekor: int = kayit.rekor
	kayit.rekor = 100
	sahne.oyunu_baslat(_kademe_skoru(3))
	sahne.skor = 95
	sahne.cifte.hak_var = true
	sahne.cifte.ac()
	sahne.cifte.hak_var = true  # Açık ayna kapanırken birikmiş hak korunmalı.
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sahne.bitis_ekrani.visible, "ücretsiz devam öncesi bitiş ekranı açık olmalı")
	sesler.clear()
	sahne.bitis_ekrani.devam_et_istendi.emit()
	_dogrula(not sahne.bitis_ekrani.visible, "ücretsiz devamda bitiş ekranı kapanmalı")
	_dogrula(sahne.kaybetme.tamir_calisiyor, "ücretsiz devamda kalp tamiri başlamalı")
	_dogrula(sahne.durum == Durum.DURAKLADI, "kalp tamiri sırasında durum DURAKLADI olmalı")
	_dogrula(not sahne.cifte.acik and sahne.cifte.hak_var, "devamda açık ayna kapanmalı, birikmiş hak korunmalı")
	_dogrula(sahne.uretici.akis._serbest_kalan < SaldiriAkisi.ILK_SERBEST,
		"3. kademe skorundaki devamda serbest süre 10 sn değil serbest_suresi olmalı: %.2f" % sahne.uretici.akis._serbest_kalan)
	await create_timer(sahne.kaybetme.TAMIR_TOPLAM + 0.15).timeout
	_dogrula(not sahne.kaybetme.tamir_calisiyor, "TAMIR_TOPLAM sonrası tamir bitmeli")
	_dogrula(sahne.arena_cizim.kalp_gorunur and sahne.kalkan.visible, "tamir bitince kalp ve kalkan görünmeli")
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("ayna_ac_")),
		"kalp birleşme anında ayna_ac sesi çalmalı: %s" % [sesler])
	await create_timer(sahne.GERI_SAYIM_ADIMI * 3.0 + 0.25).timeout
	_dogrula(sahne.durum == Durum.OYUN, "geri sayım sonrası oyun devam etmeli, durum %d" % sahne.durum)
	_dogrula(sahne.skor == 95, "devam sonrası skor korunmalı, %d" % sahne.skor)
	# Zorluk skora bağlı (2026-12-18 §6.1): devamda başlangıç skoru ve kademe korunmalı.
	_dogrula(sahne._bas_skor == _kademe_skoru(3) and sahne._zorluk_kademesi() == 3,
		"devam sonrası zorluk korunmalı, bas_skor %d kademe %d" % [sahne._bas_skor, sahne._zorluk_kademesi()])
	# Rekoru geçemeden tekrar ölünce hayal kırıklığı + ciddi normal atmosfer.
	sahne.skor = 98
	sesler.clear()
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sahne.bitis_ekrani.soz.text == tr("SOZ_HAYAL_KIRIKLIGI"),
		"devam sonrası rekor kırılmazsa SOZ_HAYAL_KIRIKLIGI görünmeli, '%s'" % sahne.bitis_ekrani.soz.text)
	_dogrula(sahne.bitis_ekrani.baslik.text == tr("OYUN_BITTI"),
		"hayal kırıklığında başlık OYUN_BITTI olmalı, '%s'" % sahne.bitis_ekrani.baslik.text)
	_dogrula(sahne.bitis_ekrani.tekrar_butonu.text == tr("YENIDEN"),
		"hayal kırıklığında ikinci kez ücretsiz devam verilmemeli: '%s'"
		% sahne.bitis_ekrani.tekrar_butonu.text)
	_dogrula(sesler.has("kaybetme_dongusu"),
		"hayal kırıklığında ciddi kaybetme_dongusu çalmalı: %s" % [sesler])
	# Kalp tamiri yarıda duraklatılırsa kalp ve kalkan temiz geri yüklenmeli.
	sahne.oyunu_baslat(_kademe_skoru(2))
	sahne.skor = 90
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	sahne.bitis_ekrani.devam_et_istendi.emit()
	await create_timer(0.2).timeout
	sahne.duraklat()
	_dogrula(not sahne.kaybetme.tamir_calisiyor, "duraklatınca kalp tamiri durmalı")
	_dogrula(sahne.arena_cizim.kalp_gorunur and sahne.kalkan.visible,
		"tamir sırasında duraklatınca kalp ve kalkan görünür kalmalı")
	_dogrula(sahne.pause_ekrani.visible, "tamir sırasında duraklatınca pause ekranı açılmalı")
	# Devam sonrası rekoru geçince "BİLİYORDUM, YAPABİLECEĞİNİ BİLİYORDUM!" çıkmalı.
	sahne.skor = 120
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.15).timeout
	_dogrula(sahne.bitis_ekrani.soz.text == tr("SOZ_BILIYORDUM"),
		"devam sonrası rekor kırılınca SOZ_BILIYORDUM görünmeli, '%s'" % sahne.bitis_ekrani.soz.text)
	# Ayarlar dil seçeneği anında çeviriyi güncellemeli.
	var onceki_dil: String = kayit.dil
	var onceki_locale: String = TranslationServer.get_locale()
	sahne.ana_menuye_don()
	sahne.ayarlari_ac()
	sahne.ayarlar_ekrani.dil_butonu("en").pressed.emit()
	_dogrula(sahne.ayarlar_ekrani.baslik.text == "Settings",
		"dil EN seçilince Ayarlar başlığı 'Settings' olmalı, '%s'" % sahne.ayarlar_ekrani.baslik.text)
	sahne.ayarlar_ekrani.dil_butonu("tr").pressed.emit()
	_dogrula(sahne.ayarlar_ekrani.baslik.text == "Ayarlar",
		"dil TR seçilince Ayarlar başlığı 'Ayarlar' olmalı, '%s'" % sahne.ayarlar_ekrani.baslik.text)
	# Rekor sıfırlama iki dokunuşlu onay gerektirir.
	kayit.rekor = 75
	sahne.ayarlar_ekrani.goster()
	var rb: Button = sahne.ayarlar_ekrani.rekor_sifirla_butonu()
	_dogrula(not rb.disabled and rb.text == tr("SIFIRLA"), "rekor > 0 iken sıfırla butonu etkin olmalı")
	rb.pressed.emit()
	_dogrula(kayit.rekor == 75 and rb.text == tr("EMIN_MISIN"),
		"ilk dokunuşta rekor silinmemeli, onay istemeli: rekor=%d, metin='%s'" % [kayit.rekor, rb.text])
	rb.pressed.emit()
	_dogrula(kayit.rekor == 0 and rb.disabled and rb.text == tr("SIFIRLANDI"),
		"ikinci dokunuşta rekor 0 olmalı ve buton pasifleşmeli")
	sahne.ayarlari_kapat()
	kayit.dil = onceki_dil
	TranslationServer.set_locale(onceki_locale)
	kayit.rekor = eski_rekor
	sahne.ana_menuye_don()


func _mavi_ok_toplama_ve_blok() -> void:
	var eski_rekor: int = kayit.rekor
	var eski_mavi: int = kayit.mavi_ok
	kayit.rekor = 100
	kayit.mavi_ok = 0
	sahne.oyunu_baslat()
	sahne.uretici.durdur()
	sahne.cifte.halka_var = true
	sahne.kalkan.cevir(Yon.YUKARI)

	# 1. Mavi ok kalkan dışından (SAĞ) kalbe varır -> toplanır, halka kırılmaz, ölüm olmaz.
	var ok_betik: Script = load("res://scriptler/ok.gd")
	var mavi_ok: Node2D = ok_betik.new()
	mavi_ok.mavi = true
	mavi_ok.yon = Yon.SAG
	mavi_ok.oran = Arena.KALP_VARIS_ORANI * 0.8
	mavi_ok.varis_suresi = 1.6
	sahne.oklar.add_child(mavi_ok)
	sahne._process(0.016)
	_dogrula(sahne.durum == Durum.OYUN, "mavi ok kalbe değince oyun bitmemeli")
	_dogrula(sahne.cifte.halka_var, "mavi ok aktif koruma halkasını kırmamalı")
	_dogrula(kayit.mavi_ok == 1, "mavi ok kalbe değince Kayit.mavi_ok 1 olmalı, %d" % kayit.mavi_ok)
	_dogrula(sahne.hud.mavi_bildirim.visible, "mavi ok toplanınca HUD +1 bildirimi görünmeli")
	_dogrula(sahne.skor == 0, "toplanan mavi ok blok skoru sayılmamalı")

	# 2. Mavi ok kalkanla (YUKARI) bloklanır -> toplanmaz, normal blok sayılır.
	var mavi_blok: Node2D = ok_betik.new()
	mavi_blok.mavi = true
	mavi_blok.yon = Yon.YUKARI
	mavi_blok.oran = Arena.KALKAN_VARIS_ORANI * 0.9
	mavi_blok.varis_suresi = 1.6
	sahne.oklar.add_child(mavi_blok)
	sahne._process(0.016)
	_dogrula(kayit.mavi_ok == 1, "bloklanan mavi ok toplanmamalı, stok 1 kalmalı (%d)" % kayit.mavi_ok)
	_dogrula(sahne.skor == 1, "bloklanan mavi ok normal blok gibi skora sayılmalı, %d" % sahne.skor)

	# 3. Önceki saldırı KISKAC olsa bile MAVI_OK öğreticisi bitince Kıskaç uyarısı yakmamalı.
	sahne.uretici.baslat()
	sahne.uretici.akis.aktif_ad = "KISKAC"
	sahne._kiskac_uyarisi_sifirla()
	sahne._mavi_ogretici_baslat()
	sahne.ogretici.ilerle(Ogretici.ASGARI_KART, false)
	sahne._ogretici_gec()
	_dogrula(sahne.kiskac_uyarisi.parlaklik() == 0.0,
		"MAVI_OK öğreticisi bitince önceki KISKAC aktif_ad nedeniyle Kıskaç uyarısı yanmamalı")

	kayit.rekor = eski_rekor
	kayit.mavi_ok = eski_mavi
	sahne.ana_menuye_don()


func _mavi_ok_devam_rekor_ve_ucretsiz_tepki() -> void:
	var eski_rekor: int = kayit.rekor
	var eski_mavi: int = kayit.mavi_ok
	# Ödül çubuğu (PLAN.md §44) yarıda bırakılan koşuyu da ödüllendirir: önce menüye dönüp
	# bakiye/rekor beklentileri sıfırdan kurulur.
	sahne.ana_menuye_don()
	# Senaryo A: Rekor kır (150 > 100), mavi okla devam et, 150'de (0 yeni blok) tekrar öl.
	kayit.rekor = 100
	kayit.mavi_ok = 4
	sahne.oyunu_baslat()
	sahne.skor = 150
	kayit.rekor_dene(150)
	var b1: Dictionary = sahne._bitis_hazirla()
	_dogrula(b1["tur"] == "rekor" and int(b1["mavi_devam_maliyet"]) == 1,
		"ilk ölüm rekor ve mavi maliyet 1 olmalı: %s" % [b1])
	sahne.durum_degistir(Durum.BITTI)
	sahne._mavi_okla_devam_et()
	_dogrula(kayit.mavi_ok == 3, "ilk mavi devam 1 ok harcamalı, kalan %d" % kayit.mavi_ok)
	var b2: Dictionary = sahne._bitis_hazirla()
	_dogrula(b2["tur"] == "rekor" and int(b2["eski_rekor"]) == 100,
		"rekor kırıp devam sonrası 0 yeni blokta bile tur 'rekor' ve eski_rekor 100 kalmalı: %s" % [b2])
	_dogrula(int(b2["mavi_devam_maliyet"]) == 2,
		"2. mavi devam maliyeti 2 olmalı: %s" % [b2])

	# Senaryo B: Ücretsiz devam -> ölümde tek seferlik tepki + mavi devam x1 -> tekrar ölümde tepki tekrarlanmaz.
	sahne.ana_menuye_don()
	kayit.rekor = 200
	kayit.mavi_ok = 3
	sahne.oyunu_baslat()
	sahne.skor = 190
	sahne.durum_degistir(Durum.BITTI)
	sahne._ucretsiz_devam_et()
	var u1: Dictionary = sahne._bitis_hazirla()
	_dogrula(u1["anahtar"] == BitisSozleri.HAYAL_KIRIKLIGI_ANAHTARI,
		"ücretsiz devam sonrası hayal kırıklığı tepkisi çıkmalı: %s" % [u1])
	_dogrula(int(u1["mavi_devam_maliyet"]) == 1,
		"ücretsiz devam sonrası mavi ok devam maliyeti 1'den başlamalı: %s" % [u1])
	sahne.durum_degistir(Durum.BITTI)
	sahne._mavi_okla_devam_et()
	_dogrula(kayit.mavi_ok == 2, "ücretsiz devam sonrası mavi devam 1 ok harcamalı")
	var u2: Dictionary = sahne._bitis_hazirla()
	_dogrula(u2["anahtar"] != BitisSozleri.HAYAL_KIRIKLIGI_ANAHTARI and u2["anahtar"] != BitisSozleri.BILIYORDUM_ANAHTARI,
		"mavi ok devamı sonrası ücretsiz devam tepkisi tekrarlanmamalı: %s" % [u2])
	_dogrula(not bool(u2["ucretsiz_devam"]), "devam edilen koşuda yeniden ücretsiz devam çıkmamalı")
	_dogrula(int(u2["mavi_devam_maliyet"]) == 2, "sonraki mavi devam maliyeti 2 olmalı: %s" % [u2])

	kayit.rekor = eski_rekor
	kayit.mavi_ok = eski_mavi
	sahne.ana_menuye_don()


func _pingpong_blok_sesi_duyuru_ile_ayni() -> void:
	sahne.oyunu_baslat()
	sahne.uretici.durdur()
	sahne.kalkan.cevir(Yon.SAG)
	var ok_betik: Script = load("res://scriptler/ok.gd")
	var ok_ping: Node2D = ok_betik.new()
	if not ("pingpong_ses" in ok_ping):
		_dogrula(false, "Ok.pingpong_ses alanı yok")
		ok_ping.free()
		sahne.ana_menuye_don()
		return
	ok_ping.yon = Yon.SAG
	ok_ping.oran = Arena.KALKAN_VARIS_ORANI * 0.9
	ok_ping.varis_suresi = 1.6
	ok_ping.pingpong_ses = "ping"
	sahne.oklar.add_child(ok_ping)
	sesler.clear()
	sahne._process(0.016)
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("ping_")),
		"Ping-Pong 'ping' oku bloklanınca ping sesi çalmalı: %s" % [sesler])

	sahne.kalkan.cevir(Yon.SOL)
	var ok_pong: Node2D = ok_betik.new()
	ok_pong.yon = Yon.SOL
	ok_pong.oran = Arena.KALKAN_VARIS_ORANI * 0.9
	ok_pong.varis_suresi = 1.6
	ok_pong.pingpong_ses = "pong"
	sahne.oklar.add_child(ok_pong)
	sesler.clear()
	sahne._process(0.016)
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("pong_")),
		"Ping-Pong 'pong' oku bloklanınca pong sesi çalmalı: %s" % [sesler])
	sahne.ana_menuye_don()


# Skinler: kartlar dokunmaya uygun büyüklükte, Geri sağ altta; Skinler/Ayarlar açıkken menü düğmeleri gizli.
func _skinler_yerlesimi() -> void:
	var skin = sahne.skinler_ekrani
	for ekran in [Vector2(540.0, 1200.0), Vector2(1280.0, 800.0)]:
		skin.yerlesimi_uygula(ekran)
		skin.goster()
		skin.yerlesimi_uygula(ekran)
		await process_frame
		await process_frame
		var kisa: float = minf(ekran.x, ekran.y)
		for kat in ["cekirdek", "kalkan", "ok"]:
			skin.sekme_sec(kat)
			await process_frame
			await process_frame
			for sk: String in skin.SEKMELER:
				var sekme_boy: float = skin._sekme_butonlari[sk].size.y
				_dogrula(sekme_boy >= kisa * skin.DOKUNMA_HEDEFI - 0.5,
					"%s %s sekme butonu dokunma hedefinden küçük: %f < %f" % [ekran, sk, sekme_boy, kisa * skin.DOKUNMA_HEDEFI])
			var en_kucuk := INF
			for ad in skin._aktif_liste():
				var kart: Button = skin.kart_butonu(ad)
				en_kucuk = minf(en_kucuk, minf(kart.size.x, kart.size.y))
			_dogrula(en_kucuk >= kisa * skin.DOKUNMA_HEDEFI,
				"%s %s kartları dokunma hedefinden küçük: %f < %f" % [ekran, kat, en_kucuk, kisa * skin.DOKUNMA_HEDEFI])
		# Geri butonu pencerenin sağ alt köşesindedir (uzun telefonda pencere daraldığı için ekranın değil).
		var gr: Rect2 = skin.geri_butonu.get_global_rect()
		var pencere: Rect2 = skin.sutun.get_global_rect()
		var gr_merkez: Vector2 = gr.get_center()
		_dogrula(gr_merkez.x >= pencere.position.x + pencere.size.x * 0.5
				and gr_merkez.y >= pencere.position.y + pencere.size.y * 0.5
				and pencere.encloses(gr),
			"%s Geri butonu pencerenin sağ altında olmalı: %s (pencere %s)" % [ekran, gr, pencere])
		skin.gizle()

	sahne.ana_menuye_don()
	var yatay_menu: bool = sahne.ana_menu.sutun.visible
	var gorunen := func() -> bool:
		return sahne.ana_menu.sutun.visible or sahne.ana_menu.dikey.visible
	_dogrula(gorunen.call(), "ana menüde düğmeler görünmeli")
	sahne.skinleri_ac()
	_dogrula(not sahne.ana_menu.sutun.visible and not sahne.ana_menu.dikey.visible,
		"Skinler açıkken menü düğmeleri gizli olmalı")
	_dogrula(sahne.ana_menu._dugmeler_gizli, "Skinler açıkken menü düğmeleri gizli ve neon ışıma atlanmalı")
	sahne.skinleri_kapat()
	_dogrula(not sahne.ana_menu._dugmeler_gizli, "Skinler kapanınca menü düğmeleri gizli kalmamalı")
	_dogrula(gorunen.call() and sahne.ana_menu.sutun.visible == yatay_menu, "Skinler kapanınca menü düğmeleri geri gelmeli")
	sahne.ayarlari_ac()
	_dogrula(not sahne.ana_menu.sutun.visible and not sahne.ana_menu.dikey.visible,
		"Ayarlar açıkken menü düğmeleri gizli olmalı")
	sahne.ayarlari_kapat()
	_dogrula(gorunen.call(), "Ayarlar kapanınca menü düğmeleri geri gelmeli")
	sahne.ana_menuye_don()


# Kare sınırı nedeniyle tutmayı küçük adımlarla ilerletir.
func _skin_tut(sure: float) -> void:
	var kalan: float = sure
	while kalan > 0.0:
		var adim: float = minf(kalan, sahne.skinler_ekrani.AZAMI_KARE_SURESI)
		sahne.skinler_ekrani.tutma_ilerle(adim)
		kalan -= adim


func _skinler_ekrani_ve_secim() -> void:
	var eski_skin: String = kayit.skin
	var eski_kalkan: String = kayit.kalkan_skin
	var eski_ok: String = kayit.ok_skin
	var eski_mavi: int = kayit.mavi_ok
	var eski_acik_c: Array[String] = kayit.acik_skinler.duplicate()
	var eski_acik_k: Array[String] = kayit.acik_kalkanlar.duplicate()
	var eski_acik_o: Array[String] = kayit.acik_oklar.duplicate()
	kayit.acik_skinler.assign(["kristal"])
	kayit.acik_kalkanlar.assign(["kalp"])
	kayit.acik_oklar.assign(["kalp"])
	kayit.skin = "kristal"
	kayit.kalkan_skin = "kalp"
	kayit.ok_skin = "kalp"
	kayit.mavi_ok = 120

	sahne.ana_menuye_don()
	_dogrula(sahne.skinler_ekrani != null and not sahne.skinler_ekrani.visible,
		"ana menüde Skinler ekranı başlangıçta gizli olmalı")
	sahne.ana_menu.magaza_butonu.pressed.emit()
	_dogrula(sahne.skinler_ekrani.visible, "Skinler butonuna basınca Skinler ekranı açılmalı")
	sahne.gecisi_baslat()
	_dogrula(not sahne._geciste, "Skinler açıkken kaydırma/geçiş oyunu başlatmamalı")
	# Basılı tutarak 'kalp' çekirdek (15 ok), 'alev' kalkan (12 ok), 'su' ok (30 ok) açılır ve takılır.
	sahne.skinler_ekrani.sekme_sec("cekirdek")
	sahne.skinler_ekrani.dokunus_basladi("kalp")
	_skin_tut(sahne.skinler_ekrani.SATIN_ALMA_TUTMA + 0.1)
	sahne.skinler_ekrani.sekme_sec("kalkan")
	sahne.skinler_ekrani.dokunus_basladi("alev")
	_skin_tut(sahne.skinler_ekrani.SATIN_ALMA_TUTMA + 0.1)
	sahne.skinler_ekrani.sekme_sec("ok")
	sahne.skinler_ekrani.dokunus_basladi("su")
	_skin_tut(sahne.skinler_ekrani.SATIN_ALMA_TUTMA + 0.1)
	_dogrula(kayit.mavi_ok == 63, "15+12+30=57 mavi ok harcanıp 63 kalmalı, %d" % kayit.mavi_ok)
	_dogrula(sahne.arena_cizim.skin == "kalp" and sahne.kalkan.skin == "alev" and kayit.ok_skin == "su",
		"satın alınan skinler anında sahneye uygulanmalı (%s / %s / %s)" % [sahne.arena_cizim.skin, sahne.kalkan.skin, kayit.ok_skin])
	sahne._geri_tusu()
	_dogrula(not sahne.skinler_ekrani.visible and sahne.durum == Durum.MENU,
		"geri tuşu Skinler ekranını kapatıp ana menüde bırakmalı")
	sahne.oyunu_baslat()
	sahne._kaybetmeyi_baslat()
	_dogrula(sahne.kaybetme.skin == "kalp", "kaybetme animasyonu seçili skini ('kalp') almalı, '%s'" % sahne.kaybetme.skin)

	kayit.skin = eski_skin
	kayit.kalkan_skin = eski_kalkan
	kayit.ok_skin = eski_ok
	kayit.mavi_ok = eski_mavi
	kayit.acik_skinler.assign(eski_acik_c)
	kayit.acik_kalkanlar.assign(eski_acik_k)
	kayit.acik_oklar.assign(eski_acik_o)
	sahne._skinleri_uygula()
	sahne.ana_menuye_don()


# Gerçek girdi: kart üstünde basıp sürüklemek satın almaz ve kaydırır; kısa dokunuş yalnızca dinletir.
func _skinler_gercek_dokunus() -> void:
	var ses = root.get_node("Ses")
	var eski_mavi: int = kayit.mavi_ok
	var eski_ok: String = kayit.ok_skin
	var eski_acik_o: Array[String] = kayit.acik_oklar.duplicate()
	kayit.acik_oklar.assign(["kalp"])
	kayit.ok_skin = "kalp"
	kayit.mavi_ok = 20
	var ekran: Vector2 = Vector2(540.0, 1200.0)  # Dikey telefon: 2 sütun, 12 ok kartı kesin taşar.
	sahne.ana_menuye_don()
	sahne.skinler_ekrani.yerlesimi_uygula(ekran)
	sahne.skinleri_ac()
	sahne.skinler_ekrani.yerlesimi_uygula(ekran)
	sahne.skinler_ekrani.sekme_sec("ok")
	await process_frame
	await process_frame
	var skin = sahne.skinler_ekrani
	var kisa: float = minf(ekran.x, ekran.y)
	_dogrula(skin.izgara.get_combined_minimum_size().y > skin.kaydirma.size.y + kisa * 0.2,
		"test düzeni taşmalı (içerik %f, görünen %f)" % [skin.izgara.get_combined_minimum_size().y, skin.kaydirma.size.y])
	var merkez: Vector2 = _pencere_konumu(skin.kart_butonu("su"), skin.kart_butonu("su").size * 0.5)
	# (a) Bas, kısa kenarın %15'i kadar yukarı sürükle: tutma hemen iptal, sonra gerçek süre beklenir.
	var kaydirma_once: int = skin.kaydirma.scroll_vertical
	var basma := InputEventScreenTouch.new()
	basma.index = 0
	basma.pressed = true
	basma.position = merkez
	Input.parse_input_event(basma)
	await process_frame
	var adim := Vector2(0.0, -kisa * 0.05) * root.get_final_transform().get_scale().x
	var yer_ham: Vector2 = merkez
	for i in 3:  # Toplam %15; ilk adım sürükleme eşiğini aşar, sonrakiler kaydırır.
		yer_ham += adim
		var surukle := InputEventScreenDrag.new()
		surukle.index = 0
		surukle.position = yer_ham
		surukle.relative = adim
		surukle.velocity = Vector2(0.0, -kisa * 0.3)
		Input.parse_input_event(surukle)
		await process_frame
	_dogrula(skin.tutma_orani("su") == 0.0 and skin._tutulan == "",
		"sürükleme tutmayı hemen iptal etmeli (oran %f)" % skin.tutma_orani("su"))
	var bitis: int = Time.get_ticks_msec() + int(skin.SATIN_ALMA_TUTMA * 1000.0) + 300
	while Time.get_ticks_msec() < bitis:  # Gerçek süre (başsız karelerin toplamı yetmeyebilir).
		await process_frame
	var birak := InputEventScreenTouch.new()
	birak.index = 0
	birak.pressed = false
	birak.position = yer_ham
	Input.parse_input_event(birak)
	await process_frame
	await process_frame
	_dogrula(kayit.mavi_ok == 20 and not kayit.skin_acik("ok", "su"),
		"basıp sürüklemek satın almamalı (mavi=%d)" % kayit.mavi_ok)
	_dogrula(skin.kaydirma.scroll_vertical > kaydirma_once,
		"sürükleme listeyi kaydırmalı (%d -> %d)" % [kaydirma_once, skin.kaydirma.scroll_vertical])
	# (b) Kısa dokunuş: ok sesi çalar, satın almaz.
	merkez = _pencere_konumu(skin.kart_butonu("su"), skin.kart_butonu("su").size * 0.5)
	sesler.clear()
	basma.position = merkez
	Input.parse_input_event(basma)
	await process_frame
	birak.position = merkez
	Input.parse_input_event(birak)
	await process_frame
	await process_frame
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("ok_su_")) and ses.son_dosya().contains("su"),
		"kısa dokunuş su okunun notasını çalmalı: %s" % [sesler])
	_dogrula(kayit.mavi_ok == 20 and not kayit.skin_acik("ok", "su"), "kısa dokunuş satın almamalı (mavi=%d)" % kayit.mavi_ok)

	kayit.mavi_ok = eski_mavi
	kayit.ok_skin = eski_ok
	kayit.acik_oklar.assign(eski_acik_o)
	sahne._skinleri_uygula()
	sahne.ana_menuye_don()


# Gerçek girdi: sekmeye dokunarak sekme değiştirdikten sonra liste hâlâ sürüklenerek kayar.
func _skinler_sekme_sonrasi_kaydirma() -> void:
	var ekran: Vector2 = Vector2(540.0, 1200.0)
	sahne.ana_menuye_don()
	sahne.skinler_ekrani.yerlesimi_uygula(ekran)
	sahne.skinleri_ac()
	sahne.skinler_ekrani.yerlesimi_uygula(ekran)
	await process_frame
	await process_frame
	var skin = sahne.skinler_ekrani
	for kat: String in ["ok", "cekirdek", "ok"]:
		var sb: Button = skin._sekme_butonlari[kat]
		await _gercek_dokun(_pencere_konumu(sb, sb.size * 0.5))
		await process_frame
		await process_frame
		_dogrula(skin._sekme == kat, "sekmeye dokunmak sekmeyi seçmeli (%s, şu an %s)" % [kat, skin._sekme])
		if skin.izgara.get_combined_minimum_size().y <= skin.kaydirma.size.y + 10.0:
			continue
		skin._kaydirma.konum = 0.0
		skin.kaydirma.scroll_vertical = 0
		await process_frame
		var once: int = skin.kaydirma.scroll_vertical
		var bas: Vector2 = _pencere_konumu(skin.kaydirma, skin.kaydirma.size * Vector2(0.5, 0.8))
		await _gercek_surukle(bas, Vector2(0.0, -minf(ekran.x, ekran.y) * 0.3) * root.get_final_transform().get_scale().x)
		_dogrula(skin.kaydirma.scroll_vertical > once,
			"%s sekmesine dokunduktan sonra liste kaymalı (%d -> %d, parmak %d)" % [kat, once, skin.kaydirma.scroll_vertical, skin._parmak])
	sahne.ana_menuye_don()


func _gercek_dokun(konum: Vector2) -> void:
	var o := InputEventScreenTouch.new()
	o.index = 0
	o.pressed = true
	o.position = konum
	Input.parse_input_event(o)
	await process_frame
	var b := InputEventScreenTouch.new()
	b.index = 0
	b.pressed = false
	b.position = konum
	Input.parse_input_event(b)
	await process_frame


func _gercek_surukle(bas: Vector2, toplam: Vector2) -> void:
	var o := InputEventScreenTouch.new()
	o.index = 0
	o.pressed = true
	o.position = bas
	Input.parse_input_event(o)
	await process_frame
	var yer: Vector2 = bas
	for i in 6:
		yer += toplam / 6.0
		var s := InputEventScreenDrag.new()
		s.index = 0
		s.position = yer
		s.relative = toplam / 6.0
		s.velocity = Vector2.ZERO
		Input.parse_input_event(s)
		await process_frame
	var b := InputEventScreenTouch.new()
	b.index = 0
	b.pressed = false
	b.position = yer
	Input.parse_input_event(b)
	await process_frame
	await process_frame


# Denetimin yerel noktasını Input.parse_input_event'in beklediği pencere konumuna çevirir.
func _pencere_konumu(kontrol: Control, yerel: Vector2) -> Vector2:
	return root.get_final_transform() * (kontrol.get_global_transform_with_canvas() * yerel)


# Mağazada dinleme: bakiye yetmese de kilitli çekirdek/ok dinletilir, kapanınca kayıtlıya dönülür.
func _skinler_ses_onizleme_ve_geri_donus() -> void:
	var ses = root.get_node("Ses")
	var eski_skin: String = kayit.skin
	var eski_ok: String = kayit.ok_skin
	var eski_mavi: int = kayit.mavi_ok
	var eski_acik_c: Array[String] = kayit.acik_skinler.duplicate()
	var eski_acik_o: Array[String] = kayit.acik_oklar.duplicate()
	kayit.acik_skinler.assign(["kristal"])
	kayit.acik_oklar.assign(["kalp"])
	kayit.skin = "kristal"
	kayit.ok_skin = "kalp"
	kayit.mavi_ok = 0
	sahne.ana_menuye_don()
	sahne.ana_menu.magaza_butonu.pressed.emit()
	sahne.skinler_ekrani.sekme_sec("cekirdek")  # Sekme bir önceki açılıştan kalır; çekirdek sekmesini zorla.
	_dogrula(is_equal_approx(ses.pad_seviyesi(), db_to_linear(ses.MAGAZA_CEKIRDEK_DB)), "Skinler çekirdek sekmesinde müzik net dinlenmeli")
	sahne.skinler_ekrani.dokunus_basladi("nova")
	sahne.skinler_ekrani.dokunus_bitti()
	_dogrula(ses.cekirdek == "nova" and not kayit.skin_acik("cekirdek", "nova"), "bakiyesi yetmeyen kilitli çekirdeğin müziği dinletilmeli, açılmamalı")
	sahne.skinler_ekrani.sekme_sec("ok")
	_dogrula(ses.cekirdek == "kristal" and is_equal_approx(ses.pad_seviyesi(), db_to_linear(ses.MAGAZA_OK_DB)),
		"sekme değişince kayıtlı çekirdeğe dönülüp ok seviyesi gelmeli")
	sesler.clear()
	sahne.skinler_ekrani.dokunus_basladi("su")
	sahne.skinler_ekrani.dokunus_bitti()
	_dogrula(sesler.any(func(ad: String): return ad.begins_with("ok_su_")) and ses.ok_skin == "kalp",
		"kilitli ve alınamayan okun sesi dinletilmeli, seçili ok değişmemeli: %s" % [sesler])
	sahne.skinler_ekrani.sekme_sec("cekirdek")
	sahne.skinler_ekrani.dokunus_basladi("hilal")
	sahne.skinler_ekrani.dokunus_bitti()
	sahne._geri_tusu()
	_dogrula(ses.cekirdek == "kristal" and is_equal_approx(ses.pad_seviyesi(), db_to_linear(ses.MENU_PAD_DB)),
		"Skinler kapanınca kayıtlı çekirdek ve menü seviyesi dönmeli")

	kayit.skin = eski_skin
	kayit.ok_skin = eski_ok
	kayit.mavi_ok = eski_mavi
	kayit.acik_skinler.assign(eski_acik_c)
	kayit.acik_oklar.assign(eski_acik_o)
	sahne._skinleri_uygula()
	sahne.ana_menuye_don()


# --- Görevler ve başarımlar (PLAN.md §41) ---

# Kıskaç'ta çift dokunuş ayna kalkanını açar.
func _kiskacta_cift_dokunus_ayna() -> void:
	var eski_ogretilen: Array[String] = kayit.ogretilen.duplicate()
	kayit.ogretilen.assign(Saldirilar.SIRA + ["TEMEL", "MAVI_OK", "AYNA", "KALKAN_DUGME", "YUK", "ULTI"])
	sahne.oyunu_baslat()
	sahne.uretici.akis.aktif_ad = "KISKAC"
	sahne.cifte.hak_var = true
	sahne.cifte_kalkan_ac()
	_dogrula(sahne.cifte.acik, "Kıskaç'ta çift dokunuş ayna kalkanını açmalı")
	kayit.ogretilen.assign(eski_ogretilen)
	sahne.ana_menuye_don()
	await process_frame


# Her görev testi kendi sayaç tabanını kurar (sıra bağımsız).
func _gorev_sayaclarini_sifirla() -> void:
	kayit.gorev_sayaclari.clear()
	kayit.toplanan_gorevler.clear()
	sahne.hud.gorev_bildirimlerini_temizle()


# Ana oyunda bloklarla tek oyun skoru sayacı artar; eşik geçilince HUD bildirim gösterir.
func _gorev_skor_sayaci() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	for i in 250:
		sahne._blok_say()
	_dogrula(kayit.sayac("skor_tek") >= 250, "250 blokta skor_tek en az 250 olmalı, %d" % kayit.sayac("skor_tek"))
	_dogrula(sahne.hud.gorev_gosterilen == "GOREV_SKOR_1" or sahne.hud.gorev_kuyrugu.has("GOREV_SKOR_1"),
		"HUD GOREV_SKOR_1 bildirmeli: gösterilen '%s', kuyruk %s" % [sahne.hud.gorev_gosterilen, sahne.hud.gorev_kuyrugu])
	sahne.ana_menuye_don()


# Seri görevi (§48 B): 2. kademede kaçırmadan 20 blok → GOREV_SERI_1 biter; 1. kademede seri sayılmaz.
func _gorev_seri_sayaci() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	for i in 25:
		sahne._blok_say()
	_dogrula(kayit.sayac("seri_tek") == 0, "1. kademede seri sayılmamalı, %d" % kayit.sayac("seri_tek"))
	sahne.oyunu_baslat(_kademe_skoru(2))  # 2. kademenin başladığı skor.
	for i in 20:
		sahne._blok_say()
	_dogrula(kayit.sayac("seri_tek") == 20, "20 blokta seri_tek 20 olmalı, %d" % kayit.sayac("seri_tek"))
	_dogrula(sahne._kosuda_bitenler.has("GOREV_SERI_1"), "GOREV_SERI_1 bitmeli: %s" % [sahne._kosuda_bitenler])
	sahne.ana_menuye_don()


# Test modunda bölüm zaferi başarım saymaz; normal zafer 1 yapar ve eski +5 ödül kalkmıştır.
func _gorev_boss_sayaci() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.bolumler_ekrani.test_modu = true
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.1).timeout
	sahne._zafer()
	await process_frame
	_dogrula(kayit.sayac("boss_PINGPONG") == 0, "test modunda boss başarımı sayılmamalı, %d" % kayit.sayac("boss_PINGPONG"))
	sahne.ana_menuye_don()
	sahne.bolumler_ekrani.test_modu = false
	var mavi: int = kayit.mavi_ok
	sahne.bolumu_baslat("PINGPONG", 7)
	await create_timer(0.1).timeout
	sahne._zafer()
	await process_frame
	_dogrula(kayit.sayac("boss_PINGPONG") == 1, "normal zafer boss başarımını 1 yapmalı, %d" % kayit.sayac("boss_PINGPONG"))
	_dogrula(kayit.mavi_ok == mavi, "boss zaferi mavi ok vermemeli (%d → %d)" % [mavi, kayit.mavi_ok])
	sahne.ana_menuye_don()


# Ana oyunda ilk okta ölmek gizli görevi (GOREV_ILK_OK) tamamlar.
func _gorev_ilk_okta_olum() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	sahne.skor = 0
	sahne.oyunu_bitir()
	_dogrula(kayit.sayac("ilk_ok_olum") == 1, "skor 0'ken ölüm ilk_ok_olum'u 1 yapmalı, %d" % kayit.sayac("ilk_ok_olum"))
	sahne.ana_menuye_don()


# Bölümler'in test bayrağı açıkken ana oyun normal sayılır (inceleme odağı 3).
func _gorev_test_modu_ana_oyunu_etkilemez() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.bolumler_ekrani.test_modu = true
	sahne.oyunu_baslat()
	for i in 10:
		sahne._blok_say()
	_dogrula(kayit.sayac("skor_tek") >= 10, "test bayrağı açıkken ana oyunda skor sayılmalı, %d" % kayit.sayac("skor_tek"))
	# Bölümler'in test modunda "seviye geç" görevi de artmaz (inceleme odağı 3).
	sahne.bolum_adi = "YAGMUR"
	sahne._bolum_baslangic_seviye = 0
	sahne.seviye_gorevini_say(1)
	_dogrula(kayit.sayac("bolum_seviye") == 0, "test modunda seviye görevi sayılmamalı, %d" % kayit.sayac("bolum_seviye"))
	sahne.bolum_adi = ""
	sahne.bolumler_ekrani.test_modu = false
	sahne.ana_menuye_don()


# Bildirim şeridi ince ve dokunulmaz; gerçek cihaz boyutlarında arena çemberine girmez (adillik, odak 6).
func _gorev_bildirim_seridi() -> void:
	Engine.time_scale = 1.0  # Önceki senaryolardan hızlandırma kalmış olabilir; bu adım gerçek zamanı ölçer.
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	await process_frame
	var serit: Control = sahne.hud.gorev_bildirim
	if serit == null:
		_dogrula(false, "hud.gorev_bildirim yok")
		sahne.ana_menuye_don()
		return
	_dogrula(serit.mouse_filter == Control.MOUSE_FILTER_IGNORE, "şerit dokunuşu yememeli (mouse_filter IGNORE)")
	var metin_gorundu := false
	for ekran: Vector2 in [Vector2(1280, 800), Vector2(540, 1200), Vector2(800, 1280)]:
		sahne.hud.yerlesimi_uygula(ekran)
		sahne.hud.gorev_bildirimlerini_temizle()
		sahne.hud.gorev_bildirimi("GOREV_SKOR_1")
		await process_frame
		var s: float = minf(ekran.x, ekran.y)
		var kutu := Rect2(serit.position, serit.size)
		var yaricap: float = Arena.DOGMA_ORANI * s
		var daire := Rect2(ekran * 0.5 - Vector2.ONE * yaricap, Vector2.ONE * yaricap * 2.0)
		_dogrula(serit.visible and kutu.size.y > 0.0, "%s: bildirim şeridi görünmeli, kutu %s" % [ekran, kutu])
		_dogrula(kutu.size.y <= 0.11 * s, "%s: şerit ince olmalı (%.1f > %.1f)" % [ekran, kutu.size.y, 0.11 * s])
		_dogrula(Rect2(Vector2.ZERO, ekran).encloses(kutu), "%s: şerit ekran içinde olmalı, %s" % [ekran, kutu])
		_dogrula(not kutu.intersects(daire), "%s: bildirim şeridi arena çemberine girmemeli: %s / %s" % [ekran, kutu, daire])
		metin_gorundu = metin_gorundu or sahne.hud.gorev_metni.contains(tr("GOREV_SKOR_1"))
	_dogrula(metin_gorundu, "şerit görev adını yazmalı, '%s' geldi" % sahne.hud.gorev_metni)
	# 2 sn görünür: oyun duraklatılır (ok doğmasın, gerçek zamanlı tween yine aksın).
	sahne.duraklat()
	await process_frame
	sahne.hud.gorev_bildirimlerini_temizle()
	sahne.hud.gorev_bildirimi("GOREV_SKOR_1")
	await process_frame
	await create_timer(3.0, true, false, true).timeout
	_dogrula(not serit.visible, "bildirim 2 sn görünüp kalkmalı (gösterilen '%s')" % sahne.hud.gorev_gosterilen)
	sahne.hud.yerlesimi_uygula(sahne.get_viewport_rect().size)
	sahne.ana_menuye_don()


# Kimmiş Patron ödülü "patron" kalkanı: kalkan ve tam kalkan halkası o stilde çizilir (çökme yok).
func _patron_skini_cizilir() -> void:
	var eski: String = kayit.kalkan_skin
	if not "patron" in kayit.acik_kalkanlar:
		kayit.acik_kalkanlar.append("patron")
	kayit.kalkan_skin = "patron"
	sahne.oyunu_baslat()
	sahne.arena_cizim.halka_var = false
	sahne._skinleri_uygula()
	sahne.cifte.halka_var = true
	sahne._halkayi_goster()
	await process_frame
	await process_frame
	_dogrula(sahne.kalkan.skin == "patron", "kalkan patron stilinde olmalı (%s)" % sahne.kalkan.skin)
	_dogrula(sahne.arena_cizim.halka_stil == "patron", "tam kalkan patron stilinde olmalı (%s)" % sahne.arena_cizim.halka_stil)
	# HalkaCizim doğrudan (sınıf adıyla) yüklenemez: Tema autoload'una bağlı betikler başsız
	# SceneTree betiğinde derlenmez (AGENTS.md); load ile çağrılır.
	var halka = load("res://scriptler/halka_cizim.gd")
	_dogrula(halka.ana_renk("patron") != halka.ana_renk("kalp"), "patron halkası kendi renginde olmalı")
	kayit.kalkan_skin = eski
	sahne.cifte.halka_var = false
	sahne.ana_menuye_don()


# Ana menüde "Görevler" düğmesi + pembe nokta; ekran açılır, geri tuşu menüye döner (PLAN.md §41).
func _gorevler_ekrani_menu() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.ana_menuye_don()
	await process_frame
	var menu = sahne.ana_menu
	_dogrula(menu.gorevler_butonu != null and menu.gorevler_butonu.text == tr("GOREVLER"),
		"ana menüde Görevler düğmesi olmalı, '%s'" % (menu.gorevler_butonu.text if menu.gorevler_butonu else ""))
	_dogrula(not menu.gorev_noktasi.visible, "toplanacak ödül yokken nokta gizli olmalı")
	kayit.gorev_sayaclari = {"skor_tek": 30}  # Yalnızca GOREV_SKOR_1 biter.
	menu.nokta_guncelle()
	await process_frame
	_dogrula(menu.gorev_noktasi.visible, "toplanacak ödül varken pembe nokta görünmeli")
	_gorev_sayaclarini_sifirla()
	menu.nokta_guncelle()
	menu.gorevler_butonu.pressed.emit()
	await process_frame
	_dogrula(sahne.gorevler_ekrani.visible and sahne.durum == Durum.MENU, "Görevler düğmesi ekranı açmalı")
	_dogrula(not menu.sutun.visible, "görevler açıkken ana menü düğmeleri gizlenmeli")
	_dogrula(sahne.gorevler_ekrani.sekme == "basarim" and sahne.gorevler_ekrani.satir_idleri().size() == 20,
		"Görevler ekranı Başarımlar sekmesiyle (20 satır) açılmalı, '%s' / %d" % [sahne.gorevler_ekrani.sekme, sahne.gorevler_ekrani.satir_idleri().size()])
	_dogrula(sahne.gorevler_ekrani.grup_basliklari().size() == 4, "Başarımlar sekmesinde 4 grup başlığı olmalı")
	sahne.gorevler_ekrani.sekme_sec("basarim")
	await process_frame
	_dogrula(sahne.gorevler_ekrani.satir_idleri().size() == 20, "Başarımlar sekmesi (20 satır) olmalı")
	sahne.gorevler_ekrani.sekme_sec("gorev")
	await process_frame
	_dogrula(sahne.gorevler_ekrani.satir_idleri().size() == 10, "görev sekmesinde kademe grubu başına 1, toplam 10 satır olmalı")
	sahne._geri_tusu()
	await process_frame
	_dogrula(not sahne.gorevler_ekrani.visible and sahne.durum == Durum.MENU and menu.sutun.visible,
		"geri tuşu görevleri kapatıp menüye dönmeli")
	sahne.ana_menuye_don()


# Duraklatmada bitmeye en yakın 3 görev canlı ilerlemeyle; "Tüm görevler" görevler ekranını açar
# ve kapanınca duraklatmaya döner (PLAN.md §41).
func _gorevler_duraklatmadan() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	for i in 100:
		sahne._blok_say()
	sahne.duraklat()
	await process_frame
	var panel = sahne.pause_ekrani.gorev_paneli
	_dogrula(panel != null and panel.visible, "duraklatmada görev paneli görünmeli")
	_dogrula(sahne.pause_ekrani.gorev_baslik.text == tr("BU_OYUNDA"),
		"panel başlığı 'Bu oyunda' olmalı, '%s'" % sahne.pause_ekrani.gorev_baslik.text)
	_dogrula(sahne.pause_ekrani.gorev_ilerleme_metni("GOREV_SKOR_3").contains("100 / 125"),
		"panelde GOREV_SKOR_3 '100 / 125' yazmalı, '%s'" % sahne.pause_ekrani.gorev_ilerleme_metni("GOREV_SKOR_3"))
	sahne.pause_ekrani.tum_gorevler_butonu.pressed.emit()
	await process_frame
	_dogrula(sahne.gorevler_ekrani.visible and not sahne.pause_ekrani.visible,
		"'Tüm görevler' görevler ekranını açmalı, duraklatma gizlenmeli")
	sahne._geri_tusu()
	await process_frame
	_dogrula(not sahne.gorevler_ekrani.visible and sahne.pause_ekrani.visible and sahne.durum == Durum.DURAKLADI,
		"geri tuşu görevleri kapatıp duraklatmaya dönmeli (durum %d)" % sahne.durum)
	sahne.ana_menuye_don()


# Oyun bitti ekranı skorun altında bitmemiş görevlerden rastgele birini kartta gösterir (PLAN.md §41).
func _bitis_ekrani_gorev_satiri() -> void:
	_gorev_sayaclarini_sifirla()
	sahne.oyunu_baslat()
	sahne.skor = 412
	# Bir blok anında görev sayacı işlenmiş gibi: 412 skor GOREV_SKOR_1..4'ü bitirir (hedef 200).
	sahne._gorev_bitti(kayit.sayac_en_az("skor_tek", 412, false))
	sahne.oyunu_bitir()
	await create_timer(sahne.kaybetme.TOPLAM + sahne.KAYBETME_SONRASI + 0.2).timeout
	_dogrula(sahne.bitis_ekrani.visible, "bitiş ekranı açılmalı")
	# Biten görevler yalnız oyun içinde bildirilir; ölüm ekranında kuyruk yok (2026-12-13).
	_dogrula(sahne._kosuda_bitenler.has("GOREV_SKOR_4"), "koşuda biten görev kaydedilmeli")
	_dogrula(not sahne.bitis_ekrani.gorev_kuyrugu.aktif(), "ölüm ekranında görev kuyruğu olmamalı")
	sahne.ana_menuye_don()


# Level modu: hedef göstergesi, pause + geri tuşu, tek darbede bitis_ekrani olmadan kayıp + Tekrar, zafer.
func _level_modu_akisi() -> void:
	sahne.level_baslat(0)
	await process_frame
	_dogrula(sahne.durum == Durum.OYUN and sahne.level_no == 0, "level 1 OYUN durumunda başlamalı")
	_dogrula(sahne.hud.level_gostergesi.visible and not sahne.hud.skor_kutusu.visible,
		"levelde hedef göstergesi görünür, skor kutusu gizli olmalı")
	# Geri tuşu pause açar, tekrar basınca geri sayıma geçer.
	sahne._geri_tusu()
	await process_frame
	_dogrula(sahne.durum == Durum.DURAKLADI and sahne.pause_ekrani.visible, "levelde geri tuşu pause açmalı")
	sahne._geri_tusu()
	await process_frame
	_dogrula(not sahne.pause_ekrani.visible, "level pause'ta geri tuşu devam ettirmeli")
	# Tek darbede kayıp: bitis_ekrani açılmaz, level_sonu_ekrani açılır.
	sahne.level_baslat(0)
	await process_frame
	var ok = load("res://scriptler/ok.gd").new()
	ok.yon = (sahne.kalkan.yon + 2) % 4
	ok.varis_suresi = 1.0
	ok.oran = 0.01
	sahne.oklar.add_child(ok)
	ok.guncelle(sahne.arena)
	sahne._oklari_ilerlet(0.05)
	_dogrula(sahne.durum == Durum.BITTI, "levelde tek darbe oyunu bitirmeli")
	await create_timer(sahne.BITIS_ACILIS + 0.15).timeout
	_dogrula(not sahne.bitis_ekrani.visible, "level kaybında bitis_ekrani açılmamalı")
	_dogrula(sahne.level_sonu_ekrani.visible and not sahne.level_sonu_ekrani.zafer_mi(),
		"level kaybında level_sonu_ekrani kayıp modunda açılmalı")
	# Tekrar aynı leveli sıfırdan başlatır.
	sahne.level_sonu_ekrani.ana_buton.pressed.emit()
	await process_frame
	_dogrula(sahne.durum == Durum.OYUN and sahne.level_no == 0 and sahne.skor == 0,
		"Tekrar aynı leveli sıfırdan başlatmalı")
	# Hedefe ulaşınca zafer paneli açılır, bitis_ekrani açılmaz, ilk geçişte mavi ok ödülü verilir; geri tuşu Bölümler'e döner.
	var onceki_mavi: int = kayit.mavi_ok
	var beklenen_odul: int = LevelTablolari.odul(0)
	var hedef: int = sahne.level_akisi.hedef()
	for i in hedef:
		sahne._blok_say()
	_dogrula(sahne.level_akisi.tamamlandi, "hedefe ulaşınca level tamamlanmalı")
	await create_timer(1.8).timeout
	_dogrula(not sahne.bitis_ekrani.visible, "level zaferinde bitis_ekrani açılmamalı")
	_dogrula(sahne.level_sonu_ekrani.visible and sahne.level_sonu_ekrani.zafer_mi(),
		"level zaferinde level_sonu_ekrani zafer modunda açılmalı")
	_dogrula(kayit.mavi_ok == onceki_mavi + beklenen_odul,
		"ilk geçişte +%d mavi ok verilmeli (%d -> %d)" % [beklenen_odul, onceki_mavi, kayit.mavi_ok])
	_dogrula(kayit.level_acik_mi(1), "level 1 geçilince level 2 açılmalı")
	sahne._geri_tusu()
	await process_frame
	_dogrula(sahne.durum == Durum.BOLUMLER and sahne.bolumler_ekrani.leveller_acik_mi(),
		"level sonu ekranında geri tuşu Bölümler Durum B'ye (Leveller) dönmeli")
	# Durum B'de geri tuşu önce Durum A'ya döner, sonra Ana Menü'ye.
	sahne._geri_tusu()
	await create_timer(0.45).timeout
	_dogrula(sahne.durum == Durum.BOLUMLER and not sahne.bolumler_ekrani.leveller_acik_mi(),
		"Durum B'de geri tuşu önce Durum A'ya dönmeli")
	sahne._geri_tusu()
	await process_frame
	_dogrula(sahne.durum == Durum.MENU, "Durum A'da geri tuşu Ana Menü'ye dönmeli")
	sahne.ana_menuye_don()

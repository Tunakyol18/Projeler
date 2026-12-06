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
	_yarida_birakilan_kosu_rekora_sayilir()
	_guvenli_alan_boyut_degismeden_guncellenir()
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
			return tanim["adimlar"].size()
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


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)

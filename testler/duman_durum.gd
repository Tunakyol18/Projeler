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

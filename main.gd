extends Node2D

# --- UI BAĞLANTILARI ---
@onready var durdurma_paneli = $UI/DurdurmaPaneli
@onready var new_best_gorsel = $UI/BitirPaneli/NewBestGorsel
@onready var sonuc_skor_label = $UI/BitirPaneli/SonucSkorLabel
@onready var rekor_skor_label = $UI/BitirPaneli/RekorSkorLabel
@onready var skor_etiketi = $UI/Control/SkorCercevesi/SkorEtiketi
@onready var kalp_kutusu = $UI/Control/Canlar
@onready var bitir_paneli = $UI/BitirPaneli
@onready var kalkan_kolu = $KalkanMerkezi

# --- LEVEL VE HIT SİSTEMİ ---
@onready var kalp_hedefi = $Kalp
@onready var spawn_timer = $Timer
@onready var bilgi_gorseli = $UI/Control/UstPanel/BilgiGorseli 
@onready var hit_gorseli = $UI/Control/UstPanel/HitGorseli 
@onready var ust_panel = $UI/Control/UstPanel

# --- YENİ: ACİL DURUM BUTONU ---
@onready var acil_durum_butonu = $UI/Control/AcilDurumButonu

# --- RESİMLER ---
@export var seviye_resimleri: Array[Texture2D]
@export var hit_rakam_resimleri: Array[Texture2D]
@export var perfect_resmi: Texture2D

# --- DİĞER EXPORTLARIN ALTINA EKLE ---
# Buraya 2 tane resim atacağız:
# Index [0] -> "2x SCORE" görseli
# Index [1] -> "3x SCORE" görseli
@export var carpan_resimleri: Array[Texture2D]

# --- MOR OK DEĞİŞKENLERİ ---
@export var mor_ok_uyari_resmi: Texture2D # Oyuncu mor oku tutunca çıkacak yazı
var mor_ok_bekleme_sayaci = 0  # 100'den geriye sayacak
var gorunmezlik_kalan_ok = 0   # 10'dan geriye sayacak


# --- OYUN DEĞİŞKENLERİ ---
var can = 3
var max_can = 5
var skor = 0
var oyun_bitti = false
var seviye = 1
var guncel_ok_hizi = 200.0 
var buton_tween: Tween

# --- COMBO VE ACİL DURUM DEĞİŞKENLERİ ---
var combo_sayisi = 0
var level_mesaji_aktif = false 

var acil_durum_hakki_var = false 
var gelecek_yesil_ok_sayisi = 0  

# --- GİRİŞ AYARLARI ---
var ilk_dokunus = Vector2()
var min_surukleme = 50
var ok_kalibi = preload("res://Ok.tscn")
var ekran_genisligi
var ekran_yuksekligi

func _ready():
	ekran_genisligi = get_viewport_rect().size.x
	ekran_yuksekligi = get_viewport_rect().size.y
	
	# Pivot Ayarları
	bilgi_gorseli.pivot_offset = bilgi_gorseli.size / 2
	hit_gorseli.pivot_offset = hit_gorseli.size / 2
	acil_durum_butonu.pivot_offset = acil_durum_butonu.size / 2
	
	if not acil_durum_butonu.pressed.is_connected(_on_acil_durum_butonu_pressed):
		acil_durum_butonu.pressed.connect(_on_acil_durum_butonu_pressed)
	
	butonu_pasif_yap()
	
	randomize()
	kalpleri_guncelle()
	
	bitir_paneli.visible = false
	hit_gorseli.visible = false 
	bilgi_gorseli.visible = false
	
	# Skor formatı: 6 haneli (000000). 10 puan "000010" olarak görünür.
	skor_etiketi.text = "%06d" % 0
	
	seviye = 1
	guncel_ok_hizi = 200
	spawn_timer.wait_time = 1.0
	spawn_timer.start()
	
	if seviye_resimleri.size() > 0:
		level_mesaj_goster(seviye_resimleri[0])

# --- ACİL DURUM BUTONU MANTIĞI ---

func butonu_aktif_et():
	if acil_durum_hakki_var: return 
	
	acil_durum_hakki_var = true
	
	if buton_tween: buton_tween.kill()
	
	buton_tween = create_tween()
	buton_tween.set_loops() 
	
	buton_tween.parallel().tween_property(acil_durum_butonu, "modulate", Color.GREEN, 0.5)
	buton_tween.parallel().tween_property(acil_durum_butonu, "scale", Vector2(1.1, 1.1), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	buton_tween.tween_property(acil_durum_butonu, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func butonu_pasif_yap():
	acil_durum_hakki_var = false
	
	if buton_tween: buton_tween.kill()
	
	acil_durum_butonu.modulate = Color(0.3, 0.3, 0.3) 
	acil_durum_butonu.scale = Vector2(1.0, 1.0)

func _on_acil_durum_butonu_pressed():
	if oyun_bitti: return
	
	if acil_durum_hakki_var:
		print("ACİL DURUM: Ekran Temizleniyor...")
		butonu_pasif_yap()
		
		spawn_timer.stop()
		
		get_tree().call_group("oklar", "queue_free")
		
		await get_tree().create_timer(1.0).timeout
		
		gelecek_yesil_ok_sayisi = 3
		spawn_timer.start()

# --- OK SPAWN MANTIĞI ---

func _on_timer_timeout():
	if oyun_bitti: return
	
	# --- 1. GÖRÜNMEZLİK SAYACI (KALKAN İÇİN) ---
	# Eğer görünmezlik aktifse, her ok üretiminde sayacı düşür
	if gorunmezlik_kalan_ok > 0:
		gorunmezlik_kalan_ok -= 1
		# Süre bitti mi?
		if gorunmezlik_kalan_ok <= 0:
			# Kalkanı tekrar görünür yap (Yavaşça belirsin)
			var tween = create_tween()
			tween.tween_property(kalkan_kolu, "modulate:a", 1.0, 0.5)

	# --- 2. MOR OK BEKLEME SAYACI ---
	# Eğer ceza süresi varsa düşür
	if mor_ok_bekleme_sayaci > 0:
		mor_ok_bekleme_sayaci -= 1

	# --- OK OLUŞTURMA ---
	var yeni_ok = ok_kalibi.instantiate()
	yeni_ok.position = rastgele_konum_sec()
	yeni_ok.hedef_konum = kalp_hedefi.position
	yeni_ok.hiz = guncel_ok_hizi
	
	# HANGİ TİP OK GELECEK?
	
	# A. Acil Durum Butonu (Kesin Yeşil)
	if gelecek_yesil_ok_sayisi > 0:
		yeni_ok.add_to_group("yesil_ok")
		yeni_ok.modulate = Color.GREEN 
		gelecek_yesil_ok_sayisi -= 1 
		
	# B. Mor Ok (%3 Şans + Bekleme Süresi Bitmişse)
	elif mor_ok_bekleme_sayaci <= 0 and randi() % 100 < 3:
		yeni_ok.add_to_group("mor_ok")
		yeni_ok.modulate = Color(0.6, 0.0, 1.0) # Parlak Mor
		
		# Mor ok doğduğu an cezayı başlat: 100 ok boyunca bir daha gelme!
		mor_ok_bekleme_sayaci = 100
		print("SİNSİ DÜŞMAN: Mor Ok Geliyor!")
		
	# C. Şanslı Yeşil Ok (%1 Şans)
	elif randi() % 100 == 0:
		yeni_ok.add_to_group("yesil_ok")
		yeni_ok.modulate = Color.GREEN
		
	# D. Normal Beyaz Ok
	else:
		yeni_ok.add_to_group("beyaz_ok") 
		yeni_ok.modulate = Color.WHITE
	
	add_child(yeni_ok)

func _on_area_2d_area_entered(area):
	if area.is_in_group("oklar"):
		
		# 1. MOR OK (GÖRÜNMEZLİK BAŞLATIR)
		if area.is_in_group("mor_ok"):
			area.queue_free()
			
			# Kalkanı Görünmez Yap (Alpha değerini 0.05 yapıyoruz, çok az belli olsun)
			var tween = create_tween()
			tween.tween_property(kalkan_kolu, "modulate:a", 0.05, 0.3)
			
			# 10 Ok boyunca böyle kalacak
			gorunmezlik_kalan_ok = 10
			
			# Üst panelde uyarı göster
			if mor_ok_uyari_resmi:
				level_mesaj_goster(mor_ok_uyari_resmi)
				
			# Mor ok da combo sayar mı? Bence saysın, zor bir iş başardın.
			combo_sayisi += 1
			hit_goster_guncelle()

		# 2. YEŞİL OK
		elif area.is_in_group("yesil_ok"):
			can_kazan()
			area.queue_free()
			combo_sayisi += 1
			hit_goster_guncelle()
			
		# 3. BEYAZ OK
		elif area.is_in_group("beyaz_ok"):
			# Puan Sistemi (10'luk sistem + Can Çarpanı)
			var carpan = 1
			if can == 2: carpan = 2
			elif can == 1: carpan = 3
			
			skor += 10 * carpan
			skor_etiketi.text = "%06d" % skor
			area.queue_free()
			
			combo_sayisi += 1
			if combo_sayisi >= 50:
				butonu_aktif_et()
			
			hit_goster_guncelle()
			seviye_kontrol()

func _on_kalp_alani_area_entered(area):
	if area.is_in_group("oklar"):
		if area.is_in_group("yesil_ok"):
			area.queue_free() # Yeşil hasar vermez
		else:
			# Beyaz VE Mor oklar hasar verir
			hasar_al()
			area.queue_free()

func can_kazan():
	if can < max_can:
		can += 1
		kalpleri_guncelle()
		carpan_uyarisi_goster()
# --- TRAFİK POLİSİ ---

func level_mesaj_goster(resim: Texture2D):
	level_mesaji_aktif = true 
	
	if hit_gorseli.visible:
		var tween_hit_out = create_tween()
		tween_hit_out.tween_property(hit_gorseli, "position:x", -ust_panel.size.x, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween_hit_out.tween_callback(func(): hit_gorseli.visible = false)
	
	bilgi_gorseli.texture = resim
	bilgi_gorseli.visible = true
	bilgi_gorseli.position.x = -ust_panel.size.x 
	
	await get_tree().create_timer(0.2).timeout
	
	var tween_in = create_tween()
	tween_in.tween_property(bilgi_gorseli, "position:x", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(1.5).timeout 
	
	var tween_exit = create_tween()
	tween_exit.tween_property(bilgi_gorseli, "position:x", ust_panel.size.x, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween_exit.tween_callback(func(): bilgi_gorseli.visible = false)
	
	await tween_exit.finished
	level_mesaji_aktif = false 
	
	if combo_sayisi >= 10:
		hit_gorseli.visible = true
		hit_gorseli.position.x = -ust_panel.size.x
		var tween_hit_back = create_tween()
		tween_hit_back.tween_property(hit_gorseli, "position:x", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hit_goster_guncelle(true)

func hit_goster_guncelle(zorla_guncelle = false):
	if level_mesaji_aktif and not zorla_guncelle: return
	
	var gosterilecek_resim = null
	
	if combo_sayisi > 100:
		if combo_sayisi % 10 == 0:
			gosterilecek_resim = perfect_resmi
	elif combo_sayisi >= 10 and combo_sayisi <= 100:
		if combo_sayisi % 10 == 0:
			var index = int(combo_sayisi / 10) - 1
			if index < hit_rakam_resimleri.size():
				gosterilecek_resim = hit_rakam_resimleri[index]

	if gosterilecek_resim != null or zorla_guncelle:
		if gosterilecek_resim != null:
			hit_gorseli.texture = gosterilecek_resim
		
		hit_gorseli.visible = true
		
		if hit_gorseli.position.x != 0:
			hit_gorseli.position.x = 0
		
		hit_gorseli.scale = Vector2(2.0, 2.0)
		var pulse = create_tween()
		pulse.tween_property(hit_gorseli, "scale", Vector2(1.3, 1.3), 0.15)

# --- HASAR ALMA VE OYUN BİTİRME ---

func hasar_al():
	if oyun_bitti: return
	
	can -= 1
	kalpleri_guncelle()
	carpan_uyarisi_goster()
	
	if combo_sayisi >= 10 and hit_gorseli.visible:
		var tween_die = create_tween()
		tween_die.tween_property(hit_gorseli, "position:x", ust_panel.size.x, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween_die.tween_callback(func(): hit_gorseli.visible = false)
	else:
		hit_gorseli.visible = false
	
	combo_sayisi = 0
	
	if can <= 0: oyunu_bitir()

func oyunu_bitir():
	oyun_bitti = true
	spawn_timer.stop()
	
	Global.son_skor = skor
	sonuc_skor_label.text = "%06d" % skor

	if skor > Global.en_yuksek_skor:
		Global.en_yuksek_skor = skor
		Global.skoru_kaydet()
		rekor_skor_label.text = "%06d" % skor
		rekor_skor_label.modulate = Color("ffd700")
		if new_best_gorsel: new_best_gorsel.visible = true
	else:
		rekor_skor_label.text = "%06d" % Global.en_yuksek_skor
		rekor_skor_label.modulate = Color("ffffff")
		if new_best_gorsel: new_best_gorsel.visible = false

	bitir_paneli.visible = true

func kalpleri_guncelle():
	var kalpler = kalp_kutusu.get_children()
	for i in range(kalpler.size()):
		if i < can: kalpler[i].visible = true
		else:       kalpler[i].visible = false

# --- STANDART FONKSİYONLAR ---

func seviye_kontrol():
	# 100 PUAN - LEVEL 2 GEÇİŞİ (GÜNCELLENDİ: 1000 -> 100)
	if skor >= 100 and seviye == 1:
		seviye = 2
		
		spawn_timer.stop()
		
		if seviye_resimleri.size() > 1:
			level_mesaj_goster(seviye_resimleri[1])
			
		await get_tree().create_timer(1.5).timeout
		
		guncel_ok_hizi = guncel_ok_hizi * 1.2
		spawn_timer.wait_time = 0.8
		spawn_timer.start()
		
	# 300 PUAN - LEVEL 3 GEÇİŞİ (GÜNCELLENDİ: 3000 -> 300)
	elif skor >= 300 and seviye == 2:
		seviye = 3
		
		spawn_timer.stop() 
		
		if seviye_resimleri.size() > 2:
			level_mesaj_goster(seviye_resimleri[2])
			
		await get_tree().create_timer(1.5).timeout
		
		guncel_ok_hizi = 400 
		spawn_timer.wait_time = 0.6 
		spawn_timer.start()

func yon_hesapla(vektor):
	if abs(vektor.x) > abs(vektor.y):
		if vektor.x > 0: kalkan_kolu.rotation_degrees = 90
		else:            kalkan_kolu.rotation_degrees = 270
	else:
		if vektor.y > 0: kalkan_kolu.rotation_degrees = 180
		else:            kalkan_kolu.rotation_degrees = 0

func rastgele_konum_sec():
	var kenar = randi() % 4
	var pos = Vector2()
	match kenar:
		0: pos = Vector2(ekran_genisligi / 2, 220)
		1: pos = Vector2(ekran_genisligi / 2, ekran_yuksekligi - 140)
		2: pos = Vector2(-50, ekran_yuksekligi / 2 + 45)
		3: pos = Vector2(ekran_genisligi + 50, ekran_yuksekligi / 2 + 45)
	return pos

# --- INPUT VE BUTONLAR ---

func _input(event):
	if oyun_bitti: return
	if event is InputEventScreenTouch and event.pressed:
		ilk_dokunus = event.position
	elif event is InputEventScreenTouch and not event.pressed:
		var son_dokunus = event.position
		var fark = son_dokunus - ilk_dokunus
		if fark.length() > min_surukleme:
			yon_hesapla(fark)
			
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE:
			print("--- HİLE: Combo 49 ---")
			combo_sayisi = 49

func _on_home_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ana_menü.tscn")
func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
func _on_pause_button_pressed():
	get_tree().paused = true
	durdurma_paneli.visible = true
func _on_resume_button_pressed():
	durdurma_paneli.visible = false
	get_tree().paused = false
func _on_pause_home_button_pressed():
	get_tree().paused = false 
	get_tree().change_scene_to_file("res://ana_menü.tscn")
func _on_pause_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func carpan_uyarisi_goster():
	# Eğer can 2 ise -> Listeden 0. elemanı (2x) göster
	if can == 2 and carpan_resimleri.size() > 0:
		level_mesaj_goster(carpan_resimleri[0])
		
	# Eğer can 1 ise -> Listeden 1. elemanı (3x) göster
	elif can == 1 and carpan_resimleri.size() > 1:
		level_mesaj_goster(carpan_resimleri[1])

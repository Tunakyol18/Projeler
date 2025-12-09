extends Node2D

# --- UI BAĞLANTILARI ---
# Yeni eklediğimiz MenuPaneli'ni buraya bağlıyoruz
@onready var menu_paneli = $UI/MenuPaneli 

@onready var oyun_ici_ui = $UI/Control # Canlar, Skor vb. kapsayan Control node'u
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

# --- ACİL DURUM BUTONU ---
@onready var acil_durum_butonu = $UI/Control/AcilDurumButonu

# --- SES SİSTEMİ ---
@onready var sfx_player = $SfxPlayer
@onready var muzik_player = $MuzikPlayer

# --- EXPORT DEĞİŞKENLER (Inspector) ---
@export var seviye_resimleri: Array[Texture2D]
@export var hit_rakam_resimleri: Array[Texture2D]
@export var perfect_resmi: Texture2D
@export var carpan_resimleri: Array[Texture2D]
@export var mor_ok_uyari_resmi: Texture2D 

@export var ses_vurus: AudioStream      
@export var ses_hata: AudioStream       
@export var ses_level_up: AudioStream   
@export var ses_game_over: AudioStream  
@export var ses_ulti_hazir: AudioStream 

# --- OYUN DURUMU DEĞİŞKENLERİ ---
var oyun_basladi = false # EN ÖNEMLİ YENİ DEĞİŞKEN
var oyun_bitti = false
var can = 3
var max_can = 5
var skor = 0
var seviye = 1
var guncel_ok_hizi = 200.0 
var buton_tween: Tween

# --- MEKANİK DEĞİŞKENLERİ ---
var mor_ok_bekleme_sayaci = 0 
var gorunmezlik_kalan_ok = 0   
var ulti_sayaci = 0 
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

const SPAWN_UST_MESAFE = 220      # Üstten ne kadar aşağıda doğsun?
const SPAWN_ALT_MESAFE = 140      # Alttan ne kadar yukarıda doğsun?
const SPAWN_YAN_TAŞMA = 50        # Ekranın sağından/solundan ne kadar dışarıda doğsun?
const SPAWN_MERKEZ_SAPMA = 45     # Y ekseninde tam ortadan ne kadar kaysın?

func _ready():
	ekran_genisligi = get_viewport_rect().size.x
	ekran_yuksekligi = get_viewport_rect().size.y
	
	# Pivot Ayarları
	bilgi_gorseli.pivot_offset = bilgi_gorseli.size / 2
	hit_gorseli.pivot_offset = hit_gorseli.size / 2
	acil_durum_butonu.pivot_offset = acil_durum_butonu.size / 2
	
	if not acil_durum_butonu.pressed.is_connected(_on_acil_durum_butonu_pressed):
		acil_durum_butonu.pressed.connect(_on_acil_durum_butonu_pressed)
	
	# --- BAŞLANGIÇ DURUMU ---
	oyun_basladi = false
	oyun_bitti = false
	spawn_timer.stop() # Timer DURUYOR, hareket edince başlayacak
	
	# UI Ayarları: Menü Gözüksün, Oyun UI Gizlensin
	if menu_paneli: menu_paneli.visible = true
	oyun_ici_ui.visible = false # Canlar ve skor başta gizli
	
	bitir_paneli.visible = false
	hit_gorseli.visible = false 
	bilgi_gorseli.visible = false
	durdurma_paneli.visible = false
	
	butonu_pasif_yap()
	randomize()
	kalpleri_guncelle()
	skor_etiketi.text = "%06d" % 0

# --- OYUNU BAŞLATAN YENİ FONKSİYON ---
func oyunu_baslat():
	if oyun_basladi: return
	
	oyun_basladi = true
	
	# 1. Menüyü gizle (Fade out efekti ile)
	if menu_paneli:
		var tween_menu = create_tween()
		tween_menu.tween_property(menu_paneli, "modulate:a", 0.0, 0.4)
		tween_menu.tween_callback(func(): menu_paneli.visible = false)
	
	# 2. Oyun UI'ını göster (Fade in)
	oyun_ici_ui.modulate.a = 0.0
	oyun_ici_ui.visible = true
	var tween_ui = create_tween()
	tween_ui.tween_property(oyun_ici_ui, "modulate:a", 1.0, 0.4)
	
	# 3. Oyunu fiilen başlat
	seviye = 1
	guncel_ok_hizi = 200
	spawn_timer.wait_time = 1.0
	spawn_timer.start()
	
	# 4. Müziği başlat
	if muzik_player:
		muzik_player.play()
		
	if seviye_resimleri.size() > 0:
		level_mesaj_goster(seviye_resimleri[0])

# --- GİRİŞ (INPUT) VE SWIPE MANTIĞI ---

func _input(event):
	if oyun_bitti: return
	
	var hareket_yapildi = false
	var hareket_vektoru = Vector2.ZERO
	
	# --- 1. DOKUNMATİK (SWIPE) ---
	if event is InputEventScreenTouch and event.pressed:
		ilk_dokunus = event.position
	elif event is InputEventScreenTouch and not event.pressed:
		var son_dokunus = event.position
		var fark = son_dokunus - ilk_dokunus
		if fark.length() > min_surukleme:
			hareket_vektoru = fark
			hareket_yapildi = true
			
	# --- 2. KLAVYE (TEST İÇİN) ---
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_RIGHT:
			hareket_vektoru = Vector2.RIGHT
			hareket_yapildi = true
		elif event.keycode == KEY_LEFT:
			hareket_vektoru = Vector2.LEFT
			hareket_yapildi = true
		elif event.keycode == KEY_DOWN:
			hareket_vektoru = Vector2.DOWN
			hareket_yapildi = true
		elif event.keycode == KEY_UP:
			hareket_vektoru = Vector2.UP
			hareket_yapildi = true
		elif event.keycode == KEY_SPACE: # Hile
			print("--- HİLE: Combo 49 ---")
			combo_sayisi = 49

	# --- HAREKET VARSA İŞLE ---
	if hareket_yapildi:
		# Eğer oyun henüz başlamadıysa BAŞLAT
		if not oyun_basladi:
			oyunu_baslat()
		
		# Kalkanı çevir (Oyun başlasa da başlamasa da anında tepki verir)
		yon_hesapla(hareket_vektoru)

func yon_hesapla(vektor):
	if abs(vektor.x) > abs(vektor.y):
		if vektor.x > 0: kalkan_kolu.rotation_degrees = 90
		else:            kalkan_kolu.rotation_degrees = 270
	else:
		if vektor.y > 0: kalkan_kolu.rotation_degrees = 180
		else:            kalkan_kolu.rotation_degrees = 0

# --- OK SPAWN VE OYUN DÖNGÜSÜ ---

func _on_timer_timeout():
	if not oyun_basladi or oyun_bitti: return
	
	# ... (Görünmezlik ve Mor ok bekleme kısımları aynen kalsın) ...
	if gorunmezlik_kalan_ok > 0:
		gorunmezlik_kalan_ok -= 1
		if gorunmezlik_kalan_ok <= 0:
			var tween = create_tween()
			tween.tween_property(kalkan_kolu, "modulate:a", 1.0, 0.5)

	if mor_ok_bekleme_sayaci > 0:
		mor_ok_bekleme_sayaci -= 1

	# --- BURASI DEĞİŞTİ ---
	var yeni_ok = ok_kalibi.instantiate()
	
	# ESKİ KODLARI SİL (position = ..., hedef_konum = ... vb.)
	# YERİNE SADECE BUNU YAZ:
	yeni_ok.baslat(rastgele_konum_sec(), kalp_hedefi.position, guncel_ok_hizi)
	
	# --- TİP SEÇİMİ (AYNEN KALIYOR) ---
	if gelecek_yesil_ok_sayisi > 0:
		yeni_ok.add_to_group("yesil_ok")
		yeni_ok.modulate = Color.GREEN 
		gelecek_yesil_ok_sayisi -= 1 
	elif mor_ok_bekleme_sayaci <= 0 and randi() % 100 < 3:
		yeni_ok.add_to_group("mor_ok")
		yeni_ok.modulate = Color(0.6, 0.0, 1.0) 
		mor_ok_bekleme_sayaci = 100
	elif randi() % 100 == 0:
		yeni_ok.add_to_group("yesil_ok")
		yeni_ok.modulate = Color.GREEN
	else:
		yeni_ok.add_to_group("beyaz_ok") 
		yeni_ok.modulate = Color.WHITE
	
	add_child(yeni_ok)

# --- ÇARPIŞMA YÖNETİMİ (REFACTORED) ---

func _on_area_2d_area_entered(area):
	if not area.is_in_group("oklar"): return
	
	# Çarpışma algılandı, tekrar tetiklenmesin diye kapatıyoruz
	area.set_deferred("monitoring", false)
	
	if area.is_in_group("mor_ok"):
		mor_ok_etkilesimi(area)
	elif area.is_in_group("yesil_ok"):
		yesil_ok_etkilesimi(area)
	elif area.is_in_group("beyaz_ok"):
		beyaz_ok_etkilesimi(area)

# --- YARDIMCI FONKSİYONLAR ---

func mor_ok_etkilesimi(ok):
	ok.queue_free()
	
	# Görsel Efekt
	var tween = create_tween()
	tween.tween_property(kalkan_kolu, "modulate:a", 0.0, 0.3)
	
	# Mantık
	gorunmezlik_kalan_ok = 10
	if mor_ok_uyari_resmi: level_mesaj_goster(mor_ok_uyari_resmi)
	
	combo_ve_ulti_arttir()

func yesil_ok_etkilesimi(ok):
	can_kazan()
	ok.queue_free()
	combo_ve_ulti_arttir()

func beyaz_ok_etkilesimi(ok):
	# Skor Hesaplama
	var carpan = 1
	if can == 2: carpan = 2
	elif can == 1: carpan = 3
	
	skor += 10 * carpan
	skor_etiketi.text = "%06d" % skor
	ok.queue_free()
	
	# Ses ve Combo
	if sfx_player and ses_vurus:
		sfx_player.stream = ses_vurus
		sfx_player.play()
	
	combo_ve_ulti_arttir() # Bunu aşağıda tanımladım, tekrar eden kodu önler
	seviye_kontrol()

# Tekrar eden kodları da birleştirdim:
func combo_ve_ulti_arttir():
	combo_sayisi += 1
	ulti_sayaci += 1
	
	if ulti_sayaci >= 50:
		butonu_aktif_et()
		
	hit_goster_guncelle()

func _on_kalp_alani_area_entered(area):
	if area.is_in_group("oklar"):
		if area.is_in_group("yesil_ok"):
			area.queue_free()
		else:
			hasar_al()
			area.queue_free()

func hasar_al():
	if oyun_bitti: return
	
	if sfx_player and ses_hata:
		sfx_player.stream = ses_hata
		sfx_player.play()
		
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
	ulti_sayaci = 0 
	
	if can <= 0: oyunu_bitir()

func can_kazan():
	if can < max_can:
		can += 1
		kalpleri_guncelle()
		carpan_uyarisi_goster()

# --- ACİL DURUM BUTONU ---

func butonu_aktif_et():
	if acil_durum_hakki_var: return 
	acil_durum_hakki_var = true
	if buton_tween: buton_tween.kill()
	buton_tween = create_tween()
	buton_tween.set_loops() 
	buton_tween.parallel().tween_property(acil_durum_butonu, "modulate", Color.GREEN, 0.5)
	buton_tween.parallel().tween_property(acil_durum_butonu, "scale", Vector2(1.1, 1.1), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	buton_tween.tween_property(acil_durum_butonu, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if sfx_player and ses_ulti_hazir:
		sfx_player.stream = ses_ulti_hazir
		sfx_player.play()

func butonu_pasif_yap():
	acil_durum_hakki_var = false
	if buton_tween: buton_tween.kill()
	acil_durum_butonu.modulate = Color(0.3, 0.3, 0.3) 
	acil_durum_butonu.scale = Vector2(1.0, 1.0)

func _on_acil_durum_butonu_pressed():
	if oyun_bitti: return
	if acil_durum_hakki_var:
		ulti_sayaci = 0 
		butonu_pasif_yap()
		spawn_timer.stop()
		get_tree().call_group("oklar", "queue_free")
		await get_tree().create_timer(1.0).timeout
		gelecek_yesil_ok_sayisi = 3
		spawn_timer.start()

# --- GÖRSEL EFEKTLER (LEVEL & HIT) ---

func level_mesaj_goster(resim: Texture2D):
	level_mesaji_aktif = true 
	
	if hit_gorseli.visible:
		var tween_hit_out = create_tween()
		tween_hit_out.tween_property(hit_gorseli, "position:x", -ust_panel.size.x, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween_hit_out.tween_callback(func(): hit_gorseli.visible = false)
	
	bilgi_gorseli.texture = resim
	bilgi_gorseli.visible = true
	bilgi_gorseli.position.x = -ust_panel.size.x 
	
	var tween_in = create_tween()
	tween_in.tween_property(bilgi_gorseli, "position:x", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(1.7).timeout # Bekleme süresi
	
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
		if combo_sayisi % 10 == 0: gosterilecek_resim = perfect_resmi
	elif combo_sayisi >= 10 and combo_sayisi <= 100:
		if combo_sayisi % 10 == 0:
			var index = int(combo_sayisi / 10) - 1
			if index < hit_rakam_resimleri.size():
				gosterilecek_resim = hit_rakam_resimleri[index]

	if gosterilecek_resim != null or zorla_guncelle:
		if gosterilecek_resim != null:
			hit_gorseli.texture = gosterilecek_resim
		hit_gorseli.visible = true
		if hit_gorseli.position.x != 0: hit_gorseli.position.x = 0
		hit_gorseli.scale = Vector2(2.0, 2.0)
		var pulse = create_tween()
		pulse.tween_property(hit_gorseli, "scale", Vector2(1.3, 1.3), 0.15)

# --- LEVEL KONTROL VE YARDIMCILAR ---

func seviye_kontrol():
	if skor >= 100 and seviye == 1:
		seviye = 2
		spawn_timer.stop()
		if sfx_player and ses_level_up:
			sfx_player.stream = ses_level_up
			sfx_player.play()
		if seviye_resimleri.size() > 1:
			level_mesaj_goster(seviye_resimleri[1])
		await get_tree().create_timer(1.5).timeout
		guncel_ok_hizi = guncel_ok_hizi * 1.2 
		spawn_timer.wait_time = 0.8 
		spawn_timer.start()
		
	elif skor >= 300 and seviye == 2:
		seviye = 3
		spawn_timer.stop() 
		if sfx_player and ses_level_up:
			sfx_player.stream = ses_level_up
			sfx_player.play()
		if seviye_resimleri.size() > 2:
			level_mesaj_goster(seviye_resimleri[2])
		await get_tree().create_timer(1.5).timeout
		guncel_ok_hizi = 400      
		spawn_timer.wait_time = 0.6 
		spawn_timer.start()

func rastgele_konum_sec():
	var kenar = randi() % 4
	var pos = Vector2()
	
	match kenar:
		0: # ÜST KENAR (Yatayda orta, Dikeyde belirlenen mesafe)
			pos = Vector2(ekran_genisligi / 2, SPAWN_UST_MESAFE)
			
		1: # ALT KENAR (Yatayda orta, Dikeyde ekran boyu eksi mesafe)
			pos = Vector2(ekran_genisligi / 2, ekran_yuksekligi - SPAWN_ALT_MESAFE)
			
		2: # SOL KENAR (Ekranın solu eksi taşma payı)
			pos = Vector2(-SPAWN_YAN_TAŞMA, ekran_yuksekligi / 2 + SPAWN_MERKEZ_SAPMA)
			
		3: # SAĞ KENAR (Ekran genişliği artı taşma payı)
			pos = Vector2(ekran_genisligi + SPAWN_YAN_TAŞMA, ekran_yuksekligi / 2 + SPAWN_MERKEZ_SAPMA)
			
	return pos

func kalpleri_guncelle():
	var kalpler = kalp_kutusu.get_children()
	for i in range(kalpler.size()):
		if i < can: kalpler[i].visible = true
		else:       kalpler[i].visible = false

func carpan_uyarisi_goster():
	if can == 2 and carpan_resimleri.size() > 0:
		level_mesaj_goster(carpan_resimleri[0])
	elif can == 1 and carpan_resimleri.size() > 1:
		level_mesaj_goster(carpan_resimleri[1])

func oyunu_bitir():
	oyun_bitti = true
	spawn_timer.stop()
	
	if sfx_player and ses_game_over:
		sfx_player.stream = ses_game_over
		sfx_player.play()
	if muzik_player:
		muzik_player.stop()
	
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

# --- BUTON NAVİGASYONU ---
func _on_home_button_pressed():
	# Artık ana menü sahnesi yok, bu yüzden oyunu baştan başlatıyoruz
	get_tree().paused = false
	get_tree().reload_current_scene()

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
	get_tree().reload_current_scene()

func _on_pause_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

extends Control

# Inspector'dan resimleri buraya sürüklemeyi unutma!
@export var gumus_rakam_gorselleri: Array[Texture2D]

# Sahne ağacında adı "SkorKutusu" olmalı
@onready var skor_kutusu = $SkorKutusu 

var min_surukleme = 50
var ilk_dokunus = Vector2()

func _ready():
	print("Menü Hazır. Yüklenen Skor: ", Global.en_yuksek_skor)
	
	if gumus_rakam_gorselleri.size() == 10:
		skoru_ciz(Global.en_yuksek_skor)
	else:
		print("HATA: Resimler Inspector panelinden atanmamış!")

func skoru_ciz(sayi):
	# 1. Önce kutuyu temizle
	for cocuk in skor_kutusu.get_children():
		cocuk.queue_free()
	
	var sayi_metni = str(sayi)
	
	# 2. Her rakam için döngü
	for karakter in sayi_metni:
		var rakam_degeri = int(karakter)
		var yeni_rakam = TextureRect.new()
		
		# Resmi içine koy
		yeni_rakam.texture = gumus_rakam_gorselleri[rakam_degeri]
		
		# --- EKSİK OLAN BOYUT AYARLARI ---
		# Resmi kutuya sığdır ama oranını bozma
		yeni_rakam.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		yeni_rakam.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		# Rakam boyutunu BURADAN ayarla (Main'deki ile aynı olsun)
		# Eğer sayılar çok büyükse burayı (50, 70) gibi küçült
		yeni_rakam.custom_minimum_size = Vector2(30, 45)
		
		# Kutuya ekle
		skor_kutusu.add_child(yeni_rakam)

# --- SWIPE (KAYDIRMA) KODU ---
func _input(event):
	if event is InputEventScreenTouch and event.pressed:
		ilk_dokunus = event.position
	elif event is InputEventScreenTouch and not event.pressed:
		var son_dokunus = event.position
		var fark = son_dokunus - ilk_dokunus
		if fark.length() > min_surukleme:
			get_tree().change_scene_to_file("res://main.tscn")

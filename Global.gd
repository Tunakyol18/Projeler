extends Node

# Oyun genelinde tutulacak veriler
var en_yuksek_skor = 0
var son_skor = 0 # Game Over ekranında göstermek için

# Kayıt dosyasının yolu (Telefonda güvenli bir yer)
var save_path = "user://savegame.save"

func _ready():
	skoru_yukle() # Oyun açılınca hafızayı oku

# --- KAYIT SİSTEMİ (SAVE) ---
func skoru_kaydet():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	file.store_var(en_yuksek_skor)

# --- YÜKLEME SİSTEMİ (LOAD) ---
func skoru_yukle():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		en_yuksek_skor = file.get_var()
	else:
		en_yuksek_skor = 0 # Dosya yoksa sıfırdan başla

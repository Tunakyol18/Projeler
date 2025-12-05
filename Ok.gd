extends Area2D

var hiz = 200
# Artık elle sayı yazmıyoruz, burası boş başlıyor
var hedef_konum = Vector2.ZERO 

func _process(delta):
	# Eğer hedef henüz atanmadıysa (0,0) ise hareket etme, bekle (Güvenlik önlemi)
	if hedef_konum == Vector2.ZERO:
		return

	# 1. Yönü Bul: (Hedef - Ben)
	var yon = (hedef_konum - position).normalized()
	
	# 2. O yöne git
	position += yon * hiz * delta
	
	# 3. Görsel olarak hedefe dön
	look_at(hedef_konum)

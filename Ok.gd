extends Area2D

var hiz = 200
var hedef_konum = Vector2.ZERO 

# _ready fonksiyonuna ihtiyacımız kalmadı, silebilirsin.
# Tüm ayarı 'baslat' fonksiyonu yapacak.

func baslat(baslangic_pos, hedef, yeni_hiz):
	position = baslangic_pos
	hedef_konum = hedef
	hiz = yeni_hiz
	
	# İŞTE EKSİK OLAN SİHİRLİ SATIR BU:
	look_at(hedef_konum) 

func _process(delta):
	if hedef_konum == Vector2.ZERO: return
	
	# Ok, bakış yönüne (transform.x) doğru gider
	position += transform.x * hiz * delta

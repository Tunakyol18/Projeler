extends Area2D

var hiz = 200
var hedef_konum = Vector2.ZERO 

func _ready():
	# Hedefe sadece 1 kere dönmesi yeterli
	if hedef_konum != Vector2.ZERO:
		look_at(hedef_konum)

func baslat(hedef, yeni_hiz):
	# Main'den bu fonksiyonu çağırarak başlatmak daha temizdir
	hedef_konum = hedef
	hiz = yeni_hiz
	look_at(hedef_konum)

func _process(delta):
	if hedef_konum == Vector2.ZERO: return
	
	# Sadece ileri git, yön hesaplamaya gerek yok artık
	position += transform.x * hiz * delta
	# transform.x -> Okun baktığı yön demektir (look_at sayesinde)

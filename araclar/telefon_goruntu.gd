extends SceneTree

# Geliştirme aracı: oyunu verilen pencere boyutunda (ör. telefon 2400x1080) açar, bir bölümü ya da
# serbest oyunu başlatır, kalkanı otomatik çevirir ve belli anlarda ekran görüntüsü kaydeder.
#   godot --path . --resolution 2400x1080 --script res://araclar/telefon_goruntu.gd -- YAGMUR 1 <klasör>
#   ad SERBEST ise normal oyun (serbest bölüm) başlar; kademe 0 tabanlı.

const ANLAR := [2.6, 3.0, 3.4, 3.8, 4.2, 4.6, 5.0, 5.5, 6.0, 7.0, 8.0, 9.0]  # Başlangıçtan sonra çekim anları (sn).

var sahne: Node
var ad := ""
var kademe := 0
var klasor := ""
var gecen := -1.0
var cekim := 0


func _initialize() -> void:
	var argumanlar := OS.get_cmdline_user_args()
	ad = argumanlar[0]
	kademe = int(argumanlar[1])
	klasor = argumanlar[2]
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek kayıt dosyasına dokunma.
		kayit.dosya_yolu = "user://telefon_goruntu.cfg"
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)


func _process(delta: float) -> bool:
	if not sahne.is_node_ready():
		return false
	if gecen < 0.0:
		if ad == "SERBEST":
			sahne.oyunu_baslat()
		else:
			sahne.bolumu_baslat(ad, kademe)
		gecen = 0.0
		return false
	gecen += delta
	var en_yakin = null
	for ok in sahne.oklar.get_children():
		if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
			en_yakin = ok
	if en_yakin != null and en_yakin.oran < 0.35:
		sahne.kalkan.cevir(en_yakin.yon)
	if cekim < ANLAR.size() and gecen >= ANLAR[cekim]:
		var resim := root.get_texture().get_image()
		resim.save_png("%s/%s_%d.png" % [klasor, ad.to_lower(), cekim])
		cekim += 1
	return cekim >= ANLAR.size()

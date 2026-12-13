extends SceneTree

# Geliştirme aracı (PLAN.md §47): 3. kademede ölüm ekranını ve seri sayacını verilen pencere boyutunda
# çizer ve belli anlarda ekran görüntüsü kaydeder. Gerçek kayıt dosyasına dokunmaz.
#   godot --path . --resolution 1068x1600 --script res://araclar/olum_goruntu.gd -- <klasör>

const ANLAR := [0.15, 0.35, 0.55, 0.9, 1.6, 3.0, 4.5, 6.5]

var sahne: Node
var klasor := ""
var gecen := -1.0
var cekim := 0
var asama := 0  # 0: seri sayacı çekimleri, 1: ölüm ekranı


func _initialize() -> void:
	klasor = OS.get_cmdline_user_args()[0]
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:
		kayit.dosya_yolu = "user://olum_goruntu.cfg"
		kayit.mavi_ok = 50
		kayit.rekor = 300
		for ad in ["TEMEL", "SAVURMA", "HALKA", "MAVI_OK", "YAGMUR", "KISKAC", "GIRDAP", "KUSATMA", "ALDATMACA", "PINGPONG"]:
			if not kayit.ogretilen.has(ad):
				kayit.ogretilen.append(ad)
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)


func _cek(ad: String) -> void:
	var resim := root.get_texture().get_image()
	resim.save_png("%s/%s_%d.png" % [klasor, ad, cekim])
	cekim += 1


func _process(delta: float) -> bool:
	if not sahne.is_node_ready():
		return false
	if gecen < 0.0:
		var kayit := root.get_node_or_null("Kayit")
		if kayit != null:
			kayit.ogretilen.assign(["TEMEL", "SAVURMA", "HALKA", "MAVI_OK", "YAGMUR", "KISKAC", "GIRDAP",
				"KUSATMA", "ALDATMACA", "PINGPONG"])
			kayit.mavi_ok = 50
		sahne.oyunu_baslat(110.0)
		sahne.uretici.durdur()
		sahne.hud.seri_basamak(20)
		gecen = 0.0
		return false
	gecen += delta
	if asama == 0:
		if cekim < ANLAR.size() and gecen >= ANLAR[cekim] * 0.5:
			if cekim == 3:
				sahne.hud.kil_payi()
			_cek("seri")
		if cekim >= ANLAR.size():
			asama = 1
			cekim = 0
			gecen = 0.0
			sahne.skor = 60
			sahne.oyunu_bitir()
		return false
	if cekim < ANLAR.size() and gecen >= ANLAR[cekim]:
		_cek("olum")
	return cekim >= ANLAR.size()

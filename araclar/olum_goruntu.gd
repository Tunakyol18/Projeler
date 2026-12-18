extends SceneTree

# Geliştirme aracı (PLAN.md §47): 3. kademede ölüm ekranını ve seri sayacını verilen pencere boyutunda
# çizer ve belli anlarda ekran görüntüsü kaydeder. Gerçek kayıt dosyasına dokunmaz.
#   godot --path . --resolution 1068x1600 --script res://araclar/olum_goruntu.gd -- <klasör>
#   [<font klasörü> <başlık fontu> <ağırlık> <okuma fontu> <ağırlık>]  (§48 A: aday fontla önizleme; önce menü çekilir)

const ANLAR := [0.15, 0.35, 0.55, 0.9, 1.6, 3.0, 4.5, 6.5]

var sahne: Node
var klasor := ""
var gecen := -1.0
var cekim := 0
var asama := 0  # 0: seri sayacı çekimleri, 1: ölüm ekranı
var menu_cek := false
var menu_sure := 0.0
var menu_adim := 0


# Ilerleme.kademe_skoru'nu çalışma anında yükler: Ilerleme HizOku'ya, HizOku da Ses autoload'una
# bağlı; SceneTree betiği autoload'lar kurulmadan derlendiği için sınıf adıyla anılamaz.
func _kademe_skoru(kademe: int) -> int:
	return load("res://scriptler/ilerleme.gd").kademe_skoru(kademe)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	klasor = args[0]
	if args.size() >= 6:
		var fk: GDScript = load("res://araclar/font_karsilastir.gd")
		var baslik: Font = fk.font_yukle(args[1], args[2], int(args[3]))
		# Sınıf adları burada kullanılmaz: --script derlemesinde autoload'lar (Tema) henüz tanınmaz.
		var stil: GDScript = load("res://arayuz/arayuz_stil.gd")
		var ikon: GDScript = load("res://arayuz/ikon_cizim.gd")
		stil.set("BASLIK_FONTU", baslik)
		ikon.set("YAZI_FONTU", baslik)
		if not args[4].is_empty() and args[4] != "-":
			ThemeDB.fallback_font = fk.font_yukle(args[1], args[4], int(args[5]))
		menu_cek = true
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:
		kayit.dosya_yolu = "user://olum_goruntu.cfg"
		kayit.mavi_ok = 50
		kayit.rekor = 300
		for ad in ["TEMEL", "HALKA", "MAVI_OK", "YAGMUR", "KISKAC", "GIRDAP", "KUSATMA", "ALDATMACA", "PINGPONG"]:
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
	if menu_cek:
		# Menü ve ekranlar sırayla açılıp çekilir (§48 A: fontun her ekranda sığdığını görmek için).
		menu_sure += delta
		var sira: Array = [[1.5, "menu", ""], [2.3, "ayarlar", "ayarlari_ac"], [3.1, "skinler", "skinleri_ac"],
			[3.9, "gorevler", "gorevleri_ac"]]
		for adim: Array in sira:
			if menu_adim == sira.find(adim) and menu_sure >= float(adim[0]):
				var resim := root.get_texture().get_image()
				resim.save_png("%s/%s.png" % [klasor, adim[1]])
				menu_adim += 1
				sahne.ana_menuye_don()
				if menu_adim < sira.size():
					sahne.call(String(sira[menu_adim][2]))
		if menu_adim < sira.size():
			return false
		sahne.ana_menuye_don()
		menu_cek = false
	if gecen < 0.0:
		var kayit := root.get_node_or_null("Kayit")
		if kayit != null:
			kayit.ogretilen.assign(["TEMEL", "HALKA", "MAVI_OK", "YAGMUR", "KISKAC", "GIRDAP",
				"KUSATMA", "ALDATMACA", "PINGPONG"])
			kayit.mavi_ok = 50
		sahne.oyunu_baslat(_kademe_skoru(3))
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

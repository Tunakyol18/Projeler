extends SceneTree

# Geliştirme aracı (yetenekler, spec 2026-12-18 §6.5): oyun ekranını dikey telefon (1080×2340), yatay
# tablet (2560×1600) ve dikey tablet (1600×2560) boyutunda, kademe 1, 2 ve 4 durumlarında PNG'ye yazar;
# ayrıca öbür temalarda kademe 4 (tema_<ad>) ve İngilizce kademe 2 çekimi. Pencere boyutundan bağımsız
# olsun diye her çekim kendi SubViewport'unda çizilir (cihazdaki gibi 720 kısa kenara ölçeklenir).
# Başsız (--headless) çalışmaz: görüntü için gerçek çizici gerekir. Gerçek kayıt dosyasına dokunmaz.
#   godot --path . --script res://araclar/yetenek_goruntu.gd [-- <klasör>] [yuk]   (varsayılan build/goruntu;
#   "yuk" verilirse yalnız yük kareleri çekilir)

const BOYUTLAR := {"telefon": Vector2i(1080, 2340), "tablet": Vector2i(2560, 1600),
	"dikey_tablet": Vector2i(1600, 2560)}
const MANTIKSAL_KISA := 720.0  # project.godot taban boyutu (canvas_items + expand).
const BEKLEME := 1.6           # Durum kurulduktan sonra çekime kadar (sn); açılış animasyonları biter.

# Çekimler: ad, kademe, blok sayısı, ek durum ("ad": saldırı adı, "tak": kalkan takılı), tema, dil.
const CEKIMLER := [
	["k1", 1, 12, "", "neon", "tr"],
	["k2", 2, 15, "", "neon", "tr"],
	["k2_ad", 2, 15, "ad", "neon", "tr"],
	["k2_en", 2, 15, "", "neon", "en"],
	["k4", 4, 30, "", "neon", "tr"],
	["k4_kullanimda", 4, 80, "tak", "neon", "tr"],
	["k2_iz", 2, 25, "iz", "neon", "tr"],
]
const TEMALAR := ["synthwave", "zumrut", "kehribar"]
# Yük kareleri (Görev 6, spec §7.2): yalnız dikey telefon ve yatay tablet. Kalkan takılıp halka belirdikten
# sonra yük sayısı kadar 25'lik blok; "gelis" kareleri son yükün parçası yolun ortasında dondurulur.
# Ad, yük sayısı, geliş karesi mi, kalkan stili.
const YUK_CIHAZLARI := ["telefon", "tablet"]
const YUK_CEKIMLERI := [
	["yuk1", 1, false, "kalp"],
	["yuk2", 2, false, "kalp"],
	["yuk3", 3, false, "kalp"],
	["yuk4_hazir", 4, false, "kalp"],
	["yuk2_gelis", 2, true, "kalp"],
	["yuk4_gelis", 4, true, "kalp"],
	["yuk3_alev", 3, false, "alev"],
]

var klasor := "res://build/goruntu"
var yalniz_yuk := false


func _kademe_skoru(kademe: int) -> int:
	return load("res://scriptler/ilerleme.gd").kademe_skoru(kademe)


func _initialize() -> void:
	var argumanlar := OS.get_cmdline_user_args()
	for arguman: String in argumanlar:
		if arguman == "yuk":
			yalniz_yuk = true
		else:
			klasor = arguman
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(klasor))
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:
		kayit.dosya_yolu = "user://yetenek_goruntu.cfg"
	_calistir.call_deferred()


func _calistir() -> void:
	if not yalniz_yuk:
		for cihaz: String in BOYUTLAR:
			for cekim: Array in CEKIMLER:
				await _cek(cihaz, BOYUTLAR[cihaz], cekim)
		for tema: String in TEMALAR:
			await _cek("telefon", BOYUTLAR["telefon"], ["tema_" + tema, 4, 80, "tak", tema, "tr"])
	for cihaz: String in YUK_CIHAZLARI:
		for cekim: Array in YUK_CEKIMLERI:
			await _yuk_cek(cihaz, BOYUTLAR[cihaz], cekim)
	root.get_node("Tema").sec("neon")
	TranslationServer.set_locale("tr")
	quit(0)


# Yük karesi: kademe 4'te kalkan takılır, iz bitip halka belirince yükler tek tek gelir.
func _yuk_cek(cihaz: String, boyut: Vector2i, cekim: Array) -> void:
	var vp := _viewport_kur(boyut)
	var sahne: Node = load("res://sahneler/oyun.tscn").instantiate()
	vp.add_child(sahne)
	await process_frame
	await process_frame
	_ogretileni_doldur()
	root.get_node("Tema").sec("neon")
	TranslationServer.set_locale("tr")
	var kayit := root.get_node_or_null("Kayit")
	var eski_stil: String = kayit.kalkan_skin if kayit != null else ""
	if kayit != null:
		kayit.kalkan_skin = cekim[3]
	sahne.oyunu_baslat(_kademe_skoru(4))
	sahne.hud.kalkan_dugmesi.tus_harfi = ""
	sahne.hud.ulti_dugmesi.tus_harfi = ""
	sahne.arena_cizim.halka_stil = cekim[3]
	sahne.uretici.durdur()
	await process_frame
	for i in 25:
		sahne._blok_say()
	sahne._kalkan_dugmesi()
	await create_timer(0.5).timeout  # Işık izi biter, halka belirir.
	var yuk: int = cekim[1]
	var gelis: bool = cekim[2]
	var once: int = yuk - 1 if gelis else yuk
	for n in once:
		for i in 25:
			sahne._blok_say()
		await create_timer(0.45).timeout  # Her yük kendi yönünden gelip otursun.
	await create_timer(BEKLEME).timeout
	if gelis:
		for i in 25:
			sahne._blok_say()
		sahne.arena_cizim._yuk_t = sahne.arena_cizim.YUK_GELIS * 0.5  # Yolun ortasında dondur.
		sahne.arena_cizim.canli = false
	await create_timer(0.1).timeout
	await RenderingServer.frame_post_draw
	var yol := "%s/yetenek_%s_%s.png" % [klasor, cihaz, cekim[0]]
	vp.get_texture().get_image().save_png(yol)
	print("yazildi: ", ProjectSettings.globalize_path(yol))
	if kayit != null:
		kayit.kalkan_skin = eski_stil
	vp.queue_free()
	await process_frame


func _viewport_kur(boyut: Vector2i) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = boyut
	var oran := MANTIKSAL_KISA / float(mini(boyut.x, boyut.y))
	vp.size_2d_override = Vector2i(roundi(boyut.x * oran), roundi(boyut.y * oran))
	vp.size_2d_override_stretch = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	return vp


func _ogretileni_doldur() -> void:
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:  # Öğretici kartı üst alanı kapatmasın: hepsi görülmüş sayılır.
		kayit.ogretilen.assign(load("res://scriptler/saldirilar.gd").SIRA)
		kayit.ogretilen.append_array(["TEMEL", "HALKA", "MAVI_OK", "AYNA", "KALKAN_DUGME", "YUK", "ULTI"])


func _cek(cihaz: String, boyut: Vector2i, cekim: Array) -> void:
	var vp := _viewport_kur(boyut)
	var sahne: Node = load("res://sahneler/oyun.tscn").instantiate()
	vp.add_child(sahne)
	await process_frame
	await process_frame
	_ogretileni_doldur()
	root.get_node("Tema").sec(cekim[4])
	TranslationServer.set_locale(cekim[5])
	sahne.oyunu_baslat(_kademe_skoru(int(cekim[1])))
	# Q/E harfleri yalnız klavyeli platformda: dokunmatik cihaz görüntülerinde gizli, yatay tablet k4'te
	# masaüstü örneği olarak görünür.
	if not (cihaz == "tablet" and cekim[0] == "k4"):
		sahne.hud.kalkan_dugmesi.tus_harfi = ""
		sahne.hud.ulti_dugmesi.tus_harfi = ""
	sahne.uretici.durdur()
	await process_frame
	var ek: String = cekim[3]
	var bloklar: int = cekim[2]
	if ek == "tak":  # Kalkan takılır, ardından bloklar yük biriktirir (kademe 3+).
		for i in 25:
			sahne._blok_say()
		if sahne.has_method("_kalkan_dugmesi"):
			sahne._kalkan_dugmesi()
		bloklar -= 25
	for i in bloklar:
		sahne._blok_say()
	await create_timer(BEKLEME).timeout
	sahne.hud.kil_payi()
	if ek == "ad":
		sahne.hud.saldiri_adi_goster(TranslationServer.translate("SALDIRI_KUSATMA"))
	if ek == "iz":  # Kalkan düğmesinden çekirdeğe ışık izi, yolun ~%60'ında dondurulmuş.
		sahne._kalkan_dugmesi()
		sahne._yetenek_hudunu_guncelle()  # Düğme takılı (pasif) görünsün.
		sahne.set_process(false)
		sahne.hud.kalkan_izi_ayarla(0.6)
	await create_timer(0.45).timeout
	if ek == "iz":
		sahne.set_process(true)
	await RenderingServer.frame_post_draw
	var yol := "%s/yetenek_%s_%s.png" % [klasor, cihaz, cekim[0]]
	vp.get_texture().get_image().save_png(yol)
	print("yazildi: ", ProjectSettings.globalize_path(yol))
	vp.queue_free()
	await process_frame

extends TestTemel

# Ödül çubuğu (PLAN.md §44): bitiş ekranındaki animasyon katmanı. Mantık önceden hesaplanmıştır;
# burası yalnızca gösterir, sesi duyurur ve bakiyeyi animasyonla artırır.

const BETIK := "res://arayuz/odul_cubugu.gd"


func _cubuk() -> Control:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Ödül çubuğu yok: " + BETIK)
		return null
	var c: Control = load(BETIK).new()
	c._ready()
	return c


# atla(): animasyonu sona atlar, ses çalmaz, bakiye hedefe ulaşır.
func test_atla_bakiyeyi_ve_bitisi_ayarlar() -> void:
	var c := _cubuk()
	if c == null:
		return
	if not c.has_method("baslat") or not c.has_method("atla"):
		dogrula(false, "OdulCubugu.baslat / atla yok")
		c.free()
		return
	var bos: Array[String] = []
	var h := Odul.hesapla(0, 0, 30)
	var calinanlar := []
	Ses.calindi.connect(func(ad: String): calinanlar.append(ad))
	c.baslat(h, 5, 0.0)
	dogrula(c.gosterilen_bakiye() == 5, "başlangıç bakiyesi bakiye_once olmalı, %d" % c.gosterilen_bakiye())
	dogrula(not c.bitti, "animasyon başta bitmemiş olmalı")
	calinanlar.clear()
	c.atla()
	dogrula(c.bitti, "atla() bitirmeli")
	dogrula(c.gosterilen_bakiye() == 6,
		"bakiye bakiye_once + kazanilan (6) olmalı, %d" % c.gosterilen_bakiye())
	dogrula(calinanlar.is_empty(), "atla() ses çalmamalı, %s çaldı" % [calinanlar])
	c.free()


# Boş çubuk (eklenen 0) hata vermez; yalnızca durağan durum gösterilir.
func test_bos_cubuk_hata_vermez() -> void:
	var c := _cubuk()
	if c == null:
		return
	if not c.has_method("baslat"):
		dogrula(false, "OdulCubugu.baslat yok")
		c.free()
		return
	var bos: Array[String] = []
	c.baslat({}, 3, 0.0)
	c._process(0.1)
	c._process(0.1)
	dogrula(c.bitti, "boş çubukta animasyon yok, bitti olmalı")
	dogrula(c.gosterilen_bakiye() == 3, "boş çubukta bakiye değişmemeli, %d" % c.gosterilen_bakiye())
	c.free()


# _process adımları: doluşta bir "hak" sesi ve 7 tık; bakiye artar.
func test_dolus_bir_hak_ve_yedi_tik() -> void:
	var c := _cubuk()
	if c == null:
		return
	if not c.has_method("baslat"):
		dogrula(false, "OdulCubugu.baslat yok")
		c.free()
		return
	var bos: Array[String] = []
	var h := Odul.hesapla(0, 0, 20)  # Tam bir doluş, çubuk 0'da kalır.
	var tikler := [0]
	var haklar := [0]
	var dinleyici := func(ad: String) -> void:
		if ad.begins_with("hak_"):
			haklar[0] += 1
		elif ad.begins_with("nota_"):
			tikler[0] += 1
	Ses.calindi.connect(dinleyici)
	c.baslat(h, 0, 0.0)
	for i in 400:
		c._process(0.02)
		if c.bitti:
			break
	Ses.calindi.disconnect(dinleyici)
	dogrula(c.bitti, "animasyon bitmeli")
	dogrula(tikler[0] == 7, "doluş 7 tık çalmalı, %d" % tikler[0])
	dogrula(haklar[0] == 1, "doluşta bir 'hak' sesi olmalı, %d" % haklar[0])
	dogrula(c.gosterilen_bakiye() == 1, "bakiye 1 olmalı, %d" % c.gosterilen_bakiye())
	c.free()


# Gecikme: verilen süre geçmeden hiçbir tık çalmaz.
func test_gecikme_bekler() -> void:
	var c := _cubuk()
	if c == null or not c.has_method("baslat"):
		if c != null:
			c.free()
		return
	var bos: Array[String] = []
	var h := Odul.hesapla(0, 0, 30)
	var tikler := [0]
	var dinleyici := func(ad: String) -> void:
		if ad.begins_with("nota_"):
			tikler[0] += 1
	Ses.calindi.connect(dinleyici)
	c.baslat(h, 0, 0.5)
	for i in 10:
		c._process(0.02)  # 0,2 sn: gecikme sürüyor.
	dogrula(tikler[0] == 0, "gecikme dolmadan tık çalmamalı, %d" % tikler[0])
	for i in 300:
		c._process(0.02)
		if c.bitti:
			break
	Ses.calindi.disconnect(dinleyici)
	dogrula(c.bitti, "gecikme sonrası animasyon bitmeli")
	c.free()


# --- Yatay mavi ok (2026-12-12): çubuk büyük yatay mavi ok biçiminde ---

# yatay_ok_ciz dolum 0, 0.5 ve 1'de gerçek çizim aşamasında hata vermez.
func test_yatay_ok_ciz_hata_vermez() -> void:
	var dongu := Engine.get_main_loop()
	if not dongu is SceneTree:
		return
	var betik: Script = load("res://scriptler/mavi_ok_cizim.gd")
	dogrula(betik != null and betik.has_method("yatay_ok_ciz"), "MaviOkCizim.yatay_ok_ciz tanımlı olmalı")
	if betik == null or not betik.has_method("yatay_ok_ciz"):
		return
	var kontrol := Control.new()
	kontrol.size = Vector2(800, 140)
	kontrol.draw.connect(func():
		for oran: float in [0.0, 0.5, 1.0]:
			betik.yatay_ok_ciz(kontrol, Vector2(60.0, 70.0), 620.0, 26.0, oran, 0.7, 1.0))
	dongu.root.add_child(kontrol)
	kontrol.notification(CanvasItem.NOTIFICATION_DRAW)
	kontrol.queue_free()


# Kuyruk tüyleri (2026-12-13): 4 kanat, üst/alt simetrik, gövdeden dışarı taşar, kuyruğun gerisine taşmaz.
func test_kuyruk_cokgenleri() -> void:
	var sol := Vector2(60.0, 70.0)
	var k := 26.0
	var kanatlar: Array = MaviOkCizim.kuyruk_cokgenleri(sol, 620.0, k)
	dogrula(kanatlar.size() == 4, "4 tüy kanadı olmalı, %d" % kanatlar.size())
	if kanatlar.size() != 4:
		return
	for i in [0, 2]:
		var ust: PackedVector2Array = kanatlar[i]
		var alt: PackedVector2Array = kanatlar[i + 1]
		for j in 4:
			dogrula(absf((ust[j].y - sol.y) + (alt[j].y - sol.y)) < 0.01 and absf(ust[j].x - alt[j].x) < 0.01,
				"kanat %d üst/alt simetrik olmalı" % i)
	for kanat: PackedVector2Array in kanatlar:
		var en_uzak := 0.0
		for n: Vector2 in kanat:
			dogrula(n.x >= sol.x - k * 0.25, "tüy kuyruğun gerisine taşmamalı (%.1f)" % n.x)
			en_uzak = maxf(en_uzak, absf(n.y - sol.y))
		dogrula(en_uzak > k * 0.5, "tüy gövde kenarının dışına taşmalı")
	dogrula(MaviOkCizim.kuyruk_cokgenleri(sol, 0.5, k).is_empty(), "çok kısa okta tüy olmamalı")


# Yanan yıldız sayısı dolumla birlikte artar (saf yardımcı).
func test_yanan_yildiz_sayisi() -> void:
	var betik: Script = load("res://scriptler/mavi_ok_cizim.gd")
	dogrula(betik != null and betik.has_method("yanan_yildiz_sayisi"),
		"MaviOkCizim.yanan_yildiz_sayisi tanımlı olmalı")
	if betik == null or not betik.has_method("yanan_yildiz_sayisi"):
		return
	var oranlar: Array = betik.get_script_constant_map().get("YILDIZ_ORANLARI", [])
	dogrula(oranlar.size() == 6, "6 yıldız oranı olmalı, %d" % oranlar.size())
	dogrula(betik.yanan_yildiz_sayisi(0.0) == 0, "dolum 0'da hiç yıldız yanmamalı")
	dogrula(betik.yanan_yildiz_sayisi(0.11) == 0, "dolum 0.11'de henüz yıldız yanmamalı")
	dogrula(betik.yanan_yildiz_sayisi(0.12) == 1, "dolum 0.12'de ilk yıldız yanmalı")
	dogrula(betik.yanan_yildiz_sayisi(0.5) == 3, "dolum 0.5'te 3 yıldız yanmalı, %d" % betik.yanan_yildiz_sayisi(0.5))
	dogrula(betik.yanan_yildiz_sayisi(1.0) == 6, "tam dolumda 6 yıldız yanmalı")


# Sayaç "dolum/hedef" biçiminde yazar; çubukta artık bakiye alanı/yazısı yok.
func test_sayac_metni_ve_bakiye_kalkti() -> void:
	var c := _cubuk()
	if c == null or not c.has_method("baslat"):
		if c != null:
			c.free()
		return
	dogrula(not ("bakiye" in c), "çubukta bakiye alanı kalmamalı (tek bakiye alt stok sayacında)")
	if not c.has_method("sayac_metni"):
		dogrula(false, "OdulCubugu.sayac_metni() yok")
		c.free()
		return
	var h := Odul.hesapla(0, 0, 9)  # 9 blok / 20'lik ilk çubuk.
	c.baslat(h, 3, 0.0)
	c.atla()
	dogrula(c.sayac_metni() == "9/20", "sayaç '9/20' yazmalı, '%s'" % c.sayac_metni())
	# 35'lik çubukta "9/35" biçimi.
	var h2 := Odul.hesapla(0, 3, 9)  # 3 doluş sonrası hedef 35.
	c.baslat(h2, 0, 0.0)
	c.atla()
	dogrula(c.sayac_metni() == "9/35", "sayaç '9/35' yazmalı, '%s'" % c.sayac_metni())
	c.free()

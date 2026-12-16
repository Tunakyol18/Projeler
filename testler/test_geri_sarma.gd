extends TestTemel

# Geri sarma testleri (PLAN.md §57 B): öğretici denemesinde ok çekirdeğe değince ölüm yok;
# oklar geldikleri yola doğru geri akar, süre sonunda deneme aynı başlangıçtan yeniden kurulur.
# Arka arkaya 3 başarısızlık sonsuz döngüye/çökmeye yol açmaz.

const BETIK := "res://scriptler/geri_sarma.gd"
const OK_BETIK := "res://scriptler/ok.gd"
const HAYALET_BETIK := "res://scriptler/hayalet_gosterim.gd"
const DT := 1.0 / 60.0


func _geri_sarma_betigi() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func _yeni_geri_sarma() -> Node2D:
	var b := _geri_sarma_betigi()
	if b == null:
		return null
	return b.new()


func _ok(arena: Arena, yon: int, oran: float = 1.0) -> Ok:
	var ok: Ok = load(OK_BETIK).new()
	ok.yon = yon
	ok.oran = oran
	ok.varis_suresi = 2.0
	ok.guncelle(arena)
	return ok


func _hayalet_kur() -> Node2D:
	var h: Node2D = load(HAYALET_BETIK).new()
	Engine.get_main_loop().root.add_child(h)
	h._ready()  # Testler _initialize içinde koşar; ağaç hazır olmadan _ready kendiliğinden gelmez.
	return h


# Verilen yön ve kalkan yönüyle bir pratik denemesi kurar; ilk sonucu döndürür ([blok, ok]).
func _pratik_sonucunu_bekle(hayalet: Node2D, arena: Arena, yon: int, kalkan_yon: int,
		sonuclar: Array) -> Array:
	sonuclar.clear()
	hayalet.pratik_baslat(arena, yon)
	hayalet.pratik_kalkan_yon = kalkan_yon
	var t := 0.0
	while sonuclar.is_empty() and t < 6.0:
		hayalet.ilerle(DT, 0.0)
		t += DT
	if sonuclar.is_empty():
		return []
	return sonuclar[0]


func test_sabitler() -> void:
	var b := _geri_sarma_betigi()
	if b == null:
		return
	dogrula(is_equal_approx(b.GERI_SARMA_SURESI, 0.7),
		"geri sarma süresi 0.7 sn olmalı, %s" % str(b.GERI_SARMA_SURESI))
	dogrula(b.SERIT_SAYISI >= 3 and b.SERIT_SAYISI <= 4,
		"VHS şeridi 3–4 olmalı, %d" % b.SERIT_SAYISI)
	dogrula(b.SERIT_ALFA <= 0.25, "VHS şeridi alfası ≤ 0,25 olmalı, %s" % str(b.SERIT_ALFA))


func test_geri_sarma_egrisi() -> void:
	var b := _geri_sarma_betigi()
	if b == null:
		return
	if not b.has_method("geri_oran"):
		dogrula(false, "GeriSarma.geri_oran() olmalı")
		return
	dogrula(is_equal_approx(b.geri_oran(0.2, 0.0), 0.2), "başlangıçta oran korunmalı")
	dogrula(is_equal_approx(b.geri_oran(0.2, 1.0), 1.0), "sonda ok doğma çemberine dönmeli")
	var orta: float = b.geri_oran(0.2, 0.5)
	dogrula(orta > 0.8, "yarıda hızla dışa fırlamış olmalı (%.3f)" % orta)
	var onceki: float = 0.0
	for i in range(1, 6):
		var simdi: float = b.geri_oran(0.2, float(i) / 5.0)
		dogrula(simdi >= onceki - 0.00001, "geri sarma eğrisi tekdüze artmalı")
		onceki = simdi


func test_oklar_geri_akar_ve_sure_sonunda_biter() -> void:
	var g := _yeni_geri_sarma()
	if g == null:
		return
	var arena := Arena.new(Vector2(1280, 800))
	var ok := _ok(arena, Yon.SAG, Arena.KALP_VARIS_ORANI)
	var bitis := [0]
	g.bitti.connect(func(): bitis[0] += 1)
	dogrula(not g.aktif, "başlatmadan pasif olmalı")
	g.baslat(arena, [ok])
	dogrula(g.aktif, "baslat ile aktif olmalı")
	var sinyal_var := false
	for sinyal in g.get_signal_list():
		if String(sinyal["name"]) == "bitti":
			sinyal_var = true
	dogrula(sinyal_var, "bitti sinyali olmalı")
	var onceki := ok.oran
	var uzaklik := ok.konum(arena).distance_to(arena.merkez)
	var uzaklasti := false
	var kare := 0
	while g.aktif and kare < 60:
		g.ilerle(DT)
		kare += 1
		if g.aktif:
			dogrula(ok.oran >= onceki - 0.00001, "okun oranı doğma çemberine doğru artmalı")
			onceki = ok.oran
			var yeni_uzaklik := ok.konum(arena).distance_to(arena.merkez)
			if yeni_uzaklik > uzaklik + 0.001:
				uzaklasti = true
			uzaklik = yeni_uzaklik
	dogrula(kare >= 40 and kare <= 45, "0,7 sn yaklaşık 42 karede bitmeli, %d kare" % kare)
	dogrula(uzaklasti, "ok çekirdekten uzaklaşarak geldiği yola dönmeli")
	dogrula(bitis[0] == 1, "bitti bir kez yayılmalı, %d" % bitis[0])
	dogrula(not g.aktif, "bitince pasif olmalı")
	g.ilerle(1.0)
	dogrula(bitis[0] == 1 and not g.aktif, "bitince ilerle bir şey yapmamalı")
	dogrula(not is_instance_valid(ok) or ok.is_queued_for_deletion(), "geri sarılan ok temizlenmeli")
	if is_instance_valid(ok) and not ok.is_queued_for_deletion():
		ok.free()
	g.free()


# Gerçek oyun sahnesiyle deneme akışı: TEMEL PRATIK'te ok çekirdeğe değince ölüm yok, geri sarma
# başlar; süre sonunda deneme aynı yönden yeniden kurulur. Arka arkaya 3 kaçışta da durum OYUN kalır.
func test_oyun_pratik_kacista_olum_yok_ve_deneme_yeniden_kurulur() -> void:
	var sahne: Node = load("res://sahneler/oyun.tscn").instantiate()
	sahne.arena = Arena.new(Vector2(1280, 800))
	sahne.durum = Durum.OYUN
	sahne.kalkan = sahne.get_node("Kalkan")
	sahne.kalkan.ayarla(sahne.arena)
	sahne.oklar = sahne.get_node("Oklar")
	var h := _hayalet_kur()
	sahne.hayalet = h
	sahne.geri_sarma = load(BETIK).new()
	sahne.add_child(sahne.geri_sarma)
	sahne.geri_sarma.bitti.connect(sahne._geri_sarma_bitti)
	h.pratik_sonuc.connect(sahne._pratik_sonuc)
	var o: Ogretici = sahne.ogretici
	dogrula(o.basla("TEMEL", true, Yon.SAG), "TEMEL başlamalı")
	o.ilerle(o.OKUMA_SURESI, false)
	for i in 4:
		o.deneme_yon(o.istenen_yon())
	o.ilerle(o.DENEME_BITIS, false)
	dogrula(o.asama == o.Asama.PRATIK, "TEMEL PRATIK adımına geçmeli (%d)" % o.asama)
	var yon := Yon.SAG
	sahne._pratik_yon = yon
	sahne.hayalet.pratik_baslat(sahne.arena, yon)
	sahne.hayalet.pratik_kalkan_yon = Yon.SOL
	for i in 3:
		# Ok çekirdeğe gelene kadar pratik akışını ilerlet (kaçış _pratik_sonuc'u tetikler).
		var t := 0.0
		while not sahne.geri_sarma.aktif and t < 6.0:
			h.ilerle(DT, 0.0)
			t += DT
		dogrula(sahne.geri_sarma.aktif, "deneme %d: kaçışta geri sarma başlamalı" % (i + 1))
		dogrula(sahne.durum == Durum.OYUN, "deneme %d: değme anında ölüm yok, durum OYUN kalmalı (%d)" % [i + 1, sahne.durum])
		dogrula(o.asama == o.Asama.PRATIK, "deneme %d: öğretici PRATIK'te kalmalı" % (i + 1))
		var kare := 0
		while sahne.geri_sarma.aktif and kare < 90:
			sahne.geri_sarma.ilerle(DT)
			kare += 1
		dogrula(not sahne.geri_sarma.aktif, "deneme %d: geri sarma bitmeli" % (i + 1))
		# Yeniden kurulan denemede aynı yönden taze ok doğmalı.
		var taze: Ok = null
		var t2 := 0.0
		while taze == null and t2 < 2.0:
			h.ilerle(DT, 0.0)
			t2 += DT
			for aday in h.oklar.get_children():
				if not aday.is_queued_for_deletion():
					taze = aday
		dogrula(taze != null and taze.yon == yon and float(taze.oran) > 0.9,
			"deneme %d: aynı başlangıçtan taze ok gelmeli" % (i + 1))
		sahne.hayalet.pratik_kalkan_yon = Yon.SOL
	h.durdur()
	h.free()
	sahne.free()


func test_iptal_sinyal_uretmeden_temizler() -> void:
	var g := _yeni_geri_sarma()
	if g == null:
		return
	var arena := Arena.new(Vector2(1280, 800))
	var ok := _ok(arena, Yon.SOL, Arena.KALP_VARIS_ORANI)
	var bitis := [0]
	g.bitti.connect(func(): bitis[0] += 1)
	g.baslat(arena, [ok])
	dogrula(g.aktif, "iptal öncesi aktif olmalı")
	g.iptal()
	dogrula(not g.aktif and bitis[0] == 0, "iptal bitti sinyali üretmemeli")
	dogrula(not is_instance_valid(ok) or ok.is_queued_for_deletion(), "iptal oku temizlemeli")
	if is_instance_valid(ok) and not ok.is_queued_for_deletion():
		ok.free()
	g.free()


# Pratikte kaçan ok silinmez; GeriSarma onu geldiği yola geri sarabilsin diye sahnede kalır.
func test_pratik_kacista_ok_geri_sarilabilir_kalir() -> void:
	var arena := Arena.new(Vector2(1280, 800))
	var h := _hayalet_kur()
	var sonuclar := []
	h.pratik_sonuc.connect(func(blok: bool, ok: Ok): sonuclar.append([blok, ok]))
	var sonuc := _pratik_sonucunu_bekle(h, arena, Yon.SAG, Yon.SOL, sonuclar)
	dogrula(sonuc.size() == 2 and not bool(sonuc[0]), "yanlış kalkan yönünde ok kaçmalı (blok=false)")
	if sonuc.size() == 2:
		var ok: Ok = sonuc[1]
		dogrula(is_instance_valid(ok) and not ok.is_queued_for_deletion(),
			"kaçan ok geri sarılmak üzere sahnede kalmalı")
		dogrula(ok.oran < Arena.KALP_VARIS_ORANI + 0.001, "ok çekirdeğe varmış olmalı, oran %.3f" % ok.oran)
		var g := _yeni_geri_sarma()
		if g != null:
			var bitis := [0]
			g.bitti.connect(func(): bitis[0] += 1)
			g.baslat(arena, [ok])
			var kare := 0
			while g.aktif and kare < 60:
				g.ilerle(DT)
				kare += 1
			dogrula(bitis[0] == 1 and not g.aktif, "kaçan ok geri sarılıp bitmeli")
			g.free()
	h.durdur()
	h.free()


# Doğru yönde bloklanan ok ise hemen silinir (geri sarma yok).
func test_pratik_blokta_ok_hemen_temizlenir() -> void:
	var arena := Arena.new(Vector2(1280, 800))
	var h := _hayalet_kur()
	var sonuclar := []
	h.pratik_sonuc.connect(func(blok: bool, ok: Ok): sonuclar.append([blok, ok]))
	var sonuc := _pratik_sonucunu_bekle(h, arena, Yon.SAG, Yon.SAG, sonuclar)
	dogrula(sonuc.size() == 2 and bool(sonuc[0]), "doğru kalkan yönünde ok bloklanmalı")
	if sonuc.size() == 2:
		var ok: Ok = sonuc[1]
		dogrula(ok.is_queued_for_deletion(), "bloklanan ok hemen silinmek üzere işaretlenmeli")
	h.durdur()
	h.free()


# Aynı yönden 3 ardışık kaçış: her birinde geri sarma biter, deneme taze okla aynı başlangıçtan
# yeniden kurulur; sonsuz döngü veya çökme olmaz.
func test_ardisik_uc_kacis_denemeyi_yeniden_kurar() -> void:
	var arena := Arena.new(Vector2(1280, 800))
	var h := _hayalet_kur()
	var sonuclar := []
	h.pratik_sonuc.connect(func(blok: bool, ok: Ok): sonuclar.append([blok, ok]))
	var g := _yeni_geri_sarma()
	if g == null:
		h.free()
		return
	var biten := [0]
	g.bitti.connect(func(): biten[0] += 1)
	var kacis := 0
	for i in 3:
		var sonuc := _pratik_sonucunu_bekle(h, arena, Yon.SAG, Yon.SOL, sonuclar)
		dogrula(sonuc.size() == 2 and not bool(sonuc[0]), "deneme %d: ok kaçmalı" % (i + 1))
		if sonuc.size() != 2:
			break
		kacis += 1
		var ok: Ok = sonuc[1]
		dogrula(is_instance_valid(ok) and not ok.is_queued_for_deletion(),
			"deneme %d: ok geri sarılmak üzere kalmalı" % (i + 1))
		g.baslat(arena, [ok])
		var kare := 0
		while g.aktif and kare < 90:
			g.ilerle(DT)
			kare += 1
		dogrula(not g.aktif and biten[0] == i + 1,
			"deneme %d: geri sarma bitmeli (%d kare, %d bitiş)" % [i + 1, kare, biten[0]])
		# Süre sonunda deneme aynı başlangıçtan yeniden kurulur: taze ok doğmayı bekler.
		h.pratik_baslat(arena, Yon.SAG)
		h.pratik_kalkan_yon = Yon.SOL
		var t := 0.0
		var taze: Ok = null
		while taze == null and t < 2.0:
			h.ilerle(DT, 0.0)
			t += DT
			for aday in h.oklar.get_children():
				if not aday.is_queued_for_deletion():
					taze = aday
		dogrula(taze != null and float(taze.oran) > 0.9,
			"deneme %d: taze ok başlangıçtan doğmalı" % (i + 1))
	dogrula(kacis == 3, "üç kaçış da işlenmeli, %d" % kacis)
	dogrula(biten[0] == 3, "üç geri sarma da bitmeli, %d" % biten[0])
	h.durdur()
	h.free()
	g.free()


# Saldırı DENEME adımında (ör. YAGMUR) ok çekirdeğe değince ölüm yok, geri sarma başlar;
# süre sonunda DENEME baştan yeniden kurulur (PLAN.md §57 C).
func test_saldiri_deneme_kacista_geri_sar_ve_yeniden_kur() -> void:
	var sahne: Node = load("res://sahneler/oyun.tscn").instantiate()
	sahne.arena = Arena.new(Vector2(1280, 800))
	sahne.durum = Durum.OYUN
	sahne.kalkan = sahne.get_node("Kalkan")
	sahne.kalkan.ayarla(sahne.arena)
	sahne.oklar = sahne.get_node("Oklar")
	var h := _hayalet_kur()
	sahne.hayalet = h
	sahne.geri_sarma = load(BETIK).new()
	sahne.add_child(sahne.geri_sarma)
	sahne.geri_sarma.bitti.connect(sahne._geri_sarma_bitti)
	h.pratik_sonuc.connect(sahne._pratik_sonuc)
	var o: Ogretici = sahne.ogretici
	dogrula(o.basla("YAGMUR"), "YAGMUR başlamalı")
	o.ilerle(o.SALDIRI_OKUMA_SURESI, false)
	o.ilerle(0.1, true)
	dogrula(o.asama == o.Asama.DENEME, "YAGMUR DENEME adımına geçmeli (%d)" % o.asama)
	sahne._saldiri_denemesini_baslat()
	dogrula(h.deneme_aktif(), "hayalet deneme modunda başlamalı")
	# Kalkanı gelen ilk okun ters yönüne koy ki kesin kaçsın.
	var t := 0.0
	while not sahne.geri_sarma.aktif and t < 8.0:
		for aday in h.oklar.get_children():
			if not aday.is_queued_for_deletion():
				h.pratik_kalkan_yon = Yon.HEPSI[(Yon.HEPSI.find(aday.yon) + 2) % 4]
				break
		h.ilerle(DT, 0.0)
		t += DT
	dogrula(sahne.geri_sarma.aktif, "DENEME'de kaçışta geri sarma başlamalı")
	dogrula(sahne.durum == Durum.OYUN, "DENEME'de ölüm olmamalı, durum OYUN kalmalı (%d)" % sahne.durum)
	dogrula(o.asama == o.Asama.DENEME, "geri sarma sırasında DENEME'de kalmalı")
	var kare := 0
	while sahne.geri_sarma.aktif and kare < 90:
		sahne.geri_sarma.ilerle(DT)
		kare += 1
	dogrula(not sahne.geri_sarma.aktif, "geri sarma bitmeli")
	dogrula(h.deneme_aktif(), "geri sarma bitince DENEME yeniden kurulmalı")
	# Yeniden kurulan DENEME'de taze ok doğmalı.
	var taze: Ok = null
	var t2 := 0.0
	while taze == null and t2 < 3.0:
		h.ilerle(DT, 0.0)
		t2 += DT
		for aday in h.oklar.get_children():
			if not aday.is_queued_for_deletion():
				taze = aday
	dogrula(taze != null and float(taze.oran) > 0.85, "yeniden kurulan DENEME'de taze ok doğmalı")
	h.durdur()
	h.free()
	sahne.free()


# KISKAC DENEME: ayna açılmadan ısırık oku geçilemez (kaçış üretir); ayna açılınca bot kalkanla biter.
func test_kiskac_deneme_ayna_gerektirir() -> void:
	var arena := Arena.new(Vector2(1280, 800))
	var h := _hayalet_kur()
	var kacis := [0]
	h.pratik_sonuc.connect(func(blok: bool, _ok: Ok):
		if not blok:
			kacis[0] += 1
	)
	h.deneme_baslat("KISKAC", 0.0, arena)
	var t := 0.0
	while kacis[0] == 0 and not h.bitti() and t < 10.0:
		var yoldakiler: Array = []
		for o in h.oklar.get_children():
			if not o.is_queued_for_deletion():
				yoldakiler.append(o)
		var hedef := Demo.kalkan_yonu(yoldakiler)
		if hedef != Yon.YOK:
			h.pratik_kalkan_yon = hedef
		h.ilerle(DT, 0.0)
		t += DT
	dogrula(kacis[0] > 0, "Kıskaç DENEME ayna açılmadan geçilememeli (kaçış olmalı)")
	# Şimdi ayna açılarak DENEME bitirilmeli.
	kacis[0] = 0
	h.deneme_baslat("KISKAC", 0.0, arena)
	dogrula(h.deneme_ayna_ac(), "Kıskaç DENEME'de ayna açılabilmeli")
	t = 0.0
	while kacis[0] == 0 and not h.bitti() and t < 12.0:
		var yoldakiler: Array = []
		for o in h.oklar.get_children():
			if not o.is_queued_for_deletion():
				yoldakiler.append(o)
		var hedef := Demo.kalkan_yonu(yoldakiler)
		if hedef != Yon.YOK:
			h.pratik_kalkan_yon = hedef
		h.ilerle(DT, 0.0)
		t += DT
	dogrula(kacis[0] == 0 and h.bitti(), "Kıskaç DENEME ayna açılınca kaçış olmadan bitmeli")
	h.durdur()
	h.free()

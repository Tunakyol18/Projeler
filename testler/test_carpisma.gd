extends TestTemel

# 720x720 arena: kalkan yarıçapı 79.2, kalp yarıçapı 36.

const BETIK := "res://scriptler/carpisma.gd"


func _carpisma() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_dogru_yon_blok() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(79.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.BLOK, "kalkan yarıçapında doğru yön BLOK olmalı")


func test_yanlis_yon_devam() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(79.0, Yon.SAG, Yon.SOL, arena) == c.Sonuc.DEVAM, "kalkan yarıçapında yanlış yön DEVAM olmalı")


func test_uzakta_devam() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(200.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.DEVAM, "kalkana ulaşmamış ok DEVAM olmalı")


func test_kalbe_ulasan_vurus() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(35.0, Yon.SAG, Yon.SOL, arena) == c.Sonuc.VURUS, "kalbe ulaşan ok VURUS olmalı")


func test_son_an_kurtarisi() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(50.0, Yon.SAG, Yon.SAG, arena) == c.Sonuc.BLOK, "kalkan ile kalp arasında kalkan dönerse BLOK olmalı")


func test_karsi_kalkan_sadece_karsi() -> void:
	var c = _carpisma()
	if c == null:
		return
	var arena := Arena.new(Vector2(720, 720))
	dogrula(c.kontrol(79.0, Yon.SOL, Yon.SAG, arena, true) == c.Sonuc.get("KARSI_BLOK", -99), "karşı kalkan açıkken karşıdan gelen ok KARSI_BLOK olmalı")
	dogrula(c.kontrol(79.0, Yon.SOL, Yon.SAG, arena, false) == c.Sonuc.DEVAM, "karşı kalkan kapalıyken karşıdan gelen ok DEVAM olmalı")
	dogrula(c.kontrol(35.0, Yon.YUKARI, Yon.SAG, arena, true) == c.Sonuc.VURUS, "karşı kalkan açıkken yandan gelen ok VURUS olmalı")
	dogrula(c.kontrol(79.0, Yon.SAG, Yon.SAG, arena, true) == c.Sonuc.BLOK, "karşı kalkan açıkken asıl kalkan BLOK vermeli")


func test_ters_yon() -> void:
	var y = load("res://scriptler/yon.gd")
	if not "ters" in y.get_script_method_list().map(func(m): return m["name"]):
		dogrula(false, "Yon.ters yok")
		return
	dogrula(y.ters(Yon.YUKARI) == Yon.ASAGI, "yukarının tersi aşağı")
	dogrula(y.ters(Yon.SAG) == Yon.SOL, "sağın tersi sol")
	dogrula(y.ters(Yon.ASAGI) == Yon.YUKARI, "aşağının tersi yukarı")
	dogrula(y.ters(Yon.SOL) == Yon.SAG, "solun tersi sağ")


# Kullanıcı (2026-12-06): Kıskaç'ta aynayı kullanmazsan ölürsün. Asıl kalkan bir ısırığın yalnızca
# bir okunu durdurabilir: eşi bloklandıysa bu oku asıl kalkan (son anda dönse de) durduramaz.
func test_esi_bloklanan_isirik_oku_asil_kalkanla_durmaz() -> void:
	var c = _carpisma()
	if c == null or not c.has_method("ok_kontrol"):
		dogrula(false, "Carpisma.ok_kontrol yok")
		return
	var arena := Arena.new(Vector2(720, 720))
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.isirik = true
	ok.esi_bloklandi = true
	dogrula(c.ok_kontrol(ok, 50.0, Yon.SAG, arena) == c.Sonuc.DEVAM, "eşi bloklanan ısırık oku asıl kalkanla durmamalı")
	dogrula(c.ok_kontrol(ok, 35.0, Yon.SAG, arena) == c.Sonuc.VURUS, "eşi bloklanan ısırık oku kalbe vurmalı")
	dogrula(c.ok_kontrol(ok, 50.0, Yon.SOL, arena, true) == c.Sonuc.KARSI_BLOK, "ayna (son anda açılsa da) onu durdurmalı")
	ok.free()


# Eşi henüz bloklanmamış ısırık okunda son an kurtarışı geçerli (kalkan geç döndüyse).
func test_isirik_okunda_son_an_kurtarisi() -> void:
	var c = _carpisma()
	if c == null or not c.has_method("ok_kontrol"):
		dogrula(false, "Carpisma.ok_kontrol yok")
		return
	var arena := Arena.new(Vector2(720, 720))
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.isirik = true
	dogrula(c.ok_kontrol(ok, 79.0, Yon.SOL, arena) == c.Sonuc.DEVAM, "kalkan çizgisinde ters kalkan DEVAM")
	dogrula(c.ok_kontrol(ok, 50.0, Yon.SAG, arena) == c.Sonuc.BLOK, "eşi bloklanmamış ısırık oku son anda bloklanmalı")
	ok.free()


# Isırık olmayan oklar eş kuralından etkilenmez.
func test_normal_oka_es_kurali_islemez() -> void:
	var c = _carpisma()
	if c == null or not c.has_method("ok_kontrol"):
		dogrula(false, "Carpisma.ok_kontrol yok")
		return
	var arena := Arena.new(Vector2(720, 720))
	var ok := Ok.new()
	ok.yon = Yon.SAG
	ok.esi_bloklandi = true
	dogrula(c.ok_kontrol(ok, 50.0, Yon.SAG, arena) == c.Sonuc.BLOK, "normal ok son anda dönen kalkanla bloklanmalı")
	ok.free()


# Kıl payı bölgesi (PLAN.md §47): kalbe yakın kısım evet, kalkan çizgisi hayır.
func test_kil_payi_bolgesi() -> void:
	var arena := Arena.new(Vector2(1000, 1000))
	dogrula(Carpisma.kil_payi_mi(arena.kalp_yaricapi + 1.0, arena), "kalbin dibinde kıl payı olmalı")
	dogrula(not Carpisma.kil_payi_mi(arena.kalkan_yaricapi - 1.0, arena), "kalkan çizgisinde kıl payı olmamalı")


func test_kil_payi_yavas_olcek() -> void:
	var c = _carpisma()
	if c == null:
		return
	if not c.has_method("kil_payi_olcek"):
		dogrula(false, "Carpisma.kil_payi_olcek() yok")
		return
	dogrula(is_equal_approx(c.KIL_PAYI_DONMA, 0.06), "KIL_PAYI_DONMA 0.06 olmalı, %.3f" % c.KIL_PAYI_DONMA)
	dogrula(is_equal_approx(c.KIL_PAYI_YAVAS, 0.25), "KIL_PAYI_YAVAS 0.25 olmalı")
	dogrula(is_equal_approx(c.KIL_PAYI_YAVAS_SURE, 0.45), "KIL_PAYI_YAVAS_SURE 0.45 olmalı")
	dogrula(is_equal_approx(c.kil_payi_olcek(0.0), 0.25), "t=0'da ölçek 0.25 olmalı")
	dogrula(is_equal_approx(c.kil_payi_olcek(c.KIL_PAYI_YAVAS_SURE), 1.0), "süre sonunda ölçek 1.0 olmalı")
	dogrula(c.kil_payi_olcek(c.KIL_PAYI_YAVAS_SURE * 0.5) > 0.625, "ease-out yarı yolda doğrusaldakinden büyük olmalı")

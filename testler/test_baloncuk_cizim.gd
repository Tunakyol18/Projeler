extends TestTemel

# Zaman Baloncuğu görselleri (yetenekler spec 2026-12-18 §7.3): açılışta baloncuk çekirdekten
# baloncuk yarıçapına büyür, son saniyede kenar yanıp söner, patlamada ekran kenarına kadar genişleyip
# saydamlaşır, iptal anında gizler. Hepsi _process (canli) ile ilerler; duraklatmada donar.

const YOL := "res://scriptler/baloncuk_cizim.gd"
const EKRAN := Vector2(1000.0, 600.0)


func _kur() -> Node2D:
	var b := ornek_olustur(YOL) as Node2D
	if b != null:
		b.ayarla(Arena.new(EKRAN), EKRAN)
	return b


func _ilerlet(b: Node2D, sure: float, adim := 0.02) -> void:
	var gecen := 0.0
	while gecen < sure - 1e-6:
		var d: float = minf(adim, sure - gecen)
		b._process(d)
		gecen += d


func _balon_r() -> float:
	return ZamanBaloncugu.balon_yaricapi(Arena.new(EKRAN).kalkan_yaricapi)


func test_acilis_buyur() -> void:
	var b := _kur()
	if b == null:
		return
	dogrula(not b.gorunur(), "ac'tan önce baloncuk görünmemeli")
	b.ac()
	dogrula(b.gorunur(), "ac sonra baloncuk görünmeli")
	dogrula(b.yaricap() < 1.0, "açılış 0 yarıçaptan başlamalı, %.1f" % b.yaricap())
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE * 0.5)
	var orta: float = b.yaricap()
	dogrula(orta > 0.0 and orta < _balon_r(), "açılışın ortasında yarıçap 0 ile balon_r arasında olmalı, %.1f" % orta)
	dogrula(b.ortu_alfasi() > 0.0 and b.ortu_alfasi() <= 0.25, "örtü açılırken (0, 0.25] olmalı, %.3f" % b.ortu_alfasi())
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE * 0.5 + 0.02)
	dogrula(is_equal_approx(b.yaricap(), _balon_r()),
		"ACILIS_SURE sonunda yarıçap balon_yaricapi olmalı (%.1f / %.1f)" % [b.yaricap(), _balon_r()])
	dogrula(b.ortu_alfasi() <= 0.25 + 1e-6, "örtü en fazla %%25 olmalı, %.3f" % b.ortu_alfasi())
	b.free()


func test_son_saniye_yanip_sonme() -> void:
	var b := _kur()
	if b == null:
		return
	b.ac()
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE + 0.05)
	b.guncelle(3.0, [], Yon.YUKARI)
	var sakin: float = b.kenar_alfasi()
	b.guncelle(2.5, [], Yon.YUKARI)
	dogrula(is_equal_approx(sakin, b.kenar_alfasi()), "son saniyeden önce kenar yanıp sönmemeli")
	var alfalar: Array[float] = []
	var kalan := 0.98
	while kalan > 0.0:
		b.guncelle(kalan, [], Yon.YUKARI)
		alfalar.append(b.kenar_alfasi())
		kalan -= 0.03
	var en_az: float = alfalar.min()
	var en_cok: float = alfalar.max()
	dogrula(en_cok - en_az > 0.3, "son saniyede kenar alfası zamanla değişmeli (%.2f..%.2f)" % [en_az, en_cok])
	b.free()


func test_patlama_kenara_kadar() -> void:
	var b := _kur()
	if b == null:
		return
	b.ac()
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE + 0.05)
	b.kapat_patlama()
	dogrula(b.gorunur(), "patlama başında baloncuk görünür olmalı")
	_ilerlet(b, ZamanBaloncugu.BITIS_SURE * 0.5)
	var yari_kosegen: float = EKRAN.length() * 0.5
	dogrula(b.yaricap() > _balon_r() and b.yaricap() < yari_kosegen, "patlamanın ortasında yarıçap genişliyor olmalı, %.1f" % b.yaricap())
	dogrula(b.alfa() > 0.0 and b.alfa() < 1.0, "patlamanın ortasında saydamlaşıyor olmalı, %.2f" % b.alfa())
	_ilerlet(b, ZamanBaloncugu.BITIS_SURE * 0.5 - 0.001)
	dogrula(b.yaricap() >= yari_kosegen - 1.0,
		"BITIS_SURE'de yarıçap ekran köşegeninin yarısına ulaşmalı (%.1f / %.1f)" % [b.yaricap(), yari_kosegen])
	dogrula(b.alfa() < 0.02, "BITIS_SURE'de alfa 0'a inmeli, %.3f" % b.alfa())
	_ilerlet(b, 0.05)
	dogrula(not b.gorunur(), "patlama bitince baloncuk gizlenmeli")
	b.free()


func test_iptal_aninda_gizler() -> void:
	var b := _kur()
	if b == null:
		return
	b.ac()
	_ilerlet(b, 0.1)
	b.iptal()
	dogrula(not b.gorunur() and b.ortu_alfasi() == 0.0, "iptal açılışta anında gizlemeli")
	b.ac()
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE + 0.05)
	b.guncelle(2.0, [{ "yon": Yon.SAG, "t": 0.1 }], Yon.SAG)
	b.kapat_patlama()
	_ilerlet(b, 0.05)
	b.iptal()
	dogrula(not b.gorunur() and b.alfa() == 0.0, "iptal patlamada da anında gizlemeli")
	b.free()


# Duraklatmada (canli false) açılış ve patlama donar.
func test_duraklatmada_donar() -> void:
	var b := _kur()
	if b == null:
		return
	b.ac()
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE * 0.5)
	var r: float = b.yaricap()
	b.canli = false
	_ilerlet(b, 1.0)
	dogrula(is_equal_approx(r, b.yaricap()), "duraklatmada açılış donmalı")
	b.canli = true
	_ilerlet(b, ZamanBaloncugu.ACILIS_SURE)
	b.kapat_patlama()
	b.canli = false
	_ilerlet(b, 1.0)
	dogrula(b.gorunur(), "duraklatmada patlama donmalı")
	b.free()


# Baloncuktaki ok: yavaşlama oranından soğuk ton ve uzayan iz (Ok.baloncukta / Ok.yavas_oran).
func test_ok_soguk_ton() -> void:
	var ok := Ok.new()
	dogrula(not ok.baloncukta and ok.yavas_oran == 1.0, "ok baloncuk dışında başlamalı")
	dogrula(ok.soguk_orani() == 0.0 and ok.iz_carpani() == 1.0, "baloncuk dışında ton ve iz normal olmalı")
	ok.baloncukta = true
	ok.yavas_oran = ZamanBaloncugu.ULTI_YAVAS
	dogrula(ok.soguk_orani() > 0.9, "baloncuğun içinde soğuk ton tam olmalı, %.2f" % ok.soguk_orani())
	dogrula(ok.iz_carpani() > 1.5, "baloncuğun içinde iz uzamalı, %.2f" % ok.iz_carpani())
	ok.baloncukta = false
	ok.yavas_oran = 1.0
	dogrula(ok.soguk_orani() == 0.0, "baloncuktan çıkınca ton normale dönmeli")
	ok.free()


# Ulti saati (2026-12-19): akrep ve yelkovan önce hızlı döner, sonra ikisi birden aniden yavaşlar, saat solar.
func _acisal_hiz(t0: float, t1: float) -> Vector2:
	var s: Script = load(YOL)
	var a0: Vector2 = s.saat_acilari(t0)
	var a1: Vector2 = s.saat_acilari(t1)
	return (a1 - a0) / (t1 - t0)


func test_saat_hizli_sonra_yavas() -> void:
	var s: Script = load(YOL)
	if s == null or not s.has_method("saat_acilari"):
		dogrula(false, "BaloncukCizim.saat_acilari yok")
		return
	var hizli: Vector2 = _acisal_hiz(0.1, 0.2)
	var t_yavas: float = s.SAAT_HIZLI + s.SAAT_FREN + 0.05
	var yavas: Vector2 = _acisal_hiz(t_yavas, t_yavas + 0.1)
	dogrula(hizli.y > yavas.y * 20.0, "yelkovan frenle 20 kattan çok yavaşlamalı (%.2f → %.3f)" % [hizli.y, yavas.y])
	dogrula(hizli.x > yavas.x * 10.0, "akrep de yavaşlamalı (%.2f → %.3f)" % [hizli.x, yavas.x])
	dogrula(hizli.y > hizli.x, "yelkovan akrepten hızlı dönmeli")


func test_saat_solar_ve_donar() -> void:
	var b := _kur()
	if b == null or not b.has_method("saat_alfasi"):
		dogrula(false, "BaloncukCizim.saat_alfasi yok")
		if b != null:
			b.free()
		return
	b.ac()
	_ilerlet(b, 0.1)
	dogrula(b.saat_alfasi() > 0.0, "ulti açılınca saat görünmeli")
	b.canli = false
	_ilerlet(b, 5.0)
	dogrula(b.saat_alfasi() > 0.0, "duraklatmada saat donmalı")
	b.canli = true
	_ilerlet(b, b.SAAT_HIZLI + b.SAAT_FREN + b.SAAT_SOLMA + 0.05)
	dogrula(is_equal_approx(b.saat_alfasi(), 0.0), "süre sonunda saat solmalı")
	b.free()

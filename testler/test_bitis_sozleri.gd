extends TestTemel

# BitisSozleri: durum havuzları, tekrar engeli, kilometre taşı ilk rekorları (250/500/1000/2000+),
# %20 ücretsiz devam ("Burdan Bırakamazsın, İzin Vermiyorum"), ağlayan eski rekor ve hayal kırıklığı.

const BETIK := "res://scriptler/bitis_sozleri.gd"


func _olustur() -> Object:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	var betik: Script = load(BETIK)
	return betik.new()


func _sabit_rng(tohum: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	return rng


func test_hayal_kirikligi_en_yuksek_oncelikli() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(7)
	# Ücretsiz devam kullanıldıktan sonra yeni rekor kırılmadıysa her zaman hayal kırıklığı.
	for i in 10:
		var sonuc: Dictionary = s.sec("yakin", 95, 100, false, true, rng)
		dogrula(sonuc["anahtar"] == "SOZ_HAYAL_KIRIKLIGI",
			"devam sonrası rekor kırılmazsa SOZ_HAYAL_KIRIKLIGI gelmeli, '%s' geldi" % sonuc["anahtar"])
		dogrula(sonuc["hayal_kirikligi"] == true, "hayal_kirikligi true olmalı")
		dogrula(sonuc["ucretsiz_devam"] == false, "ikinci ücretsiz devam verilmemeli")
		dogrula(sonuc["aglayan_rekor"] == false, "hayal kırıklığında ağlayan rekor olmamalı")
	# Ama devam sonrası yeni rekor kırıldıysa özel zafer sözü (SOZ_BILIYORDUM) gelir.
	var rekor_sonuc: Dictionary = s.sec("rekor", 120, 100, true, true, rng)
	dogrula(rekor_sonuc["anahtar"] == "SOZ_BILIYORDUM",
		"devam sonrası rekor kırılınca SOZ_BILIYORDUM gelmeli, '%s' geldi" % rekor_sonuc["anahtar"])
	dogrula(rekor_sonuc["hayal_kirikligi"] == false, "rekor kırılınca hayal_kirikligi false olmalı")
	dogrula(rekor_sonuc["ucretsiz_devam"] == false, "devam sonrası yeni ücretsiz devam olmamalı")


func test_kilometre_tasi_ilk_rekorlari() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(11)
	# İlk kez 250, 500, 1000, 2000+ geçilince en yüksek aşılan eşik seçilir.
	var r250: Dictionary = s.sec("rekor", 260, 240, true, false, rng)
	dogrula(r250["anahtar"] == "SOZ_ESIK_250", "240->260 için SOZ_ESIK_250 bekleniyor, '%s'" % r250["anahtar"])
	var r500: Dictionary = s.sec("rekor", 510, 499, true, false, rng)
	dogrula(r500["anahtar"] == "SOZ_ESIK_500", "499->510 için SOZ_ESIK_500 bekleniyor, '%s'" % r500["anahtar"])
	var r1000: Dictionary = s.sec("rekor", 1000, 800, true, false, rng)
	dogrula(r1000["anahtar"] == "SOZ_ESIK_1000", "800->1000 için SOZ_ESIK_1000 bekleniyor, '%s'" % r1000["anahtar"])
	var r2000: Dictionary = s.sec("rekor", 2150, 950, true, false, rng)
	dogrula(r2000["anahtar"] == "SOZ_ESIK_2000", "950->2150 en yüksek eşik SOZ_ESIK_2000 olmalı, '%s'" % r2000["anahtar"])
	# Aynı eşik zaten geçilmişse normal rekor havuzu gelir.
	var tekrar_250: Dictionary = s.sec("rekor", 320, 260, true, false, rng)
	dogrula(tekrar_250["anahtar"].begins_with("SOZ_REKOR_"),
		"eski rekor zaten >= 250 iken normal rekor sözü gelmeli, '%s'" % tekrar_250["anahtar"])
	# İlk oyun (eski_rekor == 0) 250'yi aşsa bile eşik mesajı vermez (veya verir mi? Tasarım: eski_rekor > 0).
	var ilk_oyun: Dictionary = s.sec("rekor", 300, 0, true, false, rng)
	dogrula(ilk_oyun["anahtar"].begins_with("SOZ_REKOR_"),
		"eski_rekor == 0 iken normal rekor havuzu kullanılmalı, '%s'" % ilk_oyun["anahtar"])


func test_nadir_ucretsiz_devam_ihtimali_ve_tek_seferlik() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(42)
	var devam_sayisi := 0
	var deneme := 400
	for i in deneme:
		var sonuc: Dictionary = s.sec("yakin", 95, 100, false, false, rng)
		if sonuc["ucretsiz_devam"]:
			devam_sayisi += 1
			dogrula(sonuc["anahtar"] == "SOZ_IZIN_VERMIYORUM",
				"ucretsiz_devam true iken anahtar SOZ_IZIN_VERMIYORUM olmalı")
	var oran: float = float(devam_sayisi) / float(deneme)
	dogrula(oran >= 0.12 and oran <= 0.28,
		"ücretsiz devam oranı ~%%20 olmalı, %.3f geldi (%d/%d)" % [oran, devam_sayisi, deneme])
	# yakin dışındaki türlerde ücretsiz devam asla tetiklenmemeli.
	for tur: String in ["rekor", "erken", "normal"]:
		for j in 50:
			var r: Dictionary = s.sec(tur, 50, 100, tur == "rekor", false, rng)
			dogrula(not r["ucretsiz_devam"], "%s türünde ücretsiz devam gelmemeli" % tur)


func test_havuzlar_ardisik_tekrar_etmez() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(99)
	for tur: String in ["rekor", "erken", "normal"]:
		var onceki := ""
		for i in 25:
			var sonuc: Dictionary = s.sec(tur, 120, 100, tur == "rekor", false, rng)
			dogrula(sonuc["anahtar"] != onceki,
				"%s havuzunda ardışık tekrar oldu: %s" % [tur, onceki])
			onceki = sonuc["anahtar"]
	# yakin havuzunda ücretsiz devam dışındaki normal sözler de arka arkaya tekrar etmemeli.
	var yakin_onceki := ""
	for i in 40:
		var sonuc: Dictionary = s.sec("yakin", 95, 100, false, false, rng)
		if not sonuc["ucretsiz_devam"]:
			dogrula(sonuc["anahtar"] != yakin_onceki,
				"yakin havuzunda ardışık tekrar oldu: %s" % yakin_onceki)
			yakin_onceki = sonuc["anahtar"]


func test_aglayan_rekor_bayragi() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(123)
	var goruldu := false
	for i in 40:
		var sonuc: Dictionary = s.sec("rekor", 120, 100, true, false, rng)
		if sonuc["anahtar"] == "SOZ_REKOR_2":
			goruldu = true
			dogrula(sonuc["aglayan_rekor"] == true, "SOZ_REKOR_2 için aglayan_rekor true olmalı")
		else:
			dogrula(sonuc["aglayan_rekor"] == false, "diğer sözlerde aglayan_rekor false olmalı")
	dogrula(goruldu, "40 rekor seçiminde SOZ_REKOR_2 en az bir kez çıkmalı")
	# eski_rekor == 0 iken ağlayacak eski rekor yok!
	var sifir_aglama := false
	for i in 30:
		var r: Dictionary = s.sec("rekor", 50, 0, true, false, rng)
		if r["aglayan_rekor"]:
			sifir_aglama = true
	dogrula(not sifir_aglama, "eski_rekor == 0 iken aglayan_rekor false olmalı")


func test_ucretsiz_hak_yoksa_nadir_devam_cikmaz() -> void:
	var s := _olustur()
	if s == null:
		return
	var rng := _sabit_rng(42)
	for i in 120:
		var sonuc: Dictionary = s.sec("yakin", 95, 100, false, false, rng, false)
		dogrula(not sonuc["ucretsiz_devam"], "ucretsiz_hak_var=false iken ücretsiz devam çıkmamalı")
		dogrula(sonuc["anahtar"] != "SOZ_HAYAL_KIRIKLIGI" and sonuc["anahtar"] != "SOZ_BILIYORDUM",
			"ucretsiz_tepki=false iken özel ücretsiz devam tepkisi gelmemeli: %s" % sonuc["anahtar"])

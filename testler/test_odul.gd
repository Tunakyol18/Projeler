extends TestTemel

# Ödül döngüsü (PLAN.md §44): çubuk sayıları ve saf dolum hesabı. Oyun ayarı sayıları yalnızca
# Odul'da; burada hedefin büyümesi, tavanı ve dolum adımları sınanır.


func test_hedef_buyur_ve_tavanda_sabitlenir() -> void:
	dogrula(Odul.hedef(0) == 20, "hedef(0) 20 olmalı, %d" % Odul.hedef(0))
	dogrula(Odul.hedef(1) == 25, "hedef(1) 25 olmalı, %d" % Odul.hedef(1))
	dogrula(Odul.hedef(16) == 100, "hedef(16) tavanda 100 olmalı, %d" % Odul.hedef(16))
	dogrula(Odul.hedef(50) == 100, "hedef(50) 100 olmalı, %d" % Odul.hedef(50))
	dogrula(Odul.hedef(-3) == 20, "negatif sayı 0 gibi sayılmalı, %d" % Odul.hedef(-3))


func test_sifir_ekleme_bos_adim_doner() -> void:
	var h := Odul.hesapla(0, 0, 0)
	var adimlar: Array = h["adimlar"]
	dogrula(adimlar.is_empty(), "0 eklemede adım olmamalı, %d geldi" % adimlar.size())
	dogrula(int(h["dolum"]) == 0, "dolum 0 kalmalı, %d" % int(h["dolum"]))
	dogrula(int(h["sayi"]) == 0, "sayı 0 kalmalı, %d" % int(h["sayi"]))
	dogrula(int(h["kazanilan"]) == 0, "0 eklemede doluş yok, %d" % int(h["kazanilan"]))
	dogrula(int(h["hedef"]) == 20, "hedef 20 olmalı, %d" % int(h["hedef"]))


func test_bir_dolus_ve_kalan_dolum() -> void:
	var h := Odul.hesapla(0, 0, 30)
	dogrula(int(h["kazanilan"]) == 1, "30 blokta 1 doluş olmalı, %d" % int(h["kazanilan"]))
	dogrula(int(h["dolum"]) == 10, "yeni çubukta 10 blok kalmalı, %d" % int(h["dolum"]))
	dogrula(int(h["sayi"]) == 1, "çubuk sayısı 1 olmalı, %d" % int(h["sayi"]))
	dogrula(int(h["hedef"]) == 25, "yeni hedef 25 olmalı, %d" % int(h["hedef"]))
	var adimlar: Array = h["adimlar"]
	dogrula(adimlar.size() == 2, "2 adım olmalı, %d" % adimlar.size())
	if adimlar.size() == 2:
		var ilk: Dictionary = adimlar[0]
		var ikinci: Dictionary = adimlar[1]
		dogrula(bool(ilk["doldu"]) and int(ilk["bas"]) == 0 and int(ilk["son"]) == 20 and int(ilk["hedef"]) == 20,
			"ilk adım 0→20 dolu olmalı: %s" % [ilk])
		dogrula(not bool(ikinci["doldu"]) and int(ikinci["bas"]) == 0 and int(ikinci["son"]) == 10 and int(ikinci["hedef"]) == 25,
			"ikinci adım 0→10 yarım olmalı: %s" % [ikinci])


func test_tam_dolan_cubuk_sifirlanir() -> void:
	var h := Odul.hesapla(15, 0, 5)
	dogrula(int(h["kazanilan"]) == 1, "5 blokla çubuk tam dolmalı, %d" % int(h["kazanilan"]))
	dogrula(int(h["dolum"]) == 0, "dolan çubuk 0'da başlamalı, %d" % int(h["dolum"]))
	dogrula(int(h["sayi"]) == 1, "sayı 1 olmalı, %d" % int(h["sayi"]))
	dogrula((h["adimlar"] as Array).size() == 1, "tek adımda dolmalı, %d adım" % (h["adimlar"] as Array).size())


func test_art_arda_iki_dolus() -> void:
	var h := Odul.hesapla(0, 0, 70)
	dogrula(int(h["kazanilan"]) == 2, "70 blokta 2 doluş olmalı, %d" % int(h["kazanilan"]))
	dogrula(int(h["dolum"]) == 25 and int(h["sayi"]) == 2, "2. çubukta 25 blok olmalı: %d, %d" % [int(h["dolum"]), int(h["sayi"])])
	dogrula(int(h["hedef"]) == 30, "3. çubuğun hedefi 30 olmalı, %d" % int(h["hedef"]))
	dogrula((h["adimlar"] as Array).size() == 3, "3 adım olmalı, %d" % (h["adimlar"] as Array).size())


func test_tavan_ustunde_toplam_blok_korunur() -> void:
	var h := Odul.hesapla(99, 50, 1)
	dogrula(int(h["kazanilan"]) == 1, "tavandaki çubuk taşmayla dolmalı, %d" % int(h["kazanilan"]))
	dogrula(int(h["dolum"]) == 0 and int(h["sayi"]) == 51, "yeni çubuk 0'da başlamalı: %d, %d" % [int(h["dolum"]), int(h["sayi"])])
	var toplam := 0
	for adim: Dictionary in h["adimlar"]:
		toplam += int(adim["son"]) - int(adim["bas"])
	dogrula(toplam == 1, "adımlardaki toplam blok eklenene eşit olmalı, %d" % toplam)


# Bozuk dosyadan taşan dolum hedefin bir eksiğine kırpılır; hesap yine taşmaz.
func test_dolum_hedefe_kirpilir() -> void:
	var h := Odul.hesapla(500, 0, 5)
	dogrula(int(h["kazanilan"]) == 1, "kırpılan dolumla çubuk dolmalı, %d" % int(h["kazanilan"]))
	dogrula(int(h["dolum"]) == 4 and int(h["sayi"]) == 1, "kalan 4 blok / 2. çubuk olmalı: %d, %d" % [int(h["dolum"]), int(h["sayi"])])


# --- Oyun kancaları (PLAN.md §44): çift sayım yok, rekor bir kez, çarpan koşu boyunca ---

func _oyun() -> Node2D:
	return load("res://scriptler/oyun.gd").new()


# Otomatik yükleme Kayit'ı sıfırlar: günün ilk oyunu hakkı tüketilmiş sayılır.
func _kayit_sifirla() -> void:
	Kayit.cubuk_dolum = 0
	Kayit.cubuk_sayisi = 0
	Kayit.cubuk_son_gun = Time.get_date_string_from_system()
	Kayit.mavi_ok = 0
	Kayit.rekor = 0


func test_iki_olum_arada_devam_cift_saymaz() -> void:
	_kayit_sifirla()
	var o := _oyun()
	o._kosu_basi_rekor = 0
	o.skor = 10
	var h1: Dictionary = o._cubuga_ekle()
	o.skor = 25
	var h2: Dictionary = o._cubuga_ekle()
	dogrula(int(h1["eklenen"]) == 20, "ilk ekleme 10 blok + 10 rekor ikramiyesi olmalı, %d" % int(h1["eklenen"]))
	dogrula(int(h2["eklenen"]) == 15, "ikinci ekleme yalnız yeni 15 blok olmalı, %d" % int(h2["eklenen"]))
	dogrula(bool(h1["rekor_ikramiyesi"]) and not bool(h2["rekor_ikramiyesi"]),
		"rekor ikramiyesi koşu başına bir kez verilmeli")
	dogrula(int(h1["eklenen"]) + int(h2["eklenen"]) == 35, "toplam blok 25 + 10 olmalı")
	dogrula(Kayit.mavi_ok == 1, "ilk çubuk dolunca 1 mavi ok gelmeli, %d" % Kayit.mavi_ok)
	o.free()
	_kayit_sifirla()


func test_carpan_kosu_boyunca_ayni_kalir() -> void:
	_kayit_sifirla()
	Kayit.cubuk_son_gun = ""  # Günün ilk oyunu.
	var o := _oyun()
	o._kosu_basi_rekor = 0
	o.skor = 10
	var h1: Dictionary = o._cubuga_ekle()
	dogrula(int(h1["eklenen"]) == 30, "10 blok ×2 + 10 rekor = 30 olmalı, %d" % int(h1["eklenen"]))
	dogrula(bool(h1["gunun_ilki"]), "günün ilki bayrağı açık olmalı")
	dogrula(not Kayit.gunun_ilki_mi(Time.get_date_string_from_system()), "gün işaretlenmiş olmalı")
	o.skor = 20
	var h2: Dictionary = o._cubuga_ekle()
	dogrula(int(h2["eklenen"]) == 20, "devam eden koşuda da ×2 uygulanmalı, %d" % int(h2["eklenen"]))
	dogrula(int(h1["eklenen"]) + int(h2["eklenen"]) == 50, "toplam 20×2 + 10 = 50 olmalı")
	o.free()
	_kayit_sifirla()


# 0 skorla ölmek günün ilk oyunu hakkını yakmaz.
func test_sifir_skor_gunun_ilki_hakkini_yakmaz() -> void:
	_kayit_sifirla()
	Kayit.cubuk_son_gun = ""
	var o := _oyun()
	o.skor = 0
	var h0: Dictionary = o._cubuga_ekle()
	dogrula(int(h0["eklenen"]) == 0, "0 skorda hiç blok eklenmemeli, %d" % int(h0["eklenen"]))
	dogrula(o._kosu_carpani == 0, "bloksuz ekleme çarpanı belirlememeli, %d" % o._kosu_carpani)
	o.skor = 10
	var h1: Dictionary = o._cubuga_ekle()
	dogrula(int(h1["eklenen"]) == 30, "sonraki bloklu ekleme ×2 almalı, %d" % int(h1["eklenen"]))
	o.free()
	_kayit_sifirla()


func test_bolumde_cubuk_yok() -> void:
	_kayit_sifirla()
	var o := _oyun()
	o.bolum_adi = "KISKAC"
	o.skor = 10
	var h: Dictionary = o._cubuga_ekle()
	dogrula(h.is_empty(), "bölümde çubuk eklenmemeli")
	dogrula(o._cubuga_sayilan == 0, "bölümde sayaç değişmemeli, %d" % o._cubuga_sayilan)
	dogrula(Kayit.cubuk_dolum == 0, "bölüm çubuğa dokunmamalı")
	o.free()


# Bitiş seçenekleri: bu ölümün kazançları bakiyeden düşülüp "bakiye_once" verilir.
func test_bitis_secenekleri_cubuk_ve_bakiye_once() -> void:
	_kayit_sifirla()
	Kayit.mavi_ok = 7
	var o := _oyun()
	o._kosu_basi_rekor = 0
	o.skor = 30
	o._son_cubuk = {"kazanilan": 2}
	var s: Dictionary = o._bitis_hazirla()
	dogrula(int(s["bakiye_once"]) == 5, "bakiye_once 7-2 = 5 olmalı, %d" % int(s["bakiye_once"]))
	dogrula(s.has("cubuk") and s.has("biten_gorevler"), "seçeneklerde çubuk ve biten görevler listesi olmalı")
	o.free()
	_kayit_sifirla()


# Yarıda bırakılan koşu da çubuğa eklenir (menüden çıkışta ilerleme kaybolmaz).
func test_yarim_kosu_cubuga_eklenir() -> void:
	_kayit_sifirla()
	var o := _oyun()
	o.durum = Durum.OYUN
	o._kosu_basi_rekor = 100  # Rekor ikramiyesi karışmasın.
	o.skor = 12
	o._yarim_kosuyu_kaydet()
	dogrula(o._cubuga_sayilan == 12, "yarıda kalan koşu sayılmalı, %d" % o._cubuga_sayilan)
	dogrula(Kayit.cubuk_dolum == 12, "12 blok çubukta birikmeli, %d" % Kayit.cubuk_dolum)
	o.free()
	_kayit_sifirla()


# Görev ödülleri artık kendiliğinden toplanmaz (2026-12-12): ölümde biten görev "toplanmamış" kalır,
# bakiye yalnızca çubuktan kazanılan kadar artar, bitenler bitiş ekranına "biten_gorevler" ile verilir.
func test_olum_biten_gorevleri_toplanmaz() -> void:
	_kayit_sifirla()
	Kayit.gorev_sayaclari = {}
	Kayit.toplanan_gorevler.clear()
	var o := _oyun()
	o._kosu_basi_rekor = 100
	o.skor = 30
	o._gorev_bitti(Kayit.sayac_en_az("skor_tek", 30, false))
	dogrula(o._kosuda_bitenler.has("GOREV_SKORK_1"),
		"koşuda biten görev listede olmalı: %s" % [o._kosuda_bitenler])
	Kayit.mavi_ok = 1  # Bu ölümde yalnızca çubuktan 1 mavi ok geldi.
	o._son_cubuk = {"kazanilan": 1}
	var s: Dictionary = o._bitis_hazirla()
	dogrula(int(s["bakiye_once"]) == 0,
		"bakiye_once yalnız çubuk kazancını düşmeli, %d" % int(s["bakiye_once"]))
	dogrula(not Kayit.toplanan_gorevler.has("GOREV_SKORK_1"),
		"ölümde görev kendiliğinden toplanmamalı: %s" % [Kayit.toplanan_gorevler])
	var bitenler: Array = s["biten_gorevler"]
	dogrula(bitenler.has("GOREV_SKORK_1"), "biten görevler seçeneklerde olmalı: %s" % [bitenler])
	dogrula(not s.has("gorev_odulleri"), "gorev_odulleri anahtarı kalkmalı")
	o.free()
	_kayit_sifirla()
	Kayit.toplanan_gorevler.clear()


# Yeni koşuda biten liste temizlenir; devam ederken (yeni koşu sayılmaz) korunur.
func test_yeni_kosu_bitenleri_temizler() -> void:
	_kayit_sifirla()
	var o := _oyun()
	o._kosu_basi_rekor = 100
	var bitenler: Array[String] = ["GOREV_SKORK_1"]
	o._kosuda_bitenler = bitenler
	o._son_cubuk = {"kazanilan": 0}
	var s: Dictionary = o._bitis_hazirla()
	dogrula((s["biten_gorevler"] as Array).has("GOREV_SKORK_1"),
		"devam eden koşuda bitenler korunmalı: %s" % [s["biten_gorevler"]])
	o._yeni_kosu_temizle()
	dogrula(o._kosuda_bitenler.is_empty(), "yeni koşuda bitenler temizlenmeli: %s" % [o._kosuda_bitenler])
	o.free()
	_kayit_sifirla()


# Bölümler'de geçilen her yeni seviye "Bölümler'de bir seviye geç" görevine +1 yazar; koşunun
# başladığı seviye ve aynı seviyeden yeniden başlama sayılmaz (PLAN.md §44).
func test_bolum_seviye_gorevi_gecilen_seviyeyi_sayar() -> void:
	_kayit_sifirla()
	Kayit.gorev_sayaclari = {}
	var o := _oyun()
	o.bolum_adi = "YAGMUR"
	o._bolum_baslangic_seviye = 2
	o.seviye_gorevini_say(2)  # Koşunun başladığı seviye: sayılmaz.
	dogrula(Kayit.sayac("bolum_seviye") == 0, "başlangıç seviyesi sayılmamalı, %d" % Kayit.sayac("bolum_seviye"))
	o.seviye_gorevini_say(3)
	dogrula(Kayit.sayac("bolum_seviye") == 1, "geçilen seviye +1 yazmalı, %d" % Kayit.sayac("bolum_seviye"))
	o.seviye_gorevini_say(3)  # Aynı seviye yeniden: sayılmaz.
	dogrula(Kayit.sayac("bolum_seviye") == 1, "aynı seviye ikinci kez sayılmamalı, %d" % Kayit.sayac("bolum_seviye"))
	o.seviye_gorevini_say(4)
	dogrula(Kayit.sayac("bolum_seviye") == 2, "ikinci yeni seviye +1 daha yazmalı, %d" % Kayit.sayac("bolum_seviye"))
	o.free()
	_kayit_sifirla()

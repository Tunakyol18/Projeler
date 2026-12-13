extends Node2D

# Oyunun kök düğümü: durumları (menü/oyun/duraklama/bitti) yönetir, arenayı ekran
# boyutuna göre kurar, girdiyi kalkana iletir, okları ilerletir ve çarpışmaları değerlendirir.
# Oyun mantığı yalnızca OYUN durumunda ilerler; bu yüzden duraklatma tek bir kontrolle olur.

const TUS_YONLERI := {
	KEY_UP: Yon.YUKARI, KEY_W: Yon.YUKARI,
	KEY_RIGHT: Yon.SAG, KEY_D: Yon.SAG,
	KEY_DOWN: Yon.ASAGI, KEY_S: Yon.ASAGI,
	KEY_LEFT: Yon.SOL, KEY_A: Yon.SOL,
}
const BITIS_GECIKMESI := 0.5  # Bölüm tamamlanınca bitiş ekranına kadar.
const KAYBETME_SONRASI := 0.15  # Kaybetme canlandırması bittikten sonra bitiş ekranına kadar.
# Hızlı tekrar (PLAN.md §47): bitiş ekranı sarsıntı biter bitmez açılır, kalp arkada kırılmaya devam eder.
const BITIS_ACILIS := Kaybetme.SARSINTI_SURESI
const GERI_SAYIM_ADIMI := 0.6
const GUVENLI_ALAN_KONTROL_ARALIGI := 0.5
const GERI_TUSU_TEKRAR_MS := 250
const GERCEK_SOLUK := 0.2          # Hayalet gösterimde gerçek ok/uyarı saydamlığı.
const GERCEK_BELIRME := 0.3        # "Sıra sende!"de gerçek okların tekrar belirme süresi (sn).
const TITRESIM_KIL_PAYI_MS := 35   # Kıl payı titreşimi (ms).
const TITRESIM_SERI_MS := 20       # Seri basamağı titreşimi (ms).


var arena: Arena
var kaydirma: KaydirmaAlgilayici
var durum: int = Durum.MENU
var skor := 0
var gecen_sure := 0.0  # Yalnızca OYUN durumunda artar; zorluk buna bağlı.
var cifte := CifteKalkan.new()
var savurma := KalkanSavurmasi.new()  # Kalkan savurması eşyası (PLAN.md §43).
var seri := SeriSayaci.new()  # Kaçırmadan blok serisi (PLAN.md §47); yalnız ana oyunda sayar.
var _donma_kalan := 0.0       # Kıl payının kısa donması (sn).
var _zaman_olcegi := 1.0      # Kıl payı ağır çekim ölçeği (yalnızca oklar ve üretici).
var _yavas_gecen := -1.0      # >= 0 iken ağır çekimden 1.0'a çıkış sürüyor (gerçek zaman).
var savurma_dolum: int = Esyalar.SAVURMA_DOLUM  # Savurma yeteneğinin dolumu (blok); koşu dolu başlar.
var _savurma_odendi := false  # Bu koşuda savurma için stoktan 1 düştü mü (sonraki kullanımlar bedava).
var ogretici := Ogretici.new()
var kiskac_uyarisi := YanipSonme.new()
var _soluk_tween: Tween
var _ogretici_saldiri := ""  # Öğretici açıldığında kartın taşıdığı saldırı adı.
var _ogretici_kuyrugu: Array[String] = []  # Açık öğreticiden sonra art arda oynayacaklar (halka + saldırı).
var _ogretici_asama: int = Ogretici.Asama.YOK  # Ekrana en son uygulanan öğretici adımı.
var _ogretici_sayfa := 0
const RUSH_E_ADI := "RUSH_E"  # bolum_adi: Rush E modu (özel dal).
var bolum_adi := ""        # Boşsa ana oyun; doluysa o saldırının bölümü oynanıyor (PLAN.md §40).
var bolum_seviye := 0      # Bölümde o an oynanan seviye (0 tabanlı; seviye sayısı = boss).
var bolum_akisi  # BolumAkisi ya da RushEAkisi (aynı arayüz).
var rush_e_secim: Control  # Şarkı seçim paneli (arayuz/rush_e_secim.gd).
var rush_calar: RushECalar  # Rush E modu (özel dal `rush-e`): eşlik + blokta çalan notalar.
var _rush_isabet := 0       # Rush E: bloklanan ok sayısı.
var _rush_kacirilan := 0    # Rush E: kaçan ok sayısı (ölüm yok).
var _rush_gecisi := false   # Menü geçişi bitince Rush E başlasın (OYNA yerine).
var _bolum_rng := RandomNumberGenerator.new()
var _bitis_sozleri: BitisSozleri = BitisSozleri.new()
var _bitis_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ucretsiz_devam_kullanildi: bool = false
var _ucretsiz_tepki_bekliyor: bool = false
var _mavi_devam_sayisi: int = 0
var _kosu_basi_rekor: int = 0
var _zafer_basarimlari: Array[String] = []  # Boss zaferinde yeni açılan başarımlar (bitiş ekranı yazar).
var _gorevler_duraklatmadan := false       # Görevler ekranı duraklatmadan mı açıldı (kapanınca oraya döner).
var _geri_sayim_no := 0  # Değişince süren geri sayım iptal olur.
var _son_guvenli_alan := Rect2()
var _son_ekran_boyutu := Vector2()
var _guvenli_alan_sayaci := 0.0
var _son_geri_tusu_ms := -100000
var _geciste := false
var _gecis_suresi := 0.0
# Mağaza eşyaları (PLAN.md §43): bu koşuda kullanılanlar (en çok OYUN_BASI_AZAMI), başlangıç
# penceresinin kalan süresi ve mavi ok şansı bayrağı.
var _kullanilan_esyalar: Array[String] = []
var _esya_penceresi_var := false
var _esya_penceresi_kalan := 0.0
var _mavi_sans_etkin := false
# Ödül döngüsü (PLAN.md §44): çubuğa sayılan skor, rekor ikramiyesi bayrağı, koşunun çarpanı
# (0 = henüz belirlenmedi), bitiş ekranına verilecek sonuçlar.
var _cubuga_sayilan := 0
var _rekor_ikramiyesi_verildi := false
var _kosu_carpani := 0
var _son_cubuk: Dictionary = {}
# Bu koşuda biten görev/başarım id'leri (PLAN.md §44, 2026-12-12): ödül kendiliğinden toplanmaz;
# bitiş ekranı yalnızca bu listeyi "Görev Tamam" kuyruğunda gösterir.
var _kosuda_bitenler: Array[String] = []
# Bölüm koşusunun başladığı seviye: "Bölümler'de bir seviye geç" görevi yalnız yeni seviyeleri sayar.
var _bolum_baslangic_seviye := 0
# Görev sayaçları (PLAN.md §44): koşuda bloklanan yönler ve koşunun sayılıp sayılmadığı.
var _kosu_yonleri: Array[int] = []
var _kosu_sayildi := false

@onready var arena_cizim: Node2D = $ArenaCizim
@onready var uretici: Node2D = $OkUretici
@onready var oklar: Node2D = $Oklar
@onready var kalkan: Node2D = $Kalkan
@onready var hud: Control = $Arayuz/Hud
@onready var ana_menu: Control = $Arayuz/AnaMenu
@onready var bolumler_ekrani: Control = $Arayuz/BolumlerEkrani
@onready var pause_ekrani: Control = $Arayuz/PauseEkrani
@onready var bitis_ekrani: Control = $Arayuz/BitisEkrani
@onready var ayarlar_ekrani: Control = $Arayuz/AyarlarEkrani
@onready var fps_gostergesi: Label = $Arayuz/FpsGostergesi  # Son çocuk: tüm ekranların üstünde.
var skinler_ekrani: Control
var gorevler_ekrani: Control  # Görevler/başarımlar ekranı (PLAN.md §41; Ayarlar gibi pencere).
var efektler: Node2D  # Blok kıvılcımları ve ok parçaları (kalkanın üstünde çizilir).
var hayalet: Node2D  # Hayalet gösterim katmanı (PLAN.md §25; efektlerin hemen üstünde).
var isaretler: Node2D  # Temel öğreticinin yön işaretleri (tasarım §5.2).
var kaybetme: Kaybetme  # Kaybetme canlandırması (en üstte çizilir).
var izgara: IzgaraArkaPlan  # Boss'ta nabız gibi atan arka plan ızgarası.


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	var arka_katman := CanvasLayer.new()  # Dünyanın ve arayüzün arkasında ızgara + ışıma.
	arka_katman.name = "ArkaPlanKatmani"
	arka_katman.layer = -10
	izgara = IzgaraArkaPlan.new()
	arka_katman.add_child(izgara)
	add_child(arka_katman)
	_yon_kilidini_uygula()
	efektler = preload("res://scriptler/efektler.gd").new()
	add_child(efektler)
	move_child(efektler, kalkan.get_index() + 1)
	isaretler = preload("res://scriptler/deneme_isaretleri.gd").new()
	add_child(isaretler)
	move_child(isaretler, efektler.get_index() + 1)
	hayalet = preload("res://scriptler/hayalet_gosterim.gd").new()
	add_child(hayalet)
	move_child(hayalet, isaretler.get_index() + 1)
	kaybetme = Kaybetme.new()
	add_child(kaybetme)
	move_child(kaybetme, hayalet.get_index() + 1)
	kaybetme.tamir_birlesti.connect(_tamir_birlesti)
	kaybetme.tamir_bitti.connect(_tamir_tamamlandi)
	skinler_ekrani = preload("res://arayuz/skinler_ekrani.gd").new()
	$Arayuz.add_child(skinler_ekrani)
	$Arayuz.move_child(skinler_ekrani, fps_gostergesi.get_index())
	gorevler_ekrani = preload("res://arayuz/gorevler_ekrani.gd").new()
	$Arayuz.add_child(gorevler_ekrani)
	$Arayuz.move_child(gorevler_ekrani, fps_gostergesi.get_index())
	_skinleri_uygula()
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	Tema.degisti.connect(_tema_degisti)
	get_viewport().size_changed.connect(_ekran_degisti)
	_ekran_degisti()
	uretici.ok_dogdu.connect(_ok_dogdu)
	uretici.mavi_ogretici_istendi.connect(_mavi_ogretici_baslat)
	_bolum_rng.randomize()
	_bitis_rng.randomize()
	uretici.saldiri_basladi.connect(func(ad: String):
		if durum == Durum.OYUN:
			var ogretici_acildi := false
			if bolum_adi == "":  # Ana oyunda görülen saldırı Bölümler'de o hıza kadar açılır (PLAN.md §20).
				Kayit.saldiri_gordu(ad, HizOku.kademe_bul(gecen_sure))
				# Görev "kaç farklı saldırıyla karşılaştın" (PLAN.md §44): görülen saldırı sayısı yazılır.
				if _gorev_sayilir():
					_gorev_bitti(Kayit.sayac_en_az("saldiri_cesit", Kayit.gorulen_saldiri_sayisi(), false))
				# Gereken öğreticiler art arda oynar; saldırı hepsi bitince başlar. Kıskaç önce gelir
				# (çift dokunuşu öğretir), sonra tam kalkan, sonra saldırının kendisi.
				var kuyruk: Array[String] = []
				if ad == "KISKAC" and not Kayit.ogretici_gorulmus("KISKAC"):
					kuyruk.append("KISKAC")
				if _halka_ogretici_hazir():
					kuyruk.append("HALKA")
				if not Kayit.ogretici_gorulmus(ad) and not kuyruk.has(ad):
					kuyruk.append(ad)
				if _ogretici_sirasini_baslat(kuyruk):
					ogretici_acildi = true
					_ogretici_saldiri = ad
			if ad == "KISKAC" and not ogretici_acildi:
				_kiskac_uyarisi_baslat()
			if not ogretici_acildi:
				hud.saldiri_adi_goster(tr("SALDIRI_" + ad))
			Ses.saldiri_degisti()  # Yeni saldırı, yeni akor (PLAN.md §18).
			Ses.an_cal("kart")
	)
	uretici.seviye_basladi.connect(_seviye_basladi)
	uretici.boss_asamasi.connect(_boss_asamasi)
	uretici.boss_darbesi.connect(_boss_darbesi)
	uretici.zafer.connect(_zafer)
	uretici.hak_verildi.connect(_hak_ver)
	uretici.duyuru_yandi.connect(func(a: bool): Ses.an_cal("ping" if a else "pong"))
	hud.duraklat_istendi.connect(duraklat)
	hud.ogretici_gec_istendi.connect(_ogretici_gec)
	if hud.esya_cubugu != null:
		hud.esya_cubugu.esya_secildi.connect(_esya_secildi)
	if hud.savurma_dugmesi != null:
		hud.savurma_dugmesi.basildi.connect(savurma_kullan)
	pause_ekrani.devam_istendi.connect(devam_et)
	pause_ekrani.tekrar_istendi.connect(_tekrar)
	pause_ekrani.menu_istendi.connect(_menuye_don)
	bitis_ekrani.tekrar_istendi.connect(_tekrar)
	bitis_ekrani.menu_istendi.connect(_menuye_don)
	bitis_ekrani.devam_et_istendi.connect(_ucretsiz_devam_et)
	bitis_ekrani.mavi_devam_istendi.connect(_mavi_okla_devam_et)
	ana_menu.oyna_istendi.connect(gecisi_baslat)
	ana_menu.bolumler_istendi.connect(bolumler_ekranini_ac)
	bolumler_ekrani.bolum_secildi.connect(bolumu_baslat)
	bolumler_ekrani.ana_menu_istendi.connect(ana_menuye_don)
	ana_menu.ayarlar_istendi.connect(ayarlari_ac)
	ana_menu.magaza_istendi.connect(skinleri_ac)
	skinler_ekrani.geri_istendi.connect(skinleri_kapat)
	skinler_ekrani.skin_degisti.connect(_skin_degisti)
	gorevler_ekrani.geri_istendi.connect(gorevleri_kapat)
	ana_menu.gorevler_istendi.connect(gorevleri_ac)
	rush_calar = RushECalar.new()
	add_child(rush_calar)
	rush_e_secim = preload("res://arayuz/rush_e_secim.gd").new()
	$Arayuz.add_child(rush_e_secim)
	rush_e_secim.sarki_secildi.connect(_rush_e_sarki_secildi)
	ana_menu.rush_e_istendi.connect(rush_e_gecisi)
	pause_ekrani.ayarlar_istendi.connect(ayarlari_ac)
	pause_ekrani.gorevler_istendi.connect(gorevleri_ac)
	ayarlar_ekrani.geri_istendi.connect(ayarlari_kapat)
	ayarlar_ekrani.beta_degisti.connect(ana_menu.rush_gorunurlugunu_yenile)
	ana_menuye_don()


# --- Durum geçişleri ---

func durum_degistir(yeni: int) -> void:
	durum = yeni
	hud.visible = durum == Durum.OYUN or durum == Durum.DURAKLADI
	hud.duraklat_butonu_goster(durum == Durum.OYUN)
	if izgara != null:
		izgara.canli = bolum_adi == "" and (durum == Durum.OYUN or durum == Durum.DURAKLADI)


# Her ekran geçişinin ortak hazırlığı: yarıda kalan koşu kaydedilir, bekleyen geri sayım ve
# bitiş ekranı iptal olur, sahne ve tüm ekranlar temizlenir.
func _ekranlari_kapat() -> void:
	Engine.time_scale = 1.0
	_donma_kalan = 0.0
	_zaman_olcegi = 1.0
	_yavas_gecen = -1.0
	Zorluk.asiri = 0.0
	_boss_efektlerini_sifirla()
	Ses.seri_katmani(0)
	if izgara != null:
		izgara.sifirla()
	_geciste = false
	_gecis_suresi = 0.0
	_gosterimi_temizle()
	_kiskac_uyarisi_sifirla()
	Ses.kaybetme_sustur()
	kaybetme.durdur()
	rush_calar.durdur()
	if rush_e_secim != null:
		rush_e_secim.gizle()
	kalkan.visible = true
	_yarim_kosuyu_kaydet()
	_geri_sayim_no += 1
	_sahneyi_temizle()
	ana_menu.gizle()
	bolumler_ekrani.gizle()
	pause_ekrani.gizle()
	bitis_ekrani.gizle()
	ayarlar_ekrani.gizle()
	if skinler_ekrani != null:
		skinler_ekrani.gizle()
	if gorevler_ekrani != null:
		gorevler_ekrani.gizle()
	_gorevler_duraklatmadan = false


func ana_menuye_don() -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	_ucretsiz_devam_kullanildi = false
	_ucretsiz_tepki_bekliyor = false
	_mavi_devam_sayisi = 0
	_skinleri_uygula()
	arena_cizim.hiz_kademesi = 1
	durum_degistir(Durum.MENU)
	ana_menu.dugmeleri_gizle(false)  # Eski gizli bayrak kalmasın.
	ana_menu.goster(Kayit.rekor, Kayit.mavi_ok, Kayit.mavi_ok > 0 or Kayit.ogretici_gorulmus("MAVI_OK"))
	_menu_yerlesimini_uygula()
	uretici.baslat()  # Arkada demo (PLAN.md §17.4).
	_menu_muzigi()


# Ana menüden oyuna geçiş: demo okları silinir, arena büyüyüp merkeze kayar, sütun solarak çıkar.
func gecisi_baslat() -> void:
	if durum != Durum.MENU or _geciste or ayarlar_ekrani.visible \
			or (skinler_ekrani != null and skinler_ekrani.visible) \
			or (gorevler_ekrani != null and gorevler_ekrani.visible):
		return
	_geciste = true
	_gecis_suresi = 0.0
	Ses.cal("gecis")
	uretici.durdur()
	_oklari_temizle()
	kalkan.sifirla()
	ana_menu.etkilesim(false)


# Ayarlar açıldığı ekranın (ana menü / duraklat) üstünde açılır; oyunun durumu değişmez.
func ayarlari_ac() -> void:
	ayarlar_ekrani.goster()
	if durum == Durum.MENU:
		ana_menu.dugmeleri_gizle(true)
		_menu_yerlesimini_uygula()


func skinleri_ac() -> void:
	if skinler_ekrani == null:
		return
	skinler_ekrani.goster()
	if durum == Durum.MENU:
		ana_menu.dugmeleri_gizle(true)
		_menu_yerlesimini_uygula()


func skinleri_kapat() -> void:
	if skinler_ekrani != null:
		skinler_ekrani.gizle()
	_menu_dugmelerini_geri_ver()
	if ana_menu.visible:
		ana_menu.goster(Kayit.rekor, Kayit.mavi_ok, Kayit.mavi_ok > 0 or Kayit.ogretici_gorulmus("MAVI_OK"))
		_menu_yerlesimini_uygula()


# Görevler ekranı Ayarlar gibi davranır: menüde ana menü düğmeleri gizlenir, duraklatmada pause gizlenir
# (kapanınca duraklatmaya döner, PLAN.md §41).
func gorevleri_ac() -> void:
	if gorevler_ekrani == null:
		return
	_gorevler_duraklatmadan = durum == Durum.DURAKLADI and pause_ekrani.visible
	gorevler_ekrani.goster()
	if durum == Durum.MENU:
		ana_menu.dugmeleri_gizle(true)
		_menu_yerlesimini_uygula()
	elif _gorevler_duraklatmadan:
		pause_ekrani.gizle()


func gorevleri_kapat() -> void:
	if gorevler_ekrani != null:
		gorevler_ekrani.gizle()
	_menu_dugmelerini_geri_ver()
	if ana_menu.visible:
		ana_menu.goster(Kayit.rekor, Kayit.mavi_ok, Kayit.mavi_ok > 0 or Kayit.ogretici_gorulmus("MAVI_OK"))
		ana_menu.nokta_guncelle()
		_menu_yerlesimini_uygula()
	if _gorevler_duraklatmadan and durum == Durum.DURAKLADI:
		pause_ekrani.goster()
	_gorevler_duraklatmadan = false


# Skinler, Ayarlar ve Görevler kapalıysa ana menü düğmeleri geri gelir.
func _menu_dugmelerini_geri_ver() -> void:
	var skin_acik: bool = skinler_ekrani != null and skinler_ekrani.visible
	var gorev_acik: bool = gorevler_ekrani != null and gorevler_ekrani.visible
	if not skin_acik and not gorev_acik and not ayarlar_ekrani.visible:
		ana_menu.dugmeleri_gizle(false)


func _skin_degisti(_ad: String) -> void:
	_skinleri_uygula()


func _skinleri_uygula() -> void:
	arena_cizim.skin = Kayit.skin
	kalkan.skin = Kayit.kalkan_skin
	arena_cizim.halka_stil = Kayit.kalkan_skin  # Tam kalkan da kalkanla aynı stilde.
	Ses.cekirdek_sec(Kayit.skin)  # Arka plan müziği seçili çekirdeğe bağlı.
	Ses.ok_skin_sec(Kayit.ok_skin)  # Blok sesi seçili oka bağlı.
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			ok.skin = Kayit.ok_skin
			ok.queue_redraw()


# Altta kalan ekran, ayarlarda değişmiş olabilecek tema ve dille yeniden çizilir.
func ayarlari_kapat() -> void:
	ayarlar_ekrani.gizle()
	_menu_dugmelerini_geri_ver()
	if ana_menu.visible:
		ana_menu.goster(Kayit.rekor, Kayit.mavi_ok, Kayit.mavi_ok > 0 or Kayit.ogretici_gorulmus("MAVI_OK"))
		_menu_yerlesimini_uygula()
	if pause_ekrani.visible:
		pause_ekrani.goster()
		if bolum_adi == "":
			hud.skor_goster(skor)


# odak_ad verilirse o saldırının sayfası açılır (bitiş/pause'dan dönüş).
func bolumler_ekranini_ac(odak_ad := "") -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	durum_degistir(Durum.BOLUMLER)
	bolumler_ekrani.goster(odak_ad)
	_menu_yerlesimini_uygula()  # Tam ekran sayfa: arkada demo oynamaz.


# Yeni koşunun ortak sıfırlaması (ana oyun ve bölüm). Devam ederken çağrılmaz: bu yüzden aynı koşuda
# biten görevler/başarımlar korunur ve bitiş ekranı hepsini listeler (PLAN.md §44).
func _yeni_kosu_temizle() -> void:
	_kosu_carpani = 0
	_cubuga_sayilan = 0
	_rekor_ikramiyesi_verildi = false
	_son_cubuk = {}
	_kosuda_bitenler.clear()
	_kosu_yonleri = []
	_kosu_sayildi = false


# baslangic: zorluk ve saldırı havuzu için oyun saniyesi (test kısayolu dışında 0).
func oyunu_baslat(baslangic := 0.0) -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	bolum_akisi = null
	_ucretsiz_devam_kullanildi = false
	_ucretsiz_tepki_bekliyor = false
	_mavi_devam_sayisi = 0
	_kosu_basi_rekor = Kayit.rekor
	_yeni_kosu_temizle()
	skor = 0
	gecen_sure = baslangic
	cifte = CifteKalkan.new()
	savurma = KalkanSavurmasi.new()
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	savurma_dolum = Esyalar.SAVURMA_DOLUM
	_savurma_odendi = false
	# Yeni koşu: eşya kullanımları sıfırlanır (Devam ederken korunur, PLAN.md §43).
	_kullanilan_esyalar.clear()
	_mavi_sans_etkin = false
	_esya_penceresi_var = false
	_esya_penceresi_kalan = 0.0
	hud.esya_cubugu_gizle()
	hud.skor_goster(skor)
	var bas_kademe: int = HizOku.kademe_bul(baslangic)
	_skinleri_uygula()
	arena_cizim.hiz_kademesi = bas_kademe
	hud.hiz_kademesi(bas_kademe, false)
	# Kademeden başlayınca (bitiş Tekrar'ı) serbest aralık o saniyeye göre; baştan başlarken eskisi gibi.
	_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(baslangic) if baslangic > 0.0 else SaldiriAkisi.ILK_SERBEST)
	durum_degistir(Durum.OYUN)
	Ses.kosu_basladi(HizOku.kademe_bul(baslangic))  # Pad hız kademesinde (PLAN.md §21).
	# İlk ana oyunda, oklar başlamadan önce temel öğretici (tasarım §5.2).
	if bolum_adi == "" and not Kayit.ogretici_gorulmus("TEMEL"):
		if ogretici.basla("TEMEL"):
			_ogretici_saldiri = ""
			_ogretici_durumu_uygula()
	# Eşya seçme penceresi (öğretici yokken): süre bitene dek akış ilerlemez (§43).
	_esya_penceresi_dene()


func _ana_oyun_akisini_kur(ilk_serbest: float = SaldiriAkisi.ILK_SERBEST) -> void:
	uretici.baslat(null, ilk_serbest)
	uretici.akis.ayna_bagla(cifte)
	uretici.akis.mavi_ok_acik = true
	uretici.akis.mavi_carpani = Esyalar.MAVI_SANS_CARPANI if _mavi_sans_etkin else 1.0
	uretici.akis.ogretici_bekle = func(ad: String) -> bool:
		return bolum_adi == "" and (_halka_ogretici_hazir() or not Kayit.ogretici_gorulmus(ad))
	uretici.akis.mavi_ogretici_bekle = func() -> bool:
		return bolum_adi == "" and not Kayit.ogretici_gorulmus("MAVI_OK")


# Bir saldırının bölümünü verilen seviyeden (0 tabanlı; seviye sayısı = boss) başlatır (PLAN.md §40).
func bolumu_baslat(ad: String, seviye: int) -> void:
	_ekranlari_kapat()
	bolum_adi = ad
	bolum_seviye = seviye
	_bolum_baslangic_seviye = seviye
	_ucretsiz_devam_kullanildi = false
	_yeni_kosu_temizle()
	skor = 0
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	savurma = KalkanSavurmasi.new()
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	# Bölümlerde eşya yoktur; yeni koşu sayılır (PLAN.md §43).
	_kullanilan_esyalar.clear()
	_mavi_sans_etkin = false
	_esya_penceresi_var = false
	_esya_penceresi_kalan = 0.0
	hud.esya_cubugu_gizle()
	bolum_akisi = BolumAkisi.new(_bolum_rng, ad, seviye)
	hud.bolumde_goster(bolum_akisi.seviye_sayisi(), bolum_akisi.boss_var())
	_skinleri_uygula()
	var hiz := HizOku.kademe_bul(bolum_akisi.hiz_saniyesi())
	arena_cizim.hiz_kademesi = hiz
	hud.hiz_kademesi(hiz, false)
	uretici.baslat(bolum_akisi)
	bolum_akisi.ayna_bagla(cifte)
	durum_degistir(Durum.OYUN)
	Ses.kosu_basladi(hiz)


# Rush E (özel dal): menüdeki düğme, OYNA ile aynı geçiş animasyonundan sonra başlar.
func rush_e_gecisi() -> void:
	var sarkilar := RushE.sarkilar()
	if sarkilar.size() > 1:
		rush_e_secim.goster(sarkilar)  # Seçim gelince _rush_e_sarki_secildi geçişi başlatır.
		return
	if sarkilar.size() == 1:
		RushE.sarki = sarkilar[0]
	_rush_e_gecisini_baslat()


func _rush_e_sarki_secildi(ad: String) -> void:
	RushE.sarki = ad
	rush_e_secim.gizle()
	_rush_e_gecisini_baslat()


func _rush_e_gecisini_baslat() -> void:
	gecisi_baslat()
	_rush_gecisi = _geciste


# Rush E: oklar şarkının haritasından gelir, bloklanan okun perdesi çalar. Bölüm yolunu kullanır
# (skor/rekor/eşya yok); RushEAkisi BolumAkisi ile aynı arayüzü sunar.
func rush_e_baslat() -> void:
	if not rush_calar.yukle():
		ana_menuye_don()
		return
	var harita = JSON.parse_string(FileAccess.get_file_as_string(RushE.klasor() + "harita.json"))
	_ekranlari_kapat()
	bolum_adi = RUSH_E_ADI
	bolum_seviye = 0
	_bolum_baslangic_seviye = 0
	_ucretsiz_devam_kullanildi = false
	_yeni_kosu_temizle()
	skor = 0
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	savurma = KalkanSavurmasi.new()
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	_kullanilan_esyalar.clear()
	_mavi_sans_etkin = false
	_esya_penceresi_var = false
	_esya_penceresi_kalan = 0.0
	hud.esya_cubugu_gizle()
	_rush_isabet = 0
	_rush_kacirilan = 0
	rush_calar.baslat(float(harita.get("giris", 0.0)))
	bolum_akisi = RushEAkisi.new(harita, rush_calar.saat,
		func() -> float: return RushE.VARIS_SURESI * (1.0 - Arena.KALKAN_VARIS_ORANI))
	hud.bolumde_goster(bolum_akisi.seviye_sayisi(), false)
	_skinleri_uygula()
	arena_cizim.hiz_kademesi = 1
	hud.hiz_kademesi(1, false)
	uretici.baslat(bolum_akisi)
	Ses.pad_sustur(0.2)  # Çekirdek arka planı susar: müzik Rush E'nin kendisi.
	durum_degistir(Durum.OYUN)


# Bitiş/pause ekranındaki Tekrar: bölüm her zaman baştan başlar.
func _tekrar() -> void:
	if bolum_adi == "":
		oyunu_baslat()
	elif bolum_adi == RUSH_E_ADI:
		rush_e_baslat()
	else:
		bolumu_baslat(bolum_adi, 0)


# Bitiş/pause ekranındaki Menü: bölümden o saldırının Bölümler sayfasına, ana oyundan ana menüye.
func _menuye_don() -> void:
	Kayit.kaydet()  # Yarıda kalan sayaçlar kaybolmasın (PLAN.md §41).
	if bolum_adi == "" or bolum_adi == RUSH_E_ADI:
		ana_menuye_don()
	else:
		bolumler_ekranini_ac(bolum_adi)


# Bölümde yeni seviye/boss başladı. Test modunda ilerleme kayda yazılmaz.
func _seviye_basladi(seviye: int, boss: bool, hak: bool) -> void:
	bolum_seviye = seviye
	if not _bolum_test_modu():
		Kayit.bolum_seviye_ulasti(bolum_adi, seviye)
		seviye_gorevini_say(seviye)
	hud.seviye_goster(seviye)
	hud.saldiri_adi_goster(tr("BOSS") if boss else tr("SEVIYE") % (seviye + 1))
	var hiz := HizOku.kademe_bul(bolum_akisi.hiz_saniyesi())
	arena_cizim.hiz_kademesi = hiz
	hud.hiz_kademesi(hiz, false)  # Ses aşağıda (bölümde seviye sesi buradan).
	Ses.an_cal("kademe")
	Ses.hiz_kademesi(hiz)
	if hak:
		_hak_ver()
	if boss:
		# Boss'a girerken oyuncuya bir tam kalkan verilir (tasarım §5.3).
		cifte.halka_var = true
		_halkayi_goster()


# "Bölümler'de bir seviye geç" görevi (PLAN.md §44): geçilen her yeni seviye +1 yazar. Koşunun
# başladığı seviye ve aynı seviyeden yeniden başlama sayılmaz (test modunda da sayılmaz).
func seviye_gorevini_say(seviye: int) -> void:
	if _bolum_test_modu() or seviye <= _bolum_baslangic_seviye:
		return
	_gorev_bitti(Kayit.sayac_ekle("bolum_seviye", seviye - _bolum_baslangic_seviye))
	_bolum_baslangic_seviye = seviye


# Boss aşaması: 1'de ızgara nabzı + en sert pad, 2'de ayrıca kenar uyarısı.
func _boss_asamasi(asama: int) -> void:
	if asama <= 0:
		return
	if izgara != null:
		izgara.nabiz = 1.0
	Ses.hiz_kademesi(4)
	if asama >= 2:
		hud.kenar_uyarisi(1.0)


func _boss_efektlerini_sifirla() -> void:
	if izgara != null:
		izgara.nabiz = 0.0
	if hud != null:
		hud.kenar_uyarisi(0.0)


func _boss_darbesi(dalga: int, toplam: int) -> void:
	hud.boss_hasari(float(dalga) / maxf(float(toplam), 1.0))


# Bölüm zaferi: boss ilk kez yenildiyse başarım sayacı artar (eski doğrudan mavi ok ödülü kalktı;
# ödülü oyuncu görev ekranından "Topla" ile alır). Bitiş ekranı yeni başarımları yazar.
func _zafer() -> void:
	_zafer_basarimlari = []
	if bolum_adi != RUSH_E_ADI and not _bolum_test_modu() and BolumTablolari.boss_var(bolum_adi):
		Kayit.boss_yenildi_kaydet(bolum_adi)
		_zafer_basarimlari = Kayit.sayac_en_az("boss_" + bolum_adi, 1)
	_zafer_ani()


# Zafer anı: ağır çekim + boss kırılması + ışık patlaması, sonra kısa sessizlik ve bitiş ekranı.
# Bekleyen adımlar _geri_sayim_no ile iptal edilir (duraklat/menü/tekrar zaman ölçeğini 1 yapar).
func _zafer_ani() -> void:
	Engine.time_scale = 0.3
	_geri_sayim_no += 1
	var no := _geri_sayim_no
	hud.boss_kir()
	arena_cizim.zafer_patlamasi()
	await get_tree().create_timer(0.5, true, false, true).timeout
	if no != _geri_sayim_no:
		return
	Engine.time_scale = 1.0
	_oklari_temizle(true)
	Ses.pad_sustur(0.2)
	await get_tree().create_timer(0.6, true, false, true).timeout
	if no != _geri_sayim_no:
		return
	_bolum_bitir(true)


# Bölümler ekranındaki "Test: tümü açık" açıkken ilerleme/ödül kayda yazılmaz.
func _bolum_test_modu() -> bool:
	return bolumler_ekrani != null and bool(bolumler_ekrani.get("test_modu"))


# Bölümün verdiği hak: ayna hakkı ve halka. Açık aynaya dokunulmaz; yalnızca hak tazelenir.
func _hak_ver() -> void:
	cifte.hak_ver()
	_halkayi_goster()


# Halka çizimi CifteKalkan.halka_var'ı izler; yeni dolduysa büyüyerek belirir.
func _halkayi_goster() -> void:
	if cifte.halka_var and not arena_cizim.halka_var:
		arena_cizim.halka_kazanildi()


func duraklat() -> void:
	if durum != Durum.OYUN and durum != Durum.DURAKLADI:
		return
	Engine.time_scale = 1.0  # Zafer ağır çekimi duraklatmada sürmez.
	_geri_sayim_no += 1
	if kaybetme.tamir_calisiyor:
		kaybetme.durdur()
		_donusum_uygula(Transform2D.IDENTITY)
		arena_cizim.kalp_gorunur = true
		kalkan.visible = true
	hud.geri_sayim_gizle()
	hud.tanitim_duraklat(true)
	rush_calar.duraklat(true)
	# Duraklatmada eşya düğmeleri gizlenir: dokunuşları pause ekranına geçsin (PLAN.md §43).
	hud.esya_cubugu_gizle()
	pause_ekrani.goster()
	durum_degistir(Durum.DURAKLADI)


func devam_et() -> void:
	pause_ekrani.gizle()
	if bolum_adi == "" and not Ses.pad_caliyor():
		Ses.menu_modu(false)
		Ses.hiz_kademesi(HizOku.kademe_bul(gecen_sure))
		Ses.pad_baslat()
	_geri_sayim_no += 1
	var no := _geri_sayim_no
	for sayi in [3, 2, 1]:
		hud.geri_sayim_goster(sayi)
		Ses.an_cal("sayim")
		await get_tree().create_timer(GERI_SAYIM_ADIMI).timeout
		if no != _geri_sayim_no:
			return
	hud.geri_sayim_gizle()
	hud.tanitim_duraklat(false)
	Ses.an_cal("sayim_son")
	rush_calar.duraklat(false)
	durum_degistir(Durum.OYUN)
	# Eşya penceresi hâlâ açıksa çubuk kalan eşyalarla geri gelir.
	_esya_penceresi_guncelle()


static func mavi_devam_maliyeti(devam_sayisi: int) -> int:
	return 1 << clampi(devam_sayisi, 0, 20)


# "Ama reddetti" nadir ücretsiz devam: kırık kalp tamir olur, yetenekler korunur ve 3-2-1 ile sürer.
func _ucretsiz_devam_et() -> void:
	if durum != Durum.BITTI or bolum_adi != "":
		return
	_ucretsiz_devam_kullanildi = true
	_ucretsiz_tepki_bekliyor = true
	_kalp_tamiriyle_devam_et()


# Harcanabilir mavi oklarla devam: ana oyunda maliyet 1 -> 2 -> 4 -> ... katlanır; bölümde
# seviyeye göre sabit bedeldir ve o seviyenin başından başlatır. Yetersizse hiçbir şey harcanmaz.
func _mavi_okla_devam_et() -> void:
	if durum != Durum.BITTI or bolum_adi == RUSH_E_ADI:
		return
	if bolum_adi != "":
		var bedel := BolumTablolari.devam_bedeli(bolum_adi, bolum_seviye)
		if not Kayit.mavi_ok_harca(bedel):
			return
		bolumu_baslat(bolum_adi, bolum_seviye)
		return
	var maliyet: int = mavi_devam_maliyeti(_mavi_devam_sayisi)
	if not Kayit.mavi_ok_harca(maliyet):
		return
	_mavi_devam_sayisi += 1
	_kalp_tamiriyle_devam_et()


func _kalp_tamiriyle_devam_et() -> void:
	bitis_ekrani.gizle()
	Ses.kaybetme_sustur(0.25)
	_savurmayi_durdur()
	_donma_kalan = 0.0
	_zaman_olcegi = 1.0
	_yavas_gecen = -1.0
	if cifte.acik:
		cifte.kapat()
	kalkan.sifirla()
	_karsi_kalkani_guncelle()
	_halkayi_goster()
	var eski_katman: int = seri.katman()
	seri.sifirla()  # Devam edince seri baştan (PLAN.md §47).
	if eski_katman >= 1:
		if Ses.seri_katman >= 1:
			Ses.seri_kirildi()
		if izgara != null and izgara.katman >= 1:
			izgara.cokus_baslat()
	else:
		Ses.seri_katmani(0)
		if izgara != null:
			izgara.katman = 0
	hud.seri_sifirla(false)
	hud.skor_goster(skor)
	hud.hiz_kademesi(HizOku.kademe_bul(gecen_sure), false)
	_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(gecen_sure))
	durum_degistir(Durum.DURAKLADI)
	_geri_sayim_no += 1
	kaybetme.tamir_baslat()


func _tamir_birlesti() -> void:
	if durum == Durum.DURAKLADI and not pause_ekrani.visible:
		Ses.an_cal("ayna_ac")


func _tamir_tamamlandi() -> void:
	if durum != Durum.DURAKLADI or pause_ekrani.visible:
		return
	kaybetme.durdur()
	_donusum_uygula(Transform2D.IDENTITY)
	arena_cizim.kalp_gorunur = true
	kalkan.visible = true
	Ses.menu_modu(false)
	Ses.hiz_kademesi(HizOku.kademe_bul(gecen_sure))
	Ses.pad_baslat()
	devam_et()


func _bitis_hazirla() -> Dictionary:
	var eski_rekor: int = _kosu_basi_rekor
	var yeni_rekor: bool = skor > _kosu_basi_rekor
	var bitis_turu: String = Muzik.bitis_turu(skor, eski_rekor, yeni_rekor)
	var ucretsiz_hak_var: bool = not _ucretsiz_devam_kullanildi and _mavi_devam_sayisi == 0
	var secim: Dictionary = _bitis_sozleri.sec(bitis_turu, skor, eski_rekor, yeni_rekor,
			_ucretsiz_tepki_bekliyor, _bitis_rng, ucretsiz_hak_var)
	_ucretsiz_tepki_bekliyor = false
	var etkin_tur: String = "normal" if bool(secim["hayal_kirikligi"]) else bitis_turu
	var ucretsiz_devam: bool = bool(secim["ucretsiz_devam"])
	var maliyet: int = mavi_devam_maliyeti(_mavi_devam_sayisi)
	var mavi_maliyet: int = maliyet if (not ucretsiz_devam and Kayit.mavi_ok >= maliyet) else 0
	# Çubuk bu ölümde zaten bakiyeye eklendi: bitiş ekranı animasyonu onu baştan göstersin diye önceki
	# bakiye geri hesaplanır (PLAN.md §44). Görev ödülleri artık toplanmadığı için düşülmez.
	var kazanilan: int = int(_son_cubuk.get("kazanilan", 0))
	return {
		"tur": etkin_tur,
		"eski_rekor": eski_rekor,
		"yeni_rekor": yeni_rekor,
		"anahtar": String(secim["anahtar"]),
		"soz_metni": tr(String(secim["anahtar"])),
		"ucretsiz_devam": ucretsiz_devam,
		"aglayan_rekor": bool(secim["aglayan_rekor"]),
		"mavi_devam_maliyet": mavi_maliyet,
		"mavi_ok_stok": Kayit.mavi_ok,
		"cubuk": _son_cubuk,
		"biten_gorevler": _kosuda_bitenler.duplicate(),
		"bakiye_once": maxi(Kayit.mavi_ok - kazanilan, 0),
	}


# Çubuk kancası (PLAN.md §44): bu eklemede yeni sayılan bloklar, koşunun çarpanı ve rekor ikramiyesiyle
# çubuğa eklenir. Bölümde çubuk yoktur. Çarpan koşu başına bir kez, blok > 0 olan ilk eklemede belirlenir.
func _cubuga_ekle() -> Dictionary:
	if bolum_adi != "":
		return {}
	var eklenen: int = skor - _cubuga_sayilan
	_cubuga_sayilan = skor
	var rekor: bool = skor > _kosu_basi_rekor and not _rekor_ikramiyesi_verildi
	if rekor:
		_rekor_ikramiyesi_verildi = true
	if _kosu_carpani == 0 and eklenen > 0:
		var gun := Time.get_date_string_from_system()
		_kosu_carpani = Odul.GUNUN_ILKI_CARPANI if Kayit.gunun_ilki_mi(gun) else 1
		Kayit.gunu_isaretle(gun)
	return Kayit.cubuk_ekle(eklenen, rekor, maxi(_kosu_carpani, 1))


func oyunu_bitir() -> void:
	_olum_say()
	if izgara != null and seri.katman() >= 1:
		izgara.cokus_baslat()
	Ses.seri_katmani(0)
	durum_degistir(Durum.BITTI)
	_savurmayi_durdur()
	_gosterimi_temizle()
	_kiskac_uyarisi_sifirla()
	_olum_sesi()
	uretici.durdur()
	_oklari_temizle()
	kalkan.visible = false
	arena_cizim.halka_sifirla()
	_kaybetmeyi_baslat()
	Kayit.rekor_dene(skor)
	_son_cubuk = _cubuga_ekle()  # Ölüm anında: uygulama kapansa da ilerleme kalır (PLAN.md §44).
	# Biten görevler artık kendiliğinden toplanmaz: oyuncu ödülleri Görevler'den elle toplar; bitiş
	# ekranı yalnızca bu koşuda bitenleri "Görev Tamam" kuyruğuyla gösterir (2026-12-12).
	var no := _geri_sayim_no
	await get_tree().create_timer(BITIS_ACILIS).timeout
	if no != _geri_sayim_no or durum != Durum.BITTI:
		return
	var secenekler: Dictionary = _bitis_hazirla()
	var etkin_tur: String = String(secenekler["tur"])
	var yeni_rekor: bool = bool(secenekler["yeni_rekor"])
	bitis_ekrani.goster(skor, Kayit.rekor, yeni_rekor, secenekler)
	if yeni_rekor:
		Ses.an_cal("rekor")
	# Kalp arkada kırılmasını bitirince bitiş müziği ve ağır atış başlar (eski zamanlama).
	await get_tree().create_timer(maxf(Kaybetme.TOPLAM + KAYBETME_SONRASI - BITIS_ACILIS, 0.0)).timeout
	if no == _geri_sayim_no and durum == Durum.BITTI:
		_donusum_uygula(Transform2D.IDENTITY)
		Ses.kaybetme_baslat(etkin_tur)
		kaybetme.atmaya_basla(Muzik.bitis_temposu(etkin_tur), bitis_ekrani.durum_rengi(etkin_tur))


# Bölüm sonu: vurulunca (tamam = false) ya da son kademe geçilince (tamam = true).
func _bolum_bitir(tamam: bool) -> void:
	if not tamam:
		_olum_say()
	Engine.time_scale = 1.0
	rush_calar.durdur()
	_boss_efektlerini_sifirla()
	Ses.seri_katmani(0)
	if izgara != null:
		izgara.sifirla()
	_geri_sayim_no += 1
	durum_degistir(Durum.BITTI)
	_savurmayi_durdur()
	_gosterimi_temizle()
	_kiskac_uyarisi_sifirla()
	if tamam:
		Ses.cal("bolum_sonu")
	else:
		_olum_sesi()
	uretici.durdur()
	_oklari_temizle()
	kalkan.visible = false
	arena_cizim.halka_sifirla()
	if tamam:
		arena_cizim.kalp_gorunur = true
	else:
		_kaybetmeyi_baslat()
	var no := _geri_sayim_no
	await get_tree().create_timer(BITIS_GECIKMESI if tamam else Kaybetme.TOPLAM + KAYBETME_SONRASI).timeout
	if no == _geri_sayim_no and durum == Durum.BITTI:
		_donusum_uygula(Transform2D.IDENTITY)
		bitis_ekrani.bolum_goster(RushE.sarki_adi(RushE.sarki) if bolum_adi == RUSH_E_ADI else tr("SALDIRI_" + bolum_adi), bolum_seviye,
				bolum_akisi.seviye_sayisi(), tamam,
				(1 << 30) if bolum_adi == RUSH_E_ADI else BolumTablolari.devam_bedeli(bolum_adi, bolum_seviye), Kayit.mavi_ok,
				_zafer_basarimlari)
		_zafer_basarimlari = []
		if bolum_adi == RUSH_E_ADI:
			bitis_ekrani.skor_basligi.text = tr("RUSH_E_ISABET")
			bitis_ekrani.skor_degeri.text = "%d/%d" % [_rush_isabet, _rush_isabet + _rush_kacirilan]
		if tamam:
			_menu_muzigi()
		else:
			Ses.kaybetme_baslat()
			kaybetme.atmaya_basla(Muzik.KAYBETME_TEMPO, bitis_ekrani.durum_rengi("normal"))


# Menüde (ve bölüm tamamlanınca) pad ve demo notaları kısık çalar (PLAN.md §18).
func _menu_muzigi() -> void:
	Ses.menu_modu(true)
	Ses.pad_baslat()


func _olum_sesi() -> void:
	Ses.an_cal("olum")
	Ses.pad_sustur(Ses.OLUM_SONMESI)


# Kalbe ok değdi: kalp kırılma canlandırmasına geçer, sarsıntı _process'te uygulanır.
func _kaybetmeyi_baslat() -> void:
	arena_cizim.kalp_gorunur = false
	kaybetme.baslat(arena_cizim.kalp_noktalari(arena.merkez, arena.kalp_yaricapi), arena.merkez,
		arena.kisa_kenar, get_viewport_rect().size / 2.0, Kayit.skin)


# Sarsıntı dönüşümü oyun görüntüsüne ve arayüz katmanına uygulanır.
func _donusum_uygula(donusum: Transform2D) -> void:
	get_viewport().canvas_transform = donusum
	$Arayuz.transform = donusum


# Menü/geçiş dünya dönüşümü: yalnızca oyun dünyası ölçeklenir/kayar, $Arayuz etkilenmez.
func _menu_donusumu_uygula(merkez: Vector2, olcek: float) -> void:
	get_viewport().canvas_transform = Yerlesim.dunya_donusumu(get_viewport_rect().size, merkez, olcek)


func _menu_yerlesimini_uygula() -> void:
	var ekran := get_viewport_rect().size
	for ekran_dugumu in [ana_menu, bolumler_ekrani, ayarlar_ekrani, pause_ekrani, bitis_ekrani]:
		ekran_dugumu.yerlesimi_uygula(ekran)
	if skinler_ekrani != null:
		skinler_ekrani.yerlesimi_uygula(ekran)
	if gorevler_ekrani != null:
		gorevler_ekrani.yerlesimi_uygula(ekran)
	if _geciste:
		return
	if durum == Durum.MENU:
		var m := Yerlesim.menu(ekran)
		_menu_donusumu_uygula(m["arena_merkez"], m["arena_olcek"])


# Sahne temizlenirken: kırık kalp ve olası sarsıntı dönüşümü sıfırlanır.
func _goruntuyu_duzelt() -> void:
	kaybetme.durdur()
	_donusum_uygula(Transform2D.IDENTITY)


# Yarıda bırakılan koşunun (pause'dan Menü/Tekrar) skoru da rekora sayılır (bölümler sayılmaz).
func _yarim_kosuyu_kaydet() -> void:
	if bolum_adi == "" and (durum == Durum.OYUN or durum == Durum.DURAKLADI):
		Kayit.rekor_dene(skor)
		_cubuga_ekle()  # Yarıda bırakılan koşu da çubuğa sayılır (PLAN.md §44).


func _halka_ogretici_hazir() -> bool:
	return bolum_adi == "" and cifte.halka_var and not Kayit.ogretici_gorulmus("HALKA")


# Öğreticileri sırayla başlatır; sonuncusu dışındakilerde "Sıra sende!" yoktur.
func _ogretici_sirasini_baslat(kuyruk: Array[String]) -> bool:
	if kuyruk.is_empty() or ogretici.aktif():
		return false
	_ogretici_kuyrugu = kuyruk.duplicate()
	return _siradaki_ogretici()


func _siradaki_ogretici() -> bool:
	if _ogretici_kuyrugu.is_empty():
		return false
	var ad: String = _ogretici_kuyrugu.pop_front()
	if not ogretici.basla(ad, _ogretici_kuyrugu.is_empty()):
		_ogretici_kuyrugu.clear()
		return false
	_ogretici_durumu_uygula()
	return true


# Kendiliğinden biten öğreticiyi kaydeder; sırada başkası varsa gerçek görünümü geri getirip onu açar.
func _ogretici_bitisini_isle() -> void:
	var biten := ogretici.biten_al()
	if biten == "":
		return
	Kayit.ogretici_gordu(biten)
	Kayit.kaydet()
	if not _ogretici_kuyrugu.is_empty():
		_gercek_gorunumu_dondur()
		_siradaki_ogretici()


func _mavi_ogretici_baslat() -> void:
	if durum != Durum.OYUN or bolum_adi != "":
		return
	if ogretici.basla("MAVI_OK"):
		_ogretici_saldiri = ""
		_ogretici_durumu_uygula()
		Ses.an_cal("kart")


# Açık öğreticinin kartını o anki sayfaya göre gösterir; "Geç" tuşu kartın altına gelir.
func _ogretici_karti_goster(ust: bool) -> void:
	var baslik: String
	var metin: String
	var gorev := ""
	if ogretici.ad == "TEMEL":
		var sayfa: int = maxi(ogretici.sayfa, 1)
		baslik = tr("TEMEL_%d_BASLIK" % sayfa)
		metin = tr("TEMEL_%d_METIN" % sayfa)
		if ogretici.sayfa == 2:
			gorev = tr("TEMEL_2_GOREV")
	elif ogretici.ad == "HALKA":
		baslik = tr("HALKA_ADI")
		metin = tr("ACIKLAMA_HALKA")
	elif ogretici.ad == "MAVI_OK":
		baslik = tr("MAVI_OK_ADI")
		metin = tr("ACIKLAMA_MAVI_OK")
	else:
		baslik = tr("SALDIRI_" + ogretici.ad)
		metin = tr("ACIKLAMA_" + ogretici.ad)
	hud.tanitim_goster(baslik, metin, gorev, ust)


# "Geç" tuşu / Enter: kartı ya da gösterimi atlar; adım değişimini hemen uygular.
func _ogretici_gec() -> void:
	if durum != Durum.OYUN:
		return
	if ogretici.gec():
		_ogretici_durumu_uygula()
		_ogretici_bitisini_isle()


# Öğretici adımına göre kartı, hayalet gösterimi, "Sıra sende!"yi ve "Geç" tuşunu ayarlar.
func _ogretici_durumu_uygula() -> void:
	var asama := ogretici.asama
	var sayfa := ogretici.sayfa
	var degisti: bool = asama != _ogretici_asama or sayfa != _ogretici_sayfa
	_ogretici_asama = asama
	_ogretici_sayfa = sayfa
	if degisti:
		match asama:
			Ogretici.Asama.TANITIM:
				_ogretici_karti_goster(false)
				hud.gec_goster(true)
				_deneme_gorsellerini_kapat()
			Ogretici.Asama.DENEME:
				_ogretici_karti_goster(true)
				hud.gec_goster(false)
				_deneme_isaretlerini_guncelle()
			Ogretici.Asama.GOSTERIM:
				hud.tanitim_gizle()
				_gosterimi_baslat(ogretici.ad)
				hud.gec_goster(false)
				_deneme_gorsellerini_kapat()
			Ogretici.Asama.SIRA_SENDE:
				_sira_sende()
				hud.gec_gizle()
				_deneme_gorsellerini_kapat()
			_:
				hud.gec_gizle()
				_deneme_gorsellerini_kapat()
	hud.gec_etkin(ogretici.gec_etkin())


# "Kalkanı Çevir" adımında yön işaretlerini ve tamamlanmamış ilk yöne parmak ipucunu ayarlar.
func _deneme_isaretlerini_guncelle() -> void:
	var yapilan: Array = ogretici.deneme_yapilan()
	if isaretler != null:
		isaretler.goster(yapilan)
	var yon := Yon.YOK
	for y: int in Yon.HEPSI:
		if not yapilan.has(y):
			yon = y
			break
	if yon == Yon.YOK:
		hayalet.parmak_ipucu_durdur()
	else:
		hayalet.parmak_ipucu_baslat(yon)


func _deneme_gorsellerini_kapat() -> void:
	if isaretler != null:
		isaretler.gizle()
	if hayalet != null:
		hayalet.parmak_ipucu_durdur()


func _gosterimi_baslat(ad: String) -> void:
	if _soluk_tween:
		_soluk_tween.kill()
	arena_cizim.halka_gizli = true
	hayalet.baslat(ad, gecen_sure, arena)
	kalkan.visible = false
	oklar.modulate.a = GERCEK_SOLUK
	uretici.modulate.a = GERCEK_SOLUK


func _sira_sende() -> void:
	_gercek_gorunumu_dondur()
	hud.sira_sende_goster()
	if ogretici.ad != "MAVI_OK":
		var gercek_ad: String = uretici.akis.aktif_ad if (uretici.akis != null and "aktif_ad" in uretici.akis and uretici.akis.aktif_ad != "") else _ogretici_saldiri
		if ogretici.ad == "HALKA" and gercek_ad != "":
			hud.saldiri_adi_goster(tr("SALDIRI_" + gercek_ad))
		if gercek_ad == "KISKAC":
			_kiskac_uyarisi_baslat()


# Hologramı kapatır; gerçek kalkan, halka ve oklar yeniden görünür.
func _gercek_gorunumu_dondur() -> void:
	hayalet.durdur()
	arena_cizim.halka_gizli = false
	kalkan.visible = true
	if _soluk_tween:
		_soluk_tween.kill()
	_soluk_tween = create_tween().set_parallel(true)
	_soluk_tween.tween_property(oklar, "modulate:a", 1.0, GERCEK_BELIRME)
	_soluk_tween.tween_property(uretici, "modulate:a", 1.0, GERCEK_BELIRME)


func _gosterimi_temizle() -> void:
	ogretici.iptal()
	_ogretici_kuyrugu.clear()
	_ogretici_saldiri = ""
	_ogretici_asama = Ogretici.Asama.YOK
	_ogretici_sayfa = 0
	arena_cizim.halka_gizli = false
	if hayalet != null:
		hayalet.durdur()
	if _soluk_tween:
		_soluk_tween.kill()
	oklar.modulate.a = 1.0
	uretici.modulate.a = 1.0
	hud.tanitim_gizle()
	hud.gec_gizle()
	hud.sira_sende_gizle()
	_deneme_gorsellerini_kapat()


func _kiskac_uyarisi_baslat() -> void:
	kiskac_uyarisi.baslat()


func _kiskac_uyarisi_sifirla() -> void:
	kiskac_uyarisi.sifirla()
	arena_cizim.uyari = 0.0


func _sahneyi_temizle() -> void:
	_goruntuyu_duzelt()
	_gosterimi_temizle()
	_kiskac_uyarisi_sifirla()
	kalkan.visible = true
	arena_cizim.kalp_gorunur = true
	uretici.durdur()
	_oklari_temizle()
	kalkan.sifirla()
	arena_cizim.halka_sifirla()
	_savurmayi_durdur()
	_esya_penceresi_var = false
	_esya_penceresi_kalan = 0.0
	hud.temizle()


# parcala: zaferde oklar mevcut parçalanma efektiyle dağılsın (efektler sonra söner).
func _oklari_temizle(parcala := false) -> void:
	for ok in oklar.get_children():
		if parcala and ok is Ok:
			efektler.blok(ok.konum(arena), ok.aci(), 8, arena.kisa_kenar,
				ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin)
		ok.queue_free()
	if not parcala:
		efektler.temizle()


# Blokta kıvılcım, parçalanan ok ve kalkan parlaması (yalnızca görüntü).
func _blok_efekti(ok: Ok) -> void:
	efektler.blok(ok.konum(arena), ok.aci(), int(Tema.efekt("kivilcim")), arena.kisa_kenar,
		ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin)
	kalkan.parla()


# Mavi ok toplama: kalbe değince ve savurma silince aynı yol (PLAN.md §43).
func _mavi_ok_topla(ok: Ok) -> void:
	ok.queue_free()
	Kayit.mavi_ok_ekle(1)
	efektler.mavi_topla(arena.merkez, arena.kisa_kenar)
	Ses.an_cal("hak")
	hud.mavi_ok_kazanildi()
	if _gorev_sayilir():
		_gorev_bitti(Kayit.sayac_ekle("mavi_ok", 1, false))


# Okun çekirdeğe uzaklığının (kalkan yarıçapı → doğma çemberi) aralığındaki oranı: soldurma eşiği.
func _ok_oran(ok: Ok) -> float:
	var aralik: float = arena.dogma_yaricapi - arena.kalkan_yaricapi
	if aralik <= 0.0:
		return 0.0
	return clampf((ok.mesafe(arena) - arena.kalkan_yaricapi) / aralik, 0.0, 1.0)


# Savurmanın yaylarını arenaya bildirir (bitince temizlenir).
func _savurmayi_guncelle() -> void:
	if savurma.aktif:
		arena_cizim.savurma_ayarla(savurma.yonler, savurma.oran)
	else:
		arena_cizim.savurma_ayarla([], 0.0)


func _savurmayi_durdur() -> void:
	savurma.sifirla()
	if arena_cizim != null:
		arena_cizim.savurma_ayarla([], 0.0)


# --- Ekran ve sistem olayları ---

func _ekran_degisti() -> void:
	var boyut := get_viewport_rect().size
	arena = Arena.new(boyut)
	var olcek := float(get_window().size.y) / boyut.y
	var esik := KaydirmaAlgilayici.esik_hesapla(DisplayServer.screen_get_dpi(), olcek, arena.kisa_kenar)
	kaydirma = KaydirmaAlgilayici.new(esik)
	arena_cizim.ayarla(arena)
	kalkan.ayarla(arena)
	uretici.arena = arena
	if izgara != null:
		izgara.ayarla(arena.merkez, arena.kalkan_yaricapi)
	if isaretler != null:
		isaretler.ayarla(arena)
	if hayalet != null:
		hayalet.ayarla(arena)
	for ok in oklar.get_children():
		ok.guncelle(arena)
	_guvenli_alani_uygula(olcek)
	if _geciste:
		ana_menu.yerlesimi_uygula(boyut)
		var g := Yerlesim.gecis(minf(_gecis_suresi / Yerlesim.GECIS_SURESI, 1.0), boyut)
		_menu_donusumu_uygula(g["merkez"], g["olcek"])
		ana_menu.gecis_uygula(g["sutun_alfa"], g["sutun_kayma"])
	else:
		_menu_yerlesimini_uygula()
	if (durum == Durum.BITTI or kaybetme.tamir_calisiyor) and kaybetme.gorunur():
		kaybetme.yerlesim_guncelle(arena_cizim.kalp_noktalari(arena.merkez, arena.kalp_yaricapi),
			arena.merkez, arena.kisa_kenar)
	# Oyun sırasında (veya devam geri sayımında) ekran dönerse oyuncu hazırlıksız kalmasın.
	if durum == Durum.OYUN or durum == Durum.DURAKLADI:
		duraklat()


# Tüm çizimler renklerini Tema'dan çizim anında okur; yeniden çizdirmek yeterli.
func _tema_degisti() -> void:
	RenderingServer.set_default_clear_color(Tema.renk("arka_plan"))
	if durum == Durum.BITTI and kaybetme.hale_rengi.a > 0.0:
		kaybetme.hale_rengi = bitis_ekrani.durum_rengi(bitis_ekrani.aktif_tur())
	for dugum in [arena_cizim, kalkan, uretici, efektler, kaybetme]:
		dugum.queue_redraw()
	if isaretler != null:
		isaretler.queue_redraw()
	if hayalet != null:
		hayalet.tema_degisti()
	for ok in oklar.get_children():
		ok.queue_redraw()
	hud.stil_uygula()
	var boyut := get_viewport_rect().size
	for ekran_dugumu in [ana_menu, bolumler_ekrani, pause_ekrani, bitis_ekrani]:
		if ekran_dugumu.visible:
			ekran_dugumu.yerlesimi_uygula(boyut)
	if skinler_ekrani != null and skinler_ekrani.visible:
		skinler_ekrani.yerlesimi_uygula(boyut)
	if gorevler_ekrani != null and gorevler_ekrani.visible:
		gorevler_ekrani.yerlesimi_uygula(boyut)


func _guvenli_alani_uygula(olcek: float) -> void:
	if not OS.has_feature("mobile"):
		return
	_guvenli_alani_kontrol_et(
		Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.screen_get_size()), olcek
	)


# Telefonlarda dikeye kilitler; tabletlerde (ve masaüstünde) yatay mod serbest kalır.
func _yon_kilidini_uygula() -> void:
	if not OS.has_feature("mobile"):
		return
	if not Yerlesim.tablet_mi(Vector2(DisplayServer.screen_get_size()), DisplayServer.screen_get_dpi()):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_PORTRAIT)


# Yalnızca güvenli alan değiştiyse HUD'u yeniden yerleştirir. Yatay ↔ ters yatay dönüşte
# ekran boyutu değişmez (size_changed gelmez) ama çentik karşı kenara geçer; bu yüzden
# _process içinde düzenli aralıklarla da çağrılır.
func _guvenli_alani_kontrol_et(guvenli: Rect2, ekran: Vector2, olcek: float) -> void:
	if olcek <= 0.0 or (guvenli == _son_guvenli_alan and ekran == _son_ekran_boyutu):
		return
	_son_guvenli_alan = guvenli
	_son_ekran_boyutu = ekran
	var sol: float = guvenli.position.x / olcek
	var ust: float = guvenli.position.y / olcek
	var sag: float = (ekran.x - guvenli.end.x) / olcek
	var alt: float = (ekran.y - guvenli.end.y) / olcek
	hud.guvenli_alan_uygula(sol, ust, sag, alt)
	fps_gostergesi.guvenli_alan_uygula(sol, ust, sag, alt)
	bolumler_ekrani.guvenli_alan_uygula(sol, ust, sag, alt)
	bitis_ekrani.guvenli_alan_uygula(sol, ust, sag, alt)
	ana_menu.guvenli_alan_uygula(sol, ust, sag, alt)
	if skinler_ekrani != null:
		skinler_ekrani.guvenli_alan_uygula(sol, ust, sag, alt)
	if gorevler_ekrani != null:
		gorevler_ekrani.guvenli_alan_uygula(sol, ust, sag, alt)


func _notification(bildirim: int) -> void:
	match bildirim:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			Kayit.kaydet()  # Uygulama arka plana gidince görev sayaçları yazılsın.
			if _geciste:
				ana_menuye_don()  # Geçiş yarıda kalmasın.
			elif durum == Durum.OYUN or durum == Durum.DURAKLADI:
				duraklat()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android tek basışta ~20 ms arayla iki istek gönderiyor; ikincisini yok say.
			var simdi := Time.get_ticks_msec()
			if simdi - _son_geri_tusu_ms >= GERI_TUSU_TEKRAR_MS:
				_son_geri_tusu_ms = simdi
				_geri_tusu()


# Android geri tuşu: oyundayken duraklatır; pause ekranını kapatıp devam eder (geri sayım
# sırasındaysa yeniden duraklatır); Game Over'da menüye döner; menüde uygulamadan çıkar.
# Ayarlar açıksa önce yalnızca ayarları kapatır.
func _geri_tusu() -> void:
	if rush_e_secim != null and rush_e_secim.visible:
		rush_e_secim.gizle()
		return
	if ayarlar_ekrani.visible:
		ayarlari_kapat()
		return
	if skinler_ekrani != null and skinler_ekrani.visible:
		skinleri_kapat()
		return
	if gorevler_ekrani != null and gorevler_ekrani.visible:
		gorevleri_kapat()
		return
	if _geciste:
		ana_menuye_don()  # Geçişte yarım dönüşüm kalmasın, uygulamadan çıkmasın.
		return
	match durum:
		Durum.OYUN:
			duraklat()
		Durum.DURAKLADI:
			if pause_ekrani.visible:
				devam_et()
			else:
				duraklat()
		Durum.BITTI:
			_menuye_don()
		Durum.BOLUMLER:
			if not bolumler_ekrani.geri():  # Sayfadan diziye, diziden ana menüye.
				ana_menuye_don()
		Durum.MENU:
			get_tree().quit()


# --- Oyun döngüsü ---

func _process(delta: float) -> void:
	_guvenli_alan_sayaci += delta
	if _guvenli_alan_sayaci >= GUVENLI_ALAN_KONTROL_ARALIGI:
		_guvenli_alan_sayaci = 0.0
		_guvenli_alani_uygula(float(get_window().size.y) / get_viewport_rect().size.y)
	_savurma_dugmesini_guncelle()
	if kaybetme.calisiyor or kaybetme.tamir_calisiyor:
		kaybetme.ilerle(delta)
		_donusum_uygula(kaybetme.donusum())
		if not kaybetme.calisiyor and not kaybetme.tamir_calisiyor:
			_donusum_uygula(Transform2D.IDENTITY)
	elif kaybetme.gorunur():
		kaybetme.ilerle(delta)
	if _geciste:
		_gecis_suresi += delta
		var p := minf(_gecis_suresi / Yerlesim.GECIS_SURESI, 1.0)
		var g := Yerlesim.gecis(p, get_viewport_rect().size)
		_menu_donusumu_uygula(g["merkez"], g["olcek"])
		ana_menu.gecis_uygula(g["sutun_alfa"], g["sutun_kayma"])
		if p >= 1.0:
			_geciste = false
			if _rush_gecisi:
				_rush_gecisi = false
				rush_e_baslat()
			else:
				oyunu_baslat()
		return
	if durum == Durum.MENU or durum == Durum.BOLUMLER:
		_demo_ilerle(delta)
		return
	if durum != Durum.OYUN:
		return
	# Eşya seçme penceresi (PLAN.md §43): ok gelmez, oyun süresi işlemez; pencere kapanınca akış kurulur.
	if _esya_penceresi_var:
		_esya_penceresi_ilerle(delta)
		return
	# Kıl payının kısa donması (PLAN.md §47, tatmin paketi §6): oklar ve süre bir an durur,
	# ardından ağır çekim gerçek zamanlı ease-out ile 1.0'a döner (arayüz etkilenmez).
	if _donma_kalan > 0.0:
		_donma_kalan -= delta
		return
	if _yavas_gecen >= 0.0:
		_yavas_gecen += delta
		if _yavas_gecen >= Carpisma.KIL_PAYI_YAVAS_SURE:
			_yavas_gecen = -1.0
			_zaman_olcegi = 1.0
		else:
			_zaman_olcegi = Carpisma.kil_payi_olcek(_yavas_gecen)
	hayalet.dokunus_ilerle(delta)
	kiskac_uyarisi.ilerle(delta)
	arena_cizim.uyari = kiskac_uyarisi.parlaklik()
	var od := delta * ogretici.hiz_carpani() * _zaman_olcegi
	gecen_sure += od
	var t := gecen_sure  # Zorluk saniyesi: ana oyunda geçen süre, bölümde kademenin saniyesi.
	if bolum_adi == "":
		Zorluk.asiri = 0.0
		var hiz_kademesi := HizOku.kademe_bul(gecen_sure)
		arena_cizim.hiz_kademesi = hiz_kademesi
		hud.hiz_kademesi(hiz_kademesi, true)  # Yükselişte kademe sesi (PLAN.md §19).
		Ses.hiz_kademesi(hiz_kademesi)  # Pad sertleşir (PLAN.md §21); aynı kademede iş yapmaz.
		# Görev "2. hız kademesine ulaş" (PLAN.md §44); kademeden Tekrar da sayılır.
		if _gorev_sayilir():
			_gorev_bitti(Kayit.sayac_en_az("kademe_en", hiz_kademesi, false))
	else:
		t = bolum_akisi.hiz_saniyesi()
		Zorluk.asiri = bolum_akisi.asiri()
		hud.seviye_ilerleme(bolum_akisi.seviye_ilerleme())
	cifte.ilerle(od)
	savurma.ilerle(od)
	_savurmayi_guncelle()
	_karsi_kalkani_guncelle()
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		ok.ilerle(od)
		# Kalkan savurması yolundaki okları siler: skor/blok/görev sayılmaz; mavi ok toplanır (§43).
		if savurma.aktif and savurma.vurur_mu(ok.yon, _ok_oran(ok)):
			if ok.mavi:
				_mavi_ok_topla(ok)
			else:
				_blok_efekti(ok)
				ok.queue_free()
			continue
		var mesafe: float = ok.mesafe(arena)
		match Carpisma.ok_kontrol(ok, mesafe, kalkan.yon, arena, cifte.acik):
			Carpisma.Sonuc.BLOK:
				_blok_efekti(ok)
				ok.queue_free()
				_blok_say(ok.pingpong_ses, ok.yon, _kil_payi_dene(ok, mesafe), ok.nota, ok.dilim)
				if ok.isirik:
					_esini_isaretle(ok)
			Carpisma.Sonuc.KARSI_BLOK:
				_blok_efekti(ok)
				ok.queue_free()
				cifte.karsi_blok()
				_karsi_kalkani_guncelle()
				_blok_say(ok.pingpong_ses, ok.yon, _kil_payi_dene(ok, mesafe), ok.nota, ok.dilim)
			Carpisma.Sonuc.VURUS:
				if ok.mavi:
					_mavi_ok_topla(ok)
				else:
					ok.queue_free()
					if cifte.hakki_kullan():
						arena_cizim.halka_kirildi()
						Ses.an_cal("ayna_kir")
						var eski_katman: int = seri.katman()
						hud.seri_sifirla(seri.sifirla())  # Ok kaçtı: seri bozulur (PLAN.md §47).
						if eski_katman >= 1:
							Ses.seri_kirildi()
							if izgara != null:
								izgara.cokus_baslat()
						if _gorev_sayilir():
							_gorev_bitti(Kayit.sayac_ekle("tam_kalkan", 1, false))
					elif bolum_adi == RUSH_E_ADI:
						_rush_kacirilan += 1  # Rush E: kaçan ok oyunu bitirmez, yalnız o nota duyulmaz.
					elif bolum_adi != "":
						_bolum_bitir(false)
						return
					else:
						oyunu_bitir()
						return
			_:
				if mesafe <= arena.kalkan_yaricapi:
					ok.son_an = true  # İçeri girdi ama kalkan bakmıyordu: dönerse kıl payı adayı.
				ok.guncelle(arena)
	if bolum_adi == RUSH_E_ADI:
		rush_calar.ilerle(od)
		uretici.varis_suresi = RushE.VARIS_SURESI
	else:
		uretici.varis_suresi = Zorluk.varis_suresi(t)
	uretici.ilerle(od, t)
	var aktif_kademe: int = HizOku.kademe_bul(gecen_sure) if bolum_adi == "" else HizOku.kademe_bul(bolum_akisi.hiz_saniyesi())
	_siradaki_oku_isaretle(aktif_kademe)
	if ogretici.aktif():
		if ogretici.asama == Ogretici.Asama.GOSTERIM:
			hayalet.ilerle(delta, t)
		ogretici.ilerle(delta, hayalet.bitti())
		_ogretici_durumu_uygula()
		_ogretici_bitisini_isle()


# Menüde arkada kendi kendine oynayan demo: skora/rekora/hakka sayılmaz, ölüm yok.
func _demo_ilerle(delta: float) -> void:
	var yoldakiler: Array = []
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	var hedef := Demo.kalkan_yonu(yoldakiler)
	if hedef != Yon.YOK:
		kalkan.cevir(hedef)
	for ok: Ok in yoldakiler:
		ok.ilerle(delta)
		match Carpisma.ok_kontrol(ok, ok.mesafe(arena), kalkan.yon, arena, false):
			Carpisma.Sonuc.BLOK:
				_blok_efekti(ok)
				ok.queue_free()
				if skinler_ekrani != null and skinler_ekrani.visible:
					pass  # Mağazada demo sesleri susar: dinletilen ok/çekirdek öne çıkar.
				elif ok.pingpong_ses != "":
					Ses.an_cal(ok.pingpong_ses)
				else:
					Ses.blok()  # Kalbe gelen demo okları da melodiyi çalar, menü düzeyinde kısık.
			Carpisma.Sonuc.VURUS:
				ok.queue_free()
				if skinler_ekrani == null or not skinler_ekrani.visible:
					Ses.blok()
			_:
				ok.guncelle(arena)
	Zorluk.asiri = 0.0
	uretici.varis_suresi = Zorluk.varis_suresi(Demo.HIZ_SANIYESI)
	uretici.ilerle(delta, Demo.HIZ_SANIYESI)
	_siradaki_oku_isaretle(HizOku.kademe_bul(Demo.HIZ_SANIYESI))


# Kıl payı (PLAN.md §47): yalnız ana oyunda, öğretici dışında. Tetiklenirse kısa
# donma, çekirdek çevresinde parlama ve sayacın üstüne "Kıl payı!" düşer; ok seriye KIL_PAYI_PUANI sayar.
# Döndürülen değer bloğun seri puanıdır.
func _kil_payi_dene(ok: Ok, mesafe: float) -> int:
	if bolum_adi != "" or ogretici.aktif():
		return 1
	if not ok.son_an or not Carpisma.kil_payi_mi(mesafe, arena):
		return 1
	_donma_kalan = Carpisma.KIL_PAYI_DONMA
	_zaman_olcegi = Carpisma.KIL_PAYI_YAVAS
	_yavas_gecen = 0.0
	efektler.kil_payi(arena.merkez, arena.kisa_kenar, get_viewport_rect().size)
	kalkan.kil_parla()
	Ses.kil_payi()
	_titrestir(TITRESIM_KIL_PAYI_MS)
	hud.kil_payi()
	return SeriSayaci.KIL_PAYI_PUANI


func _titrestir(sure_ms: int) -> void:
	if Kayit.titresim:
		Input.vibrate_handheld(sure_ms)


# Asıl kalkan bir ısırık okunu durdurdu: eşini artık yalnızca ayna durdurabilir.
func _esini_isaretle(ok: Ok) -> void:
	for diger: Ok in oklar.get_children():
		if diger != ok and diger.isirik and diger.cift == ok.cift:
			diger.esi_bloklandi = true


# seri_puani: seri sayacına eklenecek (kıl payı 2 sayar, PLAN.md §47).
func _blok_say(ses_anahtari: String = "", yon: int = Yon.YOK, seri_puani: int = 1, nota: int = 0, dilim: float = 0.0) -> void:
	if nota > 0:
		_rush_isabet += 1
		if dilim > 0.0:
			rush_calar.dilim_ac(dilim)  # Karaoke: bloklanan okun gerçek melodi parçası açılır.
		else:
			rush_calar.nota_cal(nota)  # Rush E: bloklanan okun perdesi.
	elif ses_anahtari != "":
		Ses.an_cal(ses_anahtari)
	else:
		Ses.blok()  # Her blok melodinin sıradaki notası (PLAN.md §18).
	if bolum_adi != "":  # Bölümde skor ve blokla hak kazanma yok (PLAN.md §14.4).
		return
	skor += 1
	hud.skor_goster(skor)
	var eski_katman: int = seri.katman()
	var yeni_basamak: int = seri.blok(HizOku.kademe_bul(gecen_sure), seri_puani)
	var yeni_katman: int = seri.katman()
	var katman_yukseldi: bool = yeni_katman > eski_katman
	hud.seri_ilerleme(seri.sayi)
	var dalga_gucu: float = 2.0 if seri_puani >= SeriSayaci.KIL_PAYI_PUANI else 1.0
	if katman_yukseldi:
		dalga_gucu = 2.5
	elif yeni_basamak > 0:
		dalga_gucu = maxf(dalga_gucu, 1.6)
	if izgara != null:
		izgara.dalga_baslat(dalga_gucu)
	if yeni_katman != eski_katman:
		_seri_katmani_degisti(yeni_katman)
	if yeni_basamak > 0:
		hud.seri_basamak(yeni_basamak, katman_yukseldi)
		kalkan.kil_parla(hud.seri_gostergesi.seri_rengi())
		_titrestir(TITRESIM_SERI_MS)
	elif katman_yukseldi:
		hud.seri_katman_soku()
		kalkan.kil_parla(hud.seri_gostergesi.seri_rengi())
	if _gorev_sayilir():
		_gorev_bitti(Kayit.sayac_en_az("skor_tek", skor, false))
		if yeni_basamak > 0:  # Seri görevleri ekranda görünen basamağı sayar (§48 B).
			_gorev_bitti(Kayit.sayac_en_az("seri_tek", yeni_basamak, false))
		_gorev_bitti(Kayit.sayac_ekle("blok_toplam", 1, false))
		# Görev "dört yönden blokla": okun geldiği yön koşu içi kümede bir kez sayılır.
		if yon != Yon.YOK:
			if not _kosu_yonleri.has(yon):
				_kosu_yonleri.append(yon)
			_gorev_bitti(Kayit.sayac_en_az("dort_yon", _kosu_yonleri.size(), false))
	savurma_dolum = mini(savurma_dolum + 1, Esyalar.SAVURMA_DOLUM)
	var kazanc := cifte.blok_kaydet(HizOku.kademe_bul(gecen_sure))
	if kazanc != 0:
		_halkayi_goster()
		Ses.an_cal("hak")
		# "Tam kalkan kazan" görevi her kazanımı toplar (PLAN.md §44).
		if _gorev_sayilir() and (kazanc & CifteKalkan.KAZANC_HALKA) != 0:
			_gorev_bitti(Kayit.sayac_ekle("halka_kazan", 1, false))


# Seri katmanı değiştiğinde (tatmin paketi): arka halkalar ve müzik katmanı güncellenir.
func _seri_katmani_degisti(yeni: int) -> void:
	Ses.seri_katmani(yeni)
	if izgara != null:
		izgara.katman = yeni


# --- Görevler ve başarımlar (PLAN.md §41) ---

# Görev sayaçları yalnızca gerçek oyunda artar: Bölümler'in "Test: tümü açık" modunda ve öğretici
# gösterilirken sayılmaz. Ana oyun, test bayrağı açıkken de normal sayılır (ana oyun başka bir mod).
func _gorev_sayilir() -> bool:
	if bolum_adi != "" and _bolum_test_modu():
		return false
	if ogretici.aktif():
		return false
	return true


# Yeni biten görevleri HUD şeridiyle bildirir (sırayla), bir kez ses çalar ve bu koşunun listesine
# ekler (bitiş ekranı gösterir; ödül toplanmaz). Aynı id iki kez yazılmaz.
func _gorev_bitti(idler: Array[String]) -> void:
	if idler.is_empty():
		return
	for id: String in idler:
		if not _kosuda_bitenler.has(id):
			_kosuda_bitenler.append(id)
		if hud != null:
			hud.gorev_bildirimi(id)
	Ses.an_cal("hak")


# Ölüm anında görev sayaçları: Kıskaç/Kuşatma ölümleri ve ilk okta ölme. Sonra kayıt bir kez yazılır.
func _olum_say() -> void:
	var idler: Array[String] = []
	if _gorev_sayilir():
		if bolum_adi != "":
			if bolum_adi == "KISKAC" or bolum_adi == "KUSATMA":
				idler.append_array(Kayit.sayac_ekle("olum_" + bolum_adi, 1, false))
		else:
			# Görev "3 oyun oyna": koşunun ilk ölümü bir oyun sayılır (devamlar saymaz).
			if not _kosu_sayildi:
				_kosu_sayildi = true
				idler.append_array(Kayit.sayac_ekle("kosu", 1, false))
			var saldiri := _aktif_saldiri()
			if saldiri == "KISKAC" or saldiri == "KUSATMA":
				idler.append_array(Kayit.sayac_ekle("olum_" + saldiri, 1, false))
			if skor == 0:
				idler.append_array(Kayit.sayac_en_az("ilk_ok_olum", 1, false))
	Kayit.kaydet()
	_gorev_bitti(idler)


# O an oynanan saldırının adı (serbest bölümde ya da ana oyunda boş).
func _aktif_saldiri() -> String:
	if uretici == null or uretici.akis == null:
		return ""
	var akis = uretici.akis
	if not ("aktif_ad" in akis) or not ("asama" in akis):
		return ""
	if akis.asama == SaldiriAkisi.Asama.SERBEST:
		return ""
	return String(akis.aktif_ad)


# Çift dokunuş / Boşluk: Kıskaç'ta ayna kalkanı açılır (§43). Kıskaç dışında bu çağrı eşya
# (Kalkan Savurması) dener. Yalnızca oyun sırasında ve öğretici girdiyi açtıysa. Halka kalır.
func cifte_kalkan_ac() -> void:
	if durum != Durum.OYUN or not ogretici.girdi_acik() or _esya_penceresi_var:
		return
	if kiskac_aktif():
		if not cifte.ac():
			return
		_karsi_kalkani_guncelle()
		Ses.an_cal("ayna_ac")
		return
	# Kıskaç dışında çift dokunuş artık bir şey yapmaz: savurma sol alttaki düğmeyle kullanılır (2026-12-13).


# Savurma yeteneği bu koşuda var mı: stokta varsa (ya da bu koşu için zaten ödendiyse) ve mod uygunsa.
func savurma_var() -> bool:
	if bolum_adi != "" or _bolum_test_modu() or ogretici.aktif():
		return false
	if _savurma_odendi:
		return true
	return Kayit.esya_sayisi(Esyalar.SAVURMA) > 0 and _kullanilan_esyalar.size() < Esyalar.OYUN_BASI_AZAMI


func savurma_hazir() -> bool:
	return durum == Durum.OYUN and savurma_var() and savurma_dolum >= Esyalar.SAVURMA_DOLUM \
		and not savurma.aktif and not kiskac_aktif() and not _esya_penceresi_var and ogretici.girdi_acik()


# Sol alttaki düğme: hazırsa savurur (koşudaki ilk kullanım stoktan 1 düşer), dolum sıfırlanır.
func savurma_kullan() -> bool:
	if not savurma_hazir():
		if hud.savurma_dugmesi != null:
			hud.savurma_dugmesi.titre()
		return false
	if not _savurma_odendi:
		if not esya_kullan(Esyalar.SAVURMA):
			return false
		_savurma_odendi = true
	savurma_dolum = 0
	savurma.baslat(kalkan.yon)
	_savurmayi_guncelle()
	_savurma_dugmesini_guncelle()
	Ses.an_cal("ayna_ac")
	return true


func _savurma_dugmesini_guncelle() -> void:
	var d: SavurmaDugmesi = hud.savurma_dugmesi
	if d == null:
		return
	var gorunur: bool = durum == Durum.OYUN and savurma_var()
	if d.visible != gorunur:
		d.visible = gorunur
		d.queue_redraw()
	if gorunur:
		d.durum_ayarla(float(savurma_dolum) / float(Esyalar.SAVURMA_DOLUM),
			not kiskac_aktif() and not _esya_penceresi_var)


# Kıskaç saldırısı sürüyor mu: ana oyunda akışın aktif saldırısı, bölümde bölümün kendisi (§43).
func kiskac_aktif() -> bool:
	if bolum_adi != "":
		return bolum_adi == "KISKAC"
	if uretici == null or uretici.akis == null:
		return false
	return String(uretici.akis.aktif_ad) == "KISKAC"


# --- Mağaza eşyaları (PLAN.md §43) ---

func esya_penceresi_acik() -> bool:
	return _esya_penceresi_var


# Eşya şu an kullanılabilir mi: ana oyun, öğretici ve test modu değil, stok var, bu koşuda
# kullanılmamış ve oyun başı sınırı dolmamış olmalı.
func esya_kullanilabilir(id: String) -> bool:
	if bolum_adi != "" or _bolum_test_modu():
		return false
	if durum != Durum.OYUN or ogretici.aktif():
		return false
	if Kayit.esya_sayisi(id) <= 0:
		return false
	if _kullanilan_esyalar.has(id):
		return false
	return _kullanilan_esyalar.size() < Esyalar.OYUN_BASI_AZAMI


# Eşyayı bu koşu için kullanır: stoktan 1 düşer, etkisini uygular. Kullanılamıyorsa false.
func esya_kullan(id: String) -> bool:
	if not esya_kullanilabilir(id):
		return false
	if not Kayit.esya_harca(id):
		return false
	_kullanilan_esyalar.append(id)
	match id:
		Esyalar.MAVI_SANS:
			_mavi_sans_etkin = true
	return true


# Stokta olan başlangıç eşyaları (oyun başı düğmeleri), Esyalar.LISTE sırasıyla.
func _baslangic_esyalari() -> Array[String]:
	var sonuc: Array[String] = []
	for id: String in Esyalar.baslangic_idleri():
		if Kayit.esya_sayisi(id) > 0:
			sonuc.append(id)
	return sonuc


# Başlangıç penceresini açar (stokta başlangıç eşyası varsa ve öğretici yoksa).
func _esya_penceresi_dene() -> void:
	if bolum_adi != "" or ogretici.aktif():
		return
	var idler := _baslangic_esyalari()
	if idler.is_empty():
		return
	_esya_penceresi_var = true
	_esya_penceresi_kalan = Esyalar.BASLANGIC_PENCERESI
	hud.esya_cubugu_goster(idler)
	hud.esya_cubugu_kalan_orani(1.0)


# Pencere yalnız oyun durumunda işler (duraklatınca durur); ok üretilmez, oyun süresi artmaz.
func _esya_penceresi_ilerle(delta: float) -> void:
	if not _esya_penceresi_var:
		return
	_esya_penceresi_kalan = maxf(_esya_penceresi_kalan - delta, 0.0)
	hud.esya_cubugu_kalan_orani(_esya_penceresi_kalan / Esyalar.BASLANGIC_PENCERESI)
	if _esya_penceresi_kalan <= 0.0:
		_esya_penceresi_kapat()


# Seçimden sonra kalan eşyaları tazeler; 2 eşya dolduysa ya da seçilebilir kalmadıysa pencereyi kapatır.
func _esya_penceresi_guncelle() -> void:
	if not _esya_penceresi_var:
		return
	var kalanlar: Array[String] = []
	for id: String in Esyalar.baslangic_idleri():
		if esya_kullanilabilir(id):
			kalanlar.append(id)
	if _kullanilan_esyalar.size() >= Esyalar.OYUN_BASI_AZAMI or kalanlar.is_empty():
		_esya_penceresi_kapat()
		return
	hud.esya_cubugu_goster(kalanlar)


func _esya_penceresi_kapat() -> void:
	if not _esya_penceresi_var:
		return
	_esya_penceresi_var = false
	_esya_penceresi_kalan = 0.0
	hud.esya_cubugu_gizle()
	# Pencere kapanınca ok akışı kurulur (kademeden başlanınca o saniyeye göre, devam yolundaki gibi).
	_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(gecen_sure))


func _esya_secildi(id: String) -> void:
	if durum != Durum.OYUN or not _esya_penceresi_var:
		return
	if not esya_kullan(id):
		return
	_esya_penceresi_guncelle()


# Ayna kalkanının yayları ve halka çizimi; oyun sırasında her karede. Halka yalnız blokla değil
# Kıskaç'ın verdiği hakla da gelebilir (§43), bu yüzden çizim burada da tazelenir.
func _karsi_kalkani_guncelle() -> void:
	kalkan.karsi_goster(cifte.kalan_sure / CifteKalkan.SURE if cifte.acik else 0.0)
	_halkayi_goster()


# Kalbe ilk varacak ok aktif hız kademesinin renginde çizilir (yeşil→sarı→turuncu→kırmızı).
func _siradaki_oku_isaretle(kademe: int) -> void:
	if oklar.get_child_count() == 0:
		return
	var yoldakiler: Array = []
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	var siradaki := Ok.siradaki(yoldakiler)
	for ok: Ok in yoldakiler:
		ok.siradaki_mi = ok == siradaki
		if ok.siradaki_mi:
			ok.hiz_kademesi = kademe


func _ok_dogdu(ok: Ok) -> void:
	ok.skin = Kayit.ok_skin
	oklar.add_child(ok)
	ok.guncelle(arena)
	if durum == Durum.OYUN and ok.yol == OkYolu.SARMAL:
		Ses.an_cal("girdap")  # Uzakta dönerken akora uygun rüzgâr (menü demosu sessiz).


# --- Girdi ---

func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventScreenTouch:
		if olay.pressed:
			kaydirma.basla(olay.index, olay.position)
		else:
			if kaydirma.bitir(olay.index, olay.position, Time.get_ticks_msec() / 1000.0):
				cifte_kalkan_ac()  # Çift dokunuş ayna kalkanını açar.
	elif olay is InputEventScreenDrag and durum != Durum.BOLUMLER:  # Bölümler kendi kaydırmasını yakalar.
		_yon_girdisi(kaydirma.hareket(olay.index, olay.position))
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		if olay.keycode == KEY_ESCAPE:
			duraklat()
		elif ogretici.aktif() and (olay.keycode == KEY_ENTER or olay.keycode == KEY_KP_ENTER):
			_ogretici_gec()  # Masaüstünde Enter da "Geç" sayılır.
		elif olay.keycode == KEY_SPACE:
			cifte_kalkan_ac()
		else:
			_yon_girdisi(TUS_YONLERI.get(olay.keycode, Yon.YOK))


func _yon_girdisi(yon: int) -> void:
	if yon == Yon.YOK or ayarlar_ekrani.visible or (skinler_ekrani != null and skinler_ekrani.visible) \
			or (gorevler_ekrani != null and gorevler_ekrani.visible):  # Ayarlar/Skinler/Görevler açıkken oyunu başlatmasın.
		return
	match durum:
		Durum.OYUN:
			if ogretici.girdi_acik():
				kalkan.cevir(yon)
				if ogretici.asama == Ogretici.Asama.DENEME:
					ogretici.deneme_yon(yon)
					_deneme_isaretlerini_guncelle()
		Durum.MENU:
			gecisi_baslat()
		Durum.BOLUMLER:  # Ok tuşları dizide gezer.
			if yon == Yon.SAG or yon == Yon.SOL:
				bolumler_ekrani.kaydir(1 if yon == Yon.SAG else -1)

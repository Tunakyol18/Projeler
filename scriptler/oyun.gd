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
var gecen_sure := 0.0  # Gerçek oyun süresi; yalnızca OYUN durumunda artar. Zorluğa girmez (bkz. _zorluk_saniyesi).
var _bas_skor := 0  # Ana oyunda zorluk skoruna eklenen başlangıç skoru (test kısayolları dışında 0).
var _baslangic_turu := 0  # Koşu başında okunan hızlı başlangıç türü (koşu boyunca sabit).
var _dokunus_dugmesi := {}  # { parmak indeksi: YetenekDugmesi } — dokunuşun BAŞLADIĞI yetenek düğmesi.
var _halka_iz_kalan := -1.0  # Düğmeyle takılan halkanın ışık izi süresi; < 0 iz yok (halka çizimi bekler).
var _son_yetenek_kademe := 0  # Yetenek kilitleri: koşuda görülen en yüksek kademe (açılış animasyonu bir kez).
var cifte := CifteKalkan.new()
# Ana oyunun kalkan hakkı, yükleri ve ulti dolumu (spec 2026-12-18 §6.2). Her oyunu_baslat'ta yeni;
# Bölüm ve Level kullanmaz (bkz. _blok_say, VURUS dalı).
var yetenekler := Yetenekler.new()
# Zaman Baloncuğu ulti (spec §6.4): kopya kalkanlar burada; ulti süresi yetenekler.ulti_kalan'da.
# Görev 8'in çizimi baloncuk, yetenekler.ulti_aktif/ulti_kalan ve _nefes_kalan'ı okur.
var baloncuk := ZamanBaloncugu.new()
var _nefes_kalan := -1.0  # Ulti patladıktan sonraki nefes payı (sn); > 0 iken hiç ok doğmaz.
# Görev 9: ilk kez açılan yeteneğin bekleyen öğreticisi (sahne boşalınca başlar); doluyken üretim durur.
var _bekleyen_yetenek_ogretici := ""  # Tetiklenmiş, sahnenin boşalmasını bekleyen yetenek öğreticisi (§6.6).
var _yetenek_ogretici_sirasi: Array[String] = []  # Bekleyen varken tetiklenenler (aynı blokta YUK + ULTI gibi).
var kurtarici := Kurtarici.new()
var seri := SeriSayaci.new()  # Kaçırmadan blok serisi (PLAN.md §47); yalnız ana oyunda sayar.
var _donma_kalan := 0.0       # Kıl payının kısa donması (sn).
var _zaman_olcegi := 1.0      # Kıl payı ağır çekim ölçeği (yalnızca oklar ve üretici).
var _yavas_gecen := -1.0      # >= 0 iken ağır çekimden 1.0'a çıkış sürüyor (gerçek zaman).
var ogretici := Ogretici.new()
var kiskac_uyarisi := YanipSonme.new()
var _soluk_tween: Tween
var _ogretici_saldiri := ""  # Öğretici açıldığında kartın taşıdığı saldırı adı.
var _ogretici_kuyrugu: Array[String] = []  # Açık öğreticiden sonra art arda oynayacaklar (halka + saldırı).
var _ogretici_asama: int = Ogretici.Asama.YOK  # Ekrana en son uygulanan öğretici adımı.
var _ogretici_okuma_acik := false  # CEVIR'de okuma süresi dolup girdi/ipucu açıldı mı.
var _pratik_yon := Yon.YOK         # PRATIK'te sıradaki okun yönü (yoksa Yon.YOK).
var _pratik_kullanilan: Array[int] = []  # PRATIK'te bloklanan yönler.
const KISKAC_IPUCU_ORANI := 0.6   # Hatırlatma: ısırık oku yolun bu oranına inince (1 = uzak, 0 = çekirdek).
const BASILI_UYARI_SURESI := 0.45  # Zorunlu adımda parmak kaymadan bu kadar basılı kalırsa uyarı (sn).
var _kiskac_onceki := false        # Önceki karede Kıskaç sürüyor muydu (başlangıcı yakalamak için).
var _kiskac_ipucu_hazir := false   # Bu Kıskaç'ta "Çift dokun!" hatırlatması gösterilecek mi.
var bolum_adi := ""        # Boşsa ana oyun; doluysa o saldırının bölümü oynanıyor (PLAN.md §40).
var bolum_seviye := 0      # Bölümde o an oynanan seviye (0 tabanlı; seviye sayısı = boss).
var bolum_akisi: BolumAkisi
var level_no: int = -1     # >= 0 ise ezber tabanlı level modu oynanıyor (0 tabanlı).
var level_akisi: LevelAkisi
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
var level_sonu_ekrani: LevelSonuEkrani  # Level kazan/kaybet paneli (bitis_ekrani kullanılmaz).
var efektler: Node2D  # Blok kıvılcımları ve ok parçaları (kalkanın üstünde çizilir).
var hayalet: Node2D  # Hayalet gösterim katmanı (PLAN.md §25; efektlerin hemen üstünde).
var geri_sarma: GeriSarma  # Öğretici denemesinde kaçan oku geri sarar (PLAN.md §57 B).
var isaretler: Node2D  # Temel öğreticinin yön işaretleri (tasarım §5.2).
var kaybetme: Kaybetme  # Kaybetme canlandırması (en üstte çizilir).
var izgara: IzgaraArkaPlan  # Boss'ta nabız gibi atan arka plan ızgarası.
var baloncuk_cizim: BaloncukCizim  # Zaman Baloncuğu görselleri (arena çiziminin altında).


func _ready() -> void:
	get_tree().set_quit_on_go_back(false)
	var arka_katman := CanvasLayer.new()  # Dünyanın ve arayüzün arkasında ızgara + ışıma.
	arka_katman.name = "ArkaPlanKatmani"
	arka_katman.layer = -10
	izgara = IzgaraArkaPlan.new()
	arka_katman.add_child(izgara)
	add_child(arka_katman)
	_yon_kilidini_uygula()
	baloncuk_cizim = BaloncukCizim.new()
	add_child(baloncuk_cizim)
	move_child(baloncuk_cizim, arena_cizim.get_index())  # Çekirdek, kalkan ve oklar baloncuğun üstünde.
	efektler = preload("res://scriptler/efektler.gd").new()
	add_child(efektler)
	efektler.kalkan = kalkan
	move_child(efektler, kalkan.get_index() + 1)
	isaretler = preload("res://scriptler/deneme_isaretleri.gd").new()
	add_child(isaretler)
	move_child(isaretler, efektler.get_index() + 1)
	hayalet = preload("res://scriptler/hayalet_gosterim.gd").new()
	add_child(hayalet)
	move_child(hayalet, isaretler.get_index() + 1)
	hayalet.pratik_sonuc.connect(_pratik_sonuc)
	kaybetme = Kaybetme.new()
	add_child(kaybetme)
	move_child(kaybetme, hayalet.get_index() + 1)
	kaybetme.tamir_birlesti.connect(_tamir_birlesti)
	kaybetme.tamir_bitti.connect(_tamir_tamamlandi)
	geri_sarma = GeriSarma.new()
	add_child(geri_sarma)
	move_child(geri_sarma, kaybetme.get_index() + 1)
	geri_sarma.bitti.connect(_geri_sarma_bitti)
	skinler_ekrani = preload("res://arayuz/skinler_ekrani.gd").new()
	$Arayuz.add_child(skinler_ekrani)
	$Arayuz.move_child(skinler_ekrani, fps_gostergesi.get_index())
	gorevler_ekrani = preload("res://arayuz/gorevler_ekrani.gd").new()
	$Arayuz.add_child(gorevler_ekrani)
	$Arayuz.move_child(gorevler_ekrani, fps_gostergesi.get_index())
	level_sonu_ekrani = LevelSonuEkrani.new()
	$Arayuz.add_child(level_sonu_ekrani)
	$Arayuz.move_child(level_sonu_ekrani, fps_gostergesi.get_index())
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
			if bolum_adi == "" and not _level_modunda():  # Ana oyunda görülen saldırı Bölümler'de o hıza kadar açılır (PLAN.md §20).
				Kayit.saldiri_gordu(ad, _zorluk_kademesi())
				# Görev "kaç farklı saldırıyla karşılaştın" (PLAN.md §44): görülen saldırı sayısı yazılır.
				if _gorev_sayilir():
					_gorev_bitti(Kayit.sayac_en_az("saldiri_cesit", Kayit.gorulen_saldiri_sayisi(), false))
				# Görülmemiş saldırının öğreticisi oynar; saldırı o bitince başlar. Ulti ya da nefes
				# sürerken açılmaz (spec 2026-12-18 §8 #7): saldırı normal gelir, öğretici sonraki sefere kalır.
				var kuyruk: Array[String] = []
				if not Kayit.ogretici_gorulmus(ad) and not _ulti_suruyor() and _nefes_kalan <= 0.0:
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
	arena_cizim.halka_birlesti.connect(kalkan.kil_parla)
	arena_cizim.yuk_oturdu.connect(_yuk_oturdu)
	hud.duraklat_istendi.connect(duraklat)
	hud.ogretici_gec_istendi.connect(_ogretici_gec)
	pause_ekrani.devam_istendi.connect(devam_et)
	pause_ekrani.tekrar_istendi.connect(_tekrar)
	pause_ekrani.menu_istendi.connect(_menuye_don)
	bitis_ekrani.tekrar_istendi.connect(_tekrar)
	bitis_ekrani.menu_istendi.connect(_menuye_don)
	bitis_ekrani.devam_et_istendi.connect(_ucretsiz_devam_et)
	bitis_ekrani.mavi_devam_istendi.connect(_mavi_okla_devam_et)
	bitis_ekrani.devam_suresi_bitti.connect(_devam_suresi_bitti)
	ana_menu.oyna_istendi.connect(gecisi_baslat)
	ana_menu.bolumler_istendi.connect(bolumler_ekranini_ac)
	bolumler_ekrani.bolum_secildi.connect(bolumu_baslat)
	bolumler_ekrani.level_secildi.connect(level_baslat)
	bolumler_ekrani.ana_menu_istendi.connect(ana_menuye_don)
	level_sonu_ekrani.tekrar_istendi.connect(_tekrar)
	level_sonu_ekrani.sonraki_istendi.connect(_sonraki_level)
	level_sonu_ekrani.leveller_istendi.connect(func(): bolumler_ekranini_ac("", true))
	level_sonu_ekrani.menu_istendi.connect(ana_menuye_don)
	ana_menu.ayarlar_istendi.connect(ayarlari_ac)
	ana_menu.magaza_istendi.connect(skinleri_ac)
	skinler_ekrani.geri_istendi.connect(skinleri_kapat)
	skinler_ekrani.skin_degisti.connect(_skin_degisti)
	gorevler_ekrani.geri_istendi.connect(gorevleri_kapat)
	ana_menu.gorevler_istendi.connect(gorevleri_ac)
	pause_ekrani.ayarlar_istendi.connect(ayarlari_ac)
	pause_ekrani.gorevler_istendi.connect(gorevleri_ac)
	ayarlar_ekrani.geri_istendi.connect(ayarlari_kapat)
	ana_menuye_don()


# --- Durum geçişleri ---

func _level_modunda() -> bool:
	return level_no >= 0


func durum_degistir(yeni: int) -> void:
	durum = yeni
	hud.visible = durum == Durum.OYUN or durum == Durum.DURAKLADI
	hud.duraklat_butonu_goster(durum == Durum.OYUN)
	hud.yetenekleri_dondur(durum != Durum.OYUN)  # Duraklatmada düğme animasyonları durur.
	arena_cizim.canli = durum != Durum.DURAKLADI  # Yük gelişi ve güçlenme duraklatmada donar.
	if baloncuk_cizim != null:
		baloncuk_cizim.canli = durum == Durum.OYUN  # Ulti görselleri yalnız oyun sırasında akar.
	# Ulti müzik filtresi yalnız oyun sırasında: duraklatma/bitiş/menüde kapanır, devamda ulti sürüyorsa döner.
	Ses.ulti_filtre(durum == Durum.OYUN and _ulti_suruyor())
	if durum != Durum.OYUN and durum != Durum.DURAKLADI:
		_kalkan_izini_kes()  # Koşu bitti: yarım iz halka göstermez.
	if izgara != null:
		izgara.canli = not _level_modunda() and (durum == Durum.OYUN or durum == Durum.DURAKLADI)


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
	_kalkan_izini_kes()
	_ulti_iptal()  # Yarıda kalan ulti ya da nefes bölüme/levele taşınmasın (yetenekler orada sıfırlanmaz).
	Ses.kaybetme_sustur()
	kaybetme.durdur()
	kalkan.visible = true
	_yarim_kosuyu_kaydet()
	_geri_sayim_no += 1
	_sahneyi_temizle()
	hud.yetenekler_gorunur(false)  # Yalnız ana oyun (oyunu_baslat) yeniden açar.
	ana_menu.gizle()
	bolumler_ekrani.gizle()
	pause_ekrani.gizle()
	bitis_ekrani.gizle()
	ayarlar_ekrani.gizle()
	if skinler_ekrani != null:
		skinler_ekrani.gizle()
	if gorevler_ekrani != null:
		gorevler_ekrani.gizle()
	if level_sonu_ekrani != null:
		level_sonu_ekrani.gizle()
	_gorevler_duraklatmadan = false


func ana_menuye_don() -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	level_no = -1
	level_akisi = null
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
	if level_sonu_ekrani != null:
		level_sonu_ekrani.gizle()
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
	baloncuk_cizim.stil = Kayit.kalkan_skin  # Ulti kopya kalkanları da.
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
		if bolum_adi == "" and not _level_modunda():
			hud.skor_goster(skor)


# odak_ad verilirse o saldırının sayfası açılır; leveller_acik ise Durum B (Leveller) açılır.
func bolumler_ekranini_ac(odak_ad := "", leveller_acik := false) -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	level_no = -1
	level_akisi = null
	durum_degistir(Durum.BOLUMLER)
	bolumler_ekrani.goster(odak_ad, leveller_acik)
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


# bas_skor: zorluk skoruna eklenen başlangıç skoru (test kısayolu dışında 0; bkz. Ilerleme.kademe_skoru).
func oyunu_baslat(bas_skor := 0) -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	bolum_akisi = null
	level_no = -1
	level_akisi = null
	_ucretsiz_devam_kullanildi = false
	_ucretsiz_tepki_bekliyor = false
	_mavi_devam_sayisi = 0
	_kosu_basi_rekor = Kayit.rekor
	_yeni_kosu_temizle()
	skor = 0
	_bas_skor = bas_skor
	_baslangic_turu = Ilerleme.gecerli_baslangic(Kayit.baslangic_turu, Kayit.rekor)
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	yetenekler = Yetenekler.new()
	baloncuk = ZamanBaloncugu.new()
	_nefes_kalan = -1.0
	_bekleyen_yetenek_ogretici = ""
	_yetenek_ogretici_sirasi.clear()
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	hud.skor_goster(skor)
	var bas_kademe: int = _zorluk_kademesi()
	_son_yetenek_kademe = bas_kademe  # Başlangıç kademesinin kilitleri animasyonsuz açık gelir.
	hud.yetenekler_gorunur(true)
	_yetenek_hudunu_guncelle()
	_skinleri_uygula()
	arena_cizim.hiz_kademesi = bas_kademe
	hud.hiz_kademesi(bas_kademe, false)
	# Başlangıç skoruyla başlayınca serbest aralık o zorluğa göre; baştan başlarken eskisi gibi.
	_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(_zorluk_saniyesi()) if _bas_skor > 0 else SaldiriAkisi.ILK_SERBEST)
	durum_degistir(Durum.OYUN)
	Ses.kosu_basladi(bas_kademe)  # Pad hız kademesinde (PLAN.md §21).
	# İlk ana oyunda, oklar başlamadan önce temel öğretici (tasarım §5.2).
	if bolum_adi == "" and not Kayit.ogretici_gorulmus("TEMEL"):
		if ogretici.basla("TEMEL", true, kalkan.yon):
			_ogretici_saldiri = ""
			_ogretici_durumu_uygula()
	if izgara != null:
		izgara.sifirla()
		izgara.sure_ayarla(0.0 if ogretici.aktif() else _zorluk_saniyesi())


func _ana_oyun_akisini_kur(ilk_serbest: float = SaldiriAkisi.ILK_SERBEST) -> void:
	uretici.baslat(null, ilk_serbest)
	uretici.akis.ayna_bagla(cifte)
	uretici.akis.mavi_ok_acik = true
	uretici.akis.ogretici_bekle = func(ad: String) -> bool:
		return bolum_adi == "" and not Kayit.ogretici_gorulmus(ad)
	# Ulti/nefes sürerken mavi öğretici istenmez (§8 #7); mavi ok o zaman öğreticisiz gelir.
	uretici.akis.mavi_ogretici_bekle = func() -> bool:
		return bolum_adi == "" and not Kayit.ogretici_gorulmus("MAVI_OK") and not _ulti_suruyor() \
			and _nefes_kalan <= 0.0


# Bir saldırının bölümünü verilen seviyeden (0 tabanlı; seviye sayısı = boss) başlatır (PLAN.md §40).
func bolumu_baslat(ad: String, seviye: int) -> void:
	_ekranlari_kapat()
	bolum_adi = ad
	bolum_seviye = seviye
	level_no = -1
	level_akisi = null
	_bolum_baslangic_seviye = seviye
	_ucretsiz_devam_kullanildi = false
	_mavi_devam_sayisi = 0
	_yeni_kosu_temizle()
	skor = 0
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	yetenekler = Yetenekler.new()  # Ustalıkta kalkan düğmesi, boss'ta yük + elle Kurtarıcı; ulti yok (2026-12-19).
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	bolum_akisi = BolumAkisi.new(_bolum_rng, ad, seviye)
	_son_yetenek_kademe = Yetenekler.KALKAN_KADEME if CifteKalkan.ustalik_gereken(seviye) > 0 else 0
	hud.yetenekler_gorunur(true, false)
	hud.bolumde_goster(bolum_akisi.seviye_sayisi(), bolum_akisi.boss_var())
	_skinleri_uygula()
	var hiz := HizOku.kademe_bul(bolum_akisi.hiz_saniyesi())
	arena_cizim.hiz_kademesi = hiz
	hud.hiz_kademesi(hiz, false)
	uretici.baslat(bolum_akisi)
	bolum_akisi.ayna_bagla(cifte)
	if izgara != null:
		izgara.sifirla()
	durum_degistir(Durum.OYUN)
	Ses.kosu_basladi(hiz)


# Ezber tabanlı bir leveli (0 tabanlı) başlatır: tek can, sabit tohumlu akış, hedef blok sayısı.
func level_baslat(i: int) -> void:
	_ekranlari_kapat()
	bolum_adi = ""
	bolum_akisi = null
	level_no = clampi(i, 0, LevelTablolari.sayi() - 1)
	Kayit.level_deneme_ekle(level_no)
	_ucretsiz_devam_kullanildi = false
	_ucretsiz_tepki_bekliyor = false
	_mavi_devam_sayisi = 0
	_yeni_kosu_temizle()
	skor = 0
	gecen_sure = 0.0
	cifte = CifteKalkan.new()
	seri = SeriSayaci.new()
	_donma_kalan = 0.0
	level_akisi = LevelAkisi.new(level_no)
	hud.levelde_goster(level_no, level_akisi.hedef())
	_skinleri_uygula()
	var hiz := HizOku.kademe_bul(level_akisi.hiz_saniyesi())
	arena_cizim.hiz_kademesi = hiz
	hud.hiz_kademesi(hiz, false)
	uretici.baslat(level_akisi)
	level_akisi.ayna_bagla(cifte)
	if izgara != null:
		izgara.sifirla()
	durum_degistir(Durum.OYUN)
	Ses.kosu_basladi(hiz)


func _sonraki_level() -> void:
	if _level_modunda() and level_no + 1 < LevelTablolari.sayi():
		level_baslat(level_no + 1)


# Bitiş/pause ekranındaki Tekrar: level aynı levelden sıfırdan, bölüm baştan başlar.
func _tekrar() -> void:
	if _level_modunda():
		level_baslat(level_no)
	elif bolum_adi == "":
		oyunu_baslat()
	else:
		# Kayıptan sonra "Baştan başla": ölünen seviyenin başı (1. seviye değil); pause/zaferden Tekrar bölüm başı.
		var kayip_mi: bool = durum == Durum.BITTI and bolum_akisi != null and not bolum_akisi.tamamlandi
		bolumu_baslat(bolum_adi, bolum_seviye if kayip_mi else 0)


# Bitiş/pause ekranındaki Menü: levelden Bölümler'e, bölümden o saldırının sayfasına, ana oyundan ana menüye.
func _menuye_don() -> void:
	Kayit.kaydet()  # Yarıda kalan sayaçlar kaybolmasın (PLAN.md §41).
	if _level_modunda():
		bolumler_ekranini_ac("", true)
	elif bolum_adi == "":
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
		# Boss'a girerken kalkan düğmesine bir hak verilir (2026-12-19; eskiden halka takılı gelirdi).
		if not cifte.halka_var:
			yetenekler.kalkan_hakki = true


# "Bölümler'de bir seviye geç" görevi (PLAN.md §44): geçilen her yeni seviye +1 yazar. Koşunun
# başladığı seviye ve aynı seviyeden yeniden başlama sayılmaz (test modunda da sayılmaz).
func seviye_gorevini_say(seviye: int) -> void:
	if _bolum_test_modu() or seviye <= _bolum_baslangic_seviye:
		return
	_gorev_bitti(Kayit.sayac_ekle("bolum_seviye", seviye - _bolum_baslangic_seviye))
	_bolum_baslangic_seviye = seviye


# Boss aşaması: 1'den itibaren ızgara nabzı + en sert pad.
func _boss_asamasi(asama: int) -> void:
	if asama <= 0:
		return
	if izgara != null:
		izgara.nabiz = 1.0
	Ses.hiz_kademesi(4)  # Kenar uyarısı çerçevesi kullanıcı isteğiyle kaldırıldı (2026-12-18).


func _boss_efektlerini_sifirla() -> void:
	if izgara != null:
		izgara.nabiz = 0.0


func _boss_darbesi(dalga: int, toplam: int) -> void:
	hud.boss_hasari(float(dalga) / maxf(float(toplam), 1.0))


# Bölüm zaferi: boss ilk kez yenildiyse başarım sayacı artar (eski doğrudan mavi ok ödülü kalktı;
# ödülü oyuncu görev ekranından "Topla" ile alır). Bitiş ekranı yeni başarımları yazar.
func _zafer() -> void:
	_zafer_basarimlari = []
	if not _bolum_test_modu() and BolumTablolari.boss_var(bolum_adi):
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


# Bölümün verdiği hak: ayna hakkı ve halka. Level modunda tek can kuralı gereği halka verilmez.
func _hak_ver() -> void:
	cifte.hak_ver()
	if _level_modunda():
		cifte.halka_var = false
		return
	_halkayi_goster()


# Halka çizimi CifteKalkan.halka_var'ı izler; yeni dolduysa 4 parça birleşir. Düğmeyle takılan
# halkanın ışık izi sürerken çizim bekler (iz bitince _kalkan_izi_ilerle çağırır).
# Yük parçası yoldayken güçlü görünüm beklenir: 4. parça oturunca ArenaCizim kendisi başlatır (§7.2).
func _halkayi_goster() -> void:
	if cifte.halka_var and not arena_cizim.halka_var and _halka_iz_kalan < 0.0:
		arena_cizim.halka_kazanildi()
		if bolum_adi == "" and not _level_modunda():  # İz sürerken gelen yükler halka belirince görünür.
			arena_cizim.yuk_sayisi = yetenekler.yuk
	arena_cizim.halka_guclu = cifte.guclu_mu()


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
	pause_ekrani.goster()
	durum_degistir(Durum.DURAKLADI)


func devam_et() -> void:
	pause_ekrani.gizle()
	if bolum_adi == "" and not _level_modunda() and not Ses.pad_caliyor():
		Ses.menu_modu(false)
		Ses.hiz_kademesi(_zorluk_kademesi())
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
	durum_degistir(Durum.OYUN)


static func mavi_devam_maliyeti(devam_sayisi: int) -> int:
	return 1 << clampi(devam_sayisi, 0, 20)


# Ustalık seviyesinde mavi devam bedeli: seviye numarası (1 tabanlı) × 2^devam sayısı → 7. seviyede 7, 14, 28 ...
# seviye 0 tabanlıdır (boss = seviye sayısı). Baştan başlayınca devam sayısı sıfırlanır.
static func bolum_devam_maliyeti(seviye: int, devam_sayisi: int) -> int:
	return maxi(seviye + 1, 1) << clampi(devam_sayisi, 0, 20)


# Hız kademesi: bölümde/levelde kendi hız saniyesi, ana oyunda skordan eşdeğer saniye.
func _etkin_hiz_kademesi() -> int:
	return _zorluk_kademesi()


# Zorluk saniyesi: levelde ve bölümde sabit hız saniyesi; ana oyunda skordan eşdeğer saniye
# (tasarım 2026-12-18 §6.1). gecen_sure zorluğa girmez.
func _zorluk_saniyesi() -> float:
	if _level_modunda() and level_akisi != null:
		return level_akisi.hiz_saniyesi()
	if bolum_adi != "" and bolum_akisi != null:
		return bolum_akisi.hiz_saniyesi()
	return Ilerleme.esdeger_saniye(_zorluk_skoru())


# Ana oyunun zorluk skoru: gerçek skor hızlı başlangıç türüne göre sıkıştırılır (kademe 1–2 kısalır),
# test kısayolunun başlangıç skoru eklenir. Ekrandaki skor ve rekor gerçek skordur.
func _zorluk_skoru() -> int:
	return Ilerleme.zorluk_skoru(skor, _baslangic_turu) + _bas_skor


func _zorluk_kademesi() -> int:
	return HizOku.kademe_bul(_zorluk_saniyesi())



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
	if durum != Durum.BITTI:
		return
	if bolum_adi != "":
		# Ustalıkta devam: bedel seviye numarası × 2^devam sayısı; seviye kaldığı yerden sürer (baştan başlamaz).
		if bolum_akisi == null or not Kayit.mavi_ok_harca(bolum_devam_maliyeti(bolum_seviye, _mavi_devam_sayisi)):
			return
		_mavi_devam_sayisi += 1
		_kalp_tamiriyle_devam_et()
		return
	var maliyet: int = mavi_devam_maliyeti(_mavi_devam_sayisi)
	if not Kayit.mavi_ok_harca(maliyet):
		return
	_mavi_devam_sayisi += 1
	_kalp_tamiriyle_devam_et()


func _kalp_tamiriyle_devam_et() -> void:
	bitis_ekrani.gizle()
	Ses.kaybetme_sustur(0.25)
	_donma_kalan = 0.0
	_zaman_olcegi = 1.0
	_yavas_gecen = -1.0
	_ulti_iptal()  # Ölümde zaten kapandı; devam nefes ya da kopya taşımaz, üretim açık başlar.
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
	if bolum_adi == "" and not _level_modunda():
		hud.skor_goster(skor)  # Bölümde skor kutusu ve seviye çizgisi olduğu gibi kalır (skor_goster onları değiştirir).
	hud.hiz_kademesi(_etkin_hiz_kademesi(), false)
	if bolum_adi != "" and bolum_akisi != null:
		hud.skor_kutusu.visible = false  # Ölüm sahnesi onu açmış olabilir; ustalıkta skor yok.
		uretici.baslat(bolum_akisi)  # Seviye akışı korunur: kaldığı yerden sürer.
	else:
		_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(_zorluk_saniyesi()))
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
	Ses.hiz_kademesi(_etkin_hiz_kademesi())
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
	if bolum_adi != "" or _level_modunda():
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
	_ulti_iptal()  # Yarıda kalan ulti iptal; ulti dolumu korunur (spec §4.6).
	_olum_say()
	if izgara != null and seri.katman() >= 1:
		izgara.cokus_baslat()
	if izgara != null:
		izgara.sure_ayarla(0.0)
	Ses.seri_katmani(0)
	durum_degistir(Durum.BITTI)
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
	if not is_inside_tree():
		return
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
		var devam_var: bool = bool(secenekler.get("ucretsiz_devam", false)) or int(secenekler.get("mavi_devam_maliyet", 0)) > 0
		if not devam_var:
			kaybetme.parcalan()


# Bölüm sonu: vurulunca (tamam = false) ya da son kademe geçilince (tamam = true).
func _bolum_bitir(tamam: bool) -> void:
	if not tamam:
		_olum_say()
	Engine.time_scale = 1.0
	_boss_efektlerini_sifirla()
	Ses.seri_katmani(0)
	if izgara != null:
		izgara.sifirla()
	_geri_sayim_no += 1
	durum_degistir(Durum.BITTI)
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
		var devam_bedeli: int = bolum_devam_maliyeti(bolum_seviye, _mavi_devam_sayisi)
		bitis_ekrani.bolum_goster(tr("SALDIRI_" + bolum_adi), bolum_seviye,
				bolum_akisi.seviye_sayisi(), tamam, devam_bedeli, Kayit.mavi_ok,
				_zafer_basarimlari)
		_zafer_basarimlari = []
		if tamam:
			_menu_muzigi()
		else:
			Ses.kaybetme_baslat()
			kaybetme.atmaya_basla(Muzik.KAYBETME_TEMPO, bitis_ekrani.durum_rengi("normal"))
			if Kayit.mavi_ok < devam_bedeli:
				kaybetme.parcalan()  # Devam alınabiliyorsa kalp çatlak kalır; süre bitince (devam_suresi_bitti) parçalanır.


# Level zaferi: üretim durur, bölüm zaferindeki ağır çekim + patlama efekti oynar, sonra level sonu paneli açılır.
func _level_zafer() -> void:
	if level_akisi == null or level_akisi.tamamlandi:
		return
	level_akisi.tamamlandi = true
	uretici.durdur()
	Engine.time_scale = 0.3
	_geri_sayim_no += 1
	var no := _geri_sayim_no
	arena_cizim.zafer_patlamasi()
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.5, true, false, true).timeout
	if no != _geri_sayim_no:
		return
	Engine.time_scale = 1.0
	_oklari_temizle(true)
	Ses.pad_sustur(0.2)
	await get_tree().create_timer(0.6, true, false, true).timeout
	if no != _geri_sayim_no:
		return
	_level_bitir(true)


# Level sonu: bitis_ekrani (skor/rekor/devam satın alma) levellerde hiç açılmaz.
func _level_bitir(tamam: bool) -> void:
	Engine.time_scale = 1.0
	_boss_efektlerini_sifirla()
	Ses.seri_katmani(0)
	if izgara != null:
		izgara.sifirla()
	_geri_sayim_no += 1
	durum_degistir(Durum.BITTI)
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
	if not is_inside_tree():
		return
	await get_tree().create_timer(BITIS_GECIKMESI if tamam else BITIS_ACILIS).timeout
	if no != _geri_sayim_no or durum != Durum.BITTI:
		return
	_donusum_uygula(Transform2D.IDENTITY)
	if tamam:
		var sonraki_var: bool = level_no + 1 < LevelTablolari.sayi()
		var ilk_gecis: bool = Kayit.level_gec(level_no)
		var odul_miktari: int = LevelTablolari.odul(level_no) if ilk_gecis else 0
		if odul_miktari > 0:
			Kayit.mavi_ok_ekle(odul_miktari)
		level_sonu_ekrani.goster_zafer(level_no, odul_miktari, sonraki_var)
		_menu_muzigi()
	else:
		var hedef_sayi: int = level_akisi.hedef() if level_akisi != null else 1
		level_sonu_ekrani.goster_kayip(level_no, skor, hedef_sayi)
		await get_tree().create_timer(maxf(Kaybetme.TOPLAM + KAYBETME_SONRASI - BITIS_ACILIS, 0.0)).timeout
		if no == _geri_sayim_no and durum == Durum.BITTI:
			kaybetme.parcalan()


# Menüde (ve bölüm tamamlanınca) pad ve demo notaları kısık çalar (PLAN.md §18).
func _menu_muzigi() -> void:
	Ses.menu_modu(true)
	Ses.pad_baslat()


func _olum_sesi() -> void:
	Ses.an_cal("olum")
	Ses.pad_sustur(Ses.OLUM_SONMESI)


# Kalbe ok değdi: kalp kırılma canlandırmasına geçer, sarsıntı _process'te uygulanır.
func _devam_suresi_bitti() -> void:
	if durum == Durum.BITTI:
		kaybetme.parcalan()


func _kaybetmeyi_baslat() -> void:
	if Kayit.skin == "ruh":
		Ses.ruh_catladi()
	arena_cizim.kalp_gorunur = false
	var merkez: Vector2 = get_viewport_rect().size / 2.0 if is_inside_tree() else arena.merkez
	kaybetme.baslat(arena_cizim.kalp_noktalari(arena.merkez, arena.kalp_yaricapi), arena.merkez,
		arena.kisa_kenar, merkez, Kayit.skin)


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
	if level_sonu_ekrani != null:
		level_sonu_ekrani.yerlesimi_uygula(ekran)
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
	if bolum_adi == "" and not _level_modunda() and (durum == Durum.OYUN or durum == Durum.DURAKLADI):
		Kayit.rekor_dene(skor)
		_cubuga_ekle()  # Yarıda bırakılan koşu da çubuğa sayılır (PLAN.md §44).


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


# Biten öğreticiyi kaydeder; sırada başkası varsa gerçek görünümü geri getirip onu açar.
# Kuyruk kendiliğinden (DENEME tamamlanarak) bitince bekleyen gerçek saldırı iptal edilir, oyun serbest
# aralıktan devam eder (§57 C). "Geç" ile atlanınca saldırı iptal edilmez, normal başlar (spec
# 2026-12-18 §6.6 "Geç" hatası): öğretici açılınca atlanan saldırı adı ve Kıskaç uyarısı şimdi gelir.
func _ogretici_bitisini_isle() -> void:
	var biten := ogretici.biten_al()
	if biten == "":
		return
	var gecildi := ogretici.gecildi
	Kayit.ogretici_gordu(biten)
	Kayit.kaydet()
	if not _ogretici_kuyrugu.is_empty():
		_gercek_gorunumu_dondur()
		_siradaki_ogretici()
	elif _ogretici_saldiri != "":
		var saldiri := _ogretici_saldiri
		_ogretici_saldiri = ""
		if gecildi:
			hud.saldiri_adi_goster(tr("SALDIRI_" + saldiri))
			if saldiri == "KISKAC":
				_kiskac_uyarisi_baslat()
		elif uretici != null and uretici.akis != null and uretici.akis.has_method("saldiri_iptal"):
			uretici.akis.saldiri_iptal(_zorluk_saniyesi())
	_uretim_durumunu_guncelle()


func _mavi_ogretici_baslat() -> void:
	if durum != Durum.OYUN or bolum_adi != "" or _level_modunda():
		return
	if _ulti_suruyor() or _nefes_kalan > 0.0:
		return  # Spec §8 #7: ulti/nefeste açılmaz; akış mavi_ogretici_bekle false görüp normal sürer.
	if ogretici.basla("MAVI_OK"):
		_ogretici_saldiri = ""
		_ogretici_durumu_uygula()
		Ses.an_cal("kart")


# Açık öğreticinin kartını o anki adıma göre üstte gösterir.
func _ogretici_karti_goster() -> void:
	var baslik: String
	var metin: String
	var gorev := ""
	if ogretici.ad == "TEMEL":
		baslik = tr("TEMEL_BASLIK")
		metin = tr("TEMEL_METIN")
		if ogretici.asama == Ogretici.Asama.CEVIR:
			gorev = tr("TEMEL_2_GOREV")
		elif ogretici.asama == Ogretici.Asama.PRATIK:
			gorev = tr("TEMEL_4_GOREV")
	elif Ogretici.DUGME_TURU.has(ogretici.ad) or ogretici.ad == "YUK":
		baslik = tr(ogretici.ad + "_BASLIK")
		metin = tr(ogretici.ad + "_METIN")
		if ogretici.asama == Ogretici.Asama.ISARET:
			gorev = tr("DUGME_GOREV")
	elif ogretici.ad == "MAVI_OK":
		baslik = tr("MAVI_OK_ADI")
		metin = tr("ACIKLAMA_MAVI_OK")
	else:
		baslik = tr("SALDIRI_" + ogretici.ad)
		metin = tr("ACIKLAMA_" + ogretici.ad)
		if ogretici.asama == Ogretici.Asama.DENEME and ogretici.ad == "KISKAC":
			gorev = tr("CIFT_GOREV")
	var etiket: String
	match ogretici.asama:
		Ogretici.Asama.CEVIR, Ogretici.Asama.DENEME, Ogretici.Asama.PRATIK, Ogretici.Asama.ISARET:
			etiket = tr("OGRETICI_DENE")
		Ogretici.Asama.GOSTERIM:
			etiket = tr("OGRETICI_IZLE")
		_:
			etiket = tr("OGRETICI_ETIKET")
	hud.tanitim_goster(baslik, metin, etiket, ogretici.adim_no(), ogretici.adim_sayisi(), gorev)
	if ogretici.asama == Ogretici.Asama.CEVIR:
		hud.gorev_sayaci(ogretici.deneme_sayisi(), Ogretici.DENEME_YON_SAYISI)
	elif ogretici.asama == Ogretici.Asama.PRATIK:
		hud.gorev_sayaci(ogretici.pratik_sayisi(), Ogretici.PRATIK_OK_SAYISI)


# "Geç" tuşu / Enter: kartı ya da gösterimi atlar; adım değişimini hemen uygular.
func _ogretici_gec() -> void:
	if durum != Durum.OYUN:
		return
	if ogretici.gec():
		_ogretici_durumu_uygula()
		_ogretici_bitisini_isle()


# Öğretici adımına göre kartı, hayalet gösterimi, "Sıra sende!"yi ve alt düğmeyi ayarlar.
func _ogretici_durumu_uygula() -> void:
	var asama := ogretici.asama
	var degisti: bool = asama != _ogretici_asama
	_ogretici_asama = asama
	if degisti and ogretici.adim_no() > 1:
		Ses.cubuk_tiki(ogretici.adim_no())  # Adım değişimi: yükselen kısa nota (PLAN.md §51).
	if degisti:
		match asama:
			Ogretici.Asama.OKUMA:
				if hayalet.pratik_aktif() or hayalet.deneme_aktif():
					hayalet.durdur()
				_ogretici_karti_goster()
				hud.tanitim_ilerleme(0.0, true)
				hud.alt_dugme_goster(false)
				_deneme_gorsellerini_kapat()
			Ogretici.Asama.CEVIR:
				if hayalet.pratik_aktif() or hayalet.deneme_aktif():
					hayalet.durdur()
				_ogretici_okuma_acik = false
				_ogretici_karti_goster()
				hud.gec_gizle()  # TEMEL'de Geç yok.
				_deneme_gorsellerini_kapat()
			Ogretici.Asama.PRATIK:
				_gercek_gorunumu_dondur()
				_deneme_gorsellerini_kapat()
				_ogretici_karti_goster()
				hud.gec_gizle()
				isaretler.iz_ac(true)
				_pratik_kullanilan.clear()
				_pratik_yon = Yon.YOK
				_pratik_oku_gonder()
			Ogretici.Asama.DENEME:
				_gercek_gorunumu_dondur()
				_deneme_gorsellerini_kapat()
				_ogretici_karti_goster()
				hud.alt_dugme_goster(false)  # Saldırı öğreticilerinde Geç kalır ve tamamını atlar.
				isaretler.iz_ac(true)
				_saldiri_denemesini_baslat()
			Ogretici.Asama.GOSTERIM:
				if hud.tanitim.visible:
					hud.tanitim_etiketi(tr("OGRETICI_IZLE"), ogretici.adim_no())
				else:
					_ogretici_karti_goster()
				_gosterimi_baslat(ogretici.ad)
				hud.alt_dugme_goster(false)
				_deneme_gorsellerini_kapat()
			Ogretici.Asama.ISARET:
				# Oyun durgun, sahne boş; el düğmeyi gösterir, kart "Bas!" der, Geç kalır (§6.6).
				_ogretici_karti_goster()
				hud.alt_dugme_goster(false)
				hud.el_isareti_goster(String(Ogretici.DUGME_TURU.get(ogretici.ad, "")))
			_:
				if hayalet.pratik_aktif() or hayalet.deneme_aktif():
					hayalet.durdur()
				_gercek_gorunumu_dondur()
				kalkan.karsi_goster(0.0)
				hud.tanitim_gizle()
				hud.gec_gizle()
				hud.el_isareti_gizle()
				_deneme_gorsellerini_kapat()
	if asama == Ogretici.Asama.CEVIR and not _ogretici_okuma_acik and ogretici.okuma_bitti():
		_ogretici_okuma_acik = true
		isaretler.iz_ac(true)
		_deneme_isaretlerini_guncelle()
	hud.gec_etkin(ogretici.gec_etkin())


# "Kalkanı Çevir" adımında istenen kenarın yayını, görev sayacını ve parmak ipucunu ayarlar.
func _deneme_isaretlerini_guncelle() -> void:
	var yon: int = ogretici.istenen_yon()
	hud.gorev_sayaci(ogretici.deneme_sayisi(), Ogretici.DENEME_YON_SAYISI)
	if isaretler != null:
		if yon == Yon.YOK:
			isaretler.gizle()
		else:
			isaretler.goster(yon)
	if yon == Yon.YOK:
		hayalet.parmak_ipucu_durdur()
	else:
		hayalet.parmak_ipucu_baslat(yon)


func _deneme_gorsellerini_kapat() -> void:
	if isaretler != null:
		isaretler.iz_ac(false)
		isaretler.gizle()
	if hayalet != null:
		hayalet.parmak_ipucu_durdur()
		hayalet.cift_ipucu_durdur()


# "Oku Durdur" adımı: kullanılmamış yönlerden, kalkanın bakmadığı rastgele bir yöne tek yavaş ok gönderir.
func _pratik_oku_gonder() -> void:
	if _pratik_yon == Yon.YOK:
		var uygun: Array[int] = []
		for y: int in Yon.HEPSI:
			if not _pratik_kullanilan.has(y) and y != kalkan.yon:
				uygun.append(y)
		if uygun.is_empty():
			for y: int in Yon.HEPSI:
				if not _pratik_kullanilan.has(y):
					uygun.append(y)
		if uygun.is_empty():
			return
		_pratik_yon = uygun[randi() % uygun.size()]
	hayalet.pratik_baslat(arena, _pratik_yon)


# Saldırı öğreticisinin DENEME adımını başlatır (veya geri sarma sonrası baştan kurar).
func _saldiri_denemesini_baslat() -> void:
	hayalet.deneme_baslat(ogretici.ad, _zorluk_saniyesi(), arena)
	kalkan.karsi_goster(0.0)
	if ogretici.ad == "KISKAC":
		hayalet.cift_ipucu_oynat(true)
	elif ogretici.ad == "MAVI_OK":
		kalkan.cevir(Yon.SAG)


func _pratik_sonuc(blok: bool, ok: Ok) -> void:
	if geri_sarma.aktif:
		return
	if ogretici.asama == Ogretici.Asama.PRATIK:
		if blok:
			_blok_efekti(ok)
			_pratik_kullanilan.append(_pratik_yon)
			_pratik_yon = Yon.YOK
			ogretici.pratik_tamam()
			hud.gorev_sayaci(ogretici.pratik_sayisi(), Ogretici.PRATIK_OK_SAYISI)
			Ses.blok()
			if ogretici.pratik_sayisi() < Ogretici.PRATIK_OK_SAYISI:
				_pratik_oku_gonder()
		else:
			# Ok çekirdeğe değdi: gerçek oyunda ölüm/hasar yok; ok geri sarılıp deneme yeniden kurulur (§57 B).
			ogretici.pratik_kacti()
			_geri_sarma_baslat()
	elif ogretici.asama == Ogretici.Asama.DENEME:
		if blok:
			_blok_efekti(ok)
			if ok.pingpong_ses != "":
				Ses.an_cal(ok.pingpong_ses)
			else:
				Ses.blok()
		else:
			# Saldırı denemesinde kaçan ok: ölüm yok, geri sarılıp DENEME baştan kurulur (§57 C).
			_geri_sarma_baslat()


# Ekrandaki hayalet oklarını (kaçan ok dahil) mevcut oranlarından geri sarar.
func _geri_sarma_baslat() -> void:
	var oklar_: Array = []
	for o in hayalet.oklar.get_children():
		if not o.is_queued_for_deletion():
			oklar_.append(o)
	geri_sarma.baslat(arena, oklar_)


# Geri sarma bitti: aynı başlangıç durumundan (oklar temiz, kalkan son yönünde) deneme yeniden kurulur.
func _geri_sarma_bitti() -> void:
	if ogretici.asama == Ogretici.Asama.PRATIK:
		_pratik_oku_gonder()
	elif ogretici.asama == Ogretici.Asama.DENEME:
		_saldiri_denemesini_baslat()


# Zorunlu adımda yanlış hareket uyarısı; zorla=false iken açık uyarı varken yenisi basılmaz.
func _ogretici_uyar(anahtar: String, zorla := false) -> void:
	if not zorla and hud.uyari_acik():
		return
	hud.ogretici_uyari(tr(anahtar))


# Kaymayan tek dokunuş: zorunlu adımlarda halka çizer ve yanlışsa uyarır.
func _tek_dokunus(konum: Vector2) -> void:
	if durum != Durum.OYUN or not ogretici.zorunlu_adim():
		return
	isaretler.dokunus_ekle(konum)
	if ogretici.asama == Ogretici.Asama.CEVIR or ogretici.asama == Ogretici.Asama.PRATIK:
		_ogretici_uyar("UYARI_DOKUNMA")


# Zorunlu adımların her kare işleri: pratik oku, basılı tutma uyarısı.
func _zorunlu_adim_ilerle(delta: float, t: float) -> void:
	var simdi := Time.get_ticks_msec() / 1000.0
	if ogretici.asama == Ogretici.Asama.PRATIK:
		hayalet.pratik_kalkan_yon = kalkan.yon
		if not geri_sarma.aktif:
			hayalet.ilerle(delta, t)
	if ogretici.zorunlu_adim() and not ogretici.zorunlu_tamam():
		if kaydirma.durgun_basili(simdi, BASILI_UYARI_SURESI):
			_ogretici_uyar("UYARI_BASILI", true)


# Oyun içi hatırlatma (PLAN.md §56): ilk Kıskaç'larda ayna kapalıyken ısırık okları yarı yola
# gelince "Çift dokun!" yazısı ve el bir kez çıkar.
func _kiskac_hatirlatmasi() -> void:
	var kiskac := kiskac_aktif() and not ogretici.aktif()
	if kiskac and not _kiskac_onceki and Kayit.kiskac_hatirlatma > 0:
		_kiskac_ipucu_hazir = true
		Kayit.kiskac_hatirlatma -= 1
		Kayit.kaydet()
	_kiskac_onceki = kiskac
	if not kiskac:
		_kiskac_ipucu_hazir = false
		return
	if not _kiskac_ipucu_hazir or cifte.acik or not cifte.hak_var:
		return
	for ok: Ok in oklar.get_children():
		if ok.isirik and not ok.is_queued_for_deletion() and ok.oran <= KISKAC_IPUCU_ORANI:
			_kiskac_ipucu_hazir = false
			hud.ipucu_goster(tr("IPUCU_CIFT_DOKUN"))
			hayalet.cift_ipucu_oynat(false)
			return


func _gosterimi_baslat(ad: String) -> void:
	if _soluk_tween:
		_soluk_tween.kill()
	arena_cizim.halka_gizli = true
	hayalet.baslat(ad, _zorluk_saniyesi(), arena)
	kalkan.visible = false
	oklar.modulate.a = GERCEK_SOLUK
	uretici.modulate.a = GERCEK_SOLUK


# Hologramı kapatır; gerçek kalkan, halka ve oklar yeniden görünür.
func _gercek_gorunumu_dondur() -> void:
	hayalet.durdur()
	if geri_sarma != null:
		geri_sarma.iptal()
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
	_bekleyen_yetenek_ogretici = ""
	_yetenek_ogretici_sirasi.clear()
	if hud != null:
		hud.el_isareti_gizle()
		hud.ulti_ipucu_gizle()
	_uretim_durumunu_guncelle()
	_ogretici_asama = Ogretici.Asama.YOK
	_ogretici_okuma_acik = false
	_pratik_yon = Yon.YOK
	_pratik_kullanilan.clear()
	arena_cizim.halka_gizli = false
	if hayalet != null:
		hayalet.durdur()
	if geri_sarma != null:
		geri_sarma.iptal()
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
	kurtarici.sifirla()
	arena_cizim.halka_sifirla()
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
	if ok.bumerang_ruzgarli_mi():
		kalkan.parla()  # Rüzgarlı bumerang kırılmaz; kendi rüzgar dağılması + kalkan parlaması yeter.
		kalkan.geri_tep(ok.yon)
		return
	efektler.blok(ok.konum(arena), ok.aci(), int(Tema.efekt("kivilcim")), arena.kisa_kenar,
		ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin, true)
	kalkan.parla()
	kalkan.geri_tep(ok.yon)


# Mavi ok toplama: çekirdeğe değince toplanır.
func _mavi_ok_topla(ok: Ok) -> void:
	ok.queue_free()
	Kayit.mavi_ok_ekle(1)
	efektler.mavi_topla(arena.merkez, arena.kisa_kenar)
	Ses.an_cal("hak")
	hud.mavi_ok_kazanildi()
	if _gorev_sayilir():
		_gorev_bitti(Kayit.sayac_ekle("mavi_ok", 1, false))


# --- Ekran ve sistem olayları ---

func _ekran_degisti() -> void:
	var boyut := get_viewport_rect().size
	arena = Arena.new(boyut)
	var olcek := float(get_window().size.y) / boyut.y
	var esik := KaydirmaAlgilayici.esik_hesapla(DisplayServer.screen_get_dpi(), olcek, arena.kisa_kenar)
	kaydirma = KaydirmaAlgilayici.new(esik)
	arena_cizim.ayarla(arena)
	baloncuk_cizim.ayarla(arena, boyut)
	kalkan.ayarla(arena)
	uretici.arena = arena
	if izgara != null:
		izgara.ayarla(arena.merkez, arena.kalkan_yaricapi)
	if isaretler != null:
		isaretler.ayarla(arena)
	if hayalet != null:
		hayalet.ayarla(arena)
	if geri_sarma != null:
		geri_sarma.queue_redraw()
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
	if geri_sarma != null:
		geri_sarma.tema_degisti()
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
	if level_sonu_ekrani != null and level_sonu_ekrani.visible:
		level_sonu_ekrani.yerlesimi_uygula(boyut)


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
			oyunu_baslat()
		return
	if durum == Durum.MENU or durum == Durum.BOLUMLER:
		_demo_ilerle(delta)
		return
	if durum != Durum.OYUN:
		return
	_yetenek_hudunu_guncelle()
	_kalkan_izi_ilerle(delta)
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
	if geri_sarma.aktif:
		geri_sarma.ilerle(delta)
	kiskac_uyarisi.ilerle(delta)
	arena_cizim.uyari = kiskac_uyarisi.parlaklik()
	var od := delta * ogretici.hiz_carpani() * _zaman_olcegi
	gecen_sure += od
	var t := _zorluk_saniyesi()  # Ana oyunda skordan eşdeğer saniye, bölüm/levelde sabit hız saniyesi.
	if _level_modunda():
		Zorluk.asiri = level_akisi.asiri()
	elif bolum_adi == "":
		Zorluk.asiri = 0.0
		var hiz_kademesi := HizOku.kademe_bul(t)
		arena_cizim.hiz_kademesi = hiz_kademesi
		if izgara != null:
			izgara.sure_ayarla(0.0 if ogretici.aktif() else t)
		hud.hiz_kademesi(hiz_kademesi, true)  # Yükselişte kademe sesi (PLAN.md §19).
		Ses.hiz_kademesi(hiz_kademesi)  # Pad sertleşir (PLAN.md §21); aynı kademede iş yapmaz.
		# Görev "2. hız kademesine ulaş" (PLAN.md §44); kademeden Tekrar da sayılır.
		if _gorev_sayilir():
			_gorev_bitti(Kayit.sayac_en_az("kademe_en", hiz_kademesi, false))
	else:
		Zorluk.asiri = bolum_akisi.asiri()
		if izgara != null:
			izgara.sure_ayarla(0.0)
		hud.seviye_ilerleme(bolum_akisi.seviye_ilerleme())
	cifte.ilerle(od)
	_karsi_kalkani_guncelle()
	if kurtarici.aktif:
		var kurtarici_r := kurtarici.ilerle(od)
		arena_cizim.halka_patlama_guncelle(kurtarici_r, kurtarici.oran(), kurtarici.aktif)
		_kurtarici_oklari_temizle(kurtarici_r)
	_ulti_ilerle(delta, od)
	if not _oklari_ilerlet(od):
		return
	_uretim_durumunu_guncelle()
	uretici.varis_suresi = Zorluk.varis_suresi(t)
	uretici.ilerle(od, t)
	var aktif_kademe: int = HizOku.kademe_bul(t)
	_siradaki_oku_isaretle(aktif_kademe)
	_kiskac_hatirlatmasi()
	_bekleyen_yetenek_ogreticisini_baslat()
	if ogretici.aktif():
		if ogretici.asama == Ogretici.Asama.OKUMA:
			hud.tanitim_ilerleme(ogretici.ilerleme())
		elif ogretici.asama == Ogretici.Asama.ISARET:
			hud.tanitim_ilerleme(ogretici.ilerleme())
			hud.el_isareti_ilerle(delta)
		elif ogretici.asama == Ogretici.Asama.CEVIR or ogretici.asama == Ogretici.Asama.PRATIK:
			hud.tanitim_ilerleme(ogretici.ilerleme())
		elif ogretici.asama == Ogretici.Asama.GOSTERIM:
			hayalet.ilerle(delta, t)
			hud.tanitim_ilerleme(ogretici.ilerleme(hayalet.ilerleme()))
		elif ogretici.asama == Ogretici.Asama.DENEME:
			hayalet.pratik_kalkan_yon = kalkan.yon
			if not geri_sarma.aktif:
				hayalet.ilerle(delta, t)
			kalkan.karsi_goster(hayalet.deneme_ayna_orani())
			hud.tanitim_ilerleme(ogretici.ilerleme(hayalet.ilerleme()))
		_zorunlu_adim_ilerle(delta, t)
		ogretici.ilerle(delta, not geri_sarma.aktif and hayalet.bitti())
		_ogretici_durumu_uygula()
		_ogretici_bitisini_isle()


# Sahnede aktif okları ilerletir ve çarpışmaları işler; vuruşla oyun/bölüm biterse false döner.
func _oklari_ilerlet(od: float) -> bool:
	# Ulti (spec §6.4): baloncuktaki normal ve bumerang oklar yavaşlar; çarpan okun ilerlemeden önceki
	# mesafesinden. Bumerangın sekme/dönüş evreleri de delta ile ilerlediği için onlar da yavaşlar.
	# Mavi oklar yavaşlamaz.
	# Görsel için ok her kare baloncukta mı ve hız çarpanı ne, öğrenir (iz ve soğuk ton, spec §7.3).
	var balon_r: float = ZamanBaloncugu.balon_yaricapi(arena.kalkan_yaricapi) if _ulti_suruyor() else -1.0
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		var carpan := 1.0
		if balon_r > 0.0 and not ok.mavi:
			carpan = ZamanBaloncugu.yavaslatma(ok.mesafe(arena), balon_r)
		ok.yavas_oran = carpan
		ok.baloncukta = carpan < 1.0
		ok.ilerle(od * carpan)
		var mesafe: float = ok.mesafe(arena)
		match Carpisma.ok_kontrol(ok, mesafe, kalkan.yon, arena, cifte.acik):
			Carpisma.Sonuc.BLOK:
				_blok_efekti(ok)
				var kil_payi_puani: int = _kil_payi_dene(ok, mesafe)
				if ok.bumerang_ruzgarli_mi():
					ok.sek()
					ok.guncelle(arena)
				else:
					ok.queue_free()
				_blok_say(ok.pingpong_ses, ok.yon, kil_payi_puani)
				if ok.isirik:
					_esini_isaretle(ok)
			Carpisma.Sonuc.KARSI_BLOK:
				_blok_efekti(ok)
				var kil_payi_puani: int = _kil_payi_dene(ok, mesafe)
				if ok.bumerang_ruzgarli_mi():
					ok.sek()
					ok.guncelle(arena)
				else:
					ok.queue_free()
				cifte.karsi_blok()
				_karsi_kalkani_guncelle()
				_blok_say(ok.pingpong_ses, ok.yon, kil_payi_puani)
			Carpisma.Sonuc.VURUS:
				if ok.mavi:
					_mavi_ok_topla(ok)
				elif _level_modunda():
					ok.queue_free()
					_level_bitir(false)
					return false
				else:
					if cifte.hakki_kullan():
						# Kalkan kırıldı, yükler gider (§6.3). 4 yük dolu olsa da patlamaz: Kurtarıcı
						# yalnız düğmeyle (2026-12-19).
						yetenekler.halka_kirildi()
						if ok.bumerang_ruzgarli_mi():
							ok.sek()
							ok.guncelle(arena)
						else:
							ok.queue_free()
						arena_cizim.halka_kirildi()
						Ses.an_cal("ayna_kir")
						var eski_katman: int = seri.katman()
						hud.seri_sifirla(seri.sifirla() and bolum_adi == "")  # Ok kaçtı: seri bozulur (§47); Ustalıkta sayı görünmediği için animasyon yok.
						if eski_katman >= 1:
							if bolum_adi == "":
								Ses.seri_kirildi()
							if izgara != null:
								izgara.cokus_baslat()
						if _gorev_sayilir():
							_gorev_bitti(Kayit.sayac_ekle("tam_kalkan", 1, false))
					elif bolum_adi != "":
						ok.queue_free()
						_bolum_bitir(false)
						return false
					else:
						ok.queue_free()
						oyunu_bitir()
						return false
			_:
				if not ok.bumerang_carpisma_kapali_mi() and mesafe <= arena.kalkan_yaricapi:
					ok.son_an = true  # İçeri girdi ama kalkan bakmıyordu: dönerse kıl payı adayı.
				ok.guncelle(arena)
	return true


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
				if ok.bumerang_ruzgarli_mi():
					ok.sek()
					ok.guncelle(arena)
				else:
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


# Kıl payı (PLAN.md §47, §58): ana oyunda ve Ustalıklarda, level ve öğretici dışında. Tetiklenirse kısa
# donma, çekirdek çevresinde parlama ve sol üste "Kıl payı!" düşer; ok seriye KIL_PAYI_PUANI sayar.
# Döndürülen değer bloğun seri puanıdır.
func _kil_payi_dene(ok: Ok, mesafe: float) -> int:
	if _level_modunda() or ogretici.aktif():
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
# kopya: ulti kopya kalkanının sildiği ok (yalnız ana oyunda): skor, seri, skor/seri görevleri sayar;
# blok_toplam, dort_yon ve yetenek sayaçları (kalkan, ulti) saymaz (spec §6.4).
func _blok_say(ses_anahtari: String = "", yon: int = Yon.YOK, seri_puani: int = 1, kopya := false) -> void:
	if ses_anahtari != "":
		Ses.an_cal(ses_anahtari)
	else:
		Ses.blok()  # Her blok melodinin sıradaki notası (PLAN.md §18).
	if _level_modunda():
		skor += 1
		hud.level_ilerleme(skor)
		if level_akisi != null and not level_akisi.tamamlandi and skor >= level_akisi.hedef():
			_level_zafer()
		return
	if bolum_adi != "":  # Bölümde skor, seri sayısı, görev ve blokla hak kazanma yok (PLAN.md §14.4, §58).
		_ustalik_blok_say(seri_puani)
		return
	skor += 1
	hud.skor_goster(skor)
	var eski_katman: int = seri.katman()
	var yeni_basamak: int = seri.blok(_zorluk_kademesi(), seri_puani)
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
		if not kopya:
			_gorev_bitti(Kayit.sayac_ekle("blok_toplam", 1, false))
			# Görev "dört yönden blokla": okun geldiği yön koşu içi kümede bir kez sayılır.
			if yon != Yon.YOK:
				if not _kosu_yonleri.has(yon):
					_kosu_yonleri.append(yon)
				_gorev_bitti(Kayit.sayac_en_az("dort_yon", _kosu_yonleri.size(), false))
	if kopya:
		return
	# Ana oyunda tam kalkan blokla kendiliğinden gelmez: Yetenekler hak / yük sayar (spec §6.3).
	# Kılpayı seride SeriSayaci.KIL_PAYI_PUANI, kalkan sayacında Yetenekler.KIL_PAYI_PUANI sayar.
	var yetenek_puani: int = Yetenekler.KIL_PAYI_PUANI if seri_puani >= SeriSayaci.KIL_PAYI_PUANI else 1
	_yetenek_olaylarini_isle(yetenekler.blok_kaydet(yetenek_puani, _zorluk_kademesi(), cifte.halka_var))


# Yetenekler.blok_kaydet olaylarının görüntü ve sesi. Bitler birlikte gelebilir (4. yük: YUK | HAZIR).
# Düğmeler her karede _yetenek_hudunu_guncelle ile güncellenir (OLAY_ULTI_HAZIR: ulti düğmesi HAZIR olur).
# Yük çeyreği arenada hemen parlar (uçuş yok, 2026-12-19); 4.'sünün güçlenme görüntüsü yuk_eklendi(4)'ten çıkar.
func _yetenek_olaylarini_isle(olay: int) -> void:
	# Yetenek öğreticileri ilk kullanılabilir anda tetiklenir (spec §6.6); görülmüşse iste bir şey yapmaz.
	if (olay & Yetenekler.OLAY_HAK) != 0:
		_yetenek_ogreticisi_iste("KALKAN_DUGME")
	if (olay & Yetenekler.OLAY_YUK) != 0:
		_yetenek_ogreticisi_iste("YUK")
	if (olay & Yetenekler.OLAY_ULTI_HAZIR) != 0:
		_yetenek_ogreticisi_iste("ULTI")
	if (olay & Yetenekler.OLAY_HAK) != 0:
		Ses.yetenek_cal("kalkan_hak")
	if (olay & Yetenekler.OLAY_YUK) != 0:
		arena_cizim.yuk_eklendi(yetenekler.yuk)
		# yuk_N sesi çeyrek parlayınca (_yuk_oturdu) çalar; halka henüz çizilmiyorsa (iz sürüyor) burada.
		# 4. yükün sesi Kurtarıcı hazırı da karşılar (OLAY_HAZIR sessiz).
		if not arena_cizim.halka_var:
			Ses.yetenek_cal("yuk_%d" % yetenekler.yuk)
	if (olay & Yetenekler.OLAY_HAZIR) != 0:
		cifte.guclu = true
	if (olay & Yetenekler.OLAY_ULTI_HAZIR) != 0:
		Ses.yetenek_cal("ulti_hazir")


# Yük parçası halkaya oturdu: o çeyrekte kısa kıvılcım, kalkan parlaması ve yuk_N sesi
# (yuk_sayisi o an oturan parçanınki: yeni parça gelmeden önce eskisi oturur).
func _yuk_oturdu(yon: int) -> void:
	Ses.yetenek_cal("yuk_%d" % arena_cizim.yuk_sayisi)
	var dis: Vector2 = Yon.vektor(yon)
	efektler.kivilcim(arena.merkez + dis * arena.halka_yaricapi, dis.angle(), int(Tema.efekt("kivilcim")),
		arena.kisa_kenar, "vurgu")
	kalkan.kil_parla()


# Kalkan düğmesi (dokunuş ya da Q tuşu): düğmedeki hak tam kalkanı takar.
# Yalnız ana oyunda, oyun sırasında ve kalkan kademesi açıkken çalışır. Öğretici sürerken yalnız
# KALKAN_DUGME'nin ISARET adımında kabul edilir ve öğreticiyi bitirir (spec §8 #8).
# Halka zaten takılıysa (ör. Kıskaç'ın bedava halkası) düğme pasiftir: kalkan_tak yük ve
# sayacı sıfırlayacağı için ona hiç gidilmez. Takıldıysa true.
func _kalkan_dugmesi() -> bool:
	if durum != Durum.OYUN or not ogretici.dugme_girdisi_acik("kalkan"):
		return false
	if _level_modunda() or not _kalkan_acik():
		return false
	if cifte.halka_var:
		return _kurtarici_patlat()  # 4 yük doluysa elle patlama; değilse düğme pasif.
	if not yetenekler.kalkan_tak():
		return false
	cifte.halka_var = true
	cifte.guclu = false
	cifte.guclenme_sayac = 0
	# Mantık hemen; halka çizimi düğmeden çekirdeğe giden ışık izi bitince belirir (spec §7.1).
	_halka_iz_kalan = Yetenekler.KALKAN_IZ_SURE
	hud.kalkan_izi_ayarla(0.0)
	Ses.yetenek_cal("kalkan_tak")
	_isaret_bitir()  # Öğretici görevden önce kapanır: ilk takış da görevi sayar.
	_yetenek_kullanildi("KALKAN_DUGME")
	# "Kalkan kullan" görevi (spec §6.7): yalnız düğmeyle takış sayılır, Kıskaç'ın halkası sayılmaz.
	if _gorev_sayilir():
		_gorev_bitti(Kayit.sayac_ekle("halka_kazan", 1, false))
	return true


# Kalkan düğmesi açık mı: ana oyunda kademe 2+, Ustalıkta blokla kalkan veren seviyeler (5. seviye+).
func _kalkan_acik() -> bool:
	if bolum_adi != "":
		return bolum_akisi != null and CifteKalkan.ustalik_gereken(bolum_akisi.seviye) > 0
	return Yetenekler.acik_mi("kalkan", _zorluk_kademesi())


# Kurtarıcı elle (2026-12-19): 4 yük doluyken düğmeye basınca halka 4 parçaya ayrılıp patlar, parçalar
# çeyreklerindeki okları temizler. Oyuncunun kararı olduğu için seri sıfırlanmaz, görev saymaz. Patladıysa true.
func _kurtarici_patlat() -> bool:
	if not yetenekler.patlat():
		return false
	cifte.hakki_kullan()
	_kalkan_izini_kes()
	arena_cizim.halka_patlat()
	kurtarici.baslat(arena.halka_yaricapi, get_viewport_rect().size)
	_titrestir(TITRESIM_KIL_PAYI_MS)
	Ses.an_cal("ayna_kir")
	return true


# Zaman Baloncuğu ulti düğmesi (dokunuş ya da E tuşu): dolu ulti çubuğu baloncuğu açar (spec §6.4).
# Kalkan düğmesiyle aynı kapılar: yalnız ana oyunda, oyun sırasında, öğretici yokken (ya da ULTI
# öğreticisinin ISARET adımında) ve ulti kademesi açıkken. Nefes payında da başlamaz. Başladıysa true.
func _ulti_dugmesi() -> bool:
	if durum != Durum.OYUN or not ogretici.dugme_girdisi_acik("ulti"):
		return false
	if bolum_adi != "" or _level_modunda() or _nefes_kalan > 0.0:
		return false
	if not Yetenekler.acik_mi("ulti", _zorluk_kademesi()):
		return false
	if not yetenekler.ulti_baslat():
		return false
	baloncuk.sifirla()
	baloncuk_cizim.ac()
	Ses.yetenek_cal("ulti_ac")
	Ses.ulti_filtre(true)  # Ulti boyunca müzik boğuk (spec §6.8); bitiş, iptal ve durum değişimi kapatır.
	if ogretici.asama == Ogretici.Asama.ISARET:
		_isaret_bitir()
		hud.ulti_ipucu_goster(tr("ULTI_IPUCU"))  # İlk kopyaya ya da ulti bitene kadar (§6.6).
	_yetenek_kullanildi("ULTI")
	return true


# ISARET'te istenen düğmeye basıldı ve yetenek çalıştı: öğretici biter, oyun normal hızda sürer.
func _isaret_bitir() -> void:
	if ogretici.asama != Ogretici.Asama.ISARET:
		return
	ogretici.isaret_tamam()
	_ogretici_durumu_uygula()
	_ogretici_bitisini_isle()


func _ulti_suruyor() -> bool:
	return yetenekler.ulti_aktif and bolum_adi == "" and not _level_modunda()


# Ulti ve nefes saatleri gerçek zamanla akar (5 sn / 1 sn); duraklatmada ve kıl payı donmasında
# _process buraya gelmediği için donar. Kopyalar okların zamanıyla (od) ilerler. Öğretici açıkken
# (hiz_carpani 0) iki saat de durur: nefes bitip öğretilen saldırıyı iptal edemez (spec §8 #7).
func _ulti_ilerle(gercek_delta: float, od: float) -> void:
	var delta := gercek_delta * ogretici.hiz_carpani()
	if _nefes_kalan > 0.0:
		_nefes_kalan -= delta
		if _nefes_kalan <= 0.0:
			_nefes_bitti()
	if not _ulti_suruyor():
		return
	baloncuk.ilerle(od)
	_kopyalari_isle()
	baloncuk_cizim.guncelle(yetenekler.ulti_kalan, baloncuk.kopyalar, kalkan.yon)
	if yetenekler.ilerle(delta):
		_ulti_bitir()


# Her kopya o anki yarıçapına kadar kendi çeyreğindeki normal ve bumerang okları siler; mavi kalır.
func _kopyalari_isle() -> void:
	for kopya: Dictionary in baloncuk.kopyalar:
		var kopya_r: float = ZamanBaloncugu.kopya_yaricapi(kopya["t"], arena.kalkan_yaricapi)
		for ok: Ok in oklar.get_children():
			if ok.is_queued_for_deletion() or ok.mavi:
				continue
			if ZamanBaloncugu.temizler_mi(ok.konum(arena), arena.merkez, int(kopya["yon"]), kopya_r):
				_kopya_sildi(ok)


# Kopya kalkanın sildiği ok (spec §6.4): efekt ve ses; skor, seri ve skor/seri görevleri sayılır, yetenek
# sayaçları ve blok_toplam sayılmaz. Bumerang sekmeden tamamen silinir; ısırık okunun eşi işaretlenir.
func _kopya_sildi(ok: Ok) -> void:
	efektler.blok(ok.konum(arena), ok.aci(), int(Tema.efekt("kivilcim")), arena.kisa_kenar,
		ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin)
	ok.queue_free()
	if ok.isirik:
		_esini_isaretle(ok)
	_blok_say(ok.pingpong_ses, ok.yon, 1, true)


# Ulti süresi doldu: baloncuk patlar ve ekrandaki bütün normal ve bumerang okları sayılmadan, efektle
# siler (mavi oklar kalır). Yolda bekleyen uyarılar da iptal olur. Ardından ULTI_NEFES boyunca hiç ok
# doğmaz (nefes payı, spec §6.4); yarım kalan saldırı nefes bitince iptal edilir.
func _ulti_bitir() -> void:
	baloncuk.sifirla()
	baloncuk_cizim.kapat_patlama()
	Ses.yetenek_cal("ulti_bitis")
	Ses.ulti_filtre(false)
	hud.ulti_ipucu_gizle()
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion() or ok.mavi:
			continue
		efektler.blok(ok.konum(arena), ok.aci(), int(Tema.efekt("kivilcim")), arena.kisa_kenar,
			ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin)
		ok.queue_free()
	uretici.bekleyenleri_temizle()
	_nefes_kalan = ZamanBaloncugu.ULTI_NEFES
	arena_cizim.nefes_baslat(ZamanBaloncugu.ULTI_NEFES)
	_uretim_durumunu_guncelle()


# Nefes bitti: yarım kalan saldırı iptal, oyun serbest oklarla sürer (yeni kart en erken bir serbest
# aralık sonra gelir).
func _nefes_bitti() -> void:
	_nefes_kalan = -1.0
	arena_cizim.nefes_baslat(0.0)
	if uretici.akis is SaldiriAkisi:
		uretici.akis.saldiri_iptal(_zorluk_saniyesi())
	_uretim_durumunu_guncelle()


# Ölüm, devam ya da ekran değişimi: ulti iptal (dolum korunur), kopyalar ve nefes görseli kapanır,
# nefes yok. Ulti yokken çağrılması zararsızdır.
func _ulti_iptal() -> void:
	yetenekler.olum()
	baloncuk.sifirla()
	Ses.ulti_filtre(false)  # Sessiz kapanır (ölüm, devam, ekran değişimi).
	_nefes_kalan = -1.0
	if hud != null:
		hud.ulti_ipucu_gizle()
	if arena_cizim != null:
		arena_cizim.nefes_baslat(0.0)
	if baloncuk_cizim != null:
		baloncuk_cizim.iptal()
	if oklar != null:
		for ok: Ok in oklar.get_children():  # Kalan oklar soğuk tonu ve uzun izi taşımasın.
			ok.baloncukta = false
			ok.yavas_oran = 1.0
	_uretim_durumunu_guncelle()


# Ok üretiminin durması tek yerden hesaplanır (ana oyunun SaldiriAkisi'nda): ulti nefesi ya da sahnenin
# boşalmasını bekleyen bir yetenek öğreticisi. Ulti sırasında üretim sürer (spec §6.4): ulti içinde
# bekleyen öğretici üretimi ancak ulti bitince durdurur (nefes zaten durdurur). Öğretici açıkken oyun
# zaten durgundur (hiz_carpani 0), ayrıca durdurmaya gerek yok.
func _uretim_durumunu_guncelle() -> void:
	if uretici == null or not (uretici.akis is SaldiriAkisi):
		return
	var ogretici_bekliyor: bool = _bekleyen_yetenek_ogretici != "" and not _ulti_suruyor()
	uretici.akis.uretim_durdu = _nefes_kalan > 0.0 or ogretici_bekliyor


# Yetenek ilk kez kullanılabilir oldu (spec §6.6): görülmemişse öğretici bekler, yeni ok doğmaz; sahne
# boşalınca _bekleyen_yetenek_ogreticisini_baslat açar. Yalnız ana oyunda. Bekleyen varken gelen sıraya
# girer (aynı blokta YUK ve ULTI gibi), sonra art arda oynar.
func _yetenek_ogreticisi_iste(ad: String) -> void:
	if bolum_adi != "" or _level_modunda() or Kayit.ogretici_gorulmus(ad):
		return
	if ad == _bekleyen_yetenek_ogretici or ad == ogretici.ad or _yetenek_ogretici_sirasi.has(ad):
		return
	if _bekleyen_yetenek_ogretici != "":
		_yetenek_ogretici_sirasi.append(ad)
		return
	_bekleyen_yetenek_ogretici = ad
	_uretim_durumunu_guncelle()


# Oyuncu yeteneği öğretici açılmadan kendisi kullandı (Q / E ya da düğme): öğrenmiş sayılır. Bekleyen ya da
# sıradaki öğreticisi görülmüş kaydedilir ve düşer; üretim bekleme yüzünden durmuşsa yeniden açılır. Yoksa
# sonraki her hakta yine bekler, üretimi yine durdururdu. YUK'un eylemi yok: bekleyeni sahne boşalınca hep açılır.
func _yetenek_kullanildi(ad: String) -> void:
	if bolum_adi != "" or _level_modunda() or Kayit.ogretici_gorulmus(ad):
		return
	if ad != _bekleyen_yetenek_ogretici and not _yetenek_ogretici_sirasi.has(ad):
		return
	_yetenek_ogretici_sirasi.erase(ad)
	if ad == _bekleyen_yetenek_ogretici:
		_bekleyen_yetenek_ogretici = ""
	Kayit.ogretici_gordu(ad)
	Kayit.kaydet()
	_uretim_durumunu_guncelle()


# Her kare: bekleyen yetenek öğreticisi sahne boşalınca açılır (yolda ok yok, ulti ve nefes yok, başka
# öğretici yok). O ana kadar yetenek oyuncunun dışında kullanılamaz olduysa (Kıskaç'ın bedava halkası)
# öğretici bırakılır; görülmemiş kaldığı için sonraki tetikte yine gelir. Oyuncu kendisi kullandıysa
# _yetenek_kullanildi onu zaten görülmüş saymıştır.
func _bekleyen_yetenek_ogreticisini_baslat() -> void:
	if _bekleyen_yetenek_ogretici == "" and not _yetenek_ogretici_sirasi.is_empty():
		_bekleyen_yetenek_ogretici = _yetenek_ogretici_sirasi.pop_front()
		_uretim_durumunu_guncelle()
	if _bekleyen_yetenek_ogretici == "" or ogretici.aktif():
		return
	if yetenekler.ulti_aktif or _nefes_kalan > 0.0:
		return  # Spec §8 #7: ulti (ve ardındaki nefes) bitene kadar ertelenir.
	if uretici.akis.kalan_varis() > 0.0 or _yoldaki_ok_sayisi() > 0:
		return
	var ad := _bekleyen_yetenek_ogretici
	_bekleyen_yetenek_ogretici = ""
	_uretim_durumunu_guncelle()
	if not _yetenek_kullanilabilir(ad) or not ogretici.basla(ad):
		return
	_ogretici_kuyrugu.clear()
	_ogretici_saldiri = ""
	_ogretici_durumu_uygula()
	Ses.an_cal("kart")


# Öğreticinin göstereceği yetenek şu an gerçekten kullanılabilir mi (ISARET'te basış işe yaramalı).
func _yetenek_kullanilabilir(ad: String) -> bool:
	match ad:
		"KALKAN_DUGME":
			return yetenekler.kalkan_hakki and not cifte.halka_var
		"ULTI":
			return yetenekler.ulti_orani() >= 1.0 and not yetenekler.ulti_aktif
	return true


func _yoldaki_ok_sayisi() -> int:
	var n := 0
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			n += 1
	return n


# Ana oyunda her kare: düğme durumları ve kademe göstergesi. Kademe 2 ve 4'e ilk geçişte düğme kilit
# açılışını oynar; gösterge her yeni kademede (2, 3, 4) o yeteneğin kilidini kırar (spec §7.1, §7.4).
func _yetenek_hudunu_guncelle() -> void:
	if _level_modunda():
		return
	if bolum_adi != "":
		if bolum_akisi == null:
			return
		var acik: bool = _kalkan_acik()
		hud.yetenekleri_guncelle(yetenekler, acik, CifteKalkan.ustalik_guclenme_acik(bolum_akisi.seviye),
			false, cifte.halka_var)
		if acik and _son_yetenek_kademe < Yetenekler.KALKAN_KADEME:
			hud.kalkan_dugmesi.kilit_ac()
			_son_yetenek_kademe = Yetenekler.KALKAN_KADEME
		return
	var kademe: int = _zorluk_kademesi()
	hud.yetenekleri_guncelle(yetenekler, Yetenekler.acik_mi("kalkan", kademe), Yetenekler.acik_mi("yuk", kademe),
		Yetenekler.acik_mi("ulti", kademe), cifte.halka_var)
	hud.kademe_gostergesi.ayarla(_zorluk_skoru())
	if kademe <= _son_yetenek_kademe:
		return
	if kademe >= Yetenekler.KALKAN_KADEME and _son_yetenek_kademe < Yetenekler.KALKAN_KADEME:
		hud.kalkan_dugmesi.kilit_ac()
	if kademe >= Yetenekler.ULTI_KADEME and _son_yetenek_kademe < Yetenekler.ULTI_KADEME:
		hud.ulti_dugmesi.kilit_ac()
	if kademe <= Yetenekler.ULTI_KADEME:
		hud.kademe_gostergesi.kilit_kir()
	_son_yetenek_kademe = kademe


# Işık izi oyun zamanıyla ilerler (duraklatmada donar). Bitince halka çizilir; bu arada halka kırıldıysa
# (cifte.halka_var false) _halkayi_goster bir şey çizmez.
func _kalkan_izi_ilerle(delta: float) -> void:
	if _halka_iz_kalan < 0.0:
		return
	_halka_iz_kalan -= delta
	if _halka_iz_kalan > 0.0 and cifte.halka_var:
		hud.kalkan_izi_ayarla(1.0 - _halka_iz_kalan / Yetenekler.KALKAN_IZ_SURE)
		return
	_halka_iz_kalan = -1.0
	hud.kalkan_izi_bitir()
	_halkayi_goster()


func _kalkan_izini_kes() -> void:
	_halka_iz_kalan = -1.0
	if hud != null:
		hud.kalkan_izi_bitir()


# Dokunuşun başladığı yerdeki görünür yetenek düğmesi (yoksa null).
func _yetenek_dugmesi_bul(konum: Vector2) -> YetenekDugmesi:
	if not hud.visible or durum != Durum.OYUN:
		return null
	for dugme: YetenekDugmesi in [hud.kalkan_dugmesi, hud.ulti_dugmesi]:
		if dugme != null and dugme.icinde_mi(konum):
			return dugme
	return null


func _yetenek_dugmesine_basildi(dugme: YetenekDugmesi) -> void:
	var oldu: bool = _kalkan_dugmesi() if dugme.tur == "kalkan" else _ulti_dugmesi()
	if oldu:
		dugme.basildi_animasyonu()


# Kurtarıcı patlamasında 4 çeyrek parçanın geçtiği normal ve bumerang okları temizlenir; mavi oklar kalır.
func _kurtarici_oklari_temizle(yaricap: float) -> void:
	for ok: Ok in oklar.get_children():
		if ok.is_queued_for_deletion():
			continue
		if Kurtarici.temizlenir_mi(ok.konum(arena), arena.merkez, yaricap, ok.mavi):
			efektler.blok(ok.konum(arena), ok.aci(), int(Tema.efekt("kivilcim")), arena.kisa_kenar,
				ok.renk_anahtari(), ok.skin, Kayit.kalkan_skin)
			ok.queue_free()


# Ustalıklarda iç seri baştan sayar ve arka halkalar + blok dalgası çalışır; skor, HUD seri sayısı ve müzik katmanı yok.
# 5. seviyeden itibaren blokla tam kalkan kazanılır (CifteKalkan.ustalik_gereken).
func _ustalik_blok_say(seri_puani: int) -> void:
	var eski_katman: int = seri.katman()
	var yeni_basamak: int = seri.blok(SeriSayaci.BASLANGIC_KADEMESI, seri_puani)
	var yeni_katman: int = seri.katman()
	var katman_yukseldi: bool = yeni_katman > eski_katman
	var dalga_gucu: float = 2.0 if seri_puani >= SeriSayaci.KIL_PAYI_PUANI else 1.0
	if katman_yukseldi:
		dalga_gucu = 2.5
	elif yeni_basamak > 0:
		dalga_gucu = maxf(dalga_gucu, 1.6)
	if izgara != null:
		izgara.dalga_baslat(dalga_gucu)
		if yeni_katman != eski_katman:
			izgara.katman = yeni_katman
	# Geç seviyelerde blokla kalkan düğmesine hak; boss'ta takılı kalkana yük (2026-12-19).
	var s_: int = bolum_akisi.seviye
	var yuk_esik: int = Yetenekler.USTALIK_YUK_ESIK if CifteKalkan.ustalik_guclenme_acik(s_) else 0
	var puan: int = Yetenekler.KIL_PAYI_PUANI if seri_puani >= SeriSayaci.KIL_PAYI_PUANI else 1
	_yetenek_olaylarini_isle(yetenekler.blok_kaydet_esik(puan, CifteKalkan.ustalik_gereken(s_), yuk_esik, cifte.halka_var))


# Seri katmanı değiştiğinde (tatmin paketi): arka halkalar ve müzik katmanı güncellenir.
func _seri_katmani_degisti(yeni: int) -> void:
	Ses.seri_katmani(yeni)
	if izgara != null:
		izgara.katman = yeni


# --- Görevler ve başarımlar (PLAN.md §41) ---

# Görev sayaçları yalnızca gerçek oyunda artar: Bölümler'in "Test: tümü açık" modunda ve öğretici
# gösterilirken sayılmaz. Ana oyun, test bayrağı açıkken de normal sayılır (ana oyun başka bir mod).
func _gorev_sayilir() -> bool:
	if _level_modunda():
		return false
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
	if kiskac_aktif() and Kayit.kiskac_hatirlatma < 1:  # Kıskaç'ta ölen bir sonraki Kıskaç'ta yine hatırlatılır (§56).
		Kayit.kiskac_hatirlatma = 1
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


# Çift dokunuş / Boşluk: Kıskaç'ta ayna kalkanı açılır. Yalnızca oyun sırasında ve öğretici girdiyi açtıysa.
func cifte_kalkan_ac() -> void:
	if durum != Durum.OYUN or not ogretici.girdi_acik():
		return
	if ogretici.asama == Ogretici.Asama.DENEME:  # KISKAC DENEME: çift dokunuş deneme aynasını açar.
		if hayalet.deneme_ayna_ac():
			kalkan.karsi_goster(hayalet.deneme_ayna_orani())
			hayalet.cift_ipucu_durdur()
			Ses.an_cal("ayna_ac")
		return
	if ogretici.zorunlu_adim():
		return
	if kiskac_aktif():
		if not cifte.ac():
			return
		_karsi_kalkani_guncelle()
		Ses.an_cal("ayna_ac")
		return


# Kıskaç saldırısı sürüyor mu: ana oyunda akışın aktif saldırısı, bölümde bölümün kendisi (§43).
func kiskac_aktif() -> bool:
	if _level_modunda():
		return level_akisi != null and level_akisi.aktif_ad() == "KISKAC"
	if bolum_adi != "":
		return bolum_adi == "KISKAC"
	if uretici == null or uretici.akis == null:
		return false
	return String(uretici.akis.aktif_ad) == "KISKAC"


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
	Ok.siradaki_isaretle(yoldakiler, kademe)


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
			# Düğme kararı basışta verilir: bırakırken düğme gizlenmiş/yer değiştirmiş olsa da aynı kalır.
			var basilan := _yetenek_dugmesi_bul(olay.position)
			if basilan != null:
				_dokunus_dugmesi[olay.index] = basilan
			else:
				_dokunus_dugmesi.erase(olay.index)
			kaydirma.basla(olay.index, olay.position, Time.get_ticks_msec() / 1000.0)
			if isaretler != null:
				isaretler.iz_ekle(olay.position)
		else:
			# Girdi kuralı (spec §6.5): düğmede başlayan dokunuş eşiği geçtiyse kaydırmadır (kalkan zaten
			# döndü); geçmediyse düğmeye basılır. Düğme dokunuşu çift dokunuş sayacına girmez (ayna açılmaz).
			var dugme: YetenekDugmesi = _dokunus_dugmesi.get(olay.index)
			_dokunus_dugmesi.erase(olay.index)
			if kaydirma.bitir(olay.index, olay.position, Time.get_ticks_msec() / 1000.0, dugme == null):
				if isaretler != null:
					isaretler.dokunus_ekle(olay.position)
				cifte_kalkan_ac()  # Çift dokunuş ayna kalkanını açar.
			elif kaydirma.son_tek_dokunus:
				if dugme != null:
					_yetenek_dugmesine_basildi(dugme)
				else:
					_tek_dokunus(olay.position)
	elif olay is InputEventScreenDrag and durum != Durum.BOLUMLER:  # Bölümler kendi kaydırmasını yakalar.
		if isaretler != null:
			isaretler.iz_ekle(olay.position)
		var surukleme_yonu: int = kaydirma.hareket(olay.index, olay.position)
		_yon_girdisi(surukleme_yonu, kaydirma.son_yon_ilk)
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		if olay.keycode == KEY_ESCAPE:
			duraklat()
		elif ogretici.aktif() and (olay.keycode == KEY_ENTER or olay.keycode == KEY_KP_ENTER):
			_ogretici_gec()  # Masaüstünde Enter da "Geç" sayılır.
		elif olay.keycode == KEY_SPACE:
			cifte_kalkan_ac()
		elif olay.keycode == KEY_Q:  # Masaüstü/web: Q kalkan, E ulti (spec §6.5).
			if _kalkan_dugmesi():
				hud.kalkan_dugmesi.basildi_animasyonu()
		elif olay.keycode == KEY_E:
			if _ulti_dugmesi():
				hud.ulti_dugmesi.basildi_animasyonu()
		else:
			_yon_girdisi(TUS_YONLERI.get(olay.keycode, Yon.YOK))


# ilk: bu yön dokunuşun ilk yönü mü (dokunmada kaydirma.son_yon_ilk; klavyede her basış ilk sayılır).
func _yon_girdisi(yon: int, ilk := true) -> void:
	if yon == Yon.YOK or ayarlar_ekrani.visible or (skinler_ekrani != null and skinler_ekrani.visible) \
			or (gorevler_ekrani != null and gorevler_ekrani.visible):  # Ayarlar/Skinler/Görevler açıkken oyunu başlatmasın.
		return
	match durum:
		Durum.OYUN:
			if ogretici.girdi_acik():
				# Ulti: kalkanın baktığı yöne yeni bir kaydırma kopya kalkan gönderir; farklı yön çevirir.
				# Bir dokunuşun tekrar eden yön olayları kopya göndermez (spec §6.4).
				if ilk and yon == kalkan.yon and _ulti_suruyor():
					if baloncuk.kopya_gonder(yon):
						Ses.yetenek_cal("kopya")
						hud.ulti_ipucu_gizle()
				else:
					kalkan.cevir(yon)
				if ogretici.asama == Ogretici.Asama.CEVIR:
					# Sayım algılanan kaydırma yönüne bağlı: kalkan zaten o yöne bakıyor olsa da sayılır.
					if ogretici.deneme_yon(yon) == Ogretici.Deneme.DOGRU:
						_deneme_isaretlerini_guncelle()
		Durum.MENU:
			gecisi_baslat()
		Durum.BOLUMLER:  # Ok tuşları dizide gezer.
			if yon == Yon.SAG or yon == Yon.SOL:
				bolumler_ekrani.kaydir(1 if yon == Yon.SAG else -1)

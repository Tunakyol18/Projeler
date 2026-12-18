extends SceneTree

# Uçtan uca duman testi: gerçek oyun sahnesini başsız çalıştırır, kalkanı otomatik çevirerek
# bloklar; kalkan hakkı gelince kalkan düğmesine basar (tam kalkan takılmalı), sonra okları kaçırır
# (ilk kaçış halkayı yemeli, ikincisi oyunu bitirmeli).
#   godot --headless --path . --script res://testler/duman_oyun.gd

const ZAMAN_OLCEGI := 4.0
const ZAMAN_ASIMI := 180.0  # oyun saniyesi

var sahne: Node
var kayit: Node
var baslatildi := false
var otomatik := true
var asama := "blok"
var hatalar: Array[String] = []
var gecen := 0.0
var saldiri_sayisi := 0
var saldirilar: Array[String] = []
var dugmeyle_takilan := 0  # Kalkan düğmesiyle takılan tam kalkan sayısı (halka_kazan görevi bunu saymalı).
var halka_kazan_bas := 0   # Koşu başındaki halka_kazan (sahne _ready'de kayıt dosyasını yeniden okur).
var ulti_basladi := false  # Ulti aşaması: baloncuk açıldı mı.
var nefes_goruldu := false # Ulti aşaması: patlama sonrası nefes görüldü mü.
var ulti_sonu := ""        # Ulti aşaması nasıl bitti: "nefes" ya da "olum" (çıktıda görünür).
var _bitti := false


func _initialize() -> void:
	Engine.time_scale = ZAMAN_OLCEGI
	kayit = root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek rekor dosyasına dokunma.
		kayit.dosya_yolu = "user://duman_ayarlar.cfg"
		# Önceki koşunun dosyası kalmasın: ulti adımı kademe_en'i 4 yapar, sonraki koşunun kademe denetimini bozardı.
		if FileAccess.file_exists(kayit.dosya_yolu):
			DirAccess.remove_absolute(kayit.dosya_yolu)
		kayit.rekor = 0
		# Görev sayaçları önceki koşulardan kalmasın (PLAN.md §41, §44).
		kayit.gorev_sayaclari = {}
		kayit.toplanan_gorevler.clear()
		kayit.cubuk_dolum = 0
		kayit.cubuk_sayisi = 0
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)


func _process(delta: float) -> bool:
	if _bitti:
		return false
	gecen += delta
	if sahne == null or not sahne.is_node_ready():
		return false
	if sahne.durum == Durum.MENU and asama == "blok":
		if not baslatildi:
			baslatildi = true
			if kayit != null:
				kayit.ogretilen.assign([])  # Uçtan uca: temel ve saldırı öğreticileri de geçilsin.
				halka_kazan_bas = kayit.sayac("halka_kazan")
			sahne.uretici.saldiri_basladi.connect(_saldiri_basladi)
			sahne.gecisi_baslat()
		return false
	# Öğretici kartları ve gösterimi "Geç" ile ilerler; bot takılıp kalmasın.
	if sahne.durum == Durum.OYUN and sahne.hud != null and sahne.hud.get("gec_butonu") != null:
		var gec: Button = sahne.hud.gec_butonu
		if gec.visible and not gec.disabled:
			gec.pressed.emit()
		# Zorunlu adımlar (§56) Geç'le geçilmez: bot doğru hareketi yapar.
		match sahne.ogretici.asama:
			Ogretici.Asama.CEVIR:
				sahne._yon_girdisi(sahne.ogretici.istenen_yon())
			Ogretici.Asama.PRATIK:
				if sahne.hayalet.oklar.get_child_count() > 0:
					sahne._yon_girdisi(sahne.hayalet.oklar.get_child(0).yon)
			Ogretici.Asama.DENEME:
				if sahne.ogretici.ad == "KISKAC":
					sahne.cifte_kalkan_ac()
				var yoldakiler: Array = []
				for o in sahne.hayalet.oklar.get_children():
					if not o.is_queued_for_deletion():
						yoldakiler.append(o)
				var hedef := Demo.kalkan_yonu(yoldakiler)
				if hedef != Yon.YOK:
					sahne._yon_girdisi(hedef)
	if otomatik:
		var en_yakin = null
		for ok in sahne.oklar.get_children():
			# Kıskaç ısırığı karşılıklı iki oktur; tek kalkan yetmez, oyun aynayı şart koşar (PLAN.md).
			if ok.isirik and sahne.cifte.hak_var and not sahne.cifte.acik:
				sahne.cifte_kalkan_ac()
			if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
				en_yakin = ok
		if en_yakin != null and en_yakin.oran < 0.6:
			sahne.kalkan.cevir(en_yakin.yon)
		# Kalkan hakkı düğmeye gelince bot kalkanı takar (Yetenekler, spec 2026-12-18 §6.3).
		if sahne.yetenekler.kalkan_hakki and not sahne.cifte.halka_var:
			var onceki_halka: int = kayit.sayac("halka_kazan")
			if sahne._kalkan_dugmesi():
				dugmeyle_takilan += 1
				_dogrula(kayit.sayac("halka_kazan") == onceki_halka + 1,
					"düğmeyle takılan kalkan görevi saymalı: %d → %d" % [onceki_halka, kayit.sayac("halka_kazan")])
	match asama:
		"blok":
			# Ayna hakkı artık blokla kazanılmaz (§43); halka kademe 2'den sonra düğmeyle takılır.
			# Kıskaç sürerken kaçırma: ısırık iki ok, halka yalnız birini yutar (rastgele kalma, 2026-12-14).
			# Düğmeyle takılan halkanın çizimi 0.2 sn ışık izi bitince belirir (spec §7.1).
			if sahne.skor >= CifteKalkan.HALKA_BLOK_YAVAS and sahne.cifte.halka_var and not sahne.kiskac_aktif() \
					and not sahne.hud.kalkan_izi_aktif():
				_dogrula(sahne.arena_cizim.halka_var, "halka dolunca çizimde görünmeli")
				otomatik = false
				asama = "ilk_kacis"
		"ilk_kacis":
			# Kaçış sürerken Kıskaç başladıysa bot yeniden oynar, Kıskaç bitince tekrar dener.
			if sahne.kiskac_aktif() and sahne.cifte.halka_var:
				otomatik = true
				asama = "blok"
			elif not sahne.cifte.halka_var:
				_dogrula(sahne.durum == Durum.OYUN, "ilk kaçışta halka vuruşu yutmalı, oyun sürmeli")
				_dogrula(not sahne.arena_cizim.halka_var, "halka kırılınca çizimden gitmeli")
				asama = "ikinci_kacis"
		"ikinci_kacis":
			if sahne.durum == Durum.BITTI:
				var kayit_ara := root.get_node_or_null("Kayit")
				_dogrula(kayit_ara != null and kayit_ara.rekor >= CifteKalkan.HALKA_BLOK_YAVAS, "rekor kaydedilmeli")
				_dogrula(saldiri_sayisi >= 1, "en az bir saldırı görülmeli")
				_dogrula(kayit_ara.sayac("blok_toplam") >= CifteKalkan.HALKA_BLOK_YAVAS,
					"blok_toplam en az 50 olmalı, %d" % kayit_ara.sayac("blok_toplam"))
				_dogrula(kayit_ara.sayac("dort_yon") == 4, "dört yönden de bloklanmalı, %d" % kayit_ara.sayac("dort_yon"))
				_dogrula(kayit_ara.sayac("kosu") >= 1, "ilk ölüm bir oyun saymalı, %d" % kayit_ara.sayac("kosu"))
				_dogrula(kayit_ara.sayac("saldiri_cesit") >= 1, "farklı saldırı sayacı artmalı, %d" % kayit_ara.sayac("saldiri_cesit"))
				# Halka Kıskaç'ın verdiği hakla da gelmiş olabilir; görev yalnız düğmeyle takışları sayar.
				var halka_artis: int = kayit_ara.sayac("halka_kazan") - halka_kazan_bas
				_dogrula(halka_artis == dugmeyle_takilan,
					"halka_kazan artışı düğmeyle takış sayısına eşit olmalı: %d / %d" % [halka_artis, dugmeyle_takilan])
				_dogrula(kayit_ara.sayac("kademe_en") == sahne.arena_cizim.hiz_kademesi,
					"kademe_en son kademeye eşit olmalı: %d / %d" % [kayit_ara.sayac("kademe_en"), sahne.arena_cizim.hiz_kademesi])
				# Ulti duman adımı: kademe 4'ten yeni koşu, dolu ulti (Yetenekler Görev 7).
				sahne.oyunu_baslat(load("res://scriptler/ilerleme.gd").kademe_skoru(Yetenekler.ULTI_KADEME))
				sahne.yetenekler.ulti_dolum = Yetenekler.ULTI_ESIK
				otomatik = true
				asama = "ulti"
		"ulti":
			# Gerçek karelerde (time_scale 4, üretim açık): ulti → patlama → nefes (üretim durur) → serbest akış.
			if sahne.durum == Durum.BITTI:  # Bot ölürse ulti iptal olmuş olmalı; aşama yine de geçilir.
				_dogrula(not sahne.yetenekler.ulti_aktif and sahne._nefes_kalan < 0.0, "ölümde ulti ve nefes kapanmalı")
				_dogrula(not root.get_node("Ses").ulti_filtre_acik(), "ölümde müzik filtresi kapanmalı")
				ulti_sonu = "olum"
				_level_asamasina_gec()
			elif not ulti_basladi:
				ulti_basladi = sahne._ulti_dugmesi()  # Öğretici kartı açıksa "Geç"ten sonra başlar.
				if ulti_basladi:
					_dogrula(root.get_node("Ses").ulti_filtre_acik(), "ulti başlayınca müzik filtresi açılmalı")
			elif sahne._nefes_kalan > 0.0:
				nefes_goruldu = true
				_dogrula(not sahne.yetenekler.ulti_aktif and sahne.uretici.akis.uretim_durdu, "nefeste ulti bitmiş, üretim durmuş olmalı")
				_dogrula(not root.get_node("Ses").ulti_filtre_acik(), "ulti bitince müzik filtresi kapanmalı")
			elif nefes_goruldu:
				_dogrula(not sahne.uretici.akis.uretim_durdu, "nefes bitince üretim sürmeli")
				_dogrula(sahne.uretici.akis.asama == SaldiriAkisi.Asama.SERBEST, "nefesten sonra serbest aralık gelmeli")
				ulti_sonu = "nefes"
				_level_asamasina_gec()
		"level":
			if sahne.gecen_sure >= 3.0 or sahne.durum != Durum.OYUN:
				_dogrula(sahne.durum == Durum.OYUN and sahne.skor >= 1,
					"level 1 en az 1 ok bloklayarak sürmeli (durum=%d, skor=%d)" % [sahne.durum, sahne.skor])
				# Ustalık duman adımı (§58): arka halkalar ve kıl payı çalışır, skor ve HUD seri sayısı 0 kalır.
				sahne.bolumu_baslat("YAGMUR", 0)
				_dogrula(sahne.izgara.canli, "Ustalıkta izgara.canli açık olmalı")
				_dogrula(sahne.izgara.sure_kademe == 0, "Ustalıkta süre kademe etkisi kapalı olmalı")
				var sahte_ok = load("res://scriptler/ok.gd").new()
				sahte_ok.son_an = true
				var kp: int = sahne._kil_payi_dene(sahte_ok, sahne.arena.kalp_yaricapi + 1.0)
				sahte_ok.free()
				_dogrula(kp == SeriSayaci.KIL_PAYI_PUANI, "Ustalıkta kıl payı tetiklenmeli (%d)" % kp)
				_dogrula(sahne.hud.seri_gostergesi._kil_dusus >= 0.0, "Ustalıkta kıl payı yazısı görünmeli")
				for _i in range(10):
					sahne._blok_say("", Yon.YUKARI, 1)
				_dogrula(sahne.izgara.katman >= 1, "Ustalıkta 10 blokta arka halka katmanı artmalı (%d)" % sahne.izgara.katman)
				_dogrula(sahne.skor == 0, "Ustalıkta skor 0 kalmalı (%d)" % sahne.skor)
				_dogrula(sahne.hud.seri_gostergesi.deger == 0, "Ustalıkta seri sayısı ekranda gösterilmemeli")
				_dogrula(sahne.cifte.halka_sayac == 0, "Ustalıkta blokla tam kalkan sayacı artmamalı")
				asama = "bitti"
	if asama == "bitti" or gecen > ZAMAN_ASIMI:
		_dogrula(asama == "bitti", "zaman aşımı, kalan aşama: " + asama)
		print("DUMAN: skor=%d asama=%s saldiri=%d %s ulti=%s" % [sahne.skor, asama, saldiri_sayisi, saldirilar, ulti_sonu])
		for h in hatalar:
			print("  - " + h)
		print("DUMAN GECTI" if hatalar.is_empty() else "DUMAN KALDI")
		_bitti = true
		root.get_node("Ses").acik_ayarla(false)  # Çıkışta çalan ses akışı kalmasın (başsızda sızıntı uyarısı).
		create_timer(0.3).timeout.connect(quit.bind(0 if hatalar.is_empty() else 1))
	return false


# Oyunun kendi bağlantısından sonra çalışır: öğretici yoksa saldırı adı, varsa tanıtım kartı görünür (PLAN.md §26).
func _saldiri_basladi(ad: String) -> void:
	saldiri_sayisi += 1
	saldirilar.append(ad)
	if sahne.ogretici.aktif():
		_dogrula(sahne.hud.tanitim.visible, "%s öğreticisinde tanıtım kartı görünmeli" % ad)
		var beklenen := sahne.tr("SALDIRI_" + ad)
		if sahne.ogretici.ad == "TEMEL":
			beklenen = sahne.tr("TEMEL_%d_BASLIK" % maxi(sahne.ogretici.sayfa, 1))
		_dogrula(sahne.hud.tanitim_baslik.text == beklenen,
			"tanıtım başlığı '%s' olmalı, '%s' geldi" % [beklenen, sahne.hud.tanitim_baslik.text])
	else:
		var etiket = sahne.hud.saldiri_adi
		_dogrula(etiket != null and sahne.hud.saldiri_duyurusu.visible and etiket.visible, "%s saldırısında adı görünmeli" % ad)
		if etiket != null:
			_dogrula(etiket.text == sahne.tr("SALDIRI_" + ad), "ad metni SALDIRI_%s çevirisi olmalı, '%s' geldi" % [ad, etiket.text])


# Level 1 duman adımı: başlatıp birkaç saniye ilerlet (hata yok).
func _level_asamasina_gec() -> void:
	_dogrula(ulti_basladi, "ulti aşamasında baloncuk açılmalı")
	sahne.level_baslat(0)
	otomatik = true
	asama = "level"


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)

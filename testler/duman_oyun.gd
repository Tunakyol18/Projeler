extends SceneTree

# Uçtan uca duman testi: gerçek oyun sahnesini başsız çalıştırır, kalkanı otomatik çevirerek
# 40 blok yapar (çifte kalkan hakkı kazanılmalı), sonra okları kaçırır (ilk kaçış hakkı yemeli,
# ikincisi oyunu bitirmeli).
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
var _bitti := false


func _initialize() -> void:
	Engine.time_scale = ZAMAN_OLCEGI
	kayit = root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek rekor dosyasına dokunma.
		kayit.dosya_yolu = "user://duman_ayarlar.cfg"
		kayit.rekor = 0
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
			sahne.uretici.saldiri_basladi.connect(_saldiri_basladi)
			sahne.gecisi_baslat()
		return false
	# Öğretici kartları ve gösterimi "Geç" ile ilerler; bot takılıp kalmasın.
	if sahne.durum == Durum.OYUN and sahne.hud != null and sahne.hud.get("gec_butonu") != null:
		var gec: Button = sahne.hud.gec_butonu
		if gec.visible and not gec.disabled:
			gec.pressed.emit()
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
	match asama:
		"blok":
			# Kıskaç çıkarsa ayna hakkı harcanır ve 30 blokta geri gelir; hak yeniden hazır olunca doğrula.
			if sahne.skor >= CifteKalkan.HALKA_BLOK_YAVAS and sahne.cifte.hak_var:
				_dogrula(sahne.cifte.hak_var, "ayna hakkı kazanılmış olmalı")
				_dogrula(sahne.arena_cizim.halka_var, "hak varken halka çizimde görünmeli")
				_dogrula(sahne.hud.yetenekler.ayna == "hazir" and sahne.hud.yetenekler.halka, "hak varken göstergede ayna ve halka yanmalı")
				otomatik = false
				asama = "ilk_kacis"
		"ilk_kacis":
			if not sahne.cifte.halka_var:
				_dogrula(sahne.durum == Durum.OYUN, "ilk kaçışta halka vuruşu yutmalı, oyun sürmeli")
				_dogrula(not sahne.arena_cizim.halka_var, "halka kırılınca çizimden gitmeli")
				# Kullanıcı (2026-12-07): halka ile ayna hakkı ayrı; halka kırılınca ayna hakkı kalır.
				_dogrula(sahne.cifte.hak_var and sahne.hud.yetenekler.ayna == "hazir" and not sahne.hud.yetenekler.halka,
					"halka kırılınca ayna hakkı kalmalı, halka sönmeli")
				asama = "ikinci_kacis"
		"ikinci_kacis":
			if sahne.durum == Durum.BITTI:
				asama = "bitti"
	if asama == "bitti" or gecen > ZAMAN_ASIMI:
		_dogrula(asama == "bitti", "zaman aşımı, kalan aşama: " + asama)
		var kayit := root.get_node_or_null("Kayit")
		_dogrula(kayit != null and kayit.rekor >= CifteKalkan.HALKA_BLOK_YAVAS, "rekor kaydedilmeli")
		_dogrula(saldiri_sayisi >= 1, "en az bir saldırı görülmeli")
		print("DUMAN: skor=%d asama=%s saldiri=%d" % [sahne.skor, asama, saldiri_sayisi])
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
	if sahne.ogretici.aktif():
		_dogrula(sahne.hud.tanitim.visible, "%s öğreticisinde tanıtım kartı görünmeli" % ad)
		var beklenen := sahne.tr("SALDIRI_" + ad)
		if sahne.ogretici.ad == "HALKA":
			beklenen = sahne.tr("HALKA_ADI")
		elif sahne.ogretici.ad == "TEMEL":
			beklenen = sahne.tr("TEMEL_%d_BASLIK" % maxi(sahne.ogretici.sayfa, 1))
		_dogrula(sahne.hud.tanitim_baslik.text == beklenen,
			"tanıtım başlığı '%s' olmalı, '%s' geldi" % [beklenen, sahne.hud.tanitim_baslik.text])
	else:
		var etiket = sahne.hud.saldiri_adi
		_dogrula(etiket != null and sahne.hud.saldiri_duyurusu.visible and etiket.visible, "%s saldırısında adı görünmeli" % ad)
		if etiket != null:
			_dogrula(etiket.text == sahne.tr("SALDIRI_" + ad), "ad metni SALDIRI_%s çevirisi olmalı, '%s' geldi" % [ad, etiket.text])


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)

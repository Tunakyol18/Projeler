extends SceneTree

# Uçtan uca duman testi: gerçek oyun sahnesini başsız çalıştırır, kalkanı otomatik çevirerek
# 25 blok yapar (halka kazanılmalı), sonra okları kaçırır (ilk kaçış halkayı kırmalı, ikincisi
# oyunu bitirmeli).
#   godot --headless --path . --script res://testler/duman_oyun.gd

const ZAMAN_OLCEGI := 4.0
const ZAMAN_ASIMI := 120.0  # oyun saniyesi

var sahne: Node
var otomatik := true
var asama := "blok"
var hatalar: Array[String] = []
var gecen := 0.0
var saldiri_sayisi := 0


func _initialize() -> void:
	Engine.time_scale = ZAMAN_OLCEGI
	var kayit := root.get_node_or_null("Kayit")
	if kayit != null:  # Gerçek rekor dosyasına dokunma.
		kayit.dosya_yolu = "user://duman_ayarlar.cfg"
		kayit.rekor = 0
	sahne = load("res://sahneler/oyun.tscn").instantiate()
	root.add_child(sahne)


func _process(delta: float) -> bool:
	gecen += delta
	if sahne == null or not sahne.is_node_ready():
		return false
	if sahne.durum == Durum.MENU and asama == "blok":
		sahne.uretici.saldiri_basladi.connect(_saldiri_basladi)
		sahne.oyunu_baslat()
		return false
	if otomatik:
		var en_yakin = null
		for ok in sahne.oklar.get_children():
			if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
				en_yakin = ok
		if en_yakin != null and en_yakin.oran < 0.6:
			sahne.kalkan.cevir(en_yakin.yon)
	match asama:
		"blok":
			if sahne.skor >= HalkaSayaci.GEREKEN:
				_dogrula(sahne.halka.halka_var, "25 blokta halka kazanılmalı")
				_dogrula(sahne.arena_cizim.halka_var, "halka çizimde görünmeli")
				otomatik = false
				asama = "ilk_kacis"
		"ilk_kacis":
			if not sahne.halka.halka_var:
				_dogrula(sahne.durum == Durum.OYUN, "ilk kaçışta halka kırılmalı, oyun sürmeli")
				asama = "ikinci_kacis"
		"ikinci_kacis":
			if sahne.durum == Durum.BITTI:
				asama = "bitti"
	if asama == "bitti" or gecen > ZAMAN_ASIMI:
		_dogrula(asama == "bitti", "zaman aşımı, kalan aşama: " + asama)
		var kayit := root.get_node_or_null("Kayit")
		_dogrula(kayit != null and kayit.rekor >= HalkaSayaci.GEREKEN, "rekor kaydedilmeli")
		_dogrula(saldiri_sayisi >= 1, "en az bir saldırı görülmeli")
		print("DUMAN: skor=%d asama=%s saldiri=%d" % [sahne.skor, asama, saldiri_sayisi])
		for h in hatalar:
			print("  - " + h)
		print("DUMAN GECTI" if hatalar.is_empty() else "DUMAN KALDI")
		quit(0 if hatalar.is_empty() else 1)
		return true
	return false


# Oyunun kendi bağlantısından sonra çalışır: kart o anda görünüyor olmalı.
func _saldiri_basladi(ad: String) -> void:
	saldiri_sayisi += 1
	var kart = sahne.hud.get_node_or_null("SaldiriKarti")
	_dogrula(kart != null and kart.visible, "%s saldırısında isim kartı görünmeli" % ad)
	if kart != null:
		_dogrula(kart.text == sahne.tr("SALDIRI_" + ad), "kart metni SALDIRI_%s çevirisi olmalı, '%s' geldi" % [ad, kart.text])


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)

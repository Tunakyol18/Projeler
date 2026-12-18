extends TestTemel

# Skora bağlı ilerleme (tasarım 2026-12-18 §6.1): ana oyunda zorluk saniyesi skordan hesaplanır.

const BETIK := "res://scriptler/ilerleme.gd"
const KALIBRASYON_TOHUMLARI := 10
const KALIBRASYON_ADIMI := 0.05       # Simülasyon adımı (sn).
const KALIBRASYON_UST_SINIR := 400.0  # Bir tohumun en fazla simüle edilen gerçek süresi (sn).
const KALIBRASYON_PAYI := 0.15        # Hedef sürelerin ±%15'i.


func _ilerleme():
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_noktalarda_tam_deger() -> void:
	var I = _ilerleme()
	if I == null:
		return
	dogrula(I.esdeger_saniye(0) == 0.0, "skor 0 → 0 sn, %f" % I.esdeger_saniye(0))
	dogrula(I.esdeger_saniye(50) == 40.0, "skor 50 → 40 sn, %f" % I.esdeger_saniye(50))
	dogrula(I.esdeger_saniye(278) == 160.0, "skor 278 → 160 sn, %f" % I.esdeger_saniye(278))


func test_ara_deger_dogrusal() -> void:
	var I = _ilerleme()
	if I == null:
		return
	dogrula(is_equal_approx(I.esdeger_saniye(40), 32.5), "skor 40 → 32,5 sn, %f" % I.esdeger_saniye(40))


func test_son_noktadan_sonra_son_egimle() -> void:
	var I = _ilerleme()
	if I == null:
		return
	var beklenen := 500.0 + 471.0 * (200.0 / 471.0)
	dogrula(is_equal_approx(I.esdeger_saniye(1083 + 471), beklenen),
		"skor 1554 → %f sn olmalı, %f" % [beklenen, I.esdeger_saniye(1083 + 471)])


func test_negatif_sifir() -> void:
	var I = _ilerleme()
	if I == null:
		return
	dogrula(I.esdeger_saniye(-5) == 0.0, "negatif skor 0 sn olmalı, %f" % I.esdeger_saniye(-5))


func test_monoton() -> void:
	var I = _ilerleme()
	if I == null:
		return
	for s in range(0, 1500):
		if I.esdeger_saniye(s + 1) < I.esdeger_saniye(s):
			dogrula(false, "esdeger_saniye azalmamalı: %d → %d" % [s, s + 1])
			return


func test_kademe_skoru() -> void:
	var I = _ilerleme()
	if I == null:
		return
	dogrula(I.kademe_skoru(1) == 0, "kademe 1 skoru 0 olmalı, %d" % I.kademe_skoru(1))
	for k in [2, 3, 4]:
		var s: int = I.kademe_skoru(k)
		dogrula(HizOku.kademe_bul(I.esdeger_saniye(s)) == k,
			"kademe_skoru(%d)=%d o kademede olmalı" % [k, s])
		dogrula(HizOku.kademe_bul(I.esdeger_saniye(s - 1)) == k - 1,
			"kademe_skoru(%d)-1=%d bir önceki kademede olmalı" % [k, s - 1])


# Kusursuz oyuncu: doğan her ok 1 blok, bumerang 2 blok. Zorluk saniyesi = esdeger_saniye(blok).
# Kademe 2/3/4'e ulaşma gerçek süresinin ortalaması 40/100/160 sn'nin ±%15'i içinde olmalı.
func test_kalibrasyon_simulasyonu() -> void:
	var I = _ilerleme()
	if I == null:
		return
	Zorluk.asiri = 0.0
	var hedefler := [40.0, 100.0, 160.0]  # Kademe 2, 3, 4'ün bugünkü saniye sınırları.
	var toplamlar := [0.0, 0.0, 0.0]
	for tohum in KALIBRASYON_TOHUMLARI:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1000 + tohum
		var akis := SaldiriAkisi.new(rng)
		var blok := 0
		var gercek := 0.0
		var ulasilan := [-1.0, -1.0, -1.0]
		while gercek < KALIBRASYON_UST_SINIR and ulasilan[2] < 0.0:
			var t: float = I.esdeger_saniye(blok)
			for olay: Dictionary in akis.ilerle(KALIBRASYON_ADIMI, t):
				if String(olay.get("tur", "")) == "uyari" and olay.has("yon"):
					blok += 2 if bool(olay.get("bumerang", false)) else 1
			gercek += KALIBRASYON_ADIMI
			var kademe: int = HizOku.kademe_bul(I.esdeger_saniye(blok))
			for i in 3:
				if ulasilan[i] < 0.0 and kademe >= i + 2:
					ulasilan[i] = gercek
		for i in 3:
			if ulasilan[i] < 0.0:
				dogrula(false, "tohum %d: kademe %d'ye %.0f sn içinde ulaşılmadı" % [tohum, i + 2, KALIBRASYON_UST_SINIR])
				return
			toplamlar[i] += ulasilan[i]
	for i in 3:
		var ortalama: float = toplamlar[i] / KALIBRASYON_TOHUMLARI
		print("    kalibrasyon: kademe %d ortalama %.1f sn (hedef %.0f)" % [i + 2, ortalama, hedefler[i]])
		dogrula(absf(ortalama - hedefler[i]) <= hedefler[i] * KALIBRASYON_PAYI,
			"kademe %d ortalama %.1f sn, hedef %.0f ±%%%d" % [i + 2, ortalama, hedefler[i], int(KALIBRASYON_PAYI * 100)])
